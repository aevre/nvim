---@class lib.input.Config
---@field enabled? boolean Replace `vim.ui.input` when setup runs.
---@field expand? boolean Expand the window to fit its text.
---@field titles? table<string, string> Window titles keyed by the exact input prompt.
---@field win? lib.win.Config Input window configuration.

---@alias lib.input.Highlight { [1]: integer, [2]: integer, [3]: string }

---@class lib.input.Opts: lib.input.Config
---@field prompt? string Prompt displayed in the title.
---@field scope? 'cursor'|'line'|'buffer'|'window'|'tabpage'|'editor'|'project' Input presentation scope.
---@field default? string Initial input text.
---@field completion? string Completion type accepted by `getcompletion()`.
---@field highlight? fun(text: string): lib.input.Highlight[]
