local M = {}

M.url = 'https://github.com/folke/lazy.nvim'

---@param palette theme.Palette
---@param opts theme.Options
---@return ThemeHighlightGroups
function M.get(palette, opts)
  opts = opts or {}
  local float_bg = opts.transparent and 'NONE'
    or (palette.float and palette.float.bg or palette.bg_dim)
  local primary = palette.primary or palette.blue
  local primary_fg = palette.primary_fg or primary
  local on_primary = palette.on_primary or palette.bg
  local border_fg = opts.transparent
      and (palette.border_highlight or palette.outline or palette.border)
    or (palette.border_highlight or palette.fg_gutter)

  return {
    LazyNormal = { fg = palette.fg, bg = float_bg },
    LazyBorder = { fg = border_fg, bg = float_bg },
    LazyTitle = { fg = primary_fg, bg = float_bg, bold = true },

    LazyProgressDone = { fg = primary_fg, bold = true },
    LazyProgressTodo = {
      fg = palette.fg_gutter or palette.fg_dark,
      bold = true,
    },

    LazyButton = { fg = palette.fg, bg = palette.bg_highlight },
    LazyButtonActive = { fg = on_primary, bg = primary, bold = true },
    LazySpecial = { fg = palette.teal or palette.cyan },

    LazyH1 = { fg = on_primary, bg = primary, bold = true },
    LazyH2 = { fg = primary_fg, bold = true },
    LazyProp = { fg = palette.fg_muted or palette.comment },
    LazyValue = { fg = palette.green or palette.teal },
    LazyComment = { fg = palette.fg_muted or palette.comment, italic = true },

    LazyCommit = { fg = palette.purple or palette.blue },
    LazyCommitIssue = { fg = palette.pink or palette.red },
    LazyReasonPlugin = { fg = palette.orange or palette.yellow },
    LazyReasonSource = { fg = palette.cyan },
    LazyReasonStart = { fg = palette.green },
  }
end

return M
