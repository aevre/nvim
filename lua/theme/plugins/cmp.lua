local M = {}

M.url = 'https://github.com/hrsh7th/nvim-cmp'

---@param palette theme.Palette
---@param opts theme.Options
---@return ThemeHighlightGroups
function M.get(palette, opts)
  opts = opts or {}
  local bg = opts.transparent and 'NONE'
    or (palette.float and palette.float.bg or palette.bg_dim)
  local accent = palette.primary_bright or palette.primary_fg or palette.primary
  local border_fg = palette.border_highlight
    or palette.outline
    or palette.border
  local groups = {
    CmpPmenu = { fg = palette.fg, bg = bg },
    CmpPmenuBorder = {
      fg = border_fg,
      bg = bg,
    },
    CmpSel = {
      fg = accent,
      bg = palette.selection or palette.bg_highlight,
      bold = true,
    },
    CmpDoc = { fg = palette.fg, bg = bg },
    CmpDocBorder = {
      fg = border_fg,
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
      fg = palette.comment or palette.fg_gutter,
      italic = true,
    },
  }
  require('theme.kinds').kinds(groups, 'CmpItemKind%s')
  return groups
end

return M
