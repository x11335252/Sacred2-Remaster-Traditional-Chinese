param(
    [string]$GamePath = ""
)

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "  Sacred 2 Remaster（聖域 2 復刻版）還原英文原版工具" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host ""

function Find-Sacred2RemasterPath {
    $candidates = New-Object System.Collections.Generic.List[string]
    $steamPaths = @()
    foreach ($regPath in @(
        "HKCU:\Software\Valve\Steam",
        "HKLM:\SOFTWARE\WOW6432Node\Valve\Steam",
        "HKLM:\SOFTWARE\Valve\Steam"
    )) {
        try {
            $item = Get-ItemProperty -Path $regPath -ErrorAction SilentlyContinue
            if ($item.SteamPath) { $steamPaths += $item.SteamPath }
            if ($item.InstallPath) { $steamPaths += $item.InstallPath }
        } catch {}
    }

    foreach ($sp in ($steamPaths | Select-Object -Unique)) {
        $normSp = $sp -replace '/', '\'
        $candidates.Add((Join-Path $normSp "steamapps\common\Sacred 2 Remaster"))
        $vdfPath = Join-Path $normSp "steamapps\libraryfolders.vdf"
        if (Test-Path -LiteralPath $vdfPath) {
            try {
                $vdfContent = Get-Content -LiteralPath $vdfPath -Raw -Encoding UTF8
                $matches = [regex]::Matches($vdfContent, '"path"\s+"([^"]+)"')
                foreach ($m in $matches) {
                    $libPath = $m.Groups[1].Value -replace '\\\\', '\'
                    $candidates.Add((Join-Path $libPath "steamapps\common\Sacred 2 Remaster"))
                }
            } catch {}
        }
    }

    foreach ($drive in @("C", "D", "E", "F", "G")) {
        $candidates.Add("${drive}:\SteamLibrary\steamapps\common\Sacred 2 Remaster")
        $candidates.Add("${drive}:\Program Files (x86)\Steam\steamapps\common\Sacred 2 Remaster")
        $candidates.Add("${drive}:\Steam\steamapps\common\Sacred 2 Remaster")
    }

    foreach ($dir in ($candidates | Select-Object -Unique)) {
        if (Test-Path -LiteralPath (Join-Path $dir "sacred2.exe")) {
            return $dir
        }
    }
    return $null
}

function Select-GameFolderDialog {
    Add-Type -AssemblyName System.Windows.Forms
    $dialog = New-Object System.Windows.Forms.FolderBrowserDialog
    $dialog.Description = "請選擇 Sacred 2 Remaster 遊戲根目錄（內含 sacred2.exe）"
    $dialog.ShowNewFolderButton = $false
    if ($dialog.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        return $dialog.SelectedPath
    }
    return $null
}

if ([string]::IsNullOrWhiteSpace($GamePath)) {
    $GamePath = Find-Sacred2RemasterPath
    if (-not $GamePath) {
        $GamePath = Select-GameFolderDialog
    }
}

if ([string]::IsNullOrWhiteSpace($GamePath) -or -not (Test-Path -LiteralPath (Join-Path $GamePath "sacred2.exe"))) {
    Write-Host "[錯誤] 找不到有效的 Sacred 2 Remaster 遊戲目錄。" -ForegroundColor Red
    exit 1
}

$BackupDir = Join-Path $GamePath "_backup_orig_en_UK"
if (-not (Test-Path -LiteralPath $BackupDir)) {
    Write-Host "[提示] 找不到自動備份資料夾（_backup_orig_en_UK）。" -ForegroundColor Yellow
    Write-Host "您可以直接在 Steam 遊戲庫對 Sacred 2 Remaster 點擊右鍵 -> 內容 -> 已安裝檔案 -> 驗證遊戲檔案完整性即可還原。" -ForegroundColor White
    exit 1
}

Write-Host "正在從備份還原原始檔案：$BackupDir" -ForegroundColor White
Get-ChildItem -LiteralPath $BackupDir -Recurse -File | ForEach-Object {
    $rel = $_.FullName.Substring($BackupDir.Length + 1)
    $dst = Join-Path $GamePath $rel
    Copy-Item -LiteralPath $_.FullName -Destination $dst -Force
    Write-Host "  已還原：$rel" -ForegroundColor Gray
}

foreach ($extra in @("locale\en_UK\SacredFont_01.ttf", "locale\en_UK\SacredFont_02.ttf")) {
    $p = Join-Path $GamePath $extra
    if (Test-Path -LiteralPath $p) {
        Remove-Item -LiteralPath $p -Force
        Write-Host "  已移除新增字型：$extra" -ForegroundColor Gray
    }
}

Write-Host ""
Write-Host "還原英文原版完成！" -ForegroundColor Green
