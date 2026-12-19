return {
  "folke/which-key.nvim",
  event = "VeryLazy",
  opts = {
    prefix = "helix",
    delay = 300,
  },

  config = function(_, opts)
    local wk = require("which-key")
    wk.setup(opts)
    
    wk.add({
      
    })
  end
}
