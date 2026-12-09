local M = {}

function M.setup()
  require('lib.animate').setup({
    duration = 20,
    easing = 'linear',
    fps = 120,
  })

  require('lib.win').setup({
    show = true,
    fixbuf = true,
    relative = 'editor',
    position = 'float',
    minimal = true,
    wo = {
      winhighlight = 'Normal:AevreWinNormal,NormalNC:AevreWinNormalNC,WinBar:AevreWinWinBar,WinBarNC:AevreWinWinBarNC,FloatTitle:AevreWinTitle,FloatFooter:AevreWinFooter,WinSeparator:AevreWinWinSeparator',
    },
    bo = {},
    title_pos = 'center',
    keys = { q = 'close' },
    footer_pos = 'center',
    footer_keys = false,
  })

  require('lib.terminal').setup({
    win = {
      style = 'terminal',
      backdrop = { blend = 90 },
      wo = {
        winhighlight = table.concat({
          'Normal:TerminalNormal',
          'NormalNC:TerminalNormalNC',
          'FloatBorder:TerminalBorder',
          'FloatTitle:TerminalTitle',
          'WinBar:TerminalWinBar',
          'WinBarNC:TerminalWinBarNC',
        }, ','),
      },
    },
  })

  require('lib.lazygit').setup({
    configure = true,
    config = {
      os = { editPreset = 'nvim-remote' },
      gui = { nerdFontsVersion = '3' },
    },
    theme_path = vim.fs.normalize(
      vim.fn.stdpath('cache') .. '/lazygit-theme.yml'
    ),
    theme = {
      [241] = { fg = 'Special' },
      activeBorderColor = { fg = 'MatchParen', bold = true },
      cherryPickedCommitBgColor = { fg = 'Identifier' },
      cherryPickedCommitFgColor = { fg = 'Function' },
      defaultFgColor = { fg = 'Normal' },
      inactiveBorderColor = { fg = 'FloatBorder' },
      optionsTextColor = { fg = 'Function' },
      searchingActiveBorderColor = { fg = 'MatchParen', bold = true },
      selectedLineBgColor = { bg = 'Visual' },
      unstagedChangesColor = { fg = 'diffRemoved' },
    },
    win = { backdrop = { blend = 90 } },
  })

  require('lib.scroll').setup({
    enabled = true,
    animate = {
      duration = { step = 10, total = 200 },
      easing = 'linear',
    },
    animate_repeat = {
      delay = 100,
      duration = { step = 5, total = 50 },
      easing = 'linear',
    },
    filter = function(buf)
      return vim.g.core_scroll ~= false
        and vim.b[buf].core_scroll ~= false
        and vim.bo[buf].buftype ~= 'terminal'
    end,
    debug = false,
  })

  local notify = require('lib.notify')
  notify.setup({
    timeout = 2000,
    max_width = 0.5,
    min_width = 40,
    max_height = 0.6,
    margin = { top = 1, right = 1, bottom = 0 },
    padding = 1,
    gap = 0,
    border = 'rounded',
    top_down = true,
    max_history = 200,
    max_visible = 5,
    animation = {
      preset = 'slide',
      duration = 240,
      easing = 'outQuad',
      fps = 60,
    },
    style = 'default',
    icons = {},
    lsp_progress = true,
    debug = true,
    merge_duplicates = 3000,
    routes = {
      {
        match = {
          exact = { 'notify' },
          message = {
            [[\v^\[nvim-treesitter/install/.+\]: (Downloading .+|Compiling parser|Installing parser|Language installed)$]],
          },
        },
        to = 'treesitter-progress',
      },
      {
        match = { exact = { 'notify' }, message = { [[\vsaved .*]] } },
        to = 'fidget',
      },
      {
        match = {
          exact = { 'notify' },
          message = { [[\v\c(written|已写入)]] },
        },
        to = 'fidget',
      },
      {
        match = {
          exact = { 'notify' },
          message = {
            [[\v\c^\d+ (行(发生改变|被去掉|被加入)|lines? (changed|removed|added|less)|fewer lines|more lines?|changes?)]],
          },
        },
        to = 'fidget',
      },
      { match = { exact = { 'notify' } }, to = 'notify' },
      { match = { prefix = { 'msg.show.' } }, to = 'notify' },
    },
    fidget = {
      max_visible = 5,
      margin_left = 1,
      margin_right = 1,
      margin_bottom = 1,
      timeout = 3000,
      spinner_frames = {
        '⠋',
        '⠙',
        '⠹',
        '⠸',
        '⠼',
        '⠴',
        '⠦',
        '⠧',
        '⠇',
        '⠏',
      },
      spinner_interval = 200,
    },
  })
  notify.unsubscribe('treesitter-install-progress')
  notify.subscribe(
    'treesitter-install-progress',
    {
      exact = { 'notify' },
      message = {
        [[\v^\[nvim-treesitter/install/.+\]: (Downloading .+|Compiling parser|Installing parser|Language installed)$]],
      },
    },
    vim.log.levels.INFO,
    function(event)
      local parser, status =
        event.content:match('^%[nvim%-treesitter/install/([^%]]+)%]: (.+)$')
      local token = 'treesitter-install:' .. parser
      if status == 'Language installed' then
        notify.fidget.finish(token, status)
      else
        notify.fidget.send(
          'Treesitter: ' .. parser,
          status,
          { token = token, spinner = true }
        )
      end
    end
  )

  require('lib.cmdline').setup({
    cmdline = {
      enabled = true,
      view = 'cmdline_popup',
      opts = {
        presets = {
          cmdline_popup = { position = 'top', title = 'Command', icon = '󰘳' },
          lua = { position = 'top', title = 'Lua', icon = '' },
          filter = { position = 'top', title = 'Filter', icon = '󰈲' },
          input = { position = 'top', title = 'Input', icon = '󰌌' },
          rename = { position = 'top', title = 'Rename', icon = '󰏫' },
          mini = { position = 'mini', border = 'none' },
        },
        width = { value = '60%', min = 40, max = 100 },
        border = 'rounded',
      },
      format = {
        cmdline = { pattern = '^:', view = 'cmdline_popup', icon = '󰘳' },
        filter = { pattern = '^:%s*!', view = 'filter', icon = '󰈲' },
        lua = {
          pattern = { '^:%s*lua%s+', '^:%s*lua%s*=%s*', '^:%s*=%s*' },
          view = 'lua',
          icon = '',
        },
        input = { view = 'input', icon = '󰌌' },
        rename = { view = 'rename', icon = '󰏫' },
      },
    },
    messages = {
      enabled = true,
      view = 'notify',
      view_error = 'notify',
      view_warn = 'notify',
      view_history = 'messages',
      view_search = 'notify',
    },
    popupmenu = {
      enabled = true,
      backend = 'nui',
      kind_icons = {},
    },
  })
end

return M
