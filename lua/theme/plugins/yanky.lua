---@class yanky.Highlights
local M = {}

---@param palette theme.Palette
---@param _ theme.Options
---@return ThemeHighlightGroups
function M.get(palette, _)
  local ret = {
    YankyYanked = { fg = palette.bg, bg = palette.primary, bold = true },
    YankyPut = { fg = palette.bg, bg = palette.primary_bright, bold = true },
  }

  return ret
end

return M
