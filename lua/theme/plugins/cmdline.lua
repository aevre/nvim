local M = {}

---@param palette theme.Palette
---@param opts theme.Options
---@return ThemeHighlightGroups
function M.get(palette, opts)
  opts = opts or {}
  local float_bg = opts.transparent and 'NONE'
    or (palette.float and palette.float.bg or palette.bg_dim)
  local border = palette.border_highlight
    or palette.outline
    or palette.border
    or palette.fg_gutter
  local primary_fg = palette.primary_bright
    or palette.primary_fg
    or palette.primary

  return {
    CmdlineNormal = { fg = palette.fg, bg = float_bg },
    CmdlineBorder = { fg = border, bg = float_bg },
    CmdlineTitle = {
      fg = primary_fg,
      bg = float_bg,
      bold = true,
    },
    CmdlineIcon = { fg = primary_fg },
    CmdlinePum = { link = 'Pmenu' },
    CmdlineSearchCount = { fg = palette.orange or palette.peach, bold = true },
    CmdlineSearchCountCurrent = {
      fg = primary_fg,
      bold = true,
    },
  }
end

return M
