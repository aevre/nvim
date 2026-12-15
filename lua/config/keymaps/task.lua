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
