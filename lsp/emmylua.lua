local lua_config_markers = {
  '.emmyrc.json',
  '.emmyrc.lua',
  '.luarc.json',
  '.luarc.jsonc',
}
local tool_config_markers = {
  '.luacheckrc',
  '.stylua.toml',
  'stylua.toml',
  'selene.toml',
  'selene.yml',
}

---@type vim.lsp.Config
return {
  cmd = { 'emmylua_ls' },
  filetypes = { 'lua' },
  root_markers = {
    lua_config_markers,
    tool_config_markers,
    { '.git' },
  },
  settings = {
    codeLens = { enable = true },
    hint = { enable = true },
    lua = {
      runtime = {
        version = 'luajit',
        extensions = { '.lua' },
        requirepattern = {
          'lua/?.lua',
          'lua/?/init.lua',
        },
      },
      workspace = {
        library = {
          '$vimruntime',
          vim.fn.stdpath('data') .. '/lazy/',
        },
      },
    },
  },
  workspace_required = false,
}
