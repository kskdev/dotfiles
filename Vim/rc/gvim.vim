" gVim 専用設定 (GUI 起動時 / :gui 実行時に適用)

function! s:setup_gvim() abort
    if !exists('+guioptions')
        return
    endif

    " ツールバー (アイコン)・メニューバー・GUI タブ・スクロールバーを非表示
    " ('-=' は複数文字指定だと完全一致扱いになるため 1 文字ずつ除外)
    for l:opt in ['T', 'm', 't', 'e', 'r', 'R', 'l', 'L', 'b']
        execute 'set guioptions-=' . l:opt
    endfor

    " GUI ビープ音・画面フラッシュを抑止したい場合はコメントアウトを解除
    " set visualbell t_vb=
endfunction

if has('gui_running')
    call s:setup_gvim()
endif

" システム gvimrc による上書き防止および :gui 後付け起動への対応
augroup gvim_settings
    autocmd!
    autocmd GUIEnter * call s:setup_gvim()
augroup END

" フォント設定例 (環境に合わせてコメントアウトを解除)
" if has('win32') || has('win64')
"     set guifont=Consolas:h11
" elseif has('mac')
"     set guifont=Menlo:h13
" else
"     set guifont=Monospace\ 11
" endif

" 初期ウィンドウサイズ設定例
" set lines=40 columns=140
