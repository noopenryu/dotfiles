return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    build = ":TSUpdate", -- Automatically update parsers when updating the plugin
    lazy = false,        -- Load early for syntax highlighting
    config = function()
      local ts = require("nvim-treesitter")
      ts.setup({})
      ts.install({
        "lua", "vim", "vimdoc", "query",
        "java",
        "go", "gomod", "gosum",
        "python",
        "rust",
        "c", "make",
        "javascript", "typescript", 
        "html", "css",
        "json", "yaml", "toml", "xml", "bash", "dockerfile",
        "sql",
        "markdown", "markdown_inline", "regex"
      })

      vim.api.nvim_create_autocmd("FileType", {
        pattern = {"*"},
        callback = function(ev) 
          if ev.match == "bigfile" then
            return
          end

          if not pcall(vim.treesitter.start, ev.buf) then
            return
          end

          vim.wo[0][0].foldmethod = "expr"

          if vim.fn.has("nvim-0.13") == 1 then
            vim.wo[0][0].foldexpr = vim.treesitter.foldexpr
            vim.bo[ev.buf].indentexpr = ts.indentexpr
          else
            vim.wo.foldexpr = "v:lua.vim.treesitter.foldexpr()"
            vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end
      })
    end,
  }
}
