local M = {}
local cache_dir = vim.fn.stdpath 'cache' .. '/clickhouse'
local cache = cache_dir .. '/columns.tsv'
local columns

function M.sync()
  if vim.fn.executable 'chq' == 0 then
    vim.notify('chq is required to refresh the ClickHouse schema', vim.log.levels.ERROR)
    return
  end

  local query = [[
    SELECT database, table, name FROM system.columns
    WHERE database NOT IN ('system', 'information_schema', 'INFORMATION_SCHEMA')
    ORDER BY database, table, position
  ]]
  vim.system(
    { 'chq', '-' },
    { stdin = query, text = true },
    vim.schedule_wrap(function(result)
      if result.code ~= 0 then
        vim.notify(vim.trim(result.stderr ~= '' and result.stderr or result.stdout), vim.log.levels.ERROR)
        return
      end

      vim.fn.mkdir(cache_dir, 'p', 448)
      local pending = cache .. '.' .. vim.fn.getpid()
      local ok, status = pcall(vim.fn.writefile, vim.split(result.stdout, '\n', { plain = true }), pending, 'b')
      if not ok or status ~= 0 or vim.fn.rename(pending, cache) ~= 0 then
        vim.fn.delete(pending)
        vim.notify('Could not save ClickHouse schema', vim.log.levels.ERROR)
        return
      end
      columns = nil
      vim.notify 'ClickHouse schema refreshed'
    end)
  )
end

function M.new()
  return M
end

function M:get_trigger_characters()
  return { '.' }
end

function M:get_completions(ctx, callback)
  local table_name = ctx.line:sub(1, ctx.cursor[2]):match '([%w_]+%.[%w_]+)%.[%w_]*$'
  if table_name and not columns and vim.fn.filereadable(cache) == 1 then
    columns = {}
    for _, row in ipairs(vim.fn.readfile(cache)) do
      local database, relation, name = row:match '^([%w_]+)\t([%w_]+)\t([%w_]+)$'
      if database then
        local qualified = database .. '.' .. relation
        columns[qualified] = columns[qualified] or {}
        table.insert(columns[qualified], { label = name, kind = vim.lsp.protocol.CompletionItemKind.Field })
      end
    end
  end
  callback { items = table_name and columns and vim.deepcopy(columns[table_name]) or {} }
end

return M
