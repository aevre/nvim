local M = {}

---@type lib.input.Config
local defaults = {
  enabled = true,
  expand = true,
  win = {
    position = 'float',
    relative = 'editor',
    row = 2,
    width = 60,
    height = 1,
    border = 'rounded',
    backdrop = false,
    title_pos = 'center',
    bo = { buftype = 'prompt', filetype = 'core_input', modifiable = true },
    b = { completion = false },
    wo = {
      winhighlight = 'Normal:CmdlineNormal,FloatBorder:CmdlineBorder,FloatTitle:CmdlineTitle',
    },
  },
}
local config = vim.deepcopy(defaults)

---@param opts? lib.input.Config
function M.setup(opts)
  config = vim.tbl_deep_extend('force', vim.deepcopy(defaults), opts or {})
end

---@param opts? lib.input.Opts
---@return lib.input.Opts
function M.get(opts)
  return vim.tbl_deep_extend('force', {}, config, opts or {})
end

return M
