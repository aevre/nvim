local M = {}

M.url = 'https://github.com/MagicDuck/grug-far.nvim'

---@param palette theme.Palette
---@param _ theme.Options
---@return ThemeHighlightGroups
function M.get(palette, _)
  local primary_fg = palette.primary_fg or palette.primary or palette.blue
  local git = palette.git or {}
  local on = palette.on or {}
  local on_match = on.pink or palette.on_primary or palette.bg
  local on_add = on.green or palette.on_primary or palette.bg
  local on_del = on.error or palette.on_primary or palette.bg

  return {
    GrugFarHelpHeader = { fg = palette.fg_muted or palette.comment },
    GrugFarHelpHeaderKey = { fg = primary_fg, bold = true },

    GrugFarInputLabel = { fg = primary_fg, bold = true },
    GrugFarInputPlaceholder = { fg = palette.fg_gutter or palette.fg_dark },

    GrugFarResultsHeader = {
      fg = palette.yellow or palette.orange,
      bold = true,
    },
    GrugFarResultsStats = { fg = primary_fg },
    GrugFarResultsLineNo = { fg = palette.fg_gutter or palette.fg_dark },
    GrugFarResultsLineColumn = { fg = palette.fg_gutter or palette.fg_dark },
    GrugFarResultsPath = { fg = palette.fg, bold = true },

    GrugFarResultsChangeIndicator = { fg = git.change or palette.yellow },

    GrugFarResultsMatch = {
      fg = on_match,
      bg = palette.pink or palette.red,
      bold = true,
    },
    GrugFarResultsMatchAdded = {
      fg = on_add,
      bg = git.add or palette.green,
      bold = true,
    },
    GrugFarResultsMatchRemoved = {
      fg = on_del,
      bg = git.delete or palette.red,
      bold = true,
    },
  }
end

return M
