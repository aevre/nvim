---@class lib.lazygit.Configuration
local M = {}

---@type lib.lazygit.Config
local defaults = {
  configure = true,
  config = {
    os = { editPreset = 'nvim-remote' },
    gui = { nerdFontsVersion = '3' },
  },
  theme_path = vim.fs.normalize(
    vim.fn.stdpath('cache') .. '/lazygit-theme.yml'
  ),
  theme = {
    [241] = { fg = 'Special' },
    activeBorderColor = { fg = 'MatchParen', bold = true },
    cherryPickedCommitBgColor = { fg = 'Identifier' },
    cherryPickedCommitFgColor = { fg = 'Function' },
    defaultFgColor = { fg = 'Normal' },
    inactiveBorderColor = { fg = 'FloatBorder' },
    optionsTextColor = { fg = 'Function' },
    searchingActiveBorderColor = { fg = 'MatchParen', bold = true },
    selectedLineBgColor = { bg = 'Visual' },
    unstagedChangesColor = { fg = 'DiagnosticError' },
  },
  win = {
    backdrop = false,
  },
}

---@type lib.lazygit.Config
local config = {}

---@param opts? lib.lazygit.Config
---@return lib.lazygit.Config
function M.resolve(opts)
  local resolved = vim.tbl_deep_extend(
    'force',
    vim.deepcopy(defaults),
    vim.deepcopy(config),
    vim.deepcopy(opts or {})
  )
  ---@cast resolved lib.lazygit.Config
  return resolved
end

---@param opts? lib.lazygit.Config
function M.setup(opts)
  config = vim.tbl_deep_extend('force', config, vim.deepcopy(opts or {}))
end

return M
