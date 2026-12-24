param(
    [string]$GamePath = ""
)

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "  Sacred 2 Remaster（聖域 2 復刻版）繁體中文補丁 一鍵安裝程式" -ForegroundColor Cyan
Write-Host "  對應遊戲版本：CL22266_RelWithDebInfo（台灣正體中文）" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host ""

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$RepoRoot = Split-Path -Parent $ScriptDir
$PatchLocaleDir = Join-Path $RepoRoot "patch\locale\en_UK"
$CustomFontDir = Join-Path $RepoRoot "custom_font"

if (-not (Test-Path -LiteralPath (Join-Path $PatchLocaleDir "global.res"))) {
    Write-Host "[錯誤] 找不到補丁檔案：$PatchLocaleDir\global.res" -ForegroundColor Red
    Write-Host "請確認您已完整解壓縮整個補丁資料夾，而非在壓縮檔內直接執行。" -ForegroundColor Yellow
    exit 1
}

# 自動偵測 Steam 遊戲安裝路徑
function Find-Sacred2RemasterPath {
    $candidates = New-Object System.Collections.Generic.List[string]

    # 1. 從 Windows 登錄檔尋找 Steam 安裝目錄與所有 Steam 遊戲庫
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

    # 2. 掃描常見磁碟機路徑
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

# 彈出資料夾選擇視窗讓玩家手動指定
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

# 內嵌 C# 工具：將 Windows TrueType Collection (.ttc) 拆出標準獨立 .ttf 檔
Add-Type -TypeDefinition @"
using System;
using System.IO;
using System.Collections.Generic;

public static class TtcExtractor {
    private static ushort ReadUInt16BE(byte[] b, int o) {
        return (ushort)((b[o] << 8) | b[o + 1]);
    }
    private static uint ReadUInt32BE(byte[] b, int o) {
        return ((uint)b[o] << 24) | ((uint)b[o + 1] << 16) | ((uint)b[o + 2] << 8) | b[o + 3];
    }
    private static void WriteUInt16BE(Stream s, ushort v) {
        s.WriteByte((byte)(v >> 8));
        s.WriteByte((byte)(v & 0xFF));
    }
    private static void WriteUInt32BE(Stream s, uint v) {
        s.WriteByte((byte)(v >> 24));
        s.WriteByte((byte)((v >> 16) & 0xFF));
        s.WriteByte((byte)((v >> 8) & 0xFF));
        s.WriteByte((byte)(v & 0xFF));
    }

    public static void ExtractFirstFont(string ttcPath, string outTtfPath) {
        byte[] data = File.ReadAllBytes(ttcPath);
        if (data.Length < 16 || data[0] != 't' || data[1] != 't' || data[2] != 'c' || data[3] != 'f') {
            throw new InvalidDataException("Not a valid TTC file: " + ttcPath);
        }
        uint fontOffset = ReadUInt32BE(data, 12);
        uint sfntVer = ReadUInt32BE(data, (int)fontOffset);
        ushort numTables = ReadUInt16BE(data, (int)fontOffset + 4);
        ushort searchRange = ReadUInt16BE(data, (int)fontOffset + 6);
        ushort entrySelector = ReadUInt16BE(data, (int)fontOffset + 8);
        ushort rangeShift = ReadUInt16BE(data, (int)fontOffset + 10);

        var tables = new List<Tuple<byte[], uint, uint, uint>>();
        int recOff = (int)fontOffset + 12;
        for (int i = 0; i < numTables; i++) {
            byte[] tag = new byte[4];
            Buffer.BlockCopy(data, recOff + i * 16, tag, 0, 4);
            uint checksum = ReadUInt32BE(data, recOff + i * 16 + 4);
            uint offset = ReadUInt32BE(data, recOff + i * 16 + 8);
            uint length = ReadUInt32BE(data, recOff + i * 16 + 12);
            tables.Add(Tuple.Create(tag, checksum, offset, length));
        }

        string outDir = Path.GetDirectoryName(outTtfPath);
        if (!string.IsNullOrEmpty(outDir)) Directory.CreateDirectory(outDir);

        using (var fs = new FileStream(outTtfPath, FileMode.Create, FileAccess.Write)) {
            WriteUInt32BE(fs, sfntVer);
            WriteUInt16BE(fs, numTables);
            WriteUInt16BE(fs, searchRange);
            WriteUInt16BE(fs, entrySelector);
            WriteUInt16BE(fs, rangeShift);

            uint curOff = (uint)(12 + numTables * 16);
            foreach (var t in tables) {
                fs.Write(t.Item1, 0, 4);
                WriteUInt32BE(fs, t.Item2);
                WriteUInt32BE(fs, curOff);
                WriteUInt32BE(fs, t.Item4);
                uint pad = (4 - (t.Item4 % 4)) % 4;
                curOff += t.Item4 + pad;
            }
            foreach (var t in tables) {
                fs.Write(data, (int)t.Item3, (int)t.Item4);
                uint pad = (4 - (t.Item4 % 4)) % 4;
                for (uint p = 0; p < pad; p++) fs.WriteByte(0);
            }
        }
    }
}
"@

# 讀取字型內部英文名稱（用於 ListFontGroups.xml）
function Get-FontInternalName([string]$ttfPath) {
    Add-Type -AssemblyName PresentationCore
    $gt = New-Object System.Windows.Media.GlyphTypeface((New-Object System.Uri($ttfPath)))
    $enCulture = [System.Globalization.CultureInfo]::GetCultureInfo("en-US")
    if ($gt.FamilyNames.ContainsKey($enCulture)) {
        return $gt.FamilyNames[$enCulture]
    }
    foreach ($val in $gt.FamilyNames.Values) {
        return $val
    }
    return "Microsoft JhengHei"
}

# 步驟 1：定位遊戲資料夾
if ([string]::IsNullOrWhiteSpace($GamePath)) {
    Write-Host "[1/4] 正在自動偵測 Sacred 2 Remaster 遊戲路徑..." -ForegroundColor White
    $GamePath = Find-Sacred2RemasterPath
    if (-not $GamePath) {
        Write-Host "      未能自動找到遊戲路徑，請於視窗中手動選擇遊戲根目錄。" -ForegroundColor Yellow
        $GamePath = Select-GameFolderDialog
    }
}

if ([string]::IsNullOrWhiteSpace($GamePath) -or -not (Test-Path -LiteralPath (Join-Path $GamePath "sacred2.exe"))) {
    Write-Host "[錯誤] 無效的遊戲目錄（找不到 sacred2.exe）：$GamePath" -ForegroundColor Red
    exit 1
}

Write-Host "      已鎖定遊戲路徑：$GamePath" -ForegroundColor Green

$verFile = Join-Path $GamePath "version.txt"
if (Test-Path -LiteralPath $verFile) {
    $gameVer = (Get-Content -LiteralPath $verFile -Raw).Trim()
    Write-Host "      偵測遊戲版本：$gameVer" -ForegroundColor Gray
    if ($gameVer -ne "CL22266_RelWithDebInfo") {
        Write-Host "      [提醒] 本補丁對應 CL22266_RelWithDebInfo，若遊戲已更新更高版本，請確認是否正常顯示。" -ForegroundColor Yellow
    }
}

# 步驟 2：備份原始英文檔案（若尚未建立備份）
$BackupDir = Join-Path $GamePath "_backup_orig_en_UK"
$FilesToBackup = @(
    "locale\en_UK\AppendBonus.csv",
    "locale\en_UK\AppendMaterial.csv",
    "locale\en_UK\AppendRare.csv",
    "locale\en_UK\DescriptionBonus.csv",
    "locale\en_UK\DescriptionMaterial.csv",
    "locale\en_UK\DescriptionRare.csv",
    "locale\en_UK\global.res",
    "locale\en_UK\Itemnames.csv",
    "locale\en_UK\ListFontGroups.xml",
    "Remaster\ui\OpenSans.ttf"
)

Write-Host "[2/4] 檢查並備份原始遊戲檔案..." -ForegroundColor White
if (-not (Test-Path -LiteralPath $BackupDir)) {
    foreach ($rel in $FilesToBackup) {
        $src = Join-Path $GamePath $rel
        if (Test-Path -LiteralPath $src) {
            $dst = Join-Path $BackupDir $rel
            $dstDir = Split-Path -Parent $dst
            if (-not (Test-Path -LiteralPath $dstDir)) {
                New-Item -ItemType Directory -Path $dstDir -Force | Out-Null
            }
            Copy-Item -LiteralPath $src -Destination $dst -Force
        }
    }
    Write-Host "      已備份原始檔案至：$BackupDir" -ForegroundColor Green
} else {
    Write-Host "      已存在原版備份（_backup_orig_en_UK），保留原備份不覆蓋。" -ForegroundColor Gray
}

# 步驟 3：準備繁體中文字型（優先使用 custom_font 內的 .ttf，否則自動提取 Windows 微軟正黑體）
Write-Host "[3/4] 準備繁體中文字型..." -ForegroundColor White
$GameUiFont = Join-Path $GamePath "Remaster\ui\OpenSans.ttf"
$GameLegacyFont1 = Join-Path $GamePath "locale\en_UK\SacredFont_01.ttf"
$GameLegacyFont2 = Join-Path $GamePath "locale\en_UK\SacredFont_02.ttf"

$customTtf = $null
if (Test-Path -LiteralPath $CustomFontDir) {
    $customTtf = Get-ChildItem -LiteralPath $CustomFontDir -File -Filter "*.ttf" | Select-Object -First 1
}

if ($customTtf) {
    Write-Host "      偵測到自訂字型：$($customTtf.Name)，優先套用此字型！" -ForegroundColor Green
    Copy-Item -LiteralPath $customTtf.FullName -Destination $GameUiFont -Force
    Copy-Item -LiteralPath $customTtf.FullName -Destination $GameLegacyFont1 -Force
    Copy-Item -LiteralPath $customTtf.FullName -Destination $GameLegacyFont2 -Force
} else {
    $winFonts = Join-Path $env:WINDIR "Fonts"
    $msjhPath = Join-Path $winFonts "msjh.ttc"
    $msyhPath = Join-Path $winFonts "msyh.ttc"
    $kaiuPath = Join-Path $winFonts "kaiu.ttf"

    if (Test-Path -LiteralPath $msjhPath) {
        Write-Host "      自動從 Windows 系統提取「微軟正黑體（msjh.ttc）」..." -ForegroundColor Green
        [TtcExtractor]::ExtractFirstFont($msjhPath, $GameUiFont)
        Copy-Item -LiteralPath $GameUiFont -Destination $GameLegacyFont1 -Force
        Copy-Item -LiteralPath $GameUiFont -Destination $GameLegacyFont2 -Force
    } elseif (Test-Path -LiteralPath $kaiuPath) {
        Write-Host "      未找到微軟正黑體，改用 Windows 內建「標楷體（kaiu.ttf）」..." -ForegroundColor Yellow
        Copy-Item -LiteralPath $kaiuPath -Destination $GameUiFont -Force
        Copy-Item -LiteralPath $kaiuPath -Destination $GameLegacyFont1 -Force
        Copy-Item -LiteralPath $kaiuPath -Destination $GameLegacyFont2 -Force
    } elseif (Test-Path -LiteralPath $msyhPath) {
        Write-Host "      未找到微軟正黑體，改為提取 Windows 內建「微軟雅黑（msyh.ttc）」..." -ForegroundColor Yellow
        [TtcExtractor]::ExtractFirstFont($msyhPath, $GameUiFont)
        Copy-Item -LiteralPath $GameUiFont -Destination $GameLegacyFont1 -Force
        Copy-Item -LiteralPath $GameUiFont -Destination $GameLegacyFont2 -Force
    } else {
        Write-Host "[錯誤] 您的系統中未找到微軟正黑體（msjh.ttc）或其他可用中文字型。" -ForegroundColor Red
        Write-Host "請參考 README.md 下載免費開源繁體字型（如霞鶩文楷 TC、思源黑體 TC），將 .ttf 放入 custom_font 資料夾後重新執行本腳本。" -ForegroundColor Yellow
        exit 1
    }
}

$fontInternalName = Get-FontInternalName $GameUiFont
Write-Host "      字型驗證通過，內部名稱：$fontInternalName" -ForegroundColor Gray

# 步驟 4：安裝繁體中文語系檔與 ListFontGroups.xml
Write-Host "[4/4] 安裝繁體中文語系檔案..." -ForegroundColor White
$GameLocaleDir = Join-Path $GamePath "locale\en_UK"
Get-ChildItem -LiteralPath $PatchLocaleDir -File | Where-Object { $_.Name -ne "ListFontGroups.xml" } | ForEach-Object {
    Copy-Item -LiteralPath $_.FullName -Destination (Join-Path $GameLocaleDir $_.Name) -Force
}

# 寫入對應字型名稱的 ListFontGroups.xml（UTF-8 無 BOM）
$xmlContent = @"
<?xml version="1.0" encoding="utf-8" ?>

<suixml version="0.0.1.0">

	<!-- the Name-Attribute must be the internal font name -->
	
	<Fonts>
    <Font Name="$fontInternalName" File="SacredFont_01.ttf"/> 
    <Font Name="$fontInternalName" File="SacredFont_02.ttf"/>
  </Fonts>

	<!-- here you can use symbolic/aliased names for fonts -->
	
	<FontGroups>
    <FontGroup Name="CaptionFontGroup">
      "$fontInternalName"
    </FontGroup>
    <FontGroup Name="TextFontGroup">
      "$fontInternalName"
    </FontGroup>
	</FontGroups>

</suixml>
"@
[System.IO.File]::WriteAllText((Join-Path $GameLocaleDir "ListFontGroups.xml"), $xmlContent, (New-Object System.Text.UTF8Encoding($false)))

Write-Host ""
Write-Host "============================================================" -ForegroundColor Green
Write-Host "  繁體中文補丁安裝完成！" -ForegroundColor Green
Write-Host "  1. 請確認 Steam 遊戲語言設定為「英文（English）」即可顯示繁體中文。" -ForegroundColor White
Write-Host "  2. 如欲更換字型，將任一 .ttf 放入 custom_font 資料夾後重跑本腳本即可。" -ForegroundColor White
Write-Host "  3. 如欲還原英文原版，執行「一鍵還原英文原版.bat」即可。" -ForegroundColor White
Write-Host "============================================================" -ForegroundColor Green
