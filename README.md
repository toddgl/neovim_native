# neovim_native

This is an implementation of neovim version 12.6+ that doesn't use plugins 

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

