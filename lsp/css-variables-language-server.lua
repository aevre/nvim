---@type vim.lsp.Config
return {
  cmd = function(dispatchers, config)
    local cmd = 'css-variables-language-server'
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
  filetypes = { 'css', 'scss', 'less' },

  -- Taken from lsp/ts_ls.lua to handle simple projects and monorepos.
  root_dir = function(bufnr, on_dir)
    local package_manager_markers = {
      'package-lock.json',
      'yarn.lock',
      'pnpm-lock.yaml',
      'bun.lockb',
      'bun.lock',
    }

    local markers = {
      package_manager_markers,
      { '.git' },
    }

    local project_root = vim.fs.root(bufnr, markers) or vim.fn.getcwd()
    on_dir(project_root)
  end,

  -- Same as inlined defaults that don't seem to work without hardcoding them in the lua config
  -- https://github.com/vunguyentuan/vscode-css-variables/blob/763a564df763f17aceb5f3d6070e0b444a2f47ff/packages/css-variables-language-server/src/CSSVariableManager.ts#L31-L50
  settings = {
    cssVariables = {
      lookupFiles = { '**/*.less', '**/*.scss', '**/*.sass', '**/*.css' },
      blacklistFolders = {
        '**/.cache',
        '**/.DS_Store',
        '**/.git',
        '**/.hg',
        '**/.next',
        '**/.svn',
        '**/bower_components',
        '**/CVS',
        '**/dist',
        '**/node_modules',
        '**/tests',
        '**/tmp',
      },
    },
  },
}
