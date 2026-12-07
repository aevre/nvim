---@type LazyPluginSpec[]
return {
  {
    'lukas-reineke/cmp-rg',
    enabled = false,
    lazy = true,
  },
  {
    'hrsh7th/nvim-cmp',
    optional = true,
    dependencies = { 'lukas-reineke/cmp-rg' },
    opts = function(_, opts)
      local cmp = require('cmp')
      opts.mapping = opts.mapping or {}
      opts.mapping['<A-r>'] = cmp.mapping.complete({
        config = {
          sources = { { name = 'rg', max_item_count = 3, keyword_length = 3 } },
        },
      })
    end,
  },
}
