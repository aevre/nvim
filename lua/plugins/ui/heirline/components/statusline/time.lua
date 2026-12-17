return {
  {
    provider = '',
    hl = function(self)
      return {
        fg = self.mode_colors[self.mode_key],
        bg = self.pill_bg,
      }
    end,
  },
  {
    provider = function()
      return ' ' .. os.date('%H:%M') .. ' '
    end,
    hl = function(self)
      return {
        fg = self.mode_on_colors[self.mode_key],
        bg = self.mode_colors[self.mode_key],
        bold = true,
      }
    end,
  },
  {
    provider = '',
    hl = function(self)
      return { fg = self.mode_colors[self.mode_key], bg = self.bar_bg }
    end,
  },
}
