---@type LanguageSpec
return {
  formatter_mode = 'first',
  filetypes = {
    'css',
    'scss',
    'less',
  },
  formatters = {
    'prettier',
    'biome',
    'oxfmt',
  },
  lsp = {
    'css-lsp',
    'css-variables-language-server',
    'emmet-language-server',
    'stylelint-language-server',
    'tailwindcss',
    'biome',
    'oxfmt',
  },
}
