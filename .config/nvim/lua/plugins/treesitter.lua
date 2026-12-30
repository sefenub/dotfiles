return {
  {
    'nvim-treesitter/nvim-treesitter',
    build = ':TSUpdate',
    lazy = false,
    config = function()
      -- No `force = true`: install() early-returns for parsers already in
      -- site/parser, so this is a no-op after the first run. With force it
      -- re-downloads and recompiles all of them on every startup and blocks
      -- input. Updates come from `build = ':TSUpdate'`, not from here.
      require('nvim-treesitter').install({
        'lua', 'helm', 'python', 'go', 'javascript', 'typescript',
        'rust', 'c', 'cpp', 'terraform', 'sql', 'json', 'html', 'css',
      })
      vim.api.nvim_create_autocmd('FileType', {
        callback = function()
          pcall(vim.treesitter.start)
        end,
      })
    end,
  },
}
