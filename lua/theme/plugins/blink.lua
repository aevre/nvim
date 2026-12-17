local M = {}

M.url = 'https://github.com/Saghen/blink.cmp'

---@param palette theme.Palette
---@param opts theme.Options
---@return ThemeHighlightGroups
function M.get(palette, opts)
  opts = opts or {}
  local float_bg = opts.transparent and 'NONE'
    or (palette.float and palette.float.bg or palette.bg_dim)
  local primary = palette.primary_fg or palette.primary or palette.blue
  local primary_bright = palette.primary_bright or primary
  local border_fg = palette.border_highlight
    or palette.outline
    or palette.border

  local ret = {
    BlinkCmpMenu = { fg = palette.fg, bg = float_bg },
    BlinkCmpMenuBorder = {
      fg = border_fg,
      bg = float_bg,
    },
    BlinkCmpMenuSelection = {
      fg = primary_bright,
      bg = palette.selection or palette.bg_highlight,
      bold = true,
    },
    BlinkCmpLabel = { fg = palette.fg },
    BlinkCmpLabelMatch = { fg = primary_bright, bold = true },
    BlinkCmpLabelDeprecated = { fg = palette.fg_gutter, strikethrough = true },
    BlinkCmpLabelDetail = { fg = palette.fg_muted or palette.comment },
    BlinkCmpLabelDescription = { fg = palette.fg_muted or palette.comment },
    BlinkCmpDoc = { fg = palette.fg, bg = float_bg },
    BlinkCmpDocBorder = {
      fg = border_fg,
      bg = float_bg,
    },
    BlinkCmpDocSeparator = {
      fg = palette.outline or palette.fg_gutter,
      bg = float_bg,
    },
    BlinkCmpDocCursorLine = { bg = palette.cursor_line or palette.bg_highlight },
    BlinkCmpSignatureHelp = { fg = palette.fg, bg = float_bg },
    BlinkCmpSignatureHelpBorder = {
      fg = border_fg,
      bg = float_bg,
    },
    BlinkCmpSignatureHelpActiveParameter = {
      fg = primary_bright,
      bg = palette.selection or palette.bg_highlight,
      bold = true,
    },
    BlinkCmpGhostText = {
      fg = palette.comment or palette.fg_gutter,
      italic = true,
    },
    BlinkCmpScrollBarThumb = { bg = palette.fg_gutter },
    BlinkCmpScrollBarGutter = { bg = float_bg },
    BlinkCmpKindCodeium = { fg = palette.teal or palette.cyan },
    BlinkCmpKindCopilot = { fg = palette.teal or palette.cyan },
    BlinkCmpKindSupermaven = { fg = palette.teal or palette.cyan },
    BlinkCmpKindTabNine = { fg = palette.teal or palette.cyan },
    BlinkCmpKindDefault = { fg = palette.fg_muted or palette.comment },
  }

  if package.loaded['theme.kinds'] or pcall(require, 'theme.kinds') then
    require('theme.kinds').kinds(ret, 'BlinkCmpKind%s')
  end

  return ret
end

return M
