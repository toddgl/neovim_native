-- LSP configuration for the Lua Language server
-- 
-- Neovim 0.11+ uses `vim.lsp.enable()` which automatically picks up files
-- inside the lsp/ folder. This file is returned as a Lu table and Neovim
-- psses it straight to the LSP client.
--
-- Requiremeents: lua-language-server must be on your $PATH.
--   pkg install luas-language-server

return {
  cmd = { 'lua-language-server' },
  filetypes = { 'lua' },
  settings = { 
					Lua = {
									-- neovim embeds LuaJIT, not vanila lua 5.1
									runtime = {version = "LuaJIT"},
									workspace = {
													-- Don't p[rompt about third party libraries
													checkthirdparty = false,
													-- Teach the server abouut Neovims Lua API so it knows abount vim.*.
													library = { vim.env.VIMRUNTIME },
									},
					},
	},
}

