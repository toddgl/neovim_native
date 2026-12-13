---
local map = vim.keymap.set

local pair_map = {
	["("] = ")",
	["["] = "]",
	["{"] = "}",
	['"'] = '"',
	["'"] = "'",
	["`"] = "`",
}

local bracket_pairs = {
	["("] = ")",
	["["] = "]",
	["{"] = "}",
}

for open, close in pairs(pair_map) do
	map("i", open, function()
		local line = vim.api.nvim_get_current_line()
		local col = vim.api.nvim_win_get_cursor(0)[2]
		local prev_char = line:sub(col, col)
		local next_char = line:sub(col + 1, col + 1)

		if open == close then
			if next_char == close then
				return "<Right>"
			end
			if prev_char:match("[%w_]") then
				return open
			end
		end

		return open .. close .. "<Left>"
	end, { expr = true })

	if open ~= close then
		map("i", close, function()
			local line = vim.api.nvim_get_current_line()
			local col = vim.api.nvim_win_get_cursor(0)[2]
			if line:sub(col + 1, col + 1) == close then
				return "<Right>"
			end
			return close
		end, { expr = true })
	end
end

map("i", "<BS>", function()
	local line = vim.api.nvim_get_current_line()
	local col = vim.api.nvim_win_get_cursor(0)[2]
	local prev_char = line:sub(col, col)
	local next_char = line:sub(col + 1, col + 1)
	if pair_map[prev_char] == next_char then
		return "<BS><Del>"
	end
	return "<BS>"
end, { expr = true })

map("i", "<CR>", function()
	if vim.fn.pumvisible() == 1 then
		return "<CR>"
	end

	local line = vim.api.nvim_get_current_line()
	local col = vim.api.nvim_win_get_cursor(0)[2]
	local prev_char = line:sub(col, col)
	local next_char = line:sub(col + 1, col + 1)
	if bracket_pairs[prev_char] == next_char then
		return "<CR><Esc>O"
	end
	return "<CR>"
end, { expr = true })
