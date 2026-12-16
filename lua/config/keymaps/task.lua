vim.keymap.set('n', '<leader>tt', '<cmd>Task<cr>', { desc = 'Run task' })
vim.keymap.set(
  'n',
  '<leader>tc',
  '<cmd>TaskCreate<cr>',
  { desc = 'Create task' }
)
vim.keymap.set(
  'n',
  '<leader>to',
  '<cmd>TaskOutput<cr>',
  { desc = 'Show task output' }
)
vim.keymap.set('n', '<leader>tx', '<cmd>TaskStop<cr>', { desc = 'Stop task' })
vim.keymap.set('n', '<leader>tr', '<cmd>TaskRerun<cr>', { desc = 'Rerun task' })
vim.keymap.set(
  'n',
  '<leader>td',
  '<cmd>TaskClear<cr>',
  { desc = 'Select a task to clear its history' }
)
vim.keymap.set(
  'n',
  '<leader>tD',
  '<cmd>TaskClearAll<cr>',
  { desc = 'Clear all finished task history in project' }
)
