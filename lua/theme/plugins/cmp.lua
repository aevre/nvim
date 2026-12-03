local M = {}

M.url = 'https://github.com/hrsh7th/nvim-cmp'

---@param palette theme.Palette
---@param opts theme.Options
---@return ThemeHighlightGroups
function M.get(palette, opts)
  local bg = opts.transparent and 'NONE'
    or (palette.bg_highlight or palette.bg_dim)
  local accent = palette.primary_bright or palette.primary or palette.blue
  local groups = {
    CmpPmenu = { fg = palette.fg, bg = bg },
    CmpPmenuBorder = {
      fg = palette.border_highlight or palette.border,
      bg = bg,
    },
    CmpSel = {
      fg = accent,
      bg = palette.selection or palette.bg_highlight,
      bold = true,
    },
    CmpDoc = { fg = palette.fg, bg = bg },
    CmpDocBorder = {
      fg = palette.border_highlight or palette.border,
      bg = bg,
    },
    CmpItemAbbr = { fg = palette.fg },
    CmpItemAbbrMatch = { fg = accent, bold = true },
    CmpItemAbbrDeprecated = {
      fg = palette.fg_gutter,
      strikethrough = true,
    },
    CmpItemMenu = { fg = palette.fg_muted or palette.comment },
    CmpItemKindDefault = { fg = palette.fg_muted or palette.comment },
    CmpGhostText = {
      fg = palette.fg_gutter or palette.comment,
      italic = true,
    },
  }
  require('theme.kinds').kinds(groups, 'CmpItemKind%s')
  return groups
end

return M
