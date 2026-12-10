local M = {}

local health = vim.health

function M.check()
  health.start('lib.cmdline')
  if vim.fn.has('nvim-0.13') == 1 then
    health.ok('Neovim 0.13+ is available')
  else
    health.error('Neovim 0.13+ is required')
  end

  if
    type(vim.ui_attach) == 'function' and type(vim.ui_detach) == 'function'
  then
    health.ok('UI attachment API is available')
  else
    health.error('vim.ui_attach() and vim.ui_detach() are required')
  end
end

return M
