# Neovim Keymap Cheat Sheet

Leader key is `<Space>`.

## Looking Up Keymaps Anytime

- **Press `<Space>` and pause (300ms)** to open the `which-key` popup (also works after `[`, `]`, and `g`).
- **`<leader>?`** — show buffer-local keymaps via `which-key` (e.g., Gitsigns in git repos, JDTLS in Java files).
- **`<leader>fk`** — fuzzy-search all keymaps by key or description with `snacks.picker`.

---

## File Explorer (`snacks.explorer`)

| Key | Action |
| --- | --- |
| `<C-n>` | Toggle explorer |
| `<leader>e` | Focus explorer (or open if closed) |

**Inside the explorer:**

| Key | Action |
| --- | --- |
| `<CR>` / `l` | Open file or expand directory |
| `h` | Collapse directory |
| `a` | Create file or folder (end with `/` for folder) |
| `d` | Delete (moves to system trash) |
| `r` | Rename (LSP-aware) |
| `c` | Copy |
| `m` | Move |
| `H` | Toggle hidden files (dotfiles) |
| `I` | Toggle gitignored files |
| `/` | Filter items |
| `<leader>/` | Grep inside current directory |
| `P` | Toggle preview pane |
| `q` / `<Esc>` | Close explorer |

---

## Fuzzy Picker (`snacks.picker`)

| Key | Action |
| --- | --- |
| `<leader><space>` | Smart find files |
| `<leader>ff` | Find files |
| `<leader>fg` | Live grep |
| `<leader>fb` | Buffers |
| `<leader>fr` | Recent files |
| `<leader>fs` | LSP symbols |
| `<leader>fd` | Diagnostics |
| `<leader>fh` | Help pages |
| `<leader>fk` | Keymaps |

**Inside the picker:**

| Key | Action |
| --- | --- |
| `<C-j>` / `<C-k>` | Move selection down / up |
| `<CR>` | Open selection |
| `<C-s>` | Open in horizontal split |
| `<C-v>` | Open in vertical split |
| `<C-q>` | Send results to quickfix list |
| `<Esc>` | Close picker |

---

## Utilities & Navigation

| Key | Mode | Action |
| --- | --- | --- |
| `<leader>bd` | `n` | Delete buffer (without breaking splits) |
| `<C-/>` | `n`, `t` | Toggle terminal |
| `<leader>n` | `n` | Notification history |
| `<leader>un` | `n` | Dismiss all notifications |
| `<leader>z` | `n` | Toggle Zen mode |
| `<leader>Z` | `n` | Toggle Zoom (maximize split) |
| `<leader>gB` | `n`, `v` | Open file/line in browser (Git Browse) |
| `]]` / `[[` | `n`, `t` | Jump to next / previous LSP reference |
| `gd` | `n` | LSP goto definition (`<C-o>` to jump back) |
| `gD` | `n` | LSP goto declaration |
| `gy` | `n` | LSP goto type definition |
| `gI` / `gri` | `n` | LSP goto implementation |
| `grr` | `n` | LSP references (picker) |
| `grn` | `n` | LSP rename (built-in) |
| `gra` | `n`, `x` | LSP code action (built-in) |
| `K` | `n` | LSP hover documentation (built-in) |
| `gl` / `gh` | `n` | Go to end / start of line |

---

## Git & Java

| Key | Mode | Action |
| --- | --- | --- |
| `]c` / `[c` | `n` | Next / previous git hunk |
| `<leader>gdo` | `n` | Diffview open |
| `<leader>gdc` | `n` | Diffview close |
| `<leader>gdh` | `n` | Diffview file history (current file) |
| `<leader>ghs` | `n`, `v` | Stage hunk |
| `<leader>ghr` | `n`, `v` | Reset hunk |
| `<leader>ghp` | `n` | Preview hunk inline |
| `<leader>ghP` | `n` | Preview hunk popup |
| `<leader>ghS` | `n` | Stage buffer |
| `<leader>ghR` | `n` | Reset buffer |
| `<leader>ghd` | `n` | Diff with working tree |
| `<leader>ghD` | `n` | Diff with `HEAD` |
| `<leader>ghb` | `n` | Blame line (full) |
| `<leader>gtb` | `n` | Toggle inline line blame |
| `<leader>jo` | `n` | JDTLS: Organize imports (Java files) |
| `<leader>jv` | `n`, `v` | JDTLS: Extract variable (Java files) |
| `<leader>jc` | `n`, `v` | JDTLS: Extract constant (Java files) |
| `<leader>jm` | `v` | JDTLS: Extract method (Java files) |
