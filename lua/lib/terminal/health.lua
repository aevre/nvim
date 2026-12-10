local M = {}

local health = vim.health

function M.check()
  health.start('terminal.nvim')
  if vim.fn.has('nvim-0.13') == 1 then
    health.ok('Neovim 0.13+ is available')
  else
    health.error('Neovim 0.13+ is required')
  end

  if pcall(require, 'lib.win') then
    health.ok('Module `lib.win` is available')
  else
    health.error('Module `lib.win` is required')
  end

  if vim.fn.exists('*jobstart') == 1 then
    health.ok('Neovim job control is available')
  else
    health.error('Neovim job control is required')
  end
end

return M
