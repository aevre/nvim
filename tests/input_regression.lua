-- Headless regression checks for cursor-scoped input positioning.
vim.opt.rtp:prepend(vim.fn.getcwd())
local parent = vim.api.nvim_get_current_win()
vim.api.nvim_buf_set_lines(0, 0, -1, false, {
  'first',
  'second',
  'third',
  'fourth',
  'some text here',
})
vim.api.nvim_win_set_cursor(parent, { 5, 5 })

local window = require('lib.input').input(
  { scope = 'cursor', default = 'a' },
  function() end
)
local before = vim.api.nvim_win_get_config(window.win)
assert(before.relative == 'editor')
local position = vim.api.nvim_win_get_position(window.win)
local cursor_screen = vim.fn.screenpos(parent, 5, 6)
assert(position[1] + window:size().height == cursor_screen.row - 1)
assert(position[2] == math.max(0, cursor_screen.curscol - 2))
vim.api.nvim_buf_set_lines(window.buf, 0, -1, false, { 'longer input text' })
vim.api.nvim_win_set_cursor(window.win, { 1, 17 })
vim.wait(100)
local after = vim.api.nvim_win_get_config(window.win)
assert(after.relative == 'editor')
assert(vim.deep_equal(vim.api.nvim_win_get_position(window.win), position))
window:close()
vim.api.nvim_win_set_cursor(parent, { 3, 2 })
local fallback = require('lib.input').input(
  { scope = 'cursor' },
  function() end
)
local below = vim.api.nvim_win_get_config(fallback.win)
assert(below.relative == 'editor')
assert(vim.api.nvim_win_get_position(fallback.win)[1] == 3)
fallback:close()
vim.api.nvim_win_set_cursor(parent, { 5, 0 })
local edge = require('lib.input').input({ scope = 'cursor' }, function() end)
assert(vim.api.nvim_win_get_position(edge.win)[2] == 0)
edge:close()
local custom = require('lib.input').input(
  { scope = 'cursor', win = { row = 2, col = 7 } },
  function() end
)
assert(vim.api.nvim_win_get_position(custom.win)[1] == 2)
assert(vim.api.nvim_win_get_position(custom.win)[2] == 7)
custom:close()
print('input cursor anchor passed')
