---
vim.g.mapleader = " "

require("options")
require("lsp")
require("colorscheme")
require("netrw")
require("statusline")
require("find")
require("grep")
require("autocommands")
require("formatting")
require("autopairs")
require("markdown")

vim.api.nvim_create_autocmd("FileType", {
	pattern = "netrw",
	callback = function()
		vim.bo.bufhidden = "wipe"
	end,
})
