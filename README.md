# neovim_native

This is an implementation of neovim version 12.6+ that doesn't use plugins 

***Bold***
 
### Function folding


| Keybind | Action |
| --------| -------|
| za | Toggle the fold under the cursor (open/close) |
| zR | Open all folds in the file |
| zM | Close all folds in the file |
| zj / zk |	Jump to the next / previous fold |


### Markdown display

Neovim ships with built-in Markdown Tree-sitter parsers (markdown and markdown_inline). You can hide raw syntax characters (**, `, [text](url)) while keeping the line under your cursor editable by adding an lua/markdown.lua file to your configuration directory

| Keybind | Action |
| --------| -------|
| m | Toggle the markdown display |

