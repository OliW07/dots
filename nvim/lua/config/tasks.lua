local M = {}
local run_terminals = {}

function M.jobs()
  return vim.uv.available_parallelism and vim.uv.available_parallelism() or math.max(1, #(vim.uv.cpu_info() or {}))
end

local function project_path()
  if vim.bo.filetype == 'oil' then
    return require('oil').get_current_dir()
  end
  local path = vim.b.review_lsp_path or vim.api.nvim_buf_get_name(0)
  if path ~= '' and not path:match '^%a[%w+.-]*://' then
    return path
  end
end

function M.save_project(root)
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_loaded(buf) and vim.bo[buf].buftype == '' and vim.bo[buf].modified then
      local path = vim.api.nvim_buf_get_name(buf)
      if path ~= '' and vim.fs.relpath(root, path) then
        vim.api.nvim_buf_call(buf, vim.cmd.update)
      end
    end
  end
end

local function cmake_root()
  local path = project_path() or vim.fn.getcwd()
  local cwd = vim.fn.getcwd()
  local selected = vim.fs.abspath(require('cmake-tools').get_config().cwd)
  if selected ~= cwd and vim.fn.filereadable(selected .. '/CMakeLists.txt') == 1 then
    return selected -- :CMakeSelectCwd sets the plugin's source directory directly.
  end
  local nearest = vim.fs.root(path, 'CMakeLists.txt')
  if not nearest then
    return
  end
  local boundary = vim.fs.root(nearest, '.git')
  local root = nearest
  local dir = nearest
  while dir do
    if vim.fn.filereadable(dir .. '/CMakeLists.txt') == 1 then
      root = dir
      if
        (dir == cwd and vim.fn.haslocaldir(-1, 0) == 2)
        or vim.fn.filereadable(dir .. '/CMakePresets.json') == 1
        or vim.fn.filereadable(dir .. '/CMakeUserPresets.json') == 1
      then
        break
      end
    end
    local parent = vim.fs.dirname(dir)
    if dir == boundary or dir == parent then
      break
    end
    dir = parent
  end
  return root
end

local function open_run_terminal()
  local tab = vim.api.nvim_get_current_tabpage()
  for old_buf, run in pairs(run_terminals) do
    if not vim.api.nvim_buf_is_valid(old_buf) then
      run_terminals[old_buf] = nil
    elseif run.exited and run.tab == tab then
      for _, win in ipairs(vim.fn.win_findbuf(old_buf)) do
        if vim.api.nvim_win_get_tabpage(win) == tab then
          vim.api.nvim_set_current_win(win)
          vim.api.nvim_win_set_buf(win, vim.api.nvim_create_buf(false, true))
          if #vim.fn.win_findbuf(old_buf) == 0 then
            vim.api.nvim_buf_delete(old_buf, { force = true })
          end
          run_terminals[old_buf] = nil
          return
        end
      end
    end
  end
  vim.cmd 'botright 12new'
end

local function run_in_terminal(cmd, cwd)
  open_run_terminal()
  local terminal = vim.api.nvim_get_current_buf()
  local run = { tab = vim.api.nvim_get_current_tabpage(), exited = false }
  run_terminals[terminal] = run
  vim.api.nvim_create_autocmd('TermClose', {
    buffer = terminal,
    once = true,
    callback = function()
      run.exited = true
      vim.schedule(function()
        if vim.api.nvim_get_current_buf() == terminal then
          vim.cmd.stopinsert()
        end
      end)
    end,
  })
  if vim.fn.jobstart(cmd, { term = true, cwd = cwd }) > 0 then
    vim.cmd.startinsert()
  else
    run_terminals[terminal] = nil
    vim.cmd.bwipeout()
    vim.notify('Could not start ' .. cmd[1], vim.log.levels.ERROR)
  end
end

function M.cmake(command)
  local root = cmake_root()
  if not root then
    local file = vim.api.nvim_buf_get_name(0)
    local standalone = vim.bo.buftype == '' and file ~= '' and (vim.bo.filetype == 'c' or vim.bo.filetype == 'cpp')
    if standalone and (command == 'CMakeGenerate' or command == 'CMakeBuild' or command == 'CMakeRun') then
      vim.cmd.update()
      return run_in_terminal({
        'sh', '-c', 'g++ -std=c++23 "$1" -o "$2" && exec "$2"', 'compile-and-run', file, vim.fn.tempname(),
      }, vim.fs.dirname(file))
    end
    return vim.notify('No CMakeLists.txt found', vim.log.levels.WARN)
  end
  if vim.fn.getcwd() ~= root then
    vim.cmd.tcd(vim.fn.fnameescape(root))
  end
  local cmake = require 'cmake-tools'
  if (command == 'CMakeRun' or command == 'CMakeDebug') and not cmake.get_build_targets():is_ok() then
    -- Configure first. The pinned runner stops after generating its first code model.
    cmake.generate({ bang = false, fargs = {} }, function(result)
      if result:is_ok() and cmake.get_config().cwd == root then
        vim.cmd(command)
      end
    end)
  else
    vim.cmd(command)
  end
end

function M.file_action()
  local win, buf = vim.api.nvim_get_current_win(), vim.api.nvim_get_current_buf()
  local file, ft = vim.api.nvim_buf_get_name(buf), vim.bo[buf].filetype
  local python = ft == 'python'
  if vim.bo[buf].buftype ~= '' or file == '' or file:match '^%a[%w+.-]*://' or not (python or ft == 'c' or ft == 'cpp' or ft == 'cmake') then
    return vim.notify('Open a Python, C, C++ or CMake file first', vim.log.levels.INFO)
  end
  local actions = python and { 'Run', 'Debug' } or { 'Build', 'Run', 'Debug' }
  vim.ui.select(actions, { prompt = 'Action for ' .. vim.fs.basename(file) }, function(action)
    if not action or not vim.api.nvim_win_is_valid(win) or vim.api.nvim_win_get_buf(win) ~= buf then
      return
    end
    vim.api.nvim_set_current_win(win)
    if not python then
      return M.cmake('CMake' .. action)
    end
    vim.cmd.update()
    local launch = require('config.dap').python_launch(file)
    if action == 'Debug' then
      require('dap').run(launch)
    else
      run_in_terminal({ launch.pythonPath, file }, launch.cwd)
    end
  end)
end

function M.show_commit()
  local file, line = vim.api.nvim_buf_get_name(0), vim.fn.line '.'
  if vim.bo.buftype ~= '' or file == '' then
    return vim.notify 'Open a working-tree file first'
  end
  local root = vim.fs.root(file, '.git')
  if not root then
    return vim.notify 'Not inside a Git repository'
  end
  -- Blame the line as displayed, including inserted and deleted unsaved lines.
  local contents = table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), '\n')
  if vim.bo.endofline then
    contents = contents .. '\n'
  end
  local cmd = { 'git', 'blame', '--contents', '-', '--porcelain', '-L', line .. ',' .. line, '--', file }
  vim.system(cmd, { cwd = root, text = true, stdin = contents }, function(result)
    vim.schedule(function()
      local commit = result.code == 0 and result.stdout:match '^(%x+)'
      if not commit or commit:match '^0+$' then
        return vim.notify 'No committed change for this line'
      end
      -- Fugitive resolves its repository from the originating file.
      vim.cmd('tabedit ' .. vim.fn.fnameescape(file))
      vim.cmd('G show ' .. commit)
    end)
  end)
end

return M
