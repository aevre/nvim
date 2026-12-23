---@type LazyPluginSpec
return {
  'julienvincent/hunk.nvim',
  main = 'hunk',
  lazy = true,
  dependencies = { 'MunifTanjim/nui.nvim', 'nvim-mini/mini.icons' },
  cmd = { 'HunkDiffEditor', 'HunkDiffView', 'DiffEditor' },
  opts = {},
}
