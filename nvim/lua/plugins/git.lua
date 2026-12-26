return {
  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    config = function()
      require("gitsigns").setup({
        current_line_blame = false,
        signs = {
          add = { text = "▎" },
          change = { text = "▎" },
          delete = { text = "" },
          topdelete = { text = "" },
          changedelete = { text = "▎" },
          untracked = { text = "▎" },
        },
        signs_staged = {
          add = { text = "▎" },
          change = { text = "▎" },
          delete = { text = "" },
          topdelete = { text = "" },
          changedelete = { text = "▎" },
        },
        on_attach = function(bufnr)
          local gs = require('gitsigns')

          local function map(mode, l, r, opts)
            opts = opts or {}
            opts.buffer = bufnr
            vim.keymap.set(mode, l, r, opts)
          end


          -- Navigation
          map('n', ']c', function()
            if vim.wo.diff then
              vim.cmd.normal({ vim.v.count1 .. ']c', bang = true })
            else
              gs.nav_hunk('next')
            end
          end, { desc = "Gitsign: Next Hunk" })

          map('n', '[c', function()
            if vim.wo.diff then
              vim.cmd.normal({ vim.v.count1 .. '[c', bang = true })
            else
              gs.nav_hunk('prev')
            end
          end, { desc = "Gitsign: Prev Hunk" })

          -- Actions
          map({'n', 'v'}, '<leader>ghs', gs.stage_hunk, { desc = "Gitsign: Stage Hunk" })
          map({'n', 'v'}, '<leader>ghr', gs.reset_hunk, { desc = "Gitsign: Reset Hunk" })
          map('n', '<leader>ghp', gs.preview_hunk_inline, { desc = "Gitsign: Preview Hunk" })
          map('n', '<leader>ghS', gs.stage_buffer, { desc = "Gitsign: Stage Buffer" })

          map('n', '<leader>ghR', gs.reset_buffer, { desc = "Gitsign: Reset Buffer" })
          map('n', '<leader>ghP', gs.preview_hunk, { desc = "Gitsign: Preview Hunk Popup"})
          map('n', '<leader>ghd', gs.diffthis, { desc = 'Gitsign: Diff with current working tree' })
          map('n', '<leader>ghD', function()
            gs.diffthis('~')
          end, { desc = 'Gitsign: Diff with HEAD' })

          map('n', '<leader>ghb', function()
            gs.blame_line({ full = true })
          end, { desc = "Gitsign: Blame Line" })

          map('n', '<leader>gtb', gs.toggle_current_line_blame, { desc = 'Gitsign: toggle inline blame of current line'})


        end,

      })
    end,
  },
  -- diffview plugin
  {
    "dlyongemallo/diffview-plus.nvim",
    cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewFileHistory" },
    config = function()
      require("diffview").setup({
        enhanced_diff_hl = true,
        use_icons = true,
        view = {
          default = { layout = 'diff2_horizontal'},
          merge_tool = { layout = 'diff3_horizontal'}

        },
        file_panel = {
          listing_type = "tree",
          win_config = { position = 'left', width = 35 }
        }
      })
    end,
    keys = {
      { "<leader>gdo", "<cmd>DiffviewOpen<cr>", desc = "Git: Diffview Open" },
      { "<leader>gdc", "<cmd>DiffviewClose<cr>", desc = "Git: Diffview Close" },
      { "<leader>gdh", "<cmd>DiffviewFileHistory %<cr>", desc = "Git: File History" },
    },
  },
}
