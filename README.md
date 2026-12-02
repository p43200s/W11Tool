# W11Tool — Windows 11 裝機工具箱

專為 Windows 11 設計的模組化裝機與系統維護工具箱。採用「設定檔驅動 (`config.psd1`) + 模組化 PowerShell」架構，整合了常用軟體批次安裝、系統登錄檔調校、Office 客製化部署、免安裝工具管理中心以及系統硬體即時監控，並支援打包為單一 `.bat` 或 `.ps1` 執行檔隨身攜帶。

> ⚠️ **免責聲明**：本工具箱包含系統登錄檔修改、Defender 即時保護切換、第三方線上調校腳本呼叫與 KMS 啟動等功能，請在了解各項功能用途的前提下使用，建議於全新系統部署或測試環境中操作。

## ✨ 核心功能亮點

- **🖥️ 無閃爍游標互動 TUI 引擎**
  - 全介面採用局部重繪技術，支援四向方向鍵 (`↑↓←→`) 移動游標、`Enter` / `Space` 確認與勾選、`Esc` 返回，並於畫面底部即時顯示當前項目的詳細中文說明。
  - 內建游標互動式確認對話框（支援方向鍵、`Tab` 或 `Y`/`N` 快速選擇），操作直覺流暢。
- **📊 即時硬體與安全狀態儀表板**
  - 啟動時直接讀取系統登錄檔快速偵測並顯示 CPU、主機板廠牌型號、記憶體容量、Windows 11 版本建置編號與網路連線狀態。
  - 主選單內建 **Windows 安全性「即時保護」** 狀態顯示（`[ 啟動 ]` / `[ 關閉 ]`），支援按 `R` 快速切換開關。
- **📦 WinGet 常用與內建軟體批次安裝**
  - 自動掃描本機已安裝狀態，在雙欄選單中標註 `[已裝]` 並自動跳過重複安裝。
  - 支援方向鍵瀏覽、空白鍵 (`Space`) 跨頁多選勾選 (`[○]`)、按 `Tab` 一鍵跳轉至底部執行批次安裝，並內建雜湊驗證異常 (`Hash Mismatch`) 自動重試機制。
  - 內建 **`[N]` NVCleanstall 選項中文對照表**，可一鍵開啟深色主題 HTML 速查網頁，方便並排對照驅動元件與進階微調說明。
  - 內建 WinGet 環境異常自動修復（重新註冊 App Installer 與重置來源）。
- **🧰 免安裝工具管理中心（GitHub Releases + 官網直連 + 斷線續傳）**
  - 支援追蹤 **GitHub Releases**、**官網直連網址 (`DirectUrl`)** 與 **Scoop Manifest (`.json`)** 載點，涵蓋 `.zip` 自動解壓、`.exe` / `.bat` / `.cmd` / `.ps1` 單一執行檔部署，以及 `.jar` Java 程式自動產生雙擊啟動腳本 (`啟動_<工具名稱>.bat`)。
  - 內建 **HTTP Range 斷線續傳引擎**（`.part` 暫存檔）、ZIP 檔頭完整性驗證，以及即時進度條與傳輸速度顯示，網路中斷後重新執行可接續下載。
  - 自動部署至 `C:\Tools\<工具名稱>` 並記錄本地版本狀態 (`installed.json`)，支援 30 分鐘 API 快取防限流、版本比對更新與 `Delete` 鍵單筆/批次移除。
- **🛠️ 系統調校與註冊表管理**
  - 滑鼠右鍵快顯功能表「傳統單層（支援 Win11 26H2）」或「新版雙層」一鍵切換。
  - 啟用隱藏的「終極效能」電源計畫。
  - 徹底移除 Xbox Game Bar 並修復 `ms-gamebar` 系統協定關聯錯誤。
- **📄 Office 自動化部署與元件精簡**
  - 自動從微軟官網取得最新版 Office Deployment Tool (ODT)，一鍵部署 Office 2024 Standard、Office 365 Home / Business。
  - 支援針對已安裝的 Office 進行元件精簡（移除 OneDrive、Teams、Outlook 等非必要元件）與自動 KMS 連線啟動。
- **🌐 線上工具庫整合**
  - 集中管理並即時拉取執行知名的開源 Windows 維護腳本（如 MAS、Win11Debloat、Chris Titus Tech's Windows Utility）。

## 🚀 快速開始

### 方式一：下載單一封裝檔（推薦一般使用者）
1. 前往本專案的 [Releases](../../releases) 頁面，下載最新版的 `W11Tool_x.x.x.bat`。
2. 雙擊執行該檔案（程式會自動請求系統管理員權限）。

### 方式二：遠端指令一鍵執行（適合已開啟「智慧型應用程式控制」的電腦）
若目標電腦開啟了 Windows 11「智慧型應用程式控制 (Smart App Control)」導致無法直接雙擊執行本機下載的 `.bat` 檔，可直接從記憶體載入執行：
1. 在開始功能表搜尋「終端機」或「PowerShell」，點擊右鍵選擇 **「以系統管理員身分執行」**。
2. 貼上並執行以下指令即可直接啟動：
  ```powershell
  [Text.Encoding]::UTF8.GetString((iwr "https://github.com/p43200s/W11Tool/releases/latest/download/W11Tool.ps1" -UseBasicParsing).RawContentStream.ToArray()).TrimStart([char]0xFEFF) | iex
  ```

### 方式三：使用原始碼執行（推薦開發者）
1. Clone 本儲存庫：
  ```bash
  git clone https://github.com/p43200s/W11Tool
  cd W11Tool
  ```
2. 雙擊執行根目錄下的 `start.bat` 即可自動提權並開啟主選單。

## 📁 目錄結構說明

```text
W11Tool/
├── _src/
│   ├── app_office.ps1            # ODT 自動下載、XML 生成與 Office 部署/精簡/啟動模組
│   ├── app_online.ps1            # 線上 PowerShell 工具即時載入執行模組
│   ├── app_ptmc.ps1              # 免安裝工具管理中心（GitHub/官網直連/Scoop 解析與 JAR 啟動器）
│   ├── app_software.ps1          # WinGet 軟體雙欄多選安裝與全機更新模組
│   ├── app_tweaks.ps1            # 系統登錄檔調校、電源計畫、Game Bar 移除與 Defender 控制
│   ├── config.psd1               # 中央設定檔（軟體清單、免安裝工具、線上工具、KMS 清單）
│   ├── core_downloader.psm1      # 共用下載引擎（支援 HTTP Range 斷線續傳與進度條顯示）
│   ├── core_github_api.psm1      # 共用 GitHub Releases API 查詢、Token 驗證與速率限制處理
│   ├── core_menu.ps1             # 主程式進入點、系統狀態儀表板與全域錯誤紀錄
│   ├── core_updater.ps1          # 工具箱自動版本更新檢查（24 小時冷卻快取）與下載模組
│   ├── core_utils.psm1           # 核心工具函式（登錄檔硬體資訊快取、網路檢測、WinGet 修復）
│   ├── dev_build.ps1             # 打包腳本：動態組裝所有模組為 Polyglot 單一 .bat 與 .ps1 執行檔
│   ├── dev_code_dump.ps1         # 開發輔助：匯出目錄樹與完整原始碼快照（自動排除打包產物）
│   ├── ug_nvc.ps1                # NVCleanstall 選項中文速查表（深色主題 HTML 輕量版）
│   ├── ui_core.psm1              # 終端機基礎排版、全形/半形字寬計算、頁首元件與游標確認框
│   ├── ui_cursor_menu.psm1       # 單選游標選單引擎（支援方向鍵移動與多位數快捷鍵直達）
│   └── ui_multiselect_menu.psm1  # 雙區多選分頁引擎（支援雙欄網格與單欄明細模式）
└── start.bat                     # 開發模式啟動入口（自動 UTF-8 編碼與 UAC 提權）
```

## ⚙️ 自訂擴充教學

所有清單皆集中於 `_src/config.psd1`，無需修改主程式邏輯即可自由擴充：

### 1. 新增 WinGet 常用軟體
在 `SoftwareList` 中加入套件資訊（支援 `winget` 與 `msstore` 來源）：
```powershell
@{ Cat = "開發"; Name = "Git"; Id = "Git.Git"; Src = "winget"; Desc = "分散式版本控制系統" }
```

### 2. 新增免安裝追蹤工具
在 `PortableTools` 中填入 GitHub 倉庫資訊，或使用 `DirectUrl` 指定官網直連網址 / Scoop Manifest：
```powershell
# 方式 A：GitHub Releases 追蹤
@{
    Name    = "7-Zip ZS"
    Repo    = "mcmilk/7-Zip-zstd"
    Tag     = ""                  # 留空代表自動抓取 Latest Release
    Pattern = "*x64.exe"
    Desc    = "支援 Zstandard 演算法的 7-Zip 分支版"
}

# 方式 B：官網直連或 Scoop Manifest (.json)
@{
    Name      = "JoyToKey"
    DirectUrl = "https://joytokey.net/download/JoyToKey_en.zip"
    Folder    = "JoyToKey"
    Desc      = "遊戲手把按鍵與搖桿模擬鍵盤滑鼠輸入工具 (免安裝版)"
}
```
> 💡 **提示**：若頻繁查詢 GitHub API 遇到速率限制 (Rate Limit)，可在系統環境變數中設定 `GITHUB_TOKEN` 以提高請求上限。

## 📋 系統需求

- **作業系統**：Windows 11（亦相容於多數 Windows 10 環境）
- **執行環境**：內建 Windows PowerShell 5.1+ 與 `winget`（應用程式安裝程式）
- **權限需求**：需以**系統管理員身分**執行（啟動器會自動觸發 UAC 提權）

## 🤖 AI 輔助開發聲明

- 本專案的架構設計、程式碼撰寫與文件維護，大多數由 AI 輔助生成，並經人工審查與實機測試驗證。
- 若在使用過程中發現任何非預期行為或潛在問題，歡迎透過 [Issues](../../issues) 回報與交流。

## 📄 授權條款

本專案採用 [MIT License](LICENSE) 授權。