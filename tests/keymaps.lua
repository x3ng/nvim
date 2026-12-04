-- Run after init.lua with isolated XDG_STATE_HOME/XDG_CACHE_HOME.
local function check()
  local function mapping(key, mode)
    return vim.fn.maparg("<leader>" .. key, mode or "n", false, true)
  end
  local function present(key, mode)
    assert(next(mapping(key, mode)), "Missing leader mapping: " .. key)
  end
  -- These actions are conditional in regular editing; check their real hooks.
  require("lazy").load({ plugins = { "nvim-lspconfig", "gitsigns.nvim", "which-key.nvim" } })
  require("plugins.gitsigns").opts.on_attach(vim.api.nvim_get_current_buf())
  local get_client_by_id = vim.lsp.get_client_by_id
  vim.lsp.get_client_by_id = function(id) return id == 1 and { name = "clangd" } or nil end
  for _, group in ipairs({ "UserLspConfig", "UserMarkdownPreview" }) do
    local hooks = vim.api.nvim_get_autocmds({ group = group })
    assert(#hooks == 1)
    hooks[1].callback({ buf = vim.api.nvim_get_current_buf(), data = { client_id = 1 } })
  end
  vim.lsp.get_client_by_id = get_client_by_id
  for _, key in ipairs({
    "ff", "fe", "fE", "fn", "fr", "fp", "bb", "bd", "bs", "bS",
    "sg", "ss", "sS", "sd", "sD", "sc", "sh", "sk", "sm", "sj", "sl", "sq", "s/", "s:",
    "sr", "sw", "sb", "st", "cf", "cd", "ch", "cr", "cp", "hs", "hr", "hp", "hb", "hd",
    "gg", "gG", "gd", "gD", "gH", "?", "uw", "ul", "uc", "uC", "uh", "ub", "ue", "uo",
    "yl", "yc", "nh", "nd", "tf", "th", "tv", "qq", "qs", "qS", "ql", "qd", "w",
  }) do present(key) end
  present("sv", "x")
  present("cf", "x")
  present("yl", "x")
  present("yc", "x")
  for _, mode in ipairs({ "n", "x" }) do
    for _, key in ipairs({ "gy", "gY" }) do
      assert(vim.fn.maparg(key, mode) == "", "Old copy mapping still present: " .. key)
    end
  end

  -- Location yanks: absolute path, with and without code.
  local copy_context = require("config.copy_location")
  local original_buf = vim.api.nvim_get_current_buf()
  local buf = vim.api.nvim_create_buf(true, false)
  vim.api.nvim_buf_set_name(buf, vim.fn.getcwd() .. "/lua/copy context test.lua")
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "local a = 1", "local b = 2", "local c = 3" })
  vim.api.nvim_win_set_buf(0, buf)
  vim.api.nvim_win_set_cursor(0, { 2, 0 })
  local location = vim.fn.getcwd() .. "/lua/copy context test.lua:"
  copy_context.copy_location()
  assert(vim.fn.getreg('"') == location .. "2", vim.fn.getreg('"'))
  copy_context.copy_with_code()
  assert(vim.fn.getreg('"') == "local b = 2\n" .. location .. "2", vim.fn.getreg('"'))
  local function feed(keys)
    vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(keys, true, false, true), "xt", false)
  end
  vim.api.nvim_win_set_cursor(0, { 2, 0 })
  feed("Vj")
  feed(" yl")
  assert(vim.fn.getreg('"') == location .. "2-3", vim.fn.getreg('"'))
  vim.api.nvim_win_set_cursor(0, { 2, 0 })
  feed("Vj")
  feed(" yc")
  assert(vim.fn.getreg('"') == "local b = 2\nlocal c = 3\n" .. location .. "2-3", vim.fn.getreg('"'))
  vim.api.nvim_win_set_buf(0, original_buf)
  vim.api.nvim_buf_delete(buf, { force = true })

  -- Enter inside an empty pair expands to three lines regardless of whether
  -- mini.pairs or a completion plugin installed the <CR> mapping first.
  require("lazy").load({ plugins = { "mini.pairs" } })
  local pair_buf = vim.api.nvim_create_buf(true, false)
  vim.api.nvim_win_set_buf(0, pair_buf)
  vim.bo[pair_buf].filetype = "cpp"
  vim.api.nvim_buf_set_lines(pair_buf, 0, -1, false, { "{}" })
  vim.api.nvim_win_set_cursor(0, { 1, 1 })
  feed("i<CR><Esc>")
  assert(
    vim.deep_equal(vim.api.nvim_buf_get_lines(pair_buf, 0, -1, false), { "{", "", "}" }),
    "Empty pair did not expand into three lines"
  )
  vim.api.nvim_win_set_buf(0, original_buf)
  vim.api.nvim_buf_delete(pair_buf, { force = true })

  for _, key in ipairs({
    "fb", "ce", "fg", "fs", "fS", "fd", "fD", "fc", "fh", "fk", "fm", "fj", "fl", "fq", "f/", "f:",
    "df", "lr", "mp", ".", "S", "nm", "nc", "us",
  }) do assert(not next(mapping(key)), "Old mapping still present: " .. key) end

  -- Verify callback dispatch without launching external processes or picker UI.
  local original = Snacks
  local called = {}
  local ok, err = pcall(function()
    _G.Snacks = { picker = {} }
    for _, source in ipairs({
      "buffers", "grep", "commands", "help", "diagnostics", "diagnostics_buffer", "lsp_symbols",
      "lsp_workspace_symbols", "keymaps", "marks", "jumps", "loclist", "qflist", "search_history", "command_history",
      "lsp_definitions", "lsp_declarations", "lsp_references", "lsp_implementations", "lsp_type_definitions",
    }) do
      Snacks.picker[source] = function() called[#called + 1] = source end
    end
    for _, key in ipairs({ "bb", "sg", "sc", "sh", "sd", "sD", "ss", "sS", "sk", "sm", "sj", "sl", "sq", "s/", "s:" }) do
      mapping(key).callback()
    end
    for _, lhs in ipairs({ "gd", "gD", "grr", "gri", "grt" }) do
      vim.fn.maparg(lhs, "n", false, true).callback()
    end
    assert(vim.deep_equal(called, {
      "buffers", "grep", "commands", "help", "diagnostics", "diagnostics_buffer", "lsp_symbols",
      "lsp_workspace_symbols", "keymaps", "marks", "jumps", "loclist", "qflist", "search_history", "command_history",
      "lsp_definitions", "lsp_declarations", "lsp_references", "lsp_implementations", "lsp_type_definitions",
    }))
  end)
  _G.Snacks = original
  assert(ok, err)

  -- A complete action must not also be a prefix for another action.
  for _, mode in ipairs({ "n", "x", "o" }) do
    local keys = {}
    for _, maps in ipairs({ vim.api.nvim_get_keymap(mode), vim.api.nvim_buf_get_keymap(0, mode) }) do
      for _, map in ipairs(maps) do
        if map.lhs:sub(1, 1) == " " then keys[map.lhs] = true end
      end
    end
    for first in pairs(keys) do
      for second in pairs(keys) do
        assert(first == second or second:sub(1, #first) ~= first, "Action is also a prefix: " .. first .. " / " .. second)
      end
    end
  end
  print("Leader mapping checks passed")
end
local ok, err = xpcall(check, debug.traceback)
if not ok then
  io.stderr:write(err .. "\n")
  vim.cmd("cquit 1")
else
  vim.cmd("qa!")
end
