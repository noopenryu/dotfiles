return {
  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    config = function()
      vim.lsp.enable({
        'vtsls',
        'ty', -- python lsp from astral
        'gopls',
        'jdtls',
        'rust_analyzer',
        'clangd',
        'lua_ls',
      })
    end,
  }
}
