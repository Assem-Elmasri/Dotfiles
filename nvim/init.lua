-- leader keys must be set b4 lazy.nvim loads so plugins use it
vim.g.mapleader = " " -- custom prefix to make my own shortcuts
vim.g.maplocalleader = "\\"


require("config.options")
require("config.keymaps")
require("config.autocmds")
require("config.lazy")


-- order matters: leader -> settings -> plugin manager
