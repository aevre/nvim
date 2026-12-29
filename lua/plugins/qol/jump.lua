---@type LazyPluginSpec
return {
  'aevre/jump.nvim',
  dir = vim.env.NVIM_PLUGIN_MODE == 'dev' and vim.fn.expand(
    '~/Projects/lib/jump.nvim'
  ) or nil,
  name = 'jump.nvim',
  main = 'jump',
  lazy = false,
  opts = {
    input = { default = 'xiaohe', case_sensitive = false },
    char = { backdrop = true, jump_labels = false },
    matcher = {
      fuzzy = false,
      segmented = true,
    },
  },
  keys = function()
    local modes = { 'n', 'x' }
    local function pick_node()
      require('jump').treesitter_pick()
    end

    local keys = {
      { 's', '<Nop>', mode = modes, desc = 'Jump prefix' },
      {
        'ss',
        function()
          require('jump').search()
        end,
        mode = modes,
        desc = 'Jump: search',
      },
      {
        'sw',
        function()
          require('jump').word()
        end,
        mode = modes,
        desc = 'Jump: word start',
      },
      {
        'se',
        function()
          require('jump').word({ position = 'end' })
        end,
        mode = modes,
        desc = 'Jump: word end',
      },
      {
        'sl',
        function()
          require('jump').line()
        end,
        mode = modes,
        desc = 'Jump: line',
      },
      {
        'sh',
        function()
          require('jump').line({ position = 'end', label_position = 'right' })
        end,
        mode = modes,
        desc = 'Jump: line',
      },
      { 'st', pick_node, mode = modes, desc = 'Jump: syntax node' },
      { 'S', pick_node, mode = modes, desc = 'Jump: syntax node' },
    }

    for _, kind in ipairs({ 'f', 'F', 't', 'T', ';', ',' }) do
      keys[#keys + 1] = {
        kind,
        function()
          require('jump').char({ kind = kind })
        end,
        mode = modes,
        desc = 'Jump: char ' .. kind,
      }
    end
    return keys
  end,
}
