# Vim Configuration

macOS Linux および Windows 向けの Vim 設定ファイル

- Linux環境用の Vim ソースビルドスクリプトも追加

## ファイル構成

```
Vim/
├── install.sh         # vimrc インストールスクリプト (macOS / Linux)
├── install.ps1        # vimrc インストールスクリプト (Windows PowerShell)
├── build.sh           # Vimビルドスクリプト (Linux)
│
├── vimrc              # エントリポイント
├── dein/
│   ├── plugins.toml   # 即時読み込みプラグイン
│   └── lazy.toml      # 遅延読み込みプラグイン
└── rc/
    ├── options.vim    # 基本設定
    ├── gvim.vim       # gVim 専用設定 (ツールバー・メニューバー等非表示)
    ├── lsp.vim        # LSP設定
    ├── completion.vim # 補完設定 (asyncomplete)
    ├── fzf.vim        # FZF設定
    ├── fern.vim       # ファイラ設定
    └── lightline.vim  # ステータスライン設定
```

---

# Vim ソースビルド (For Linux environment)

ファジー補完 (matchfuzzypos / wildoptions=pum,fuzzy) や一部プラグインは新しめの Vim を推奨

## Vim ビルド方法

### ビルドとインストール

```bash
./build.sh
```

- GUI なし (CUI) の Vim を `/opt/vim91` にインストール
- インストール完了後，`.zshrc` または `.bashrc` へ PATH と alias を自動追記

### オプション

| 環境変数     | 説明                  | デフォルト   |
| ------------ | --------------------- | ------------ |
| `VIM_PREFIX` | インストール先        | `/opt/vim91` |

### アンインストール

```bash
cd ~/BuiltVim/vim91
sudo make uninstall
```

---

# vimrc 設定

## 特徴

- **dein.vim TOML 形式** によるプラグイン管理
- **遅延読み込み** による高速起動
- **機能別モジュール分離** で保守性向上
- **カラースキーマ連動** (`lightline.vim`・`fzf.vim` が現在のカラースキーマから色を自動取得し，ダーク／ライト切替に追従)

## 前提条件

### 必須ツール

| ツール  | 用途                      |
| ------- | ------------------------- |
| git     | dein.vim のクローン       |
| fzf     | ファジー検索              |
| ripgrep | 高速 grep (`:Rg`コマンド) |

### macOS

```bash
brew install git fzf ripgrep
```

### Linux (apt)

```bash
sudo apt install git fzf ripgrep
```

### Windows (winget)

```powershell
winget install Git.Git junegunn.fzf BurntSushi.ripgrep.MSVC
```

## インストール方法

### macOS / Linux

```bash
cd dotfiles/Vim
./install.sh
```

- `~/.vimrc` および `~/.vim/{dein,rc}` に設定ファイルをコピー
- `rg` (ripgrep) / `fzf` が `PATH` 上にあれば何もしない 無い場合は既知のインストール先から検出し ログインシェル設定 (`~/.zshrc` / `~/.bashrc` / `~/.profile` 等) へ `PATH` を追記

### Windows (PowerShell)

```powershell
cd dotfiles\Vim
.\install.ps1
```

- `$HOME\_vimrc`（`HOME` 環境変数設定時は `$env:HOME\_vimrc`）および `$HOME\.vim\{dein,rc}` に上書きコピーし コピー先のみ改行コードを LF (UTF-8 BOM なし) に統一
- Windows CUI での色表示のため コピー先 `_vimrc` のみに `termguicolors` 設定を追記
- リポジトリ内の `vimrc` / `dein/` / `rc/` は変更しない
- Windows ネイティブ Vim / gVim 向け（WSL や Git Bash の Vim は `./install.sh` を使用）

vim を起動すると dein.vim が自動でプラグインをインストール

---

# キーマッピング

## Leader キー

`<Space>` を Leader キーとして使用（Normal モードで `<Space>` を押して少し待つと `vim-which-key` でキーマップ一覧を表示）

## FZF (ファジー検索)

| キー             | 動作       | 説明                   |
| ---------------- | ---------- | ---------------------- |
| `<Space>f`       | `:Files`   | ファイル検索           |
| `<Space>a`       | `:Rg`      | Ripgrep でテキスト検索 |
| `<Space>s`       | `:BLines`  | 現在のバッファ内検索   |
| `<Space>d`       | `:Buffers` | 開いているバッファ一覧 |
| `<Space>q`       | `:History` | 最近開いたファイル履歴 |
| `<Space>w`       | `:Marks`   | マーク一覧             |
| `<C-f>` (Insert) | パス補完   | ファイルパス補完       |

## LSP (Language Server Protocol)

| キー | 動作 | 説明 |
| ---- | ---- | ---- |
| `<Space>gh` | `:LspHover` | カーソル位置のシンボル情報表示 |
| `<Space>gd` | `:LspDefinition` | 定義元へジャンプ |
| `<Space>gr` | `:LspRename` | シンボル名を一括置換 |

## ファイラ (Fern)

| キー    | 動作             | 説明                      |
| ------- | ---------------- | ------------------------- |
| `<Space>e` | `:Fern`          | ファイラをトグル表示      |
| `q`     | 閉じる           | ファイラを閉じる          |
| `<C-x>` | 水平分割         | ファイルを水平分割で開く  |
| `<C-v>` | 垂直分割         | ファイルを垂直分割で開く  |
| `y`     | パスをヤンク     | ファイルパスをコピー      |
| `c`     | コピー           | ファイルをコピー          |
| `m`     | 移動             | ファイルを移動            |
| `d`     | 新規ディレクトリ | ディレクトリ作成          |
| `f`     | 新規ファイル     | ファイル作成              |
| `x`     | 削除             | ファイル/ディレクトリ削除 |
| `h`     | 隠しファイル     | 表示/非表示トグル         |

## Git (vim-gitgutter)

| キー    | 動作      | 説明                   |
| ------- | --------- | ---------------------- |
| `<C-f>` | 次の hunk | 次の変更箇所へジャンプ |
| `<C-d>` | 前の hunk | 前の変更箇所へジャンプ |

## 移動・検索

| キー                  | 動作         | プラグイン     | 説明                           |
| --------------------- | ------------ | -------------- | ------------------------------ |
| `ss`                  | EasyMotion   | vim-easymotion | 2 文字入力で任意位置へジャンプ |
| `j` / `k`             | 高速移動     | accelerated-jk | 押し続けると加速               |
| `f` / `F` / `t` / `T` | 文字ジャンプ | clever-f       | 行をまたいでジャンプ可能       |

## 編集補助

| キー | 動作 | プラグイン | 説明 |
| ---- | ---- | ---------- | ---- |
| `gcc` | コメント | tcomment_vim | 行をコメント/アンコメント |
| `v` (Visual) | 選択拡張 | vim-expand-region | 選択範囲を段階的に拡張 |
| `V` (Visual) | 選択縮小 | vim-expand-region | 選択範囲を段階的に縮小 |
| `<Space>` (Visual) | ヤンク | - | 選択範囲をヤンク |

## スニペット・補完 (`neosnippet.vim` / `asyncomplete.vim`)

| キー | モード | 動作 | 説明 |
| ---- | ------ | ---- | ---- |
| `<C-k>` | Insert / Select | スニペット展開・移動 | スニペット展開または次のプレースホルダへ移動 |
| `<C-Space>` | Insert | 補完手動起動 | カーソル位置で補完候補を強制表示 |
| `<Tab>` | Insert | 次の候補 | 補完候補を下に移動 |
| `<S-Tab>` | Insert | 前の候補 | 補完候補を上に移動 |
| `<CR>` | Insert | 候補確定 | ポップアップで選択中の補完候補を確定 |
| `<Tab>` / `<S-Tab>` | Cmdline | 候補移動 | Vim 標準 `wildmenu` (`wildoptions=pum,fuzzy`) で候補を移動 |

## その他

| キー | 動作 | 説明 |
| ---- | ---- | ---- |
| `<C-x><C-f>` (Insert) | パス補完 | Vim 標準のファイルパス補完 |
| `<C-l>` (Insert) | 右移動 | カーソルを右へ移動 |
| `<Esc>` | ハイライト消去 | 検索ハイライトを消去 |

---

# プラグイン一覧

## 即時読み込み (`plugins.toml`: 4 プラグイン)

| プラグイン | 説明 |
| ---------- | ---- |
| **dein.vim** | プラグインマネージャ |
| **awesome-vim-colorschemes** | カラースキーム集 (gruvbox 使用) |
| **lightline.vim** | カスタマイズ可能なステータスライン |
| **lightline-bufferline** | タブラインにバッファ一覧表示 |

## 遅延読み込み (`lazy.toml`: 25 プラグイン)

### LSP

| プラグイン | 読み込み | 説明 |
| ---------- | -------- | ---- |
| **vim-lsp** | FileType | LSP クライアント |
| **vim-lsp-settings** | vim-lsp 依存 | 言語サーバー自動インストール |

### 補完 (Pure Vim script)

| プラグイン | 読み込み | 説明 |
| ---------- | -------- | ---- |
| **asyncomplete.vim** | InsertEnter / vim-lsp 依存 | Pure Vim script 製非同期補完エンジン |
| **asyncomplete-lsp.vim** | vim-lsp ロード時 | `vim-lsp` 連携補完ソース |
| **asyncomplete-buffer.vim** | asyncomplete 依存 | バッファ内単語補完ソース |
| **asyncomplete-file.vim** | asyncomplete 依存 | ファイルパス補完ソース |
| **asyncomplete-necovim.vim** | asyncomplete 依存 | Vim script 補完アダプタ |
| **neco-vim** | asyncomplete-necovim 依存 | Vim script 補完ソース |
| **asyncomplete-neosnippet.vim** | asyncomplete 依存 | neosnippet.vim 連携スニペット補完ソース |

### スニペット・入力補助

| プラグイン | 読み込み | 説明 |
| ---------- | -------- | ---- |
| **neosnippet.vim** | InsertEnter | スニペット展開・ジャンプ |
| **neosnippet-snippets** | neosnippet 依存 | 汎用スニペット集 |
| **auto-pairs** | InsertEnter | 括弧自動補完 |

### 検索・ファイラ

| プラグイン | 読み込み | 説明 |
| ---------- | -------- | ---- |
| **fzf** | コマンド / キー入力 | FZF 用 Vim ランタイム (バイナリはシステム側を利用) |
| **fzf.vim** | fzf 依存 | FZF 用 Vim コマンド群 |
| **fern.vim** | コマンド (`Fern`) | ファイルエクスプローラ |

### Git 差分表示

| プラグイン | 読み込み | 説明 |
| ---------- | -------- | ---- |
| **vim-gitgutter** | BufReadPost / BufNewFile | Git 差分を左端に表示 |

### 編集・移動

| プラグイン | 読み込み | 説明 |
| ---------- | -------- | ---- |
| **tcomment_vim** | キー入力 (`gc`, `gcc`) | コメントトグル |
| **vim-expand-region** | キー入力 | 選択範囲の段階的拡張 |
| **accelerated-jk** | キー入力 | j/k 移動の加速 |
| **clever-f.vim** | キー入力 (`f`, `F`, `t`, `T`) | f/t 移動の強化 |
| **vim-easymotion** | キー入力 | 任意位置へのジャンプ |
| **vim-visual-star-search** | キー入力 (`*`, `#`) | ビジュアル選択で検索 |

### 表示補助

| プラグイン | 読み込み | 説明 |
| ---------- | -------- | ---- |
| **vim-matchup** | BufReadPost / BufNewFile / CursorMoved | 対応括弧・構文のハイライトとジャンプ |
| **vim-highlightedyank** | TextYankPost | ヤンク範囲ハイライト |
| **vim-which-key** | コマンド (`<Space>` 待機) | Leader キーマップ一覧ポップアップ表示 |
