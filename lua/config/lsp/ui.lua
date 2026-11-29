local M = {}

function M.setup()
  -- Diagnostic display
  vim.diagnostic.config({
    virtual_text = {
      spacing = 4,
      source = "if_many",
      prefix = "●",
    },
    signs = {
      text = {
        [vim.diagnostic.severity.ERROR] = " ",
        [vim.diagnostic.severity.WARN] = " ",
        [vim.diagnostic.severity.HINT] = " ",
        [vim.diagnostic.severity.INFO] = " ",
      },
    },
    underline = true,
    update_in_insert = false,
    severity_sort = true,
    -- show the diagnostic in a float while jumping with ]d/[d
    jump = {
      on_jump = function(_, bufnr)
        vim.diagnostic.open_float({ bufnr = bufnr, scope = "cursor", focus = false })
      end,
    },
    -- no `float.border`: 'winborder' is set globally in config/options.lua
  })

  -- Inlay hints (Neovim 0.11+), on by default; <leader>uh toggles per buffer
  vim.lsp.inlay_hint.enable(true)

  -- LSP keymaps
  vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("UserLspConfig", { clear = true }),
    callback = function(ev)
      local buf = ev.buf
      local function map(lhs, rhs, desc)
        vim.keymap.set("n", lhs, rhs, { buffer = buf, silent = true, desc = desc })
      end

      -- Neovim 0.12 maps these itself, so they are intentionally NOT redefined:
      --   K      hover                 (buffer-local, on attach)
      --   <C-s>  signature help        (insert mode, global)
      --   gO     document symbols      (global)
      --   gra grn grx                  code action / rename / codelens
      --   ]d [d  diagnostics, ]w [w    with the `jump.on_jump` float above
      -- `gr`/`gi` used to be shadowed here by a global reference/implementation
      -- map, which killed the whole `gr*` family — only map the full `grr`/`gri`/`grt`.
      map("gd", function() Snacks.picker.lsp_definitions() end, "Goto Definition")
      map("gD", function() Snacks.picker.lsp_declarations() end, "Goto Declaration")
      map("grr", function() Snacks.picker.lsp_references() end, "References")
      map("gri", function() Snacks.picker.lsp_implementations() end, "Goto Implementation")
      map("grt", function() Snacks.picker.lsp_type_definitions() end, "Goto Type Definition")

      local client = ev.data and vim.lsp.get_client_by_id(ev.data.client_id)
      if client and client.name == "clangd" then
        map("<leader>ch", "<cmd>LspClangdSwitchSourceHeader<cr>", "Switch Source/Header")
      end

      map("<leader>cd", function() vim.diagnostic.open_float({ scope = "cursor" }) end, "Diagnostics Float")

      -- formatting is owned by conform (<leader>cf); calling
      -- vim.lsp.buf.format here would silently bypass it
      map("<leader>uh", function()
        local on = not vim.lsp.inlay_hint.is_enabled({ bufnr = buf })
        vim.lsp.inlay_hint.enable(on, { bufnr = buf })
        vim.notify("Inlay hints " .. (on and "on" or "off"), vim.log.levels.INFO)
      end, "Toggle Inlay Hints")

      -- `vim.lsp.buf.restart()` does not exist anymore; `:lsp restart` is the
      -- built-in replacement (nvim-lspconfig's :LspRestart defers to it too)
      map("<leader>cr", "<cmd>lsp restart<cr>", "Restart LSP")
    end,
  })
end

return M
