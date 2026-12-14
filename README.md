# neovim_native

This is an implementation of neovim version 12.6+ that doesn't use plugins 

### Directory Administration

| Keybind    | Action                                                                                    |
| ---------- | ----------------------------------------------------------------------------------------- |
| <leader> e | Open the directory view in the left side bar                                              |
| < Ctl>     | Opens folders inside the sidebar, or opens files in the main editing window to the right. |
| -          | Built into dir.lua by default; navigates up to the parent directory.                      |
| %          | Prompts for a filename (supports nested paths like sub/file.lua) and creates it.          |
| d          | Prompts for a folder name and creates it.                                                 |
| R          | Prompts to rename the file or folder under the cursor.                                    |
| D          | Prompts for confirmation and deletes the file or folder under the cursor.                 |

### Buffers

| Keybind    | Action                                                 |
| ---------- | ------------------------------------------------------ |
| v          | Open file from directory tree on vertical split buffer |
| < Ctl-w> h | Move left between buffers                              |
| < Ctl-w> l | Move right between buffers                             |
| < Ctl-w> w | Cycle through buffers                                  |


### Find

| Keybind | Action      |
| ------- | ----------- |
| f       | Find a file |

### Grep

| Keybind | Action                              |
| ------- | ----------------------------------- |
| g       | Find a file based on grep'd content |

### Function folding

| Keybind | Action                                        |
| ------- | --------------------------------------------- |
| za      | Toggle the fold under the cursor (open/close) |
| zR      | Open all folds in the file                    |
| zM      | Close all folds in the file                   |
| zj / zk | Jump to the next / previous fold              |


### Markdown display

Neovim ships with built-in Markdown Tree-sitter parsers (markdown and markdown_inline). You can hide raw syntax characters (**, `, [text](url)) while keeping the line under your cursor editable by adding an lua/markdown.lua file to your configuration directory

| Keybind | Action                            |
| ------- | --------------------------------- |
| m       | Toggle the markdown display       |
| ta      | Align Markdown Table under cursor |


### Diagnostics

| Keybind | Action             |
| ------- | ------------------ |
| d       | Toggle diagnostics |

### Bullet and task lists

- item one
- item two
- [x] Checkbox one
- [ ] Checkbox two

