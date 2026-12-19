vim.pack.add({ "https://github.com/stevearc/conform.nvim" })

vim.g.autoformat = true

require("conform").setup({
  formatters_by_ft = {
    lua = { "stylua" },
    go = { "gofumpt", "goimports-reviser", "golines" },
    python = { "ruff_organize_imports", "ruff_format" },
    css = { "biome" },
    html = { "djlint" },
    sh = { "shfmt" },
    terraform = { "terraform_fmt" },
    hcl = { "terragrunt_hclfmt" },
    sql = { "sqruff" },
    json = { "biome" },
    jsonc = { "biome" },
  },
  formatters = {
    shfmt = {
      prepend_args = { "-i", "2", "-sr", "-s", "-ci" },
    },
    sqruff = {
      args = {
        "fix",
        "--dialect=postgres",
        "$FILENAME",
      },
    },
  },
  format_on_save = function()
    if not vim.g.autoformat then return end
    return { timeout_ms = 500, lsp_fallback = true }
  end,
})

vim.api.nvim_create_user_command("ToggleFormat", function()
  vim.g.autoformat = not vim.g.autoformat
  vim.notify(string.format("%s formatting...", vim.g.autoformat and "Enabling" or "Disabling"), vim.log.levels.INFO)
end, { desc = "Toggle conform.nvim auto-formatting", nargs = 0 })

vim.keymap.set("n", "<leader>tf", "<cmd>ToggleFormat<cr>", { desc = "[T]oggle [F]ormatting" })
