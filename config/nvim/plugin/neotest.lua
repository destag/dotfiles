vim.pack.add({
  "https://github.com/nvim-lua/plenary.nvim",
  "https://github.com/nvim-neotest/neotest",
  "https://github.com/nvim-neotest/nvim-nio",
  "https://github.com/nvim-treesitter/nvim-treesitter",
  "https://github.com/fredrikaverpil/neotest-golang",
  "https://github.com/jfpedroza/neotest-elixir",
  "https://github.com/nvim-neotest/neotest-python",
})

local neotest = require("neotest")
neotest.setup({
  adapters = {
    require("neotest-golang")({ env = { NO_COLOR = 1 } }),
    require("neotest-elixir"),
    require("neotest-python"),
  },
})

vim.keymap.set("n", "<leader>rr", function() neotest.run.run() end, { desc = "Run Nearest" })
vim.keymap.set("n", "<leader>rt", function() neotest.run.run(vim.fn.expand("%")) end, { desc = "Run File" })
vim.keymap.set("n", "<leader>rT", function() neotest.run.run(vim.uv.cwd()) end, { desc = "Run All Test Files" })
vim.keymap.set("n", "<leader>rl", function() neotest.run.run_last() end, { desc = "Run Last" })
vim.keymap.set("n", "<leader>rs", function() neotest.summary.toggle() end, { desc = "Toggle Summary" })
vim.keymap.set(
  "n",
  "<leader>ro",
  function() neotest.output.open({ enter = true, auto_close = true }) end,
  { desc = "Show Output" }
)
vim.keymap.set("n", "<leader>rO", function() neotest.output_panel.toggle() end, { desc = "Toggle Output Panel" })
vim.keymap.set("n", "<leader>rS", function() neotest.run.stop() end, { desc = "Stop" })
vim.keymap.set("n", "<leader>rw", function() neotest.watch.toggle(vim.fn.expand("%")) end, { desc = "Toggle Watch" })
