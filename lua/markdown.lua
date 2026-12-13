-- ~/.config/nvim_native/lua/markdown.lua

-- ~/.config/nvim_native/lua/markdown.lua
vim.api.nvim_create_autocmd("FileType", {
	pattern = "markdown",
	callback = function(args)
		pcall(vim.treesitter.start, args.buf)

		vim.opt_local.conceallevel = 2
		vim.opt_local.concealcursor = ""
		vim.opt_local.wrap = true
		vim.opt_local.linebreak = true
		vim.opt_local.breakindent = true

		vim.keymap.set("n", "<leader>m", function()
			vim.opt_local.conceallevel = vim.opt_local.conceallevel:get() == 0 and 2 or 0
		end, { buffer = args.buf, desc = "Toggle Markdown conceal" })
	end,

	vim.api.nvim_buf_create_user_command(0, "AlignTable", function()
		local start_line = vim.fn.search("^[^|]", "bnW") + 1
		local end_line = vim.fn.search("^[^|]", "nW") - 1
		if end_line < start_line then
			end_line = vim.fn.line("$")
		end
		vim.cmd(start_line .. "," .. end_line .. "!column -t -s '|' -o '|'")
	end, { desc = "Align Markdown table under cursor" }),
})
