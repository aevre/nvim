---@type LanguageSpec
return {
  formatter_mode = 'first',
  filetypes = { 'json', 'jsonc' },
  formatters = { 'prettier', 'biome', 'oxfmt' },
  lsp = { 'jsonls', 'biome', 'oxfmt' },
  treesitter = { 'json' },
}
