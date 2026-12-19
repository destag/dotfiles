vim.pack.add({ "https://github.com/saghen/blink.indent" })

require("blink.indent").setup({
  static = {
    enabled = false,
  },

  scope = {
    highlights = { "BlinkIndentScope" },
  },

  blocked = {
    filetypes = { "diff" },
  },
})

vim.pack.add({ "https://github.com/NMAC427/guess-indent.nvim" })
require("guess-indent").setup({})
