local M = {}

---@param palette theme.Palette
---@param opts theme.Options
---@return ThemeHighlightGroups
function M.get(palette, opts)
  -- An empty highlight lets the plugin's default ColorColumn link take over.
  return {
    RenderMarkdownCode = opts.transparent and { bg = 'NONE', sp = palette.fg }
      or { link = 'ColorColumn' },
  }
end

return M
