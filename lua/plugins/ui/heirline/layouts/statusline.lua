local common = require('plugins.ui.heirline.components.common')
local statusline = require('plugins.ui.heirline.components.statusline')

local has_branch = function()
  return vim.b.minigit_summary ~= nil
end

return {
  init = function(self)
    local theme = require('theme')
    self.palette = theme.get_palette()
    self.transparent = theme.opts.transparent == true
    self.bar_bg = self.transparent and 'NONE' or self.palette.bg_dim
    self.pill_bg = self.palette.bg_highlight

    local on = self.palette.on or {}
    local on_primary = self.palette.on_primary or self.palette.bg
    local primary_fg = self.palette.primary_fg or self.palette.primary

    self.mode_colors = {
      n = self.palette.primary,
      i = self.palette.green,
      v = self.palette.pink,
      V = self.palette.pink,
      ['\22'] = self.palette.pink,
      c = self.palette.diag.error or self.palette.red,
      s = self.palette.yellow,
      S = self.palette.yellow,
      ['\19'] = self.palette.yellow,
      R = self.palette.purple,
      r = self.palette.purple,
      ['!'] = self.palette.diag.error or self.palette.red,
      t = self.palette.teal or self.palette.green,
    }

    self.mode_on_colors = {
      n = on_primary,
      i = on.green or on_primary,
      v = on.pink or on_primary,
      V = on.pink or on_primary,
      ['\22'] = on.pink or on_primary,
      c = on.error or on_primary,
      s = on.yellow or on_primary,
      S = on.yellow or on_primary,
      ['\19'] = on.yellow or on_primary,
      R = on.purple or on_primary,
      r = on.purple or on_primary,
      ['!'] = on.error or on_primary,
      t = on.teal or on_primary,
    }

    self.mode_pill_fgs = {
      n = primary_fg,
      i = self.palette.green,
      v = self.palette.pink,
      V = self.palette.pink,
      ['\22'] = self.palette.pink,
      c = self.palette.diag.error or self.palette.red,
      s = self.palette.yellow,
      S = self.palette.yellow,
      ['\19'] = self.palette.yellow,
      R = self.palette.purple,
      r = self.palette.purple,
      ['!'] = self.palette.diag.error or self.palette.red,
      t = self.palette.teal or self.palette.green,
    }

    self.mode = vim.fn.mode(1)
    self.mode_key = self.mode:sub(1, 1)
    self.has_branch = has_branch()
  end,

  hl = function(self)
    return { fg = self.palette.fg, bg = self.bar_bg }
  end,

  statusline.Mode,
  statusline.Branch,
  statusline.Filename,
  statusline.BufferStatus,
  common.Align,
  statusline.MacroRecording,
  common.Align,
  statusline.Profile,
  statusline.Encoding,
  statusline.FileSize,
  statusline.Ruler,
  statusline.Time,
}
