-- ~/.config/nvim_native/lua/markdown.lua

local function align_markdown_table()
	local cur_line = vim.api.nvim_win_get_cursor(0)[1]
	local total_lines = vim.api.nvim_buf_line_count(0)

	local function is_table_row(lnum)
		if lnum < 1 or lnum > total_lines then
			return false
		end
		local line = vim.api.nvim_buf_get_lines(0, lnum - 1, lnum, false)[1]
		return line:match("^%s*|.*|%s*$") ~= nil
	end

	if not is_table_row(cur_line) then
		vim.notify("Cursor is not inside a Markdown table", vim.log.levels.WARN)
		return
	end

	-- Find the top and bottom boundaries of the contiguous table
	local start_line = cur_line
	while is_table_row(start_line - 1) do
		start_line = start_line - 1
	end

	local end_line = cur_line
	while is_table_row(end_line + 1) do
		end_line = end_line + 1
	end

	local lines = vim.api.nvim_buf_get_lines(0, start_line - 1, end_line, false)
	local rows = {}
	local col_widths = {}
	local indent = lines[1]:match("^(%s*)") or ""

	-- Parse cells and measure maximum display widths
	for r_idx, line in ipairs(lines) do
		local trimmed = line:match("^%s*|(.*)|%s*$")
		local cells = {}
		local col = 1

		for cell in (trimmed .. "|"):gmatch("([^|]*)|") do
			local clean = vim.trim(cell)
			cells[col] = clean

			local is_sep = clean:match("^:?%-+:?$") ~= nil
			local width = is_sep and 3 or vim.fn.strdisplaywidth(clean)
			col_widths[col] = math.max(col_widths[col] or 3, width)
			col = col + 1
		end
		rows[r_idx] = cells
	end

	-- Rebuild formatted lines
	local formatted = {}
	for r_idx, cells in ipairs(rows) do
		local parts = {}
		for c_idx = 1, #col_widths do
			local text = cells[c_idx] or ""
			local target_w = col_widths[c_idx]

			if text:match("^:?%-+:?$") then
				local left_colon = text:sub(1, 1) == ":"
				local right_colon = text:sub(-1) == ":"
				local dash_count = target_w - (left_colon and 1 or 0) - (right_colon and 1 or 0)
				local sep = (left_colon and ":" or "")
					.. string.rep("-", math.max(1, dash_count))
					.. (right_colon and ":" or "")
				table.insert(parts, " " .. sep .. " ")
			else
				local pad = target_w - vim.fn.strdisplaywidth(text)
				table.insert(parts, " " .. text .. string.rep(" ", pad) .. " ")
			end
		end
		formatted[r_idx] = indent .. "|" .. table.concat(parts, "|") .. "|"
	end

	vim.api.nvim_buf_set_lines(0, start_line - 1, end_line, false, formatted)
end

-- Style heading levels with distinct colors and bold text
vim.api.nvim_set_hl(0, "@markup.heading.1.markdown", { fg = "#7aa2f7", bold = true })
vim.api.nvim_set_hl(0, "@markup.heading.2.markdown", { fg = "#bb9af7", bold = true })
vim.api.nvim_set_hl(0, "@markup.heading.3.markdown", { fg = "#7dcfff", bold = true })
vim.api.nvim_set_hl(0, "@markup.heading.4.markdown", { fg = "#9ece6a", bold = true })

-- Make concealed bullets and checkboxes crisp instead of faded
vim.api.nvim_set_hl(0, "Conceal", { fg = "#e0af68", bold = true })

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

		vim.api.nvim_buf_create_user_command(args.buf, "AlignTable", align_markdown_table, {
			desc = "Align Markdown table under cursor",
		})

		vim.keymap.set("n", "<leader>ta", align_markdown_table, {
			buffer = args.buf,
			desc = "Align Markdown table",
		})
	end,
})
