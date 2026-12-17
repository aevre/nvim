-- Statusline, Winbar and Tabline
---@type LazyPluginSpec
return {
  'rebelot/heirline.nvim',
  event = 'UIEnter',
  opts = function()
    local tabline = require('plugins.ui.heirline.layouts.tabline')
    local statusline = require('plugins.ui.heirline.layouts.statusline')

    return {
      statusline = statusline,
      tabline = tabline,
    }
  end,
  config = function(_, opts)
    require('heirline').setup(opts)

    vim.api.nvim_create_autocmd('User', {
      group = vim.api.nvim_create_augroup('theme_heirline', { clear = true }),
      pattern = 'ThemeApply',
      callback = function()
        vim.schedule(function()
          require('heirline.utils').on_colorscheme({})
        end)
      end,
    })
  end,
}
