# vim9-resizer

Interactively resize Vim windows using `h`, `j`, `k`, and `l`. Direction behavior adapts to the current window's position and neighboring windows.

## Requirements

- Vim 9.0 or later with Vim9 script support.

## Quick Start

1. Run `:Resizer` to enter interactive resize mode.
2. Adjust windows with the resize keys below.
3. Press `<CR>` to keep the new sizes, or `q` / `<Esc>` to cancel and restore original sizes.

## Keys

| Key          | Action                                                          |
| ------------ | --------------------------------------------------------------- |
| `h`          | Resize current window width (grow or shrink depends on layout)  |
| `l`          | Resize current window width in the opposite direction to `h`    |
| `j`          | Resize current window height (grow or shrink depends on layout) |
| `k`          | Resize current window height in the opposite direction to `j`   |
| `=`          | Equalize window sizes (stays in resize mode)                    |
| `<CR>`       | Exit resize mode and keep current window sizes                  |
| `q`, `<Esc>` | Exit resize mode and restore saved window sizes                 |

## Configuration

Set the step increment (positive number; default is `3`) before starting resize mode:

```vim
let g:vim9_resizer_step = 5
```

Unset or invalid values fall back to `3`.

## Commands and Mappings

- `:Resizer` — Enter interactive resize mode.
- `<Plug>(Resizer)` — Mapping target for starting resize mode (no default keybinding is set). Example mapping in your `vimrc`:

```vim
nnoremap <silent> <Leader>r :Resizer<cr>
nnoremap <silent> <Leader>r <Plug>(Resizer)
```
