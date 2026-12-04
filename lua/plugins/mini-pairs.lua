-- Auto-close brackets/quotes while typing.
-- mini.pairs does map <CR> (to expand an empty pair into three lines), but the
-- deterministic <CR> used by this config is defined in config/keymaps.lua so
-- blink.cmp's completion keymap cannot shadow it depending on load order.
return {
  "nvim-mini/mini.pairs",
  event = "InsertEnter",
  opts = {},
}
