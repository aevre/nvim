---@class lib.scroll.View
---@field lnum integer
---@field col integer
---@field coladd integer
---@field curswant integer
---@field topline integer
---@field topfill integer
---@field leftcol integer
---@field skipcol integer

---@class lib.scroll.AnimateConfig: lib.animate.Config
---@field delay? number

---@class lib.scroll.Config
---@field enabled? boolean
---@field animate? lib.animate.Config
---@field animate_repeat? lib.scroll.AnimateConfig
---@field filter? fun(buf: integer): boolean
---@field debug? boolean

---@class lib.scroll.State
---@field animation? lib.animate.Animation
---@field win integer
---@field buf integer
---@field view lib.scroll.View
---@field current lib.scroll.View
---@field target lib.scroll.View
---@field changedtick number
---@field last number
---@field _wo table<string, any>
