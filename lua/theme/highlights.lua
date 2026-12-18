local M = {}

---@param palette theme.Palette
---@param transparent boolean
function M.setup(palette, transparent)
  local bg = transparent and 'NONE' or palette.bg
  local bg_dim = transparent and 'NONE' or palette.bg_dim
  local bg_deep = transparent and 'NONE' or palette.bg_deep
  local bg_highlight = transparent and 'NONE' or palette.bg_highlight

  local float_bg = transparent and 'NONE' or palette.float.bg
  local float_border = transparent and (palette.outline or palette.float.border)
    or palette.float.border
  local win_border = transparent and (palette.outline or palette.border)
    or palette.border

  local primary_fg = palette.primary_fg or palette.primary
  local primary_bright = palette.primary_bright or primary_fg
  local on_primary = palette.on_primary or palette.bg
  local on_search = palette.on_search or palette.fg
  local bg_inc_search = palette.bg_inc_search or palette.primary
  local on_inc_search = palette.on_inc_search or on_primary
  local on_yellow = (palette.on and palette.on.yellow) or on_primary
  local match_bg = transparent and palette.selection or palette.bg_highlight
  local ref_bg = transparent and palette.cursor_line or palette.bg_highlight

  local groups = {
    -----------------------------------------------------------------------
    -- Editor Core
    -----------------------------------------------------------------------
    Normal = { fg = palette.fg, bg = bg },
    NormalNC = { fg = palette.fg, bg = bg },
    NormalFloat = { fg = palette.float.fg, bg = float_bg },
    FloatBorder = { fg = float_border, bg = float_bg },
    FloatTitle = { fg = primary_bright, bg = float_bg, bold = true },
    FloatFooter = { fg = palette.fg_muted, bg = float_bg },

    EndOfBuffer = { fg = palette.bg, bg = bg },
    SignColumn = { fg = palette.fg_gutter, bg = bg },
    Cursor = { fg = on_primary, bg = primary_bright },
    TermCursor = { fg = on_primary, bg = primary_bright },
    CursorLine = { bg = palette.cursor_line },
    CursorColumn = { bg = palette.cursor_line },
    ColorColumn = { bg = palette.cursor_line },

    LineNr = { fg = palette.fg_gutter, bg = bg },
    CursorLineNr = { fg = primary_bright, bg = bg, bold = true },
    CursorLineFold = { fg = primary_bright, bg = bg },
    CursorLineSign = { fg = primary_bright, bg = bg },
    LineNrAbove = { fg = palette.fg_gutter },
    LineNrBelow = { fg = palette.fg_gutter },

    FoldColumn = { fg = palette.fg_gutter, bg = bg },
    Folded = { fg = palette.fg_muted, bg = bg_dim },

    WinSeparator = { fg = win_border, bg = bg },
    VertSplit = { fg = win_border, bg = bg },

    -----------------------------------------------------------------------
    -- UI Controls & Selection
    -----------------------------------------------------------------------
    Visual = { bg = palette.selection },
    VisualNOS = { bg = palette.selection },

    Search = { fg = on_search, bg = palette.bg_search },
    IncSearch = { fg = on_inc_search, bg = bg_inc_search, bold = true },
    CurSearch = { link = 'IncSearch' },
    Substitute = { fg = on_inc_search, bg = bg_inc_search, bold = true },

    MatchParen = {
      fg = primary_bright,
      bg = match_bg,
      bold = true,
    },
    Directory = { fg = primary_fg, bold = true },
    Title = { fg = primary_bright, bold = true },
    Question = { fg = primary_fg },
    MoreMsg = { fg = primary_fg },
    ModeMsg = { fg = primary_bright, bold = true },
    WarningMsg = { fg = palette.diag.warn, bold = true },
    ErrorMsg = { fg = palette.diag.error, bold = true },

    SpecialKey = { fg = palette.fg_gutter },
    NonText = { fg = palette.fg_gutter },
    Whitespace = { fg = palette.fg_gutter },
    Conceal = { fg = palette.fg_muted },

    WildMenu = { fg = palette.fg, bg = palette.selection },

    -----------------------------------------------------------------------
    -- Popup Menu (Pmenu)
    -----------------------------------------------------------------------
    Pmenu = { fg = palette.fg, bg = float_bg },
    PmenuSel = {
      fg = primary_bright,
      bg = palette.selection,
      bold = true,
    },
    PmenuKind = { fg = palette.teal, bg = float_bg },
    PmenuKindSel = { fg = primary_bright, bg = palette.selection, bold = true },
    PmenuExtra = { fg = palette.fg_muted, bg = float_bg },
    PmenuExtraSel = { fg = palette.fg, bg = palette.selection },
    PmenuMatch = { fg = primary_bright, bold = true },
    PmenuMatchSel = { fg = primary_bright, bg = palette.selection, bold = true },
    PmenuSbar = { bg = float_bg },
    PmenuThumb = { bg = palette.fg_gutter },

    -----------------------------------------------------------------------
    -- Tabline / Statusline
    -----------------------------------------------------------------------
    StatusLine = { fg = palette.fg, bg = bg_dim },
    StatusLineNC = { fg = palette.fg_muted, bg = bg_deep },
    TabLine = { fg = palette.fg_muted, bg = bg_dim },
    TabLineFill = { bg = bg_dim },
    TabLineSel = {
      fg = primary_bright,
      bg = transparent and palette.selection or bg_highlight,
      bold = true,
    },

    WinBar = { fg = palette.fg_muted, bg = bg, bold = true },
    WinBarNC = { fg = palette.fg_gutter, bg = bg },

    -----------------------------------------------------------------------
    -- Syntax Highlighting (Standard Vim Fallback)
    -----------------------------------------------------------------------
    Bold = { fg = palette.fg, bold = true },
    Italic = { fg = palette.fg, italic = true },
    Comment = { fg = palette.comment, italic = true },

    Constant = { fg = palette.peach },
    String = { fg = palette.green },
    Character = { fg = palette.teal },
    Number = { fg = palette.peach },
    Boolean = { fg = palette.peach, bold = true },
    Float = { fg = palette.peach },

    Identifier = { fg = palette.fg },
    Function = { fg = palette.blue, bold = true },
    Statement = { fg = palette.purple },
    Conditional = { fg = palette.purple, italic = true, bold = true },
    Repeat = { fg = palette.purple, italic = true, bold = true },
    Label = { fg = palette.sapphire },
    Operator = { fg = palette.sapphire },
    Keyword = { fg = palette.purple, italic = true },
    Exception = { fg = palette.maroon, bold = true },

    PreProc = { fg = palette.maroon },
    Include = { fg = palette.maroon, italic = true },
    Define = { fg = palette.maroon, bold = true },
    Macro = { fg = palette.purple },
    PreCondit = { fg = palette.maroon },

    Type = { fg = palette.yellow, bold = true },
    StorageClass = { fg = palette.yellow },
    Structure = { fg = palette.yellow },
    Typedef = { fg = palette.yellow, bold = true },

    Special = { fg = primary_bright },
    SpecialChar = { fg = palette.teal, bold = true },
    SpecialComment = { fg = palette.comment },
    Delimiter = { fg = palette.fg_muted },

    Underlined = { underline = true },
    Todo = { fg = on_yellow, bg = palette.yellow, bold = true },

    -----------------------------------------------------------------------
    -- Diagnostics
    -----------------------------------------------------------------------
    DiagnosticError = { fg = palette.diag.error },
    DiagnosticWarn = { fg = palette.diag.warn },
    DiagnosticInfo = { fg = palette.diag.info },
    DiagnosticHint = { fg = palette.diag.hint },
    DiagnosticOk = { fg = palette.green },
    DiagnosticUnnecessary = { fg = palette.fg_gutter },

    DiagnosticFloatingError = { fg = palette.diag.error, bg = float_bg },
    DiagnosticFloatingWarn = { fg = palette.diag.warn, bg = float_bg },
    DiagnosticFloatingInfo = { fg = palette.diag.info, bg = float_bg },
    DiagnosticFloatingHint = { fg = palette.diag.hint, bg = float_bg },

    DiagnosticUnderlineError = { undercurl = true, sp = palette.diag.error },
    DiagnosticUnderlineWarn = { undercurl = true, sp = palette.diag.warn },
    DiagnosticUnderlineInfo = { undercurl = true, sp = palette.diag.info },
    DiagnosticUnderlineHint = { undercurl = true, sp = palette.diag.hint },

    DiagnosticVirtualTextError = {
      fg = palette.diag.error,
      bg = palette.diag.bg_error,
    },
    DiagnosticVirtualTextWarn = {
      fg = palette.diag.warn,
      bg = palette.diag.bg_warn,
    },
    DiagnosticVirtualTextInfo = {
      fg = palette.diag.info,
      bg = palette.diag.bg_info,
    },
    DiagnosticVirtualTextHint = {
      fg = palette.diag.hint,
      bg = palette.diag.bg_hint,
    },

    -----------------------------------------------------------------------
    -- LSP
    -----------------------------------------------------------------------
    LspReferenceText = { bg = ref_bg },
    LspReferenceRead = { bg = ref_bg },
    LspReferenceWrite = { bg = ref_bg },
    LspSignatureActiveParameter = {
      fg = primary_bright,
      bg = palette.selection,
      bold = true,
    },
    LspCodeLens = { fg = palette.comment },
    LspInlayHint = { fg = palette.fg_muted, italic = true },

    -----------------------------------------------------------------------
    -- Diff & Git
    -----------------------------------------------------------------------
    DiffAdd = { bg = palette.diff.add },
    DiffChange = { bg = palette.diff.change },
    DiffDelete = { bg = palette.diff.delete },
    DiffText = { bg = palette.diff.text, bold = true },

    diffAdded = { fg = palette.git.add },
    diffRemoved = { fg = palette.git.delete },
    diffChanged = { fg = palette.git.change },

    -----------------------------------------------------------------------
    -- Misc & Health
    -----------------------------------------------------------------------
    helpCommand = { fg = primary_bright, bg = bg_highlight },
    helpExample = { fg = palette.comment },
    qfFileName = { fg = primary_fg },
    qfLineNr = { fg = palette.fg_gutter },
    healthError = { fg = palette.diag.error },
    healthSuccess = { fg = palette.green },
    healthWarning = { fg = palette.diag.warn },
    debugPC = { bg = palette.cursor_line },
    debugBreakpoint = { fg = palette.red, bg = palette.cursor_line },
  }

  for name, opts in pairs(groups) do
    vim.api.nvim_set_hl(0, name, opts)
  end

  vim.g.terminal_color_0 = palette.terminal_black
  vim.g.terminal_color_1 = palette.red
  vim.g.terminal_color_2 = palette.green
  vim.g.terminal_color_3 = palette.yellow
  vim.g.terminal_color_4 = palette.blue
  vim.g.terminal_color_5 = palette.purple
  vim.g.terminal_color_6 = palette.cyan
  vim.g.terminal_color_7 = palette.fg_muted
  vim.g.terminal_color_8 = palette.fg_gutter
  vim.g.terminal_color_9 = palette.diag.error
  vim.g.terminal_color_10 = palette.green_bright
  vim.g.terminal_color_11 = palette.peach
  vim.g.terminal_color_12 = palette.blue_bright
  vim.g.terminal_color_13 = palette.pink
  vim.g.terminal_color_14 = palette.teal
  vim.g.terminal_color_15 = palette.fg
end

return M
