local M = {}
local cache_dir = vim.fn.stdpath 'cache' .. '/clickhouse'
local cache = cache_dir .. '/columns.tsv'
local schema
local kind = vim.lsp.protocol.CompletionItemKind

local keywords = [[
  SELECT DISTINCT FROM FINAL WHERE PREWHERE JOIN INNER LEFT RIGHT FULL CROSS OUTER AS ON USING
  ARRAY GLOBAL ANY ALL AND OR NOT IN BETWEEN LIKE ILIKE IS NULL WITH GROUP BY HAVING QUALIFY
  ORDER ASC DESC LIMIT OFFSET UNION EXCEPT INTERSECT OVER PARTITION WINDOW CASE WHEN THEN ELSE END
  SHOW DESCRIBE EXPLAIN CREATE TABLE VIEW INSERT INTO VALUES ALTER DROP SETTINGS FORMAT
]]
local functions = 'count countIf sum sumIf avg min max uniq uniqExact quantile if multiIf coalesce toDate toDateTime'

local function load_schema()
  local scopes = { [''] = {} }
  local function add(scope, label, item_kind)
    scopes[scope] = scopes[scope] or {}
    scopes[scope][label] = { label = label, kind = item_kind }
  end

  for keyword in keywords:gmatch '%S+' do
    add('', keyword, kind.Keyword)
  end
  for name in functions:gmatch '%S+' do
    add('', name, kind.Function)
  end
  if vim.fn.filereadable(cache) == 1 then
    for _, row in ipairs(vim.fn.readfile(cache)) do
      local database, relation, name = row:match '^([%w_]+)\t([%w_]+)\t([%w_]+)$'
      if database then
        local qualified = database .. '.' .. relation
        add('', qualified, kind.Struct)
        add(database, relation, kind.Struct)
        add(qualified, name, kind.Field)
        add('', name, kind.Field)
        add(':table', relation, kind.Struct)
        add(':database', database, kind.Module)
        add(':name', relation, kind.Struct)
        add(':name', database, kind.Module)
        add(':name', name, kind.Field)
      end
    end
  end
  return scopes
end

function M.sync()
  if vim.fn.executable 'chq' == 0 then
    vim.notify('chq is required to refresh the ClickHouse schema', vim.log.levels.ERROR)
    return
  end

  local query = [[
    SELECT database, table, name FROM system.columns
    WHERE database NOT IN ('system', 'information_schema', 'INFORMATION_SCHEMA')
    ORDER BY database, table, position
    FORMAT TabSeparated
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
      schema = nil
      vim.notify 'ClickHouse schema refreshed'
    end)
  )
end

function M.query_file()
  local file = vim.api.nvim_buf_get_name(0)
  if file == '' or vim.bo.buftype ~= '' then
    return vim.notify('Open a named SQL file first', vim.log.levels.WARN)
  end
  if vim.fn.executable 'chq' == 0 then
    return vim.notify('chq is required to run ClickHouse queries', vim.log.levels.ERROR)
  end
  vim.cmd.update()
  require('config.tasks').run_in_terminal({ 'chq', file }, vim.fn.getcwd())
end

function M.new()
  return M
end

function M:get_trigger_characters()
  return { '.' }
end

local function open_quote(text)
  local quote, start, escaped
  for position, mark in text:gmatch [[()(['"`\])]] do
    if position ~= escaped then
      if quote and mark == '\\' then
        escaped = position + 1
      elseif quote == mark then
        quote = nil
      elseif not quote and mark ~= '\\' then
        quote, start = mark, position
      end
    end
  end
  return quote, start
end

local function qualifier(text)
  return (text:gsub('(["`])([%w_]+)%1', '%2')):match '([%w_.]+)%.[%w_]*$'
end

function M:get_completions(ctx, callback)
  schema = schema or load_schema()
  local before = ctx.line:sub(1, ctx.cursor[2])
  local quote, start = open_quote(before)
  local scope = qualifier(before) or ''
  local fragment
  if quote then
    fragment = before:sub(start + 1)
    if not fragment:match '^[%w_.]*$' then
      return callback { items = {} }
    end
    local context = before:sub(1, start - 1)
    if quote == "'" then
      context = context:lower()
      local field = context:match '([%w_]+)["`]?%s*=+%s*$' or context:match '([%w_]+)["`]?%s+in%s*%([^()]*$'
      scope = (field == 'table' or field == 'database') and ':' .. field or ':name'
    else
      scope = qualifier(context) or ':name'
    end
  end
  local items = vim.deepcopy(vim.tbl_values(schema[scope] or {}))
  if fragment then
    local suffix = ctx.line:sub(ctx.cursor[2] + 1):match '^[%w_.]*'
    if (fragment .. suffix):find('.', 1, true) then
      local row = ctx.cursor[1] - 1
      local range = { start = { line = row, character = start }, ['end'] = { line = row, character = ctx.cursor[2] + #suffix } }
      for _, item in ipairs(items) do
        item.textEdit = { newText = item.label, range = range }
      end
    end
  end
  callback { items = items }
end

return M
