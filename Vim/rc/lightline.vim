" lightline.vim 設定

set showtabline=2

let g:lightline = {'separator': {'left': '', 'right': ''}, 'subseparator': {'left': '','right': ''}, 'mode_map': {'c': 'NORMAL'},}

" component 定義
let g:lightline.component           = {}
let g:lightline.component.dir       = '%.35(%{expand("%:h:s?\\S$?\\0/?")}%)'
let g:lightline.component.winbufnum = '%n%{repeat(",", winnr())}%<'
let g:lightline.component.rows      = '%L'
let g:lightline.component.cd        = '%.35(%{fnamemodify(getcwd(), ":~")}%)'
let g:lightline.component.tabopts   = '%{&et?"et":""}%{&ts}:%{&sw}:%{&sts},%{&tw}'
let g:lightline.component.lineinfo  = '%l/%L'

" component_function 定義
let g:lightline.component_function                = {}
let g:lightline.component_function.modified       = 'LightlineModified'
let g:lightline.component_function.readonly       = 'LightlineReadonly'
let g:lightline.component_function.filename       = 'LightlineFilename'
let g:lightline.component_function.fileformat     = 'LightlineFileformat'
let g:lightline.component_function.filetype       = 'LightlineFiletype'
let g:lightline.component_function.fileencoding   = 'LightlineFileencoding'
let g:lightline.component_function.mode           = 'LightlineMode'
let g:lightline.component_function.lsp            = 'LspServerStatusForStatusLine'
let g:lightline.component_function.lsp_diag       = 'LspCurrentLineDiagnostic'

" component_expand 定義
let g:lightline.component_expand            = {}
let g:lightline.component_expand.buffers    = 'lightline#bufferline#buffers'

" component_type 定義
let g:lightline.component_type            = {}
let g:lightline.component_type.buffers    = 'tabsel'
let g:lightline.component_type.lsp        = 'right'

" ステータスラインフォーマット
let g:lightline.active         = {}
let g:lightline.active.left    = [['mode', 'paste'], ['filename', 'readonly'], ['lsp_diag']]
let g:lightline.active.right   = [['lsp'], ['lineinfo']]
let g:lightline.inactive       = {}
let g:lightline.inactive.left  = [['mode', 'paste'], ['filename', 'readonly']]
let g:lightline.inactive.right = [['lineinfo']]
let g:lightline.tabline = {}
let g:lightline.tabline = {'left': [ ['buffers'] ], 'right': [ ['fileformat'], ['fileencoding'], ['filetype'], ['cd'] ]}

" component 関数定義
function! LightlineModified()
    return &ft =~ 'help\|vimfiler\|gundo' ? '' : &modified ? '+' : &modifiable ? '' : '-'
endfunction

function! LightlineReadonly()
    return &ft !~? 'help\|vimfiler\|gundo' && &readonly ? 'x' : ''
endfunction

function! LightlineFilename()
    let l:ro = LightlineReadonly()
    let l:mod = LightlineModified()
    let l:fname = expand('%:t')
    return (l:ro !=# '' ? l:ro . ' ' : '') .
        \ (l:fname !=# '' ? l:fname : '[No Name]') .
        \ (l:mod !=# '' ? ' ' . l:mod : '')
endfunction

function! LightlineFileformat()
    return winwidth(0) > 70 ? &fileformat : ''
endfunction

function! LightlineFiletype()
    return winwidth(0) > 70 ? (&filetype !=# '' ? &filetype : 'no ft') : ''
endfunction

function! LightlineFileencoding()
    return winwidth(0) > 70 ? (&fenc !=# '' ? &fenc : &enc) : ''
endfunction

function! LightlineMode()
    return winwidth(0) > 40 ? lightline#mode() : ''
endfunction

function! LspServerStatusForStatusLine()
    return exists('*lsp#get_server_status') ? lsp#get_server_status() : ''
endfunction

let s:lsp_diag_version = 0

function! s:format_diagnostic_message(diag, max_width) abort
    let l:sev = get(a:diag, 'severity', 1)
    let l:prefix = l:sev == 1 ? '[E] ' : l:sev == 2 ? '[W] ' : l:sev == 3 ? '[I] ' : '[H] '
    let l:msg = substitute(get(a:diag, 'message', ''), '[\r\n\t]\+', ' ', 'g')
    let l:msg = substitute(l:msg, '\s\{2,}', ' ', 'g')
    let l:msg = trim(l:msg)
    if empty(l:msg)
        return ''
    endif
    let l:full = l:prefix . l:msg
    if strchars(l:full) > a:max_width
        return strcharpart(l:full, 0, max([a:max_width - 3, 1])) . '...'
    endif
    return l:full
endfunction

" 現在行の LSP 診断メッセージを取得 (Error 優先・ウィンドウ幅に合わせて短縮)
function! LspCurrentLineDiagnostic() abort
    if !get(g:, 'lsp_loaded', 0) || winwidth(0) < 60
        return ''
    endif
    let l:bufnr = bufnr('%')
    let l:lnum = line('.')
    let l:max_width = min([60, max([20, winwidth(0) - 55])])
    if get(b:, 'lightline_lsp_diag_ver', -1) == s:lsp_diag_version
        \ && get(b:, 'lightline_lsp_diag_line', -1) == l:lnum
        \ && get(b:, 'lightline_lsp_diag_width', -1) == l:max_width
        return get(b:, 'lightline_lsp_diag_msg', '')
    endif

    let l:result = ''
    if exists('*lsp#internal#diagnostics#state#_is_enabled_for_buffer')
        \ && lsp#internal#diagnostics#state#_is_enabled_for_buffer(l:bufnr)
        let l:uri = lsp#utils#get_buffer_uri(l:bufnr)
        let l:by_server = lsp#internal#diagnostics#state#_get_all_diagnostics_grouped_by_server_for_uri(l:uri)
        let l:cur_zero = l:lnum - 1
        let l:best = {}
        let l:best_sev = 99
        for l:item in values(l:by_server)
            for l:diag in get(get(l:item, 'params', {}), 'diagnostics', [])
                let l:range = get(l:diag, 'range', {})
                let l:start_line = get(get(l:range, 'start', {}), 'line', -1)
                let l:end_line = get(get(l:range, 'end', {}), 'line', l:start_line)
                if l:start_line <= l:cur_zero && l:cur_zero <= l:end_line
                    let l:sev = get(l:diag, 'severity', 1)
                    if l:sev < l:best_sev
                        let l:best_sev = l:sev
                        let l:best = l:diag
                    endif
                endif
            endfor
        endfor
        if !empty(l:best)
            let l:result = s:format_diagnostic_message(l:best, l:max_width)
        endif
    endif

    let b:lightline_lsp_diag_ver = s:lsp_diag_version
    let b:lightline_lsp_diag_line = l:lnum
    let b:lightline_lsp_diag_width = l:max_width
    let b:lightline_lsp_diag_msg = l:result
    return l:result
endfunction

function! s:on_lsp_diagnostics_updated() abort
    let s:lsp_diag_version += 1
    if exists('g:loaded_lightline')
        silent! call lightline#update()
    endif
endfunction

augroup lightline_lsp_diagnostics
    autocmd!
    autocmd User lsp_diagnostics_updated call s:on_lsp_diagnostics_updated()
augroup END

" カラー定義 (現在のカラースキーマから自動取得)
let g:lightline.colorscheme = 'mypalette'

" 指定ハイライトグループの実効色を取得 (reverse属性およびNONEを考慮)
function! s:hl_get(group, attr, mode) abort
    let l:id = synIDtrans(hlID(a:group))
    if l:id == 0
        return ''
    endif

    let l:effective_attr = a:attr
    if synIDattr(l:id, 'reverse', a:mode) ==# '1'
        if a:attr ==# 'fg'
            let l:effective_attr = 'bg'
        elseif a:attr ==# 'bg'
            let l:effective_attr = 'fg'
        endif
    endif

    let l:key = (a:mode ==# 'gui') ? l:effective_attr . '#' : l:effective_attr
    let l:val = synIDattr(l:id, l:key, a:mode)
    if l:val ==# '' || l:val ==? 'NONE' || l:val ==# '-1'
        return ''
    endif
    return l:val
endfunction

" リスト内に指定値 (大文字小文字無視) が含まれるか判定
function! s:contains_ic(list, val) abort
    let l:target = tolower(string(a:val))
    for l:item in a:list
        if tolower(string(l:item)) ==# l:target
            return 1
        endif
    endfor
    return 0
endfunction

" 候補リストから gui / cterm それぞれ最初に有効な色を取得
function! s:pick_color(candidates, fallback_dark, fallback_light) abort
    let l:fallback = (&background ==# 'light') ? a:fallback_light : a:fallback_dark
    let l:gui = ''
    let l:cterm = ''

    for [l:group, l:attr] in a:candidates
        if l:gui ==# ''
            let l:gui = s:hl_get(l:group, l:attr, 'gui')
        endif
        if l:cterm ==# ''
            let l:cterm = s:hl_get(l:group, l:attr, 'cterm')
        endif
        if l:gui !=# '' && l:cterm !=# ''
            break
        endif
    endfor

    if l:gui ==# ''
        let l:gui = l:fallback[0]
    endif
    if l:cterm ==# ''
        let l:cterm = l:fallback[1]
    endif
    return [l:gui, l:cterm]
endfunction

" 候補リストから使用済み色・背景色を避けて一意なアクセント色を取得
function! s:pick_unique_color(candidates, used_gui, used_cterm, avoid_pair, fallback_dark, fallback_light) abort
    let l:fallback = (&background ==# 'light') ? a:fallback_light : a:fallback_dark
    let l:result = []
    let l:specs = [['gui', 0, a:used_gui], ['cterm', 1, a:used_cterm]]

    for [l:mode, l:idx, l:used] in l:specs
        let l:val = ''
        " 1周目: 使用済み色と背景色を回避
        for [l:group, l:attr] in a:candidates
            let l:cand = s:hl_get(l:group, l:attr, l:mode)
            if l:cand !=# '' && l:cand !=? a:avoid_pair[l:idx] && !s:contains_ic(l:used, l:cand)
                let l:val = l:cand
                break
            endif
        endfor
        " 2周目: 使用済み色回避を緩和し，背景色のみ回避
        if l:val ==# ''
            for [l:group, l:attr] in a:candidates
                let l:cand = s:hl_get(l:group, l:attr, l:mode)
                if l:cand !=# '' && l:cand !=? a:avoid_pair[l:idx]
                    let l:val = l:cand
                    break
                endif
            endfor
        endif
        " 3周目: フォールバック値を使用
        if l:val ==# ''
            let l:val = l:fallback[l:idx]
        endif
        call add(l:used, l:val)
        call add(l:result, l:val)
    endfor

    return l:result
endfunction

" ErrorMsg 等から赤系アクセント色を取得 (bgがNormalと異なる場合はbg優先)
function! s:pick_accent_from_error(normal_bg, fallback_dark, fallback_light) abort
    let l:fallback = (&background ==# 'light') ? a:fallback_light : a:fallback_dark
    let l:result = []
    let l:modes = [['gui', 0], ['cterm', 1]]

    for [l:mode, l:idx] in l:modes
        let l:val = s:hl_get('ErrorMsg', 'bg', l:mode)
        if l:val ==# '' || l:val ==? a:normal_bg[l:idx]
            let l:fg = s:hl_get('ErrorMsg', 'fg', l:mode)
            let l:val = (l:fg !=# '' && l:fg !=? a:normal_bg[l:idx]) ? l:fg : ''
        endif
        if l:val ==# ''
            let l:fg = s:hl_get('WarningMsg', 'fg', l:mode)
            let l:val = (l:fg !=# '' && l:fg !=? a:normal_bg[l:idx]) ? l:fg : ''
        endif
        if l:val ==# ''
            let l:fg = s:hl_get('Statement', 'fg', l:mode)
            let l:val = (l:fg !=# '' && l:fg !=? a:normal_bg[l:idx]) ? l:fg : ''
        endif
        if l:val ==# ''
            let l:val = l:fallback[l:idx]
        endif
        call add(l:result, l:val)
    endfor

    return l:result
endfunction

" lightline 用の 4 要素配列 [guifg, guibg, ctermfg, ctermbg] を生成
function! s:make_color(fg_pair, bg_pair) abort
    return [a:fg_pair[0], a:bg_pair[0], a:fg_pair[1], a:bg_pair[1]]
endfunction

" ベース色 (fg / bg) を CursorLine またはバー系グループから取得
function! s:pick_base_colors(normal_fg) abort
    let l:is_light = (&background ==# 'light')
    let l:fb_fg = l:is_light ? ['#262626', 235] : ['#c6c8d1', 252]
    let l:fb_bg = l:is_light ? ['#dcdcdc', 253] : ['#1e2132', 235]
    let l:fg_pair = []
    let l:bg_pair = []
    let l:modes = [['gui', 0], ['cterm', 1]]

    for [l:mode, l:idx] in l:modes
        let l:fg = ''
        let l:bg = s:hl_get('CursorLine', 'bg', l:mode)
        if l:bg !=# ''
            let l:fg = a:normal_fg[l:idx]
        else
            for l:group in ['TabLine', 'StatusLineNC', 'Pmenu']
                let l:cand_bg = s:hl_get(l:group, 'bg', l:mode)
                if l:cand_bg !=# ''
                    let l:bg = l:cand_bg
                    let l:fg = s:hl_get(l:group, 'fg', l:mode)
                    if l:fg ==# ''
                        let l:fg = a:normal_fg[l:idx]
                    endif
                    break
                endif
            endfor
        endif

        if l:bg ==# ''
            let l:bg = l:fb_bg[l:idx]
        endif
        if l:fg ==# ''
            let l:fg = l:fb_fg[l:idx]
        endif
        call add(l:fg_pair, l:fg)
        call add(l:bg_pair, l:bg)
    endfor

    return [l:fg_pair, l:bg_pair]
endfunction

" 現在のカラースキーマから lightline パレットを構築
function! s:build_lightline_palette() abort
    let l:normal_fg = s:pick_color([['Normal', 'fg']], ['#c6c8d1', 252], ['#262626', 235])
    let l:normal_bg = s:pick_color([['Normal', 'bg']], ['#161821', 234], ['#f5f5f5', 255])
    let [l:base_fg, l:base_bg] = s:pick_base_colors(l:normal_fg)

    " Replace 用赤系を先に確定し，他モードと色が重複しないよう除外リストに登録
    let l:acc_err = s:pick_accent_from_error(l:normal_bg, ['#e27878', 203], ['#cc517a', 161])
    let l:used_gui = [l:acc_err[0]]
    let l:used_cterm = [l:acc_err[1]]

    " 標準的な 4 モード配色 (Normal=青系，Insert=緑系，Visual=紫/黄/橙系，Replace=赤系)
    let l:acc_nor = s:pick_unique_color(
        \ [['Function', 'fg'], ['Identifier', 'fg'], ['Directory', 'fg'], ['Title', 'fg'], ['Type', 'fg'], ['Statement', 'fg'], ['Special', 'fg'], ['Constant', 'fg'], ['String', 'fg']],
        \ l:used_gui, l:used_cterm, l:normal_bg, ['#84a0c6', 110], ['#2d539e', 25])
    let l:acc_ins = s:pick_unique_color(
        \ [['String', 'fg'], ['MoreMsg', 'fg'], ['Question', 'fg'], ['Constant', 'fg'], ['Type', 'fg'], ['PreProc', 'fg'], ['Special', 'fg'], ['Function', 'fg'], ['Identifier', 'fg']],
        \ l:used_gui, l:used_cterm, l:normal_bg, ['#98c379', 114], ['#2e8b57', 29])
    let l:acc_vis = s:pick_unique_color(
        \ [['Statement', 'fg'], ['Special', 'fg'], ['Type', 'fg'], ['PreProc', 'fg'], ['Constant', 'fg'], ['WarningMsg', 'fg'], ['String', 'fg'], ['Identifier', 'fg']],
        \ l:used_gui, l:used_cterm, l:normal_bg, ['#c678dd', 176], ['#7759b4', 97])

    let l:base     = s:make_color(l:base_fg, l:base_bg)
    let l:mode_stl = s:make_color(l:acc_err, l:base_bg)
    let l:mode_nor = s:make_color(l:normal_bg, l:acc_nor)
    let l:mode_ins = s:make_color(l:normal_bg, l:acc_ins)
    let l:mode_vis = s:make_color(l:normal_bg, l:acc_vis)
    let l:mode_rep = s:make_color(l:normal_bg, l:acc_err)
    let l:tab_sel  = s:make_color(l:acc_ins, l:normal_bg)
    let l:tab_bg   = l:base

    let l:pltt = {'inactive': {}, 'normal': {}, 'insert': {}, 'visual': {}, 'replace': {}, 'tabline': {}}
    let l:pltt.inactive.middle = [l:base]
    let l:pltt.inactive.left   = [l:mode_stl]
    let l:pltt.inactive.right  = [l:base]
    let l:pltt.normal.middle   = [l:base]
    let l:pltt.normal.left     = [l:mode_nor]
    let l:pltt.normal.right    = [l:base]
    let l:pltt.insert.middle   = [l:base]
    let l:pltt.insert.left     = [l:mode_ins]
    let l:pltt.insert.right    = [l:base]
    let l:pltt.visual.middle   = [l:base]
    let l:pltt.visual.left     = [l:mode_vis]
    let l:pltt.visual.right    = [l:base]
    let l:pltt.replace.middle  = [l:base]
    let l:pltt.replace.left    = [l:mode_rep]
    let l:pltt.replace.right   = [l:base]
    let l:pltt.tabline.middle  = [l:base]
    let l:pltt.tabline.left    = [l:tab_bg]
    let l:pltt.tabline.right   = [l:base]
    let l:pltt.tabline.tabsel  = [l:tab_sel]

    let g:lightline#colorscheme#mypalette#palette = l:pltt
endfunction

" パレット再構築と lightline 再描画
function! s:update_lightline_palette() abort
    call s:build_lightline_palette()
    if exists('g:loaded_lightline')
        try
            call lightline#init()
            call lightline#colorscheme()
            call lightline#update()
        catch /^Vim\%((\a\+)\)\=:E117/
        endtry
    endif
endfunction

command! -bar LightLineUpdate call s:update_lightline_palette()

" 起動中の ColorScheme / OptionSet では再構築をスキップし VimEnter で1回に集約
function! s:on_colorscheme_change() abort
    if has('vim_starting')
        return
    endif
    call s:update_lightline_palette()
endfunction

" 初期フォールバックパレット生成
call s:build_lightline_palette()

" カラースキーマ変更・起動完了・background変更時に自動更新
augroup lightline_auto_colorscheme
    autocmd!
    autocmd ColorScheme * call s:on_colorscheme_change()
    autocmd VimEnter * call s:update_lightline_palette()
    autocmd OptionSet background call s:on_colorscheme_change()
augroup END

" lightline-bufferline 設定
let g:lightline#bufferline#show_number = 0
let g:lightline#bufferline#shorten_path = 1
let g:lightline#bufferline#unnamed = '[E]'
let g:lightline#bufferline#filename_modifier = '%f'
