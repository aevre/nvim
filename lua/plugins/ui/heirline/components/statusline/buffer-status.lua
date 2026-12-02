local items = {
  {
    icon = ' ',
    severity = vim.diagnostic.severity.ERROR,
    group = 'DiagnosticError',
  },
  {
    icon = ' ',
    severity = vim.diagnostic.severity.WARN,
    group = 'DiagnosticWarn',
  },
  {
    icon = ' ',
    severity = vim.diagnostic.severity.INFO,
    group = 'DiagnosticInfo',
  },
  {
    icon = ' ',
    severity = vim.diagnostic.severity.HINT,
    group = 'DiagnosticHint',
  },
  { icon = ' ', key = 'add', group = 'MiniDiffSignAdd' },
  { icon = ' ', key = 'change', group = 'MiniDiffSignChange' },
  { icon = ' ', key = 'delete', group = 'MiniDiffSignDelete' },
}

vim.api.nvim_create_autocmd('User', {
  pattern = 'MiniDiffUpdated',
  callback = function()
    vim.cmd.redrawstatus()
  end,
})

local component = {
  condition = function(self)
    self.diagnostics = vim.diagnostic.count(0)
    self.diff = vim.b.minidiff_summary or {}
    for _, item in ipairs(items) do
      local count = item.severity and self.diagnostics[item.severity]
        or self.diff[item.key]
      if count and count > 0 then
        return true
      end
    end
    return false
  end,
  { provider = ' ' },
}

for _, item in ipairs(items) do
  component[#component + 1] = {
    provider = function(self)
      local count = item.severity and self.diagnostics[item.severity]
        or self.diff[item.key]
      return count and count > 0 and (' ' .. item.icon .. count) or nil
    end,
    hl = item.group,
  }
end

return component
