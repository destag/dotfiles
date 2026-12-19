vim.pack.add({
  {
    src = "https://github.com/obsidian-nvim/obsidian.nvim",
    version = vim.version.range("*"),
  },
})

require("obsidian").setup({
  legacy_commands = false,

  workspaces = {
    {
      name = "personal",
      path = "~/Documents/Obsidian",
    },
  },

  daily_notes = { folder = "daily" },
  statusline = { enabled = false },
  ui = { enable = false },

  note_id_func = function(title)
    if title == nil then return require("obsidian.builtin").zettle_id() end
    return title
  end,
})

local map = vim.keymap.set

map("n", "<leader>nn", "<cmd>Obsidian new<cr>", { desc = "New Note" })
map("n", "<leader>ng", "<cmd>Obsidian search<cr>", { desc = "Grep" })
map("n", "<leader>ns", "<cmd>Obsidian quick_switch<cr>", { desc = "Quick Switch" })
map("n", "<leader>nt", "<cmd>Obsidian tags<cr>", { desc = "Tags" })
map("n", "<leader>nd", "<cmd>Obsidian dailies<cr>", { desc = "Daily Notes" })
map("n", "<leader>nb", "<cmd>Obsidian backlinks<cr>", { desc = "Backlinks" })
