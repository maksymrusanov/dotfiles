# Neovim Hotkeys Cheatsheet

Leader = `Space`. Modes: **n** normal, **i** insert, **v** visual, **t** terminal.

## Files and search

| Keys | Mode | Action |
|---|---|---|
| `<leader><leader>` | n | Find files (fff) |
| `<leader>ff` | n | Find files in `~` (fff) |
| `<C-p>` | n | Live grep (fff) |
| `<leader>fb` | n | Buffers (fzf-lua) |
| `<leader>fh` | n | Help tags (fzf-lua) |
| `<leader>fs` | n | Document symbols (LSP) |
| `<C-t>` | n | Toggle Neo-tree in the cwd (opens on the right) |
| `Esc` | fzf window | Hide fzf-lua |

## Editing

| Keys | Mode | Action |
|---|---|---|
| `<C-s>` | n/v/i | Save file (formats on save via conform) |
| `<leader>fm` | n | Format buffer (LSP) |
| `<leader>cf` | n | Clean + format (removes blank lines in C/C++/Python; Python via `ruff format`) |
| `<leader>cw` | n | Remove all empty lines |
| `=ap` | n | Format paragraph, keep cursor |
| `<leader>s` | n | Replace word under cursor in whole file |
| `<leader>a` | n | Select entire buffer |
| `<leader>d` | n/v | Delete without yanking |
| `Y` | n | Copy line to system clipboard |
| `Y` | v | Copy selection to system clipboard |
| `<leader>ut` | n | Toggle Undotree |
| `<C-Down>` / `<C-Up>` | n/i/x | Add cursor below / above (multiple-cursors) |

## Surround (nvim-surround)

| Keys | Action |
|---|---|
| `ys{motion}{char}` | Add surround, e.g. `ysiw"` |
| `yss{char}` | Surround the whole line |
| `ds{char}` | Delete surround, e.g. `ds"` |
| `cs{old}{new}` | Change surround, e.g. `cs"'` |
| `S{char}` (visual) | Surround selection |

## Navigation

| Keys | Mode | Action |
|---|---|---|
| `<C-h/j/k/l>` | n | Move to left/down/up/right window |
| `<C-d>` / `<C-u>` | n | Half page down / up (centered) |
| `n` / `N` | n | Next / previous match (centered) |
| `gg` / `G` | n | Top / bottom of file (centered) |
| Arrow keys | n | Disabled |
| `Q` | n | Disabled (no Ex mode) |

## LSP

| Keys | Mode | Action |
|---|---|---|
| `gd` | n | Go to definition |
| `gr` | n | References |
| `K` | n | Hover docs |
| `<C-k>` | i | Signature help |
| `<leader>rn` | n | Rename symbol |
| `<leader>ca` | n | Code action |
| `<leader>e` | n | Show diagnostic in float |
| `[d` / `]d` | n | Previous / next diagnostic |
| `<leader>xx` | n | Toggle Trouble diagnostics list |

## Completion (blink.cmp, `enter` preset)

| Keys | Action |
|---|---|
| `Enter` | Accept selected item |
| `<C-Space>` | Open menu / toggle docs |
| `<C-e>` | Close menu |
| `<C-n>` / `<C-p>` or `Up` / `Down` | Next / previous item |
| `<C-b>` / `<C-f>` | Scroll docs up / down |
| `Tab` / `<S-Tab>` | Jump forward / back in a snippet |
| `<C-k>` | Toggle signature help |

## Terminal (toggleterm)

| Keys | Mode | Action |
|---|---|---|
| `<C-q>` | n | Toggle floating terminal |
| `Esc` | t | Leave terminal mode (then `<C-q>` to hide) |

## Neo-tree (inside the tree)

| Keys | Action |
|---|---|
| `Enter` | Open file / expand folder |
| `<BS>` | Collapse folder (custom) |
| `a` / `A` | New file / new folder |
| `d` / `r` | Delete / rename |
| `c` / `m` | Copy / move |
| `y` / `x` / `p` | Copy / cut / paste |
| `H` | Toggle hidden files |
| `.` | Set folder as root |
| `s` / `S` / `t` | Open in vsplit / split / tab |
| `P` | Toggle preview |
| `?` | Show all mappings |
| `q` | Close |
