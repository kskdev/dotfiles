" Vim base options - 基本設定
" エンコーディング，表示，インデント等の基本設定

" macOS Homebrew環境でfzf/ripgrepを利用可能にするためのPATH設定
" 未使用・重複する組み込みプラグインを無効化 (起動高速化・二重計算防止)
let g:loaded_netrw = 1
let g:loaded_netrwPlugin = 1
let g:loaded_matchparen = 1
let g:loaded_2html_plugin = 1
let g:loaded_getscriptPlugin = 1
let g:loaded_vimballPlugin = 1
let g:loaded_tutor_mode_plugin = 1

if has('mac')
    if isdirectory('/opt/homebrew/bin')
        let $PATH = '/opt/homebrew/bin:' . $PATH
    endif
    if isdirectory('/usr/local/bin')
        let $PATH = '/usr/local/bin:' . $PATH
    endif
endif

" vim起動時にReplace Modeで起動されてしまう現象の対策
set t_u7=
set t_RV=

" 基本設定
set backspace=start,eol,indent
set encoding=utf-8
set fileencodings=utf-8,iso-2022-jp,cp932,sjis,euc-jp
set fileformats=unix,dos,mac
set noswapfile
set nobackup
set noundofile

" 表示設定
highlight Normal ctermbg=none
set ambiwidth=double
let g:tex_conceal = ''

" カーソル位置復元
if has("autocmd")
    au BufReadPost * if line("'\"") > 1 && line("'\"") <= line("$") | exe "normal! g'\"" | endif
endif

" 表示UI
set number
set ruler
set cursorline
" 括弧ハイライトは vim-matchup に統一 (入力時の 100ms ブロックを回避)
set noshowmatch
set showcmd
set noshowmode
set cmdheight=1
set scrolloff=3
set laststatus=2
set notitle
set signcolumn=yes
" 描画パフォーマンス設定（長い行のシンタックス負荷軽減）
set synmaxcol=300
set redrawtime=1500

" 巨大ファイル (2MB 超) は描画・補完・差分処理を自動で軽量化
let s:large_file_size = 2 * 1024 * 1024
function! s:large_file_read_pre(file) abort
    if getfsize(a:file) > s:large_file_size
        let b:large_file = 1
        let b:asyncomplete_enable = 0
        let b:gitgutter_enabled = 0
        let b:matchup_matchparen_enabled = 0
        setlocal noswapfile noundofile foldmethod=manual
    endif
endfunction
function! s:large_file_read_post() abort
    if get(b:, 'large_file', 0)
        setlocal syntax=off
        if exists(':GitGutterBufferDisable')
            silent! GitGutterBufferDisable
        endif
    endif
endfunction
augroup large_file_performance
    autocmd!
    autocmd BufReadPre * call s:large_file_read_pre(expand('<afile>'))
    autocmd BufReadPost * call s:large_file_read_post()
augroup END

" 検索設定
set hlsearch
set ignorecase
set incsearch
" 検索マッチ数をコマンドライン右端に表示
set shortmess-=S
nnoremap <silent><ESC> :nohlsearch<CR>

" インデント設定
set tabstop=4
set shiftwidth=4
set softtabstop=4
set expandtab
set autoindent
set smartindent

" 言語別インデント
augroup fileTypeIndent
    autocmd!
    au FileType python,javascript,typescript,javascriptreact,typescriptreact setlocal tabstop=4 softtabstop=4 shiftwidth=4
    au FileType sh,zsh,bash,vim,tex,xml,json,yaml setlocal tabstop=2 softtabstop=2 shiftwidth=2
    au FileType html setlocal tabstop=1 softtabstop=1 shiftwidth=1
augroup END

" 補完設定 (コマンドライン補完 / Insert 補完: 初回表示時は候補未選択)
set wildmenu
set wildignorecase
if exists('+wildoptions')
    set wildoptions=pum
    silent! set wildoptions+=fuzzy
endif
set wildmode=longest:full,full
silent! set wildmode=noselect:full,full
set completeopt=menuone
silent! set completeopt+=noinsert,noselect
set pumheight=15

" キーマップ基本
let mapleader = "\<Space>"
inoremap <expr> <C-x><C-f> &completeopt =~# 'noselect' ? "\<C-x>\<C-f>" : "\<C-x>\<C-f>\<C-p>"
inoremap <C-l> <Right>
set timeoutlen=500
set ttimeoutlen=10
set whichwrap=b,s,<,>,[,],h,l
