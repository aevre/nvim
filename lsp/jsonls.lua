---@type vim.lsp.Config
return {
  cmd = function(dispatchers, config)
    local cmd = 'vscode-json-language-server'
    local root_dir = config and config.root_dir

    if root_dir then
      local local_cmd = vim.fs.joinpath(root_dir, 'node_modules/.bin', cmd)
      if vim.fn.executable(local_cmd) == 1 then
        cmd = local_cmd
      end
    end

    ---@diagnostic disable-next-line: redundant-parameter
    return vim.lsp.rpc.start({ cmd, '--stdio' }, dispatchers)
  end,
  filetypes = { 'json', 'jsonc' },
  init_options = {
    provideFormatter = true,
  },
  root_markers = {
    { 'package.json' },
    { '.git' },
  },
  settings = {
    json = {
      format = {
        enable = true,
      },
      validate = { enable = true },
    },
  },
}
