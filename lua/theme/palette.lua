---@class theme.GitColors
---@field add string
---@field change string
---@field delete string

---@class theme.DiagnosticColors
---@field error string
---@field warn string
---@field info string
---@field hint string
---@field bg_error string
---@field bg_warn string
---@field bg_info string
---@field bg_hint string

---@class theme.DiffColors
---@field add string
---@field change string
---@field delete string
---@field text string

---@class theme.Palette
---@field mode? "dark"|"light"
---@field bg string
---@field bg_dim string
---@field bg_deep string
---@field bg_highlight string
---@field bg_search string
---@field on_search? string
---@field bg_inc_search? string
---@field on_inc_search? string
---@field terminal_bg? string
---@field fg string
---@field fg_muted string
---@field fg_gutter string
---@field fg_dark string
---@field border string
---@field border_highlight string
---@field outline? string
---@field selection string
---@field on_selection? string
---@field cursor_line string
---@field float { bg: string, fg: string, border: string, border_highlight?: string }
---@field primary string
---@field primary_fg? string
---@field primary_dim string
---@field primary_bright string
---@field on_primary? string
---@field secondary? string
---@field on_secondary? string
---@field tertiary? string
---@field on_tertiary? string
---@field on? table<string, string>
---@field rosewater string
---@field flamingo string
---@field pink string
---@field mauve string
---@field purple string
---@field red string
---@field red_dim string
---@field maroon string
---@field peach string
---@field orange string
---@field yellow string
---@field green string
---@field green_dim string
---@field green_bright string
---@field teal string
---@field sky string
---@field sapphire string
---@field blue string
---@field blue_dim string
---@field blue_bright string
---@field lavender string
---@field cyan string
---@field comment string
---@field terminal_black string
---@field git theme.GitColors
---@field diag theme.DiagnosticColors
---@field diff theme.DiffColors

---@alias theme.PresetName "tokyonight"|"catppuccin"

---@class theme.Palettes
---@field dark theme.Palette
---@field light theme.Palette
---@field presets table<theme.PresetName, { dark: theme.Palette, light: theme.Palette }>
---@field get_preset fun(name?: theme.PresetName): { dark: theme.Palette, light: theme.Palette }
---@field normalize fun(palette: table, variant: "dark"|"light"): theme.Palette

local hsluv = require('theme.hsluv')

local day_brightness = 0.22

---RGB transform
---@param color string
---@return number[]
local function rgb(color)
  color = color:lower()
  return {
    tonumber(color:sub(2, 3), 16) or 0,
    tonumber(color:sub(4, 5), 16) or 0,
    tonumber(color:sub(6, 7), 16) or 0,
  }
end

---RGB (Alpha Blend)
---@param foreground string
---@param alpha number|string
---@param background string
---@return string
local function blend(foreground, alpha, background)
  alpha = type(alpha) == 'string' and ((tonumber(alpha, 16) or 0) / 0xff)
    or alpha
  local bg = rgb(background)
  local fg = rgb(foreground)

  local function channel(i)
    local value = alpha * fg[i] + (1 - alpha) * bg[i]
    return math.floor(math.min(math.max(0, value), 255) + 0.5)
  end

  return string.format('#%02x%02x%02x', channel(1), channel(2), channel(3))
end

local function srgb_to_lin(c)
  c = c / 255.0
  return c <= 0.03928 and (c / 12.92) or (((c + 0.055) / 1.055) ^ 2.4)
end

local function luminance(hex)
  local ch = rgb(hex)
  return 0.2126 * srgb_to_lin(ch[1])
    + 0.7152 * srgb_to_lin(ch[2])
    + 0.0722 * srgb_to_lin(ch[3])
end

local function contrast_ratio(a, b)
  local la, lb = luminance(a), luminance(b)
  if la < lb then
    la, lb = lb, la
  end
  return (la + 0.05) / (lb + 0.05)
end

local function best_on(bg_hex, dark_ink, light_ink)
  return contrast_ratio(dark_ink, bg_hex) >= contrast_ratio(light_ink, bg_hex)
      and dark_ink
    or light_ink
end

---Tokyonight Invert logic
---@param color any
---@return any
local function invert(color)
  if type(color) == 'table' then
    local res = {}
    for key, value in pairs(color) do
      res[key] = invert(value)
    end
    return res
  elseif type(color) == 'string' then
    if color ~= 'NONE' and color:sub(1, 1) == '#' then
      local hsl = hsluv.hex_to_hsluv(color)
      hsl[3] = 100 - hsl[3]
      if hsl[3] < 40 then
        hsl[3] = hsl[3] + (100 - hsl[3]) * day_brightness
      end
      return hsluv.hsluv_to_hex(hsl)
    end
  end
  return color
end

local function compute_badges(p, is_dark)
  local dark_ink = is_dark and p.bg or p.fg
  local light_ink = is_dark and p.fg or p.bg
  if
    contrast_ratio('#18181c', dark_ink) > contrast_ratio('#18181c', light_ink)
  then
    dark_ink = '#18181c'
    light_ink = '#f4f4f8'
  end
  local keys = {
    'primary',
    'primary_bright',
    'secondary',
    'tertiary',
    'green',
    'pink',
    'red',
    'yellow',
    'purple',
    'teal',
    'blue',
    'orange',
  }
  local on = {}
  for _, k in ipairs(keys) do
    local bg = p[k] or p.primary
    on[k] = best_on(bg, dark_ink, light_ink)
  end
  local err = (p.diag and p.diag.error) or p.red or p.primary
  on.error = best_on(err, dark_ink, light_ink)
  return on
end

---@type theme.Palette
local dark = {
  mode = 'dark',
  bg = '#1b1d2b',
  bg_dim = '#161824',
  bg_deep = '#12131d',
  bg_highlight = '#2c304d',
  bg_search = '#2f3d54',
  on_search = '#c8d3f5',
  bg_inc_search = '#78a9ff',
  on_inc_search = '#141724',
  terminal_bg = '#1b1d2b',

  fg = '#c8d3f5',
  fg_muted = '#98a2cf',
  fg_gutter = '#565e8a',
  fg_dark = '#727bb0',

  border = '#3b4261',
  border_highlight = '#78a9ff',
  outline = '#5b6491',
  selection = '#2f365c',
  on_selection = '#c8d3f5',
  cursor_line = '#23273d',

  -- Floating Windows
  float = {
    bg = '#161824',
    fg = '#c8d3f5',
    border = '#3b4261',
    border_highlight = '#78a9ff',
  },

  primary = '#78a9ff',
  primary_fg = '#78a9ff',
  primary_dim = '#4b74cf',
  primary_bright = '#a1c2ff',
  on_primary = '#141724',
  secondary = '#82aaff',
  on_secondary = '#141724',
  tertiary = '#4fd6be',
  on_tertiary = '#122220',

  rosewater = '#f2d5cf',
  flamingo = '#eebebe',
  pink = '#fca7ea',
  mauve = '#ca9ee6',
  purple = '#c099ff',
  red = '#ff757f',
  red_dim = '#c53b53',
  maroon = '#ea999c',
  peach = '#ef9f76',
  orange = '#ff966c',
  yellow = '#ffc777',
  green = '#b5e385',
  green_dim = '#7fa663',
  green_bright = '#4fd6be',
  teal = '#4fd6be',
  sky = '#99d1db',
  sapphire = '#85c1dc',
  blue = '#82aaff',
  blue_dim = '#4f73c7',
  blue_bright = '#65bcff',
  lavender = '#babbf1',
  cyan = '#86e1fc',

  comment = '#737db3',
  terminal_black = '#444a73',

  git = {
    add = '#b5e385',
    change = '#78a9ff',
    delete = '#ff757f',
  },

  diag = {
    error = '#ff757f',
    warn = '#ffc777',
    info = '#78a9ff',
    hint = '#4fd6be',
    bg_error = blend('#ff757f', 0.16, '#1b1d2b'),
    bg_warn = blend('#ffc777', 0.16, '#1b1d2b'),
    bg_info = blend('#78a9ff', 0.16, '#1b1d2b'),
    bg_hint = blend('#4fd6be', 0.16, '#1b1d2b'),
  },

  diff = {
    add = blend('#b5e385', 0.17, '#1b1d2b'),
    change = blend('#78a9ff', 0.16, '#1b1d2b'),
    delete = blend('#ff757f', 0.17, '#1b1d2b'),
    text = blend('#78a9ff', 0.30, '#1b1d2b'),
  },
}
dark.on = compute_badges(dark, true)

---@param base theme.Palette
---@return theme.Palette
local function generate_light(base)
  local colors = vim.deepcopy(base)
  colors = invert(colors)
  colors.mode = 'light'

  colors.bg = '#f4f5fa'
  colors.bg_dim = '#e9ecf5'
  colors.bg_deep = '#dfe3f0'
  colors.bg_highlight = '#dfe4f2'
  colors.terminal_bg = colors.bg

  colors.fg = '#1e2235'
  colors.fg_muted = '#4a5273'
  colors.fg_gutter = '#848db3'
  colors.fg_dark = '#677096'
  colors.comment = '#6a7299'

  colors.border = '#b5bdd6'
  colors.outline = '#8a93b8'
  colors.primary = '#3366cc'
  colors.primary_fg = '#2c5bb8'
  colors.primary_dim = '#6086d6'
  colors.primary_bright = '#1f4ca6'
  colors.on_primary = '#ffffff'
  colors.border_highlight = colors.primary_fg
  colors.secondary = '#3f62b5'
  colors.on_secondary = '#ffffff'
  colors.tertiary = '#117a6b'
  colors.on_tertiary = '#ffffff'

  colors.float = {
    bg = '#edf0f8',
    fg = colors.fg,
    border = colors.border,
    border_highlight = colors.border_highlight,
  }

  colors.cursor_line = blend(colors.primary_fg, 0.08, colors.bg)
  colors.selection = blend(colors.primary_fg, 0.25, colors.bg)
  colors.on_selection = colors.fg
  colors.bg_search = blend(colors.tertiary, 0.26, colors.bg)
  colors.on_search = colors.fg
  colors.bg_inc_search = colors.primary
  colors.on_inc_search = colors.on_primary

  colors.red = '#c42b42'
  colors.red_dim = blend(colors.red, 0.65, colors.bg)
  colors.maroon = '#b3344f'
  colors.orange = '#b84c14'
  colors.peach = '#b5521b'
  colors.yellow = '#8a5d00'
  colors.green = '#2e7526'
  colors.green_dim = blend(colors.green, 0.65, colors.bg)
  colors.green_bright = '#1d6b38'
  colors.teal = '#117a6b'
  colors.cyan = '#0e748a'
  colors.sky = '#196e94'
  colors.sapphire = '#1f64a3'
  colors.blue = '#2c5bb8'
  colors.blue_dim = blend(colors.blue, 0.65, colors.bg)
  colors.blue_bright = '#1f4ca6'
  colors.purple = '#723eb8'
  colors.mauve = '#8139b0'
  colors.lavender = '#4d4db8'
  colors.pink = '#ad3482'
  colors.flamingo = '#a8434a'
  colors.rosewater = '#96514b'
  colors.terminal_black = '#cfd5e6'

  colors.git = {
    add = colors.green,
    change = colors.primary_fg,
    delete = colors.red,
  }

  colors.diag = {
    error = colors.red,
    warn = colors.yellow,
    info = colors.primary_fg,
    hint = colors.teal,
    bg_error = blend(colors.red, 0.14, colors.bg),
    bg_warn = blend(colors.yellow, 0.14, colors.bg),
    bg_info = blend(colors.primary_fg, 0.14, colors.bg),
    bg_hint = blend(colors.teal, 0.14, colors.bg),
  }

  colors.diff = {
    add = blend(colors.git.add, 0.16, colors.bg),
    change = blend(colors.git.change, 0.15, colors.bg),
    delete = blend(colors.git.delete, 0.16, colors.bg),
    text = blend(colors.git.change, 0.28, colors.bg),
  }

  colors.on = compute_badges(colors, false)
  return colors
end

---@param palette table
---@param variant "dark" | "light"
---@return theme.Palette
local function normalize(palette, variant)
  local is_dark = (palette.mode or variant) == 'dark'
  palette.mode = palette.mode or variant
  palette.primary_fg = palette.primary_fg or palette.primary
  palette.terminal_bg = palette.terminal_bg or palette.bg
  palette.on_primary = palette.on_primary
    or best_on(palette.primary, '#18181c', '#f4f4f8')
  palette.secondary = palette.secondary or palette.blue or palette.primary
  palette.on_secondary = palette.on_secondary
    or best_on(palette.secondary, '#18181c', '#f4f4f8')
  palette.tertiary = palette.tertiary or palette.teal or palette.primary
  palette.on_tertiary = palette.on_tertiary
    or best_on(palette.tertiary, '#18181c', '#f4f4f8')
  palette.on_selection = palette.on_selection or palette.fg
  palette.on_search = palette.on_search or palette.fg
  palette.bg_inc_search = palette.bg_inc_search or palette.primary
  palette.on_inc_search = palette.on_inc_search or palette.on_primary
  palette.outline = palette.outline or palette.border

  if type(palette.float) ~= 'table' then
    palette.float = {
      bg = palette.bg_dim,
      fg = palette.fg,
      border = palette.border,
      border_highlight = palette.border_highlight,
    }
  else
    palette.float.border_highlight = palette.float.border_highlight
      or palette.border_highlight
  end

  if type(palette.on) ~= 'table' then
    palette.on = compute_badges(palette, is_dark)
  else
    local fallback = compute_badges(palette, is_dark)
    for k, v in pairs(fallback) do
      if not palette.on[k] then
        palette.on[k] = v
      end
    end
  end

  return palette
end

local function make_preset_pair(dark_base, light_base)
  return {
    dark = normalize(vim.deepcopy(dark_base), 'dark'),
    light = normalize(vim.deepcopy(light_base), 'light'),
  }
end

local tokyonight_dark = dark
local tokyonight_light = generate_light(dark)

local catppuccin_dark = {
  mode = 'dark',
  bg = '#1e1e2e',
  bg_dim = '#181825',
  bg_deep = '#11111b',
  bg_highlight = '#313244',
  bg_search = '#364a4f',
  on_search = '#cdd6f4',
  bg_inc_search = '#89b4fa',
  on_inc_search = '#11111b',
  terminal_bg = '#1e1e2e',

  fg = '#cdd6f4',
  fg_muted = '#a6adc8',
  fg_gutter = '#585b70',
  fg_dark = '#7f849c',

  border = '#45475a',
  border_highlight = '#89b4fa',
  outline = '#6c7086',
  selection = '#333b59',
  on_selection = '#cdd6f4',
  cursor_line = '#26283b',

  float = {
    bg = '#181825',
    fg = '#cdd6f4',
    border = '#45475a',
    border_highlight = '#89b4fa',
  },

  primary = '#89b4fa',
  primary_fg = '#89b4fa',
  primary_dim = '#5a82c9',
  primary_bright = '#b4befe',
  on_primary = '#11111b',
  secondary = '#b4befe',
  on_secondary = '#11111b',
  tertiary = '#94e2d5',
  on_tertiary = '#11111b',

  rosewater = '#f5e0dc',
  flamingo = '#f2cdcd',
  pink = '#f5c2e7',
  mauve = '#cba6f7',
  purple = '#cba6f7',
  red = '#f38ba8',
  red_dim = blend('#f38ba8', 0.65, '#1e1e2e'),
  maroon = '#eba0ac',
  peach = '#fab387',
  orange = '#fab387',
  yellow = '#f9e2af',
  green = '#a6e3a1',
  green_dim = blend('#a6e3a1', 0.65, '#1e1e2e'),
  green_bright = '#94e2d5',
  teal = '#94e2d5',
  sky = '#89dceb',
  sapphire = '#74c7ec',
  blue = '#89b4fa',
  blue_dim = blend('#89b4fa', 0.65, '#1e1e2e'),
  blue_bright = '#89dceb',
  lavender = '#b4befe',
  cyan = '#89dceb',

  comment = '#787e99',
  terminal_black = '#45475a',

  git = {
    add = '#a6e3a1',
    change = '#89b4fa',
    delete = '#f38ba8',
  },

  diag = {
    error = '#f38ba8',
    warn = '#f9e2af',
    info = '#89b4fa',
    hint = '#94e2d5',
    bg_error = blend('#f38ba8', 0.16, '#1e1e2e'),
    bg_warn = blend('#f9e2af', 0.16, '#1e1e2e'),
    bg_info = blend('#89b4fa', 0.16, '#1e1e2e'),
    bg_hint = blend('#94e2d5', 0.16, '#1e1e2e'),
  },

  diff = {
    add = blend('#a6e3a1', 0.17, '#1e1e2e'),
    change = blend('#89b4fa', 0.16, '#1e1e2e'),
    delete = blend('#f38ba8', 0.17, '#1e1e2e'),
    text = blend('#89b4fa', 0.30, '#1e1e2e'),
  },
}

local catppuccin_light = {
  mode = 'light',
  bg = '#eff1f5',
  bg_dim = '#e6e9ef',
  bg_deep = '#dce0e8',
  bg_highlight = '#ccd0da',
  bg_search = '#c5dfe4',
  on_search = '#4c4f69',
  bg_inc_search = '#1e66f5',
  on_inc_search = '#ffffff',
  terminal_bg = '#eff1f5',

  fg = '#4c4f69',
  fg_muted = '#5c5f77',
  fg_gutter = '#8c8fa1',
  fg_dark = '#6c6f85',

  border = '#bcc0cc',
  border_highlight = '#1958d6',
  outline = '#7c7f93',
  selection = '#c1d2f4',
  on_selection = '#4c4f69',
  cursor_line = '#e4e8f2',

  float = {
    bg = '#e6e9ef',
    fg = '#4c4f69',
    border = '#bcc0cc',
    border_highlight = '#1e66f5',
  },

  primary = '#1e66f5',
  primary_fg = '#1958d6',
  primary_dim = '#5285eb',
  primary_bright = '#154ec2',
  on_primary = '#ffffff',
  secondary = '#4b58c7',
  on_secondary = '#ffffff',
  tertiary = '#0e7078',
  on_tertiary = '#ffffff',

  rosewater = '#a65746',
  flamingo = '#a84e4e',
  pink = '#ab3b8e',
  mauve = '#7b30de',
  purple = '#7b30de',
  red = '#c9123b',
  red_dim = blend('#c9123b', 0.65, '#eff1f5'),
  maroon = '#ba313f',
  peach = '#bd4a06',
  orange = '#bd4a06',
  yellow = '#965d08',
  green = '#2f7d20',
  green_dim = blend('#2f7d20', 0.65, '#eff1f5'),
  green_bright = '#1f6b2f',
  teal = '#117a82',
  sky = '#06739e',
  sapphire = '#16768a',
  blue = '#1958d6',
  blue_dim = blend('#1958d6', 0.65, '#eff1f5'),
  blue_bright = '#154ec2',
  lavender = '#485cd4',
  cyan = '#16768a',

  comment = '#6b6f87',
  terminal_black = '#bcc0cc',

  git = {
    add = '#2f7d20',
    change = '#1958d6',
    delete = '#c9123b',
  },

  diag = {
    error = '#c9123b',
    warn = '#965d08',
    info = '#1958d6',
    hint = '#0e7078',
    bg_error = blend('#c9123b', 0.14, '#eff1f5'),
    bg_warn = blend('#965d08', 0.14, '#eff1f5'),
    bg_info = blend('#1958d6', 0.14, '#eff1f5'),
    bg_hint = blend('#0e7078', 0.14, '#eff1f5'),
  },

  diff = {
    add = blend('#2f7d20', 0.15, '#eff1f5'),
    change = blend('#1958d6', 0.14, '#eff1f5'),
    delete = blend('#c9123b', 0.15, '#eff1f5'),
    text = blend('#1958d6', 0.26, '#eff1f5'),
  },
}

local presets = {
  tokyonight = make_preset_pair(tokyonight_dark, tokyonight_light),
  catppuccin = make_preset_pair(catppuccin_dark, catppuccin_light),
}

---@param name? theme.PresetName
---@return { dark: theme.Palette, light: theme.Palette }
local function get_preset(name)
  return presets[name or 'tokyonight'] or presets.tokyonight
end

return {
  dark = presets.tokyonight.dark,
  light = presets.tokyonight.light,
  presets = presets,
  get_preset = get_preset,
  normalize = normalize,
}
