local M = {}

function M.check()
  vim.health.start('lib.input')
  if vim.ui.input == require('lib.input').input then
    vim.health.ok('vim.ui.input uses lib.input')
  else
    vim.health.warn('vim.ui.input is not handled by lib.input')
  end
end

return M
