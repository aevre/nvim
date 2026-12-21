local M = {}
local ui = require('lib.cmdline.ui')
local valid_win, close, chunks_text = ui.valid_win, ui.close, ui.chunks_text
local notify = require('lib.notify')
local config
local history_buf
local history_win
local history_prev_win
local history_command
local history_generation = 0
local notify_empty_history

---@return nil Close history and restore the previously active window.
local function close_history()
  local previous = history_prev_win
  history_win, history_buf = close(history_win, history_buf)
  history_prev_win = nil
  if valid_win(previous) then
    pcall(vim.api.nvim_set_current_win, previous)
  end
end

---@param entries lib.cmdline.HistoryEntry[] UI2 message history entries.
local function show_history(entries)
  close_history()
  local messages = {}
  for _, entry in ipairs(entries) do
    local entry_lines = chunks_text(entry[2] or {})
    if entry[3] and #messages > 0 then
      local previous = messages[#messages]
      previous[#previous] = previous[#previous] .. entry_lines[1]
      for index = 2, #entry_lines do
        previous[#previous + 1] = entry_lines[index]
      end
    elseif #entry_lines > 1 or entry_lines[1] ~= '' then
      messages[#messages + 1] = entry_lines
    end
  end
  local lines = {}
  for index = #messages, 1, -1 do
    vim.list_extend(lines, messages[index])
  end
  if #lines == 0 then
    for _, record in ipairs(notify.history()) do
      local message = type(record.message) == 'table'
          and table.concat(record.message, ' ')
        or tostring(record.message or '')
      local title = type(record.title) == 'table' and record.title[1]
        or record.title
      lines[#lines + 1] = ('%s%s'):format(
        title and title ~= '' and (title .. ': ') or '',
        message
      )
    end
  end
  if #lines == 0 then
    notify_empty_history()
    return
  end

  history_prev_win = vim.api.nvim_get_current_win()
  history_buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_set_option_value('buftype', 'nofile', { buf = history_buf })
  vim.api.nvim_set_option_value('bufhidden', 'wipe', { buf = history_buf })
  vim.api.nvim_set_option_value('modifiable', true, { buf = history_buf })
  vim.api.nvim_buf_set_lines(history_buf, 0, -1, false, lines)
  vim.api.nvim_set_option_value('modifiable', false, { buf = history_buf })

  vim.keymap.set(
    'n',
    'q',
    close_history,
    { buffer = history_buf, silent = true, nowait = true }
  )
  vim.keymap.set(
    'n',
    '<Esc>',
    close_history,
    { buffer = history_buf, silent = true, nowait = true }
  )

  local width =
    math.max(40, math.min(vim.o.columns - 4, math.floor(vim.o.columns * 0.8)))
  local height = math.max(1, math.min(#lines, vim.o.lines - 4))

  history_win = ui.open(history_buf, true, {
    relative = 'editor',
    row = math.max(0, math.floor((vim.o.lines - height) / 2)),
    col = math.max(0, math.floor((vim.o.columns - width) / 2)),
    width = width,
    height = height,
    style = 'minimal',
    border = config.cmdline.opts.border,
    title = ' Messages ',
    title_pos = 'center',
    zindex = 210,
  })
  vim.api.nvim_set_option_value(
    'winhighlight',
    'Normal:CmdlineNormal,FloatBorder:CmdlineBorder,FloatTitle:CmdlineTitle',
    { win = history_win }
  )
  vim.api.nvim_set_option_value('wrap', true, { win = history_win })
  vim.api.nvim_win_set_cursor(history_win, { 1, 0 })
end

local confirmation_buf, confirmation_win
local confirmation_chunks, confirmation_prompt
local confirmation_key_ns =
  vim.api.nvim_create_namespace('cmdline.confirmation')
local confirmation_scroll_ns =
  vim.api.nvim_create_namespace('cmdline.confirmation.scroll')
local confirmation_scroll = {
  ['<C-D>'] = [[\<C-F>]],
  ['<C-U>'] = [[\<C-B>]],
  ['<ScrollWheelDown>'] = [[\<C-E>]],
  ['<ScrollWheelUp>'] = [[\<C-Y>]],
}
local generation = 0
local forwarded_messages = {}
local pending_messages = {}
local flush_scheduled = false
local next_notification_id = 0

local function close_confirmation()
  vim.on_key(nil, confirmation_key_ns)
  confirmation_win, confirmation_buf = close(confirmation_win, confirmation_buf)
end

local function update_confirmation_scroll()
  if not valid_win(confirmation_win) then
    return
  end
  local info = vim.fn.getwininfo(confirmation_win)[1]
  if not info then
    return
  end
  local line_count = vim.api.nvim_buf_line_count(confirmation_buf)
  local topspill = info.topline - 1
  local botspill = line_count - info.botline
  vim.api.nvim_buf_clear_namespace(
    confirmation_buf,
    confirmation_scroll_ns,
    0,
    -1
  )
  if topspill > 0 then
    vim.api.nvim_buf_set_extmark(
      confirmation_buf,
      confirmation_scroll_ns,
      info.topline - 1,
      0,
      {
        virt_text = { { (' ↑ %d '):format(topspill), 'MoreMsg' } },
        virt_text_pos = 'right_align',
      }
    )
  end
  if botspill > 0 then
    vim.api.nvim_buf_set_extmark(
      confirmation_buf,
      confirmation_scroll_ns,
      info.botline - 1,
      0,
      {
        virt_text = { { (' ↓ %d '):format(botspill), 'MoreMsg' } },
        virt_text_pos = 'right_align',
      }
    )
  end
end

local function handle_confirmation_key(typed)
  local key = vim.fn.keytrans(typed)
  local command = confirmation_scroll[key]
  if key:find('ScrollWheel', 1, true) then
    command = (tonumber(vim.o.mousescroll:match('ver:(%d+)')) or 3) .. command
  end
  if not command or not valid_win(confirmation_win) then
    return
  end
  local before = vim.fn.getwininfo(confirmation_win)[1]
  vim.fn.win_execute(confirmation_win, ('exe "norm! %s"'):format(command))
  local after = vim.fn.getwininfo(confirmation_win)[1]
  if before and after and after.topline ~= before.topline then
    update_confirmation_scroll()
    vim.api.nvim__redraw({ flush = true, win = confirmation_win })
  end
  return ''
end

local function confirmation_on_key(_, typed)
  return handle_confirmation_key(typed)
end

local function clear_confirmation()
  confirmation_chunks, confirmation_prompt = nil, nil
  close_confirmation()
end

local function render_confirmation()
  confirmation_win, confirmation_buf = close(confirmation_win, confirmation_buf)
  local lines = chunks_text(confirmation_chunks)
  while #lines > 1 and lines[#lines] == '' do
    table.remove(lines)
  end
  if confirmation_prompt and confirmation_prompt ~= '' then
    table.insert(lines, 1, confirmation_prompt)
    table.insert(lines, 2, '')
  end
  local width =
    math.max(1, math.min(vim.o.columns - 4, math.floor(vim.o.columns * 0.8)))
  local height = 0
  for _, line in ipairs(lines) do
    height = height
      + math.max(1, math.ceil(vim.fn.strdisplaywidth(line) / width))
  end
  height =
    math.max(1, math.min(height, math.floor(vim.o.lines / 2), vim.o.lines - 4))
  confirmation_buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(confirmation_buf, 0, -1, false, lines)
  vim.bo[confirmation_buf].modifiable = false
  vim.bo[confirmation_buf].bufhidden = 'wipe'
  confirmation_win = ui.open(confirmation_buf, false, {
    relative = 'editor',
    row = math.max(0, math.floor((vim.o.lines - height) / 2)),
    col = math.max(0, math.floor((vim.o.columns - width) / 2)),
    width = width,
    height = height,
    style = 'minimal',
    border = config.cmdline.opts.border,
    title = ' Confirm ',
    title_pos = 'center',
    focusable = false,
    mouse = true,
    zindex = 190,
  })
  vim.wo[confirmation_win].wrap = true
  vim.wo[confirmation_win].winhighlight =
    'Normal:CmdlineNormal,FloatBorder:CmdlineBorder,FloatTitle:CmdlineTitle'
  if vim.api.nvim_buf_line_count(confirmation_buf) > height then
    update_confirmation_scroll()
    vim.on_key(confirmation_on_key, confirmation_key_ns)
  end
  -- The input float may have flushed before this scheduled window was opened.
  vim.api.nvim__redraw({ flush = true, win = confirmation_win })
end

local function merge_message(messages, chunks, replace_last, append, id)
  local index
  if id ~= nil then
    for i, message in ipairs(messages) do
      if message.id == id then
        index = i
        break
      end
    end
  end
  local matching_id = index ~= nil
  if not index and (append or replace_last) and #messages > 0 then
    index = #messages
  end
  local message = index and messages[index]
  if not message then
    next_notification_id = next_notification_id + 1
    message =
      { notification_id = 'cmdline.nvim:message:' .. next_notification_id }
    messages[#messages + 1] = message
  end
  if append and not matching_id and message.chunks then
    vim.list_extend(message.chunks, vim.deepcopy(chunks))
  else
    message.chunks = vim.deepcopy(chunks)
  end
  if not append or matching_id then
    message.id = id
  end
  return message
end

notify_empty_history = function()
  notify.notify('No messages', vim.log.levels.INFO, { title = 'Messages' })
end

local function notify_message(message)
  local text = table.concat(chunks_text(message.chunks), '\n')
  if text:match('%S') then
    notify.notify(text, message.level, {
      title = message.title or 'Messages',
      id = message.notification_id,
    })
  end
end

local function message_level(kind)
  if
    kind == 'emsg'
    or kind == 'echoerr'
    or kind == 'lua_error'
    or kind == 'rpc_error'
  then
    return vim.log.levels.ERROR
  end
  if kind == 'wmsg' then
    return vim.log.levels.WARN
  end
  return vim.log.levels.INFO
end

local function should_notify_message(kind)
  return vim.tbl_contains({
    '',
    'echo',
    'echomsg',
    'lua_print',
    'progress',
    'list_cmd',
    'shell_out',
    'shell_err',
    'shell_ret',
    'emsg',
    'echoerr',
    'lua_error',
    'rpc_error',
    'wmsg',
    'quickfix',
    'search_cmd',
    'shell_cmd',
    'undo',
    'verbose',
    'wildlist',
  }, kind)
end

local function is_search_message(kind, chunks)
  if kind ~= 'wmsg' and kind ~= 'emsg' then
    return false
  end
  local text = table.concat(chunks_text(chunks), '\n')
  return text:match('E486') ~= nil
    or text:lower():match('search hit') ~= nil
    or text:lower():match('pattern not found') ~= nil
end

---@param event string UI2 event name.
---@param ... any Event payload for the selected message event.
---@return boolean?, boolean? Whether the event was handled and whether the next prompt should be hidden.
function M.handle(event, ...)
  local args = { ... }
  if event == 'cmdline_show' then
    if args[3] == ':' then
      history_command = table
        .concat(chunks_text(args[1] or {}), '\n')
        :match('^%s*messages%s*$') ~= nil
    end
    if confirmation_chunks then
      local prompt = args[4]
      if not confirmation_prompt and prompt and prompt ~= '' then
        confirmation_prompt = prompt
      end
      return false, true
    end
  elseif event == 'msg_show' then
    if not config.messages.enabled then
      return
    end
    local kind, chunks = args[1], args[2]
    local replace_last, append, id = args[3], args[5], args[6]
    if kind == 'search_cmd' then
      return
    end
    if kind == 'progress' and id == 'nvim.completion' then
      return true
    end
    if kind == 'shell_cmd' then
      local previous = forwarded_messages[#forwarded_messages]
      forwarded_messages = previous
          and { { notification_id = previous.notification_id } }
        or {}
      return
    end
    if
      kind ~= 'search_count'
      and kind ~= 'confirm'
      and not should_notify_message(kind)
    then
      kind = ''
    end
    if kind == 'search_count' then
      return
    end
    if
      not append
      and not replace_last
      and table.concat(chunks_text(chunks), '\n'):match('%S') == nil
    then
      return true
    end
    if kind == 'confirm' then
      pending_messages = {}
      confirmation_chunks, confirmation_prompt = chunks, nil
      local scheduled_generation = generation
      vim.schedule(function()
        if
          scheduled_generation == generation
          and config.messages.enabled
          and confirmation_chunks
        then
          render_confirmation()
        end
      end)
      return true
    end
    if
      (
        config.messages.view_search
        and config.cmdline.enabled
        and is_search_message(kind, chunks)
      )
      or kind == ''
      or should_notify_message(kind)
    then
      pending_messages[#pending_messages + 1] =
        { kind, chunks, replace_last, append, id }
      if not flush_scheduled then
        flush_scheduled = true
        local scheduled_generation = generation
        vim.schedule(function()
          if
            scheduled_generation ~= generation or not config.messages.enabled
          then
            return
          end
          local pending = pending_messages
          pending_messages, flush_scheduled = {}, false
          local dirty = {}
          for _, item in ipairs(pending) do
            local message = merge_message(
              forwarded_messages,
              item[2],
              item[3],
              item[4],
              item[5]
            )
            message.level = message_level(item[1])
            message.title = item[1] == 'lua_print' and 'Lua' or nil
            dirty[message] = true
          end
          for _, message in ipairs(forwarded_messages) do
            if dirty[message] then
              notify_message(message)
            end
          end
        end)
      end
      return true
    end
  elseif event == 'cmdline_hide' then
    local handled_confirmation = confirmation_chunks ~= nil
    if handled_confirmation then
      generation = generation + 1
      confirmation_chunks, confirmation_prompt = nil, nil
      vim.schedule(close_confirmation)
    end
    if history_command then
      history_command = nil
      if not args[2] then
        history_generation = history_generation + 1
        local scheduled_generation = history_generation
        vim.schedule(function()
          if
            scheduled_generation == history_generation
            and config.messages.enabled
          then
            notify_empty_history()
          end
        end)
      end
    end
    return handled_confirmation and true or nil
  elseif event == 'msg_history_show' then
    if not config.messages.enabled then
      return
    end
    history_generation = history_generation + 1
    local scheduled_generation = generation
    vim.schedule(function()
      if scheduled_generation == generation and config.messages.enabled then
        show_history(args[1] or {})
      end
    end)
    return true
  elseif event == 'msg_clear' or event == 'msg_history_clear' then
    if not config.messages.enabled then
      return
    end
    if event == 'msg_history_clear' then
      vim.schedule(close_history)
    else
      generation = generation + 1
      pending_messages, forwarded_messages, flush_scheduled = {}, {}, false
      vim.schedule(function()
        notify.dismiss()
        clear_confirmation()
      end)
    end
    return true
  end
end

---@param opts lib.cmdline.ResolvedConfig Complete merged plugin configuration.
function M.configure(opts)
  config = opts
end

function M.close()
  generation = generation + 1
  history_generation = history_generation + 1
  history_command = nil
  pending_messages, forwarded_messages, flush_scheduled = {}, {}, false
  close_history()
  clear_confirmation()
end

M.close_history = close_history
return M
