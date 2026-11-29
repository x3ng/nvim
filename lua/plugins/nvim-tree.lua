return {
  "nvim-tree/nvim-tree.lua",
  dependencies = {
    { "nvim-tree/nvim-web-devicons", lazy = true },
  },
  cmd = { "NvimTreeToggle", "NvimTreeFocus", "NvimTreeFindFile" },
  keys = {
    { "<leader>ue", "<cmd>NvimTreeToggle<cr>", desc = "Toggle Explorer Sidebar" },
  },
  opts = function()
    local api = require("nvim-tree.api")
    return {
      disable_netrw = false,
      hijack_netrw = false,
      sync_root_with_cwd = true,
      update_focused_file = { enable = true },
      view = {
        side = "left",
        width = 26,
        preserve_window_proportions = true,
      },
      renderer = {
        root_folder_label = ":t",
        indent_markers = { enable = true },
        icons = {
          git_placement = "after",
        },
      },
      diagnostics = {
        enable = true,
        show_on_dirs = true,
      },
      filters = {
        git_ignored = false,
        custom = { "^\\.git$" },
      },
      on_attach = function(bufnr)
        api.config.mappings.default_on_attach(bufnr)
        local map = function(lhs, rhs, desc)
          vim.keymap.set("n", lhs, rhs, { buffer = bufnr, noremap = true, silent = true, nowait = true, desc = "nvim-tree: " .. desc })
        end
        map("l", api.node.open.edit, "Open")
        map("h", api.node.navigate.parent_close, "Close Directory")
      end,
    }
  end,
}
