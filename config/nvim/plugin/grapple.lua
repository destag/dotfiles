vim.pack.add({
  "https://github.com/cbochs/grapple.nvim",
  "https://github.com/nvim-tree/nvim-web-devicons",
})

require("grapple").setup({
  scope = "git_branch",
})

-- TODO: remove after fully migrating to vim.pack
vim.cmd.packadd("grapple.nvim")

vim.keymap.set("n", "<leader>m", "<cmd>Grapple toggle<cr>", {
  desc = "Grapple toggle tag",
})

vim.keymap.set("n", "<leader>M", "<cmd>Grapple toggle_tags<cr>", {
  desc = "Grapple open tags window",
})

vim.keymap.set("n", "<C-n>", "<cmd>Grapple cycle_tags next<cr>", {
  desc = "Grapple cycle next tag",
})

vim.keymap.set("n", "<C-p>", "<cmd>Grapple cycle_tags prev<cr>", {
  desc = "Grapple cycle previous tag",
})

for i, key in ipairs({ "h", "j", "k", "l" }) do
  vim.keymap.set("n", "<A-" .. key .. ">", "<cmd>Grapple select index=" .. i .. "<cr>", {
    desc = "Grapple to tag " .. i,
  })
end

vim.api.nvim_create_autocmd("User", {
  pattern = "GrappleUpdate",
  callback = function() vim.cmd.redrawstatus() end,
})
