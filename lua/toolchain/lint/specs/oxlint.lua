local configs = { '.oxlintrc.json' }

---@type LintSpec
return {
  config_files = configs,
  linter = {
    condition = function(ctx)
      return require('toolchain.project').has_config(configs, ctx.dirname)
    end,
  },
}
