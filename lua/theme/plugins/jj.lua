local M = {}

---@param palette theme.Palette
---@param _ theme.Options
---@return ThemeHighlightGroups
function M.get(palette, _)
  local git = palette.git or {}

  return {
    JJLogSelectedHlGroup = { bg = palette.selection },
    JJLogSpecialModeTargetHlGroup = {
      fg = palette.primary_bright or palette.primary,
      bold = true,
    },
    Changed = { fg = git.change or palette.yellow },
    Removed = { fg = git.delete or palette.red },
    jjRenamed = { fg = git.change or palette.blue },
  }
end

return M
