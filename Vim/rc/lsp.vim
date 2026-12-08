" vim-lsp 設定
let g:lsp_auto_enable = 1
let g:lsp_diagnostics_enabled = 1
let g:lsp_signs_priority = 10
let g:lsp_diagnostics_echo_cursor = 1
let g:lsp_diagnostics_echo_delay = 200
let g:lsp_diagnostics_virtual_text_enabled = 0
let g:lsp_preview_float = 1
let g:lsp_diagnostics_highlights_enabled = 0
" 関数シグネチャ表示 (echodoc.vim 代替)
let g:lsp_signature_help_enabled = 1
let g:lsp_signature_help_delay = 200
let g:lsp_fold_enabled = 0
let g:lsp_preview_autoclose = 1
let g:lsp_preview_keep_focus = 1

" 左端記号の表示設定
let g:lsp_diagnostics_signs_enabled = 1
let g:lsp_diagnostics_signs_error = {'text': 'X'}
let g:lsp_diagnostics_signs_warning = {'text': '!'}
let g:lsp_diagnostics_signs_information = {'text': 'i'}
let g:lsp_diagnostics_signs_hint = {'text': '?'}

" sign と virtual text の色定義
function! s:lsp_setup_colors() abort
    hi LspErrorText ctermfg=9 guifg=red ctermbg=235
    hi LspWarningText ctermfg=214 guifg=orange ctermbg=235
    hi LspInformationText ctermfg=gray guifg=gray ctermbg=235
    hi LspHintText ctermfg=cyan guifg=cyan ctermbg=235
endfunction
call s:lsp_setup_colors()

augroup vimlsp_colors
    autocmd!
    au ColorScheme * call s:lsp_setup_colors()
augroup END

" LSP機能キーマップ
nnoremap <Leader>gh :LspHover<CR>
nnoremap <Leader>gd :LspDefinition<CR>
nnoremap <Leader>gr :LspRename<CR>
