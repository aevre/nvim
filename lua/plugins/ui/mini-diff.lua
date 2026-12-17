---@type LazyPluginSpec
return {
  'nvim-mini/mini.diff',
  event = 'BufEdit',
  opts = function(_, opts)
    local MiniDiff = require('mini.diff')
    local cache = {}

    local function invalidate_cache(buf_id)
      local state = cache[buf_id]
      if state == nil then
        return
      end
      state.fs_event:stop()
      state.fs_event:close()
      state.timer:stop()
      state.timer:close()
      cache[buf_id] = nil
    end

    local function attach_jj(buf_id)
      local path = vim.uv.fs_realpath(vim.api.nvim_buf_get_name(buf_id))
      if not path then
        return false
      end

      local cwd = vim.fs.dirname(path)
      local result = vim
        .system({ 'jj', '--ignore-working-copy', 'root' }, { cwd = cwd })
        :wait()
      if result.code ~= 0 then
        return false
      end

      local watchfile =
        vim.fs.joinpath(vim.trim(result.stdout), '.jj', 'working_copy')
      local fs_event, timer = vim.uv.new_fs_event(), vim.uv.new_timer()
      if not fs_event or not timer then
        if fs_event then
          fs_event:close()
        end
        if timer then
          timer:close()
        end
        return false
      end

      local function set_ref_text()
        vim.system(
          { 'jj', '--ignore-working-copy', 'file', 'show', '-r', '@-', path },
          { cwd = cwd, text = true },
          function(res)
            if res.code == 0 then
              vim.schedule(function()
                if vim.api.nvim_buf_is_valid(buf_id) then
                  MiniDiff.set_ref_text(buf_id, res.stdout)
                end
              end)
            end
          end
        )
      end

      fs_event:start(watchfile, { recursive = true }, function(_, filename)
        if filename == 'checkout' then
          timer:stop()
          timer:start(50, 0, set_ref_text)
        end
      end)
      cache[buf_id] = { fs_event = fs_event, timer = timer }
      set_ref_text()
      return true
    end

    opts.source = {
      {
        name = 'jj',
        attach = attach_jj,
        detach = invalidate_cache,
      },
      MiniDiff.gen_source.git(),
    }
    opts.view = opts.view
      or {
        style = 'sign',
        signs = {
          add = '▎',
          change = '▎',
          delete = '',
        },
        number = {
          add = '',
          change = '',
          delete = '',
        },
      }
    opts.mappings = opts.mappings
      or {
        apply = 'gh',
        reset = 'gH',
        textobject = 'gh',
        toggle_view = 'g<CR>',
      }
    opts.options = opts.options
      or {
        word_diff = true,
        line_diff = true,
        algorithm = 'histogram',
        threshold = nil,
        ignore_whitespace = false,
        ignore_whitespace_change = false,
        ignore_blank_lines = false,
      }
    return opts
  end,
}
