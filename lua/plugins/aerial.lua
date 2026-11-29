return {
  "stevearc/aerial.nvim",
  cmd = { "AerialToggle", "AerialOpen", "AerialClose", "AerialInfo" },
  keys = {
    { "<leader>uo", "<cmd>AerialToggle right<cr>", desc = "Toggle Symbols Outline" },
  },
  opts = {
    backends = { "lsp", "treesitter", "markdown", "man" },
    layout = {
      default_direction = "right",
      placement = "edge",
      min_width = 30,
      max_width = { 42, 0.3 },
    },
    attach_mode = "global",
    nerd_font = true,
    show_guides = true,
    -- Include fields/constants alongside classes and methods so C++ structs/classes
    -- show their full layout and can be collapsed/expanded in the outline tree.
    filter_kind = {
      "Class",
      "Constant",
      "Constructor",
      "Enum",
      "EnumMember",
      "Field",
      "Function",
      "Interface",
      "Method",
      "Module",
      "Namespace",
      "Property",
      "Struct",
      "TypeParameter",
    },
    keymaps = {
      ["h"] = "actions.tree_close",
      ["l"] = "actions.tree_open",
      ["H"] = "actions.tree_close_all",
      ["L"] = "actions.tree_open_all",
    },
  },
}
