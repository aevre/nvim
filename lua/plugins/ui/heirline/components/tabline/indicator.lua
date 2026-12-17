local icons = require('config.icons')

return {
  static = {
    icon = (icons.bufferline and icons.bufferline.indicator or '▎') .. ' ',
  },
  provider = function(self)
    return self.icon
  end,
  hl = function(self)
    local primary_fg = self.palette.primary_fg or self.palette.primary
    if self.is_active then
      return {
        fg = primary_fg,
        bg = self.tab_active_bg,
        bold = true,
      }
    else
      return {
        fg = self.palette.comment,
        bg = self.tab_inactive_bg,
        bold = false,
      }
    end
  end,
}
