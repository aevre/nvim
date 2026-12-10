local M = {}

local health = vim.health

function M.check()
  health.start('animate.nvim')
  if vim.fn.has('nvim-0.10') == 1 then
    health.ok('Neovim 0.10+ is available')
  else
    health.error('Neovim 0.10+ is required')
  end
end

return M
