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
  root_markers = vim.fn.has('nvim-0.11.3') == 1 and { root_markers1, root_markers2, { '.git' } }
    or vim.list_extend(vim.list_extend(root_markers1, root_markers2), { '.git' }),
  ---@type lspconfig.settings.lua_ls
  settings = {
    Lua = {
      codeLens = { enable = true },
      hint = { enable = true, semicolon = 'Disable' },
    },
  },
}
