local M = {}

---@param palette theme.Palette
---@param opts theme.Options
---@return ThemeHighlightGroups
function M.get(palette, opts)
  opts = opts or {}
  local float_bg = opts.transparent and 'NONE'
    or (palette.float and palette.float.bg or palette.bg_dim)
  local border_fg = palette.border_highlight
    or palette.outline
    or palette.border
    or palette.fg_gutter
  local match_bg = opts.transparent and palette.selection
    or palette.bg_highlight

  return {
    ActiveBorder = { fg = border_fg, bg = float_bg },

    BlinkIndentOrange = { fg = palette.orange },
    BlinkIndentViolet = { fg = palette.purple },
    BlinkIndentBlue = { fg = palette.blue },
    BlinkIndentRed = { fg = palette.red },
    BlinkIndentCyan = { fg = palette.cyan },
    BlinkIndentYellow = { fg = palette.yellow },
    BlinkIndentGreen = { fg = palette.green },

    BlinkPairsRed = { fg = palette.red },
    BlinkPairsYellow = { fg = palette.yellow },
    BlinkPairsBlue = { fg = palette.blue },
    BlinkPairsOrange = { fg = palette.orange },
    BlinkPairsGreen = { fg = palette.green },
    BlinkPairsPurple = { fg = palette.purple },
    BlinkPairsCyan = { fg = palette.cyan },
    BlinkPairsUnmatched = { fg = palette.diag.error, bold = true },
    BlinkPairsMatchParen = {
      fg = palette.primary_bright or palette.primary,
      bg = match_bg,
      bold = true,
    },

    ExtraBlue = { fg = palette.blue },
    ExtraBlueBg = { bg = palette.blue },

    ExtraCyan = { fg = palette.cyan },
    ExtraCyanBg = { bg = palette.cyan },

    ExtraGreen = { fg = palette.green },
    ExtraGreenBg = { bg = palette.green },

    ExtraYellow = { fg = palette.yellow },
    ExtraYellowBg = { bg = palette.yellow },

    ExtraOrange = { fg = palette.orange },
    ExtraOrangeBg = { bg = palette.orange },

    ExtraRed = { fg = palette.red },
    ExtraRedBg = { bg = palette.red },

    ExtraPurple = { fg = palette.purple },
    ExtraPurpleBg = { bg = palette.purple },

    ExtraPink = { fg = palette.pink },
    ExtraPinkBg = { bg = palette.pink },
  }
end

return M
