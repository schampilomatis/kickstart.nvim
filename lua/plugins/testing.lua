return {
  'nvim-neotest/neotest',
  dependencies = {
    'nvim-neotest/nvim-nio',
    'nvim-lua/plenary.nvim',
    'antoinemadec/FixCursorHold.nvim',
    'nvim-treesitter/nvim-treesitter',
    'nvim-neotest/neotest-python',
  },
  config = function()
    local neotest_client
    require('neotest').setup {

      adapters = { require 'neotest-python' { runner = 'pytest', dap = { justMyCode = false } } },
      consumers = {
        _capture_client = function(client)
          neotest_client = client
          return {}
        end,
      },
    }

    vim.api.nvim_set_keymap('n', '<leader>tt', "<cmd>lua require('neotest').run.run()<CR>", { noremap = true, silent = true, desc = 'Run current [T]est' })

    local function test_root()
      local env = vim.env.NVIM_TEST_ROOT
      if env and env ~= '' then
        return vim.fn.fnamemodify(vim.fs.normalize(env), ':p')
      end
      return vim.fn.getcwd()
    end

    vim.keymap.set('n', '<leader>ta', function()
      require('neotest').run.run(test_root())
    end, { desc = 'Run [A]ll tests' })
    vim.api.nvim_set_keymap(
      'n',
      '<leader>td',
      "<cmd>lua require('neotest').run.run({ strategy = 'dap' })<CR>",
      { noremap = true, silent = true, desc = '[D]ebug current test' }
    )
    vim.api.nvim_set_keymap(
      'n',
      '<leader>tf',
      "<cmd>lua require('neotest').run.run(vim.fn.expand('%'))<CR>",
      { noremap = true, silent = true, desc = 'Run current [F]ile' }
    )
    vim.keymap.set('n', '<leader>tx', function()
      if not neotest_client then
        vim.notify('neotest client not ready', vim.log.levels.WARN)
        return
      end
      local nt = require 'neotest'
      local count = 0
      for _, aid in ipairs(nt.state.adapter_ids()) do
        local results = neotest_client:get_results(aid) or {}
        for pos_id, res in pairs(results) do
          if res.status == 'failed' then
            nt.run.run(pos_id)
            count = count + 1
          end
        end
      end
      vim.notify('Rerunning ' .. count .. ' failed test(s)')
    end, { desc = 'Rerun failed tests' })
    vim.api.nvim_set_keymap('n', '<leader>tc', "<cmd>lua require('neotest').run.stop()<CR>", { noremap = true, silent = true, desc = '[C]ancel test' })
    vim.api.nvim_set_keymap('n', '<leader>ts', "<cmd>lua require('neotest').summary.toggle()<CR>", { noremap = true, silent = true, desc = '[S]how summary' })
    vim.api.nvim_set_keymap(
      'n',
      '<leader>to',
      "<cmd>lua require('neotest').output.open({ enter = true })<CR>",
      { noremap = true, silent = true, desc = 'Show [O]utput' }
    )
  end,
}
