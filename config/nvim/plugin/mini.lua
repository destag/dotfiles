vim.pack.add({ "https://github.com/nvim-mini/mini.ai" })

local ai = require("mini.ai")

ai.setup({
  -- NOTE: Avoid conflicts with the built-in incremental selection mappings on Neovim>=0.12 (see `:help treesitter-incremental-selection`)
  mappings = {
    around_next = "aa",
    inside_next = "ii",
  },
  n_lines = 500,
  custom_textobjects = {
    F = ai.gen_spec.treesitter({
      a = "@function.outer",
      i = "@function.inner",
    }),
  },
})
