# dotfiles

Generated with Antigravity.

各種開発環境やアプリの設定ファイルを管理するレポジトリ

特定の環境に依存せず `git clone` だけで再現性のある環境構築を補助

## 構成

ディレクトリ構成は以下の通り

- **AGENTS/**: モデルプロバイダごとの配布用グローバルエージェント設定・スキル
- **Git/**: Git の共通設定 エイリアス グローバルな ignore 設定
- **Shell/**: zsh/bash の設定ファイル 便利なコマンド群
- **Vim/**: Vim 設定 (dein.vim + asyncomplete.vim による Pure Vim script 補完対応 macOS/Linux/Windows 向け)
- **Tmux/**: tmux の設定 (選択式テーマ対応)
- **VScodeLike/**: `VScode/` と `Antigravity/` 用の設定と拡張機能リスト
- **Ubuntu/**: Ubuntu 環境 (VM / Docker / GPU レンタルサーバ対応) の初期セットアップ用スクリプト
- **Python/**: Python 環境用のパッケージリスト (`requirements.txt`)
- **Utils/**: TeX 自動コンパイルやファイル変更検知などの補助スクリプト群
- **WindowsTerminal/**: Windows Terminal 用設定 (`settings.json`)

## セットアップ

### 一括インストール (Ubuntu 向け)

```bash
sh init.sh
```

### 個別インストール

各ディレクトリにある `make_link.sh` や `install.sh` を使用 詳細は各ディレクトリの README を参照

## 運用ポリシー

詳細は [AGENTS.md](AGENTS.md) を参照

- **環境対応**: 基本対象は macOS / Ubuntu (`git clone` のみの制限環境や Headless 環境も考慮し Windows は該当設定がある範囲のみ)
- **セキュリティ**: 個人情報・認証情報・Proxy 設定等は管理対象外とし 機密情報を含むファイルのコミットを禁止
- **ツール導入**: 管理コスト増を抑えるため 既存構成のツールを優先し 新規導入は事前確認を前提とする

## Log

#### 2026/12/05

- Vim 設定の最適化とプラグイン構成の整理 (`Vim/vimrc`，`Vim/dein/`，`Vim/rc/`)
  - `denops.vim`，`vim-matchup`，`vim-gitgutter` を遅延読み込み (`lazy.toml`) へ移行し起動速度を改善
  - `ddc-sorter_rank`，`ddc-converter_remove_overlap`，`neosnippet.vim`，`neosnippet-snippets` 等のプラグインを復元
  - `vim-indent-guides`，`vista.vim`，`ddc-matcher_head`，`echodoc.vim`，`vim-fugitive`，`vim-sandwich`，`vim-easy-align`，`vim-anzu`，`vim-over` および関連設定を削除
  - `lsp.vim` の診断・シグネチャヘルプ設定 (`g:lsp_diagnostics_virtual_text_enabled`，`g:lsp_signature_help_enabled` 等)，`options.vim` (`shortmess-=S` 追加・キーマップ整理)，`lightline.vim` (未使用 LSP 件数枠削除・カラースキーマからの自動配色およびダーク／ライト切替対応)，描画・補完の負荷軽減設定 (`synmaxcol`，`updatetime`，`timeout` 等) を更新
  - `Vim` 補完基盤を `ddc.vim` (`denops.vim` / Deno 依存) から `asyncomplete.vim` 系 (Pure Vim script) へ移行し Deno 依存を撤去
  - コマンドライン補完を Vim 標準機能 (`wildoptions=pum,fuzzy`) へ切り替え
  - パフォーマンス最適化 (未使用組み込みプラグイン無効化・`vim-matchup` 遅延ハイライト化・`lightline` 起動時再構築削減・`asyncomplete` 負荷調整・2MB 超ファイルの自動軽量化) を実施

#### 2026/11/21

- `AGENTS.md` をリポジトリルートへ移行・整理 (旧 `.agent/rules/policy.md` を置き換え)
- 配布用グローバルエージェント設定・スキルを `AGENTS/` 配下へ集約・整理
- `init.sh` の古い参照・POSIX `sh` 非互換を修正 / `Git/make_link.sh` `Vim/build.sh` を `#!/bin/sh` へ統一
- `readme.md` の構成一覧更新・LF 化および `VScodeLike/README_VSCodeLike.md` のログ削除

#### 2026/06/23

- `VScodeLike/` を `VScode/` と `Antigravity/` に分割
  - アプリごとに設定ファイル，拡張機能リスト，インストーラを独立化
- Python ML リファクタリング用 Codex スキル (`.codex/skills/refactor-python-ml/`) を追加

#### 2026/06/12

- Tmux 設定 (`Tmux/tmux.conf`) のスタイル調整

#### 2026/01/06

- Python 依存パッケージリスト (`Python/requirements.txt`) の更新
- Vim ビルドスクリプト (`Vim/build.sh`) の更新
  - CUI 専用ビルドに変更 (GUI 関連のオプションが冗長だったため削除)
  - インストール後に PATH および alias をシェル設定ファイル (`.zshrc` / `.bashrc`) に自動追加する機能を追加
- `Ubuntu/development.sh` に Pyenv のインストール処理を追加
  - Deno と同様に `.zshrc` への自動設定機能を実装

#### 2026/01/02

- Vim 設定のモジュール化
  - dein.vim TOML 形式でプラグイン管理
  - 遅延読み込み対応
  - 機能別にファイルを分割
- Windows サポートを削除 (macOS/Linux のみ対象)
- `bins/` ディレクトリ削除 (fzf/ripgrep はシステムインストール前提)
- Vim ソースビルドスクリプトを Docker 対応 (未検証)

#### 2026/01/01

- Git 設定の整理とセキュリティ強化
  - `.gitconfig` から個人情報を分離し `~/.gitconfig.local` を利用する構成へ移行
  - 秘密情報の混入を防ぐため `.gitignore_global` を強化
- インストーラおよび各種初期化スクリプトのバグ修正
- Antigravity (VSCode fork) 用の設定・インストーラを追加
- レポジトリ運用ポリシーの明文化および README への反映

#### 2025/06/03

- Vim/GVim のメンテナンス

#### 2024/01/08

- Vim の補完プラグインを `ddc.vim` (+ `pum.vim`) へ刷新
- VSCode 設定ファイル (JSON) を追加

#### 2021/04/10

- 一括インストール用スクリプト `init.sh` を追加
