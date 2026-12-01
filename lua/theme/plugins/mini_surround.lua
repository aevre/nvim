local M = {}

M.url = 'https://github.com/echasnovski/mini.surround'

---@param palette theme.Palette
---@param _ theme.Options
---@return ThemeHighlightGroups
function M.get(palette, _)
  local primary = palette.primary or palette.blue

  return {
    MiniSurround = { fg = palette.bg, bg = primary, bold = true },
    MiniSurroundPrompt = { fg = primary, bold = true },
  }
end

return M
