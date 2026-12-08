# Personal Vim Configs

A repo to keep my Vim configs and plugins.

## Install

```
cd ~
git clone git@github.com:PLWagner/vim-config.git .vim
cd .vim
./install.sh
```

`install.sh` is idempotent: it can be re-run safely at any time (e.g. after
`git pull`) to pick up new plugins/themes, repair a broken `~/.vimrc`
symlink, or re-initialize submodules. It backs up any pre-existing,
non-symlinked `~/.vimrc` (or `~/.vim`) before replacing it, and never
fails just because it has already been run before.

To pull the latest version of every plugin:

```
./install.sh --update
git diff --submodule   # review, then commit the bumped plugins
```

Optional external tools: `fzf` (fuzzy finder), `ripgrep` (for `:Rg`), and
any linters/fixers ALE should use (e.g. `shellcheck`, `shfmt`, `terraform`).

## Plugins

Managed as git submodules with Vim's native packages (`pack/*/start`).

| Plugin | Purpose |
| --- | --- |
| [ale](https://github.com/dense-analysis/ale) | Async linting and fixing (`:ALEFix`) |
| [copilot.vim](https://github.com/github/copilot.vim) | GitHub Copilot suggestions |
| [fzf](https://github.com/junegunn/fzf) + [fzf.vim](https://github.com/junegunn/fzf.vim) | Fuzzy find files, buffers, grep |
| [lightline](https://github.com/itchyny/lightline.vim) | Status line |
| [nerdcommenter](https://github.com/preservim/nerdcommenter) | Comment toggling (`,c<space>`) |
| [nerdtree](https://github.com/preservim/nerdtree) | File explorer |
| [vim-dirdiff](https://github.com/will133/vim-dirdiff) | Diff whole directories (`:DirDiff`) |
| [vim-fugitive](https://github.com/tpope/vim-fugitive) | Git inside Vim (`:Git`) |
| [vim-gitgutter](https://github.com/airblade/vim-gitgutter) | Git change signs in the gutter |
| [vim-indent-guides](https://github.com/preservim/vim-indent-guides) | Indentation guides |
| [vim-terraform](https://github.com/hashivim/vim-terraform) | Terraform syntax and `:TerraformFmt` |
| [gruvbox](https://github.com/morhetz/gruvbox) | Colorscheme |

## Key mappings

Leader is `,`.

| Keys | Action |
| --- | --- |
| `F2` | Toggle NERDTree |
| `Tab` / `Shift-Tab` | Next / previous buffer |
| `Ctrl-L` / `Ctrl-H` | Next / previous tab |
| `,d` | Close buffer, keep the window |
| `,D` | Close all buffers |
| `,f` | Find files (fzf) |
| `,b` | Switch buffer (fzf) |
| `,g` | Grep with ripgrep (fzf) |
