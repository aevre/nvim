local M = {}

M.url = 'https://github.com/aevre/jump.nvim'

---@param palette theme.Palette
---@return ThemeHighlightGroups
function M.get(palette)
  local label_bg = palette.pink or palette.primary or palette.blue
  local label_fg = (palette.pink and palette.on and palette.on.pink)
    or palette.on_primary
    or palette.bg

  return {
    JumpSearchLabel = { fg = label_fg, bg = label_bg, bold = true },
    JumpBackdrop = { fg = palette.fg_gutter or palette.comment },
  }
end

return M
