--- ~/.config/nvim_native/lua/dir.lua
-- Toggle a 25-column left-hand directory explorer split (replaces :Lexplore)

vim.keymap.set("n", "<leader>e", function()
	for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
		local buf = vim.api.nvim_win_get_buf(win)
		if vim.bo[buf].filetype == "directory" then
			vim.api.nvim_win_close(win, true)
			return
		end
	end

	local dir = vim.fn.expand("%:p:h")
	if dir == "" or vim.fn.isdirectory(dir) == 0 then
		dir = vim.fn.getcwd()
	end

	vim.cmd("topleft 25vsplit " .. vim.fn.fnameescape(dir))
end, { silent = true, desc = "Toggle directory explorer" })

-- Nerd Font icons by file extension / type (:help dir-decorate)
local ns_icons = vim.api.nvim_create_namespace("dir_nerd_icons")

local ext_icons = {
	lua = { icon = " ", hl = "Function" },
	py = { icon = " ", hl = "Statement" },
	md = { icon = " ", hl = "Title" },
	ts = { icon = " ", hl = "Type" },
	js = { icon = " ", hl = "Constant" },
	json = { icon = " ", hl = "Number" },
	sh = { icon = " ", hl = "String" },
	typ = { icon = " ", hl = "Special" },
}

local function decorate_dir(buf)
	vim.api.nvim_buf_clear_namespace(buf, ns_icons, 0, -1)
	local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)

	for i, name in ipairs(lines) do
		if name ~= "" then
			local icon, hl = " ", "Normal"
			if name:sub(-1) == "/" then
				icon, hl = " ", "Directory"
			else
				local ext = name:match("%.([^%.]+)$")
				if ext and ext_icons[ext] then
					icon = ext_icons[ext].icon
					hl = ext_icons[ext].hl
				end
			end

			vim.api.nvim_buf_set_extmark(buf, ns_icons, i - 1, 0, {
				virt_text = { { icon, hl } },
				virt_text_pos = "inline",
			})
		end
	end
end

-- Decorate directory listings whenever dir.lua refreshes or loads a buffer
vim.api.nvim_create_autocmd("User", {
	pattern = "DirReadPost",
	callback = function(ev)
		decorate_dir(ev.buf)
	end,
})

-- Buffer-local navigation and file operations inside directory buffers
vim.api.nvim_create_autocmd("FileType", {
	pattern = "directory",
	callback = function(ev)
		local buf = ev.buf
		vim.bo[buf].bufhidden = "wipe"

		-- Reliable path resolver using the buffer's actual directory path
		local function get_paths()
			local buf_name = vim.api.nvim_buf_get_name(buf)
			local dir = buf_name ~= "" and buf_name or vim.fn.getcwd()
			local item = vim.api.nvim_get_current_line()
			local clean_item = item:gsub("/$", "")
			local full = vim.fs.joinpath(dir, clean_item)
			return dir, item, full
		end

		local function refresh()
			vim.cmd("edit")
		end

		-- Schedule keymaps so they take precedence over dir.lua's built-in mappings
		vim.schedule(function()
			if not vim.api.nvim_buf_is_valid(buf) then
				return
			end

			-- <CR>: Open folders in-place; open files in main window or vertical split to the right
			vim.keymap.set("n", "<CR>", function()
				local _, item, full = get_paths()
				if item == "" then
					return
				end

				if item:sub(-1) == "/" or vim.fn.isdirectory(full) == 1 then
					vim.cmd("edit " .. vim.fn.fnameescape(full))
					return
				end

				if vim.fn.winnr("$") > 1 and vim.fn.winnr() == 1 then
					vim.cmd("wincmd l")
					local cur_buf = vim.api.nvim_get_current_buf()
					local is_empty = vim.api.nvim_buf_get_name(cur_buf) == ""
						and not vim.bo[cur_buf].modified
						and vim.api.nvim_buf_line_count(cur_buf) == 1
						and vim.api.nvim_buf_get_lines(cur_buf, 0, 1, false)[1] == ""

					if is_empty then
						vim.cmd("edit " .. vim.fn.fnameescape(full))
					else
						vim.cmd("rightbelow vsplit " .. vim.fn.fnameescape(full))
					end
				else
					vim.cmd("edit " .. vim.fn.fnameescape(full))
				end
			end, { buffer = buf, nowait = true, silent = true, desc = "Open file or directory" })
		end)

		-- % : Create a new file (touch)
		vim.keymap.set("n", "%", function()
			local dir = get_paths()
			vim.ui.input({ prompt = "New file: " }, function(name)
				if not name or name == "" then
					return
				end
				local target = vim.fs.joinpath(dir, name)
				vim.fn.mkdir(vim.fn.fnamemodify(target, ":h"), "p")
				vim.fn.writefile({}, target)
				refresh()
			end)
		end, { buffer = buf, silent = true, desc = "Create new file" })

		-- d : Create a new directory (mkdir)
		vim.keymap.set("n", "d", function()
			local dir = get_paths()
			vim.ui.input({ prompt = "New directory: " }, function(name)
				if not name or name == "" then
					return
				end
				vim.fn.mkdir(vim.fs.joinpath(dir, name), "p")
				refresh()
			end)
		end, { buffer = buf, silent = true, desc = "Create new directory" })

		-- R : Rename file or directory (mv)
		vim.keymap.set("n", "R", function()
			local dir, item, full = get_paths()
			if item == "" then
				return
			end
			local clean = item:gsub("/$", "")
			vim.ui.input({ prompt = "Rename to: ", default = clean }, function(new_name)
				if not new_name or new_name == "" or new_name == clean then
					return
				end
				local ok, err = vim.uv.fs_rename(full, vim.fs.joinpath(dir, new_name))
				if not ok then
					vim.notify("Rename failed: " .. tostring(err), vim.log.levels.ERROR)
				end
				refresh()
			end)
		end, { buffer = buf, silent = true, desc = "Rename file/directory" })

		-- D : Delete file or directory (rm)
		vim.keymap.set("n", "D", function()
			local _, item, full = get_paths()
			if item == "" then
				return
			end
			local choice = vim.fn.confirm("Delete " .. item .. "?", "&Yes\n&No", 2)
			if choice == 1 then
				vim.fn.delete(full, "rf")
				refresh()
			end
		end, { buffer = buf, silent = true, desc = "Delete file/directory" })
	end,
})
