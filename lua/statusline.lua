--- ~/.config/nvim_native/lua/statusline
---

--- ~/.config/nvim_native/lua/statusline
---

local function set_stl_highlights()
	local pms = vim.api.nvim_get_hl(0, { name = "PmenuSel", link = false })
	local dir = vim.api.nvim_get_hl(0, { name = "Directory", link = false })
	local vis = vim.api.nvim_get_hl(0, { name = "Visual", link = false })
	local str = vim.api.nvim_get_hl(0, { name = "String", link = false })
	local fn = vim.api.nvim_get_hl(0, { name = "Function", link = false })
	local typ = vim.api.nvim_get_hl(0, { name = "Type", link = false })
	local cmt = vim.api.nvim_get_hl(0, { name = "Comment", link = false })

	vim.api.nvim_set_hl(0, "StlMode", { fg = pms.fg, bg = vis.bg, bold = true })
	vim.api.nvim_set_hl(0, "StlGit", { fg = dir.fg, bg = pms.bg })
	vim.api.nvim_set_hl(0, "StlLsp", { fg = str.fg })

	-- Filetype icon highlight groups derived from your active colorscheme
	vim.api.nvim_set_hl(0, "StlIconPy", { fg = typ.fg })
	vim.api.nvim_set_hl(0, "StlIconLua", { fg = fn.fg })
	vim.api.nvim_set_hl(0, "StlIconMd", { fg = dir.fg })
	vim.api.nvim_set_hl(0, "StlIconTxt", { fg = cmt.fg })
end

set_stl_highlights()
vim.api.nvim_create_autocmd("ColorScheme", { callback = set_stl_highlights })

local modes = {
	n = "NORMAL",
	i = "INSERT",
	v = "VISUAL",
	V = "V-LINE",
	["\22"] = "V-BLOCK",
	c = "COMMAND",
	t = "TERMINAL",
	R = "REPLACE",
	s = "SELECT",
	S = "S-LINE",
	["\19"] = "S-BLOCK",
}

local ft_icons = {
	directory = { icon = " ", hl = "StlIconMd" },
	python = { icon = " ", hl = "StlIconPy" },
	lua = { icon = " ", hl = "StlIconLua" },
	markdown = { icon = " ", hl = "StlIconMd" },
	text = { icon = "   ", hl = "StlIconTxt" },
	json = { icon = " ", hl = "StlIconPy" },
	yaml = { icon = " ", hl = "StlIconMd" },
	toml = { icon = " ", hl = "StlIconMd" },
	sh = { icon = " ", hl = "StlIconLua" },
	bash = { icon = " ", hl = "StlIconLua" },
	zsh = { icon = " ", hl = "StlIconLua" },
}

local function get_lsp_clients()
	local clients = vim.lsp.get_clients({ bufnr = 0 })
	if #clients == 0 then
		return ""
	end
	local names = {}
	for _, client in ipairs(clients) do
		table.insert(names, client.name)
	end
	return "%#StlLsp# " .. table.concat(names, ",") .. "%* │ "
end

local function update_git_and_path()
	local filepath = vim.api.nvim_buf_get_name(0)
	if filepath == "" or vim.bo.buftype ~= "" then
		vim.b.git_branch = nil
		vim.b.rel_path = nil
		return
	end

	local file_dir = vim.fn.isdirectory(filepath) == 1 and filepath or vim.fn.fnamemodify(filepath, ":h")
	local root = vim.fn.system({ "git", "-C", file_dir, "rev-parse", "--show-toplevel" }):gsub("%s+$", "")
	if vim.v.shell_error == 0 and root ~= "" then
		vim.b.git_branch = vim.fn.system({ "git", "-C", file_dir, "branch", "--show-current" }):gsub("%s+$", "")
		vim.b.rel_path = filepath:sub(#root + 2)
	else
		vim.b.git_branch = nil
		vim.b.rel_path = vim.fn.fnamemodify(filepath, ":~:.")
	end
end

function _G._statusline()
	local mode = modes[vim.fn.mode()] or vim.fn.mode():upper()
	local branch = (vim.b.git_branch and vim.b.git_branch ~= "")
			and ("%#StlGit#  " .. vim.b.git_branch:gsub("%%", "%%%%") .. " %*")
		or ""

	local raw_path = (vim.b.rel_path and vim.b.rel_path ~= "") and vim.b.rel_path or vim.fn.expand("%:~:.")
	if raw_path == "" then
		raw_path = "[No Name]"
	end
	local path = raw_path:gsub("%%", "%%%%") .. "%m"

	local diag = ""
	local counts = vim.diagnostic.count(0) or {}
	local labels = { " ", " ", " ", " " }
	local hls = { "DiagnosticError", "DiagnosticWarn", "DiagnosticInfo", "DiagnosticHint" }
	for i = 1, 4 do
		if counts[i] and counts[i] > 0 then
			diag = diag .. "%#" .. hls[i] .. "#" .. labels[i] .. counts[i] .. "%* "
		end
	end

	local lsp = get_lsp_clients()

	local ft = vim.bo.filetype ~= "" and vim.bo.filetype or "text"
	local entry = ft_icons[ft]
	local ft_segment = entry and ("%#" .. entry.hl .. "#" .. entry.icon .. "%*" .. ft) or ("   " .. ft)

	return "%#StlMode# " .. mode .. " %*" .. branch .. " " .. path .. "%=" .. diag .. lsp .. ft_segment .. " │ %l:%c "
end

vim.api.nvim_create_autocmd({ "BufEnter", "BufFilePost", "DirChanged" }, {
	callback = update_git_and_path,
})

vim.api.nvim_create_autocmd({ "DiagnosticChanged", "LspAttach", "LspDetach" }, {
	callback = function()
		vim.cmd("redrawstatus!")
	end,
})

vim.o.statusline = "%!v:lua._statusline()"
