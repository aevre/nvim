---@class treesitter.Highlights
local M = {}

---@param palette theme.Palette
---@param opts theme.Options
---@return ThemeHighlightGroups
function M.get(palette, opts)
  opts = opts or {}
  local primary_fg = palette.primary_fg or palette.primary
  local primary_bright = palette.primary_bright or primary_fg
  local primary_dim = palette.primary_dim or primary_fg
  local on_yellow = (palette.on and palette.on.yellow)
    or palette.on_primary
    or palette.bg
  local on_teal = (palette.on and palette.on.teal)
    or palette.on_primary
    or palette.bg
  local inline_bg = opts.transparent and palette.selection
    or palette.bg_highlight
  local block_bg = opts.transparent and 'NONE' or palette.bg_dim

  local ret = {
    -----------------------------------------------------------------------
    -- Annotations & Attributes
    -----------------------------------------------------------------------
    ['@annotation'] = { fg = palette.maroon, bold = true },
    ['@attribute'] = { fg = palette.yellow },
    ['@attribute.builtin'] = { fg = palette.orange, bold = true },

    -----------------------------------------------------------------------
    -- Booleans, Characters & Numbers
    -----------------------------------------------------------------------
    ['@boolean'] = { fg = palette.peach, bold = true },
    ['@character'] = 'Character',
    ['@character.printf'] = { fg = palette.teal, bold = true },
    ['@character.special'] = { fg = palette.teal, bold = true },
    ['@number'] = { fg = palette.peach },
    ['@number.float'] = { fg = palette.peach },

    -----------------------------------------------------------------------
    -- Comments & Todo Keywords
    -----------------------------------------------------------------------
    ['@comment'] = 'Comment',
    ['@comment.documentation'] = { fg = palette.fg_muted, italic = true },
    ['@comment.error'] = { fg = palette.diag.error, bold = true },
    ['@comment.warning'] = { fg = palette.diag.warn, bold = true },
    ['@comment.info'] = { fg = palette.diag.info, bold = true },
    ['@comment.hint'] = { fg = palette.diag.hint, bold = true },
    ['@comment.todo'] = { fg = on_yellow, bg = palette.yellow, bold = true },
    ['@comment.note'] = { fg = on_teal, bg = palette.teal, bold = true },

    -----------------------------------------------------------------------
    -- Constants & Literals
    -----------------------------------------------------------------------
    ['@constant'] = 'Constant',
    ['@constant.builtin'] = { fg = palette.orange, bold = true },
    ['@constant.macro'] = { fg = palette.purple, bold = true },

    -----------------------------------------------------------------------
    -- Functions & Methods
    -----------------------------------------------------------------------
    ['@constructor'] = { fg = primary_bright, bold = true },
    ['@function'] = { fg = palette.blue, bold = true },
    ['@function.builtin'] = { fg = palette.cyan, bold = true },
    ['@function.call'] = { fg = palette.blue },
    ['@function.macro'] = { fg = palette.purple },
    ['@function.method'] = { fg = palette.blue },
    ['@function.method.call'] = { fg = palette.blue },

    -----------------------------------------------------------------------
    -- Keywords & Operators
    -----------------------------------------------------------------------
    ['@keyword'] = { fg = palette.purple, italic = true },
    ['@keyword.conditional'] = {
      fg = palette.purple,
      italic = true,
      bold = true,
    },
    ['@keyword.coroutine'] = { fg = palette.purple, italic = true },
    ['@keyword.debug'] = 'Debug',
    ['@keyword.directive'] = { fg = palette.maroon },
    ['@keyword.directive.define'] = { fg = palette.maroon, bold = true },
    ['@keyword.exception'] = { fg = palette.maroon, bold = true, italic = true },
    ['@keyword.function'] = { fg = palette.purple, italic = true },
    ['@keyword.import'] = { fg = palette.maroon, italic = true },
    ['@keyword.modifier'] = { fg = palette.purple, italic = true },
    ['@keyword.operator'] = { fg = palette.sapphire, bold = true },
    ['@keyword.repeat'] = { fg = palette.purple, italic = true, bold = true },
    ['@keyword.return'] = {
      fg = primary_bright,
      bold = true,
      italic = true,
    },
    ['@keyword.storage'] = 'StorageClass',
    ['@keyword.type'] = { fg = palette.purple, italic = true },

    -----------------------------------------------------------------------
    -- Labels & Operators
    -----------------------------------------------------------------------
    ['@label'] = { fg = palette.sapphire },
    ['@operator'] = { fg = palette.sapphire },

    -----------------------------------------------------------------------
    -- Modules & Namespaces
    -----------------------------------------------------------------------
    ['@module'] = { fg = primary_fg, italic = true },
    ['@module.builtin'] = { fg = palette.red, italic = true },
    ['@namespace'] = '@module',
    ['@namespace.builtin'] = '@module.builtin',

    -----------------------------------------------------------------------
    -- Objects, Properties & Members
    -----------------------------------------------------------------------
    ['@property'] = { fg = palette.teal },

    -----------------------------------------------------------------------
    -- Punctuation
    -----------------------------------------------------------------------
    ['@punctuation.bracket'] = { fg = palette.fg_muted },
    ['@punctuation.delimiter'] = { fg = palette.fg_muted },
    ['@punctuation.special'] = { fg = palette.sapphire, bold = true },

    -----------------------------------------------------------------------
    -- Strings & Escape Sequences
    -----------------------------------------------------------------------
    ['@string'] = 'String',
    ['@string.documentation'] = { fg = palette.fg_muted, italic = true },
    ['@string.escape'] = { fg = palette.maroon, bold = true },
    ['@string.regexp'] = { fg = palette.purple },
    ['@string.special'] = 'SpecialChar',
    ['@string.special.url'] = { fg = palette.sky, underline = true },

    -----------------------------------------------------------------------
    -- HTML / JSX Tags
    -----------------------------------------------------------------------
    ['@tag'] = { fg = primary_fg, bold = true },
    ['@tag.attribute'] = { fg = palette.teal, italic = true },
    ['@tag.builtin'] = { fg = primary_bright, bold = true },
    ['@tag.delimiter'] = { fg = palette.fg_muted },

    -----------------------------------------------------------------------
    -- Types & Definitions
    -----------------------------------------------------------------------
    ['@type'] = { fg = palette.yellow, bold = true },
    ['@type.builtin'] = { fg = palette.yellow, bold = true, italic = true },
    ['@type.definition'] = { fg = palette.yellow, bold = true },
    ['@type.qualifier'] = '@keyword',

    -----------------------------------------------------------------------
    -- Variables & Parameters
    -----------------------------------------------------------------------
    ['@variable'] = { fg = palette.fg },
    ['@variable.builtin'] = { fg = palette.red, bold = true },
    ['@variable.member'] = { fg = palette.teal },
    ['@variable.parameter'] = { fg = palette.peach, italic = true },
    ['@variable.parameter.builtin'] = { fg = palette.red, italic = true },

    -----------------------------------------------------------------------
    -- LSP Semantic Tokens
    -----------------------------------------------------------------------
    ['@lsp.type.boolean'] = '@boolean',
    ['@lsp.type.builtinType'] = '@type.builtin',
    ['@lsp.type.class'] = '@type',
    ['@lsp.type.comment'] = '@comment',
    ['@lsp.type.decorator'] = '@attribute',
    ['@lsp.type.deriveHelper'] = '@attribute',
    ['@lsp.type.enum'] = '@type',
    ['@lsp.type.enumMember'] = '@constant',
    ['@lsp.type.escapeSequence'] = '@string.escape',
    ['@lsp.type.formatSpecifier'] = '@character.printf',
    ['@lsp.type.generic'] = { fg = palette.lavender, italic = true },
    ['@lsp.type.interface'] = {
      fg = palette.yellow,
      bold = true,
      italic = true,
    },
    ['@lsp.type.keyword'] = '@keyword',
    ['@lsp.type.lifetime'] = '@label',
    ['@lsp.type.macro'] = '@constant.macro',
    ['@lsp.type.method'] = '@function.method',
    ['@lsp.type.namespace'] = '@module',
    ['@lsp.type.number'] = '@number',
    ['@lsp.type.operator'] = '@operator',
    ['@lsp.type.parameter'] = '@variable.parameter',
    ['@lsp.type.property'] = '@property',
    ['@lsp.type.selfKeyword'] = '@variable.builtin',
    ['@lsp.type.selfTypeKeyword'] = '@type.builtin',
    ['@lsp.type.string'] = '@string',
    ['@lsp.type.struct'] = '@type',
    ['@lsp.type.type'] = '@type',
    ['@lsp.type.typeAlias'] = '@type.definition',
    ['@lsp.type.typeParameter'] = { fg = palette.lavender, italic = true },
    ['@lsp.type.unresolvedReference'] = {
      undercurl = true,
      sp = palette.diag.error,
    },
    ['@lsp.type.variable'] = {},

    ['@lsp.mod.deprecated'] = { strikethrough = true },
    ['@lsp.mod.readonly'] = {},
    ['@lsp.typemod.class.defaultLibrary'] = '@type.builtin',
    ['@lsp.typemod.enum.defaultLibrary'] = '@type.builtin',
    ['@lsp.typemod.enumMember.defaultLibrary'] = '@constant.builtin',
    ['@lsp.typemod.function.defaultLibrary'] = '@function.builtin',
    ['@lsp.typemod.keyword.async'] = '@keyword.coroutine',
    ['@lsp.typemod.keyword.injected'] = '@keyword',
    ['@lsp.typemod.macro.defaultLibrary'] = '@function.builtin',
    ['@lsp.typemod.method.defaultLibrary'] = '@function.builtin',
    ['@lsp.typemod.operator.injected'] = '@operator',
    ['@lsp.typemod.string.injected'] = '@string',
    ['@lsp.typemod.struct.defaultLibrary'] = '@type.builtin',
    ['@lsp.typemod.type.defaultLibrary'] = '@type.builtin',
    ['@lsp.typemod.typeAlias.defaultLibrary'] = '@type.builtin',
    ['@lsp.typemod.variable.callable'] = '@function',
    ['@lsp.typemod.variable.constant'] = '@constant',
    ['@lsp.typemod.variable.defaultLibrary'] = '@variable.builtin',
    ['@lsp.typemod.variable.global'] = { fg = palette.fg, bold = true },
    ['@lsp.typemod.variable.injected'] = '@variable',
    ['@lsp.typemod.variable.readonly'] = '@constant',
    ['@lsp.typemod.variable.static'] = '@constant',

    -----------------------------------------------------------------------
    -- Markup & Markdown (Nvim 0.10+)
    -----------------------------------------------------------------------
    ['@markup'] = { fg = palette.fg },
    ['@markup.emphasis'] = { italic = true },
    ['@markup.strong'] = { bold = true },
    ['@markup.italic'] = { italic = true },
    ['@markup.strikethrough'] = { strikethrough = true },
    ['@markup.underline'] = { underline = true },

    ['@markup.heading'] = { fg = primary_fg, bold = true },
    ['@markup.heading.1'] = { fg = primary_bright, bold = true },
    ['@markup.heading.2'] = { fg = primary_fg, bold = true },
    ['@markup.heading.3'] = { fg = primary_dim, bold = true },
    ['@markup.heading.4'] = { fg = palette.teal, bold = true },
    ['@markup.heading.5'] = { fg = palette.peach, bold = true },
    ['@markup.heading.6'] = { fg = palette.flamingo, bold = true },

    ['@markup.link'] = { fg = palette.rosewater },
    ['@markup.link.label'] = { fg = primary_fg },
    ['@markup.link.url'] = { fg = palette.fg_muted, underline = true },

    ['@markup.list'] = { fg = primary_fg },
    ['@markup.list.checked'] = { fg = palette.green },
    ['@markup.list.unchecked'] = { fg = palette.fg_muted },
    ['@markup.list.markdown'] = { fg = palette.peach, bold = true },

    ['@markup.math'] = { fg = palette.sapphire },
    ['@markup.environment'] = { fg = palette.maroon },
    ['@markup.environment.name'] = { fg = palette.sapphire },

    ['@markup.raw'] = { fg = palette.green },
    ['@markup.raw.markdown_inline'] = {
      fg = primary_bright,
      bg = inline_bg,
    },
    ['@markup.raw.block'] = { fg = palette.fg, bg = block_bg },

    -----------------------------------------------------------------------
    -- Diff Syntax (Treesitter Standard)
    -----------------------------------------------------------------------
    ['@diff.plus'] = { fg = palette.git.add },
    ['@diff.minus'] = { fg = palette.git.delete },
    ['@diff.delta'] = { fg = palette.git.change },

    ['@none'] = {},
  }

  return ret
end

return M
