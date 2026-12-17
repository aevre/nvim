---@class yanky.Highlights
local M = {}

---@param palette theme.Palette
---@param _ theme.Options
---@return ThemeHighlightGroups
function M.get(palette, _)
  local on_primary = palette.on_primary or palette.bg
  local on_bright = (palette.on and palette.on.primary_bright) or on_primary
  return {
    YankyYanked = { fg = on_primary, bg = palette.primary, bold = true },
    YankyPut = {
      fg = on_bright,
      bg = palette.primary_bright or palette.primary,
      bold = true,
    },
  }
end

return M
