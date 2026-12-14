--- ~/.config/nvim_native/init.lua
---
vim.g.mapleader = " "

require("options")
require("lsp")
require("colorscheme")
require("netrw")
require("find")
require("grep")
require("autocommands")
require("formatting")
require("autopairs")
require("markdown")
require("diagnostics")
require("statusline")

vim.api.nvim_create_autocmd("FileType", {
	pattern = "netrw",
	callback = function()
		vim.bo.bufhidden = "wipe"
	end,
})
