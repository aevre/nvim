-- Run from the repository root: nvim --headless -u NONE -c 'luafile tests/scroll_regression.lua'
vim.opt.rtp:prepend('.')
vim.opt.mouse = 'a'
local api = vim.api
local editor = api.nvim_get_current_win()
api.nvim_buf_set_lines(
  0,
  0,
  -1,
  false,
  vim.tbl_map(tostring, vim.fn.range(150))
)
local scroll = require('lib.scroll').setup()
local states = require('lib.scroll.state').all()
local term_buf = api.nvim_create_buf(false, true)
local term = api.nvim_open_win(term_buf, true, {
  relative = 'editor',
  row = 2,
  col = 5,
  width = 40,
  height = 8,
})
api.nvim_open_term(term_buf, {})

local function wheel(action)
  api.nvim_input_mouse('wheel', action, '', 0, 4, 10)
end

vim.defer_fn(function()
  wheel('up')
end, 30)
vim.defer_fn(function()
  api.nvim_win_close(term, true)
  api.nvim_input(vim.keycode('<C-d>'))
end, 60)

local step = 0
api.nvim_create_autocmd('WinScrolled', {
  callback = function()
    local changes = vim.v.event[tostring(editor)]
    if not changes or changes.topline == 0 then
      return
    end
    if step == 0 then
      if not states[editor].animation then
        vim.api.nvim_err_writeln(
          'First editor scroll after terminal wheel input did not animate'
        )
        vim.cmd.cquit()
      end
      step = 1
      vim.schedule(function()
        wheel('down')
      end)
    elseif step == 1 then
      -- Animation frames can also emit WinScrolled; finish once the wheel cancels it.
      if not states[editor].animation then
        step = 2
      end
    end
  end,
})
vim.on_key(function(key)
  if key == vim.keycode('<ScrollWheelDown>') then
    -- Inspect after the wheel's WinScrolled, not from an animation frame.
    api.nvim_create_autocmd('SafeState', {
      once = true,
      callback = function()
        if step ~= 2 then
          vim.api.nvim_err_writeln('Editor wheel did not scroll natively')
          vim.cmd.cquit()
        end
        scroll.disable()
        vim.cmd('qa!')
      end,
    })
  end
end)
vim.defer_fn(function()
  vim.api.nvim_err_writeln('Timed out waiting for scroll events')
  vim.cmd.cquit()
end, 2000)
