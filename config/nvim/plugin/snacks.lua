vim.pack.add({
  "https://github.com/folke/snacks.nvim",
})

local Snacks = require("snacks")

Snacks.setup({
  bigfile = { enabled = true },
  input = { enabled = true },
  notifier = { enabled = false },
  quickfile = { enabled = true },
  statuscolumn = { enabled = false },
  picker = {
    enabled = true,
    previewers = { git = { builtin = true } },
  },
  explorer = { enabled = false },
  indent = { enabled = false },
})

local map = vim.keymap.set
local picker = Snacks.picker

-- Words
map("n", "]]", function() Snacks.words.jump(1, true) end, { desc = "Next reference" })
map("n", "[[", function() Snacks.words.jump(-1, true) end, { desc = "Prev reference" })

-- Pickers
map("n", "<leader>S", picker.resume, { desc = "Resume Picker" })
map("n", "<leader>sl", picker.lines, { desc = "[S]earch [L]ines" })
map("n", "<leader>sb", picker.buffers, { desc = "[S]earch [B]uffers" })
map("n", "<leader>sg", picker.grep, { desc = "Find with Grep" })
map("x", "<leader>sg", picker.grep_word, { desc = "Find Selection" })
map(
  "n",
  "<leader>sf",
  function() picker.files({ formatters = { file = { truncate = 80 } } }) end,
  { desc = "[S]earch [F]iles" }
)
map("n", "<leader>so", function() picker.recent({ filter = { cwd = true } }) end, { desc = "Find Old Files" })
map("n", "<leader>sc", picker.commands, { desc = "Commands" })
map("n", "<leader>sd", picker.diagnostics, { desc = "Diagnostics" })
map("n", "<leader>sk", picker.keymaps, { desc = "Keymaps" })
map("n", "<leader>su", picker.undo, { desc = "Undo Tree" })
map("n", "<leader>sq", picker.qflist, { desc = "Quickfix List" })
map("n", "<leader>sm", picker.marks, { desc = "Find Marks" })
map({ "n", "x" }, "<leader>sw", picker.grep_word, { desc = "Visual Selection or Word" })

-- LSP
map("n", "<leader>ss", function() picker.lsp_symbols({ filter = { default = true } }) end, { desc = "LSP Symbols" })

map("n", "<leader>sS", picker.lsp_workspace_symbols, { desc = "LSP Workspace Symbols" })
map("n", "gd", picker.lsp_definitions, { desc = "Go to Definition" })
map("n", "gr", picker.lsp_references, { nowait = true, desc = "Find References" })

-- Git
map("n", "<leader>gf", picker.git_log_file, { desc = "Git Log File" })
map("n", "<leader>gl", picker.git_log, { desc = "Git Log" })
map("n", "<leader>gL", picker.git_log_line, { desc = "Git Log Line" })
map("n", "<leader>gs", picker.git_status, { desc = "Git Status" })
map("n", "<leader>gb", picker.git_branches, { desc = "Git Branches" })
map("n", "<leader>gd", picker.git_diff, { desc = "Git Diff" })

map("n", "<leader>gD", function() picker.git_diff({ staged = false }) end, { desc = "Git Diff (Unstaged)" })
map("n", "<leader>st", function() picker.todo_comments() end, { desc = "[S]earch [T]odos" })

map({ "n", "v" }, "<leader>gy", function()
  Snacks.gitbrowse.open({
    open = function(url)
      vim.fn.setreg("+", url)
      vim.notify("Yanked URL to clipboard")
    end,
    notify = false,
    what = "permalink",
  })
end, { desc = "Copy Line Link" })

-- GitHub
map("n", "<leader>gi", picker.gh_issue, { desc = "GitHub Issues (Open)" })
map("n", "<leader>gI", function() picker.gh_issue({ state = "all" }) end, { desc = "GitHub Issues (All)" })
map("n", "<leader>gp", picker.gh_pr, { desc = "GitHub PRs (Open)" })
map("n", "<leader>gP", function() picker.gh_pr({ state = "all" }) end, { desc = "GitHub PRs (All)" })
