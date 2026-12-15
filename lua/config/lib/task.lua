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
    local existing =
      terminal.get(cmd, { cwd = ctx.cwd, count = 1, create = false })
    if existing then
      local job = vim.bo[existing.buf].channel
      if job > 0 and vim.fn.jobwait({ job }, 0)[1] == -1 then
        task.track_job(ctx, job)
        existing:show():focus()
        return
      end
      existing:close()
    end
    local opened = terminal.open(cmd, {
      cwd = ctx.cwd,
      count = 1,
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
