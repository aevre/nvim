local configs = { 'biome.json', 'biome.jsonc' }

---@type FormatSpec
return {
  formatter = {
    condition = function(_, ctx)
      return require('toolchain.project').has_config(
        configs,
        vim.fs.dirname(ctx.filename)
      )
    end,
  },
}
