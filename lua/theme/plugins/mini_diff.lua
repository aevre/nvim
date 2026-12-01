local M = {}

M.url = 'https://github.com/echasnovski/mini.diff'

---@param palette theme.Palette
---@param _ theme.Options
---@return ThemeHighlightGroups
function M.get(palette, _)
  local git = palette.git or {}

  return {
    MiniDiffSignAdd = { fg = git.add or palette.green },
    MiniDiffSignChange = { fg = git.change or palette.yellow or palette.orange },
    MiniDiffSignDelete = { fg = git.delete or palette.red },

    MiniDiffOverAdd = 'DiffAdd',
    MiniDiffOverChange = 'DiffText',
    MiniDiffOverContext = 'DiffChange',
    MiniDiffOverDelete = 'DiffDelete',
  }
end

return M
