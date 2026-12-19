vim.pack.add({ "https://github.com/folke/which-key.nvim" })

require("which-key").setup({
  delay = 0,
  icons = { mappings = vim.g.have_nerd_font },
  spec = {
    { "<leader>s", group = "[S]earch", mode = { "n", "v" } },
    { "<leader>t", group = "[T]oggle" },
    { "<leader>a", group = "[A]gent" },
    { "<leader>h", group = "Git [H]unk", mode = { "n", "v" } },
    { "<leader>r", group = "[R]un / Tests" },
    { "gr", group = "LSP Actions", mode = { "n" } },
  },
})

vim.keymap.set("n", "<leader>?", function() require("which-key").show({ global = false }) end, { desc = "Which Key" })
