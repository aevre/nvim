local M = {}

---@param palette theme.Palette
---@param opts theme.Options
---@return ThemeHighlightGroups
function M.get(palette, opts)
  local bg = opts.transparent and 'NONE' or palette.float.bg
  return {
    TaskNormal = { fg = palette.fg, bg = bg },
    TaskBorder = {
      fg = palette.border_highlight or palette.float.border,
      bg = bg,
    },
    TaskTitle = {
      fg = palette.primary_bright or palette.blue,
      bg = bg,
      bold = true,
    },
    TaskFooter = { fg = palette.fg_muted, bg = bg },
    TaskRunning = { fg = palette.blue, bg = bg },
    TaskSuccess = { fg = palette.green, bg = bg },
    TaskFailure = { fg = palette.red, bg = bg },
    TaskLogError = { fg = palette.diag.error },
    TaskLogWarning = { fg = palette.diag.warn },
  }
end

return M
