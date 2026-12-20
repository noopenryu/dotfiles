return {
  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    config = function()
      vim.lsp.enable({
        'vtsls',
        'ty', -- python lsp from astral
        'gopls',
        'rust_analyzer',
        'clangd',
        'lua_ls',
        'bashls',
        'yamlls',
        'jsonls',
        'docker_language_server'
      })
    end,
  }
}
