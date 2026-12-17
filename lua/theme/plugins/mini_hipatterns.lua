local M = {}

M.url = 'https://github.com/echasnovski/mini.hipatterns'

---@param palette theme.Palette
---@param _ theme.Options
---@return ThemeHighlightGroups
function M.get(palette, _)
  local diag = palette.diag or {}
  local on = palette.on or {}
  local on_err = on.error or palette.on_primary or palette.bg
  local on_warn = on.yellow or palette.on_primary or palette.bg
  local on_hint = on.teal or palette.on_primary or palette.bg
  local on_info = palette.on_primary or palette.bg

  return {
    MiniHipatternsFixme = {
      fg = on_err,
      bg = diag.error or palette.red,
      bold = true,
    },
    MiniHipatternsHack = {
      fg = on_warn,
      bg = diag.warn or palette.yellow or palette.orange,
      bold = true,
    },
    MiniHipatternsNote = {
      fg = on_hint,
      bg = diag.hint or palette.teal or palette.cyan,
      bold = true,
    },
    MiniHipatternsTodo = {
      fg = on_info,
      bg = diag.info or palette.primary or palette.blue,
      bold = true,
    },
  }
end

return M
