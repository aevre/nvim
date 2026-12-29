local M = setmetatable({}, {
  __call = function(self, ...)
    return self.input(...)
  end,
})
local Win = require('lib.win')
local config = require('lib.input.config')
local original_input
local cancel_active
local ns = vim.api.nvim_create_namespace('lib.input')

---@param opts? lib.input.Opts
---@param on_confirm fun(value?: string)
---@return lib.win
function M.input(opts, on_confirm)
  assert(type(on_confirm) == 'function', '`on_confirm` must be a function')
  if cancel_active then
    cancel_active()
  end
  local custom_win = opts and opts.win
  opts = config.get(opts)
  local parent = vim.api.nvim_get_current_win()
  local mode = vim.fn.mode()
  local scope_config = {}
  if opts.scope == 'cursor' then
    local cursor = vim.api.nvim_win_get_cursor(parent)
    local screen = vim.fn.screenpos(parent, cursor[1], cursor[2] + 1)
    scope_config = {
      relative = 'editor',
      row = screen.row,
      col = math.max(0, screen.curscol - 2),
    }
  elseif opts.scope == 'line' then
    scope_config = {
      relative = 'win',
      win = parent,
      bufpos = { vim.api.nvim_win_get_cursor(parent)[1] - 1, 0 },
      row = 1,
      col = 0,
    }
  elseif opts.scope == 'window' or opts.scope == 'buffer' then
    scope_config = { relative = 'win', win = parent, row = 1, col = 0 }
  end
  local prompt = opts.prompt or 'Input'
  local title = (opts.titles or {})[prompt] or vim.trim(prompt):gsub(':$', '')
  local window = Win.new(Win.resolve(opts.win, {
    show = false,
    enter = true,
    title = ' ' .. title .. ' ',
    zindex = math.max(
      (vim.api.nvim_win_get_config(parent).zindex or 50) + 1,
      opts.win.zindex or 50
    ),
  }, scope_config, custom_win))
  if
    opts.scope == 'cursor'
    and window.opts.relative == 'editor'
    and not (custom_win and custom_win.row ~= nil)
  then
    local height = window:size().height
    if window.opts.row >= height + 1 then
      window.opts.row = window.opts.row - height - 1
    end
  end
  local finished = false
  local function finish(value)
    if finished then
      return
    end
    finished = true
    cancel_active = nil
    if value and value ~= '' then
      vim.fn.histadd('input', value)
    end
    vim.cmd.stopinsert()
    if not window.closed then
      window:close()
    end
    local function complete()
      window:close()
      -- A callback can open the next prompt before this one is restored.
      if not cancel_active and vim.api.nvim_win_is_valid(parent) then
        vim.api.nvim_set_current_win(parent)
        if mode == 'i' then
          vim.cmd.startinsert()
        end
      end
      on_confirm(value)
    end
    -- A downstream picker cannot enter Terminal mode until Insert mode ends.
    if vim.api.nvim_get_mode().mode:sub(1, 1) == 'i' then
      vim.api.nvim_create_autocmd('ModeChanged', {
        pattern = 'i*:*',
        once = true,
        callback = vim.schedule_wrap(complete),
      })
    else
      vim.schedule(complete)
    end
  end
  cancel_active = function()
    finish(nil)
  end
  local on_close = window.opts.on_close
  ---@param self lib.win
  window.opts.on_close = function(self)
    finish(nil)
    if on_close then
      on_close(self)
    end
  end
  window:show()
  local buf, win = assert(window.buf), assert(window.win)
  local complete = function(findstart, base)
    if findstart == 1 then
      local col = vim.api.nvim_win_get_cursor(win)[2]
      return #window:text():sub(1, col):gsub('%S+$', '')
    end
    if not opts.completion then
      return {}
    end
    local ok, results = pcall(vim.fn.getcompletion, base, opts.completion)
    return ok and results or {}
  end
  vim.bo[buf].completefunc = complete
  vim.bo[buf].omnifunc = complete
  vim.fn.prompt_setprompt(buf, '')
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, { opts.default or '' })
  vim.fn.prompt_setcallback(buf, finish)
  vim.fn.prompt_setinterrupt(buf, function()
    finish(nil)
  end)
  local function map(modes, key, callback, expr)
    vim.keymap.set(
      modes,
      key,
      callback,
      { buffer = buf, silent = true, expr = expr }
    )
  end
  map({ 'i', 'n' }, '<CR>', function()
    if vim.fn.pumvisible() == 1 then
      return '<C-y>'
    end
    vim.schedule(function()
      if window:valid() then
        finish(window:text())
      end
    end)
    return ''
  end, true)
  map('i', '<Esc>', function()
    if vim.fn.pumvisible() == 1 then
      return '<C-e>'
    end
    vim.schedule(vim.cmd.stopinsert)
    return ''
  end, true)
  map('n', '<Esc>', cancel_active)
  map('n', 'q', cancel_active)
  map('i', '<C-c>', cancel_active)
  map('i', '<Tab>', function()
    return vim.fn.pumvisible() == 1 and '<C-n>' or '<C-x><C-u>'
  end, true)
  map('i', '<C-w>', function()
    return '<C-S-w>'
  end, true)
  local history_index = 0
  local draft = opts.default or ''
  local function history(direction)
    if history_index == 0 then
      draft = window:text()
    end
    local index = math.max(0, history_index + direction)
    local value = index == 0 and draft or vim.fn.histget('input', -index)
    if index > 0 and value == '' then
      return
    end
    history_index = index
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, { value })
    vim.api.nvim_win_set_cursor(win, { 1, #value })
  end
  map({ 'i', 'n' }, '<Up>', function()
    history(1)
  end)
  map({ 'i', 'n' }, '<Down>', function()
    history(-1)
  end)
  local min_width = window.opts.width or 60
  if opts.expand then
    ---@param self lib.win
    window.opts.width = function(self)
      local width
      if type(min_width) == 'function' then
        width = min_width(self)
      else
        width = min_width
      end
      if width > 0 and width < 1 then
        width = math.floor(vim.o.columns * width)
      end
      return math.max(width, vim.api.nvim_strwidth(self:text()) + 5)
    end
  end
  local function update()
    if not window:valid() then
      return
    end
    vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
    if opts.highlight then
      for _, mark in ipairs(opts.highlight(window:text())) do
        vim.api.nvim_buf_set_extmark(buf, ns, 0, mark[1], {
          end_col = mark[2],
          hl_group = mark[3],
          strict = false,
        })
      end
    end
    if opts.expand then
      window:update()
    end
  end
  window:on({ 'TextChanged', 'TextChangedI' }, update, { buf = true })
  update()
  vim.api.nvim_win_set_cursor(win, { 1, #(opts.default or '') })
  -- Process the mode switch after any pending :stopinsert from the picker.
  vim.schedule(function()
    if not finished and vim.api.nvim_get_current_win() == win then
      vim.api.nvim_feedkeys(vim.keycode('<C-\\><C-n>A'), 'ni', false)
    end
  end)
  return window
end

---@param opts? lib.input.Config
function M.setup(opts)
  config.setup(opts)
  if config.get().enabled == false then
    M.disable()
  else
    M.enable()
  end
  return M
end

function M.enable()
  if vim.ui.input ~= M.input then
    original_input = vim.ui.input
    vim.ui.input = M.input
  end
end

function M.disable()
  if vim.ui.input == M.input and original_input then
    vim.ui.input = original_input
  end
  original_input = nil
  if cancel_active then
    cancel_active()
  end
end

return M
