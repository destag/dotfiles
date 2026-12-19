vim.pack.add({ "https://github.com/folke/tokyonight.nvim" })

require("tokyonight").setup({
  style = "night",
  on_highlights = function(hl, c)
    hl["FlashLabel"] = { fg = c.magenta2, bold = true }
    hl["Folded"] = { bg = nil }
    hl["@string.documentation"] = { link = "Comment" }
    hl["@lsp.mod.documentation"] = { link = "Comment" }
    hl["@lsp.type.type.terraform"] = { link = "@keyword" }
    hl["@property.toml"] = { fg = c.blue }
    hl["@property.yaml"] = { fg = c.blue }
    hl["@property.json"] = { fg = c.blue }
  end,
})

vim.cmd.colorscheme("tokyonight")
