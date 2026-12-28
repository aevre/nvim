---@type LanguageSpec
return {
  formatter_mode = 'first',
  filetypes = {
    'html',
  },
  formatters = {
    'prettier',
    'biome',
    'oxfmt',
  },
  lsp = {
    'html',
    'emmet-language-server',
    'stylelint-language-server',
    'tailwindcss',
    'biome',
    'oxfmt',
  },
}
