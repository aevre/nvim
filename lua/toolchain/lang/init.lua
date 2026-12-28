---@class LanguageSpec
---@field filetypes string[] Neovim filetypes owned by this language declaration.
---@field formatters? string[] Conform formatter names.
---@field formatter_mode? "first" Stop after the first available formatter.
---@field linters? string[] nvim-lint linter names.
---@field lint_filetypes? string[] Optional subset of `filetypes` where linting runs.
---@field lsp? string[] Neovim LSP configuration names.
---@field treesitter? string[] Treesitter parser names.
---@field treesitter_filetypes? string[] Filetypes used only to start Treesitter.
---@field debug? (string|LanguageDebug)[] Debug adapter declarations.

---@class ToolchainTreesitter
---@field parsers string[] Deduplicated parser names.
---@field filetypes string[] Filetypes that should start Treesitter on demand.

---@class LanguageSourceItem
---@field name string Language spec filename.
---@field file string Language spec path.
---@field filetypes string Filetypes for display.
---@field formatters string Formatters for display.
---@field linters string Linters for display.
---@field lsp string LSPs for display.

---@class ToolchainLanguage
local M = {}
local specs_dir =
  vim.fs.joinpath(vim.fn.stdpath('config'), 'lua', 'toolchain', 'lang', 'specs')

---@type table<string, LanguageSpec>
local languages = require('toolchain.specs').load('lang', function(spec)
  for _, field in ipairs({
    'filetypes',
    'formatters',
    'linters',
    'lint_filetypes',
    'lsp',
    'treesitter',
    'treesitter_filetypes',
  }) do
    if spec[field] ~= nil then
      if
        not vim.islist(spec[field])
        or (field == 'filetypes' and #spec[field] == 0)
      then
        return false
      end
      for _, value in ipairs(spec[field]) do
        if type(value) ~= 'string' or value == '' then
          return false
        end
      end
    end
  end
  return spec.filetypes ~= nil
    and (spec.debug == nil or vim.islist(spec.debug))
    and (
      spec.formatter_mode == nil
      or (
        spec.formatter_mode == 'first'
        and spec.formatters ~= nil
        and vim.iter(spec.formatters):any(function(name)
          return vim.tbl_contains({ 'prettier', 'biome', 'oxfmt' }, name)
        end)
      )
    )
end)
---@type table<string, boolean>
local lsp_enabled = {}

---@type table<string, LanguageSpec[]>
local by_filetype = {}
local language_names = vim.tbl_keys(languages)
table.sort(language_names)
for _, name in ipairs(language_names) do
  local definition = languages[name]
  for _, filetype in ipairs(definition.filetypes) do
    by_filetype[filetype] = by_filetype[filetype] or {}
    table.insert(by_filetype[filetype], definition)
  end
end
local formatter_modes = {}
for filetype, definitions in pairs(by_filetype) do
  local mode, declared
  for _, definition in ipairs(definitions) do
    if definition.formatters then
      if declared and mode ~= definition.formatter_mode then
        error('Conflicting formatter_mode for filetype: ' .. filetype)
      end
      mode, declared = definition.formatter_mode, true
    end
  end
  formatter_modes[filetype] = mode
end

---@generic T
---@param list T[]
---@param values T[]
local function extend_unique(list, values)
  for _, value in ipairs(values) do
    if not vim.tbl_contains(list, value) then
      list[#list + 1] = value
    end
  end
end

---Collect a string-list field into independent, deduplicated lists per filetype.
---@param field "formatters"|"linters"
---@param filetypes_field? "lint_filetypes"
---@return table<string, string[]>
local function collect_by_filetype(field, filetypes_field)
  local result = {}
  for filetype, definitions in pairs(by_filetype) do
    for _, definition in ipairs(definitions) do
      local filetypes = definition[filetypes_field] or definition.filetypes
      if definition[field] and vim.tbl_contains(filetypes, filetype) then
        result[filetype] = result[filetype] or {}
        extend_unique(result[filetype], definition[field])
      end
    end
  end
  return result
end

---@return table<string, LanguageSpec>
function M.get()
  return vim.deepcopy(languages)
end

---@return table<string, (string[]|{ stop_after_first: boolean })>
function M.get_formatters()
  local result = collect_by_filetype('formatters')
  for filetype, mode in pairs(formatter_modes) do
    if mode == 'first' then
      result[filetype].stop_after_first = true
    end
  end

  vim.tbl_extend('force', result, {
    graphql = { 'prettier', 'biome', 'oxfmt' },
    handlebars = { 'prettier', 'biome', 'oxfmt' },
    luau = { 'stylua' },
  })
  return vim.deepcopy(result)
end

---@return table<string, string[]>
function M.get_linters()
  return vim.deepcopy(collect_by_filetype('linters', 'lint_filetypes'))
end

---@return ToolchainTreesitter
function M.get_treesitter()
  local result = { parsers = {}, filetypes = {} }
  for _, name in ipairs(language_names) do
    local definition = languages[name]
    if definition.treesitter then
      extend_unique(result.parsers, definition.treesitter)
      extend_unique(result.filetypes, definition.filetypes)
      extend_unique(result.filetypes, definition.treesitter_filetypes or {})
    end
  end
  return result
end

---Enable declared LSPs only when opening a matching filetype.
---@param filetype string
function M.enable_lsp(filetype)
  local definition = M.get_by_filetype(filetype)
  if not definition or not definition.lsp then
    return
  end
  for _, name in ipairs(definition.lsp) do
    if
      not lsp_enabled[name] and require('toolchain.mason').is_installed(name)
    then
      vim.lsp.enable(name)
      lsp_enabled[name] = true
    end
  end
end

---Enable language servers for buffers loaded before toolchain setup completed.
function M.enable_for_open_buffers()
  for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_loaded(bufnr) then
      M.enable_lsp(vim.bo[bufnr].filetype)
    end
  end
end

---Register lazy LSP activation by filetype.
function M.setup()
  local group = vim.api.nvim_create_augroup('LanguageLsp', { clear = true })
  vim.api.nvim_create_autocmd('FileType', {
    group = group,
    callback = function(event)
      M.enable_lsp(vim.bo[event.buf].filetype)
    end,
  })
  M.enable_lsp(vim.bo.filetype)
end

---Merge every language declaration that includes `filetype`.
---The returned table is detached from the cached specifications.
---@param filetype string
---@return LanguageSpec?
function M.get_by_filetype(filetype)
  local definitions = by_filetype[filetype]
  if not definitions then
    return nil
  end
  local result = { filetypes = {} }
  for _, definition in ipairs(definitions) do
    extend_unique(result.filetypes, definition.filetypes)
    if definition.formatter_mode then
      result.formatter_mode = definition.formatter_mode
    end
    for _, field in ipairs({
      'formatters',
      'linters',
      'lsp',
      'treesitter',
      'debug',
    }) do
      if definition[field] then
        result[field] = result[field] or {}
        extend_unique(result[field], definition[field])
      end
    end
  end
  return vim.deepcopy(result)
end

---@return LanguageSourceItem[]
function M.source_items()
  local items = {}
  for name, definition in pairs(languages) do
    items[#items + 1] = {
      name = name,
      file = vim.fs.joinpath(specs_dir, name .. '.lua'),
      filetypes = table.concat(definition.filetypes, ', '),
      formatters = table.concat(definition.formatters or {}, ', '),
      linters = table.concat(definition.linters or {}, ', '),
      lsp = table.concat(definition.lsp or {}, ', '),
    }
  end
  table.sort(items, function(a, b)
    return a.name < b.name
  end)
  return items
end

---@cast M ToolchainLanguage
return M
