local configs = {
  '.prettierrc',
  '.prettierrc.json',
  '.prettierrc.js',
  '.prettierrc.yaml',
  '.prettierrc.yml',
  '.prettierrc.toml',
  'prettier.config.js',
  'prettier.config.cjs',
  'prettier.config.mjs',
}

---@type FormatSpec
return {
  formatter = {
    ---@param _ conform.FormatterConfig
    ---@param ctx { filename: string }
    ---@return boolean
    condition = function(_, ctx)
      return require('toolchain.project').has_config(
        configs,
        vim.fs.dirname(ctx.filename)
      )
    end,
  },
}
