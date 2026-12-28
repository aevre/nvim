-- Linter
---@type LazyPluginSpec
return {
  'mfussenegger/nvim-lint',
  event = 'BufEdit',
  keys = {
    {
      '<leader>cg',
      function()
        require('toolchain.lint').add_config()
      end,
      desc = 'Add Lint Config',
    },
  },
  opts = {
    events = {
      'BufReadPost',
      'BufWritePost',
      'InsertLeave',
    },

    linters_by_ft = require('toolchain').get_linters(),
    linter_events = require('toolchain.lint').get_events(),

    ---@type table<string, LintLinter>
    linters = require('toolchain').get_linter_configs(),
  },
  config = function(_, opts)
    local lint = require('lint')

    local function merge_linter(origin, override)
      local merged = vim.tbl_deep_extend('force', origin, override)

      if type(override.prepend_args) == 'table' then
        merged.args = merged.args or {}
        vim.list_extend(merged.args, override.prepend_args)
      end

      return merged
    end

    for name, linter in pairs(opts.linters) do
      local origin = lint.linters[name]

      if type(linter) == 'table' and type(origin) == 'table' then
        lint.linters[name] = merge_linter(origin, linter)
      else
        lint.linters[name] = linter
      end
    end

    lint.linters_by_ft = opts.linters_by_ft

    local function run(bufnr, batch)
      local names = lint._resolve_linter_by_ft(vim.bo[bufnr].filetype)
      if #names == 0 and batch.all then
        names = lint.linters_by_ft['*'] or {}
      end

      local ctx = { filename = vim.api.nvim_buf_get_name(bufnr) }
      ctx.dirname = vim.fn.fnamemodify(ctx.filename, ':h')
      names = vim.tbl_filter(function(name)
        if not batch.all and not batch.names[name] then
          return false
        end
        local linter = lint.linters[name]
        if not linter then
          Utils.log.info('Linter not found: ' .. name, { title = 'linter' })
          return false
        end
        local cmd = type(linter.cmd) == 'function' and linter.cmd()
          or linter.cmd
        return (not cmd or vim.fn.executable(cmd) == 1)
          and not (
            type(linter) == 'table'
            and linter.condition
            and not linter.condition(ctx)
          )
      end, names)

      if #names > 0 then
        lint.try_lint(names)
      end
    end

    local default_events = opts.events
    local events = vim.list_extend({}, default_events)
    for event in pairs(opts.linter_events) do
      if not vim.list_contains(events, event) then
        events[#events + 1] = event
      end
    end

    local pending = {}
    vim.api.nvim_create_autocmd(events, {
      group = vim.api.nvim_create_augroup('nvim-lint', { clear = true }),
      callback = function(event)
        local bufnr = event.buf
        local batch = pending[bufnr] or { names = {} }
        batch.all = batch.all or vim.list_contains(default_events, event.event)
        for _, name in ipairs(opts.linter_events[event.event] or {}) do
          batch.names[name] = true
        end

        if batch.timer and not batch.timer:is_closing() then
          batch.timer:close()
        end
        local timer
        timer = vim.defer_fn(function()
          if batch.timer ~= timer then
            return
          end
          pending[bufnr] = nil
          if vim.api.nvim_buf_is_loaded(bufnr) then
            vim.api.nvim_buf_call(bufnr, function()
              run(bufnr, batch)
            end)
          end
        end, 100)
        batch.timer = timer
        pending[bufnr] = batch
      end,
    })
  end,
}
