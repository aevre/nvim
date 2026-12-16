return function()
  local task = require('lib.task')
  local task_win = {
    border = 'rounded',
    wo = {
      winhighlight = 'Normal:TaskNormal,NormalNC:TaskNormal,FloatBorder:TaskBorder,FloatTitle:TaskTitle,FloatFooter:TaskFooter',
    },
  }

  task.register_action('terminal', function(cmd, ctx)
    local terminal = require('lib.terminal')
    local count = 1
    while terminal.get(cmd, { cwd = ctx.cwd, count = count, create = false }) do
      count = count + 1
    end
    local opened = terminal.open(cmd, {
      cwd = ctx.cwd,
      count = count,
      auto_close = false,
      win = task_win,
    })
    if opened and opened.buf then
      task.track_job(ctx, vim.bo[opened.buf].channel)
    end
  end)

  task.register_action('lazygit', function(cmd, ctx)
    if type(cmd) ~= 'table' then
      error('the lazygit action requires an argv array of Lazygit arguments', 0)
    end
    local opened = require('lib.lazygit').open({
      args = cmd,
      cwd = ctx.cwd,
      auto_close = false,
      win = task_win,
    })
    if opened and opened.buf then
      task.track_job(ctx, vim.bo[opened.buf].channel)
    end
  end, {
    input = function(_, done)
      vim.ui.select(
        { 'status', 'log' },
        { prompt = 'Lazygit view:', kind = 'task_action' },
        function(view)
          done(view and { view })
        end
      )
    end,
  })

  task.setup()
end
