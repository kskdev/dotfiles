" ddc.vim 補完設定

" source の登録 (挿入モード用)
call ddc#custom#patch_global('sources', ['vim-lsp', 'file', 'around'])

" sourceに関する設定
call ddc#custom#patch_global('sourceOptions', {
\ '_': {
\   'matchers': ['matcher_fuzzy'],
\   'sorters': ['sorter_fuzzy', 'sorter_rank'],
\   'converters': ['converter_remove_overlap', 'converter_fuzzy'],
\   'ignoreCase': v:true,
\   'minAutoCompleteLength': 2,
\   'timeout': 500,
\ },
\ 'vim-lsp': {
\   'mark': ' LSP',
\   'minAutoCompleteLength': 1,
\   'forceCompletionPattern': '\.|:|->|"\w+/*',
\   'timeout': 1500,
\ },
\ 'file': {
\   'mark': 'FILE',
\   'minAutoCompleteLength': 1,
\   'isVolatile': v:true,
\   'forceCompletionPattern': '\S/\S*',
\   'timeout': 500,
\ },
\ 'around': {
\   'mark': 'ARND',
\   'minAutoCompleteLength': 2,
\ },
\ 'cmdline': {
\   'mark': ' CMD',
\   'minAutoCompleteLength': 1,
\   'timeout': 300,
\ },
\ 'cmdline_history': {
\   'mark': 'HIST',
\   'minAutoCompleteLength': 1,
\   'timeout': 300,
\ },
\ 'necovim': {
\   'mark': 'vim',
\ },
\ })

call ddc#custom#patch_global('filterParams', {
\   'converter_fuzzy': {
\   'hlGroup': 'SpellBad'
\ }
\
\ })

call ddc#custom#patch_global('sourceParams', #{
\   around: #{ maxSize    : 128     },
\   file  : #{ disableMenu: v:true, },
\ })

" 補完候補表示UI設定はコマンドライン補完設定に含まれる

" pum.vimキーマップ
inoremap <expr><TAB> ddc#visible() ? "\<Cmd>call pum#map#insert_relative(+1)<CR>" : "\<TAB>"
inoremap <expr><S-TAB> ddc#visible() ? "\<Cmd>call pum#map#insert_relative(-1)<CR>" : ""

" コマンドライン補完設定
call ddc#custom#patch_global(#{
\   ui: 'pum',
\   autoCompleteEvents: [
\     'InsertEnter', 'TextChangedI', 'TextChangedP', 'CmdlineChanged',
\   ],
\   cmdlineSources: {
\     ':': ['cmdline_history', 'cmdline', 'around', 'file'],
\     '/': ['around'],
\     '?': ['around'],
\   },
\ })
nnoremap :       <Cmd>call CommandlinePre()<CR>:

if !exists('*CommandlinePre')
    function! CommandlinePre() abort
        cnoremap <Tab>   <Cmd>call pum#map#insert_relative(+1)<CR>
        cnoremap <S-Tab> <Cmd>call pum#map#insert_relative(-1)<CR>
        cnoremap <C-n>   <Cmd>call pum#map#insert_relative(+1)<CR>
        cnoremap <C-p>   <Cmd>call pum#map#insert_relative(-1)<CR>
        cnoremap <C-y>   <Cmd>call pum#map#confirm()<CR>
        cnoremap <C-e>   <Cmd>call pum#map#cancel()<CR>
        autocmd User DDCCmdlineLeave ++once call CommandlinePost()
        call ddc#enable_cmdline_completion()
    endfunction
endif

if !exists('*CommandlinePost')
    function! CommandlinePost() abort
        silent! cunmap <Tab>
        silent! cunmap <S-Tab>
        silent! cunmap <C-n>
        silent! cunmap <C-p>
        silent! cunmap <C-y>
        silent! cunmap <C-e>
    endfunction
endif

" ファイルタイプ別設定
call ddc#custom#patch_filetype(['vim', 'toml'], 'sources', ['necovim', 'file', 'around'])

" ddc 有効化
call ddc#enable()
