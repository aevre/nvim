local command = ''
local ns = vim.api.nvim_create_namespace('heirline-showcmd')

vim.on_key(function(_, typed)
  if typed == '' or command == '' then
    return
  end
  command = ''
  vim.schedule(function()
    vim.cmd.redrawstatus()
  end)
end, ns)

return {
  {
    provider = function()
      local value = vim.trim(vim.api.nvim_eval_statusline('%S', {}).str)
      if value ~= '' then
        command = value:gsub('%%', '%%%%')
      end
      return command
    end,
    hl = function(self)
      return {
        fg = self.palette.primary_bright
          or self.palette.primary_fg
          or self.palette.pink,
        bg = self.bar_bg,
      }
    end,
  },
  { provider = ' ' },
}
