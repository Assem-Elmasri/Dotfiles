return {
  {
    "catppuccin/nvim",
    name = "catppuccin",
    lazy = false,
    priority = 1000, -- load before everything else
    opts = {
      flavour = "mocha",
      transparent_background = false, -- set true to let Ghostty show through
      integrations = {
        cmp = true, gitsigns = true, nvimtree = false,
        treesitter = true, telescope = { enabled = true },
        which_key = true, mason = true, native_lsp = { enabled = true },
        indent_blankline = { enabled = true },
      },
    },
    config = function(_, opts)
      require("catppuccin").setup(opts)
      vim.cmd.colorscheme("catppuccin")
    end,
  },
}

