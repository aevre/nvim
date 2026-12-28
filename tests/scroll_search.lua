-- Run from the repository root: nvim --headless -u NONE -c 'luafile tests/scroll_search.lua'
vim.opt.rtp:prepend('.')
vim.o.scrolloff = 10
local api = vim.api
local win = api.nvim_get_current_win()
api.nvim_buf_set_lines(
  0,
  0,
  -1,
  false,
  vim.tbl_map(function(line)
    return line % 60 == 0 and 'needle' or tostring(line)
  end, vim.fn.range(1, 240))
)
require('lib.scroll').setup()
local states = require('lib.scroll.state').all()
local function input(keys)
  api.nvim_input(vim.keycode(keys))
end
local function check(ok, message)
  if not ok then
    api.nvim_err_writeln(message)
    vim.cmd.cquit()
  end
end

local phase = 'preview'
api.nvim_create_autocmd('WinScrolled', {
  callback = function()
    if not vim.v.event[tostring(win)] then
      return
    end
    local cursor = api.nvim_win_get_cursor(win)[1]
    local active = states[win] and states[win].animation
    if phase == 'preview' and vim.fn.getcmdline() == 'needle' then
      check(cursor == 60 and not active, 'Search preview was animated')
      phase = 'confirm'
      vim.schedule(function()
        input('<CR>')
      end)
    elseif phase == 'repeat' and active and cursor > 60 and cursor < 120 then
      phase = 'land'
      vim.schedule(function()
        input('n')
      end)
    elseif phase == 'land' and not active and cursor == 180 then
      vim.schedule(function()
        vim.cmd('qa!')
      end)
    end
  end,
})
api.nvim_create_autocmd('SafeState', {
  callback = function()
    if phase == 'confirm' and vim.fn.getcmdtype() == '' then
      check(
        api.nvim_win_get_cursor(win)[1] == 60,
        'Search did not land on its match'
      )
      phase = 'repeat'
      vim.schedule(function()
        input('n')
      end)
    end
  end,
})
vim.defer_fn(function()
  input('/needle')
end, 30)
vim.defer_fn(function()
  check(false, 'Timed out during search phase: ' .. phase)
end, 2000)
