-- UI2 completion progress must not become a notification.
vim.opt.rtp:prepend(vim.fn.getcwd())
local notifications = {}
package.loaded['lib.notify'] = {
  notify = function(text)
    notifications[#notifications + 1] = text
  end,
}
local messages = require('lib.cmdline.messages')
messages.configure(require('lib.cmdline.config').merge())
assert(
  messages.handle(
    'msg_show',
    'progress',
    { { 0, 'match 1 of 30' } },
    false,
    false,
    false,
    'nvim.completion'
  )
)
assert(
  messages.handle(
    'msg_show',
    'progress',
    { { 0, 'saved' } },
    false,
    false,
    false,
    'nvim.bufwrite "file"'
  )
)
vim.wait(100)
assert(vim.deep_equal(notifications, { 'saved' }), vim.inspect(notifications))
messages.close()
print('cmdline message routing passed')
