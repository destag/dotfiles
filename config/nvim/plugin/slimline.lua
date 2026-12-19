vim.pack.add({
  "https://github.com/sschleemilch/slimline.nvim",
})

local function grapple_component()
  local grapple = require("grapple")
  if not grapple.exists() then return "" end
  return "󰛢 " .. grapple.name_or_index()
end

local function encoding_component()
  local enc = vim.bo.fileencoding
  return (enc == "" or enc == "utf-8") and "" or enc:upper()
end

local function fileformat_component()
  local formats = { dos = "CRLF", mac = "CR" }
  return formats[vim.bo.fileformat] or ""
end

require("slimline").setup({
  style = "fg",
  bold = true,
  configs = {
    path = {
      hl = { primary = "Label" },
    },
    git = {
      hl = { primary = "Function" },
    },
    filetype_lsp = {
      hl = { primary = "String" },
    },
  },
  components = {
    left = {
      "mode",
      "path",
      grapple_component,
      "git",
    },
    right = {
      encoding_component,
      fileformat_component,
      "diagnostics",
      "filetype_lsp",
      "progress",
    },
  },
})
