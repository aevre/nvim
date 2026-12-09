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
      return #vim.fs.find(configs, {
        path = ctx.dirname,
        upward = true,
        stop = vim.uv.os_homedir(),
      }) > 0
    end,
  },
}
