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
      position = 'float',
      keys = {
        self_to_normal = {
          'jk',
          function()
            vim.cmd('stopinsert')
          end,
          mode = 't',
          expr = false,
          desc = 'Single escape to normal mode',
        },
      },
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
    win = { keys = { self_to_normal = false } },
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

  require('config.lib.notify')()

  require('lib.input').setup({
    titles = {
      ['New Name: '] = '󰏫 Rename',
      ['Rename File: '] = '󰏫 Rename File',
    },
  })

  require('config.lib.cmdline')()
  require('config.lib.task')()
end

return M
