---@type LazyPluginSpec
return {
  'artemave/workspace-diagnostics.nvim',
  opts = {},
  keys = {
    {
      '<leader>xd',
      function()
        for _, client in ipairs(vim.lsp.get_clients()) do
          require('workspace-diagnostics').populate_workspace_diagnostics(
            client,
            0
          )
        end
      end,
      { noremap = true },
      desc = 'populate workspace diagnostics',
    },
  },
}
