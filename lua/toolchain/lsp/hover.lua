local M = {}
local api = vim.api
local namespace = api.nvim_create_namespace('hover')
local states = {}
local generation = 0
local cancel_initial
local request_timeout_ms = 3000

local function is_current(state)
  if
    state.generation ~= generation
    or not api.nvim_win_is_valid(state.source_win)
    or api.nvim_win_get_buf(state.source_win) ~= state.bufnr
    or api.nvim_buf_get_changedtick(state.bufnr) ~= state.changedtick
  then
    return false
  end
  local win = api.nvim_get_current_win()
  return (win == state.source_win or win == state.winid)
    and vim.deep_equal(api.nvim_win_get_cursor(state.source_win), state.cursor)
end

local function is_cancelled(err)
  if type(err) == 'table' then
    if err.code == -32800 or err.code == -32802 then
      return true
    end
    err = err.message
  end
  return type(err) == 'string'
    and (
      err:lower():match('cancel+ed') or err:lower():find('superseded', 1, true)
    )
end

local function log_error(client, err)
  local message = tostring(err)
  if type(err) == 'table' then
    local detail = err.message or err
    message = (err.code and tostring(err.code) .. ' ' or '')
      .. (type(detail) == 'table' and vim.inspect(detail) or tostring(detail))
  end
  Utils.log.error(('LSP hover [%s]: %s'):format(client.name, message))
end

local function no_information(config)
  if config.silent ~= true then
    Utils.log.info('No information available', { title = 'Lsp Hover' })
  end
end

local function result_lines(result)
  if not result or not result.contents then
    return {}
  end
  if
    type(result.contents) == 'table' and result.contents.kind == 'plaintext'
  then
    return vim.split(result.contents.value or '', '\n', { trimempty = true })
  end
  return vim.lsp.util.convert_input_to_markdown_lines(result.contents)
end

local function resize(state, winbuf)
  local winid, config = state.winid, state.config
  local util = vim.lsp.util
  local contents = api.nvim_buf_get_lines(winbuf, 0, -1, false)
  -- Size and anchor against the source window, even when the float has focus.
  api.nvim_win_call(state.source_win, function()
    local width = math.max(1, util._make_floating_popup_size(contents, config))
    api.nvim_win_set_config(winid, { width = width })
    local height = api.nvim_win_call(winid, function()
      return api.nvim_win_text_height(winid, {
        max_height = config.max_height,
      }).all
    end)
    local popup = util.make_floating_popup_options(
      width,
      math.min(height, config.max_height),
      config
    )
    popup.height = math.max(1, popup.height)
    api.nvim_win_set_config(winid, popup)
  end)
end

local function render(state)
  if not is_current(state) then
    return
  end
  local contents, format = {}, 'markdown'
  local at_base = true
  local count = #state.items
  if count == 0 then
    no_information(state.config)
    return
  end
  api.nvim_buf_clear_namespace(state.bufnr, namespace, 0, -1)
  for _, item in ipairs(state.items) do
    local client, result = item.client, item.levels[item.level]
    at_base = at_base and item.level == 0
    if count > 1 then
      contents[#contents + 1] = string.format('# %s', client.name)
    end
    local plaintext = type(result.contents) == 'table'
      and result.contents.kind == 'plaintext'
    if plaintext and count == 1 then
      format = 'plaintext'
    end
    if plaintext and count > 1 then
      contents[#contents + 1] = '```'
    end
    vim.list_extend(contents, result_lines(result))
    if plaintext and count > 1 then
      contents[#contents + 1] = '```'
    end
    if result.range then
      local range =
        vim.range.lsp(state.bufnr, result.range, client.offset_encoding)
      vim.hl.range(
        state.bufnr,
        namespace,
        'LspReferenceTarget',
        { range.start_row, range.start_col },
        { range.end_row, range.end_col },
        { priority = vim.hl.priorities.user }
      )
    end
    contents[#contents + 1] = '---'
  end
  contents[#contents] = nil

  if state.winid then
    local winbuf = api.nvim_win_get_buf(state.winid)
    local modifiable = vim.bo[winbuf].modifiable
    vim.bo[winbuf].modifiable = true
    api.nvim_buf_set_lines(
      winbuf,
      0,
      -1,
      false,
      at_base and state.base_lines or contents
    )
    vim.bo[winbuf].modifiable = modifiable
    vim.bo[winbuf].filetype = format
    resize(state, winbuf)
    return
  end

  local winbuf, winid =
    vim.lsp.util.open_floating_preview(contents, format, state.config)
  state.winid = winid
  state.base_lines = api.nvim_buf_get_lines(winbuf, 0, -1, false)
  resize(state, winbuf)
  states[winbuf] = state
  if
    vim.iter(state.items):any(function(item)
      return item.override ~= nil
    end)
  then
    vim.keymap.set('n', '+', function()
      M.adjust(winbuf, 1)
    end, { buffer = winbuf, silent = true })
    vim.keymap.set('n', '-', function()
      M.adjust(winbuf, -1)
    end, { buffer = winbuf, silent = true })
  end
  api.nvim_create_autocmd('WinClosed', {
    pattern = tostring(winid),
    once = true,
    callback = function()
      states[winbuf] = nil
      for _, item in ipairs(state.items) do
        if item.cancel then
          item.cancel()
        end
      end
      if api.nvim_buf_is_valid(state.bufnr) then
        api.nvim_buf_clear_namespace(state.bufnr, namespace, 0, -1)
      end
    end,
  })
end

local function expand(state, item)
  local client, level = item.client, item.level + 1
  local timer = assert(vim.uv.new_timer())
  local request_ids = {}
  local finished = false
  local function finish(err, result, can_increase, cancel)
    if finished then
      return
    end
    finished = true
    item.cancel = nil
    timer:stop()
    timer:close()
    if cancel then
      for _, id in ipairs(request_ids) do
        client:cancel_request(id)
      end
    end
    if not is_current(state) or is_cancelled(err) then
      return
    end
    if err or #result_lines(result) == 0 then
      item.blocked = true
      if err then
        log_error(client, err)
      end
      return
    end
    item.levels[level] = result
    item.level = level
    if not can_increase then
      item.max_level = level
    end
    render(state)
  end
  item.cancel = function()
    finish('superseded', nil, nil, true)
  end
  timer:start(
    request_timeout_ms,
    0,
    vim.schedule_wrap(function()
      finish('LSP hover request timed out', nil, nil, true)
    end)
  )

  -- exec_cmd does not return a request ID; capture requests sent by the override.
  local request = client.request
  client.request = function(self, ...)
    local ok, id = request(self, ...)
    if ok and id then
      request_ids[#request_ids + 1] = id
    end
    return ok, id
  end
  local ok, err =
    pcall(item.override, client, state.bufnr, item.params, level, finish)
  client.request = request
  if not ok then
    finish(err)
  end
end

function M.adjust(winbuf, delta)
  local state = states[winbuf]
  if
    not state
    or api.nvim_get_current_win() ~= state.winid
    or not is_current(state)
  then
    return
  end
  local changed = false
  for _, item in ipairs(state.items) do
    if delta < 0 then
      if item.cancel then
        item.cancel()
      end
      if item.level > 0 then
        item.level = item.level - 1
        changed = true
      end
    elseif
      item.override
      and not item.cancel
      and not item.blocked
      and (not item.max_level or item.level < item.max_level)
    then
      expand(state, item)
    end
  end
  if changed then
    render(state)
  end
end

function M.open(config)
  config = vim.tbl_deep_extend('force', {
    border = 'rounded',
    focus_id = 'textDocument/hover',
    max_width = 80,
    max_height = 20,
  }, config or {})
  local bufnr, source_win =
    api.nvim_get_current_buf(), api.nvim_get_current_win()
  if states[bufnr] and states[bufnr].winid == source_win then
    return
  end
  if config.focus ~= false and config.focusable ~= false then
    for _, win in ipairs(api.nvim_tabpage_list_wins(0)) do
      if
        vim.w[win][config.focus_id] == bufnr
        and api.nvim_win_get_config(win).relative ~= ''
      then
        local state = states[api.nvim_win_get_buf(win)]
        if state and state.winid == win and not is_current(state) then
          api.nvim_win_close(win, true)
        else
          api.nvim_set_current_win(win)
          return
        end
      end
    end
  end

  generation = generation + 1
  if cancel_initial then
    cancel_initial()
  end
  for _, state in pairs(states) do
    for _, item in ipairs(state.items) do
      if item.cancel then
        item.cancel()
      end
    end
  end
  local method = 'textDocument/hover'
  local clients = vim.lsp.get_clients({ bufnr = bufnr, method = method })
  if #clients == 0 then
    no_information(config)
    return
  end
  local state = {
    bufnr = bufnr,
    source_win = source_win,
    cursor = api.nvim_win_get_cursor(source_win),
    changedtick = api.nvim_buf_get_changedtick(bufnr),
    generation = generation,
    config = config,
    items = {},
  }
  local results, pending = {}, {}
  local timer
  local finished, dispatching = false, true
  local function finish(discard)
    if finished then
      return
    end
    finished = true
    cancel_initial = nil
    if timer and not timer:is_closing() then
      timer:close()
    end
    for client, id in pairs(pending) do
      if client.requests[id] then
        client:cancel_request(id)
      end
    end
    if discard or not is_current(state) then
      return
    end
    local cancelled = false
    local lsp = require('toolchain.lsp')
    local ids = vim.tbl_keys(results)
    table.sort(ids)
    for _, id in ipairs(ids) do
      local response = results[id]
      local client = vim.lsp.get_client_by_id(id)
      local err = response.err
      local result = response.result
      if is_cancelled(err) then
        cancelled = true
      elseif client and err then
        log_error(client, err)
      elseif client and #result_lines(result) > 0 then
        state.items[#state.items + 1] = {
          client = client,
          params = response.params,
          override = lsp.get(client.name, 'hover'),
          level = 0,
          levels = { [0] = result },
        }
      end
    end
    if #state.items > 0 or not cancelled then
      render(state)
    end
  end

  cancel_initial = function()
    finish(true)
  end
  for _, client in ipairs(clients) do
    if finished then
      break
    end
    local params =
      vim.lsp.util.make_position_params(source_win, client.offset_encoding)
    local ok, id = client:request(method, params, function(err, result)
      if finished or results[client.id] then
        return
      end
      results[client.id] = { err = err, result = result, params = params }
      pending[client] = nil
      if not dispatching and not next(pending) then
        finish()
      end
    end, bufnr)
    -- In-process clients can reply before request() returns its ID.
    if ok and id and not results[client.id] then
      if finished then
        client:cancel_request(id)
      else
        pending[client] = id
      end
    end
  end
  dispatching = false
  if not next(pending) then
    finish()
  elseif not finished then
    timer = vim.defer_fn(finish, request_timeout_ms)
  end
end

return M
