---@type LazyPluginSpec[]
return {
  {
    'milanglacier/minuet-ai.nvim',
    event = 'BufEdit',
    opts = {
      auto_trigger = {},
      provider = 'openai_fim_compatible',
      n_completions = 1,
      provider_options = {
        openai_compatible = {
          api_key = function()
            return os.getenv('OPENROUTER_TOKEN')
          end,
          end_point = 'https://openrouter.ai/api/v1/chat/completions',
          model = 'nvidia/nemotron-3.5-lightning:free',
          name = 'Openrouter',
          stream = false,
          optional = {
            max_tokens = 128,
            top_p = 0.9,
            provider = { sort = 'throughput' },
            reasoning_effort = 'none',
          },
        },
        openai_fim_compatible = {
          api_key = 'TERM',
          end_point = 'http://127.0.0.1:12312/v1/completions',
          model = 'bartowski/codegemma-2b-GGUF:Q6_K',
          name = 'llama.cpp',
          stream = false,
          optional = {
            max_tokens = 128,
            top_p = 0.9,
            stop = { '<|file_separator|>', '<|fim_suffix|>' },
          },
          template = {
            prompt = function(before, after)
              return '<|fim_prefix|>'
                .. before
                .. '<|fim_suffix|>'
                .. after
                .. '<|fim_middle|>'
            end,
            suffix = false,
          },
        },
      },
      presets = {
        openrouter = {
          provider = 'openai_compatible',
          context_window = 700,
          throttle = 2000,
          debounce = 800,
          request_timeout = 15,
        },
        llama_cpp = {
          provider = 'openai_fim_compatible',
          context_window = 512,
          throttle = 500,
          debounce = 200,
          request_timeout = 15,
        },
      },
      blink = {
        enable_auto_complete = false,
      },
      cmp = {
        enable_auto_complete = false,
      },
      lsp = {
        completion = { enable = false },
      },
      add_single_line_entry = false,
      context_window = 512,
      context_ratio = 0.75,
      throttle = 500,
      debounce = 200,
      request_timeout = 15,
    },
  },
  {
    'hrsh7th/nvim-cmp',
    optional = true,
    dependencies = { 'milanglacier/minuet-ai.nvim' },
    opts = function(_, opts)
      local cmp = require('cmp')
      opts.sources = opts.sources or {}
      table.insert(opts.sources, { name = 'minuet' })
      opts.mapping = opts.mapping or {}
      for key, preset in pairs({
        ['<A-y>'] = 'openrouter',
        ['<A-o>'] = 'llama_cpp',
      }) do
        opts.mapping[key] = cmp.mapping(function()
          require('minuet').change_preset(preset)
          cmp.complete({ config = { sources = { { name = 'minuet' } } } })
        end, { 'i' })
      end
    end,
  },
  {
    'saghen/blink.cmp',
    optional = true,
    opts = {
      sources = {
        providers = {
          minuet = {
            name = 'minuet',
            module = 'minuet.blink',
            async = false,
            timeout_ms = 18000,
          },
        },
      },
      keymap = {
        ['<A-y>'] = {
          function(cmp)
            require('minuet').change_preset('openrouter')
            return cmp.show({ providers = { 'minuet' } })
          end,
        },
        ['<A-o>'] = {
          function(cmp)
            require('minuet').change_preset('llama_cpp')
            return cmp.show({ providers = { 'minuet' } })
          end,
        },
      },
    },
  },
}
