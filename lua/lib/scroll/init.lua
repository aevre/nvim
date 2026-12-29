local Animate = require('lib.animate')
local config = require('lib.scroll.config')
local state = require('lib.scroll.state')

---@class lib.scroll
local M = {}

---@type integer?
local mouse_scroll_win
local function keycode(key)
  return vim.api.nvim_replace_termcodes(key, true, true, true)
end

local on_key_ns = vim.api.nvim_create_namespace('core_scroll')
local SCROLL_UP, SCROLL_DOWN = keycode('<c-y>'), keycode('<c-e>')
local WHEEL_UP, WHEEL_DOWN =
  keycode('<ScrollWheelUp>'), keycode('<ScrollWheelDown>')

---@type boolean
M.enabled = false
local uv = vim.uv
local debug_timer = uv.new_timer()
local stats = {
  skipped = 0,
  scrolls = 0,
  mousescroll = 0,
}

local function is_enabled(buf)
  local current = config.get()
  return M.enabled
    and buf
    and not vim.o.paste
    and vim.fn.reg_executing() == ''
    and vim.fn.reg_recording() == ''
    and (current.filter and current.filter(buf))
    and Animate.enabled({ buf = buf, name = 'scroll' })
end

state.configure(is_enabled, function()
  return M.enabled
end)

---@param opts? lib.scroll.Config
function M.setup(opts)
  local current = config.setup(opts)
  Animate.setup(current.animate)
  if current.enabled == false then
    M.disable()
  else
    M.enable()
    if current.debug and debug_timer and not debug_timer:is_active() then
      M.debug()
    elseif not current.debug and debug_timer and debug_timer:is_active() then
      debug_timer:stop()
    end
  end
  return M
end

function M.enable()
  if M.enabled then
    return
  end
  M.enabled = true
  state.clear()

  if config.get().debug then
    M.debug()
  end

  for _, win in ipairs(vim.api.nvim_list_wins()) do
    state.get(win)
  end

  local group = vim.api.nvim_create_augroup('core_scroll', { clear = true })

  local function finish_scroll()
    local current = state.all()[vim.api.nvim_get_current_win()]
    if current and current.animation and current:valid() then
      current:finish()
    end
  end
  vim.on_key(function(key, typed)
    if key == WHEEL_UP or key == WHEEL_DOWN then
      mouse_scroll_win = vim.fn.getmousepos().winid
    elseif typed ~= '' then
      -- Read user input from the landing position, never an animation frame.
      finish_scroll()
    end
  end, on_key_ns)

  vim.api.nvim_create_autocmd('SafeState', {
    group = group,
    callback = function()
      -- A wheel event at a scroll boundary may not emit WinScrolled.
      mouse_scroll_win = nil
    end,
  })

  vim.api.nvim_create_autocmd('CmdlineEnter', {
    group = group,
    pattern = { '/', '?' },
    callback = finish_scroll,
  })

  vim.api.nvim_create_autocmd('BufWinEnter', {
    group = group,
    callback = vim.schedule_wrap(function(ev)
      for _, win in ipairs(vim.fn.win_findbuf(ev.buf)) do
        state.get(win)
      end
    end),
  })

  vim.api.nvim_create_autocmd(
    { 'InsertLeave', 'TextChanged', 'TextChangedI' },
    {
      group = group,
      callback = function(ev)
        for _, win in ipairs(vim.fn.win_findbuf(ev.buf)) do
          state.get(win)
        end
      end,
    }
  )

  vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
    group = group,
    callback = vim.schedule_wrap(function(ev)
      for _, win in ipairs(vim.fn.win_findbuf(ev.buf)) do
        local current = state.all()[win]
        if current then
          current:update()
        end
      end
    end),
  })

  vim.api.nvim_create_autocmd('WinClosed', {
    group = group,
    callback = function(ev)
      local win = tonumber(ev.match) --[[@as integer|nil]]
      if win then
        state.reset(win)
      end
    end,
  })

  vim.api.nvim_create_autocmd('CmdlineLeave', {
    group = group,
    pattern = { '/', '?' },
    callback = function()
      if vim.o.incsearch and not vim.v.event.abort then
        -- Keep the confirmed preview as the baseline for the next scroll.
        local current = state.get(vim.api.nvim_get_current_win())
        if current then
          current:update()
        end
      end
    end,
  })

  vim.api.nvim_create_autocmd('WinScrolled', {
    group = group,
    callback = function()
      for win, changes in pairs(vim.v.event) do
        ---@diagnostic disable-next-line: assign-type-mismatch
        win = tonumber(win)
        if
          win
          and (
            changes.topline ~= 0
            or changes.topfill ~= 0
            or changes.skipcol ~= 0
          )
        then
          M.check(win)
        end
      end
    end,
  })
end

function M.disable()
  if not M.enabled then
    return
  end
  M.enabled = false
  mouse_scroll_win = nil
  state.clear()
  vim.on_key(nil, on_key_ns)
  if debug_timer and debug_timer:is_active() then
    debug_timer:stop()
  end
  pcall(vim.api.nvim_del_augroup_by_name, 'core_scroll')
end

---@param win integer
---@param from lib.scroll.View
---@param to lib.scroll.View
---@return integer
local function scroll_lines(win, from, to)
  if to.topline < from.topline then
    from, to = to, from
  end
  local start_row, end_row = from.topline - 1, to.topline - 1
  local height
  if start_row == end_row then
    height = vim.api.nvim_win_text_height(win, {
      start_row = start_row,
      start_vcol = math.min(from.skipcol, to.skipcol),
      end_row = end_row,
      end_vcol = math.max(from.skipcol, to.skipcol),
    }).all
    if from.skipcol == to.skipcol then
      height = 0
    end
  else
    height = vim.api.nvim_win_text_height(win, {
      start_row = start_row,
      start_vcol = from.skipcol,
      end_row = end_row,
      end_vcol = 0,
    }).all
  end
  return math.max(
    0,
    height + from.topfill - to.topfill - (to.skipcol > 0 and 1 or 0)
  )
end

---@param win integer
function M.check(win)
  local cmdtype = vim.fn.getcmdtype()
  -- Incsearch temporarily moves the view and restores it when the prompt exits.
  if cmdtype == '/' or cmdtype == '?' then
    return
  end
  local current = state.get(win)
  if not current then
    return
  end
  if
    vim.wo[current.win].scrollbind
    and vim.api.nvim_get_current_win() ~= current.win
  then
    current:stop()
    return
  end
  if mouse_scroll_win == win then
    current:stop()
    mouse_scroll_win = nil
    stats.mousescroll = stats.mousescroll + 1
    current.current = vim.deepcopy(current.view)
    return
  end
  local scrolls = scroll_lines(win, current.current, current.view)
  if scrolls == 0 then
    return
  elseif scrolls == 1 then
    current:stop()
    stats.skipped = stats.skipped + 1
    current.current = vim.deepcopy(current.view)
    return
  end

  stats.scrolls = stats.scrolls + 1
  current.target = vim.deepcopy(current.view)
  current:stop()
  -- Frame positions are visual only; motion plugins must not see them as moves.
  local ignored = vim.wo[win].eventignorewin
  current:wo({
    virtualedit = 'all',
    scrolloff = 0,
    eventignorewin = ignored == '' and 'CursorMoved,CursorMovedI'
      or ignored .. ',CursorMoved,CursorMovedI',
  })

  local now = uv.hrtime()
  local repeat_delta = (now - current.last) / 1e6
  current.last = now
  local current_config = config.get()
  local is_repeat = repeat_delta <= current_config.animate_repeat.delay
  local animation_config = is_repeat and current_config.animate_repeat
    or current_config.animate
  local opts =
    vim.tbl_deep_extend('force', vim.deepcopy(animation_config or {}), {
      int = true,
      id = ('scroll%s%d'):format(is_repeat and '_repeat_' or '_', win),
      buf = current.buf,
    }) --[[@as animate.Opts]]

  local col_from, col_to = 0, 0
  local move_from, move_to = 0, 0
  vim.api.nvim_win_call(current.win, function()
    move_to = vim.fn.winline()
    ---@diagnostic disable-next-line: param-type-mismatch
    vim.fn.winrestview(current.current)
    move_from = vim.fn.winline()
    current:update()
    col_from = vim.fn.virtcol({ current.current.lnum, current.current.col }) --[[@as integer]]
    col_to = vim.fn.virtcol({ current.target.lnum, current.target.col }) --[[@as integer]]
  end)

  local down = current.target.topline > current.current.topline
    or (
      current.target.topline == current.current.topline
      and (
        current.target.topfill < current.current.topfill
        or (
          current.target.topfill == current.current.topfill
          and current.target.skipcol > current.current.skipcol
        )
      )
    )
  local scrolled = 0
  current.animation = Animate(0, scrolls, function(value, ctx)
    if not current:valid() then
      current:stop()
      return
    end
    if ctx.done then
      current:finish()
      return
    end
    vim.api.nvim_win_call(win, function()
      local count = vim.v.count
      local commands = {}
      local scroll_target = math.floor(value)
      local scroll = scroll_target - scrolled
      if scroll > 0 then
        scrolled = scrolled + scroll
        commands[#commands + 1] = ('%d%s'):format(
          scroll,
          down and SCROLL_DOWN or SCROLL_UP
        )
      end
      local move = math.floor(value * math.abs(move_to - move_from) / scrolls)
      local move_target = move_from + ((move_to < move_from) and -1 or 1) * move
      commands[#commands + 1] = ('%dH'):format(move_target)
      local virtcol =
        math.floor(col_from + (col_to - col_from) * value / scrolls)
      commands[#commands + 1] = ('%d|'):format(virtcol + 1)
      vim.cmd(('keepjumps normal! %s'):format(table.concat(commands, '')))
      if vim.v.count ~= count then
        local cursor = vim.api.nvim_win_get_cursor(win)
        vim.cmd(('keepjumps normal! %dzh'):format(count))
        vim.api.nvim_win_set_cursor(win, cursor)
      end
      current:update()
    end)
  end, opts)
end

---@private
function M.debug()
  if not debug_timer then
    return
  end
  if debug_timer:is_active() then
    return debug_timer:stop()
  end
  local last = {}
  debug_timer:start(
    50,
    50,
    vim.schedule_wrap(function()
      local data = vim.tbl_extend('force', { stats = stats }, state.all())
      for key, value in pairs(data) do
        if not vim.deep_equal(last[key], value) then
          vim.notify(vim.inspect(value))
        end
      end
      last = vim.deepcopy(data)
    end)
  )
end

return M
