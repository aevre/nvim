---@type LazyPluginSpec
return {
  'aevre/imtoggle.nvim',
  dir = vim.env.NVIM_PLUGIN_MODE == 'dev' and vim.fn.expand(
    '~/Projects/lib/imtoggle.nvim'
  ) or nil,
  name = 'imtoggle.nvim',
  event = { 'CmdlineEnter', 'InsertEnter' },
  opts = {},
}
