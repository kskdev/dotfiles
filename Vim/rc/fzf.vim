" fzf.vim 設定

" キーマップ
nnoremap <Leader>a :Rg<CR>
nnoremap <Leader>s :BLines<CR>
nnoremap <Leader>d :Buffers<CR>
nnoremap <Leader>f :Files<CR>
nnoremap <Leader>w :Marks<CR>
nnoremap <Leader>q :History<CR>
imap <C-f> <plug>(fzf-complete-path)

" ウィンドウ設定
augroup fzf
    autocmd!
    au FileType fzf tnoremap <buffer> <Leader><Leader> <ESC>
augroup END

let g:fzf_buffers_jump = 1
let g:fzf_layout = {'down': '~40%'}

" カラースキーム連動設定 (現在の Vim カラースキームから配色を取得)
let g:fzf_colors = {
\ 'fg':      ['fg', 'Normal'],
\ 'bg':      ['bg', 'Normal'],
\ 'gutter':  ['bg', 'Normal'],
\ 'hl':      ['fg', 'Type', 'Search'],
\ 'fg+':     ['fg', 'CursorLine', 'CursorColumn', 'Normal'],
\ 'bg+':     ['bg', 'CursorLine', 'CursorColumn', 'Visual'],
\ 'hl+':     ['fg', 'Statement', 'Special'],
\ 'info':    ['fg', 'PreProc'],
\ 'border':  ['fg', 'VertSplit', 'NonText', 'Ignore'],
\ 'prompt':  ['fg', 'Identifier', 'Conditional'],
\ 'pointer': ['fg', 'Exception', 'Statement'],
\ 'marker':  ['fg', 'Constant', 'Keyword'],
\ 'spinner': ['fg', 'Function', 'Label'],
\ 'header':  ['fg', 'Comment'],
\ }

" ファイル展開方法
let g:fzf_action = {
\ 'ctrl-t': 'tab split',
\ 'ctrl-s': 'split',
\ 'ctrl-v': 'vsplit',
\ }
