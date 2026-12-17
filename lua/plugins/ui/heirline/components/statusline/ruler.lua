return {
  {
    provider = '',
    hl = function(self)
      return { fg = self.pill_bg, bg = self.bar_bg }
    end,
  },
  {
    provider = '%P %(%l:%c%) ',
    hl = function(self)
      return {
        bg = self.pill_bg,
        fg = self.mode_pill_fgs[self.mode_key],
        bold = true,
      }
    end,
  },
}
