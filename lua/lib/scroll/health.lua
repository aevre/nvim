local M = {}

local health = vim.health

function M.check()
  health.start('scroll.nvim')
  if vim.fn.has('nvim-0.10') == 1 then
    health.ok('Neovim 0.10+ is available')
  else
    health.error('Neovim 0.10+ is required')
  end

  if pcall(require, 'lib.animate') then
    health.ok('Module `lib.animate` is available')
  else
    health.error('Module `lib.animate` is required')
  end
end

return M
