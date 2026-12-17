return {
  provider = function(self)
    return string.rep(' ', self.buffer_padding or 0)
  end,
  hl = function(self)
    return {
      bg = self.is_active and self.tab_active_bg or self.tab_inactive_bg,
    }
  end,
}
