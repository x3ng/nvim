vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<cr>", { desc = "Clear Highlight", silent = true })

if not vim.g.vscode then
  -- ── Editing ───────────────────────────────────────────────────────────────
  -- <CR> between an empty pair ({}, (), []) expands it into three lines with
  -- the cursor on the middle one. mini.pairs can do this on its own, but only
  -- when its own <CR> mapping is the one that runs. blink.cmp installs a
  -- buffer-local <CR> and snapshots the global mapping as its fallback, so the
  -- observed behaviour depended on plugin load order (three lines vs. two).
  -- Defining <CR> at startup makes it deterministic: mini.pairs deliberately
  -- skips creating its <CR> mapping when one already exists.
  vim.keymap.set("i", "<CR>", function()
    local ok, mini_pairs = pcall(require, "mini.pairs")
    if ok then
      local keys = mini_pairs.cr()
      if keys ~= "\r" then return keys end
    end
    return "\r"
  end, { expr = true, replace_keycodes = false, desc = "Newline / expand empty pair" })

  -- ── Buffer navigation ──────────────────────────────────────────────────────
  vim.keymap.set("n", "]b", "<cmd>bnext<CR>", { desc = "Next buffer", silent = true })
  vim.keymap.set("n", "[b", "<cmd>bprev<CR>", { desc = "Prev buffer", silent = true })

  -- Move by screen line through soft-wrapped text; counts keep line jumps.
  vim.keymap.set({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { desc = "Down", expr = true, silent = true })
  vim.keymap.set({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { desc = "Up", expr = true, silent = true })

  -- ── Window navigation ──────────────────────────────────────────────────────
  vim.keymap.set("n", "<C-h>", "<C-w>h", { desc = "Window left", silent = true })
  vim.keymap.set("n", "<C-j>", "<C-w>j", { desc = "Window down", silent = true })
  vim.keymap.set("n", "<C-k>", "<C-w>k", { desc = "Window up", silent = true })
  vim.keymap.set("n", "<C-l>", "<C-w>l", { desc = "Window right", silent = true })

  vim.keymap.set("n", "<M-h>", "<cmd>vertical resize -5<cr>", { desc = "Decrease window width" })
  vim.keymap.set("n", "<M-l>", "<cmd>vertical resize +5<cr>", { desc = "Increase window width" })
  vim.keymap.set("n", "<M-j>", "<cmd>resize +2<cr>", { desc = "Increase window height" })
  vim.keymap.set("n", "<M-k>", "<cmd>resize -2<cr>", { desc = "Decrease window height" })

  -- ── Basic editing ──────────────────────────────────────────────────────────
  vim.keymap.set("n", "<leader>w", "<cmd>w<cr>", { desc = "Save", silent = true })
  vim.keymap.set("n", "<leader>qq", "<cmd>qa<cr>", { desc = "Quit All", silent = true })
  vim.keymap.set("n", "<leader>fn", "<cmd>enew<cr>", { desc = "New File", silent = true })

  -- ── UI toggles ─────────────────────────────────────────────────────────────
  -- `<leader>uh` (inlay hints) belongs to the LSP layer; see config/lsp/ui.lua
  vim.keymap.set("n", "<leader>uw", function() vim.wo.wrap = not vim.wo.wrap end, { desc = "Toggle Wrap" })
  vim.keymap.set("n", "<leader>ul", function() vim.wo.relativenumber = not vim.wo.relativenumber end, { desc = "Toggle Relative Number" })
  vim.keymap.set("n", "<leader>uc", function() vim.wo.cursorline = not vim.wo.cursorline end, { desc = "Toggle Cursorline" })
end
