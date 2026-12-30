-- lua/plugins/lsp.lua

-- Copy diagnostic message to clipboard
local function copy_diagnostic()
  local line = vim.api.nvim_win_get_cursor(0)[1] - 1
  local diagnostics = vim.diagnostic.get(0, { lnum = line })
  if #diagnostics > 0 then
    local message = diagnostics[1].message
    if message then
      vim.fn.setreg("+", message)
      vim.notify("Diagnostic copied to clipboard", vim.log.levels.INFO)
    else
      vim.notify("No diagnostic message found", vim.log.levels.WARN)
    end
  else
    vim.notify("No diagnostics at cursor", vim.log.levels.WARN)
  end
end

return {
    {
      "benomahony/uv.nvim",
      opts = {
        picker_integration = true,
      },
    },
    {
      'stevearc/conform.nvim',
      opts = {
        formatters_by_ft = {
          python = { 'black' },
          sql = { "sqlfluff" },
          cpp = { 'clang_format' },
          c = { 'clang_format' },
          lua = { 'stylua' },
          go = { 'goimports', 'gofumpt' },
          javascript = { 'prettier' },
          typescript = { 'prettier' },
          javascriptreact = { 'prettier' },
          typescriptreact = { 'prettier' },
          json = { 'prettier' },
          html = { 'prettier' },
          css = { 'prettier' },
        },
        formatters = {
          sqlfluff = {
            command = "sqlfluff",
            args = { "format", "--dialect", "oracle", "--disable-progress-bar", "-" },
            stdin = true,
          },
        },
      },
      keys = {
        { '<leader>cf', function() require('conform').format({ async = true }) end, desc = 'Format' },
      },
    },
    {
    'neovim/nvim-lspconfig',
    lazy = false,
    cmd = { 'Mason', 'LspInfo' },
    dependencies = {
      'williamboman/mason.nvim',
      'williamboman/mason-lspconfig.nvim',
      'hrsh7th/nvim-cmp',
      'WhoIsSethDaniel/mason-tool-installer.nvim'
    },
    config = function()
      require('mason').setup()
      require('mason-tool-installer').setup({
        ensure_installed = {
          -- LSP servers
          'lua_ls', 'pyright', 'ts_ls', 'rust_analyzer', 'clangd', 'gopls', 'terraformls',
          -- Formatters
          'black', 'stylua', 'clang-format', 'prettier', 'goimports', 'gofumpt',
          -- Linters
          'tflint',
        }
      })
      -- mason-lspconfig v2 dropped `handlers` and renamed `automatic_installation`,
      -- so the old per-server setup() never ran and cmp's capabilities were never
      -- sent (no auto-import completions). vim.lsp.config('*') is the v2/0.11+ way
      -- to apply defaults to every server, and mason-lspconfig enables the ones it
      -- has installed.
      vim.lsp.config('*', {
        capabilities = require('cmp_nvim_lsp').default_capabilities(),
      })

      vim.lsp.config('pyright', {
        settings = {
          python = {
            analysis = {
              -- Offers `import x` completions for symbols not yet imported; cmp
              -- applies the import edit when the item is resolved.
              autoImportCompletions = true,
              diagnosticMode = 'openFilesOnly',
              useLibraryCodeForTypes = true,
            },
          },
        },
      })

      require('mason-lspconfig').setup({
        automatic_enable = true,
      })

      -- Use regular keymaps in LspAttach
      vim.api.nvim_create_autocmd('LspAttach', {
        callback = function(args)
          local opts = { buffer = args.buf }

          -- Go-to mappings (no leader)
          vim.keymap.set('n', 'gd', vim.lsp.buf.definition, vim.tbl_extend('force', opts, { desc = 'Go to definition' }))
          vim.keymap.set('n', 'gD', vim.lsp.buf.declaration, vim.tbl_extend('force', opts, { desc = 'Go to declaration' }))
          vim.keymap.set('n', 'gi', vim.lsp.buf.implementation, vim.tbl_extend('force', opts, { desc = 'Go to implementation' }))
          vim.keymap.set('n', 'gr', vim.lsp.buf.references, vim.tbl_extend('force', opts, { desc = 'References' }))
          vim.keymap.set('n', 'K', vim.lsp.buf.hover, vim.tbl_extend('force', opts, { desc = 'Hover documentation' }))

          -- Leader mappings
          vim.keymap.set('n', '<leader>cr', vim.lsp.buf.rename, vim.tbl_extend('force', opts, { desc = 'Rename' }))
          vim.keymap.set('n', '<leader>ca', vim.lsp.buf.code_action, vim.tbl_extend('force', opts, { desc = 'Code action' }))

          -- Diagnostics
          vim.keymap.set('n', '<leader>cd', vim.diagnostic.open_float, vim.tbl_extend('force', opts, { desc = 'Show diagnostic' }))
          vim.keymap.set('n', '<leader>cc', function()
            vim.diagnostic.open_float(nil, { focus = false })
            vim.schedule(copy_diagnostic)
          end, vim.tbl_extend('force', opts, { desc = 'Copy diagnostic' }))
          vim.keymap.set('n', '[d', vim.diagnostic.goto_prev, vim.tbl_extend('force', opts, { desc = 'Previous diagnostic' }))
          vim.keymap.set('n', ']d', vim.diagnostic.goto_next, vim.tbl_extend('force', opts, { desc = 'Next diagnostic' }))
        end,
      })
    end,
  }
}
