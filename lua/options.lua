--options
vim.o.number = true
vim.o.relativenumber = true
vim.o.tabstop = 2
vim.o.softtabstop = 2
vim.o.signcolumn = "yes"
vim.o.undofile = true
vim.o.autoread = true
vim.o.cmdheight = 0

-- Use Tree-sitter to determine fold levels
vim.opt.foldmethod = "expr"
vim.opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"

-- Keep all folds open by default when opening a file
vim.opt.foldlevel = 99
vim.opt.foldlevelstart = 99
vim.opt.foldenable = true

-- Optional: Clean up the text displayed on a folded line
vim.opt.foldtext = ""

-- Open splits on the right rather tan thne default left
vim.opt.splitright = true

-- Always show statusline (use 3 for a single global statusline)
vim.o.laststatus = 3
