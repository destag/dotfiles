vim.pack.add({
  { src = "https://github.com/mason-org/mason.nvim" },
  { src = "https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim" },
})

require("mason").setup()

require("mason-tool-installer").setup({
  ensure_installed = {
    -- go
    "gofumpt",
    "goimports-reviser",
    "golines",
    "gopls",
    "staticcheck",
    "templ",

    -- lua
    "lua-language-server",
    "stylua",

    -- python
    "ty",
    "ruff",

    -- terraform
    "terraform-ls",
    "tflint",

    -- elixir
    "expert",

    -- bash
    "shfmt",
    "shellcheck",
    "shuck",

    -- sql
    "sqruff",

    -- rust
    "rust-analyzer",

    -- other
    "tree-sitter-cli",
    "ast-grep",
  },
})
