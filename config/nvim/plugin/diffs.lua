vim.g.diffs_diff = { integrations = { "neogit", "gitsigns" } }
vim.g.diffs_review = {}
vim.g.diffs_conflict = {}

vim.pack.add({
  "https://forge.barrettruth.com/barrettruth/diffs.nvim",
  "https://forge.barrettruth.com/barrettruth/diffs-collection.nvim",
}, { load = true })

vim.api.nvim_create_autocmd("FileType", {
  pattern = "diff",
  callback = function(event) require("diffs").attach(event.buf) end,
})
