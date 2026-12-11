# dotfiles

## 1. Purpose and scope

This repository holds personal macOS dotfiles. Each configuration file lives
in the repository and is symlinked into place, so edits are version-controlled
and shared across machines. This document lists the tracked files, the
installation steps for the shell, terminal, Vim and Neovim configurations, the
external requirements, and operational notes.

Configuration paths use `$HOME` or relative imports rather than a hardcoded
home directory, so no file embeds the username.

## 2. Tracked files

| Repo file | Symlinked to | Purpose |
|-----------|--------------|---------|
| `zshrc` | `~/.zshrc` | Zsh + oh-my-zsh, version managers, consolidated `PATH`, `EDITOR`/`VISUAL` set to `nvim` |
| `vimrc` | `~/.vimrc` | Shared Vim and Neovim configuration (vim-plug plugin list, mappings) |
| `nvim/init.vim` | `~/.config/nvim/init.vim` | Neovim entry point: adds `~/.vim` to `runtimepath`, sets the Python 3 provider, sources `~/.vimrc` |
| `bash_profile` | `~/.bash_profile` | Bash login shell |
| `gemrc` | `~/.gemrc` | RubyGems defaults |
| `railsrc` | `~/.railsrc` | Rails `new` defaults |
| `starship.toml` | `~/.config/starship.toml` | Starship prompt (two-line, language versions, git, clock) |
| `alacritty/alacritty.toml` | `~/.config/alacritty/alacritty.toml` | Alacritty terminal (font, Shift+Enter binding, imports theme) |
| `alacritty/tokyo-night.toml` | `~/.config/alacritty/alacritty.toml` import | Tokyo Night color scheme |

The `vim/` directory (symlinked to `~/.vim`) holds runtime data such as
`plugged/`, `sessions/` and `view/`. It is listed in `.gitignore`; vim-plug
manages the plugins inside it.

## 3. Installation

### 3.1 Symlinks

```sh
git clone git@github.com:crazylion/my-dot-file.git ~/project/my-dot-file
cd ~/project/my-dot-file

ln -sf "$PWD/zshrc"        ~/.zshrc
ln -sf "$PWD/vimrc"        ~/.vimrc
ln -sf "$PWD/bash_profile" ~/.bash_profile
ln -sf "$PWD/gemrc"        ~/.gemrc
ln -sf "$PWD/railsrc"      ~/.railsrc

mkdir -p ~/.config ~/.config/alacritty ~/.config/nvim
ln -sf "$PWD/starship.toml"             ~/.config/starship.toml
ln -sf "$PWD/alacritty/alacritty.toml"  ~/.config/alacritty/alacritty.toml
ln -sf "$PWD/alacritty/tokyo-night.toml" ~/.config/alacritty/tokyo-night.toml
ln -sf "$PWD/nvim/init.vim"             ~/.config/nvim/init.vim

mkdir -p vim
ln -sfn "$PWD/vim" ~/.vim
```

### 3.2 Neovim

```sh
# Neovim, and the tree-sitter CLI that nvim-treesitter (main branch) uses to compile parsers
brew install neovim tree-sitter-cli

# Python 3 provider for coc-snippets (UltiSnips format); nvim/init.vim uses this venv when it exists
uv venv ~/.local/share/nvim/venv
uv pip install --python ~/.local/share/nvim/venv/bin/python pynvim

# vim-plug, then the plugins listed in vimrc
curl -fLo ~/.vim/autoload/plug.vim --create-dirs \
  https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
nvim --headless -c 'PlugInstall --sync' -c 'qa!'
```

The first Neovim start compiles the `html`, `latex` and `yaml` tree-sitter
parsers in the background. The `markdown` and `markdown_inline` parsers ship
with Neovim. `:checkhealth markview` reports the parser status.

coc extensions are updated with `:CocUpdateSync`. coc-json 1.2.6 and earlier
read `coc.nvim/data/schema.json`, which current coc.nvim releases no longer
ship, and fail with `ENOENT`.

## 4. Requirements

| Item | Role | Installation |
|------|------|--------------|
| Zsh + [oh-my-zsh](https://ohmyz.sh/) | Base shell framework | See the oh-my-zsh site |
| [Starship](https://starship.rs/) | Prompt | `brew install starship` |
| Nerd Font (MesloLGS Nerd Font) | Icons in the Starship prompt and markview | `brew install --cask font-meslo-lg-nerd-font`; the terminal font is set to **MesloLGS Nerd Font** (Alacritty is already configured) |
| Neovim 0.12 or later | Editor; the `foldinner` fill character in `vimrc` requires 0.12 | `brew install neovim` |
| tree-sitter CLI | Compiles nvim-treesitter parsers | `brew install tree-sitter-cli` |
| uv | Creates the pynvim venv | See the uv documentation |
| `nvm` | Node version manager, loaded at shell startup | Optional |
| `rvm`, `sdkman` | Version managers, lazy-loaded on first call | Optional |
| `puro` | Flutter version manager, added to `PATH` | Optional |

## 5. Editor configuration

### 5.1 Vim and Neovim sharing

Neovim reads the same `vimrc` through `nvim/init.vim` and uses the same plugin
directory (`~/.vim/plugged`). Neovim-only plugins are declared with
`has('nvim') ? {...} : {'on': []}`, so Vim registers them without loading them
and `:PlugClean` in Vim does not delete them. `vim-markdown` is loaded in Vim
only; Neovim uses markview instead.

### 5.2 Neovim-only plugins

| Plugin | Branch | Function |
|--------|--------|----------|
| `OXY2DEV/markview.nvim` | `main` (the `master` branch contains only the wiki) | Renders Markdown in Normal mode |
| `nvim-treesitter/nvim-treesitter` | `main` | Installs the `html`, `latex` and `yaml` parsers used by markview |
| `kevinhwang91/nvim-ufo` + `kevinhwang91/promise-async` | default | Folding: coc LSP folding ranges with indent fallback; tree-sitter for Markdown |

### 5.3 Mappings

The leader key is `,`.

| Mapping | Mode | Scope | Action |
|---------|------|-------|--------|
| `,tf` / `:TableFormat` | Normal | Vim, Neovim | Aligns the Markdown table under the cursor with tabular (display-width aware) |
| `,w` | Normal | Vim, Neovim | Toggles `wrap` for the current window |
| `<space>` | Normal | Vim, Neovim | Toggles the fold under the cursor (`za`) |
| `zR` / `zM` | Normal | Neovim | Opens / closes all folds through nvim-ufo |
| `zK` | Normal | Neovim | Previews the folded lines under the cursor |

markview does not draw a table when `wrap` is on and the table width reaches
90% of the window width. `,w` turns `wrap` off so that the table is rendered
and scrolled horizontally.

## 6. Notes

- Machine-local secrets (for example SSH host, port and user aliases) live in
  `~/.zsh_private`, which is not tracked. `zshrc` sources it when present.
- `rvm` and `sdkman` are lazy-loaded: shell functions source the real init
  script on the first call, which keeps shell startup fast. `nvm` is loaded at
  startup, because the lazy-load wrappers recursed infinitely in
  non-interactive shells.
- `alacritty migrate` is not to be run: it rewrites the configuration in place
  and replaces the symlink with a regular file.
