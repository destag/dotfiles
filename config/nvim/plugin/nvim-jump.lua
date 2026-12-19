vim.pack.add({ "https://codeberg.org/yorickpeterse/nvim-jump" })

vim.keymap.set({ "n", "x", "o" }, "s", require("jump").start, {})
