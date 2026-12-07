---@type LazyPluginSpec[]
return {
  {
    'L3MON4D3/LuaSnip',
    lazy = true,
    enabled = false,
    dependencies = { 'rafamadriz/friendly-snippets' },
    config = function()
      local loader = require('luasnip.loaders.from_vscode')
      loader.lazy_load()
      loader.lazy_load({ paths = { vim.fn.stdpath('config') .. '/snippets' } })
    end,
  },
  {
    'saadparwaiz1/cmp_luasnip',
    enabled = false,
    lazy = true,
  },
  {
    'hrsh7th/nvim-cmp',
    optional = true,
    dependencies = { 'L3MON4D3/LuaSnip', 'saadparwaiz1/cmp_luasnip' },
    opts = function(_, opts)
      local cmp = require('cmp')
      local luasnip = require('luasnip')
      opts.sources = opts.sources or {}
      table.insert(opts.sources, 2, { name = 'luasnip' })
      opts.snippet = {
        expand = function(args)
          luasnip.lsp_expand(args.body)
        end,
      }
      opts.mapping = opts.mapping or {}
      opts.mapping['<Tab>'] = cmp.mapping(function(fallback)
        if cmp.visible() then
          cmp.select_next_item({ behavior = cmp.SelectBehavior.Select })
        elseif luasnip.expand_or_jumpable() then
          luasnip.expand_or_jump()
        else
          fallback()
        end
      end, { 'i', 's' })
      opts.mapping['<S-Tab>'] = cmp.mapping(function(fallback)
        if cmp.visible() then
          cmp.select_prev_item({ behavior = cmp.SelectBehavior.Select })
        elseif luasnip.jumpable(-1) then
          luasnip.jump(-1)
        else
          fallback()
        end
      end, { 'i', 's' })
    end,
  },
}
