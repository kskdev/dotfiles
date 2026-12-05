# Vim Configuration

macOS および Linux 向けの Vim 設定ファイル

- Linux環境用の Vim ソースビルドスクリプトも追加

## ファイル構成

```
Vim/
├── install.sh         # vimrc インストールスクリプト
├── build.sh           # Vimビルドスクリプト (Linux)
│
├── vimrc              # エントリポイント
├── vimrc_alone        # 旧版（単一ファイル版）※参照用
├── dein/
│   ├── plugins.toml   # 即時読み込みプラグイン
│   └── lazy.toml      # 遅延読み込みプラグイン
└── rc/
    ├── options.vim    # 基本設定
    ├── lsp.vim        # LSP設定
    ├── completion.vim # 補完設定 (ddc)
    ├── fzf.vim        # FZF設定
    ├── fern.vim       # ファイラ設定
    └── lightline.vim  # ステータスライン設定
```

---

# Vim ソースビルド (For Linux environment)

ddc.vim 等のプラグインは特定のバージョン以上を要求するため注意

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
- **カラースキーマ連動** (`lightline.vim` が現在のカラースキーマから色を自動取得し，ダーク／ライト切替に追従)

## 前提条件

### 必須ツール

| ツール  | 用途                      |
| ------- | ------------------------- |
| git     | dein.vim のクローン       |
| deno    | ddc.vim (補完プラグイン)  |
| fzf     | ファジー検索              |
| ripgrep | 高速 grep (`:Rg`コマンド) |

### macOS

```bash
brew install git fzf ripgrep deno
```

### Linux (apt)

```bash
sudo apt install git fzf ripgrep
curl -fsSL https://deno.land/install.sh | sh  # deno
```

## インストール方法

```bash
cd dotfiles/Vim
./install.sh
```

vim を起動すると dein.vim が自動でプラグインをインストール

## 旧版からの移行

`vimrc_alone` は旧版（単一ファイル版）として保持

新版に問題がある場合は旧版を使用可能

```bash
cp vimrc_alone ~/.vimrc
```

---

# キーマッピング

## Leader キー

`<Space>` を Leader キーとして使用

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
| `gh` | `:LspHover` | カーソル位置のシンボル情報表示 |
| `gd` | `:LspDefinition` | 定義元へジャンプ |
| `gr` | `:LspRename` | シンボル名を一括置換 |

## ファイラ (Fern)

| キー    | 動作             | 説明                      |
| ------- | ---------------- | ------------------------- |
| `<C-n>` | `:Fern`          | ファイラをトグル表示      |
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

## スニペット・補完 (`neosnippet.vim` / `ddc.vim`)

| キー | モード | 動作 | 説明 |
| ---- | ------ | ---- | ---- |
| `<C-k>` | Insert / Select | スニペット展開・移動 | スニペット展開または次のプレースホルダへ移動 |
| `<Tab>` | Insert / Cmdline | 次の候補 | 補完候補を下に移動 |
| `<S-Tab>` | Insert / Cmdline | 前の候補 | 補完候補を上に移動 |
| `<C-n>` / `<C-p>` | Cmdline | 候補移動 | コマンドライン補完候補を上下に移動 |
| `<C-y>` / `<C-e>` | Cmdline | 確定 / キャンセル | コマンドライン補完候補を確定またはキャンセル |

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
| **awesome-vim-colorschemes** | カラースキーム集 (iceberg 使用) |
| **lightline.vim** | カスタマイズ可能なステータスライン |
| **lightline-bufferline** | タブラインにバッファ一覧表示 |

## 遅延読み込み (`lazy.toml`: 30 プラグイン)

### LSP

| プラグイン | 読み込み | 説明 |
| ---------- | -------- | ---- |
| **vim-lsp** | FileType | LSP クライアント |
| **vim-lsp-settings** | vim-lsp 依存 | 言語サーバー自動インストール |

### Denops・補完

| プラグイン | 読み込み | 説明 |
| ---------- | -------- | ---- |
| **denops.vim** | ddc 依存 (`deno` 必須) | Deno 製 Vim プラグイン基盤 |
| **ddc.vim** | InsertEnter / CmdlineEnter (`deno` 必須) | 非同期補完エンジン |
| **pum.vim** | ddc 依存 | ポップアップメニュー表示 |
| **ddc-ui-pum** | ddc 依存 | ddc 用 pum.vim UI |
| **ddc-source-file** | ddc 依存 | ファイルパス補完ソース |
| **ddc-source-around** | ddc 依存 | 周辺単語補完ソース |
| **ddc-vim-lsp** | ddc 依存 | LSP 経由の補完ソース |
| **neco-vim** | ddc 依存 | Vim script 補完ソース |
| **ddc-source-cmdline** | ddc 依存 | コマンドライン補完ソース |
| **ddc-source-cmdline_history** | ddc 依存 | コマンドライン履歴補完ソース |
| **ddc-fuzzy** | ddc 依存 | ファジーマッチ・ソート・ハイライト |
| **ddc-sorter_rank** | ddc 依存 | 出現頻度・近接順ソーター |
| **ddc-converter_remove_overlap** | ddc 依存 | 重複候補除去コンバーター |

### スニペット・入力補助

| プラグイン | 読み込み | 説明 |
| ---------- | -------- | ---- |
| **neosnippet.vim** | InsertEnter | スニペット展開・ジャンプ |
| **neosnippet-snippets** | neosnippet 依存 | 汎用スニペット集 |
| **auto-pairs** | InsertEnter | 括弧自動補完 |

### 検索・ファイラ

| プラグイン | 読み込み | 説明 |
| ---------- | -------- | ---- |
| **fzf** | コマンド / キー入力 | ファジーファインダー本体 |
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
