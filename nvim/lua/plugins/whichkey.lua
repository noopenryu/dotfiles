return {
  "folke/which-key.nvim",
  event = "VeryLazy",
  opts = {
    preset = "helix",
    delay = 300,
    spec = {
      { "<leader>b", group = "Buffer" },
      { "<leader>f", group = "Find / Picker" },
      { "<leader>g", group = "Git", mode = { "n", "v" } },
      { "<leader>gd", group = "Git Diffview" },
      { "<leader>gh", group = "Git Hunks", mode = { "n", "v" } },
      { "<leader>gt", group = "Git Toggle" },
      { "<leader>j", group = "Java (JDTLS)" },
      { "<leader>u", group = "UI / Notifications" },
      { "[", group = "Prev" },
      { "]", group = "Next" },
      { "g", group = "Goto" },
      { "gr", group = "LSP" },
    },
  },
  keys = {
    {
      "<leader>?",
      function()
        require("which-key").show({ global = false })
      end,
      desc = "Buffer Local Keymaps (which-key)",
    },
  },
}
