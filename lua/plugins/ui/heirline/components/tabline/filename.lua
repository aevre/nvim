local common = require('plugins.ui.heirline.components.common')

return {
  common.FileIcon,
  {
    provider = function(self)
      return (self.filename:gsub('%%', '%%%%'))
    end,
    hl = function(self)
      local diag = self.palette.diag or {}
      local primary_fg = self.palette.primary_fg or self.palette.primary
      return {
        fg = self.has_errors and (diag.error or self.palette.red)
          or self.has_warnings and (diag.warn or self.palette.yellow)
          or self.is_active and (self.palette.primary_bright or primary_fg)
          or self.palette.comment,
        bg = self.is_active and self.tab_active_bg or self.tab_inactive_bg,
        bold = self.is_active,
        italic = not self.is_active,
      }
    end,
  },
}
