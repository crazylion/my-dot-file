set nocompatible              " be iMproved, required
set encoding=utf8
set background=dark
call plug#begin('~/.vim/plugged')
Plug 'rking/ag.vim'
Plug 'mattn/emmet-vim'
Plug 'majutsushi/tagbar'
Plug 'scrooloose/nerdtree'
Plug 'tpope/vim-surround'
Plug 'vim-airline/vim-airline'
Plug 'vim-airline/vim-airline-themes'
Plug 'wakatime/vim-wakatime'
Plug 'mg979/vim-visual-multi', {'branch': 'master'}
Plug 'airblade/vim-gitgutter'
Plug 'tpope/vim-rails'
Plug 'tpope/vim-bundler'
Plug 'neoclide/coc.nvim', {'branch': 'release'}
" Or build from source code
" Install yarn from https://yarnpkg.com
" Plug 'neoclide/coc.nvim', {'do': 'yarn install --frozen-lockfile'}
"Plugin 'Valloric/YouCompleteMe'
"Plugin 'splattael/rufo-vim'
Plug 'posva/vim-vue'
Plug 'godlygeek/tabular'
" vim-markdown: Vim 限定; Neovim 改由 markview 處理, 避免 conceal/摺疊互相干擾
Plug 'plasticboy/vim-markdown', has('nvim') ? {'on': []} : {}
Plug 'luochen1990/rainbow'
" snippet 來源 (snipmate/UltiSnips 格式), 由 coc-snippets 讀取展開
Plug 'honza/vim-snippets'
Plug 'dart-lang/dart-vim-plugin'
Plug 'thosakwe/vim-flutter'
" Plug 'ibhagwan/fzf-lua', {'branch': 'main'}
Plug 'junegunn/fzf', { 'dir': '~/.fzf', 'do': './install --all' }  " fzf binary + base vim plugin
Plug 'junegunn/fzf.vim'        " provides :Files, :GFiles, :Rg, etc.
" nvim-treesitter (main 分支): 提供 markview 用的 html/latex/yaml parser (Neovim 限定; 需 brew install tree-sitter-cli)
Plug 'nvim-treesitter/nvim-treesitter', has('nvim') ? {'branch': 'main', 'do': ':TSUpdate'} : {'branch': 'main', 'on': []}
" markview: Markdown 在編輯器內直接渲染 (Neovim 限定; Vim 下只登記不載入, 避免 PlugClean 刪掉)
" 須指定 main: 該 repo 的 master 分支只放 wiki 文件
Plug 'OXY2DEV/markview.nvim', has('nvim') ? {'branch': 'main'} : {'branch': 'main', 'on': []}
" nvim-ufo: 現代化摺疊 (treesitter 為主, indent 為備援) + 摺疊預覽 (Neovim 限定)
Plug 'kevinhwang91/promise-async', has('nvim') ? {} : {'on': []}
Plug 'kevinhwang91/nvim-ufo', has('nvim') ? {} : {'on': []}
call plug#end()

filetype plugin on           " enable filetype detection and plugins

let mapleader=","       " leader is comma
" ref: http://dougblack.io/words/a-good-vimrc.html
syntax enable   
set tabstop=2       " number of visual spaces per TAB
set softtabstop=2   " number of spaces in tab when editing
set expandtab       " tabs are spaces
set number              " show line numbers
set ai
set cursorline          " highlight current line
set wildmenu            " visual autocomplete for command menu
set lazyredraw          " redraw only when we need to.
set showmatch           " highlight matching [{()}]
set incsearch           " search as characters are entered
set hlsearch            " highlight matches
nnoremap <leader><space> :nohlsearch<CR>
set foldenable          " enable folding
set foldlevelstart=10   " open most folds by default
set foldnestmax=10      " 10 nested fold max
nnoremap <space> za
set foldmethod=indent   " fold based on indent level

nnoremap j gj
nnoremap k gk
" move to beginning/end of line
nnoremap B ^
nnoremap E $

" $/^ doesn't do anything
nnoremap $ <nop>
nnoremap ^ <nop>
nnoremap gV `[v`]

inoremap jj <esc>
" NERDTree 檔案樹: F5 單鍵開關
nnoremap <silent><F5> :NERDTreeToggle<CR>
" Tagbar 標籤側邊欄 (需 ctags): F8 單鍵開關
nnoremap <silent><F8> :TagbarToggle<CR>


set backup
set backupdir=~/.vim-tmp,~/.tmp,~/tmp,/var/tmp,/tmp
set backupskip=/tmp/*,/private/tmp/*
set directory=~/.vim-tmp,~/.tmp,~/tmp,/var/tmp,/tmp
set writebackup

set laststatus=2

" fzf 模糊查找檔案: git repo 內用 :GFiles, 否則 :Files
" 熱鍵: ,p  (leader 是逗號)
" 注意: Ctrl-P 被 iShot 的全域熱鍵吃掉了(Pin 貼圖功能), 按鍵根本到不了終端機,
"       所以平常請用 ,p。Ctrl-P 映射保留著, 哪天 iShot 改了快捷鍵它就會生效。
nnoremap <expr> <c-p>      (len(system('git rev-parse')) ? ':Files' : ':GFiles')."\<cr>"
nnoremap <expr> <leader>p  (len(system('git rev-parse')) ? ':Files' : ':GFiles')."\<cr>"

" coc-snippets + 補全選單的 Tab 行為:
"   可展開 snippet -> 直接展開或跳下一欄 (優先, 例如打 def 後按 Tab)
"   補全選單開著   -> 選下一個候選
"   其他           -> 一般 Tab
inoremap <silent><expr> <TAB>
      \ coc#expandableOrJumpable() ? "\<C-r>=coc#rpc#request('doKeymap', ['snippets-expand-jump',''])\<CR>" :
      \ coc#pum#visible() ? coc#pum#next(1) :
      \ CheckBackspace() ? "\<TAB>" :
      \ coc#refresh()
inoremap <expr><S-TAB> coc#pum#visible() ? coc#pum#prev(1) : "\<C-h>"
" Enter 確認補全選單目前的選項 (snippet 項目確認後直接展開)
inoremap <silent><expr> <CR> coc#pum#visible() ? coc#pum#confirm() : "\<C-g>u\<CR>\<C-r>=coc#on_enter()\<CR>"
function! CheckBackspace() abort
  let col = col('.') - 1
  return !col || getline('.')[col - 1]  =~# '\s'
endfunction
" snippet 欄位間移動
let g:coc_snippet_next = '<tab>'
let g:coc_snippet_prev = '<s-tab>'

" rainbow: 彩色括號配對 (luochen1990/rainbow), 需設此旗標才會啟用
let g:rainbow_active = 1

" Markdown 表格對齊: 游標放在表格任一行, :TableFormat 或 ,tf
" 以 tabular 依 | 對齊 (strdisplaywidth 計寬, 中文不會歪), 分隔列補滿 - 並保留 : 對齊標記
function! s:MdTableDash(cell) abort
  let l:w = strdisplaywidth(a:cell)
  let l:left  = a:cell =~ '^\s*:' ? ':' : '-'
  let l:right = a:cell =~ ':\s*$' ? ':' : '-'
  return ' ' . l:left . repeat('-', l:w - 4) . l:right . ' '
endfunction
function! s:MdTableFormat() abort
  if getline('.') !~ '^\s*|'
    echo 'TableFormat: 游標不在表格內'
    return
  endif
  let l:s = line('.')
  while l:s > 1 && getline(l:s - 1) =~ '^\s*|' | let l:s -= 1 | endwhile
  let l:e = line('.')
  while l:e < line('$') && getline(l:e + 1) =~ '^\s*|' | let l:e += 1 | endwhile
  let l:view = winsaveview()
  execute l:s . ',' . l:e . 'Tabularize /|'
  execute 'silent ' . l:s . ',' . l:e . 's/^\s\+//e'
  for l:n in range(l:s, l:e)
    let l:t = getline(l:n)
    if l:t =~ '^|\(\s*:\=-\+:\=\s*|\)\+\s*$'
      call setline(l:n, substitute(l:t, '|\zs\([^|]*\)\ze|', '\=s:MdTableDash(submatch(1))', 'g'))
    endif
  endfor
  call winrestview(l:view)
endfunction
command! TableFormat call s:MdTableFormat()
nnoremap <silent> <leader>tf :TableFormat<CR>
" 切換自動換行: markview 在 wrap 開啟且表格寬度超過視窗 90% 時不畫表格, 關掉 wrap 即可渲染 (左右捲動看)
nnoremap <silent> <leader>w :setlocal wrap!<CR>

" nvim-ufo: 摺疊來源預設 coc LSP (folding range), 取不到時退回 indent; markdown 改用 treesitter
" ufo 需 foldlevel 很大 (預設全展開), 並以 ufo 版本取代 zR/zM; <space> 仍是 za 開關單一摺疊
if has('nvim')
  set foldcolumn=1 foldlevel=99 foldlevelstart=99 foldenable
  " 摺疊欄: 以符號取代巢狀層級數字 (foldinner 需 Neovim 0.12+)
  set fillchars+=foldinner:\ ,foldsep:\ ,foldopen:▾,foldclose:▸
lua << EOF
local ok, ufo = pcall(require, 'ufo')
if ok then
  ufo.setup({
    provider_selector = function(_, filetype, _)
      if filetype == 'markdown' then return { 'treesitter', 'indent' } end
      return { 'lsp', 'indent' }
    end,
  })
  vim.keymap.set('n', 'zR', ufo.openAllFolds, { desc = 'ufo: open all folds' })
  vim.keymap.set('n', 'zM', ufo.closeAllFolds, { desc = 'ufo: close all folds' })
  vim.keymap.set('n', 'zK', ufo.peekFoldedLinesUnderCursor, { desc = 'ufo: peek fold' })
end
EOF
endif

" markview 額外用到的 treesitter parser (markdown/markdown_inline 為 Neovim 內建)
" 已安裝的會略過, 新機器第一次開 nvim 時於背景編譯
if has('nvim')
  lua pcall(function() require('nvim-treesitter').install({ 'html', 'latex', 'yaml' }) end)
endif


" allows cursor change in tmux mode (Vim only; Neovim handles cursor shape via 'guicursor')
if !has('nvim')
  if exists('$TMUX')
          let &t_SI = "\<Esc>Ptmux;\<Esc>\<Esc>]50;CursorShape=1\x7\<Esc>\\"
          let &t_EI = "\<Esc>Ptmux;\<Esc>\<Esc>]50;CursorShape=0\x7\<Esc>\\"
  else
          let &t_SI = "\<Esc>]50;CursorShape=1\x7"
          let &t_EI = "\<Esc>]50;CursorShape=0\x7"
  endif
endif
  
au BufNewFile,BufRead *.ejs set filetype=html

autocmd FileType vue syntax sync fromstart
