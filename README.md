# Sacred 2 Remaster（聖域 2 復刻版）繁體中文補丁

本專案為 **Sacred 2 Remaster（聖域 2 復刻版）** 的**台灣正體中文（繁體中文）**在地化補丁，基於遊戲最新版本原檔結構重新建構，並附帶 Windows 一鍵安裝與還原工具。

> **對應遊戲版本**：
> - **官方版本／更新日期**：Steam 預設公開版 `Patch 7.1`（`2026-11-26` 更新）
> - **Steam App ID / 組建 ID（Build ID）**：`3906660` / `26790094`
> - **遊戲內部版本（`version.txt`）**：`CL22266_RelWithDebInfo`
> - **遊戲語言設定**：請將 Steam 遊戲語言保持為 **英文（English）**，本補丁會替換 `locale\en_UK` 與介面回退字型。

---

## ✨ 補丁特色

- **完整對應最新版語系結構（58,185 筆）**：以最新遊戲原版 `global.res`（`L10C` 格式）為基準重建 Huffman 壓縮語系檔，補齊遊戲近期更新新增的 **7 筆設定與戰鬥字串**（左／右搖桿死區、反轉水平／垂直視角、視角旋轉速度、未命中等），避免舊補丁遺漏新選項。
- **台灣正體用語校對**：採用 OpenCC `s2twp`（台灣正體與常用詞彙）搭配遊戲術語校對，並針對原本用於換行的字間空白採用「去空白斷詞轉換 → 原位還原空白」流程，兼顧詞彙精準度與對話框自動換行。
- **修正原補丁隱藏錯誤**：修正參考簡體補丁中 `DescriptionBonus.csv` 第 20 行鍵值誤植（`NAME_BON_EXTRA_DMG·` → `NAME_BON_EXTRA_DMG`），並完整轉換語音字幕尖括號內的動作描述（如 `<嘟噥>`、`<吶喊>`）。
- **零商業字型版權疑慮、體積輕量**：本儲存庫**不包含任何商業字型檔案**；執行一鍵安裝時會自動從您的 Windows 系統提取內建的**微軟正黑體（Microsoft JhengHei）**（繁體漢字 0 缺字），亦支援一鍵替換任一免費開源繁體字型。

---

## 🚀 一鍵安裝教學（推薦）

1. 前往右側 **[Releases](https://github.com/x11335252/Sacred2-Remaster-Traditional-Chinese/releases)** 頁面，下載最新版本的 `.zip` 懶人包並完整解壓縮。
2. 雙擊執行 **`一鍵安裝繁體中文.bat`**。
3. 腳本會自動完成以下作業：
   - 自動偵測 Steam 遊戲庫中的 `Sacred 2 Remaster` 安裝路徑（若找不到會跳出視窗讓您手動選取）。
   - 自動備份原始英文檔案至遊戲目錄下的 `_backup_orig_en_UK` 資料夾。
   - 自動從 Windows 系統提取內建的「微軟正黑體」轉為遊戲可用的 `.ttf` 字型（若您在 `custom_font` 資料夾放了自訂 `.ttf` 字型則優先採用）。
   - 套用所有繁體中文語系檔（`global.res` 與 7 個 `.csv`）及字型設定。
4. 啟動遊戲（請確認遊戲語言設定為 `English`）即可享受繁體中文介面！

---

## 🔤 更換其他免費開源繁體字型（選用）

本補丁不直接打包字型檔，預設會自動取用您電腦中的 Windows 微軟正黑體。  
如果您偏好古風楷書、宋體或其他風格，可自行從下方**官方免費開源字型（SIL OFL 授權）**連結下載：

| 字型名稱 | 風格說明 | 官方下載連結 | 建議選用檔案 |
| :--- | :--- | :--- | :--- |
| **霞鶩文楷 繁體中文版**<br>(`LXGW WenKai TC`) | 典雅手寫楷書，極具中世紀奇幻 RPG 氛圍 | [GitHub Releases](https://github.com/lxgw/LxgwWenkaiTC/releases) | `LXGWWenKaiTC-Regular.ttf` 或 `Medium.ttf` |
| **思源宋體 繁體中文**<br>(`Noto Serif TC`) | 典雅襯線明體，史詩奇幻質感佳 | [Google Fonts](https://fonts.google.com/noto/specimen/Noto+Serif+TC) / [GitHub](https://github.com/notofonts/noto-cjk/releases) | `static/` 內的 `Regular` 或 `Medium` `.ttf` |
| **思源黑體 繁體中文**<br>(`Noto Sans TC`) | 現代清晰無襯線體，長文閱讀最舒適 | [Google Fonts](https://fonts.google.com/noto/specimen/Noto+Sans+TC) / [GitHub](https://github.com/notofonts/noto-cjk/releases) | `static/` 內的 `Regular` 或 `Medium` `.ttf` |
| **台北黑體**<br>(`Taipei Sans TC Beta`) | 翰字鑄造以思源黑體調校之台灣繁體黑體 | [翰字鑄造官方下載頁](https://sites.google.com/view/jtfoundry/zh-tw/downloads) | `TaipeiSansTCBeta-Regular.ttf` |

> ⚠️ **注意**：下載字型時請選擇**靜態 `.ttf`**（如 `Regular.ttf`、`Medium.ttf`），避免使用檔名含 `-VF` 或 `VariableFont` 的可變字型，以免遊戲引擎預設以最細字重（Thin）渲染導致字體過細。

### 自訂字型套用步驟（3 步驟）

1. 從上方任一官方連結下載並解壓縮取得 `.ttf` 字型檔。
2. 將該 `.ttf` 檔案放進本補丁資料夾內的 **`custom_font\`** 資料夾（不需更改檔名，資料夾內保持一個 `.ttf` 即可）。
3. 重新雙擊執行 **`一鍵安裝繁體中文.bat`**，腳本便會自動套用您的自訂字型！

---

## 🛠️ 手動安裝方式

若您不透過腳本，亦可手動安裝：

1. 將本專案 `patch\locale\en_UK\` 內的所有檔案（`global.res`、7 個 `.csv`、`ListFontGroups.xml`）複製覆蓋至遊戲根目錄的 `locale\en_UK\`。
2. 準備一個支援繁體中文的靜態 `.ttf` 字型檔（可從上方開源字型連結下載），複製並重新命名為以下三個檔案：
   - `<遊戲目錄>\Remaster\ui\OpenSans.ttf`（復刻版 RmlUI 介面回退字型）
   - `<遊戲目錄>\locale\en_UK\SacredFont_01.ttf`（舊版介面標題字型）
   - `<遊戲目錄>\locale\en_UK\SacredFont_02.ttf`（舊版介面內文字型）
3. 視需要將 `locale\en_UK\ListFontGroups.xml` 內的字型名稱改為該字型的英文 Family Name。

---

## 🔄 還原英文原版

- **方式一（一鍵還原）**：直接雙擊執行 **`一鍵還原英文原版.bat`**，即會從 `_backup_orig_en_UK` 自動還原所有檔案。
- **方式二（Steam 驗證）**：在 Steam 收藏庫對 *Sacred 2 Remaster* 點擊右鍵 → **內容** → **已安裝檔案** → **驗證遊戲檔案的完整性**。

---

## 📁 檔案結構

```text
Sacred2-Remaster-Traditional-Chinese/
├── 一鍵安裝繁體中文.bat       # Windows 一鍵安裝入口
├── 一鍵還原英文原版.bat       # Windows 一鍵還原入口
├── custom_font/              # 放入任一靜態 .ttf 即可自訂字型
├── scripts/
│   ├── install.ps1           # 自動偵測路徑、備份原檔、提取字型並套用補丁
│   └── uninstall.ps1         # 還原備份與清理補丁字型
└── patch/
    └── locale/
        └── en_UK/
            ├── global.res              # 繁體中文主語系檔（58,185 筆，L10C 格式）
            ├── AppendBonus.csv         # 物品詞綴繁體檔（UTF-16 LE）
            ├── AppendMaterial.csv
            ├── AppendRare.csv
            ├── DescriptionBonus.csv    # 已修正原補丁第 20 行鍵值誤植
            ├── DescriptionMaterial.csv
            ├── DescriptionRare.csv
            ├── Itemnames.csv
            └── ListFontGroups.xml
```

---

## 📝 致謝與聲明

- 翻譯底本參考自遊俠網社群簡體中文漢化補丁（原始來源：[遊俠網《聖域 2 重置版》簡體中文漢化補丁](https://patch.ali213.net/showpatch/298405.html)），感謝原漢化團隊的貢獻；本專案在此基礎上經 OpenCC `s2twp` 繁體化、台灣遊戲用語校對，並依 `Sacred 2 Remaster` 最新版本原檔結構重建與補譯。
- 本專案僅提供非營利社群繁體中文化補丁與安裝腳本，遊戲本體與所有原始素材之著作權皆歸原開發商與發行商所有。
- 若在遊戲中發現任何翻譯錯誤、遺漏或新版更新相容性問題，歡迎至 [Issues](https://github.com/x11335252/Sacred2-Remaster-Traditional-Chinese/issues) 回報！
