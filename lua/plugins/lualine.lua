-- Show the project name only when the working directory is not the project
-- root, so nested work keeps its context without repeating the same name.
local function project_root()
  local root = vim.fs.root(0, {
    ".git",
    "compile_commands.json",
    ".clangd",
    "CMakeLists.txt",
    "Makefile",
    "package.json",
    "pyproject.toml",
    "Cargo.toml",
    "go.mod",
  })
  local cwd = vim.fn.getcwd()
  if not root or root == cwd or cwd:sub(1, #root + 1) ~= root .. "/" then return "" end
  return vim.fn.fnamemodify(root, ":t")
end

return {
  "nvim-lualine/lualine.nvim",
  event = "VeryLazy",
  opts = {
    options = {
      globalstatus = true,
      component_separators = "",
      section_separators = "",
      disabled_filetypes = { statusline = { "dashboard", "alpha", "oil", "snacks_dashboard" } },
      theme = "auto",
    },
    sections = {
      lualine_a = { "mode" },
      lualine_b = { { "branch", icon = "⎇ " } },
      lualine_c = {
        { project_root, draw_empty = false, padding = { right = 1 } },
        {
          "filename",
          path = 1,
          shorting_target = 50,
          symbols = { modified = "●", readonly = "🔒", unnamed = "[No Name]" },
        },
      },
      lualine_x = { "diagnostics", "diff" },
      lualine_y = {
        {
          function() return require("noice").api.status.command.get() end,
          cond = function() return package.loaded["noice"] and require("noice").api.status.command.has() end,
        },
        {
          -- cmdheight=0 hides vim's native "recording @q" message; surface it
          -- here instead. Zero-width when not recording.
          function()
            local reg = vim.fn.reg_recording()
            return reg ~= "" and "REC @" .. reg or ""
          end,
          color = "WarningMsg", -- semantic hl group: stays correct across themes
        },
      },
      lualine_z = { "progress", "location" },
    },
    extensions = { "oil", "lazy", "mason", "quickfix", "aerial", "nvim-tree" },
  },
}
