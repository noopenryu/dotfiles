return {
  {
    'saghen/blink.cmp',
    dependencies = { 'rafamadriz/friendly-snippets' },
    version = '1.*',
    opts = {
      keymap = { preset = 'default'},
      completion = {
        documentation = { auto_show = true },
        accept = { auto_brackets = { enabled = true }
        }
      },
      appearance = {
        use_nvim_cmp_as_default = false,
        nerd_font_variant = 'normal',
      },
      signature = { enabled = true },
      sources = {
        default = { 'lsp', 'path', 'snippets', 'buffer'}, 
      },
      fuzzy = {
        implementation = "prefer_rust_with_warning"
      }
    },
  },
}
