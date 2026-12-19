---@type RegistryPackageSpec
return {
  schema = 'registry+v1',
  name = 'vue-language-server',
  description = 'Vue Language Server',
  homepage = 'https://github.com/vuejs/language-tools',
  licenses = { 'MIT' },
  languages = { 'Vue' },
  categories = { 'LSP' },
  source = {
    id = 'pkg:npm/%40vue/language-server@3.4.2',
    -- Vue LS 3.4.2 needs the TypeScript 6 JavaScript server API.
    extra_packages = { 'typescript@npm:typescript-native-bridge@6.0.3-bridge.23.tsgo.7.0.2', '@vue/typescript-plugin' },
  },
  schemas = {
    lsp = 'vscode:https://raw.githubusercontent.com/vuejs/language-tools/v{{version}}/extensions/vscode/package.json',
  },
  bin = {
    ['vue-language-server'] = 'npm:vue-language-server',
  },
  neovim = { lspconfig = 'vue_ls' },
}
