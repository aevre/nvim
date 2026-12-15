local M = {}

---@param prompt string
---@param callback fun(value?: string)
function M.input(prompt, callback)
  ---@type lib.input.Opts
  local opts = {
    prompt = prompt,
    win = {
      wo = {
        winhighlight = 'Normal:TaskNormal,FloatBorder:TaskBorder,FloatTitle:TaskTitle',
      },
    },
  }
  vim.ui.input(opts, callback)
end

return M
