local icons = require('config.icons')
local utils = require('heirline.utils')
local labels = require('plugins.ui.heirline.labels')
local tabline = require('plugins.ui.heirline.components.tabline')

local buflist_cache = {}
local last_active_buf

vim.api.nvim_create_autocmd('WinLeave', {
  callback = function()
    if vim.api.nvim_win_get_config(0).relative == '' and vim.bo.buflisted then
      last_active_buf = vim.api.nvim_get_current_buf()
    end
  end,
})
local get_bufs = function()
  return vim.tbl_filter(function(bufnr)
    return vim.api.nvim_get_option_value('buflisted', { buf = bufnr })
  end, vim.api.nvim_list_bufs())
end

vim.api.nvim_create_autocmd({ 'VimEnter', 'UIEnter', 'BufAdd', 'BufDelete' }, {
  callback = function()
    vim.schedule(function()
      local buffers = get_bufs()
      for i, v in ipairs(buffers) do
        buflist_cache[i] = v
      end
      for i = #buffers + 1, #buflist_cache do
        buflist_cache[i] = nil
      end

      if #buflist_cache > 1 then
        vim.o.showtabline = 2
      elseif vim.o.showtabline ~= 1 then
        vim.o.showtabline = 1
      end
    end)
  end,
})

local BufferBlock = {
  static = {
    buffer_min_width = 20,
    filename_max_length = 18,
  },
  init = function(self)
    self.is_active = self.bufnr == self.active_buf
    -- File
    self.filepath = vim.api.nvim_buf_get_name(self.bufnr)
    self.filename = self.filepath == '' and '[No Name]'
      or vim.fn.fnamemodify(self.filepath, ':t')
    local label = self.filepath ~= ''
      and vim.bo[self.bufnr].buftype == ''
      and labels.get(self.filepath)
    if label then
      self.filename = label
    elseif #self.filename > self.filename_max_length then
      self.filename = self.filename:sub(1, self.filename_max_length) .. '...'
    end

    -- Diagnostics
    local diagnostics = vim.diagnostic.get(self.bufnr)
    self.errors = #vim.tbl_filter(function(d)
      return d.severity == vim.diagnostic.severity.ERROR
    end, diagnostics)
    self.warnings = #vim.tbl_filter(function(d)
      return d.severity == vim.diagnostic.severity.WARN
    end, diagnostics)
    self.has_errors = self.errors > 0
    self.has_warnings = self.warnings > 0

    -- Padding
    local current_width = 4 + vim.fn.strdisplaywidth(self.filename)
    local padding_needed = math.max(0, self.buffer_min_width - current_width) --[[@as integer]]
    self.buffer_padding = math.floor(padding_needed / 2)
  end,

  hl = function(self)
    return {
      bg = self.is_active and self.tab_active_bg or self.tab_inactive_bg,
      bold = self.is_active,
    }
  end,

  on_click = {
    minwid = function(self)
      return self.bufnr
    end,
    callback = function(_, minwid, _, button)
      if button == 'l' then
        vim.api.nvim_set_current_buf(minwid)
      end
    end,
    name = 'heirline_buffer_switch_button',
  },

  tabline.Indicator,
  tabline.BufferPadding,
  tabline.FileName,
  tabline.BufferPadding,
  tabline.CloseButton,
}

local trunc_left_icon = (icons.bufferline and icons.bufferline.trunc_left)
  or '◀'
local trunc_right_icon = (icons.bufferline and icons.bufferline.trunc_right)
  or '▶'

local BufferLine = utils.make_buflist(BufferBlock, {
  provider = ' ' .. trunc_left_icon,
  hl = function(self)
    return { fg = self.palette.comment, bg = self.tab_inactive_bg }
  end,
}, {
  provider = '%=' .. trunc_right_icon .. ' ',
  hl = function(self)
    return { fg = self.palette.comment, bg = self.tab_inactive_bg }
  end,
}, function()
  return buflist_cache
end, false)

local Tabpage = {
  provider = function(self)
    return '%' .. self.tabnr .. 'T ' .. self.tabpage .. ' %T'
  end,
  hl = function(self)
    local primary_fg = self.palette.primary_fg or self.palette.primary
    return {
      fg = self.is_active and primary_fg or self.palette.comment,
      bg = self.is_active and self.tab_active_bg or self.tab_inactive_bg,
      bold = self.is_active,
    }
  end,
}

local TabpageClose = {
  provider = '%999X ✗ %X',
  hl = function(self)
    local primary_fg = self.palette.primary_fg or self.palette.primary
    return { fg = primary_fg, bg = self.tab_inactive_bg }
  end,
}

local TabPages = {
  condition = function()
    return #vim.api.nvim_list_tabpages() >= 2
  end,
  { provider = '%=' },
  utils.make_tablist(Tabpage),
  TabpageClose,
}

return {
  init = function(self)
    local theme = require('theme')
    self.palette = theme.get_palette()
    self.transparent = theme.opts.transparent == true
    self.tab_inactive_bg = self.transparent and 'NONE' or self.palette.bg_dim
    self.tab_active_bg = self.transparent and self.palette.selection
      or self.palette.bg_highlight
    if vim.api.nvim_win_get_config(0).relative == '' and vim.bo.buflisted then
      last_active_buf = vim.api.nvim_get_current_buf()
    end
    self.active_buf = last_active_buf
  end,
  hl = function(self)
    return { bg = self.tab_inactive_bg }
  end,
  tabline.Offset,
  BufferLine,
  TabPages,
}
