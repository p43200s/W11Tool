# 更新日誌

## [0.4.1] - 2026-12-02

### 新增

- 免安裝工具管理中心升級 (`_src/app_ptmc.ps1` / `_src/config.psd1`)：
  - 原 `app_github.ps1` 正式升級為「免安裝工具管理中心」(`app_ptmc.ps1`)，設定檔項目由 `GitHubList` 擴充為 `PortableTools`，除支援 GitHub Releases API 追蹤外，新增支援 **官網直連網址 (`DirectUrl`)**、**Scoop Manifest (`.json`)** 解析與網頁轉跳連結自動探測。
  - 支援 `.jar` Java 執行檔下載部署，並自動搜尋 `C:\Tools` 下的免安裝 JDK/JRE（優先匹配 `temurin21-binaries`）或系統 `javaw.exe`，自動產生無 BOM UTF-8 編碼的雙擊啟動腳本 (`啟動_<工具名稱>.bat`)。
  - 新增 ZIP 檔頭驗證 (`Test-ValidZipHeader`)，若抓到網站轉跳 HTML 頁面而非有效壓縮檔會自動刪除並提示錯誤，避免解壓失敗。
  - 新增 `Pandoc`、`ReNamer`、`JoyToKey`、`OpenJDK 21 (Temurin JRE)`、`JDownloader 2` 與 `MegaBasterd` 免安裝工具追蹤項目；同步於 `SoftwareList` 新增 `Sigil` 電子書編輯器。
- 游標互動式確認對話框 (`_src/ui_core.psm1`)：新增 `Confirm-CursorYesNo` 元件，支援方向鍵 / `Tab` 切換 `[ 是 ]` / `[ 否 ]` 或 `Y` / `N` / `Esc` 快速選擇，套用至工具箱自我更新提示、免安裝工具覆蓋與批次移除確認流程。

### 調整

- TUI 引擎模組化拆解與輕量化 (`_src/ui_core.psm1` / `_src/ui_cursor_menu.psm1` / `_src/ui_multiselect_menu.psm1`)：
  - 將原本單一肥大的 `ui_engine.psm1` 拆分為基礎排版 (`ui_core.psm1`)、單選游標選單 (`ui_cursor_menu.psm1`) 與雙區多選分頁引擎 (`ui_multiselect_menu.psm1`) 三個獨立模組，並在多選引擎加入 `$formatCache` 格式化結果快取以減少翻頁重繪開銷。
  - 移除 Win32 `imm32.dll` 內嵌 C# 編譯 (`WinToolImeHelper`) 與 `H` 鍵列表展開模式，降低啟動時的 C# 編譯延遲與程式碼複雜度；「常用工具安裝」每頁顯示數由 `24` 提升至 `30` 項，「免安裝工具管理中心」調整為單頁顯示 `12` 項。
  - 免安裝工具管理中心的移除熱鍵由 `D` 調整為 `Delete` 鍵，支援在已勾選多筆項目時直接按 `Delete` 觸發批次移除確認。
- 主選單與系統狀態檢測加速 (`_src/core_menu.ps1` / `_src/core_utils.psm1` / `_src/app_tweaks.ps1` / `_src/core_updater.ps1`)：
  - 將「Windows 安全性即時保護」改為獨立主選單項目（快捷鍵 `R`），右側即時顯示 `[ 啟動 ]` 或 `[ 關閉 ]` 狀態標籤；並改為直接讀取登錄檔 `DisableRealtimeMonitoring` 判斷狀態，免除呼叫 `Get-MpComputerStatus` 造成的啟動延遲。
  - `Get-SystemSummary` 的 CPU 與主機板型號改為直接讀取 `HKLM:\HARDWARE\DESCRIPTION\System` 登錄檔，免除 WMI 查詢開銷；網路連線檢測簡化為單一快速探測 (`8.8.8.8:53`，逾時 `800ms`)。
  - 自動更新檢查 (`Invoke-SelfUpdateCheck`) 新增 24 小時冷卻快取 (`%TEMP%\W11Tool_UpdateCheck.txt`)，避免每次啟動工具箱都重複請求 GitHub API。
- NVCleanstall 對照表改採輕量 HTML 視窗 (`_src/ug_nvc.ps1`)：由原 `ui_guides.ps1` 的 WPF XAML 改為產生本機深色主題 HTML 頁面並以預設瀏覽器開啟，免除載入 `PresentationFramework` 龐大組件的記憶體與啟動負擔。
- 重構組裝打包與錯誤紀錄機制 (`_src/dev_build.ps1` / `_src/core_menu.ps1` / `start.bat`)：
  - `dev_build.ps1` 改採純文字區塊合併組裝 `.psm1` 模組（不再將模組轉為 Base64 字串執行），並將設定檔統一更名為 `_src/config.psd1`。
  - `core_menu.ps1` 新增頂層全域錯誤攔截，發生嚴重例外時自動將錯誤訊息、行號與堆疊追蹤寫入根目錄的 `error_debug.log`。

## [0.4.0] - 2026-12-01

### 新增

- 無閃爍終端機游標互動與雙區多選 UI 引擎 (`_src/ui_engine.psm1`)：
  - 全面取代傳統輸入編號的操作模式，改為基於 `[Console]::SetCursorPosition` 局部重繪的無閃爍互動介面：
    - 單選游標選單 (`Invoke-CursorMenu`)：套用至主選單、系統調校、Office 部署與線上工具庫，支援 `↑` / `↓` 方向鍵移動游標 `▶`、`Enter` 執行、`Esc` / `0` 返回、單鍵與多位數快捷鍵直達（如連按 `99`），以及按 `H` 切換列表右側說明展開/收合。
    - 雙區多選分頁引擎 (`Invoke-MultiSelectMenu`)：套用至「常用與內建軟體安裝」（`DoubleColumn` 雙欄網格）與「GitHub 專案管理中心」（`SingleColumnDetail` 明細清單），支援四向方向鍵移動、`Space` / `Enter` 切換勾選狀態 `[○]`、`Tab` 鍵於清單區與底部動作按鈕區之間快跳、`PageUp` / `PageDown` 跨頁保留已勾選項目，以及未勾選時直接按 `D` 刪除游標所在的 GitHub 專案。
  - 內建終端機輸入法自動控制 (`WinToolImeHelper`)：透過 `imm32.dll` 與 `GetAsyncKeyState` 在進入選單時自動切換為英文模式，避免中文輸入法攔截空白鍵勾選操作，離開選單時自動還原原本的輸入法狀態。
  - 新增全形/半形字元精準截斷 (`Limit-StringDisplayWidth`) 與畫面底部動態功能說明列，移動游標時即時顯示當前項目的詳細用途說明。
- HTTP Range 斷線續傳與進度條共用下載引擎 (`_src/core_downloader.psm1`)：
  - 新增 `Invoke-ResumableDownload` 函式並套用至 GitHub 專案下載、Office Deployment Tool (ODT) 取得與工具箱自我更新流程。
  - 支援 `.part` 暫存檔與 HTTP `206 Partial Content` 斷線續傳、即時進度條、傳輸速度（MB/s）顯示，以及網路異常中斷時保留進度供下次接續下載。
- 共用 GitHub Releases API 模組 (`_src/core_github_api.psm1`)：
  - 統一封裝 `Get-GitHubReleaseInfo` 與 `Select-GitHubReleaseAsset`，供 `app_github.ps1` 與 `core_updater.ps1` 共用，支援 `GITHUB_TOKEN` 驗證與 `X-RateLimit-Reset` 配額重置時間提示。
- 補齊常用軟體清單功能說明 (`_src/core_config.psd1`)：為 `SoftwareList` 內所有 48 項軟體新增繁體中文 `Desc` 說明欄位，並更新 `DefaultVer` 為 `0.4.0`。

### 調整

- 重構各功能模組介面與下載流程 (`_src/core_menu.ps1` / `_src/app_*.ps1` / `_src/core_updater.ps1`)：
  - 將主選單與各子選單全面遷移至 `Invoke-CursorMenu` 與 `Invoke-MultiSelectMenu` 架構。
  - 移除 `app_github.ps1` 內部重複的 API 查詢邏輯，改為呼叫共用模組；移除舊版下載檔時同步清理殘留的 `.part` 暫存檔。
- 優化開發模式啟動與打包腳本維護性 (`start.bat` / `_src/core_menu.ps1` / `_src/dev_build.ps1`)：
  - 在 `core_menu.ps1` 加入 `# <DEV_ONLY_START>` 與 `# <DEV_ONLY_END>` 區段標記，讓 `dev_build.ps1` 打包時能精準剔除開發期動態載入區塊並按相依順序封裝新增的 `.psm1` 模組。
  - 為 `start.bat` 與 `dev_build.ps1` 產出的 `.bat` 執行檔加入頂層 `try / catch` 全域錯誤攔截，發生嚴重例外時顯示 `[FATAL ERROR]` 與堆疊追蹤並暫停視窗，避免畫面直接閃退。
  - 強化 `_src/core_utils.psm1` 中 `Get-WinToolConfig` 的檔案存在檢查與明確錯誤提示。

## [0.3.6] - 2026-12-01

### 調整

- 專案原始碼目錄扁平化與功能前綴重構（`_src/` / `start.bat` / `README.md`）：
  - 將原 `_modules` 與 `_dev` 目錄合併重構為單一 `_src` 目錄，並依模組職責統一加上功能分類前綴，提升檔案架構辨識度與擴充性：
    - 核心架構 (`core_`)：`core_config.psd1`、`core_menu.ps1`、`core_updater.ps1`、`core_utils.psm1`
    - 功能應用 (`app_`)：`app_github.ps1`、`app_office.ps1`、`app_online.ps1`、`app_software.ps1`、`app_tweaks.ps1`
    - 介面引擎 (`ui_`)：`ui_engine.psm1`、`ui_guides.ps1`
    - 開發工具 (`dev_`)：`dev_build.ps1`、`dev_code_dump.ps1`
  - 同步更新 `start.bat` 啟動入口、`_src/core_utils.psm1` 設定檔載入路徑、`_src/dev_code_dump.ps1` 快照設定路徑與 `README.md` 目錄結構說明。
  - 更新 `_src/core_menu.ps1` 與 `_src/dev_build.ps1` 的動態腳本掃描過濾條件，自動排除 `dev_` 開發工具腳本，避免被打包或載入至正式執行環境。
- 強化開發腳本檔案編碼相容性（`_src/.ps1` / `_src/.psm1`）：統一將所有 PowerShell 原始碼存為 `UTF-8 with BOM` 編碼，確保在 Windows PowerShell 5.1 環境下能穩定解析中文字元與腳本語法。

## [0.3.5] - 2026-12-01

### 新增

- 擴充 GitHub 專案追蹤與單一腳本自動部署 (`_modules/config.psd1` / `_modules/github.ps1`)：
  - 於 GitHubList 新增 `PortableDEV` 專案下載規則。
  - 擴充 `Invoke-GitHubAssetInstall` 檔案部署邏輯，使 `.bat`、`.cmd`、`.ps1` 等單一腳本執行檔與 `.exe` 相同，下載後自動建立對應專案資料夾（`C:\Tools\<專案名稱>`）並部署至其中，同時支援後續版本更新時自動清理舊檔。
- 新增常用工具與虛擬化軟體 (`_modules/config.psd1`)：於 `SoftwareList` 新增 `AnyBurn` 與 `Oracle VirtualBox` 套件安裝項目。

### 調整

- 簡化打包腳本版本讀取流程 (`_dev/build.ps1`)：移除執行打包時的互動式版本號詢問提示，改為直接套用 `_modules/config.psd1` 設定檔中的 `DefaultVer` 進行自動打包。
- 優化軟體安裝來源與狀態偵測機制 (`_modules/config.psd1` / `_modules/utils.psm1` / `_modules/software.ps1`)：
  - 將 `LINE` 安裝來源由 `winget` 切換為 `Microsoft Store` 官方來源（`XPFCC4CD725961`），解決官方安裝檔 `Hash` 變動或找不到適用安裝程式（`0x8A150014`）導致安裝失敗的問題。
  - 改用 `winget export` 結構化 `JSON` 輸出搭配本機 `Get-AppxPackage` 與安裝路徑雙重比對本機已安裝軟體，解決長套件 `ID`（如 `.NET Desktop Runtime`、`Microsoft PowerToys`）與內建 `Store App` 無法正確辨識 `[已裝]` 狀態，以及避免調整主控台寬度導致終端機視窗自動拉大的問題。
  - 為 `WinGet` 安裝流程加入錯誤碼判讀與自動略過雜湊驗證（`--ignore-security-hash`）重試機制。

### 修復

- 軟體批次安裝完成後集合固定大小異常 (`_modules/utils.psm1` / `_modules/software.ps1`)：修正 `Get-InstalledWinGetIds` 回傳 `HashSet` 時被 `PowerShell` 管線自動展開成固定大小 `Object[]` 陣列，以及子作用域變數遮蔽的問題，解決安裝軟體後執行 `.Add()` 觸發 `Collection was of a fixed size.` 報錯的異常。

## [0.3.4] - 2026-11-30

### 新增

- 擴充 GitHub 免安裝文書與繪圖工具追蹤清單 (`_modules/config.psd1`)：於 `GitHubList` 新增 `ONLYOFFICE DesktopEditors`、`MarkText` 與 `drawio-desktop` 免安裝版本下載與部署規則。

### 調整

- 開發者打包與快照腳本目錄重構 (`_dev/build.ps1` / `_dev/code_dump.ps1`)：將原 `_modules/dev` 目錄移至專案根目錄並更名為 `_dev`，同時為腳本 `$RootDir` 參數加入自動推斷上一層目錄的預設值，支援直接透過終端機指令呼叫執行。
- 精簡主選單快捷鍵與更新說明文件 (`_modules/menu.ps1` / `README.md`)：移除主選單畫面中針對開發者腳本的 `[B]`（打包）與 `[O]`（匯出原始碼）隱藏指令觸發邏輯，並同步更新 `README.md` 目錄結構與執行說明。

## [0.3.3.1] - 2026-11-29

### 新增

- 支援純 PowerShell 單一腳本打包與遠端記憶體執行 (`_modules/dev/build.ps1`)：
  - 打包腳本同步產出 `W11Tool_<版本號>.bat`（雙擊提權用）與固定檔名的 `W11Tool.ps1`（支援透過 `irm ... | iex` 從記憶體直接啟動，可繞過 Windows 11 智慧型應用程式控制對未簽章本機下載檔案的攔截）。
  - 為 `W11Tool.ps1` 加入 UTF-8 with BOM 輸出編碼與環境路徑自動初始化機制，確保 Windows PowerShell 5.1 環境下能正確解析中文並正常運作。

### 調整

- 原始碼快照排除規則 (`_modules/dev/code_dump.ps1`)：於匯出過濾條件中排除打包產出的 `W11Tool.ps1`，避免快照包含重複封裝程式碼。

## [0.3.3] - 2026-11-28

### 新增

- 通用分頁選單緊湊模式 (`_modules/ui.psm1`)：為 `Invoke-PagedMenu` 新增 `-Compact` 參數，支援隱藏同頁項目之間的額外空行，提升長清單與多欄選單的畫面密度。
- 擴充常用裝機軟體與執行期元件清單 (`_modules/config.psd1`)：新增 `VC++ 2015-2022 (x64 / x86)`、`.NET 8 / 9 / 10 Desktop Runtime`、`Java Runtime Environment`、`Microsoft PowerToys`、`AnyDesk`、`qBittorrent`、`LINE`、`Discord`、`PotPlayer` 與 `K-Lite Codec Pack Standard` 等常用裝機項目。

### 調整

- 常用與內建軟體安裝改採雙欄分頁與精簡介面 (`_modules/software.ps1` / `_modules/config.psd1`)：
  - 整合 `Invoke-PagedMenu -Compact` 實作雙欄分頁瀏覽（預設每頁 34 筆、左右各 17 列），並移除清單項目後方多餘的來源標籤字樣。
  - 移除 `SoftwarePresets` 軟體快捷組合與 `[A]` 全選未安裝項目功能，將底部操作列精簡為單行以釋放更多清單顯示空間。
  - 補齊 `[F]` 重新掃描本機已安裝軟體狀態的指令處理邏輯。
- 加速單一封裝檔啟動速度 (`_modules/dev/build.ps1`)：移除 Polyglot 檔頭每次啟動時檢查 `Zone.Identifier` 並呼叫 PowerShell 執行 `Unblock-File` 的流程，減少老舊電腦啟動時的額外延遲。

### 修復

- 多選安裝與已安裝狀態集合固定大小異常 (`_modules/software.ps1` / `_modules/utils.psm1`)：強化 `Resolve-MultiSelection` 回傳型別為 `[int[]]` 並以可變集合 `List[int]` 管理目標索引，修復批次多選安裝時觸發 `Exception calling "Add" with "1" argument(s): "Collection was of a fixed size."` 的錯誤。

## [0.3.2] - 2026-11-28

### 新增

- 自動版本更新檢查模組 (_modules/updater.ps1)：新增 Invoke-SelfUpdateCheck 函式，透過 p43200s/W11Tool GitHub Releases API 比對目前版本與最新版本，發現新版本時詢問是否下載、顯示儲存路徑，並提醒使用者關閉目前版本改用新版。
- 啟動自動更新檢查整合 (_modules/menu.ps1)：在載入模組完成後、進入主選單迴圈前自動執行 Invoke-SelfUpdateCheck -RootDir $RootDir -SilentIfLatest。   
- 開源美工軟體設定擴充 (_modules/config.psd1)：支援於 SoftwareList 與 GitHubList 新增 GIMP 等開源免費美工/影像工具設定項目。   


### 調整

- 線上工具即時執行流程 (_modules/online.ps1)：移除 Invoke-OnlineToolItem 中執行腳本前的二次確認提示，選取項目後直接下載並執行。

## [0.3.1] - 2026-11-23

### 新增

- NVCleanstall 中文對照速查表 (`_modules/guides.ps1`)：於「常用工具安裝」選單加入 `[N]` 快捷鍵，點擊可彈出獨立深色 WPF 圖形化視窗，完整收錄元件選擇、安裝微調與進階專家微調的繁體中文說明與勾選建議。
- 長清單互動式分頁引擎 (`_modules/ui.psm1`)：新增 `Invoke-PagedMenu` 通用分頁元件並套用至「線上工具庫」與「GitHub 專案管理中心」，支援鍵盤方向鍵（`←` / `→`）與 `PageUp` / `PageDown` 翻頁，並可保留輸入到一半的指令進行跨頁多選操作。
- 擴充預設工具清單 (`_modules/config.psd1`)：
  - 於 `GitHubList` 新增 `balenaEtcher`、`Ventoy`、`LunaTranslator`、`Magpie` 等免安裝版本追蹤規則。
  - 於 `OnlineTools` 補回 `RemoveWindowsAI`（深度清除 Windows 11 內建 AI 功能）腳本。

### 調整

- 多選操作提示優化 (`software.ps1` / `github.ps1`)：更新介面指令提示文字，明確標示批次輸入編號時支援逗號或空白鍵分隔（如 `1,3,5` 或 `1 3 5`）。
- 選單排版視覺間距 (`_modules/ui.psm1`)：在分頁選單的同頁項目之間固定加入空行留白，提升長清單閱讀清晰度。
- 打包腳本版本讀取簡化 (`_modules/dev/build.ps1`)：移除資料夾名稱後綴正則推斷邏輯，改由 `Import-PowerShellDataFile` 直接讀取 `config.psd1` 的 `DefaultVer` 作為預設打包版本號。
- 原始碼快照過濾強化 (`_modules/dev/code_dump.ps1`)：加入檔名正規表達式與 Polyglot 檔頭特徵（`<# :`）雙重檢查，確保匯出 `code_dump.txt` 時自動排除所有打包產出的單一執行檔。
- 說明文件更新 (`README.md`)：同步補齊 `guides.ps1` 目錄結構、新功能亮點與 AI 輔助開發聲明。

### 修復

- Polyglot 單一執行檔無法啟動 (`_modules/dev/build.ps1`)：
  - 將輸出檔案編碼由 `UTF-8 with BOM` 改為 `UTF-8 without BOM`，解決 `cmd.exe` 誤判檔頭 BOM 位元組導致首行 `<# :` 報錯閃退的問題。
  - 修正清理 `menu.ps1` 動態載入區塊的正規表示式，避免打包後的單檔殘留 `| ForEach-Object` 語法導致執行異常。
- 分頁輸入時按翻頁鍵產生亂碼 (`_modules/ui.psm1`)：改用 `[Console]::ReadKey($true)` 全程接管按鍵輸入緩衝區取代 `Read-Host`，修復輸入編號中途按方向鍵或 `PageUp`/`PageDown` 時終端機印出逸出序列字元且無法退格刪除的問題。