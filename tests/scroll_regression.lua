-- Headless regression checks for the bundled scroll implementation.
vim.opt.rtp:prepend(vim.fn.getcwd())
local win = vim.api.nvim_get_current_win()
local buf = vim.api.nvim_create_buf(false, true)
vim.api.nvim_win_set_buf(win, buf)
local animations = {}
package.loaded['lib.animate'] = setmetatable({
  setup = function() end,
  enabled = function()
    return true
  end,
}, {
  __call = function(_, from, to, callback)
    local animation = {
      from = from,
      to = to,
      callback = callback,
      stopped = false,
      stop = function(self)
        self.stopped = true
      end,
    }
    animations[#animations + 1] = animation
    return animation
  end,
})
local scroll = require('lib.scroll')
vim.o.lines, vim.o.columns = 24, 40
vim.wo[win].wrap, vim.wo[win].smoothscroll, vim.wo[win].scrolloff =
  true, true, 0
local lines = {}
for i = 1, 100 do
  lines[i] = 'line ' .. i
end
lines[20] = string.rep('x', 240)
vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
scroll.setup({
  filter = function()
    return true
  end,
})

local function set_view(topline, lnum)
  vim.api.nvim_win_call(win, function()
    vim.fn.winrestview({ topline = topline, lnum = lnum, col = 0 })
  end)
end

set_view(10, 10)
require('lib.scroll.state').get(win).current =
  vim.deepcopy(vim.fn.winsaveview())
set_view(20, 20)
scroll.check(win)
local expected = vim.api.nvim_win_text_height(win, {
  start_row = 9,
  end_row = 19,
  end_vcol = 0,
}).all
assert(
  animations[1] and animations[1].to == expected,
  'wrapped-line distance was overcounted'
)

set_view(11, 11)
scroll.check(win)
assert(animations[1].stopped, 'small scroll did not stop the stale animation')

local in_fast_event
vim.notify = function()
  in_fast_event = vim.in_fast_event()
end
scroll.disable()
scroll.setup({
  debug = true,
  filter = function()
    return true
  end,
})
assert(
  vim.wait(300, function()
    return in_fast_event ~= nil
  end),
  'debug timer did not run'
)
assert(not in_fast_event, 'debug notification ran in a fast event')
scroll.disable()

local errors = {}
local health = vim.health
local old = { health.start, health.ok, health.error }
health.start, health.ok = function() end, function() end
health.error = function(message)
  errors[#errors + 1] = message
end
require('lib.scroll.health').check()
health.start, health.ok, health.error = unpack(old)
assert(#errors == 0, 'healthcheck failed while lib.animate is available')
print('bundled scroll regression checks passed')
