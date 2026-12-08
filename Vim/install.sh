#!/bin/sh
#
# macOS/Linux用 Vim設定 インストールスクリプト
#
# 前提条件:
#   - macOS: brew install fzf ripgrep
#   - Linux: apt install fzf ripgrep (または各パッケージマネージャで)
#

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
VIM_DIR="${HOME}/.vim"

# vimrc をホームディレクトリにコピー
cp "${SCRIPT_DIR}/vimrc" "${HOME}/.vimrc"
echo "[DONE] Copied vimrc to ~/.vimrc"

# dein/ ディレクトリをコピー
mkdir -p "${VIM_DIR}/dein"
cp -r "${SCRIPT_DIR}/dein/"* "${VIM_DIR}/dein/"
echo "[DONE] Copied dein/*.toml to ${VIM_DIR}/dein/"

# rc/ ディレクトリをコピー
mkdir -p "${VIM_DIR}/rc"
cp -r "${SCRIPT_DIR}/rc/"* "${VIM_DIR}/rc/"
echo "[DONE] Copied rc/*.vim to ${VIM_DIR}/rc/"

# ログインシェル設定ファイルを特定
case "${SHELL:-}" in
    *zsh)  SHELL_RC="${HOME}/.zshrc" ;;
    *bash)
        SHELL_RC="${HOME}/.bashrc"
        if [ ! -f "${SHELL_RC}" ] && [ -f "${HOME}/.bash_profile" ]; then
            SHELL_RC="${HOME}/.bash_profile"
        fi
        ;;
    *)     SHELL_RC="${HOME}/.profile" ;;
esac
if [ -f "${HOME}/.zshrc" ]; then
    SHELL_RC="${HOME}/.zshrc"
fi

# ripgrep / fzf の PATH 確認 (無ければ既知ディレクトリを探して追記)
for cmd in rg fzf; do
    if command -v "${cmd}" >/dev/null 2>&1; then
        continue
    fi
    found_dir=""
    for dir in /opt/homebrew/bin /usr/local/bin /home/linuxbrew/.linuxbrew/bin "${HOME}/.fzf/bin" "${HOME}/.cargo/bin" "${HOME}/.local/bin"; do
        if [ -x "${dir}/${cmd}" ]; then
            found_dir="${dir}"
            break
        fi
    done
    if [ -z "${found_dir}" ]; then
        echo "[WARN] ${cmd} が見つかりません (brew install fzf ripgrep / sudo apt install fzf ripgrep)"
        continue
    fi
    if ! grep -Fq "${found_dir}" "${SHELL_RC}" 2>/dev/null; then
        printf '\n# %s\nexport PATH="%s:$PATH"\n' "${cmd}" "${found_dir}" >> "${SHELL_RC}"
        echo "[ADDED] ${cmd} PATH (${found_dir}) -> ${SHELL_RC}"
    fi
    PATH="${found_dir}:${PATH}"
done

echo ""
echo "[INFO] プラグインのインストールはvim起動時に自動で行われます"
echo "[INFO] vim を起動してください"
