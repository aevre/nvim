---@type LazyPluginSpec
return {
  'aevre/notify.nvim',
  enabled = false,
  name = 'notify.nvim',
  dir = vim.env.NVIM_PLUGIN_MODE == 'dev' and vim.fn.expand(
    '~/Projects/lib/notify.nvim'
  ) or nil,
}
