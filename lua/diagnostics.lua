--- ~/.config/nvim_native/lua/diagnostics.lua
---
vim.keymap.set("n", "<leader>d", function()
	vim.diagnostic.setqflist()
	vim.cmd("copen")
end, { silent = true })
