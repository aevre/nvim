---@type LazyPluginSpec
return {
  'NicolasGB/jj.nvim',
  version = '*',
  main = 'jj',
  cmd = {
    'J',
    'Jbrowse',
    'Jdiff',
    'Jvdiff',
    'Jhdiff',
    'Jread',
    'Jedit',
    'Jtabedit',
    'Jsplit',
    'Jvsplit',
  },
  lazy = true,
  -- stylua: ignore
  keys = {
    { '<leader>ja', function() require('jj.annotate').file() end, desc = 'JJ annotate file' },
    { '<leader>jA', function() require('jj.cmd').abandon() end, desc = 'JJ abandon' },
    { '<leader>jbc', function() require('jj.cmd').bookmark_create() end, desc = 'JJ bookmark create' },
    { '<leader>jbd', function() require('jj.cmd').bookmark_delete() end, desc = 'JJ bookmark delete' },
    { '<leader>jbm', function() require('jj.cmd').bookmark_move() end, desc = 'JJ bookmark move' },
    { '<leader>jB', '<cmd>Jbrowse<cr>', desc = 'JJ browse' },
    { '<leader>jB', ':Jbrowse<cr>', mode = 'x', desc = 'JJ browse selection' },
    { '<leader>jd', function() require('jj.diff').open_vdiff() end, desc = 'JJ diff current buffer' },
    { '<leader>jD', function() require('jj.cmd').describe() end, desc = 'JJ describe' },
    { '<leader>je', function() require('jj.cmd').edit() end, desc = 'JJ edit' },
    { '<leader>jf', function() require('jj.cmd').fetch() end, desc = 'JJ fetch' },
    { '<leader>jl', function() require('jj.cmd').log({ revisions = '::', limit = 1000 }) end, desc = 'JJ log all' },
    { '<leader>jL', function() require('jj.cmd').log() end, desc = 'JJ log' },
    { '<leader>jn', function() require('jj.cmd').new() end, desc = 'JJ new' },
    { '<leader>jN', function() require('jj.cmd').new({ args = { '--insert-before', '@' } }) end, desc = 'JJ new insert before' },
    { '<leader>jpb', function()
      local bookmarks = require('jj.utils').get_all_bookmarks()
      if #bookmarks == 0 then
        vim.notify('No local bookmarks to push', vim.log.levels.WARN)
        return
      end
      vim.ui.select(bookmarks, { prompt = 'Select bookmark to push:' }, function(bookmark)
        if bookmark then require('jj.cmd').push({ bookmark = 'exact:' .. bookmark }) end
      end)
    end, desc = 'JJ push selected bookmark' },
    { '<leader>jpl', function() require('jj.cmd').open_pr({ list_bookmarks = true }) end, desc = 'JJ open PR from bookmark list' },
    { '<leader>jpp', function() require('jj.cmd').push() end, desc = 'JJ push' },
    { '<leader>jpr', function() require('jj.cmd').open_pr() end, desc = 'JJ open PR' },
    { '<leader>jr', function() require('jj.cmd').rebase() end, desc = 'JJ rebase' },
    { '<leader>jR', function() require('jj.cmd').redo() end, desc = 'JJ redo' },
    { '<leader>js', function() require('jj.cmd').status() end, desc = 'JJ status' },
    { '<leader>jS', function() require('jj.cmd').squash() end, desc = 'JJ squash' },
    { '<leader>jts', function() require('jj.cmd').tag_set() end, desc = 'JJ tag set' },
    { '<leader>jtd', function() require('jj.cmd').tag_delete() end, desc = 'JJ tag delete' },
    { '<leader>jtp', function() require('jj.cmd').tag_push() end, desc = 'JJ tag push' },
    { '<leader>jU', function() require('jj.cmd').undo() end, desc = 'JJ undo' },
    { '<leader>jj', function() require('jj.picker').status() end, desc = 'Search JJ changed files' },
  },
  opts = {
    diff = { backend = 'native' },
    cmd = {
      keymaps = {
        log = {
          edit_immutable = 'E',
          new = 'c',
          new_after_immutable = 'C',
        },
      },
    },
  },
}
