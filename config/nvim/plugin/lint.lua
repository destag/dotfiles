vim.pack.add({ "https://github.com/mfussenegger/nvim-lint" })

---@type any
local lint = require("lint")

lint.linters.sqruff.args = {
  "lint",
  "--format=json",
  "--dialect=postgres",
  "-",
}

lint.linters_by_ft = {
  elixir = { "credo" },
  python = { "ruff" },
  terraform = { "tflint" },
  sql = { "sqruff" },
  sh = { "shellcheck" },
}

local lint_augroup = vim.api.nvim_create_augroup("lint", { clear = true })
vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
  group = lint_augroup,
  callback = function()
    if vim.bo.modifiable then lint.try_lint() end
  end,
})
