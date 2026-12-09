---@alias lib.lazygit.Color {fg?: string, bg?: string, bold?: boolean}

---@class lib.lazygit.Theme: table<number|string, lib.lazygit.Color>
---@field activeBorderColor lib.lazygit.Color
---@field cherryPickedCommitBgColor lib.lazygit.Color
---@field cherryPickedCommitFgColor lib.lazygit.Color
---@field defaultFgColor lib.lazygit.Color
---@field inactiveBorderColor lib.lazygit.Color
---@field optionsTextColor lib.lazygit.Color
---@field searchingActiveBorderColor lib.lazygit.Color
---@field selectedLineBgColor lib.lazygit.Color
---@field unstagedChangesColor lib.lazygit.Color

---@class lib.lazygit.Config: lib.terminal.Opts
---@field args? string[] Additional LazyGit command arguments.
---@field configure? boolean Configure LazyGit and generate its theme.
---@field config? table<string, any> Extra LazyGit YAML values.
---@field theme? lib.lazygit.Theme Theme fields mapped to highlight groups or terminal colors.
---@field theme_path? string Generated theme file path.

---@class lib.lazygit.Api
---@overload fun(opts?: lib.lazygit.Config): lib.terminal?
---@field setup fun(opts?: lib.lazygit.Config): lib.lazygit.Api
---@field open fun(opts?: lib.lazygit.Config): lib.terminal?
---@field log fun(opts?: lib.lazygit.Config): lib.terminal?
---@field log_file fun(opts?: lib.lazygit.Config): lib.terminal?
