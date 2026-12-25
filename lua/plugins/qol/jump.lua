---@type LazyPluginSpec
return {
  'aevre/jump.nvim',
  dir = vim.fn.isdirectory(vim.fn.expand('~/Projects/lib/jump.nvim')) == 1
      and vim.fn.expand('~/Projects/lib/jump.nvim')
    or nil,
  name = 'jump.nvim',
  main = 'jump',
  lazy = false,
  opts = {
    input = { default = 'xiaohe', case_sensitive = false },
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
        desc = 'Jump: word',
      },
      {
        'sl',
        function()
          require('jump').line()
        end,
        mode = modes,
        desc = 'Jump: line',
      },
      { 'st', pick_node, mode = modes, desc = 'Jump: syntax node' },
      { 'S', pick_node, mode = modes, desc = 'Jump: syntax node' },
    }

    for _, kind in ipairs({ 'f', 'F', 't', 'T', ';', ',' }) do
      keys[#keys + 1] = {
        'sc' .. kind,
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
