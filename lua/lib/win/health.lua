local M = {}

local health = vim.health

function M.check()
  health.start('win.nvim')
  if vim.fn.has('nvim-0.13') == 1 then
    health.ok('Neovim 0.13+ is available')
  else
    health.error('Neovim 0.13+ is required')
  end
end

return M
