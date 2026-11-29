-- Theme specs share opaque defaults; selection/persistence lives in config.theme.
return {
  {
    -- each flavour is its own colorscheme: catppuccin-mocha/-macchiato/-frappe/-latte
    "catppuccin/nvim",
    name = "catppuccin",
    lazy = true,
    opts = {},
  },
  {
    -- light/dark follows 'background'
    "ellisonleao/gruvbox.nvim",
    lazy = true,
    opts = {},
  },
  {
    -- warmer, lower-glare palette than classic gruvbox; dark charcoal (#1d2021)
    "sainnhe/gruvbox-material",
    lazy = true,
    config = function()
      vim.g.gruvbox_material_background = "hard"
      vim.g.gruvbox_material_better_performance = 1
    end,
  },
  {
    -- kanagawa-dragon is neutral charcoal ink (#181616, no blue tint); -wave/-lotus also available
    "rebelot/kanagawa.nvim",
    lazy = true,
    opts = {},
  },
  {
    -- balanced low-glare dark slate; light/dark follows 'background'
    "neanias/everforest-nvim",
    name = "everforest",
    lazy = true,
    config = function()
      require("everforest").setup({ background = "hard" })
    end,
  },
  {
    -- each style is its own colorscheme: tokyonight-storm/-moon/-night/-day
    "folke/tokyonight.nvim",
    lazy = true,
    opts = {},
  },
  {
    -- pure neutral dark gray (#1f1f1f, R=G=B) with crisp C++ syntax contrast
    "Mofiqul/vscode.nvim",
    lazy = true,
    opts = {
      style = "dark",
      transparent = false,
      italic_comments = true,
    },
  },
}
