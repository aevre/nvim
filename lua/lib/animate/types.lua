---@alias lib.animate.easing.Fn fun(time: number, begin: number, change: number, duration: number): number

---@class lib.animate.Duration
---@field step? number duration step in ms
---@field total? number total duration in ms

---@class lib.animate.Config
---@field duration? lib.animate.Duration|number
---@field easing? string|lib.animate.easing.Fn
---@field fps? number

---@class lib.animate.Opts: lib.animate.Config
---@field buf? number
---@field int? boolean Round values to integers
---@field id? number|string

---@class lib.animate.Ctx
---@field done boolean
---@field animation lib.animate.Animation
---@field prev number

---@alias lib.animate.callback fun(value: number, ctx: lib.animate.Ctx)

---@alias lib.animate.easing.Name string
---@class lib.animate.Easing
---@field [string] lib.animate.easing.Fn

---@class lib.animate.Animation
---@field id number|string
---@field easing lib.animate.easing.Fn
---@field opts lib.animate.Opts
---@field timer? uv.uv_timer_t
---@field steps? number[]
---@field _step? number
