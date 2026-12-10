local M = {}

local health = vim.health
local start = health.start or health.report_start
local ok = health.ok or health.report_ok
local error = health.error or health.report_error

local function module(name)
  local loaded = pcall(require, name)
  if loaded then
    ok(('Module `%s` is available'):format(name))
  else
    error(('Module `%s` is required'):format(name))
  end
end

function M.check()
  start('lazygit.nvim')
  if vim.fn.has('nvim-0.13') == 1 then
    ok('Neovim 0.13+ is available')
  else
    error('Neovim 0.13+ is required')
  end

  module('lib.terminal')
  module('lib.win')

  if vim.fn.executable('lazygit') == 1 then
    ok('`lazygit` is available')
  else
    error('`lazygit` is required and must be in $PATH')
  end
end

return M
