-- [[ OPTIONS ]]

-- Enable faster startup by caching compiled Lua modules
vim.loader.enable()

-- Set leader key
vim.g.mapleader = " "
vim.g.maplocalleader = " "
vim.g.did_install_default_menus = 1

-- Make line numbers default
vim.wo.relativenumber = true
vim.wo.number = true

vim.o.tabstop = 2 -- A TAB character looks like 2 spaces
vim.o.expandtab = true -- Pressing the TAB key will insert spaces instead of a TAB character
vim.o.softtabstop = 2 -- Number of spaces inserted instead of a TAB character
vim.o.shiftwidth = 2 -- Number of spaces inserted when indenting

-- Enable mouse mode
vim.o.mouse = "a"

-- Sync clipboard between OS and Neovim.
--  Remove this option if you want your OS clipboard to remain independent.
--  See `:help 'clipboard'`
vim.o.clipboard = "unnamedplus"

-- Enable break indent
vim.o.breakindent = true

-- Save undo history
vim.o.undofile = true

-- Case-insensitive searching UNLESS \C or capital in search
vim.o.ignorecase = true
vim.o.smartcase = true

-- Keep signcolumn as auto. Set this to 'yes' if you want it enabled
vim.wo.signcolumn = "yes"

-- Decrease update time
vim.o.updatetime = 250
vim.o.timeoutlen = 300

-- Set completeopt to have a better completion experience
vim.o.completeopt = "menuone,noselect"

-- Set terminal gui colors to true
vim.o.termguicolors = true

-- to enable cursorline!
vim.o.cursorline = true
vim.o.cursorlineopt = "both"

vim.o.scrolloff = 10

vim.o.winborder = "single"

vim.opt.fillchars:append({ diff = "╱" })

local function run_build(name, cmd, cwd)
  local result = vim.system(cmd, { cwd = cwd }):wait()
  if result.code ~= 0 then
    local stderr = result.stderr or ""
    local stdout = result.stdout or ""
    local output = stderr ~= "" and stderr or stdout
    if output == "" then output = "No output from build command." end
    vim.notify(("Build failed for %s:\n%s"):format(name, output), vim.log.levels.ERROR)
  end
end

vim.api.nvim_create_autocmd("PackChanged", {
  callback = function(ev)
    local name = ev.data.spec.name
    local kind = ev.data.kind
    if kind ~= "install" and kind ~= "update" then return end

    if name == "telescope-fzf-native.nvim" and vim.fn.executable("make") == 1 then
      run_build(name, { "make" }, ev.data.path)
      return
    end

    if name == "LuaSnip" then
      if vim.fn.has("win32") ~= 1 and vim.fn.executable("make") == 1 then
        run_build(name, { "make", "install_jsregexp" }, ev.data.path)
      end
      return
    end

    if name == "nvim-treesitter" then
      if not ev.data.active then vim.cmd.packadd("nvim-treesitter") end
      vim.cmd("TSUpdate")
      return
    end
  end,
})

-- [[ KEYMAPS & AUTOCMDS ]]

vim.keymap.set("n", "<TAB>", "<cmd>bn<CR>", { silent = true, desc = "Next buffer" })
vim.keymap.set("n", "<S-TAB>", "<cmd>bp<CR>", { silent = true, desc = "Previous buffer" })
vim.keymap.set("n", "<leader>X", "<cmd>bdelete<CR>", { silent = true, desc = "Delete buffer" })

vim.keymap.set("v", ">", ">gv", { desc = "Indent right" })
vim.keymap.set("v", "<", "<gv", { desc = "Indent left" })

vim.keymap.set("n", "<C-d>", "<C-d>zz", { desc = "Scroll down" })
vim.keymap.set("n", "<C-u>", "<C-u>zz", { desc = "Scroll up" })

vim.keymap.set("n", "<left>", '<cmd>echo "Use h to move!!"<cr>')
vim.keymap.set("n", "<right>", '<cmd>echo "Use l to move!!"<cr>')
vim.keymap.set("n", "<up>", '<cmd>echo "Use k to move!!"<cr>')
vim.keymap.set("n", "<down>", '<cmd>echo "Use j to move!!"<cr>')

vim.keymap.set("n", "-", "<Plug>(nvim-dir-up)")

vim.keymap.set(
  "n",
  "<leader>e",
  function() vim.diagnostic.open_float({ scope = "line" }) end,
  { desc = "Show line diagnostics" }
)

-- Since we are using CTRL-L for window navigation, add default CTRL-L functionality to CTRL-C
vim.keymap.set("n", "<C-c>", function()
  vim.cmd.nohlsearch()
  vim.cmd.diffupdate()
  vim.api.nvim_buf_clear_namespace(0, vim.api.nvim_create_namespace("nvim.multicursor"), 0, -1)
  vim.cmd.redraw()
end, {
  desc = "Clear search highlighting, update diffs and remove multicursors",
})

-- Close floathing windows with escape
vim.keymap.set("n", "<esc>", function()
  local found_float = false
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    local config = vim.api.nvim_win_get_config(win)
    if config.relative ~= "" and not vim.tbl_contains({ 20, 33 }, config.zindex) then
      vim.api.nvim_win_close(win, true)
      found_float = true
    end
  end

  if found_float then return end

  vim.diagnostic.open_float(nil, { focus = false, scope = "line" })
end, { desc = "Toggle Diagnostics" })

vim.keymap.set("n", "<leader>tr", function()
  ---@diagnostic disable-next-line: undefined-field
  vim.opt.relativenumber = not vim.opt.relativenumber:get()
end, { desc = "[T]oggle [r]elative line numbers" })

vim.api.nvim_create_user_command("CopyRelPath", function()
  local relative_path = vim.fn.expand("%:p:.")
  vim.fn.setreg("+", relative_path)
  print("Copied to clipboard: " .. relative_path)
end, { desc = "Copy the relative path of the current file to the clipboard", nargs = 0 })

vim.diagnostic.config({
  update_in_insert = false,
  severity_sort = true,
  virtual_text = true,
  float = {
    source = true,
  },
  -- Auto open the float, so you can easily read the errors when jumping with `[d` and `]d`
  jump = {
    on_jump = function(_, bufnr)
      vim.diagnostic.open_float({
        bufnr = bufnr,
        scope = "cursor",
        focus = false,
      })
    end,
  },
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = " ",
      [vim.diagnostic.severity.WARN] = " ",
      [vim.diagnostic.severity.INFO] = " ",
      [vim.diagnostic.severity.HINT] = "󰌵 ",
    },
  },
})

vim.cmd("packadd nvim.undotree")
vim.keymap.set("n", "<leader>U", require("undotree").open)
vim.cmd("packadd nvim.difftool")
require("vim._core.ui2").enable()

-- incremental selection treesitter/lsp
vim.keymap.set({ "n", "x", "o" }, "<A-o>", function()
  if vim.treesitter.get_parser(nil, nil, { error = false }) then
    require("vim.treesitter._select").select_parent(vim.v.count1)
  else
    vim.lsp.buf.selection_range(vim.v.count1)
  end
end, { desc = "Select parent treesitter node or outer incremental lsp selections" })

vim.keymap.set({ "n", "x", "o" }, "<A-i>", function()
  if vim.treesitter.get_parser(nil, nil, { error = false }) then
    require("vim.treesitter._select").select_child(vim.v.count1)
  else
    vim.lsp.buf.selection_range(-vim.v.count1)
  end
end, { desc = "Select child treesitter node or inner incremental lsp selections" })
