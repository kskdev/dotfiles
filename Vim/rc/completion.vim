" asyncomplete.vim 補完設定 (Pure Vim script)

" 基本設定
let g:asyncomplete_auto_popup = 1
let g:asyncomplete_auto_completeopt = 1
let g:asyncomplete_min_chars = 0
let g:asyncomplete_popup_delay = 80
let g:asyncomplete_matchfuzzy = exists('*matchfuzzypos')

" 補完ソース登録 (多重登録を防止)
let s:sources_registered = 0

function! s:register_sources() abort
    if s:sources_registered
        return
    endif
    let s:sources_registered = 1

    " ファイルパス補完
    call asyncomplete#register_source(asyncomplete#sources#file#get_source_options({
        \ 'name': 'file',
        \ 'allowlist': ['*'],
        \ 'priority': 10,
        \ 'min_chars': 0,
        \ 'completor': function('asyncomplete#sources#file#completor'),
        \ }))

    " バッファ内単語補完
    call asyncomplete#register_source(asyncomplete#sources#buffer#get_source_options({
        \ 'name': 'buffer',
        \ 'allowlist': ['*'],
        \ 'priority': 5,
        \ 'min_chars': 2,
        \ 'completor': function('asyncomplete#sources#buffer#completor'),
        \ 'config': {
        \   'max_buffer_size': 1000000,
        \ },
        \ }))

    " Vim script 補完 (vim / toml)
    call asyncomplete#register_source(asyncomplete#sources#necovim#get_source_options({
        \ 'name': 'necovim',
        \ 'allowlist': ['vim', 'toml'],
        \ 'priority': 10,
        \ 'min_chars': 1,
        \ 'completor': function('asyncomplete#sources#necovim#completor'),
        \ }))

    " スニペット補完 (neosnippet)
    if exists('*asyncomplete#sources#neosnippet#get_source_options')
        call asyncomplete#register_source(asyncomplete#sources#neosnippet#get_source_options({
            \ 'name': 'neosnippet',
            \ 'allowlist': ['*'],
            \ 'priority': 9,
            \ 'min_chars': 1,
            \ 'completor': function('asyncomplete#sources#neosnippet#completor'),
            \ }))
    endif
endfunction

augroup asyncomplete_user_setup
    autocmd!
    autocmd User asyncomplete_setup call s:register_sources()
augroup END

" dein.vim による遅延読み込み時は BufEnter / BufWinEnter / InsertEnter 通過済みのため即時有効化・登録
if !exists('b:asyncomplete_enable')
    call asyncomplete#enable_for_buffer()
endif
call s:register_sources()
if exists('#asyncomplete_source_event_buffer#BufWinEnter')
    doautocmd <nomodeline> asyncomplete_source_event_buffer BufWinEnter
endif
if exists('#asyncomplete#InsertEnter')
    doautocmd <nomodeline> asyncomplete InsertEnter
endif

" 補完ポップアップのキーマップ (Insert モード)
imap <C-Space> <Plug>(asyncomplete_force_refresh)
imap <C-@>     <Plug>(asyncomplete_force_refresh)
inoremap <expr> <Tab>   pumvisible() ? "\<C-n>" : "\<Tab>"
inoremap <expr> <S-Tab> pumvisible() ? "\<C-p>" : ""
inoremap <expr> <CR>    pumvisible() && exists('*complete_info') && complete_info(['selected']).selected != -1 ? asyncomplete#close_popup() : "\<CR>"
