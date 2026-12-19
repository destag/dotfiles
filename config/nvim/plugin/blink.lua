vim.pack.add({ { src = "https://github.com/saghen/blink.cmp", version = vim.version.range("1.*") } })

require("blink.cmp").setup({
  keymap = {
    preset = "enter",
  },

  appearance = {
    nerd_font_variant = "normal",
  },

  completion = {
    documentation = { auto_show = true, auto_show_delay_ms = 500 },
    menu = { border = "none" },
  },

  sources = {
    default = { "lsp", "path", "snippets" },
  },

  snippets = { preset = "luasnip" },
  fuzzy = { implementation = "lua" },
  signature = { enabled = true },
})
