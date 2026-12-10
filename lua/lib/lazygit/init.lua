local config = require('lib.lazygit.config')
local env = require('lib.lazygit.env')
local theme = require('lib.lazygit.theme')

---@class lib.lazygit.Api
---@overload fun(opts?: lib.lazygit.Config): lib.terminal?
---@type lib.lazygit.Api
---@diagnostic disable-next-line: missing-fields
local M = setmetatable({}, {
  __call = function(t, ...)
    return t.open(...)
  end,
})

M.meta = {
  desc = 'Open LazyGit in a float, auto-configure colorscheme and integration with Neovim',
}

local dirty = true
local last_theme

vim.api.nvim_create_autocmd({ 'ColorScheme', 'User' }, {
  pattern = { '*', 'ThemeApply' },
  callback = function()
    dirty = true
  end,
})

---@param opts? lib.lazygit.Config
---@return lib.lazygit.Api
function M.setup(opts)
  config.setup(opts)
  return M
end

---@param opts lib.lazygit.Config
local function update(opts)
  theme.write(opts)
  last_theme = {
    theme_path = opts.theme_path,
    theme = opts.theme,
    config = opts.config,
  }
  dirty = false
end

---@param opts? lib.lazygit.Config
---@return lib.terminal?
function M.open(opts)
  local resolved = config.resolve(opts)
  local args = vim.deepcopy(resolved.args or {})
  local cmd = { 'lazygit' }
  vim.list_extend(cmd, args)

  if resolved.configure then
    if
      dirty
      or not vim.deep_equal(last_theme, {
        theme_path = resolved.theme_path,
        theme = resolved.theme,
        config = resolved.config,
      })
    then
      update(resolved)
    end
    env.setup(resolved)
  end

  return require('lib.terminal').open(cmd, resolved)
end

---@param opts? lib.lazygit.Config
---@return lib.terminal?
function M.log(opts)
  local resolved = vim.deepcopy(opts or {})
  resolved.args = resolved.args or { 'log' }
  return M.open(resolved)
end

---@param opts? lib.lazygit.Config
---@return lib.terminal?
function M.log_file(opts)
  local file = vim.api.nvim_buf_get_name(0)
  if file == '' then
    vim.notify(
      'Cannot show LazyGit file log for an unnamed buffer',
      vim.log.levels.WARN
    )
    return nil
  end
  local resolved = vim.deepcopy(opts or {})
  resolved.args = vim.list_extend(resolved.args or {}, { '-f', file })
  resolved.cwd = vim.fn.fnamemodify(file, ':h')

  return M.open(resolved)
end

return M
