local opt = vim.opt

-- Lines, line nums
opt.number = true
opt.relativenumber = true -- makes motions easier
opt.cursorline = true -- highlights the line the cursor on
opt.signcolumn = "yes" -- always show sign cols
opt.scrolloff = 8 -- # lines of context above/below cursor
opt.wrap = false
opt.colorcolumn = "100"

-- Identation
opt.expandtab = true -- spaces no tabs
opt.shiftwidth = 2
opt.tabstop = 2	-- how wide a literal tab renders
opt.softtabstop = 2
opt.smartindent = true -- indent after {, 
opt.breakindent = true -- wrapped lines keep indent

-- Search
opt.ignorecase = true
opt.smartcase = true
opt.hlsearch = true
opt.incsearch = true

-- Files
opt.undofile = true
opt.swapfile = false -- no .swp clutter
opt.backup = false
opt.autoread = true -- relaods file changed on disk

-- Res
opt.updatetime = 250
opt.timeoutlen = 400

-- Sys clipboard
opt.clipboard = "unnamedplus"

-- Apearance
opt.termguicolors = true
opt.background = "dark"
opt.cmdheight = 1
opt.pumheight = 12 -- completion menu height

-- Mouse on
opt.mouse = "a"

-- Completion behaviour
opt.completeopt = { "menu", "menuone", "noselect" }

-- Invisible characters, subtle
opt.list = true
opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

-- Folding
opt.foldmethod = "expr"
opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
opt.foldlevel = 99
opt.foldlevelstart = 99
