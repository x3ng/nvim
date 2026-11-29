-- Single-line breadcrumbs in winbar: path + LSP/Treesitter symbol hierarchy.
local enabled = true

return {
  "Bekaboo/dropbar.nvim",
  event = "VeryLazy",
  keys = {
    {
      "<leader>ub",
      function()
        enabled = not enabled
        local bar = require("dropbar.utils").bar
        for _, win in ipairs(vim.api.nvim_list_wins()) do
          if enabled then
            bar.attach(vim.api.nvim_win_get_buf(win), win)
          elseif vim.wo[win][0].winbar == "%{%v:lua.dropbar()%}" then
            vim.wo[win][0].winbar = ""
          end
        end
        vim.cmd.redrawstatus({ bang = true })
        vim.notify("Breadcrumbs " .. (enabled and "on" or "off"), vim.log.levels.INFO)
      end,
      desc = "Toggle Breadcrumbs",
    },
  },
  opts = function()
    local default_enable = require("dropbar.configs").opts.bar.enable
    return {
      bar = {
        enable = function(buf, win, info)
          if not enabled then return false end
          local b = vim._resolve_bufnr(buf)
          if not vim.api.nvim_buf_is_valid(b) or not vim.api.nvim_win_is_valid(win) then return false end
          if vim.bo[b].buftype ~= "" or vim.api.nvim_win_get_config(win).relative ~= "" then return false end
          return default_enable(buf, win, info)
        end,
      },
    }
  end,
}
