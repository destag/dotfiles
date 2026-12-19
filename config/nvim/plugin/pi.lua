-- Neovim 0.11+. Load with :luafile /path/to/pi.lua
-- Auto-detect the project pane, or override with :let g:pi_pane = '%123'

local function pane_config_dir()
  return vim.fs.find(function(name, dir)
    return name == ".pi" and vim.fn.filereadable(vim.fs.joinpath(dir, name, "tmux-pane")) == 1
  end, { path = vim.fn.getcwd(), upward = true })[1]
end

local function resolve_pane()
  local override = vim.g.pi_pane
  if override then
    return override
  end

  local config_dir = pane_config_dir()
  if not config_dir then
    return nil, "No Pi pane registered; run pi-workspace in this project's tmux pane"
  end
  local path = vim.fs.joinpath(config_dir, "tmux-pane")
  local ok, registration = pcall(vim.fn.readfile, path, "", 2)
  if not ok or #registration < 2 then
    return nil, "Could not read the Pi pane registration: " .. path
  end
  local server = (vim.env.TMUX or ""):match("^(.*,%d+),%d+$")
  if not server or registration[2] ~= server then
    return nil, "Pi's registered pane is not on Neovim's tmux server; rerun pi-workspace in tmux"
  end
  return registration[1], "Invalid pane ID in " .. path
end

local function submit_to_pi(prompt)
  if vim.fn.executable("tmux") ~= 1 then
    vim.notify("tmux is not on Neovim's PATH", vim.log.levels.ERROR)
    return false
  end

  local pane, err = resolve_pane()
  if type(pane) ~= "string" or not pane:match("^%%%d+$") then
    vim.notify(err or "Expected a tmux pane ID like %123", vim.log.levels.WARN)
    return false
  end
  if pane == vim.env.TMUX_PANE then
    vim.notify("Pi's target is the current Neovim pane", vim.log.levels.WARN)
    return false
  end
  local target = vim.system({ "tmux", "display-message", "-p", "-t", pane, "#{pane_id} #{pane_dead}" }, {
    text = true,
  }):wait()
  if target.code ~= 0 or vim.trim(target.stdout or "") ~= pane .. " 0" then
    vim.notify("Pi pane " .. pane .. " is no longer live; restart Pi in tmux", vim.log.levels.WARN)
    return false
  end

  local buffer = "nvim-pi-" .. vim.fn.getpid()
  local result = vim.system({ "tmux", "load-buffer", "-b", buffer, "-" }, { stdin = prompt, text = true }):wait()
  if result.code == 0 then
    result = vim.system({ "tmux", "paste-buffer", "-p", "-r", "-d", "-b", buffer, "-t", pane }, { text = true }):wait()
  end
  if result.code ~= 0 then
    vim.notify("Could not paste into Pi pane " .. pane .. ": " .. vim.trim(result.stderr or ""), vim.log.levels.ERROR)
    return false
  end
  result = vim.system({ "tmux", "send-keys", "-t", pane, "Enter" }, { text = true }):wait()
  if result.code ~= 0 then
    vim.notify("Pasted into Pi, but could not submit. Check the Pi pane before retrying.", vim.log.levels.ERROR)
    return false
  end
  return true
end

vim.keymap.set("x", "<leader>ap", function()
  local start = vim.fn.getpos("v")
  local finish = vim.fn.getpos(".")
  local selection = vim.fn.getregion(start, finish, {
    type = vim.fn.mode(),
    exclusive = vim.o.selection == "exclusive",
  })
  local file = vim.api.nvim_buf_get_name(0)
  local display_file = file ~= "" and vim.fn.fnamemodify(file, ":.") or "[unnamed]"
  local first_line = math.min(start[2], finish[2])
  local last_line = first_line + #selection - 1
  local line_range = last_line > first_line and (first_line .. "-" .. last_line) or tostring(first_line)
  local language = vim.bo.filetype:match("^[%w_+.-]+$") or ""

  vim.ui.input({ prompt = "Ask Pi: " }, function(question)
    if not question or vim.trim(question) == "" then
      return
    end
    local source = table.concat(selection, "\n")
    local fence = "```"
    for ticks in source:gmatch("`+") do
      if #ticks >= #fence then
        fence = string.rep("`", #ticks + 1)
      end
    end
    local prompt = ("%s\n\nSelection: %s:%s\n\n%s%s\n%s\n%s")
      :format(question, display_file, line_range, fence, language, source, fence)
    if submit_to_pi(prompt) then
      vim.notify("Submitted question to Pi")
    end
  end)
end, { desc = "[A]sk [P]i about selection" })

local api = vim.api
local comment_ns = api.nvim_create_namespace("pi-workspace-comments")
local comments = {}
local comment_group = api.nvim_create_augroup("PiWorkspaceComments", { clear = true })

local function define_comment_highlights()
  local info = api.nvim_get_hl(0, { name = "DiagnosticVirtualTextInfo", link = false })
  local bg = info.bg or api.nvim_get_hl(0, { name = "DiffText", link = false }).bg
    or (vim.o.background == "light" and 0xe1effa or 0x20364a)
  -- Give the code the same background without overriding syntax foregrounds.
  api.nvim_set_hl(0, "PiReviewCode", { bg = bg })
  api.nvim_set_hl(0, "PiReviewComment", { bg = bg, fg = info.fg })
end

define_comment_highlights()
api.nvim_create_autocmd("ColorScheme", { group = comment_group, callback = define_comment_highlights })

for _, buf in ipairs(api.nvim_list_bufs()) do
  api.nvim_buf_clear_namespace(buf, comment_ns, 0, -1)
end

local function warn(message)
  vim.notify(message, vim.log.levels.WARN)
end

local function workspace()
  local cwd = vim.fn.getcwd()
  -- If pane discovery walks upwards, use that same directory for paths sent to Pi.
  local config = not vim.g.pi_pane and pane_config_dir()
  return config and vim.fs.dirname(config) or cwd
end

local function relative_file(root, buf)
  local name = api.nvim_buf_get_name(buf)
  if name == "" or vim.bo[buf].buftype ~= "" then
    return nil
  end
  return vim.fs.relpath(root, name)
end

local function line_range(first, last)
  return first == last and tostring(first) or (first .. "-" .. last)
end

local function review_location(root, buf, first, last)
  local repo, hunks = vim.b[buf].diffs_repo_root, vim.b[buf].diffs_hunks
  if type(repo) ~= "string" or type(hunks) ~= "table" then
    return nil
  end
  for _, hunk in ipairs(hunks) do
    local range = hunk.buffer_range
    if range and range.start <= first and last < range.start + range.count then
      local old, new, lines = {}, {}, {}
      local old_path, new_path = hunk.file, hunk.file
      for _, header in ipairs(hunk.file_header_lines or {}) do
        old_path = header:match("^rename from (.+)$") or old_path
        new_path = header:match("^rename to (.+)$") or new_path
      end
      for _, line in ipairs(hunk.lines) do
        if first <= line.lnum and line.lnum <= last then
          if line.kind == "delete" then
            old[#old + 1] = line.old_lnum
          elseif line.kind == "add" or line.kind == "context" then
            new[#new + 1] = line.new_lnum
          else
            return nil
          end
          lines[#lines + 1] = line.text
        end
      end
      if #lines ~= last - first + 1 then
        return nil
      end
      local locations = {}
      for _, side in ipairs({ { old_path, old, "old" }, { new_path, new, "new" } }) do
        local path, numbers, label = side[1], side[2], side[3]
        if #numbers > 0 then
          path = path and vim.fs.relpath(root, vim.fs.joinpath(repo, path))
          if not path then
            return nil
          end
          locations[#locations + 1] = ("%s:%s (%s)"):format(path, line_range(numbers[1], numbers[#numbers]), label)
        end
      end
      return { label = table.concat(locations, ", "), lines = lines }
    end
  end
end

local function set_comment(buf, id, first, last, text)
  return api.nvim_buf_set_extmark(buf, comment_ns, first, 0, {
    id = id, end_row = last + 1, end_col = 0,
    right_gravity = false, end_right_gravity = false,
    hl_group = "PiReviewCode", hl_eol = true,
    virt_lines_above = true,
    virt_lines = { { { "Pi review: " .. text, "PiReviewComment" } } },
  })
end

local function comment_position(buf, id)
  if not api.nvim_buf_is_valid(buf) then
    return nil
  end
  local mark = api.nvim_buf_get_extmark_by_id(buf, comment_ns, id, { details = true })
  if #mark > 0 then
    return mark[1], math.max(mark[1], mark[3].end_row - 1)
  end
end

local function remove_comment(buf, id)
  if api.nvim_buf_is_valid(buf) then
    api.nvim_buf_del_extmark(buf, comment_ns, id)
  end
  comments[buf][id] = nil
end

local function choose_comment(buf, range_start, range_end, callback)
  local choices = {}
  for id, comment in pairs(comments[buf] or {}) do
    local first, last = comment_position(buf, id)
    if first and first <= range_end and range_start <= last then
      choices[#choices + 1] = { id = id, text = comment.text }
    end
  end
  if #choices <= 1 then
    return callback(choices[1] and choices[1].id)
  end
  vim.ui.select(choices, { prompt = "Pi review comment", format_item = function(item) return item.text end }, function(item)
    if item and comments[buf] and comments[buf][item.id] then
      callback(item.id)
    end
  end)
end

api.nvim_create_user_command("PiComment", function(opts)
  local buf, root = api.nvim_get_current_buf(), workspace()
  local in_review = vim.b[buf].diffs_review ~= nil
  local start, finish = opts.line1 - 1, opts.line2 - 1
  local location
  if in_review then
    location = review_location(root, buf, opts.line1, opts.line2)
    if not location then
      return warn("Select code lines within one hunk in the full :Review view")
    end
  elseif not relative_file(root, buf) then
    return warn("Add Pi comments in a named source file or the full :Review view")
  end
  local tick = api.nvim_buf_get_changedtick(buf)
  choose_comment(buf, start, finish, function(id)
    local comment = id and comments[buf][id]
    vim.ui.input({
      prompt = comment and "Edit Pi review comment: " or "Pi review comment: ",
      default = comment and comment.text or nil,
    }, function(text)
      text = text and vim.trim(text)
      if not text or text == "" then
        return
      end
      if comment then
        local first, last = comment_position(buf, id)
        if first and api.nvim_buf_is_loaded(buf) then
          set_comment(buf, id, first, last, text)
          comment.text = text
        end
      else
        if not api.nvim_buf_is_loaded(buf) or api.nvim_buf_get_changedtick(buf) ~= tick then
          return warn("The source changed while adding the comment; try again")
        end
        local new_id = set_comment(buf, nil, start, finish, text)
        comments[buf] = comments[buf] or {}
        comments[buf][new_id] = { root = root, text = text, location = location }
      end
    end)
  end)
end, { range = true, desc = "Add or edit a Pi review comment" })

api.nvim_create_user_command("PiCommentRemove", function()
  local buf, row = api.nvim_get_current_buf(), api.nvim_win_get_cursor(0)[1] - 1
  choose_comment(buf, row, row, function(id)
    if id then
      remove_comment(buf, id)
    else
      warn("No Pi comment on this line")
    end
  end)
end, { desc = "Remove the Pi review comment under the cursor" })

api.nvim_create_user_command("PiCommentsSend", function()
  local root, batch = workspace(), {}
  for buf, entries in pairs(comments) do
    local path = api.nvim_buf_is_valid(buf) and relative_file(root, buf)
    for id, comment in pairs(entries) do
      if comment.root == root then
        local first, last = comment_position(buf, id)
        if not first or not (path or comment.location) then
          return warn("A Pi comment no longer has a source in this workspace; remove it before sending")
        end
        first, last = first + 1, last + 1
        if comment.location and not vim.deep_equal(comment.location, review_location(root, buf, first, last)) then
          return warn("The diff changed under a Pi comment; remove it and comment on the updated lines before sending")
        end
        batch[#batch + 1] = {
          buf = buf, id = id, label = comment.location and comment.location.label or (path .. ":" .. line_range(first, last)),
          first = first, text = comment.text, location = comment.location,
        }
      end
    end
  end
  if #batch == 0 then
    return warn("No Pi comments to send from this workspace")
  end
  table.sort(batch, function(a, b)
    if a.buf ~= b.buf then return a.buf < b.buf end
    if a.first ~= b.first then return a.first < b.first end
    return a.id < b.id
  end)
  local parts = { "Please address these review comments:" }
  for i, comment in ipairs(batch) do
    local entry = ("%d. %s\n   %s"):format(i, comment.label, comment.text)
    if comment.location then
      entry = entry .. "\n\n       " .. table.concat(comment.location.lines, "\n       ")
    end
    parts[#parts + 1] = entry
  end
  if submit_to_pi(table.concat(parts, "\n\n")) then
    for _, comment in ipairs(batch) do
      remove_comment(comment.buf, comment.id)
    end
    vim.notify(("Submitted %d Pi review comment(s)"):format(#batch))
  end
end, { desc = "Submit all workspace review comments to Pi" })

api.nvim_create_autocmd("BufWipeout", {
  group = comment_group,
  callback = function(event)
    comments[event.buf] = nil
  end,
})

api.nvim_create_user_command("PiReview", function()
  if vim.fn.exists(":Review") ~= 2 then
    return warn("PiReview requires :Review from diffs-collection.nvim")
  end

  vim.cmd.tabnew()
  local tab = api.nvim_get_current_tabpage()
  local ok, err = pcall(vim.cmd, { cmd = "Review", args = { "++layout=unified", "HEAD" } })
  if not ok or not vim.b.diffs_review then
    if api.nvim_tabpage_is_valid(tab) then
      vim.cmd(api.nvim_tabpage_get_number(tab) .. "tabclose")
    end
    if not ok then
      warn(tostring(err))
    end
    return
  end
  vim.cmd.only()
end, { desc = "Review working-tree changes against HEAD in a new tab" })

vim.keymap.set("n", "<leader>ar", "<cmd>PiReview<CR>", { desc = "[A]gent: [R]eview changes" })
vim.keymap.set({ "n", "x" }, "<leader>ac", ":PiComment<CR>", { desc = "[A]gent: add or edit [C]omment" })
vim.keymap.set("n", "<leader>ad", "<cmd>PiCommentRemove<CR>", { desc = "[A]gent: [D]elete comment" })
vim.keymap.set("n", "<leader>as", "<cmd>PiCommentsSend<CR>", { desc = "[A]gent: [S]ubmit comments" })
