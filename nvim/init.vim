" Neovim reuses the shared Vim config and plugin directory.
set runtimepath^=~/.vim runtimepath+=~/.vim/after
let &packpath = &runtimepath

" Python 3 provider (coc-snippets UltiSnips 需要): 獨立 venv, 內含 pynvim
"   建立: uv venv ~/.local/share/nvim/venv && uv pip install --python ~/.local/share/nvim/venv/bin/python pynvim
let s:py = expand('~/.local/share/nvim/venv/bin/python')
if executable(s:py)
  let g:python3_host_prog = s:py
endif

source ~/.vimrc
