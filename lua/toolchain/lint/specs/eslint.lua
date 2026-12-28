local configs = {
  'eslint.config.mjs',
  '.eslintrc.js',
  '.eslintrc.cjs',
  '.eslintrc.json',
  '.eslintrc.yaml',
  '.eslintrc.yml',
  'eslint.config.js',
  'eslint.config.cjs',
}

---@type LintSpec
return {
  config_files = configs,
  linter = {
    ---@param ctx LintContext
    ---@return boolean
    condition = function(ctx)
      return require('toolchain.project').has_config(configs, ctx.dirname)
    end,
  },
}
