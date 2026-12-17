vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')
vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open buffer diagnostic location list' })
vim.keymap.set('n', '<leader>Q', vim.diagnostic.open_float, { desc = 'Show diagnostic float' })
vim.keymap.set('n', '<leader>xq', vim.diagnostic.setqflist, { desc = 'Open workspace diagnostic quickfix list' })
vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })
vim.keymap.set('n', '<leader>tt', '<cmd>botright 10split | terminal<CR><cmd>startinsert<CR>', { desc = 'Open terminal' })

vim.keymap.set('n', '<S-h>', '<C-w><C-h>', { desc = 'Move focus to left window' })
vim.keymap.set('n', '<S-l>', '<C-w><C-l>', { desc = 'Move focus to right window' })
vim.keymap.set('n', '<S-j>', '<C-w><C-j>', { desc = 'Move focus to lower window' })
vim.keymap.set('n', '<S-k>', '<C-w><C-k>', { desc = 'Move focus to upper window' })

vim.keymap.set('t', '<C-h>', '<C-\\><C-n><C-w><C-h>', { desc = 'Move focus to left window' })
vim.keymap.set('t', '<C-l>', '<C-\\><C-n><C-w><C-l>', { desc = 'Move focus to right window' })
vim.keymap.set('t', '<C-j>', '<C-\\><C-n><C-w><C-j>', { desc = 'Move focus to lower window' })
vim.keymap.set('t', '<C-k>', '<C-\\><C-n><C-w><C-k>', { desc = 'Move focus to upper window' })

vim.keymap.set('n', '<C-d>', '<C-d>zz', { desc = 'Scroll down and center' })
vim.keymap.set('n', '<C-u>', '<C-u>zz', { desc = 'Scroll up and center' })

vim.keymap.set('n', 'n', 'nzzzv', { desc = 'Next search result centered' })
vim.keymap.set('n', 'N', 'Nzzzv', { desc = 'Prev search result centered' })

vim.keymap.set('n', '<leader>Y', function()
  local path = vim.fn.expand '%:p'
  path = path:gsub('^%a[%w.+-]*://', '')
  vim.fn.setreg('+', path)
  vim.notify('Copied: ' .. path)
end, { desc = 'Yank absolute file path' })
vim.keymap.set('n', '<leader>d', '"_d', { desc = 'Delete without yank' })
vim.keymap.set('n', '<leader>D', '"_D', { desc = 'Delete line without yank' })
vim.keymap.set({ 'n', 'x' }, '<leader>xc', '"_c', { desc = 'Change without yank' })

vim.keymap.set('n', '<leader>w', '<cmd>w<CR>', { desc = 'Save buffer' })
vim.keymap.set('n', '<leader>bd', '<cmd>bd<CR>', { desc = 'Delete buffer' })

vim.keymap.set('n', '<leader>ff', function()
  local dir = require('oil').get_current_dir()
  if not dir and vim.bo.buftype == '' and vim.api.nvim_buf_get_name(0) ~= '' then
    dir = vim.fn.expand '%:p:h'
  end
  require('telescope.builtin').find_files { cwd = dir or vim.fn.getcwd() }
end, { desc = 'Find files in current directory' })
vim.keymap.set('n', '<leader>fF', '<cmd>Telescope find_files<CR>', { desc = 'Find files in working directory' })
vim.keymap.set('n', '<leader>fg', '<cmd>Telescope live_grep<CR>', { desc = 'Live grep' })
vim.keymap.set('n', '<leader>fb', '<cmd>Telescope buffers<CR>', { desc = 'Find buffers' })

vim.keymap.set('n', '<leader>ch', '<cmd>CPPMan<CR>', { desc = 'CppRef pages' })

vim.keymap.set('n', '<leader>gS', function()
  require('config.tasks').show_commit()
end, { desc = 'Git show commit for current line' })

vim.keymap.set('n', '<leader>gl', '<cmd>G log<CR>', { desc = 'Git log' })

vim.keymap.set('n', '<leader>r', function()
  require('config.tasks').file_action()
end, { desc = 'Run, build or debug' })
vim.keymap.set('n', '<leader>F', function()
  require('config.tasks').format_project()
end, { desc = 'Format C/C++ project' })
