local jobs = require('lib.task.jobs')
local runner = require('lib.task.runner')
local Win = require('lib.win')
local ns = vim.api.nvim_create_namespace('lib.task.output')

Win.style.add('task_output', {
  border = 'rounded',
  title_pos = 'left',
  footer = ' r Rerun   x Stop   q Close ',
  footer_pos = 'right',
  width = 0.8,
  height = 0.6,
  keys = { q = 'close' },
  bo = { bufhidden = 'wipe', modifiable = false },
  wo = {
    wrap = true,
    linebreak = true,
    winhighlight = 'Normal:TaskNormal,NormalNC:TaskNormal,FloatBorder:TaskBorder,FloatTitle:TaskTitle,FloatFooter:TaskFooter',
  },
})

local M = {}
local view ---@type lib.win?
local current ---@type lib.task.Run?

---@param run lib.task.Run
local function show(run)
  if run.action and run.action.output then
    run.action.output(run)
    return
  end
  if current then
    current.changed = nil
  end
  if view and view:valid() then
    view:close()
  end

  local win
  win = Win({
    style = 'task_output',
    keys = {
      r = {
        'r',
        function()
          require('lib.task').rerun(run, function(next_run)
            if view == win then
              show(next_run)
            end
          end)
        end,
        desc = 'Rerun task',
      },
      x = {
        'x',
        function()
          if not run.job or not jobs.stop(run.job) then
            vim.notify('Task is no longer running: ' .. run.ctx.name)
          end
        end,
        desc = 'Stop task',
      },
    },
  })
  local buf = win.buf
  if not buf then
    return
  end
  view, current = win, run

  local queued = false
  local function refresh()
    local winid = win.win
    if not winid or not win:valid() then
      return
    end
    local status_hl = run.status == 'Running' and 'TaskRunning'
      or run.status == 'Exited (0)' and 'TaskSuccess'
      or 'TaskFailure'
    win:set_title({
      { ' ' .. vim.fn.strtrans(run.ctx.name) .. ' ', 'TaskTitle' },
      { ' ' .. run.status .. ' ', status_hl },
    })
    local lines = {}
    local highlights = {} ---@type table<integer, string>
    ---@param text string
    ---@param stream string
    local function append(text, stream)
      -- Strip SGR sequences so log levels stay readable in a plain buffer.
      text = text:gsub('\27%[[%d;:]*m', '')
      local level = text:lower():match('^%s*%[?(%a+)')
      local hl = (level == 'warn' or level == 'warning') and 'TaskLogWarning'
        or (stream == 'stderr' or level == 'error' or level == 'fatal')
          and 'TaskLogError'
      lines[#lines + 1] = text
      if hl then
        highlights[#lines] = hl
      end
    end
    for _, line in ipairs(run.lines) do
      append(line.text, line.stream)
    end
    for _, stream in ipairs({ 'stdout', 'stderr' }) do
      local partial = run.pending[stream]
      if partial and partial ~= '' then
        append(partial, stream)
      end
    end
    if #lines == 0 then
      lines[1] = run.status == 'Running' and 'Waiting for output…'
        or 'No output'
    end
    local cursor = vim.api.nvim_win_get_cursor(winid)
    local follow = cursor[1] == vim.api.nvim_buf_line_count(buf)
    vim.bo[buf].modifiable = true
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
    vim.bo[buf].modifiable = false
    vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
    for line, hl in pairs(highlights) do
      vim.api.nvim_buf_set_extmark(buf, ns, line - 1, 0, {
        end_row = line,
        hl_group = hl,
      })
    end
    local row = follow and #lines or math.min(cursor[1], #lines)
    vim.api.nvim_win_set_cursor(winid, { row, follow and 0 or cursor[2] })
  end
  run.changed = function()
    if queued then
      return
    end
    queued = true
    vim.schedule(function()
      queued = false
      if view == win then
        refresh()
      end
    end)
  end
  win:on('BufWipeout', function()
    if view == win then
      run.changed = nil
      view, current = nil, nil
    end
  end, { buf = true })
  refresh()
end

---@param matches fun(ctx: lib.task.Context): boolean
function M.close_cleared(matches)
  if
    current
    and current.status ~= 'Running'
    and matches(current.ctx)
    and view
    and view:valid()
  then
    view:close()
  end
end

function M.select()
  local runs = runner.list()
  if #runs == 0 then
    vim.notify('No background tasks have run')
    return
  end
  vim.ui.select(runs, {
    prompt = 'Task Output:',
    kind = 'task_output',
    format_item = function(run)
      return ('%s [%s] #%d — %s'):format(
        run.ctx.name,
        run.status,
        run.id,
        run.ctx.cwd
      )
    end,
  }, function(run)
    if run then
      show(run)
    end
  end)
end

return M
