local configs = { 'biome.json', 'biome.jsonc' }

---@type FormatSpec
return {
  formatter = {
    condition = function(_, ctx)
      return #vim.fs.find(configs, {
        path = vim.fs.dirname(ctx.filename),
        upward = true,
        stop = vim.uv.os_homedir(),
      }) > 0
    end,
  },
}
