---@type LintSpec
return {
  config_files = {
    '.golangci.yml',
    '.golangci.yaml',
    '.golangci.json',
    '.golangci.toml',
  },
  linter = {},
  events = { 'BufWritePost' },
}
