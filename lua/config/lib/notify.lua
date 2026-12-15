return function()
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
end
