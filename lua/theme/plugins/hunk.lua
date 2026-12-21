local M = {}

---@param palette theme.Palette
---@param _ theme.Options
---@return ThemeHighlightGroups
function M.get(palette, _)
  local git = palette.git or {}
  local diff = palette.diff or {}
  local diag = palette.diag or {}

  return {
    HunkTreeFileAdded = { fg = git.add or palette.green },
    HunkTreeFileDeleted = { fg = git.delete or palette.red },
    HunkTreeFileModified = { fg = git.change or palette.yellow },
    HunkTreeDir = { fg = palette.blue },
    HunkTreeDirIcon = { fg = palette.blue },
    HunkTreeSelectionIcon = { fg = palette.primary },
    HunkSignAdd = { fg = git.add or palette.green },
    HunkSignDelete = { fg = git.delete or palette.red },
    HunkDiffDeleteDim = { fg = palette.fg_gutter, bg = diff.delete },
    HunkHelpTitle = { fg = palette.primary, bold = true },
    HunkHelpCommandName = { fg = diag.info or palette.cyan },
  }
end

return M
