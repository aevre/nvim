---@type LazyPluginSpec
return {
  'hrsh7th/nvim-cmp',
  enabled = false,
  event = { 'InsertEnter', 'CmdlineEnter' },
  opts_extend = { 'sources' },
  dependencies = {
    'hrsh7th/cmp-nvim-lsp',
    'hrsh7th/cmp-buffer',
    'hrsh7th/cmp-path',
    'hrsh7th/cmp-cmdline',
    'hrsh7th/cmp-omni',
  },
  opts = function()
    local cmp = require('cmp')
    local function select(index)
      return cmp.mapping(function(fallback)
        if not cmp.visible() or not cmp.get_entries()[index] then
          return fallback()
        end
        local current = cmp.get_selected_index()
        if not current then
          cmp.select_next_item({ behavior = cmp.SelectBehavior.Select })
          current = 1
        end
        if current < index then
          cmp.select_next_item({
            count = index - current,
            behavior = cmp.SelectBehavior.Select,
          })
        elseif current > index then
          cmp.select_prev_item({
            count = current - index,
            behavior = cmp.SelectBehavior.Select,
          })
        end
        cmp.confirm({ select = false })
      end, { 'i' })
    end

    local mapping = {
      ['<S-Space>'] = cmp.mapping(function()
        if cmp.visible_docs() then
          cmp.close_docs()
        elseif cmp.visible() then
          cmp.open_docs()
        else
          cmp.complete()
        end
      end, { 'i' }),
      ['<C-h>'] = cmp.mapping(function()
        if cmp.visible() then
          cmp.abort()
        else
          cmp.complete()
        end
      end, { 'i' }),
      ['<CR>'] = cmp.mapping(function(fallback)
        if cmp.visible() and cmp.get_selected_entry() then
          cmp.confirm({ select = false })
        else
          fallback()
        end
      end, { 'i' }),
      ['<Tab>'] = cmp.mapping(function(fallback)
        if cmp.visible() then
          cmp.select_next_item({ behavior = cmp.SelectBehavior.Select })
        else
          fallback()
        end
      end, { 'i', 's' }),
      ['<S-Tab>'] = cmp.mapping(function(fallback)
        if cmp.visible() then
          cmp.select_prev_item({ behavior = cmp.SelectBehavior.Select })
        else
          fallback()
        end
      end, { 'i', 's' }),
      ['<C-b>'] = cmp.mapping.scroll_docs(-4),
      ['<C-f>'] = cmp.mapping.scroll_docs(4),
    }
    for i = 1, 10 do
      mapping['<A-' .. (i % 10) .. '>'] = select(i)
    end

    return {
      preselect = cmp.PreselectMode.None,
      completion = { completeopt = 'menu,menuone,noselect' },
      performance = { fetching_timeout = 2000 },
      mapping = mapping,
      window = {
        completion = cmp.config.window.bordered({
          border = 'rounded',
          side_padding = 0,
          winhighlight = 'Normal:CmpPmenu,FloatBorder:CmpPmenuBorder,CursorLine:CmpSel,Search:None',
          scrollbar = false,
        }),
        documentation = {
          border = 'rounded',
          max_width = 0,
          winhighlight = 'Normal:CmpDoc,FloatBorder:CmpDocBorder',
        },
      },
      experimental = { ghost_text = true },
      sources = {
        { name = 'nvim_lsp' },
        { name = 'path' },
        { name = 'buffer' },
        {
          name = 'omni',
          option = {
            disable_omnifuncs = { 'v:lua.vim.lsp.omnifunc' },
          },
        },
      },
    }
  end,
  config = function(_, opts)
    local cmp = require('cmp')
    vim.lsp.config('*', {
      capabilities = require('cmp_nvim_lsp').default_capabilities(),
    })
    cmp.setup(opts)
    local select_next = function(fallback)
      if cmp.visible() then
        local search = vim.fn.getcmdtype() ~= ':'
        cmp.select_next_item({
          behavior = search and cmp.SelectBehavior.Insert
            or cmp.SelectBehavior.Select,
        })
      else
        fallback()
      end
    end
    local select_prev = function(fallback)
      if cmp.visible() then
        local search = vim.fn.getcmdtype() ~= ':'
        cmp.select_prev_item({
          behavior = search and cmp.SelectBehavior.Insert
            or cmp.SelectBehavior.Select,
        })
      else
        fallback()
      end
    end
    local cmdline_mapping = cmp.mapping.preset.cmdline({
      ['<CR>'] = { c = cmp.mapping.confirm({ select = false }) },
      ['<Tab>'] = {
        c = function(fallback)
          if cmp.visible() then
            select_next(fallback)
          else
            cmp.complete()
          end
        end,
      },
      ['<S-Tab>'] = {
        c = function(fallback)
          if cmp.visible() then
            select_prev(fallback)
          else
            cmp.complete()
          end
        end,
      },
      ['<C-z>'] = {
        c = function(fallback)
          if cmp.visible() then
            select_next(fallback)
          else
            cmp.complete()
          end
        end,
      },
      ['<C-n>'] = { c = select_next },
      ['<C-p>'] = { c = select_prev },
    })
    cmp.setup.cmdline({ '/', '?' }, {
      mapping = cmdline_mapping,
      sources = { { name = 'buffer' } },
    })
    cmp.setup.cmdline(':', {
      mapping = cmdline_mapping,
      sources = cmp.config.sources(
        { { name = 'path' } },
        { { name = 'cmdline' } }
      ),
      matching = {
        disallow_fuzzy_matching = false,
        disallow_fullfuzzy_matching = false,
        disallow_partial_fuzzy_matching = true,
        disallow_partial_matching = false,
        disallow_prefix_unmatching = false,
        disallow_symbol_nonprefix_matching = false,
      },
    })
  end,
}
