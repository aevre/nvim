local M = {}

M.url = 'https://github.com/folke/flash.nvim'

---@param palette theme.Palette
---@param opts theme.Options
---@return ThemeHighlightGroups
function M.get(palette, opts)
  opts = opts or {}
  local primary = palette.primary or palette.blue
  local on_primary = palette.on_primary or palette.bg
  local label_bg = palette.pink or palette.red
  local label_fg = (palette.on and palette.on.pink) or on_primary

  return {
    FlashBackdrop = { fg = palette.fg_gutter or palette.comment },
    FlashLabel = { fg = label_fg, bg = label_bg, bold = true },
    FlashMatch = { fg = palette.fg, bg = palette.selection },
    FlashCurrent = { fg = on_primary, bg = primary, bold = true },
    FlashPrompt = {
      fg = palette.fg,
      bg = opts.transparent and 'NONE' or palette.bg_dim,
    },
    FlashPromptIcon = {
      fg = palette.primary_fg or primary,
      bold = true,
    },
  }
end

return M
