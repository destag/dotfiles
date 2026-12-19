vim.pack.add({
  "https://github.com/nvim-lua/plenary.nvim",
  "https://github.com/folke/todo-comments.nvim",
})

local tc = require("todo-comments")
tc.setup()

vim.keymap.set("n", "]t", tc.jump_next, { desc = "Next todo comment" })
vim.keymap.set("n", "[t", tc.jump_prev, { desc = "Previous todo comment" })

-- TODO: remove after fully migrating to vim.pack
vim.cmd.packadd("todo-comments.nvim")
