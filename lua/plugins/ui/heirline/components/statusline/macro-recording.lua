local conditions = require('heirline.conditions')

return {
  condition = conditions.is_active,
  init = function(self)
    self.reg_recording = vim.fn.reg_recording()
  end,
  {
    condition = function(self)
      return self.reg_recording ~= ''
    end,
    {
      provider = ' 󰻃 ',
      hl = function(self)
        return { fg = self.palette.pink, bg = self.bar_bg }
      end,
    },
    {
      provider = function(self)
        return self.reg_recording
      end,
      hl = function(self)
        return {
          fg = self.palette.primary_fg or self.palette.primary,
          bg = self.bar_bg,
          bold = true,
        }
      end,
    },
  },
  update = { 'RecordingEnter', 'RecordingLeave' },
}
