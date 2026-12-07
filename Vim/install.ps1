#
# Windows 用 Vim 設定 インストールスクリプト
#
# 前提条件:
#   - winget install Git.Git junegunn.fzf BurntSushi.ripgrep.MSVC
#

$ErrorActionPreference = 'Stop'

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$TargetHome = if (-not [string]::IsNullOrWhiteSpace($env:HOME)) { $env:HOME } else { $HOME }
$VimDir = Join-Path $TargetHome '.vim'
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)

# コピー先のみ改行コードを LF (UTF-8 BOM なし) に統一して保存
function Copy-FileAsLf {
    param(
        [Parameter(Mandatory = $true)][string]$SourcePath,
        [Parameter(Mandatory = $true)][string]$DestinationPath,
        [string]$AppendContent = ''
    )

    $destDir = Split-Path -Parent $DestinationPath
    if (-not (Test-Path -LiteralPath $destDir)) {
        New-Item -ItemType Directory -Path $destDir -Force | Out-Null
    }

    $content = [System.IO.File]::ReadAllText($SourcePath, [System.Text.Encoding]::UTF8)
    $lfContent = $content -replace "`r`n", "`n" -replace "`r", "`n"
    if (-not [string]::IsNullOrEmpty($AppendContent)) {
        $lfAppend = $AppendContent -replace "`r`n", "`n" -replace "`r", "`n"
        if ($lfContent.Length -gt 0 -and -not $lfContent.EndsWith("`n")) {
            $lfContent += "`n"
        }
        $lfContent += $lfAppend
    }
    [System.IO.File]::WriteAllText($DestinationPath, $lfContent, $Utf8NoBom)
}

# ディレクトリ配下のファイルを相対パス維持のまま LF 変換コピー
function Copy-DirectoryFilesAsLf {
    param(
        [Parameter(Mandatory = $true)][string]$SourceDir,
        [Parameter(Mandatory = $true)][string]$DestinationDir
    )

    if (-not (Test-Path -LiteralPath $DestinationDir)) {
        New-Item -ItemType Directory -Path $DestinationDir -Force | Out-Null
    }

    $basePath = (Resolve-Path -LiteralPath $SourceDir).Path.TrimEnd('\', '/')
    Get-ChildItem -LiteralPath $SourceDir -Recurse -File | ForEach-Object {
        $relativePath = $_.FullName.Substring($basePath.Length).TrimStart('\', '/')
        $destPath = Join-Path $DestinationDir $relativePath
        Copy-FileAsLf -SourcePath $_.FullName -DestinationPath $destPath
    }
}

# vimrc をホームディレクトリに _vimrc として上書きコピー (Windows CUI 向け TrueColor 設定を追記)
$WindowsVimrcExtra = @'

" ====================
" Windows CUI 向け TrueColor 有効化 (install.ps1 により追記)
" ====================
if !has('gui_running') && exists('+termguicolors')
    silent! set termguicolors
endif
'@ + "`n"

$DestVimrc = Join-Path $TargetHome '_vimrc'
Copy-FileAsLf -SourcePath (Join-Path $ScriptDir 'vimrc') -DestinationPath $DestVimrc -AppendContent $WindowsVimrcExtra
Write-Host "[DONE] Copied vimrc to $DestVimrc"

# dein/ ディレクトリを上書きコピー
$DestDeinDir = Join-Path $VimDir 'dein'
Copy-DirectoryFilesAsLf -SourceDir (Join-Path $ScriptDir 'dein') -DestinationDir $DestDeinDir
Write-Host "[DONE] Copied dein/*.toml to $DestDeinDir\"

# rc/ ディレクトリを上書きコピー
$DestRcDir = Join-Path $VimDir 'rc'
Copy-DirectoryFilesAsLf -SourceDir (Join-Path $ScriptDir 'rc') -DestinationDir $DestRcDir
Write-Host "[DONE] Copied rc/*.vim to $DestRcDir\"

Write-Host ''
Write-Host '[INFO] プラグインのインストールは vim 起動時に自動で行われます'
Write-Host '[INFO] vim (または gvim) を起動してください'
