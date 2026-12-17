local M = {}

M.url = 'https://github.com/nvim-treesitter/nvim-treesitter-context'

---@param palette theme.Palette
---@param opts theme.Options
---@return ThemeHighlightGroups
function M.get(palette, opts)
  opts = opts or {}
  local bg_ctx = opts.transparent and 'NONE'
    or (palette.bg_highlight or palette.bg_dim)
  return {
    TreesitterContext = { bg = bg_ctx },
    TreesitterContextLineNumber = {
      fg = palette.fg_muted or palette.comment,
      bg = bg_ctx,
    },
    TreesitterContextBottom = {
      underline = true,
      sp = palette.outline or palette.border,
    },
  }
end

return M
