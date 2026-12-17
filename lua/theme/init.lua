local M = {}

local config_path = vim.fn.stdpath('config')
local palette_path = config_path .. '/palette.json'

---@alias theme.Variant "dark"|"light"|"auto"
---@alias theme.Preset "tokyonight"|"catppuccin"

---@class theme.Options
---@field variant theme.Variant
---@field preset theme.Preset
---@field transparent boolean
---@field json boolean
M.opts = {
  json = false,
  variant = 'auto',
  preset = 'tokyonight',
  transparent = false,
}

---@return "dark" | "light"
function M.get_variant()
  if M.opts.variant == 'light' then
    return 'light'
  end
  if M.opts.variant == 'dark' then
    return 'dark'
  end
  return vim.o.background == 'light' and 'light' or 'dark'
end

---@return theme.Palettes|theme.Palette|nil
local function read_json()
  if not M.opts.json then
    return nil
  end
  local file = io.open(palette_path, 'r')
  if not file then
    return nil
  end

  local content = file:read('a')
  file:close()

  local ok, data = pcall(vim.json.decode, content)
  if not ok or type(data) ~= 'table' then
    return nil
  end
  return data
end

---@param palettes theme.Palettes
---@return { dark: theme.Palette, light: theme.Palette }
local function preset_palettes(palettes)
  if type(palettes.get_preset) == 'function' then
    return palettes.get_preset(M.opts.preset)
  end
  return { dark = palettes.dark, light = palettes.light }
end

---@param palettes theme.Palettes
---@return boolean
local function ensure_palette_file(palettes)
  if not M.opts.json or vim.uv.fs_stat(palette_path) ~= nil then
    return false
  end
  local preset = preset_palettes(palettes)
  local ok, encoded = pcall(vim.json.encode, {
    preset = M.opts.preset,
    dark = preset.dark,
    light = preset.light,
  })
  if not ok or type(encoded) ~= 'string' then
    return false
  end
  local dir = vim.fn.fnamemodify(palette_path, ':h')
  vim.fn.mkdir(dir, 'p')
  local file = io.open(palette_path, 'w')
  if not file then
    return false
  end
  file:write(encoded)
  file:close()
  return true
end

---@param palettes theme.Palettes
---@param variant "dark" | "light"
---@param json table
---@return theme.Palette
local function resolve_palette_from_json(palettes, variant, json)
  local base_set = preset_palettes(palettes)
  local resolved
  local has_variants = type(json.dark) == 'table' or type(json.light) == 'table'

  if has_variants then
    local override = json[variant]

    if type(override) ~= 'table' then
      resolved = vim.deepcopy(base_set[variant])
    else
      resolved = vim.tbl_deep_extend('force', base_set[variant], override)
    end
  elseif json.mode == 'dark' or json.mode == 'light' then
    local base = base_set[json.mode] or base_set[variant]
    resolved = vim.tbl_deep_extend('force', base, json)
  else
    resolved = vim.tbl_deep_extend('force', base_set[variant], json)
  end

  if type(palettes.normalize) == 'function' then
    return palettes.normalize(resolved, variant)
  end
  return resolved
end

---@param palettes theme.Palettes
---@param variant "dark" | "light"
---@return theme.Palette
local function resolve_with_fallback(palettes, variant)
  ensure_palette_file(palettes)
  local json = read_json()
  if not json then
    local base_set = preset_palettes(palettes)
    local base = vim.deepcopy(base_set[variant])
    if type(palettes.normalize) == 'function' then
      return palettes.normalize(base, variant)
    end
    return base
  end
  return resolve_palette_from_json(palettes, variant, json)
end

---@return theme.Palette
local function load_palette()
  local palettes = require('theme.palette')
  local variant = M.get_variant()
  return resolve_with_fallback(palettes, variant)
end

function M.get_palette()
  return load_palette()
end

---@param plugin string
---@param state? "declared"|"installed"|"loaded"|"imported"|"available"
---@return boolean
function M.has(plugin, state)
  return require('theme.plugins').has(plugin, state)
end

---@param plugin string
---@return theme.PluginStatus?
function M.plugin_status(plugin)
  return require('theme.plugins').status(plugin)
end

local neovide_transparent_opacity = tonumber(vim.g.neovide_opacity) or 1

local function transparent_path()
  return vim.fn.stdpath('data') .. '/transparent'
end

local function is_transparent()
  return vim.uv.fs_stat(transparent_path()) ~= nil
end

local function sync_transparent()
  local transparent = is_transparent()
  M.opts.transparent = transparent and not vim.g.neovide
  if vim.g.neovide then
    vim.g.neovide_opacity = transparent and neovide_transparent_opacity or 1
  end
  M.apply()
end

function M.setup(options)
  M.opts = vim.tbl_deep_extend('force', M.opts, options or {})
  sync_transparent()
end

---@param preset theme.Preset
---@param write_file? boolean
function M.set_preset(preset, write_file)
  local palettes = require('theme.palette')
  if not palettes.presets[preset] then
    vim.notify(
      'Unknown theme preset: ' .. tostring(preset),
      vim.log.levels.ERROR
    )
    return
  end
  M.opts.preset = preset
  if write_file ~= false and M.opts.json then
    os.remove(palette_path)
    ensure_palette_file(palettes)
  end
  M.apply()
end

function M.toggle_transparent()
  local path = transparent_path()
  if is_transparent() then
    os.remove(path)
  else
    local file = io.open(path, 'w')
    if file then
      file:close()
    end
  end

  sync_transparent()
end

function M.apply()
  local palette = load_palette()
  require('theme.highlights').setup(palette, M.opts.transparent)
  local groups = require('theme.plugins').setup(palette, M.opts)

  for name, opts in pairs(groups) do
    vim.api.nvim_set_hl(0, name, opts)
  end

  vim.api.nvim_exec_autocmds('User', {
    pattern = 'ThemeApply',
  })
end

vim.api.nvim_create_autocmd('OptionSet', {
  pattern = 'background',
  callback = function()
    if M.opts.variant == 'auto' then
      M.apply()
    end
  end,
})

vim.api.nvim_create_user_command('TransparentToggle', M.toggle_transparent, {
  desc = 'Toggle transparent background',
})

vim.api.nvim_create_user_command('ThemePreset', function(cmd)
  local name = vim.trim(cmd.args)
  if name == '' then
    vim.ui.select({ 'tokyonight', 'catppuccin' }, {
      prompt = 'Theme preset:',
    }, function(choice)
      if choice then
        M.set_preset(choice, true)
      end
    end)
    return
  end
  M.set_preset(name --[[@as theme.Preset]], true)
end, {
  nargs = '?',
  complete = function()
    return { 'tokyonight', 'catppuccin' }
  end,
  desc = 'Switch built-in theme preset and regenerate palette.json',
})

return M
