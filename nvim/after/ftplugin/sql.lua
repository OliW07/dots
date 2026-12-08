vim.keymap.set('n', '<leader>kq', require('config.clickhouse').query_file, {
  buffer = true,
  desc = 'Query file in ClickHouse Cloud',
})
