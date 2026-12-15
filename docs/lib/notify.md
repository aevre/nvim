# lib.notify

[English](notify.md) | [简体中文](notify.zh-CN.md)

[Local Libraries](libraries.md)

Startup installs `lib.notify` as the `vim.notify` handler and enables LSP progress. Regular notifications open stacked floating windows and keep a session history. The Fidget surface shows transient messages and progress in a separate stack with its own history. Use `<leader>n` for notification history or `<leader>fn` for Fidget history. [Startup settings](../../lua/config/lib/notify.lua) · [Keymaps](../../lua/plugins/qol/fzf.lua)

## Notifications and progress

```lua
local notify = require('lib.notify')

vim.notify('Index updated', vim.log.levels.INFO, { title = 'Workspace' })
local token = notify.fidget.send('Index', 'Scanning', { spinner = true })
-- From later callbacks for the same operation
notify.fidget.update(token, 'Writing index')
notify.fidget.finish(token, 'Index updated')
```

Use per-notification `title`, `timeout`, and `id` options to label, time, and update a notification. `timeout = false` keeps it visible until dismissed. Reusing an active `id` updates the notification. `history()` reads regular history, `clear_history()` clears it, and `dismiss({ pending = true })` also dismisses Fidget. Use `picker({ kind = 'fidget' })` for the separate Fidget history. The picker supports `fzf`, `telescope`, and `select` backends, subject to availability.

## Routing and setup

`setup(opts)` accepts display options such as `timeout`, `border`, `max_visible`, `animation`, and `lsp_progress`. Its `routes` match events in order. `exact` and `prefix` match tags, and `message` accepts Vim regular expressions. For example, startup routes save confirmations to `fidget` and sends other `notify` and `msg.show.*` events to the regular notification backend. [Startup settings](../../lua/config/lib/notify.lua)

`emit(tag, level, content, data, meta)` publishes an event. `subscribe(id, match, min_level, handler[, backend])` registers a listener and returns an unsubscribe function. Named backends receive events selected by the routes. `restore()` restores the previous `vim.notify` and tears down this setup's LSP progress integration. `:checkhealth lib.notify` reports the installation state. [API](../../lua/lib/notify/init.lua) · [Options](../../lua/lib/notify/config.lua) · [lib.cmdline](cmdline.md)
