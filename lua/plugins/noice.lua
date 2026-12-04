-- Overlay the bottom statusline while typing instead of reserving a command row.
-- Blink handles cmdline completion; Snacks renders notifications.
return {
  "folke/noice.nvim",
  lazy = false,
  dependencies = { "MunifTanjim/nui.nvim" },
  init = function()
    -- `cmdline_output` is a split, and Noice's `replace` option only applies to
    -- notification backends. Shell output therefore piles up in the split until
    -- dismissed. Drop the previous live shell messages before a new `:!` run;
    -- Noice's history (`:Noice history`) still keeps every run.
    vim.api.nvim_create_autocmd("CmdlineLeave", {
      group = vim.api.nvim_create_augroup("UserNoiceShellOutput", { clear = true }),
      desc = "Replace live shell output, keep Noice history",
      callback = function()
        if not vim.fn.getcmdline():match("^%s*!") then return end
        for _, entry in ipairs(require("noice.view")._views) do
          if entry.opts.view == "cmdline_output" then
            entry.view:dismiss()
            entry.view:display()
          end
        end
      end,
    })
  end,
  opts = {
    -- Noice's native cmdline: a floating popup, so the statusline stays put.
    -- Keep search on the classic bottom line to avoid moving the eye mid-screen.
    presets = { bottom_search = true },
    cmdline = { enabled = true, view = "cmdline_popup" },
    messages = {
      view = "mini",
      view_error = "cmdline_output",
      view_warn = "notify",
      view_history = "messages",
    },
    views = {
      notify = { backend = "snacks" },
      cmdline = {
        position = { row = "100%", col = 0 },
        size = { width = "100%", height = 1 },
        border = { style = "none", padding = { 0, 0 } },
        win_options = { winblend = 0, wrap = false },
      },
      -- All output views inherit the editor's live theme groups.
      split = {
        size = "25%",
        enter = false,
        win_options = {
          winhighlight = {
            Normal = "Normal",
            NormalNC = "NormalNC",
            FloatBorder = "WinSeparator",
          },
        },
      },
      -- Shell output can arrive in chunks. Avoid repeating metadata/commands
      -- between chunks; keep the detailed format available in message history.
      cmdline_output = { format = { "{message}" }, enter = false },
      -- Only an explicit history command should move focus to messages.
      messages = { enter = true },
      mini = { timeout = 2500, focusable = false },
    },
    routes = {
      {
        filter = { event = "msg_show", error = true },
        view = "cmdline_output",
        opts = { merge = true, title = "Messages" },
      },
      -- Shell output stays readable even when delivered in short chunks.
      {
        filter = { event = "msg_show", kind = { "shell_out", "shell_err" } },
        view = "cmdline_output",
        opts = { merge = true, title = "Messages" },
      },
      -- Keep substantial output; routine editing/save reports use mini instead.
      {
        filter = {
          event = "msg_show",
          min_height = 4,
          ["not"] = {
            any = {
              { kind = { "confirm", "confirm_sub", "number_prompt", "return_prompt", "search_count" } },
              { error = true },
              { warning = true },
            },
          },
        },
        view = "cmdline_output",
        opts = { merge = true, title = "Messages" },
      },
    },
    -- Noice owns routing/history; use Snacks directly as the display backend,
    -- rather than forwarding through vim.notify (which would recurse).
    notify = { enabled = true },
    commands = {
      history = {
        filter = { any = { { event = "notify" }, { event = "msg_show" }, { event = "lsp", kind = "message" } } },
      },
    },
    popupmenu = { enabled = false },
    lsp = {
      progress = { enabled = false },
      hover = { enabled = false },
      signature = { enabled = false },
      message = { enabled = false },
    },
  },
  keys = {
    { "<leader>nh", "<cmd>Noice snacks<cr>", desc = "Message & Notification History" },
    { "<leader>nd", function()
      require("noice").cmd("dismiss")
      Snacks.notifier.hide()
    end, desc = "Dismiss Messages & Notifications" },
  },
}
