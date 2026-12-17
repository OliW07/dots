local function cmake(command)
  return function() require('config.tasks').cmake(command) end
end

return {
  {
    'WhoIsSethDaniel/mason-tool-installer.nvim',
    cmd = { 'MasonToolsInstall', 'MasonToolsUpdate', 'MasonToolsClean' },
    dependencies = { 'mason-org/mason.nvim' },
    opts = {
      run_on_start = false,
      ensure_installed = {
        'lua-language-server', 'typescript-language-server', 'json-lsp', 'yaml-language-server',
        'html-lsp', 'css-lsp', 'bash-language-server', 'marksman', 'clangd', 'pyright',
        'gopls', 'tailwindcss-language-server', 'biome', 'eslint-lsp',
        'prettier', 'stylua', 'ruff', 'shellcheck', 'goimports', 'gofumpt', 'staticcheck',
        'selene', 'yamllint', 'clang-format', 'debugpy',
      },
    },
  },

  {
    'mfussenegger/nvim-dap',
    dependencies = {
      'rcarriga/nvim-dap-ui',
      'nvim-neotest/nvim-nio',
      'mason-org/mason.nvim',
    },
    keys = {
      { '<F5>', '<cmd>DapContinue<CR>', desc = 'Debug start/continue' },
      { '<F1>', '<cmd>DapStepInto<CR>', desc = 'Step into' },
      { '<F2>', '<cmd>DapStepOver<CR>', desc = 'Step over' },
      { '<F3>', '<cmd>DapStepOut<CR>', desc = 'Step out' },
      { '<F7>', function() require('dapui').toggle() end, desc = 'Debug UI' },
      { '<leader>bb', '<cmd>DapToggleBreakpoint<CR>', desc = 'Toggle breakpoint' },
      {
        '<leader>bB',
        function()
          require('dap').set_breakpoint(vim.fn.input 'Breakpoint condition: ')
        end,
        desc = 'Conditional breakpoint',
      },
    },
    main = 'config.dap',
    opts = {},
  },

  {
    'mfussenegger/nvim-lint',
    event = { 'BufReadPre', 'BufNewFile' },
    config = function()
      require('config.lint').setup()
    end,
  },

  {
    'Civitasv/cmake-tools.nvim',
    dependencies = { 'nvim-lua/plenary.nvim' },
    cmd = {
      'CMakeGenerate',
      'CMakeBuild',
      'CMakeRun',
      'CMakeDebug',
      'CMakeSelectBuildType',
      'CMakeSelectBuildTarget',
      'CMakeSelectLaunchTarget',
      'CMakeSelectCwd',
      'CMakeSelectBuildDir',
    },
    keys = {
      { '<leader>cc', cmake 'CMakeGenerate', desc = 'CMake configure' },
      { '<leader>cb', cmake 'CMakeBuild', desc = 'CMake build' },
      { '<leader>cr', cmake 'CMakeRun', desc = 'CMake run' },
      { '<leader>cd', cmake 'CMakeDebug', desc = 'CMake debug' },
      { '<leader>ct', cmake 'CMakeSelectBuildType', desc = 'Select build type' },
      { '<leader>cs', cmake 'CMakeSelectBuildTarget', desc = 'Select build target' },
      { '<leader>cl', cmake 'CMakeSelectLaunchTarget', desc = 'Select launch target' },
    },
    config = function()
      local tools = require 'cmake-tools'
      -- The pinned executor and runner call this hook unconditionally before spawning.
      require('cmake-tools.utils').save_all_named_buffers = function()
        require('config.tasks').save_project(tools.get_config().cwd)
      end
      local dap = { type = 'lldb' }
      if vim.fn.has 'mac' == 1 then
        -- Apple's LLDB can time out attaching through the terminal launcher.
        dap.runInTerminal = false
        dap.console = 'internalConsole'
      end
      tools.setup {
        cmake_build_directory = 'build',
        cmake_regenerate_on_save = false,
        cmake_build_options = { '-j', tostring(vim.uv.available_parallelism()) },
        cmake_dap_configuration = dap,
      }
    end,
  },
}
