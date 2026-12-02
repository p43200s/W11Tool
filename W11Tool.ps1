# W11Tool v0.4.1 (Standalone PowerShell Edition)
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    if ($PSCommandPath) {
        Start-Process powershell.exe -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`"" -Verb RunAs
        exit
    } else {
        Write-Warning "偵測到目前非系統管理員權限，請以「系統管理員身分」開啟終端機後再執行遠端指令！"
        return
    }
}
if ([string]::IsNullOrWhiteSpace($env:WIN_TOOL_ROOT)) {
    $env:WIN_TOOL_ROOT = if ($PSCommandPath) { Split-Path -Parent $PSCommandPath } else { "C:\Tools\W11Tool" }
}
if (-not (Test-Path $env:WIN_TOOL_ROOT)) { New-Item -Path $env:WIN_TOOL_ROOT -ItemType Directory -Force | Out-Null }
if ($PSCommandPath) { $env:WIN_TOOL_FILE = $PSCommandPath }

$global:WinToolConfig = @{
    # 專案標題與預設版本
    AppName    = "Windows 11 裝機工具箱"
    DefaultVer = "0.4.1"

    # 線上工具庫 (Type 支援: irm_iex / web)
    OnlineTools = @(
        @{
            Name = "Microsoft Activation Scripts (MAS)"
            Url  = "https://get.activated.win"
            Type = "irm_iex"
            Desc = "HWID / Ohook / KMS38 系統與 Office 啟動"
        }
        @{
            Name = "Win11Debloat"
            Url  = "https://debloat.raphi.re/"
            Type = "irm_iex"
            Desc = "移除內建預載軟體、停用遙測、廣告與基礎 AI 功能"
        }
        @{
            Name = "Chris Titus Tech's Windows Utility"
            Url  = "https://christitus.com/win"
            Type = "irm_iex"
            Desc = "系統調校、服務管理與修復工具箱"
        }
    )

    # 常用工具軟體清單
    SoftwareList = @(
        @{ Cat = "工具"; Name = "7-Zip";                        Id = "7zip.7zip";                               Src = "winget";  Desc = "高壓縮比開源檔案壓縮與解壓縮工具" }
        @{ Cat = "工具"; Name = "Wintoys";                      Id = "9P8LTPGCBZXD";                            Src = "msstore"; Desc = "Windows 11 系統最佳化、清理與微調工具" }
        @{ Cat = "工具"; Name = "Microsoft PowerToys";          Id = "Microsoft.PowerToys";                     Src = "winget";  Desc = "微軟官方 Windows 進階生產力與視窗管理工具組" }
        @{ Cat = "Google"; Name = "Chrome";                     Id = "Google.Chrome";                           Src = "winget";  Desc = "Google 網頁瀏覽器" }
        @{ Cat = "Google"; Name = "Google Drive";               Id = "Google.GoogleDrive";                      Src = "winget";  Desc = "Google 雲端硬碟桌面版檔案同步工具" }
        @{ Cat = "Google"; Name = "Chrome Remote Desktop";      Id = "Google.ChromeRemoteDesktopHost";          Src = "winget";  Desc = "Google Chrome 遠端桌面主機端連線服務" }
        @{ Cat = "網路"; Name = "Firefox";                      Id = "Mozilla.Firefox";                         Src = "winget";  Desc = "Mozilla 開源隱私導向網頁瀏覽器" }
        @{ Cat = "網路"; Name = "AnyDesk";                      Id = "AnyDesk.AnyDesk";                         Src = "winget";  Desc = "輕量級高速跨平台遠端桌面連線軟體" }
        @{ Cat = "網路"; Name = "qBittorrent";                  Id = "qBittorrent.qBittorrent";                 Src = "winget";  Desc = "開源無廣告 BitTorrent / 磁力連結下載器" }
        @{ Cat = "通訊"; Name = "LINE";                         Id = "XPFCC4CD725961";                          Src = "msstore"; Desc = "LINE 電腦版即時通訊與語音視訊軟體" }
        @{ Cat = "通訊"; Name = "Discord";                      Id = "Discord.Discord";                         Src = "winget";  Desc = "遊戲語音、螢幕分享與社群聊天平台" }
        @{ Cat = "遊戲"; Name = "Steam";                        Id = "Valve.Steam";                             Src = "winget";  Desc = "Valve 數位遊戲發行與社群平台" }
        @{ Cat = "編輯"; Name = "Notepad++";                    Id = "Notepad++.Notepad++";                     Src = "winget";  Desc = "輕量級多語言程式碼與純文字編輯器" }
        @{ Cat = "編輯"; Name = "Obsidian";                     Id = "Obsidian.Obsidian";                       Src = "winget";  Desc = "本地端 Markdown 雙向連結個人知識庫筆記" }
        @{ Cat = "編輯"; Name = "Stirling PDF";                 Id = "StirlingTools.StirlingPDF";               Src = "winget";  Desc = "本地端多功能 PDF 合併、分割、轉檔與編輯工具" }
        @{ Cat = "編輯"; Name = "Sigil";                        Id = "Sigil-Ebook.Sigil";                       Src = "winget";  Desc = "開源跨平台 EPUB 電子書製作與原始碼編輯器" }
        @{ Cat = "媒體"; Name = "VLC";                          Id = "VideoLAN.VLC";                            Src = "winget";  Desc = "開源跨平台全格式影音播放器" }
        @{ Cat = "媒體"; Name = "PotPlayer";                    Id = "Daum.PotPlayer";                          Src = "winget";  Desc = "支援硬體解碼與豐富字幕功能的高效能播放器" }
        @{ Cat = "媒體"; Name = "K-Lite Codec Pack Standard";   Id = "CodecGuide.K-LiteCodecPack.Standard";     Src = "winget";  Desc = "常用影音編解碼器套件（內含 MPC-HC 播放器）" }
        @{ Cat = "媒體"; Name = "XnView MP";                    Id = "XnSoft.XnViewMP";                         Src = "winget";  Desc = "高效能多格式圖片瀏覽、管理與批次轉檔工具" }
        @{ Cat = "驅動"; Name = "Logitech G HUB";               Id = "Logitech.GHUB";                           Src = "winget";  Desc = "羅技電競系列滑鼠、鍵盤與耳機驅動設定軟體" }
        @{ Cat = "驅動"; Name = "Logitech Options+";            Id = "Logitech.OptionsPlus";                    Src = "winget";  Desc = "羅技辦公商務系列（MX 等）滑鼠鍵盤自訂軟體" }
        @{ Cat = "驅動"; Name = "MSI Center";                   Id = "9NVMNJCR03XV";                            Src = "msstore"; Desc = "微星主機板/顯卡硬體監控、風扇與 RGB 燈效控制" }
        @{ Cat = "驅動"; Name = "Razer Central";                Id = "Razer.RazerCentral";                      Src = "winget";  Desc = "雷蛇周邊設備驅動與雲端設定檔管理中心" }
        @{ Cat = "驅動"; Name = "Display Driver Uninstaller";   Id = "Wagnardsoft.DisplayDriverUninstaller";    Src = "winget";  Desc = "DDU 顯示卡驅動程式徹底清除工具（建議安全模式使用）" }
        @{ Cat = "驅動"; Name = "NVCleanstall";                 Id = "TechPowerUp.NVCleanstall";                Src = "winget";  Desc = "NVIDIA 顯示卡驅動純淨自訂精簡安裝工具" }
        @{ Cat = "監控"; Name = "CPU-Z";                        Id = "CPUID.CPU-Z";                             Src = "winget";  Desc = "處理器、主機板與記憶體詳細規格檢測工具" }
        @{ Cat = "監控"; Name = "GPU-Z";                        Id = "TechPowerUp.GPU-Z";                       Src = "winget";  Desc = "顯示卡規格、感測器溫度與頻率即時監控工具" }
        @{ Cat = "監控"; Name = "HWMonitor";                    Id = "CPUID.HWMonitor";                         Src = "winget";  Desc = "硬體電壓、溫度與風扇轉速即時監測工具" }
        @{ Cat = "監控"; Name = "CrystalDiskInfo";              Id = "CrystalMarkSOFTWARE.CrystalDiskInfo";     Src = "winget";  Desc = "SSD / HDD 硬碟健康度、S.M.A.R.T. 與溫度檢測" }
        @{ Cat = "監控"; Name = "HWiNFO";                       Id = "REALiX.HWiNFO";                           Src = "winget";  Desc = "專業級全系統硬體資訊分析與感測器監控工具" }
        @{ Cat = "影像"; Name = "GIMP";                         Id = "GIMP.GIMP.3";                             Src = "winget";  Desc = "開源免費點陣圖影像處理與修圖軟體" }
        @{ Cat = "影像"; Name = "Krita";                        Id = "KDE.Krita";                               Src = "winget";  Desc = "開源專業數位繪圖、插畫與概念設計軟體" }
        @{ Cat = "影像"; Name = "Inkscape";                     Id = "Inkscape.Inkscape";                       Src = "winget";  Desc = "開源免費 SVG 向量圖形與標誌設計工具" }
        @{ Cat = "影像"; Name = "Paint.NET";                    Id = "dotPDN.PaintDotNet";                      Src = "winget";  Desc = "輕量快速、支援圖層與外掛的影像編輯器" }
        @{ Cat = "影像"; Name = "Blender";                      Id = "BlenderFoundation.Blender";               Src = "winget";  Desc = "開源 3D 建模、動畫、算圖與剪輯創作套件" }
        @{ Cat = "模擬"; Name = "Oracle VirtualBox";            Id = "Oracle.VirtualBox";                       Src = "winget";  Desc = "開源跨平台 x86 虛擬機器模擬器" }
        @{ Cat = "光碟"; Name = "AnyBurn";                      Id = "PowerSoftware.AnyBurn";                   Src = "winget";  Desc = "輕量級光碟燒錄、ISO 映像檔製作與掛載工具" }
        @{ Cat = "元件"; Name = "Java Runtime Environment";     Id = "Oracle.JavaRuntimeEnvironment";           Src = "winget";  Desc = "Oracle Java 應用程式執行時期環境 (JRE)" }
        @{ Cat = "元件"; Name = "VC++ 2015-2022 (x64)";          Id = "Microsoft.VCRedist.2015+.x64";           Src = "winget";  Desc = "Microsoft Visual C++ 64 位元通用執行階段套件" }
        @{ Cat = "元件"; Name = "VC++ 2015-2022 (x86)";          Id = "Microsoft.VCRedist.2015+.x86";           Src = "winget";  Desc = "Microsoft Visual C++ 32 位元通用執行階段套件" }
        @{ Cat = "元件"; Name = ".NET 8 Desktop Runtime";        Id = "Microsoft.DotNet.DesktopRuntime.8";      Src = "winget";  Desc = "微軟 .NET 8 (LTS) 桌面應用程式執行環境" }
        @{ Cat = "元件"; Name = ".NET 9 Desktop Runtime";        Id = "Microsoft.DotNet.DesktopRuntime.9";      Src = "winget";  Desc = "微軟 .NET 9 桌面應用程式執行環境" }
        @{ Cat = "元件"; Name = ".NET 10 Desktop Runtime";       Id = "Microsoft.DotNet.DesktopRuntime.10";     Src = "winget";  Desc = "微軟 .NET 10 (LTS) 桌面應用程式執行環境" }
        @{ Cat = "內建"; Name = "Microsoft 小畫家";             Id = "9PCFS5B6T720";                             Src = "msstore"; Desc = "Windows 內建經典繪圖與基礎圖片編修工具" }
        @{ Cat = "內建"; Name = "Windows 小算盤";               Id = "9WZDNCRFHVN5";                             Src = "msstore"; Desc = "Windows 內建標準、工程型與單位換算計算機" }
        @{ Cat = "內建"; Name = "Microsoft 相片";               Id = "9FZBMKLG03D3";                             Src = "msstore"; Desc = "Windows 內建圖片瀏覽、基本裁切與修圖檢視器" }
        @{ Cat = "內建"; Name = "剪取工具";                     Id = "9MZ95KL8MR0L";                             Src = "msstore"; Desc = "Windows 內建螢幕截圖、螢幕錄影與 OCR 文字辨識" }
        @{ Cat = "內建"; Name = "Windows 終端機";               Id = "9NBLGGH4MS6B";                             Src = "msstore"; Desc = "微軟官方現代化多分頁命令列終端機（Windows Terminal）" }
    )

    # KMS 伺服器清單
    KmsServers = @(
        "kms.loli.beer", "kms.loli.best", "kms.03k.org", "kms.luody.info",
        "kms.sixyin.com", "kms.cgtsoft.com", "kms.moeyuuko.com", "kms-default.cangshui.net",
        "kms.moerats.com", "kms.ben-zhu.top", "s1.kms.cx", "win.xdym11235.com",
        "kms.akams.cn", "kms.telecom.ac.cn", "kms.beanbang.cn", "kms.mrhao.net",
        "kms8.msguides.com", "kms.000606.xyz", "kms.kmzs123.cn", "kms.bige0.com",
        "kms.litbear.cn", "kms.ddddg.cn"
    )

    # 免安裝工具下載清單 (支援 GitHub Releases [Repo/Pattern] 與 官網直連 [DirectUrl/Folder])
    PortableTools = @(
        @{
            Name    = "PortableDEV"
            Repo    = "p43200s/PortableDEV"
            Tag     = ""
            Pattern = "*.bat"
            Desc    = "免安裝開發環境與常用工具套件整合包"
        }
        @{
            Name    = "balenaEtcher"
            Repo    = "balena-io/etcher"
            Tag     = ""
            Pattern = "balenaEtcher-*-x64.exe"
            Desc    = "跨平台映像檔寫入 USB / SD 卡工具 (免安裝單一執行檔)"
        }
        @{
            Name    = "Ventoy"
            Repo    = "ventoy/Ventoy"
            Tag     = ""
            Pattern = "ventoy-*-windows.zip"
            Desc    = "免重複格式化多重開機 USB 隨身碟製作工具"
        }
        @{
            Name    = "Rufus"
            Repo    = "pbatard/rufus"
            Tag     = ""
            Pattern = "rufus-*p.exe"
            Desc    = "輕量級可開機 USB 隨身碟製作工具 (Portable 版)"
        }
        @{
            Name    = "ConvertZZ"
            Repo    = "flier268/ConvertZZ"
            Tag     = ""
            Pattern = "*ConvertZZ*.zip"
            Desc    = "剪貼簿與檔案繁簡體中文快速轉換工具"
        }
        @{
            Name    = "Locale-Emulator"
            Repo    = "xupefei/Locale-Emulator"
            Tag     = ""
            Pattern = "Locale.Emulator.*.zip"
            Desc    = "模擬系統語系與時區執行日文/非 Unicode 軟體"
        }
        @{
            Name    = "LunaTranslator"
            Repo    = "HIllya51/LunaTranslator"
            Tag     = ""
            Pattern = "LunaTranslator.zip"
            Desc    = "Galgame/視覺小說 Hook、OCR 與即時翻譯器"
        }
        @{
            Name    = "WindowTranslator"
            Repo    = "Freeesia/WindowTranslator"
            Tag     = ""
            Pattern = "*win-x64*.zip"
            Desc    = "即時螢幕視窗 OCR 擷取與多語言翻譯工具"
        }
        @{
            Name    = "Magpie"
            Repo    = "Blinue/Magpie"
            Tag     = ""
            Pattern = "Magpie-v*-x64.zip"
            Desc    = "視窗化遊戲與軟體通用無損縮放/補幀放大工具"
        }
        @{
            Name    = "ImageGlass"
            Repo    = "d2phap/ImageGlass"
            Tag     = ""
            Pattern = "*win*x64*.zip"
            Desc    = "輕量開源的圖片檢視器（支援多種影像格式）"
        }
        @{
            Name    = "ONLYOFFICE DesktopEditors"
            Repo    = "ONLYOFFICE/DesktopEditors"
            Tag     = ""
            Pattern = "*win_x64*.zip"
            Desc    = "ONLYOFFICE 開源桌面版文書編輯器 (免安裝版，支援 DOCX/XLSX/PPTX/PDF)"
        }
        @{
            Name    = "MarkText"
            Repo    = "marktext/marktext"
            Tag     = ""
            Pattern = "marktext-x64-win.zip"
            Desc    = "簡潔流暢的開源即時預覽 Markdown 編輯器 (免安裝版)"
        }
        @{
            Name    = "drawio-desktop"
            Repo    = "jgraph/drawio-desktop"
            Tag     = ""
            Pattern = "draw.io-*-windows-no-installer.exe"
            Desc    = "Draw.io 離線桌面版流程圖與架構圖繪製工具 (免安裝單一執行檔)"
        }
        @{
            Name    = "Pandoc"
            Repo    = "jgm/pandoc"
            Tag     = ""
            Pattern = "pandoc-*-windows-x86_64.zip"
            Desc    = "萬用文件格式轉換工具，支援 Markdown、Word、EPUB、LaTeX 互轉 (免安裝版)"
        }
        @{
            Name      = "ReNamer"
            DirectUrl = "https://raw.githubusercontent.com/ScoopInstaller/Extras/master/bucket/renamer.json"
            Folder    = "ReNamer"
            Desc      = "功能強大的批次檔案重新命名工具，支援規則組合與正規表示式 (免安裝版)"
        }
        @{
            Name      = "JoyToKey"
            DirectUrl = "https://joytokey.net/download/JoyToKey_en.zip"
            Folder    = "JoyToKey"
            Desc      = "遊戲手把按鍵與搖桿模擬鍵盤滑鼠輸入工具 (免安裝版)"
        }
        @{
            Name    = "OpenJDK 21 (Temurin JRE)"
            Repo    = "adoptium/temurin21-binaries"
            Tag     = ""
            Pattern = "OpenJDK21U-jre_x64_windows_hotspot_*.zip"
            Desc    = "Eclipse Temurin 21 LTS 開源 Java 執行環境 (免安裝版，用於執行 JAR 程式)"
        }
        @{
            Name      = "JDownloader 2"
            DirectUrl = "http://installer.jdownloader.org/JDownloader.jar"
            Folder    = "JDownloader"
            Desc      = "支援數百種免空與網頁批次抓取的萬用下載器 (官方免安裝 JAR 版，需先裝 JRE)"
        }
        @{
            Name    = "MegaBasterd"
            Repo    = "tonikelope/megabasterd"
            Tag     = ""
            Pattern = "MegaBasterd_*.jar"
            Desc    = "開源 MEGA 空間專用高速下載與上傳器，支援免限流與續傳 (免安裝版，需先裝 JRE)"
        }
    )
}

$global:WinToolVersion = "0.4.1"

# --- core_utils.psm1 ---

$global:ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 -bor [Net.SecurityProtocolType]::Tls13
Add-Type -AssemblyName System.Net.Http

$script:NetChecked      = $false
$script:WinGetChecked   = $false
$script:SysSummaryCache = $null
$script:InstalledIdSet  = $null

function Get-WinToolConfig {
    param([string]$RootDir = $env:WIN_TOOL_ROOT)
    if ($null -ne $global:WinToolConfig) { return $global:WinToolConfig }
    $cfgFile = Join-Path $RootDir "_src\config.psd1"
    if (Test-Path $cfgFile) {
        $global:WinToolConfig = Import-PowerShellDataFile $cfgFile
        return $global:WinToolConfig
    }
    throw "找不到設定檔：$cfgFile，且記憶體中未注入 WinToolConfig。"
}

function Get-AppVersion {
    param([string]$RootDir = $env:WIN_TOOL_ROOT)
    if ($global:WinToolVersion) { return $global:WinToolVersion }

    $folderName = if ($RootDir) { Split-Path $RootDir -Leaf } else { "" }
    if ($folderName -match '([\d\.]+)$') {
        $global:WinToolVersion = $Matches[1]
    } else {
        $cfg = Get-WinToolConfig -RootDir $RootDir
        $global:WinToolVersion = if ($cfg.DefaultVer) { $cfg.DefaultVer } else { "0.03" }
    }
    return $global:WinToolVersion
}

function Get-SystemSummary {
    if ($script:SysSummaryCache) { return $script:SysSummaryCache }

    try {
        $osInfo  = Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion" -ErrorAction SilentlyContinue
        $edition = ($osInfo.ProductName -replace 'Windows ', 'Win' -replace 'Enterprise', 'Ent' -replace 'Professional', 'Pro')
        if ([int]$osInfo.CurrentBuildNumber -ge 22000) { $edition = $edition -replace 'Win10', 'Win11' }
        $dispVer = if ($osInfo.DisplayVersion) { $osInfo.DisplayVersion } else { "" }
        $build   = $osInfo.CurrentBuildNumber

        # 1. CPU 直接讀登錄檔 (免 WMI)
        $cpuRaw  = (Get-ItemProperty "HKLM:\HARDWARE\DESCRIPTION\System\CentralProcessor\0" -Name "ProcessorNameString" -ErrorAction SilentlyContinue).ProcessorNameString
        $cpuName = ($cpuRaw -replace '\(R\)|\(TM\)|CPU|Processor|@.*|with Radeon.*|\d+-Core', '' -replace '\s+', ' ').Trim()
        if ($cpuName.Length -gt 30) { $cpuName = $cpuName.Substring(0, 30).Trim() }

        # 2. 主機板直接讀 BIOS 登錄檔 (免 WMI)
        $biosInfo = Get-ItemProperty "HKLM:\HARDWARE\DESCRIPTION\System\BIOS" -ErrorAction SilentlyContinue
        $mfgRaw   = if ($biosInfo.BaseBoardManufacturer) { $biosInfo.BaseBoardManufacturer.Trim() } else { "" }
        $mfg = switch -Regex ($mfgRaw) {
            'ASUSTeK'    { 'ASUS'; break }
            'Micro-Star' { 'MSI'; break }
            'Gigabyte'   { 'Gigabyte'; break }
            'ASRock'     { 'ASRock'; break }
            'BIOSTAR'    { 'BIOSTAR'; break }
            'Colorful'   { 'Colorful'; break }
            'Dell'       { 'Dell'; break }
            'Hewlett|HP' { 'HP'; break }
            'Lenovo'     { 'Lenovo'; break }
            'Acer'       { 'Acer'; break }
            default      { ($mfgRaw -replace 'To be filled by O\.E\.M\.|Default string|System manufacturer', '').Trim() }
        }

        $prodRaw = if ($biosInfo.BaseBoardProduct) { $biosInfo.BaseBoardProduct } else { "未知型號" }
        $prod    = ($prodRaw -replace 'To be filled by O\.E\.M\.|Default string|System Product Name', '未知型號' -replace '\s+', ' ').Trim()
        $mbName  = if ($mfg -and $prod -ne "未知型號" -and $prod -notmatch "^($mfg|ROG|TUF|MAG|MPG|MEG|PRO)\b") { "$mfg $prod" } else { $prod }
        if ($mbName.Length -gt 28) { $mbName = $mbName.Substring(0, 28).Trim() }

        # 3. 記憶體透過 CIM 讀取 (免現場編譯 C#)
        $csInfo = Get-CimInstance -ClassName Win32_ComputerSystem -Property TotalPhysicalMemory -ErrorAction SilentlyContinue
        $ramGB  = if ($csInfo -and $csInfo.TotalPhysicalMemory) { [Math]::Round($csInfo.TotalPhysicalMemory / 1GB) } else { 0 }

        $script:SysSummaryCache = @{
            Line1 = "CPU: $cpuName │ MB: $mbName │ RAM: ${ramGB}GB"
            Line2 = "OS: $edition $dispVer ($build)"
        }
    } catch {
        $script:SysSummaryCache = @{ Line1 = "CPU: 未知 │ MB: 未知 │ RAM: 未知"; Line2 = "OS: Windows 11" }
    }
    return $script:SysSummaryCache
}

function Test-InternetConnection {
    param([switch]$Silent)
    if ($script:NetChecked) { return $true }

    $tcp = New-Object System.Net.Sockets.TcpClient
    try {
        $iar = $tcp.BeginConnect("8.8.8.8", 53, $null, $null)
        if ($iar.AsyncWaitHandle.WaitOne(800, $false) -and $tcp.Connected) {
            $tcp.EndConnect($iar)
            $script:NetChecked = $true
            return $true
        }
    } catch {} finally {
        $tcp.Close()
    }

    if (-not $Silent) {
        Write-Host "`n[ERR] 無法連線至網際網路 (8.8.8.8)，請檢查網路設定。" -ForegroundColor Red
        Wait-UserPause -Message "<< 按 Enter 繼續 >>"
    }
    return $false
}

function Confirm-WinGetReady {
    if ($script:WinGetChecked) { return $true }
    Write-Host "[INFO] 驗證 WinGet 套件管理員..." -ForegroundColor DarkGray

    $wg = Get-Command winget -ErrorAction SilentlyContinue
    if (-not $wg) {
        Write-Host "[FIX] 嘗試重新註冊 App Installer..." -ForegroundColor Yellow
        Get-AppxPackage -AllUsers Microsoft.DesktopAppInstaller | ForEach-Object {
            Add-AppxPackage -DisableDevelopmentMode -Register (Join-Path $_.InstallLocation "AppXManifest.xml") -ErrorAction SilentlyContinue
        }
        Start-Sleep -Seconds 2
        $wg = Get-Command winget -ErrorAction SilentlyContinue
    }

    if (-not $wg) {
        Write-Host "[ERR] WinGet 無法使用，請至 Microsoft Store 更新「應用程式安裝程式 (App Installer)」。" -ForegroundColor Red
        Wait-UserPause -Message "<< 按 Enter 繼續 >>"
        return $false
    }

    winget source list >$null 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Host "[FIX] 重置並更新 WinGet 來源..." -ForegroundColor Yellow
        winget source reset --force >$null 2>&1
        winget source update >$null 2>&1
    }

    $script:WinGetChecked = $true
    return $true
}

function Get-InstalledWinGetIds {
    param([switch]$ForceRefresh)
    if ($script:InstalledIdSet -and -not $ForceRefresh) {
        return ,$script:InstalledIdSet
    }

    $set = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)

    # 1. 透過 WinGet 匯出 JSON 清單（結構化輸出，不受視窗寬度影響，也不會改變視窗大小）
    $tmpJson = Join-Path $env:TEMP "winget_installed_$([guid]::NewGuid().ToString('N')).json"
    try {
        winget export -o "$tmpJson" --accept-source-agreements >$null 2>&1
        if (Test-Path $tmpJson) {
            $exportData = Get-Content $tmpJson -Raw -Encoding UTF8 | ConvertFrom-Json
            foreach ($src in $exportData.Sources) {
                foreach ($pkg in $src.Packages) {
                    if ($pkg.PackageIdentifier) {
                        [void]$set.Add($pkg.PackageIdentifier)
                    }
                }
            }
        }
    } catch {
        # 忽略匯出異常
    } finally {
        if (Test-Path $tmpJson) { Remove-Item $tmpJson -Force -ErrorAction SilentlyContinue }
    }

    # 2. 內建 Store App 偵測（限定查詢 Microsoft.* 套件以加快掃描速度）
    $appxMap = @{
        "Microsoft.Paint"             = "9PCFS5B6T720"
        "Microsoft.WindowsCalculator" = "9WZDNCRFHVN5"
        "Microsoft.Windows.Photos"    = "9FZBMKLG03D3"
        "Microsoft.ScreenSketch"      = "9MZ95KL8MR0L"
        "Microsoft.WindowsTerminal"   = "9NBLGGH4MS6B"
        "Microsoft.PowerToys"         = "Microsoft.PowerToys"
    }
    $installedAppx = @(Get-AppxPackage -Name "Microsoft.*" -ErrorAction SilentlyContinue).Name
    foreach ($key in $appxMap.Keys) {
        if ($installedAppx -contains $key) {
            [void]$set.Add($appxMap[$key])
        }
    }

    # 3. 常見傳統安裝路徑補齊
    if ((Test-Path "$env:ProgramFiles\7-Zip\7z.exe") -or (Test-Path "${env:ProgramFiles(x86)}\7-Zip\7z.exe")) {
        [void]$set.Add("7zip.7zip")
    }
    if ((Test-Path "$env:ProgramFiles\PowerToys\PowerToys.exe") -or (Test-Path "$env:LOCALAPPDATA\PowerToys\PowerToys.exe")) {
        [void]$set.Add("Microsoft.PowerToys")
    }

    $script:InstalledIdSet = $set
    return ,$set
}

function Set-RegistryValue {
    param(
        [string]$Path,
        [string]$Name,
        [object]$Value,
        [string]$Type = "DWord"
    )
    if (-not (Test-Path $Path)) {
        New-Item -Path $Path -Force | Out-Null
    }
    New-ItemProperty -Path $Path -Name $Name -Value $Value -PropertyType $Type -Force | Out-Null
}

# --- ui_core.psm1 ---

# ==============================================================================
# ui_core.psm1 - 終端機基礎排版、字寬計算與頁首頁尾元件
# ==============================================================================

$global:WinToolWidth = 100

function Get-LineDivider {
    param([string]$Char = "─")
    return ($Char * $global:WinToolWidth)
}

function Get-VisualWidth {
    param([string]$Text)
    if ([string]::IsNullOrEmpty($Text)) { return 0 }
    $visWidth = 0
    foreach ($char in $Text.ToCharArray()) {
        $code = [int]$char
        if (($code -ge 0x1100 -and $code -le 0x115F) -or
            ($code -ge 0x2E80 -and $code -le 0x9FFF) -or
            ($code -ge 0xAC00 -and $code -le 0xD7AF) -or
            ($code -ge 0xF900 -and $code -le 0xFAFF) -or
            ($code -ge 0xFE10 -and $code -le 0xFE19) -or
            ($code -ge 0xFE30 -and $code -le 0xFE6F) -or
            ($code -ge 0xFF00 -and $code -le 0xFF60) -or
            ($code -ge 0xFFE0 -and $code -le 0xFFE6)) {
            $visWidth += 2
        } else {
            $visWidth += 1
        }
    }
    return $visWidth
}

function Limit-StringDisplayWidth {
    param(
        [string]$Text,
        [int]$MaxWidth
    )
    if ([string]::IsNullOrEmpty($Text) -or $MaxWidth -le 0) { return "" }
    if ((Get-VisualWidth -Text $Text) -le $MaxWidth) { return $Text }
    if ($MaxWidth -le 3) { return "." * $MaxWidth }

    $targetW = $MaxWidth - 3
    $accW    = 0
    $sb      = [System.Text.StringBuilder]::new()

    foreach ($char in $Text.ToCharArray()) {
        $charW = Get-VisualWidth -Text ([string]$char)
        if (($accW + $charW) -gt $targetW) { break }
        [void]$sb.Append($char)
        $accW += $charW
    }
    return "$($sb.ToString())..."
}

function Format-PadRight {
    param(
        [string]$Text,
        [int]$Width
    )
    $clipped  = Limit-StringDisplayWidth -Text $Text -MaxWidth $Width
    $visWidth = Get-VisualWidth -Text $clipped
    $pad      = [Math]::Max(0, $Width - $visWidth)
    return $clipped + (" " * $pad)
}

function Write-Status {
    param(
        [ValidateSet("INFO", "OK", "WARN", "ERR", "STEP")]
        [string]$Level = "INFO",
        [string]$Message
    )
    $colorMap = @{ "INFO" = "Cyan"; "OK" = "Green"; "WARN" = "Yellow"; "ERR" = "Red"; "STEP" = "Magenta" }
    Write-Host "[$Level] " -NoNewline -ForegroundColor $colorMap[$Level]
    Write-Host $Message
}

function Show-Header {
    param(
        [string]$Subtitle = "",
        [string]$RightTag = "",
        [string]$RootDir = $env:WIN_TOOL_ROOT
    )
    Clear-Host
    $cfg = Get-WinToolConfig -RootDir $RootDir
    $ver = Get-AppVersion -RootDir $RootDir
    $div = Get-LineDivider
    $w   = [int]$global:WinToolWidth

    Write-Host $div -ForegroundColor DarkCyan
    $baseTitle = " $($cfg.AppName) v$ver"
    $leftTitle = if ($Subtitle) { "$baseTitle  ›  $Subtitle" } else { $baseTitle }

    if (-not [string]::IsNullOrWhiteSpace($RightTag)) {
        $rightStr = "$RightTag "
        $rightW   = Get-VisualWidth -Text $rightStr
        $leftW    = [Math]::Max(10, $w - $rightW)
        Write-Host -NoNewline (Format-PadRight -Text $leftTitle -Width $leftW) -ForegroundColor Cyan
        Write-Host $rightStr -ForegroundColor Yellow
    } else {
        Write-Host $leftTitle -ForegroundColor Cyan
    }
    Write-Host $div -ForegroundColor DarkCyan
}

function Wait-UserPause {
    param([string]$Message = "<< 按 Enter 繼續 >>")
    Write-Host ""
    Write-Host $Message -ForegroundColor Yellow
    while ([Console]::ReadKey($true).Key -ne [ConsoleKey]::Enter) {}
}

function Confirm-CursorYesNo {
    param(
        [string]$Prompt = "確定要執行此操作嗎？",
        [bool]$DefaultYes = $false
    )

    $selectedYes = $DefaultYes
    Write-Host ""
    Write-Host " $Prompt" -ForegroundColor Yellow

    $optY = -1
    try { $optY = [Console]::CursorTop } catch {}
    $optX = 2

    $drawOptions = {
        if ($optY -ge 0) {
            try { [Console]::SetCursorPosition($optX, $optY) } catch {}
        }
        if ($selectedYes) {
            Write-Host " ▶ [ 是 ] " -NoNewline -ForegroundColor White -BackgroundColor DarkCyan
            Write-Host "   " -NoNewline
            Write-Host "   [ 否 ] " -NoNewline -ForegroundColor DarkGray
        } else {
            Write-Host "   [ 是 ] " -NoNewline -ForegroundColor DarkGray
            Write-Host "   " -NoNewline
            Write-Host " ▶ [ 否 ] " -NoNewline -ForegroundColor White -BackgroundColor DarkCyan
        }
    }

    & $drawOptions
    try { [Console]::CursorVisible = $false } catch {}
    try {
        while ($true) {
            $keyInfo = [Console]::ReadKey($true)
            $vKey    = $keyInfo.Key

            if ($vKey -in @([ConsoleKey]::LeftArrow, [ConsoleKey]::RightArrow, [ConsoleKey]::UpArrow, [ConsoleKey]::DownArrow, [ConsoleKey]::Tab)) {
                $selectedYes = -not $selectedYes
                & $drawOptions
            } elseif ($vKey -eq [ConsoleKey]::Y) {
                $selectedYes = $true
                & $drawOptions
                Write-Host ""
                return $true
            } elseif ($vKey -eq [ConsoleKey]::N -or $vKey -eq [ConsoleKey]::Escape) {
                $selectedYes = $false
                & $drawOptions
                Write-Host ""
                return $false
            } elseif ($vKey -eq [ConsoleKey]::Enter) {
                Write-Host ""
                return $selectedYes
            }
        }
    } finally {
        try { [Console]::CursorVisible = $true } catch {}
    }
}

# --- core_downloader.psm1 ---

# ==============================================================================
# core_downloader.psm1 - 支援 HTTP Range 斷線續傳與進度顯示的共用下載引擎
# ==============================================================================

function Invoke-ResumableDownload {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Url,

        [Parameter(Mandatory = $true)]
        [string]$DestinationPath,

        [string]$DisplayName = "",

        [switch]$Silent
    )

    if ([string]::IsNullOrWhiteSpace($DisplayName)) {
        $DisplayName = [System.IO.Path]::GetFileName($DestinationPath)
    }

    $destDir = [System.IO.Path]::GetDirectoryName($DestinationPath)
    if (-not [string]::IsNullOrWhiteSpace($destDir) -and -not (Test-Path $destDir)) {
        New-Item -ItemType Directory -Path $destDir -Force | Out-Null
    }

    $tempPartPath  = "$DestinationPath.part"
    $existingBytes = 0L

    if (Test-Path $tempPartPath) {
        $existingBytes = (Get-Item $tempPartPath).Length
    }

    $httpClient = $null
    $response   = $null
    $netStream  = $null
    $fileStream = $null

    try {
        $handler = New-Object System.Net.Http.HttpClientHandler
        $handler.AllowAutoRedirect = $true
        $handler.MaxAutomaticRedirections = 10

        $httpClient = New-Object System.Net.Http.HttpClient($handler)
        $httpClient.Timeout = [System.TimeSpan]::FromHours(2)
        $httpClient.DefaultRequestHeaders.Add("User-Agent", "W11Tool-Downloader/1.0")

        $request = New-Object System.Net.Http.HttpRequestMessage([System.Net.Http.HttpMethod]::Get, $Url)

        # 若存在暫存檔，帶入 Range 標頭請求斷線續傳
        if ($existingBytes -gt 0) {
            $request.Headers.Range = New-Object System.Net.Http.Headers.RangeHeaderValue($existingBytes, $null)
            if (-not $Silent) {
                Write-Status -Level "INFO" -Message "偵測到未完成檔案，嘗試從 $([Math]::Round($existingBytes / 1MB, 2)) MB 處斷線續傳：$DisplayName"
            }
        } else {
            if (-not $Silent) {
                Write-Status -Level "STEP" -Message "正在下載：$DisplayName"
            }
        }

        $response = $httpClient.SendAsync($request, [System.Net.Http.HttpCompletionOption]::ResponseHeadersRead).GetAwaiter().GetResult()

        # 處理 416 (Requested Range Not Satisfiable)：通常代表檔案已完整存在於 .part 中
        if ($response.StatusCode -eq [System.Net.HttpStatusCode]::RequestedRangeNotSatisfiable) {
            if (Test-Path $DestinationPath) { Remove-Item $DestinationPath -Force }
            Move-Item -Path $tempPartPath -Destination $DestinationPath -Force
            if (-not $Silent) {
                Write-Status -Level "OK" -Message "檔案已完整存在，驗證完成：$DisplayName"
            }
            return $true
        }

        if (-not $response.IsSuccessStatusCode) {
            $statusCode = [int]$response.StatusCode
            $reason     = $response.ReasonPhrase
            throw "伺服器回應錯誤 (HTTP $statusCode $reason)，URL: $Url"
        }

        # 判斷伺服器是否接受續傳 (206 Partial Content) 或要求重新下載 (200 OK)
        $isResuming = ($response.StatusCode -eq [System.Net.HttpStatusCode]::PartialContent)
        if ($existingBytes -gt 0 -and -not $isResuming) {
            if (-not $Silent) {
                Write-Status -Level "WARN" -Message "目標伺服器不支援斷線續傳，將從頭開始下載..."
            }
            $existingBytes = 0L
        }

        $contentLength = $response.Content.Headers.ContentLength
        $totalBytes    = if ($null -ne $contentLength) { $existingBytes + $contentLength } else { -1L }

        $fileMode   = if ($isResuming -and $existingBytes -gt 0) { [System.IO.FileMode]::Append } else { [System.IO.FileMode]::Create }
        $fileStream = New-Object System.IO.FileStream($tempPartPath, $fileMode, [System.IO.FileAccess]::Write, [System.IO.FileShare]::None, 65536)
        $netStream  = $response.Content.ReadAsStreamAsync().GetAwaiter().GetResult()

        $buffer          = New-Object byte[] 65536
        $downloadedBytes = $existingBytes
        $stopwatch       = [System.Diagnostics.Stopwatch]::StartNew()
        $lastUpdateMs    = 0L
        $lastBytes       = $downloadedBytes

        while (($bytesRead = $netStream.Read($buffer, 0, $buffer.Length)) -gt 0) {
            $fileStream.Write($buffer, 0, $bytesRead)
            $downloadedBytes += $bytesRead

            if (-not $Silent) {
                $elapsedMs = $stopwatch.ElapsedMilliseconds
                if (($elapsedMs - $lastUpdateMs) -ge 200) {
                    $deltaSec = ($elapsedMs - $lastUpdateMs) / 1000.0
                    $speedMBs = if ($deltaSec -gt 0) { (($downloadedBytes - $lastBytes) / 1MB) / $deltaSec } else { 0 }
                    $dlMB     = [Math]::Round($downloadedBytes / 1MB, 2)

                    if ($totalBytes -gt 0) {
                        $totMB   = [Math]::Round($totalBytes / 1MB, 2)
                        $percent = [Math]::Round(($downloadedBytes / $totalBytes) * 100, 1)
                        $barLen  = 25
                        $filled  = [Math]::Floor(($percent / 100) * $barLen)
                        $bar     = ("#" * $filled) + ("-" * ($barLen - $filled))
                        Write-Host ("`r  [{0}] {1,5:N1}% | {2} / {3} MB | {4,5:N2} MB/s   " -f $bar, $percent, $dlMB, $totMB, $speedMBs) -NoNewline -ForegroundColor Cyan
                    } else {
                        Write-Host ("`r  已下載: {0} MB | 速度: {1,5:N2} MB/s   " -f $dlMB, $speedMBs) -NoNewline -ForegroundColor Cyan
                    }

                    $lastUpdateMs = $elapsedMs
                    $lastBytes    = $downloadedBytes
                }
            }
        }

        $fileStream.Flush()
        $fileStream.Close()
        $fileStream = $null
        $netStream.Close()
        $netStream = $null

        if (-not $Silent) { Write-Host "" }

        if ($totalBytes -gt 0 -and $downloadedBytes -lt $totalBytes) {
            throw "連線意外中斷，檔案尚未下載完整 ($downloadedBytes / $totalBytes bytes)。下次執行將自動續傳。"
        }

        if (Test-Path $DestinationPath) { Remove-Item $DestinationPath -Force }
        Move-Item -Path $tempPartPath -Destination $DestinationPath -Force

        if (-not $Silent) {
            Write-Status -Level "OK" -Message "下載完成：$DisplayName"
        }
        return $true
    }
    catch {
        if (-not $Silent) { Write-Host "" }
        $errMsg = $_.Exception.Message
        if ($_.Exception.InnerException) {
            $errMsg += " ($($_.Exception.InnerException.Message))"
        }
        Write-Status -Level "ERR" -Message "下載發生錯誤 [$DisplayName]：$errMsg"
        Write-Host "  [提示] 已保留暫存進度檔 (.part)，排除網路問題後重新執行即可繼續下載。" -ForegroundColor DarkGray
        return $false
    }
    finally {
        if ($null -ne $fileStream) { $fileStream.Dispose() }
        if ($null -ne $netStream)  { $netStream.Dispose() }
        if ($null -ne $response)   { $response.Dispose() }
        if ($null -ne $httpClient) { $httpClient.Dispose() }
    }
}

# --- core_github_api.psm1 ---

# ==============================================================================
# core_github_api.psm1 - 共用 GitHub Releases API 查詢與錯誤處理模組
# ==============================================================================

function Get-GitHubApiHeaders {
    param(
        [string]$UserAgent = "W11Tool-PowerShell"
    )
    $headers = @{
        "User-Agent" = $UserAgent
        "Accept"     = "application/vnd.github+json"
    }
    if (-not [string]::IsNullOrWhiteSpace($env:GITHUB_TOKEN)) {
        $headers["Authorization"] = "Bearer $($env:GITHUB_TOKEN)"
    }
    return $headers
}

function Get-GitHubReleaseInfo {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Repo,

        [string]$Tag = "",

        [int]$TimeoutSec = 15,

        [string]$UserAgent = "W11Tool-PowerShell"
    )

    $headers = Get-GitHubApiHeaders -UserAgent $UserAgent
    $apiUrl  = if ([string]::IsNullOrWhiteSpace($Tag)) {
        "https://api.github.com/repos/$Repo/releases/latest"
    } else {
        "https://api.github.com/repos/$Repo/releases/tags/$Tag"
    }

    try {
        return Invoke-RestMethod -Uri $apiUrl -Headers $headers -TimeoutSec $TimeoutSec -ErrorAction Stop
    }
    catch {
        $statusCode = $null
        $resetHint  = ""

        if ($_.Exception.PSObject.Properties.Match('Response').Count -gt 0 -and $_.Exception.Response) {
            $resp = $_.Exception.Response
            try {
                $statusCode = [int]$resp.StatusCode
            } catch {
                try { $statusCode = [int]$resp.StatusCode.value__ } catch {}
            }

            try {
                $resetUnix = $resp.Headers["X-RateLimit-Reset"]
                if ($resetUnix -match '^\d+$') {
                    $resetTime = [DateTimeOffset]::FromUnixTimeSeconds([long]$resetUnix).LocalDateTime.ToString("HH:mm:ss")
                    $resetHint = "（預計 $resetTime 重置配額，或設定 GITHUB_TOKEN 環境變數提高上限）"
                }
            } catch {}
        }

        if ($statusCode -eq 403) {
            throw "GitHub API 請求次數已達上限 (Rate Limit)$resetHint。"
        } elseif ($statusCode -eq 404) {
            throw "找不到專案 ($Repo) 或指定的版本標籤 ($Tag)。"
        } else {
            throw "無法取得 GitHub Release 資訊 ($Repo)：$($_.Exception.Message)"
        }
    }
}

function Select-GitHubReleaseAsset {
    param(
        [Parameter(Mandatory = $true)]
        $Release,

        [string]$Pattern = "*",

        [switch]$AllowInteractive
    )

    $assets = @($Release.assets)
    if ($assets.Count -eq 0) {
        return $null
    }

    $effectivePattern = if ([string]::IsNullOrWhiteSpace($Pattern)) { "*" } else { $Pattern }
    $matched = @($assets | Where-Object { $_.name -like $effectivePattern })

    if ($matched.Count -eq 1) {
        return $matched[0]
    }

    if (-not $AllowInteractive) {
        if ($matched.Count -gt 1) { return $matched[0] }
        return ($assets | Select-Object -First 1)
    }

    $candidateList = if ($matched.Count -gt 1) { $matched } else { $assets }
    $tagName       = $Release.tag_name

    if (Get-Command -Name "Write-Status" -ErrorAction SilentlyContinue) {
        Write-Status -Level "INFO" -Message "版本 $tagName 找到多個檔案，請選擇要下載的項目："
    } else {
        Write-Host "[INFO] 版本 $tagName 找到多個檔案，請選擇要下載的項目：" -ForegroundColor Cyan
    }

    for ($i = 0; $i -lt $candidateList.Count; $i++) {
        $sizeMB = [Math]::Round($candidateList[$i].size / 1MB, 2)
        Write-Host ("  [{0}] {1} ({2} MB)" -f ($i + 1), $candidateList[$i].name, $sizeMB)
    }
    Write-Host "  [0] 跳過此專案"

    $pick = (Read-Host "請輸入編號").Trim()
    if ($pick -match '^\d+$' -and [int]$pick -ge 1 -and [int]$pick -le $candidateList.Count) {
        return $candidateList[[int]$pick - 1]
    }
    return $null
}

# --- ui_cursor_menu.psm1 ---

# ==============================================================================
# ui_cursor_menu.psm1 - 單選游標選單引擎 (Invoke-CursorMenu)
# ==============================================================================

function Write-CursorMenuRow {
    param(
        [hashtable]$Item,
        [int]$KeyColWidth,
        [int]$Width,
        [bool]$IsSelected,
        [int]$CursorY = -1
    )

    if ($CursorY -ge 0) {
        try { [Console]::SetCursorPosition(0, $CursorY) } catch {}
    }

    $bg      = if ($IsSelected) { @{ BackgroundColor = "DarkCyan" } } else { @{} }
    $pointer = if ($IsSelected) { " ▶ " } else { "   " }
    $keyStr  = if ($Item.Key) { ([string]$Item.Key).ToUpper() } else { "" }
    $keyBox  = if ($keyStr.Length -ge 2) { "[$keyStr]" } else { "[ $keyStr]" }
    $keyText = Format-PadRight -Text $keyBox -Width $KeyColWidth

    $labelText = [string]$Item.Label
    $tagText   = if ($Item.Tag) { [string]$Item.Tag } else { "" }

    $usedW = (Get-VisualWidth -Text $pointer) + $KeyColWidth + 1
    $tagW  = if ($tagText) { (Get-VisualWidth -Text $tagText) + 2 } else { 0 }
    $mainW = [Math]::Max(10, $Width - $usedW - $tagW)

    Write-Host $pointer -NoNewline -ForegroundColor $(if ($IsSelected) { "Yellow" } else { "Cyan" }) @bg
    Write-Host "$keyText " -NoNewline -ForegroundColor Yellow @bg
    Write-Host (Format-PadRight -Text $labelText -Width $mainW) -NoNewline -ForegroundColor White @bg

    if ($tagText) {
        $tagFg = if ($Item.TagColor) { $Item.TagColor } else { "Green" }
        Write-Host " $tagText " -ForegroundColor $tagFg @bg
    } else {
        Write-Host "" @bg
    }
}

function Invoke-CursorMenu {
    param(
        [string]$Subtitle = "",
        [array]$MenuItems,
        [array]$FooterItems = @(
            @{ Key = "0"; Label = "返回主選單"; Action = { return "RETURN" }; NoPause = $true }
        ),
        [scriptblock]$RenderHeaderExtra = $null,
        [scriptblock]$CustomKeyHandler = $null,
        [string]$RootDir = $env:WIN_TOOL_ROOT
    )

    $w             = [int]$global:WinToolWidth
    $selectedIndex = 0
    $digitBuffer   = ""
    $lastDigitTime = [DateTime]::MinValue

    while ($true) {
        Show-Header -Subtitle $Subtitle -RootDir $RootDir
        if ($null -ne $RenderHeaderExtra) { & $RenderHeaderExtra }

        $selectableEntries = [System.Collections.Generic.List[PSCustomObject]]::new()
        $keyColWidth = 4
        foreach ($m in @($MenuItems) + @($FooterItems)) {
            if ($null -ne $m -and -not $m.Separator -and $m.Key) {
                $kStr = ([string]$m.Key).Trim()
                $boxW = if ($kStr.Length -ge 2) { $kStr.Length + 2 } else { 4 }
                if ($boxW -gt $keyColWidth) { $keyColWidth = $boxW }
            }
        }

        foreach ($item in $MenuItems) {
            if ($null -eq $item) { continue }
            if ($item.Separator) { Write-Host ""; continue }
            $rowY = -1; try { $rowY = [Console]::CursorTop } catch {}
            [void]$selectableEntries.Add([PSCustomObject]@{ Item = $item; CursorY = $rowY })
            Write-CursorMenuRow -Item $item -KeyColWidth $keyColWidth -Width $w -IsSelected $false
        }

        if ($null -ne $FooterItems -and $FooterItems.Count -gt 0) {
            Write-Host (Get-LineDivider) -ForegroundColor DarkCyan
            foreach ($fItem in $FooterItems) {
                if ($null -eq $fItem) { continue }
                $fRowY = -1; try { $fRowY = [Console]::CursorTop } catch {}
                [void]$selectableEntries.Add([PSCustomObject]@{ Item = $fItem; CursorY = $fRowY })
                Write-CursorMenuRow -Item $fItem -KeyColWidth $keyColWidth -Width $w -IsSelected $false
            }
        }

        Write-Host (Get-LineDivider) -ForegroundColor DarkCyan
        $descBarY = -1; try { $descBarY = [Console]::CursorTop } catch {}
        Write-Host ""
        Write-Host (Get-LineDivider) -ForegroundColor DarkCyan
        Write-Host " 操作提示：↑↓ 移動游標  │  Enter 確認  │  輸入編號直達  │  Esc / 0 返回" -ForegroundColor DarkGray
        Write-Host (Get-LineDivider) -ForegroundColor DarkCyan
        $bottomY = -1; try { $bottomY = [Console]::CursorTop } catch {}

        if ($selectableEntries.Count -eq 0) { return }
        if ($selectedIndex -ge $selectableEntries.Count) { $selectedIndex = $selectableEntries.Count - 1 }

        $updateDescBar = {
            param([hashtable]$TargetItem)
            if ($descBarY -ge 0) {
                try { [Console]::SetCursorPosition(0, $descBarY) } catch {}
                $descTxt = if ($TargetItem.Desc) { $TargetItem.Desc } else { $TargetItem.Label }
                Write-Host (Format-PadRight -Text " 說明：$descTxt" -Width $w) -NoNewline -ForegroundColor Cyan
            }
        }

        $initEntry = $selectableEntries[$selectedIndex]
        Write-CursorMenuRow -Item $initEntry.Item -KeyColWidth $keyColWidth -Width $w -IsSelected $true -CursorY $initEntry.CursorY
        & $updateDescBar $initEntry.Item
        $digitBuffer = ""

        try { [Console]::CursorVisible = $false } catch {}
        try {
            while ($true) {
                $keyInfo   = [Console]::ReadKey($true)
                $vKey      = $keyInfo.Key
                $charUpper = ([string]$keyInfo.KeyChar).ToUpper()

                if ($vKey -in @([ConsoleKey]::UpArrow, [ConsoleKey]::DownArrow)) {
                    $digitBuffer = ""
                    $prevIdx = $selectedIndex
                    $delta   = if ($vKey -eq [ConsoleKey]::UpArrow) { -1 } else { 1 }
                    $selectedIndex = ($selectedIndex + $delta + $selectableEntries.Count) % $selectableEntries.Count
                    if ($prevIdx -ne $selectedIndex) {
                        $oldE = $selectableEntries[$prevIdx]
                        $newE = $selectableEntries[$selectedIndex]
                        Write-CursorMenuRow -Item $oldE.Item -KeyColWidth $keyColWidth -Width $w -IsSelected $false -CursorY $oldE.CursorY
                        Write-CursorMenuRow -Item $newE.Item -KeyColWidth $keyColWidth -Width $w -IsSelected $true -CursorY $newE.CursorY
                        & $updateDescBar $newE.Item
                    }
                    continue
                }

                $restoreCursor = {
                    if ($bottomY -ge 0) { try { [Console]::SetCursorPosition(0, $bottomY) } catch {} }
                    try { [Console]::CursorVisible = $true } catch {}
                }

                if ($vKey -eq [ConsoleKey]::Escape) { & $restoreCursor; return }

                if ($vKey -eq [ConsoleKey]::Enter) {
                    & $restoreCursor
                    $targetItem = $selectableEntries[$selectedIndex].Item
                    if ($targetItem.Action) {
                        try {
                            $res = & $targetItem.Action
                            if ($res -eq "RETURN") { return }
                            if ($res -eq "EXIT")   { exit 0 }
                            if (-not $targetItem.NoPause) { Wait-UserPause }
                        } catch {
                            Write-Host ""; Write-Status -Level "ERR" -Message $_.Exception.Message; Wait-UserPause
                        }
                    }
                    break
                }

                if ($null -ne $CustomKeyHandler) {
                    & $restoreCursor
                    $customRes = & $CustomKeyHandler $keyInfo
                    if ($customRes -eq "RETURN")  { return }
                    if ($customRes -eq "EXIT")    { exit 0 }
                    if ($customRes -eq "REFRESH") { break }
                    try { [Console]::CursorVisible = $false } catch {}
                }

                if (-not [string]::IsNullOrWhiteSpace($charUpper)) {
                    $now = Get-Date
                    if ($charUpper -match '^\d$') {
                        $digitBuffer = if (($now - $lastDigitTime).TotalMilliseconds -gt 700) { $charUpper } else { $digitBuffer + $charUpper }
                        $lastDigitTime = $now
                    } else {
                        $digitBuffer = $charUpper
                    }

                    $matchedEntry = $selectableEntries | Where-Object { $_.Item.Key -and (([string]$_.Item.Key).ToUpper() -eq $digitBuffer) } | Select-Object -First 1

                    if ($null -eq $matchedEntry -and $digitBuffer.Length -eq 1 -and $digitBuffer -match '^\d$') {
                        $hasMultiPrefix = $selectableEntries | Where-Object { $_.Item.Key -and $_.Item.Key.Length -gt 1 -and $_.Item.Key.StartsWith($digitBuffer) } | Select-Object -First 1
                        if ($null -ne $hasMultiPrefix) {
                            $waitEnd = (Get-Date).AddMilliseconds(450)
                            while ((Get-Date) -lt $waitEnd -and -not [Console]::KeyAvailable) { Start-Sleep -Milliseconds 25 }
                            if ([Console]::KeyAvailable) { continue }
                        }
                    }

                    if ($null -ne $matchedEntry) {
                        $digitBuffer = ""
                        & $restoreCursor
                        $targetItem = $matchedEntry.Item
                        if ($targetItem.Action) {
                            try {
                                $res = & $targetItem.Action
                                if ($res -eq "RETURN") { return }
                                if ($res -eq "EXIT")   { exit 0 }
                                if (-not $targetItem.NoPause) { Wait-UserPause }
                            } catch {
                                Write-Host ""; Write-Status -Level "ERR" -Message $_.Exception.Message; Wait-UserPause
                            }
                        }
                        break
                    }
                }
            }
        }
        finally {
            try { [Console]::CursorVisible = $true } catch {}
        }
    }
}

# --- ui_multiselect_menu.psm1 ---

# ==============================================================================
# ui_multiselect_menu.psm1 - 雙區多選分頁引擎 (Invoke-MultiSelectMenu)
# 支援 DoubleColumn (雙欄網格) 與 SingleColumnDetail (單欄明細)
# ==============================================================================

function Format-SelectedIndexSummary {
    param([System.Collections.Generic.HashSet[int]]$SelectedSet)
    if ($null -eq $SelectedSet -or $SelectedSet.Count -eq 0) { return "（尚未勾選任何項目）" }
    return Limit-StringDisplayWidth -Text ((@($SelectedSet | Sort-Object)) -join ", ") -MaxWidth 62
}

function Write-MultiSelectDoubleCell {
    param(
        [hashtable]$CellData,
        [int]$ColWidth,
        [bool]$IsSelected,
        [bool]$IsChecked
    )
    $bg      = if ($IsSelected) { @{ BackgroundColor = "DarkCyan" } } else { @{} }
    $pointer = if ($IsSelected) { "▶ " } else { "  " }
    $chkBox  = if ($IsChecked)  { "[○]" } else { "[$([char]0x3000)]" }
    $numStr  = "[{0,2}]" -f $CellData.Number
    $catStr  = if ($CellData.Cat) { "[$($CellData.Cat)] " } else { "" }
    $tagStr  = if ($CellData.Tag) { [string]$CellData.Tag } else { "" }

    $tagW    = if ($tagStr) { (Get-VisualWidth -Text $tagStr) + 1 } else { 0 }
    $nameMax = [Math]::Max(6, $ColWidth - 12 - $tagW)
    $nameStr = Format-PadRight -Text "$catStr$($CellData.Name)" -Width $nameMax

    Write-Host $pointer -NoNewline -ForegroundColor $(if ($IsSelected) { "Yellow" } else { "White" }) @bg
    Write-Host $chkBox -NoNewline -ForegroundColor $(if ($IsChecked) { "Green" } elseif ($IsSelected) { "Gray" } else { "DarkGray" }) @bg
    Write-Host " $numStr " -NoNewline -ForegroundColor $(if ($IsSelected) { "Yellow" } else { "Cyan" }) @bg
    Write-Host $nameStr -NoNewline -ForegroundColor White @bg
    if ($tagStr) {
        $tagFg = if ($CellData.TagColor) { $CellData.TagColor } else { "Green" }
        Write-Host " $tagStr" -NoNewline -ForegroundColor $tagFg @bg
    }
}

function Write-MultiSelectDoubleRow {
    param(
        [int]$RowIndex,
        [array]$RowPairs,
        [int]$ColWidth,
        [int]$CursorZone,
        [int]$CursorItemPos,
        [System.Collections.Generic.HashSet[int]]$SelectedSet
    )
    $pair = $RowPairs[$RowIndex]
    if ($pair.CursorY -ge 0) { try { [Console]::SetCursorPosition(0, $pair.CursorY) } catch {} }

    $left = $pair.Left
    Write-MultiSelectDoubleCell -CellData $left -ColWidth $ColWidth -IsSelected ($CursorZone -eq 0 -and $CursorItemPos -eq $left.PagePos) -IsChecked ($SelectedSet.Contains($left.Number))

    if ($null -ne $pair.Right) {
        Write-Host " │ " -NoNewline -ForegroundColor DarkGray
        $right = $pair.Right
        Write-MultiSelectDoubleCell -CellData $right -ColWidth $ColWidth -IsSelected ($CursorZone -eq 0 -and $CursorItemPos -eq $right.PagePos) -IsChecked ($SelectedSet.Contains($right.Number))
    } else {
        Write-Host (" " * ($ColWidth + 3)) -NoNewline
    }
    Write-Host ""
}

function Write-MultiSelectDetailRow {
    param(
        [hashtable]$DetailEntry,
        [int]$Width,
        [bool]$IsSelected,
        [bool]$IsChecked
    )
    if ($DetailEntry.CursorY -ge 0) { try { [Console]::SetCursorPosition(0, $DetailEntry.CursorY) } catch {} }

    $bg      = if ($IsSelected) { @{ BackgroundColor = "DarkCyan" } } else { @{} }
    $pointer = if ($IsSelected) { "▶ " } else { "  " }
    $chkBox  = if ($IsChecked)  { "[○]" } else { "[$([char]0x3000)]" }
    $numStr  = "[{0,2}]" -f $DetailEntry.Number

    $col1W   = 32; $col2W = 18; $col3W = [Math]::Max(15, $Width - 12 - $col1W - $col2W)
    $nameCol = Format-PadRight -Text $DetailEntry.Name -Width $col1W
    $c2Text  = Format-PadRight -Text ([string]$DetailEntry.Col2) -Width $col2W
    $c3Text  = Format-PadRight -Text ([string]$DetailEntry.Col3) -Width $col3W
    $c2Color = if ($DetailEntry.Col2Color) { $DetailEntry.Col2Color } else { "Cyan" }
    $c3Color = if ($DetailEntry.Col3Color) { $DetailEntry.Col3Color } else { "DarkGray" }

    Write-Host $pointer -NoNewline -ForegroundColor $(if ($IsSelected) { "Yellow" } else { "White" }) @bg
    Write-Host $chkBox -NoNewline -ForegroundColor $(if ($IsChecked) { "Green" } elseif ($IsSelected) { "Gray" } else { "DarkGray" }) @bg
    Write-Host " $numStr " -NoNewline -ForegroundColor $(if ($IsSelected) { "Yellow" } else { "Cyan" }) @bg
    Write-Host $nameCol -NoNewline -ForegroundColor White @bg
    Write-Host $c2Text -NoNewline -ForegroundColor $c2Color @bg
    Write-Host $c3Text -ForegroundColor $c3Color @bg
}

function Write-MultiSelectActionRow {
    param(
        [hashtable]$ActionBtn,
        [int]$Width,
        [bool]$IsSelected,
        [System.Collections.Generic.HashSet[int]]$SelectedSet
    )
    if ($ActionBtn.CursorY -ge 0) { try { [Console]::SetCursorPosition(0, $ActionBtn.CursorY) } catch {} }

    $bg      = if ($IsSelected) { @{ BackgroundColor = "DarkCyan" } } else { @{} }
    $pointer = if ($IsSelected) { " ▶ " } else { "   " }
    $label   = if ($ActionBtn.IsPrimaryExecute) {
        $prefix = if ($ActionBtn.ExecutePrefix) { $ActionBtn.ExecutePrefix } else { "執行已勾選的項目：" }
        "$prefix$(Format-SelectedIndexSummary -SelectedSet $SelectedSet)"
    } elseif ($ActionBtn.Key) {
        "[{0}] {1}" -f ([string]$ActionBtn.Key).ToUpper(), $ActionBtn.Label
    } else {
        [string]$ActionBtn.Label
    }

    $fg = if ($ActionBtn.IsPrimaryExecute) {
        if ($SelectedSet.Count -gt 0) { "Green" } elseif ($IsSelected) { "Yellow" } else { "DarkGray" }
    } elseif ($IsSelected) { "Yellow" } else { "White" }

    Write-Host (Format-PadRight -Text "$pointer$label" -Width $Width) -ForegroundColor $fg @bg
}

function Invoke-MultiSelectMenu {
    param(
        [string]$Subtitle = "",
        [array]$Items,
        [ValidateSet("DoubleColumn", "SingleColumnDetail")]
        [string]$LayoutMode = "DoubleColumn",
        [int]$PageSize = 24,
        [scriptblock]$FormatItem,
        [scriptblock]$RenderHeaderExtra = $null,
        [string]$ExecutePrefix = "執行已勾選的項目：",
        [scriptblock]$OnExecuteSelected,
        [array]$ActionButtons = @(),
        [scriptblock]$CustomKeyHandler = $null,
        [string]$RootDir = $env:WIN_TOOL_ROOT
    )

    $w             = [int]$global:WinToolWidth
    $colWidth      = [Math]::Floor(($w - 3) / 2)
    $selectedSet   = [System.Collections.Generic.HashSet[int]]::new()
    $page          = 0
    $cursorZone    = 0
    $cursorItemPos = 0
    $cursorActPos  = 0
    $formatCache   = @{}

    while ($true) {
        $totalItems = $Items.Count
        $totalPages = [Math]::Max(1, [Math]::Ceiling($totalItems / $PageSize))
        $page       = [Math]::Max(0, [Math]::Min($page, $totalPages - 1))

        $pageTag = if ($totalPages -gt 1) { "第 $($page + 1) / $totalPages 頁 (已勾選 $($selectedSet.Count) 項)" } else { "已勾選 $($selectedSet.Count) 項" }
        Show-Header -Subtitle $Subtitle -RightTag $pageTag -RootDir $RootDir
        if ($null -ne $RenderHeaderExtra) { & $RenderHeaderExtra }

        $startIdx  = $page * $PageSize
        $endIdx    = [Math]::Min($startIdx + $PageSize - 1, $totalItems - 1)
        $pageCount = if ($totalItems -gt 0) { $endIdx - $startIdx + 1 } else { 0 }

        $pageCells = [System.Collections.Generic.List[hashtable]]::new()
        for ($i = 0; $i -lt $pageCount; $i++) {
            $globalIdx = $startIdx + $i
            if (-not $formatCache.ContainsKey($globalIdx)) {
                $formatCache[$globalIdx] = & $FormatItem $Items[$globalIdx] $globalIdx
            }
            $formatted = $formatCache[$globalIdx].Clone()
            $formatted["Number"]  = $globalIdx + 1
            $formatted["PagePos"] = $i
            [void]$pageCells.Add($formatted)
        }

        if ($pageCount -eq 0) { $cursorZone = 1 }
        elseif ($cursorItemPos -ge $pageCount) { $cursorItemPos = $pageCount - 1 }

        $rowPairs = @(); $halfRows = 0; $detailRows = @()

        if ($LayoutMode -eq "DoubleColumn") {
            $halfRows = [Math]::Ceiling($pageCount / 2)
            for ($r = 0; $r -lt $halfRows; $r++) {
                $rowY = -1; try { $rowY = [Console]::CursorTop } catch {}
                $rightPos  = $r + $halfRows
                $rightCell = if ($rightPos -lt $pageCount) { $pageCells[$rightPos] } else { $null }
                $rowPairs += @{ RowIndex = $r; CursorY = $rowY; Left = $pageCells[$r]; Right = $rightCell }
                Write-MultiSelectDoubleRow -RowIndex $r -RowPairs $rowPairs -ColWidth $colWidth -CursorZone $cursorZone -CursorItemPos $cursorItemPos -SelectedSet $selectedSet
            }
        } else {
            for ($i = 0; $i -lt $pageCount; $i++) {
                $rowY = -1; try { $rowY = [Console]::CursorTop } catch {}
                $entry = $pageCells[$i]; $entry["CursorY"] = $rowY; $detailRows += $entry
                Write-MultiSelectDetailRow -DetailEntry $entry -Width $w -IsSelected ($cursorZone -eq 0 -and $cursorItemPos -eq $i) -IsChecked ($selectedSet.Contains($entry.Number))
            }
        }

        Write-Host (Get-LineDivider) -ForegroundColor DarkCyan
        $runtimeActions = [System.Collections.Generic.List[hashtable]]::new()
        [void]$runtimeActions.Add(@{ Id = "__EXEC__"; IsPrimaryExecute = $true; ExecutePrefix = $ExecutePrefix; Key = ""; Label = ""; CursorY = -1 })
        foreach ($btn in $ActionButtons) {
            if ($null -ne $btn) {
                [void]$runtimeActions.Add(@{ Id = $btn.Id; IsPrimaryExecute = $false; Key = $btn.Key; Label = $btn.Label; Action = $btn.Action; CursorY = -1 })
            }
        }
        if ($cursorActPos -ge $runtimeActions.Count) { $cursorActPos = 0 }

        for ($a = 0; $a -lt $runtimeActions.Count; $a++) {
            $aY = -1; try { $aY = [Console]::CursorTop } catch {}
            $runtimeActions[$a].CursorY = $aY
            Write-MultiSelectActionRow -ActionBtn $runtimeActions[$a] -Width $w -IsSelected ($cursorZone -eq 1 -and $cursorActPos -eq $a) -SelectedSet $selectedSet
        }

        Write-Host (Get-LineDivider) -ForegroundColor DarkCyan
        $descBarY = -1; try { $descBarY = [Console]::CursorTop } catch {}
        Write-Host ""
        Write-Host (Get-LineDivider) -ForegroundColor DarkCyan
        $pageNavHint = if ($totalPages -gt 1) { " │ PgUp/PgDn 翻頁" } else { "" }
        Write-Host " 操作：↑↓←→ 移動 │ Enter/Space 勾選或執行 │ Tab 跳至底部動作列$pageNavHint │ Esc 返回" -ForegroundColor DarkGray
        Write-Host (Get-LineDivider) -ForegroundColor DarkCyan
        $bottomY = -1; try { $bottomY = [Console]::CursorTop } catch {}

        $updateMultiDescBar = {
            if ($descBarY -lt 0) { return }
            try { [Console]::SetCursorPosition(0, $descBarY) } catch {}
            $descTxt = if ($cursorZone -eq 0 -and $pageCount -gt 0) {
                $currCell = $pageCells[$cursorItemPos]; if ($currCell.Desc) { $currCell.Desc } else { $currCell.Name }
            } elseif ($cursorZone -eq 1 -and $runtimeActions.Count -gt 0) {
                $currBtn = $runtimeActions[$cursorActPos]; if ($currBtn.IsPrimaryExecute) { "立即批次執行所有已勾選的項目" } else { $currBtn.Label }
            } else { "" }
            Write-Host (Format-PadRight -Text " 說明：$descTxt" -Width $w) -NoNewline -ForegroundColor Cyan
        }

        $redrawItemPos = {
            param([int]$Pos)
            if ($Pos -lt 0 -or $Pos -ge $pageCount) { return }
            if ($LayoutMode -eq "DoubleColumn") {
                $rIdx = if ($Pos -lt $halfRows) { $Pos } else { $Pos - $halfRows }
                Write-MultiSelectDoubleRow -RowIndex $rIdx -RowPairs $rowPairs -ColWidth $colWidth -CursorZone $cursorZone -CursorItemPos $cursorItemPos -SelectedSet $selectedSet
            } else {
                $ent = $detailRows[$Pos]
                Write-MultiSelectDetailRow -DetailEntry $ent -Width $w -IsSelected ($cursorZone -eq 0 -and $cursorItemPos -eq $Pos) -IsChecked ($selectedSet.Contains($ent.Number))
            }
            & $updateMultiDescBar
        }

        $redrawActionPos = {
            param([int]$ActPos)
            if ($ActPos -lt 0 -or $ActPos -ge $runtimeActions.Count) { return }
            Write-MultiSelectActionRow -ActionBtn $runtimeActions[$ActPos] -Width $w -IsSelected ($cursorZone -eq 1 -and $cursorActPos -eq $ActPos) -SelectedSet $selectedSet
            & $updateMultiDescBar
        }

        & $updateMultiDescBar

        try { [Console]::CursorVisible = $false } catch {}
        try {
            while ($true) {
                $keyInfo   = [Console]::ReadKey($true)
                $vKey      = $keyInfo.Key
                $charUpper = ([string]$keyInfo.KeyChar).ToUpper()

                if ($vKey -in @([ConsoleKey]::PageDown, [ConsoleKey]::PageUp) -and $totalPages -gt 1) {
                    $delta = if ($vKey -eq [ConsoleKey]::PageDown) { 1 } else { -1 }
                    $page  = ($page + $delta + $totalPages) % $totalPages
                    $cursorZone = 0; $cursorItemPos = 0
                    break
                }

                if ($vKey -eq [ConsoleKey]::Tab) {
                    if ($cursorZone -eq 0) {
                        $oldItem = $cursorItemPos; $cursorZone = 1; $cursorActPos = 0
                        & $redrawItemPos $oldItem; & $redrawActionPos 0
                    } elseif ($pageCount -gt 0) {
                        $oldAct = $cursorActPos; $cursorZone = 0
                        & $redrawActionPos $oldAct; & $redrawItemPos $cursorItemPos
                    }
                    continue
                }

                if ($vKey -eq [ConsoleKey]::UpArrow) {
                    if ($cursorZone -eq 1) {
                        $oldAct = $cursorActPos
                        if ($cursorActPos -gt 0) {
                            $cursorActPos--; & $redrawActionPos $oldAct; & $redrawActionPos $cursorActPos
                        } elseif ($pageCount -gt 0) {
                            $cursorZone = 0
                            $cursorItemPos = if ($LayoutMode -eq "DoubleColumn") { $halfRows - 1 } else { $pageCount - 1 }
                            & $redrawActionPos $oldAct; & $redrawItemPos $cursorItemPos
                        }
                    } else {
                        $oldItem = $cursorItemPos
                        $atTop   = if ($LayoutMode -eq "DoubleColumn") { $cursorItemPos -eq 0 -or $cursorItemPos -eq $halfRows } else { $cursorItemPos -eq 0 }
                        if ($atTop) {
                            $cursorZone = 1; $cursorActPos = $runtimeActions.Count - 1
                            & $redrawItemPos $oldItem; & $redrawActionPos $cursorActPos
                        } else {
                            $cursorItemPos--; & $redrawItemPos $oldItem; & $redrawItemPos $cursorItemPos
                        }
                    }
                    continue
                }

                if ($vKey -eq [ConsoleKey]::DownArrow) {
                    if ($cursorZone -eq 0) {
                        $oldItem  = $cursorItemPos
                        $atBottom = if ($LayoutMode -eq "DoubleColumn") { $cursorItemPos -eq ($halfRows - 1) -or $cursorItemPos -eq ($pageCount - 1) } else { $cursorItemPos -eq ($pageCount - 1) }
                        if ($atBottom) {
                            $cursorZone = 1; $cursorActPos = 0
                            & $redrawItemPos $oldItem; & $redrawActionPos 0
                        } else {
                            $cursorItemPos++; & $redrawItemPos $oldItem; & $redrawItemPos $cursorItemPos
                        }
                    } else {
                        $oldAct = $cursorActPos
                        if ($cursorActPos -lt ($runtimeActions.Count - 1)) {
                            $cursorActPos++; & $redrawActionPos $oldAct; & $redrawActionPos $cursorActPos
                        } elseif ($pageCount -gt 0) {
                            $cursorZone = 0; $cursorItemPos = 0
                            & $redrawActionPos $oldAct; & $redrawItemPos 0
                        }
                    }
                    continue
                }

                if ($vKey -in @([ConsoleKey]::LeftArrow, [ConsoleKey]::RightArrow) -and $cursorZone -eq 0 -and $LayoutMode -eq "DoubleColumn" -and $pageCount -gt $halfRows) {
                    $oldItem = $cursorItemPos
                    $cursorItemPos = if ($cursorItemPos -lt $halfRows) { [Math]::Min($cursorItemPos + $halfRows, $pageCount - 1) } else { $cursorItemPos - $halfRows }
                    if ($oldItem -ne $cursorItemPos) { & $redrawItemPos $oldItem; & $redrawItemPos $cursorItemPos }
                    continue
                }

                $restoreCursor = {
                    if ($bottomY -ge 0) { try { [Console]::SetCursorPosition(0, $bottomY) } catch {} }
                    try { [Console]::CursorVisible = $true } catch {}
                }

                if ($vKey -eq [ConsoleKey]::Escape) { & $restoreCursor; return }

                if ($vKey -in @([ConsoleKey]::Spacebar, [ConsoleKey]::Enter) -or $keyInfo.KeyChar -eq ' ') {
                    if ($cursorZone -eq 0 -and $pageCount -gt 0) {
                        $itemNum = $pageCells[$cursorItemPos].Number
                        if (-not $selectedSet.Remove($itemNum)) { [void]$selectedSet.Add($itemNum) }
                        & $redrawItemPos $cursorItemPos
                        & $redrawActionPos 0
                        try {
                            $newTag   = if ($totalPages -gt 1) { "第 $($page + 1) / $totalPages 頁 (已勾選 $($selectedSet.Count) 項)" } else { "已勾選 $($selectedSet.Count) 項" }
                            $rightStr = "$newTag "
                            [Console]::SetCursorPosition([Math]::Max(0, $w - (Get-VisualWidth -Text $rightStr)), 1)
                            Write-Host $rightStr -NoNewline -ForegroundColor Yellow
                        } catch {}
                        continue
                    }

                    if ($cursorZone -eq 1) {
                        $btn = $runtimeActions[$cursorActPos]
                        if ($btn.IsPrimaryExecute) {
                            if ($selectedSet.Count -eq 0) { continue }
                            & $restoreCursor
                            $execRes = & $OnExecuteSelected ([int[]]@($selectedSet | Sort-Object))
                            [void]$selectedSet.Clear()
                            $formatCache.Clear()
                            if ($execRes -eq "RETURN") { return }
                            if ($execRes -eq "EXIT")   { exit 0 }
                            break
                        } elseif ($btn.Action) {
                            & $restoreCursor
                            $btnRes = & $btn.Action ([int[]]@($selectedSet | Sort-Object))
                            $formatCache.Clear()
                            if ($btnRes -eq "CLEAR_SELECTION") { [void]$selectedSet.Clear() }
                            elseif ($btnRes -eq "RETURN") { return }
                            elseif ($btnRes -eq "EXIT")   { exit 0 }
                            break
                        }
                    }
                }

                if ($null -ne $CustomKeyHandler) {
                    $currGlobalIdx = if ($cursorZone -eq 0 -and $pageCount -gt 0) { $startIdx + $cursorItemPos } else { -1 }
                    & $restoreCursor
                    $customRes = & $CustomKeyHandler $keyInfo $currGlobalIdx ([int[]]@($selectedSet | Sort-Object))
                    if ($customRes -eq "RETURN")  { return }
                    if ($customRes -eq "EXIT")    { exit 0 }
                    if ($customRes -eq "REFRESH") { $formatCache.Clear(); break }
                    try { [Console]::CursorVisible = $false } catch {}
                }

                if (-not [string]::IsNullOrWhiteSpace($charUpper)) {
                    $matchedBtn = $runtimeActions | Where-Object { -not $_.IsPrimaryExecute -and $_.Key -and (([string]$_.Key).ToUpper() -eq $charUpper) } | Select-Object -First 1
                    if ($null -ne $matchedBtn -and $matchedBtn.Action) {
                        & $restoreCursor
                        $btnRes = & $matchedBtn.Action ([int[]]@($selectedSet | Sort-Object))
                        $formatCache.Clear()
                        if ($btnRes -eq "CLEAR_SELECTION") { [void]$selectedSet.Clear() }
                        elseif ($btnRes -eq "RETURN") { return }
                        elseif ($btnRes -eq "EXIT")   { exit 0 }
                        break
                    }
                }
            }
        }
        finally {
            try { [Console]::CursorVisible = $true } catch {}
        }
    }
}

# --- app_office.ps1 ---

# ==============================================================================
# app_office.ps1 - Office 自動化部署、元件精簡與 KMS 啟動模組 (v0.4.0)
# ==============================================================================

function Get-OfficeXmlContent {
    param([string]$Type)
    $commonSettings = @"
  <Updates Enabled="TRUE" />
  <RemoveMSI />
  <AppSettings>
    <User Key="software\microsoft\office\16.0\excel\options" Name="defaultformat" Value="51" Type="REG_DWORD" App="excel16" Id="L_SaveExcelfilesas" />
    <User Key="software\microsoft\office\16.0\powerpoint\options" Name="defaultformat" Value="27" Type="REG_DWORD" App="ppt16" Id="L_SavePowerPointfilesas" />
    <User Key="software\microsoft\office\16.0\word\options" Name="defaultformat" Value="" Type="REG_SZ" App="word16" Id="L_SaveWordfilesas" />
  </AppSettings>
  <Display Level="Full" AcceptEULA="TRUE" />
</Configuration>
"@

    switch ($Type) {
        "2024_STD" {
            return @"
<Configuration ID="7d7fa3a6-64c5-4adb-b498-a794f1482228">
  <Add OfficeClientEdition="64" Channel="PerpetualVL2024">
    <Product ID="Standard2024Volume" PIDKEY="V28N4-JG22K-W66P8-VTMGK-H6HGR">
      <Language ID="zh-tw" />
      <ExcludeApp ID="Groove" /><ExcludeApp ID="Lync" /><ExcludeApp ID="OneDrive" />
      <ExcludeApp ID="OneNote" /><ExcludeApp ID="Outlook" /><ExcludeApp ID="OutlookForWindows" /><ExcludeApp ID="Publisher" />
    </Product>
  </Add>
  <Property Name="SharedComputerLicensing" Value="0" /><Property Name="FORCEAPPSHUTDOWN" Value="FALSE" />
  <Property Name="DeviceBasedLicensing" Value="0" /><Property Name="SCLCacheOverride" Value="0" /><Property Name="AUTOACTIVATE" Value="1" />
  <Updates Enabled="FALSE" />
  <RemoveMSI />
  <Display Level="Full" AcceptEULA="TRUE" />
</Configuration>
"@
        }
        "365_BUS" {
            return @"
<Configuration ID="7d805074-b541-4d82-aa7a-2e9b26b7e9eb">
  <Add OfficeClientEdition="64" Channel="Current">
    <Product ID="O365BusinessEEANoTeamsRetail">
      <Language ID="zh-tw" />
      <ExcludeApp ID="Groove" /><ExcludeApp ID="Lync" /><ExcludeApp ID="OneDrive" />
      <ExcludeApp ID="OneNote" /><ExcludeApp ID="Outlook" /><ExcludeApp ID="OutlookForWindows" /><ExcludeApp ID="Publisher" />
    </Product>
  </Add>
$commonSettings
"@
        }
        "365_HOME" {
            return @"
<Configuration ID="7d805074-b541-4d82-aa7a-2e9b26b7e9eb">
  <Add OfficeClientEdition="64" Channel="Current">
    <Product ID="O365HomePremRetail">
      <Language ID="zh-tw" />
      <ExcludeApp ID="Access" /><ExcludeApp ID="Bing" /><ExcludeApp ID="Groove" /><ExcludeApp ID="Lync" />
      <ExcludeApp ID="OneDrive" /><ExcludeApp ID="OneNote" /><ExcludeApp ID="Outlook" /><ExcludeApp ID="Publisher" /><ExcludeApp ID="Teams" />
    </Product>
  </Add>
$commonSettings
"@
        }
        "REMOVE_APPS" {
            $regVal = (Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Office\ClickToRun\Configuration" -Name "ProductReleaseIds" -ErrorAction SilentlyContinue).ProductReleaseIds
            $productId = if ($regVal) { ($regVal -split ',')[0] } else { "O365HomePremRetail" }
            Write-Status -Level "INFO" -Message "偵測到目前產品 ID: $productId"
            return @"
<Configuration>
  <Add Version="MatchInstalled">
    <Product ID="$productId">
      <Language ID="MatchInstalled" TargetProduct="All" />
      <ExcludeApp ID="Access" /><ExcludeApp ID="Bing" /><ExcludeApp ID="Groove" /><ExcludeApp ID="Lync" />
      <ExcludeApp ID="OneDrive" /><ExcludeApp ID="OneNote" /><ExcludeApp ID="Outlook" /><ExcludeApp ID="Publisher" /><ExcludeApp ID="Teams" />
    </Product>
  </Add>
  <Display Level="Full" AcceptEULA="TRUE" />
</Configuration>
"@
        }
    }
}

function Invoke-OfficeDeploy {
    param([string]$RootDir, [string]$Type, [bool]$SkipDownload = $false)
    $setupExe = Join-Path $RootDir "setup.exe"

    if (-not (Test-Path $setupExe)) {
        Write-Status -Level "INFO" -Message "找不到 setup.exe，正在從微軟官網取得最新版 ODT..."
        $resp = Invoke-WebRequest -Uri "https://www.microsoft.com/en-us/download/details.aspx?id=49117" -UseBasicParsing
        $link = ($resp.Links | Where-Object { $_.href -match 'officedeploymenttool_.*\.exe' } | Select-Object -First 1).href
        if (-not $link) { throw "無法解析 ODT 下載網址。" }

        $tmpInstaller = Join-Path $env:TEMP "odt_installer.exe"
        $dlOk = Invoke-ResumableDownload -Url $link -DestinationPath $tmpInstaller -DisplayName "Office Deployment Tool (ODT)"
        if (-not $dlOk -or -not (Test-Path $tmpInstaller)) {
            throw "下載 Office Deployment Tool 失敗。"
        }

        Start-Process -FilePath $tmpInstaller -ArgumentList "/extract:`"$RootDir`" /quiet" -Wait
        Remove-Item $tmpInstaller -Force -ErrorAction SilentlyContinue
        Remove-Item (Join-Path $RootDir "configuration*.xml") -Force -ErrorAction SilentlyContinue
    }

    $xmlPath = Join-Path $env:TEMP "office_cfg_$(Get-Random).xml"
    $xmlBody = Get-OfficeXmlContent -Type $Type
    [System.IO.File]::WriteAllText($xmlPath, $xmlBody, (New-Object System.Text.UTF8Encoding $false))

    try {
        if (-not $SkipDownload) {
            Write-Status -Level "STEP" -Message "[1/2] 正在下載 Office 安裝檔案（請稍候）..."
            Start-Process -FilePath $setupExe -ArgumentList "/download `"$xmlPath`"" -Wait
        }
        Write-Status -Level "STEP" -Message "[2/2] 正在執行 Office 安裝與設定..."
        Start-Process -FilePath $setupExe -ArgumentList "/configure `"$xmlPath`"" -Wait
        Write-Status -Level "OK" -Message "Office 作業已順利結束！"
    } finally {
        Remove-Item $xmlPath -Force -ErrorAction SilentlyContinue
    }
}

function Invoke-OfficeKmsActivate {
    param([string]$RootDir)
    $cfg = Get-WinToolConfig -RootDir $RootDir
    $ospp = @(
        "$env:ProgramFiles\Microsoft Office\Office16\ospp.vbs",
        "${env:ProgramFiles(x86)}\Microsoft Office\Office16\ospp.vbs"
    ) | Where-Object { Test-Path $_ } | Select-Object -First 1

    if (-not $ospp) {
        Write-Status -Level "ERR" -Message "找不到 ospp.vbs，請確認已安裝 Office。"
        return
    }

    foreach ($srv in $cfg.KmsServers) {
        Write-Host "[嘗試] 連線 KMS 伺服器: $srv ..." -ForegroundColor DarkGray
        cscript //nologo "$ospp" /sethst:$srv >$null
        $actOut = cscript //nologo "$ospp" /act
        if ($actOut -match "successful") {
            Write-Host ""
            Write-Status -Level "OK" -Message "Office 已透過 $srv 啟動完成！"
            cscript //nologo "$ospp" /dstatus | Select-String -Pattern "LICENSE NAME|LICENSE STATUS|REMAINING"
            return
        }
    }
    Write-Host ""
    Write-Status -Level "ERR" -Message "所有 KMS 伺服器皆無法完成啟動。"
}

function Show-OfficeMenu {
    param([string]$RootDir)
    if (-not (Test-InternetConnection)) { return }

    $items = @(
        @{ Key = "1"; Label = "安裝 Office 2024 Standard";                       Desc = "大量授權版 (僅保留 Word/Excel/PPT)";   Action = { Invoke-OfficeDeploy -RootDir $RootDir -Type "2024_STD" } }
        @{ Key = "2"; Label = "啟動 Office 2024 Standard (自動 KMS)";            Desc = "自動輪詢可用 KMS 伺服器完成啟動";       Action = { Invoke-OfficeKmsActivate -RootDir $RootDir } }
        @{ Key = "3"; Label = "安裝 Office 365 Home";                            Desc = "家用訂閱版 (排除 Teams/OneDrive 等)";   Action = { Invoke-OfficeDeploy -RootDir $RootDir -Type "365_HOME" } }
        @{ Key = "4"; Label = "安裝 Office 365 Business";                        Desc = "商務應用版 (不含 Teams 精簡部署)";      Action = { Invoke-OfficeDeploy -RootDir $RootDir -Type "365_BUS" } }
        @{ Key = "5"; Label = "精簡已安裝的 Office 元件";                        Desc = "移除 OneDrive / Teams / Outlook 等";    Action = { Invoke-OfficeDeploy -RootDir $RootDir -Type "REMOVE_APPS" -SkipDownload $true } }
        @{ Key = "6"; Label = "開啟微軟官方 XML 自訂工具網頁";                     Desc = "前往 config.office.com 自訂部署設定";  Action = { Start-Process "https://config.office.com/deploymentsettings" }; NoPause = $true }
    )
    Invoke-CursorMenu -Subtitle "Office 部署與啟動" -MenuItems $items -RootDir $RootDir
}

# --- app_online.ps1 ---

# ==============================================================================
# app_online.ps1 - 線上 PowerShell 工具即時載入執行模組 (v0.4.2)
# ==============================================================================

function Invoke-OnlineToolItem {
    param([hashtable]$Tool)

    Show-Header -Subtitle "線上工具執行 › $($Tool.Name)"
    Write-Status -Level "INFO" -Message "目標來源：$($Tool.Url)"
    if ($Tool.Desc) {
        Write-Host "       用途說明：$($Tool.Desc)" -ForegroundColor DarkGray
    }
    Write-Host ""

    if ($Tool.Type -eq "web") {
        Start-Process $Tool.Url
        Write-Status -Level "OK" -Message "已在預設瀏覽器開啟網頁。"
        return
    }

    Write-Host ""
    Write-Status -Level "STEP" -Message "正在連線取得腳本..."
    $scriptContent = Invoke-RestMethod -Uri $Tool.Url -TimeoutSec 20 -ErrorAction Stop
    & ([scriptblock]::Create($scriptContent))
}

function Show-OnlineToolsMenu {
    param([string]$RootDir)
    if (-not (Test-InternetConnection)) { return }

    $cfg  = Get-WinToolConfig -RootDir $RootDir
    $list = @($cfg.OnlineTools)

    if ($list.Count -eq 0) {
        Write-Status -Level "WARN" -Message "config.psd1 中尚未設定任何 OnlineTools 項目。"
        Wait-UserPause -Message "<< 按 Enter 繼續 >>"
        return
    }

    $menuItems = @()
    for ($i = 0; $i -lt $list.Count; $i++) {
        $tool         = $list[$i]
        $hostDomain   = try { ([uri]$tool.Url).Host } catch { "" }
        $descWithHost = if ($tool.Desc -and $hostDomain) {
            "$($tool.Desc) ($hostDomain)"
        } elseif ($tool.Desc) {
            $tool.Desc
        } else {
            $hostDomain
        }

        $capturedTool = $tool
        $menuItems += @{
            Key    = "$($i + 1)"
            Label  = $capturedTool.Name
            Desc   = $descWithHost
            Action = {
                Invoke-OnlineToolItem -Tool $capturedTool
            }.GetNewClosure()
        }
    }

    Invoke-CursorMenu -Subtitle "線上工具庫" -MenuItems $menuItems -RootDir $RootDir
}

# --- app_ptmc.ps1 ---

# ==============================================================================
# app_ptmc.ps1 - 免安裝工具管理中心 (GitHub Releases 與直連網址下載/部署/追蹤模組)
# ==============================================================================

function Get-PtmcProjectKey {
    param([hashtable]$Item)
    if (-not [string]::IsNullOrWhiteSpace($Item.Repo)) {
        return $Item.Repo
    }
    return "direct:$($Item.Name)"
}

function Get-PtmcFolderName {
    param([hashtable]$Item)
    if (-not [string]::IsNullOrWhiteSpace($Item.Folder)) {
        return $Item.Folder
    }
    if (-not [string]::IsNullOrWhiteSpace($Item.Repo)) {
        return ($Item.Repo -split '/')[-1]
    }
    return ($Item.Name -replace '[\\/:*?"<>|]+', '_').Trim()
}

function Get-PtmcStateFile {
    param([string]$DownloadDir)
    $statePath = Join-Path $DownloadDir "installed.json"
    if (Test-Path $statePath) {
        try {
            $raw = Get-Content $statePath -Raw -Encoding UTF8
            $obj = $raw | ConvertFrom-Json
            $ht  = @{}
            if ($obj) {
                foreach ($prop in $obj.PSObject.Properties) {
                    $ht[$prop.Name] = @{
                        Tag       = $prop.Value.Tag
                        FileName  = $prop.Value.FileName
                        Folder    = $prop.Value.Folder
                        LatestTag = $prop.Value.LatestTag
                        CheckedAt = $prop.Value.CheckedAt
                    }
                }
            }
            return $ht
        } catch {
            return @{}
        }
    }
    return @{}
}

function Save-PtmcStateFile {
    param(
        [string]$DownloadDir,
        [hashtable]$State
    )
    if (-not (Test-Path $DownloadDir)) {
        New-Item -Path $DownloadDir -ItemType Directory -Force | Out-Null
    }
    $statePath = Join-Path $DownloadDir "installed.json"
    $json = $State | ConvertTo-Json -Depth 4
    [System.IO.File]::WriteAllText($statePath, $json, (New-Object System.Text.UTF8Encoding $false))
}

function Test-ValidZipHeader {
    param([string]$FilePath)
    if (-not (Test-Path $FilePath)) { return $false }
    $fi = Get-Item $FilePath
    if ($fi.Length -lt 4) { return $false }
    $fs = [System.IO.File]::OpenRead($FilePath)
    try {
        $b1 = $fs.ReadByte()
        $b2 = $fs.ReadByte()
        # 標準 ZIP 檔頭前兩位元組固定為 'P' (0x50) 與 'K' (0x4B)
        return ($b1 -eq 0x50 -and $b2 -eq 0x4B)
    } finally {
        $fs.Close()
    }
}

function Find-PortableJavaExe {
    param([string]$ToolsDir = "C:\Tools")

    # 1. 優先檢查標準 Temurin 21 目錄
    $defaultTemurin = Join-Path $ToolsDir "temurin21-binaries\bin\javaw.exe"
    if (Test-Path $defaultTemurin) { return $defaultTemurin }

    # 2. 掃描 C:\Tools 下任何包含 bin\javaw.exe 的免安裝 JDK / JRE 目錄
    if (Test-Path $ToolsDir) {
        $found = Get-ChildItem -Path $ToolsDir -Directory -ErrorAction SilentlyContinue |
                 Where-Object { $_.Name -ne "_Download" } |
                 ForEach-Object { Join-Path $_.FullName "bin\javaw.exe" } |
                 Where-Object { Test-Path $_ } |
                 Select-Object -First 1
        if ($found) { return $found }
    }

    # 3. 檢查系統已安裝的 javaw.exe
    $sysJava = Get-Command javaw.exe -ErrorAction SilentlyContinue
    if ($sysJava) { return $sysJava.Source }

    return $null
}

function New-JarLauncherBat {
    param(
        [string]$ExtractDir,
        [string]$JarFileName,
        [string]$ToolName,
        [string]$ToolsDir = "C:\Tools"
    )

    $safeTitle = ($ToolName -replace '[\\/:*?"<>|\s]+', '_').Trim('_')
    $batPath   = Join-Path $ExtractDir "啟動_${safeTitle}.bat"
    $javaExe   = Find-PortableJavaExe -ToolsDir $ToolsDir

    if ($javaExe) {
        $batContent = @"
@echo off
chcp 65001 >nul
cd /d "%~dp0"
if exist "$javaExe" (
    start "" "$javaExe" -jar "%~dp0$JarFileName"
) else (
    where javaw.exe >nul 2>&1
    if not errorlevel 1 (
        start "" javaw.exe -jar "%~dp0$JarFileName"
    ) else (
        echo [錯誤] 找不到 Java 執行環境：$javaExe
        echo 請先透過 W11Tool「免安裝工具管理中心」安裝 OpenJDK 21，或安裝系統版 JRE。
        pause
    )
)
"@
    } else {
        # 尚未安裝 OpenJDK 時，建立自動偵測並附帶提示的啟動器
        $batContent = @"
@echo off
chcp 65001 >nul
cd /d "%~dp0"
if exist "C:\Tools\temurin21-binaries\bin\javaw.exe" (
    start "" "C:\Tools\temurin21-binaries\bin\javaw.exe" -jar "%~dp0$JarFileName"
    exit /b
)
where javaw.exe >nul 2>&1
if not errorlevel 1 (
    start "" javaw.exe -jar "%~dp0$JarFileName"
    exit /b
)
echo [錯誤] 本機尚未偵測到 Java (OpenJDK / JRE) 執行環境！
echo 請開啟 W11Tool「免安裝工具管理中心」下載 OpenJDK 21 (Temurin JRE)，或安裝 Java 後再雙擊此檔。
pause
"@
    }

    # .bat 必須使用無 BOM 的 UTF-8 編碼，避免 cmd.exe 執行首行報錯
    [System.IO.File]::WriteAllText($batPath, $batContent, (New-Object System.Text.UTF8Encoding $false))
    return $batPath
}

function Resolve-DirectDownloadInfo {
    param(
        [Parameter(Mandatory = $true)]
        [hashtable]$Item
    )

    $url        = $Item.DirectUrl
    $fileName   = $Item.FileName
    $versionTag = "直連版"
    $safeBase   = ($Item.Name -replace '[^\w\-]+', '_').Trim('_')

    try {
        # 情況 A：若為 Scoop Manifest (.json)，直接讀取官方追蹤的真實版本與 CDN 載點
        if ($url -match '\.json(\?.*)?$') {
            $manifest = Invoke-RestMethod -Uri $url -TimeoutSec 15 -ErrorAction Stop
            if ($manifest.version) {
                $versionTag = [string]$manifest.version
            }
            $rawUrl = if ($manifest.architecture -and $manifest.architecture.'64bit'.url) {
                $manifest.architecture.'64bit'.url
            } else {
                $manifest.url
            }
            if ($rawUrl -is [array]) { $rawUrl = $rawUrl[0] }

            if (-not [string]::IsNullOrWhiteSpace($rawUrl)) {
                $parts    = $rawUrl -split '#/'
                $cleanUrl = $parts[0]
                $url      = $cleanUrl

                if ([string]::IsNullOrWhiteSpace($fileName)) {
                    $leaf = [System.IO.Path]::GetFileName(([uri]$cleanUrl).AbsolutePath)
                    if (-not [string]::IsNullOrWhiteSpace($leaf) -and $leaf -match '\.(zip|exe|bat|cmd|ps1|jar)$') {
                        $fileName = [Uri]::UnescapeDataString($leaf)
                    } elseif ($parts.Count -gt 1 -and $parts[1] -match '\.(zip|exe|bat|cmd|ps1|jar)$') {
                        $ext = [System.IO.Path]::GetExtension($parts[1])
                        $fileName = if ($versionTag -ne "直連版") { "${safeBase}_${versionTag}${ext}" } else { "${safeBase}${ext}" }
                    } else {
                        $fileName = if ($versionTag -ne "直連版") { "${safeBase}_${versionTag}.zip" } else { "${safeBase}.zip" }
                    }
                }
            }
            return @{
                Url      = $url
                FileName = $fileName
                Tag      = $versionTag
            }
        }

        # 情況 B：一般直連網址或 HTML 轉跳頁探測
        $handler = New-Object System.Net.Http.HttpClientHandler
        $handler.AllowAutoRedirect = $true
        $client = New-Object System.Net.Http.HttpClient($handler)
        $client.Timeout = [System.TimeSpan]::FromSeconds(15)
        $client.DefaultRequestHeaders.Add("User-Agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64) W11Tool/1.0")

        $req  = New-Object System.Net.Http.HttpRequestMessage([System.Net.Http.HttpMethod]::Get, $url)
        $resp = $client.SendAsync($req, [System.Net.Http.HttpCompletionOption]::ResponseHeadersRead).GetAwaiter().GetResult()

        if ($resp.IsSuccessStatusCode) {
            $mediaType = if ($resp.Content.Headers.ContentType) { $resp.Content.Headers.ContentType.MediaType } else { "" }

            if ($mediaType -match 'text/html') {
                $htmlBody = $resp.Content.ReadAsStringAsync().GetAwaiter().GetResult()
                $baseUri  = $resp.RequestMessage.RequestUri
                $zipMatch = [regex]::Match($htmlBody, '(?:href|url|location\.href)\s*[=:]\s*["'']?([^"''\s>]+?\.zip(?:\?[^"''\s>]*)?)["'']?', 'IgnoreCase')
                if ($zipMatch.Success) {
                    $extractedUrl = $zipMatch.Groups[1].Value
                    $resolvedUri  = [System.Uri]::new($baseUri, $extractedUrl)
                    $url          = $resolvedUri.AbsoluteUri
                    $leaf         = [System.IO.Path]::GetFileName($resolvedUri.AbsolutePath)
                    if (-not [string]::IsNullOrWhiteSpace($leaf)) {
                        $fileName = [Uri]::UnescapeDataString($leaf)
                    }
                }
            } else {
                if ([string]::IsNullOrWhiteSpace($fileName) -and $resp.Content.Headers.ContentDisposition) {
                    $cdName = $resp.Content.Headers.ContentDisposition.FileNameStar
                    if ([string]::IsNullOrWhiteSpace($cdName)) {
                        $cdName = $resp.Content.Headers.ContentDisposition.FileName
                    }
                    if (-not [string]::IsNullOrWhiteSpace($cdName)) {
                        $fileName = $cdName.Trim('"').Trim("'")
                    }
                }

                if ([string]::IsNullOrWhiteSpace($fileName) -and $resp.RequestMessage -and $resp.RequestMessage.RequestUri) {
                    $uriPath = $resp.RequestMessage.RequestUri.AbsolutePath
                    $leaf = [System.IO.Path]::GetFileName($uriPath)
                    if (-not [string]::IsNullOrWhiteSpace($leaf) -and $leaf -match '\.(zip|exe|bat|cmd|ps1|jar)$') {
                        $fileName = [Uri]::UnescapeDataString($leaf)
                    }
                }
            }

            if ($fileName -match '(\d+[\._]\d+(?:[\._]\d+)*)') {
                $versionTag = ($Matches[1] -replace '_', '.')
            } elseif ($resp.Content.Headers.LastModified) {
                $versionTag = $resp.Content.Headers.LastModified.Value.ToString("yyyy-MM-dd")
            }
        }

        $resp.Dispose()
        $req.Dispose()
        $client.Dispose()
    } catch {
        # 探測失敗時使用備援規則
    }

    if ([string]::IsNullOrWhiteSpace($fileName) -or $fileName -notmatch '\.(zip|exe|bat|cmd|ps1|jar)$') {
        $uriLeaf = [System.IO.Path]::GetFileName(([uri]$url).AbsolutePath)
        if (-not [string]::IsNullOrWhiteSpace($uriLeaf) -and $uriLeaf -match '\.(zip|exe|bat|cmd|ps1|jar)$') {
            $fileName = $uriLeaf
        } else {
            $fileName = if ($versionTag -ne "直連版") { "${safeBase}_${versionTag}.zip" } else { "${safeBase}.zip" }
        }
    }

    return @{
        Url      = $url
        FileName = $fileName
        Tag      = $versionTag
    }
}

function Invoke-PortableToolInstall {
    param(
        [hashtable]$Item,
        [string]$ToolsDir,
        [string]$DownloadDir,
        [hashtable]$State
    )
    $projKey    = Get-PtmcProjectKey -Item $Item
    $folderName = Get-PtmcFolderName -Item $Item
    $extractDir = Join-Path $ToolsDir $folderName
    $curRecord  = if ($State[$projKey]) { $State[$projKey] } else { @{} }
    $isGitHub   = -not [string]::IsNullOrWhiteSpace($Item.Repo)

    $latestTag   = ""
    $assetName   = ""
    $downloadUrl = ""
    $sizeText    = ""

    if ($isGitHub) {
        Write-Host "`n>>> 正在檢查: $($Item.Name) ($($Item.Repo)) <<<" -ForegroundColor Cyan
        $release   = Get-GitHubReleaseInfo -Repo $Item.Repo -Tag $Item.Tag
        $latestTag = $release.tag_name
        $assets    = @($release.assets)

        if ($assets.Count -eq 0) {
            Write-Status -Level "WARN" -Message "版本 $latestTag 中沒有任何可下載的附件檔案。"
            return
        }

        $targetAsset = Select-GitHubReleaseAsset -Release $release -Pattern $Item.Pattern -AllowInteractive
        if ($null -eq $targetAsset) {
            Write-Host "[跳過] 已取消 $($Item.Name)。" -ForegroundColor DarkGray
            return
        }

        $assetName   = $targetAsset.name
        $downloadUrl = $targetAsset.browser_download_url
        $sizeMB      = [Math]::Round($targetAsset.size / 1MB, 2)
        $sizeText    = " ($sizeMB MB)"
    } else {
        Write-Host "`n>>> 正在檢查: $($Item.Name) (官網直連) <<<" -ForegroundColor Cyan
        $directInfo  = Resolve-DirectDownloadInfo -Item $Item
        $latestTag   = $directInfo.Tag
        $assetName   = $directInfo.FileName
        $downloadUrl = $directInfo.Url
    }

    if (-not (Test-Path $DownloadDir)) {
        New-Item -Path $DownloadDir -ItemType Directory -Force | Out-Null
    }

    $outFile      = Join-Path $DownloadDir $assetName
    $needDownload = $true

    if ($isGitHub -and (Test-Path $outFile) -and $curRecord.Tag -eq $latestTag -and $curRecord.FileName -eq $assetName) {
        Write-Status -Level "OK" -Message "_Download 已存在相同版本檔案 ($assetName / $latestTag)，跳過下載。"
        $needDownload = $false
    } elseif (Test-Path $outFile) {
        if (-not (Confirm-CursorYesNo -Prompt "_Download 已存在同名檔案 $assetName，是否重新下載覆蓋？" -DefaultYes $false)) {
            $needDownload = $false
        }
    }

    if ($needDownload) {
        if ($curRecord.FileName -and $curRecord.FileName -ne $assetName) {
            $oldZip = Join-Path $DownloadDir $curRecord.FileName
            if (Test-Path $oldZip) {
                Remove-Item $oldZip -Force -ErrorAction SilentlyContinue
                Write-Host "[清理] 已移除舊版下載檔: $($curRecord.FileName)" -ForegroundColor DarkGray
            }
            $oldPart = "$oldZip.part"
            if (Test-Path $oldPart) {
                Remove-Item $oldPart -Force -ErrorAction SilentlyContinue
            }
        }

        Write-Status -Level "INFO" -Message "版本: $latestTag | 檔案: $assetName$sizeText"

        $dlOk = Invoke-ResumableDownload -Url $downloadUrl -DestinationPath $outFile -DisplayName $assetName
        if (-not $dlOk -or -not (Test-Path $outFile)) {
            return
        }
        Write-Status -Level "OK" -Message "檔案已儲存至: $outFile"
    }

    if ($assetName -match '\.zip$') {
        if (-not (Test-ValidZipHeader -FilePath $outFile)) {
            Remove-Item -Path $outFile -Force -ErrorAction SilentlyContinue
            throw "下載的 $assetName 不是有效的 ZIP 壓縮檔（可能抓到網站轉跳網頁），已自動清除該損壞檔案。"
        }

        $doExtract = $true
        if (Test-Path $extractDir) {
            Write-Status -Level "WARN" -Message "目標資料夾已存在: $extractDir"
            if (-not (Confirm-CursorYesNo -Prompt "是否清空舊資料夾並以新版本覆蓋？" -DefaultYes $true)) {
                $doExtract = $false
                Write-Host "[保留] 已取消覆蓋，保留原有資料夾內容。" -ForegroundColor DarkGray
            } else {
                Remove-Item -Path $extractDir -Recurse -Force -ErrorAction SilentlyContinue
            }
        }

        if ($doExtract) {
            $tmpDir = Join-Path $DownloadDir ("_tmp_" + [System.Guid]::NewGuid().ToString("N").Substring(0, 8))
            try {
                New-Item -Path $tmpDir -ItemType Directory -Force | Out-Null
                Expand-Archive -LiteralPath $outFile -DestinationPath $tmpDir -Force

                New-Item -Path $extractDir -ItemType Directory -Force | Out-Null
                $topItems = @(Get-ChildItem -Path $tmpDir -Force)

                if ($topItems.Count -eq 1 -and $topItems[0].PSIsContainer) {
                    Get-ChildItem -Path $topItems[0].FullName -Force | Move-Item -Destination $extractDir -Force
                } else {
                    Get-ChildItem -Path $tmpDir -Force | Move-Item -Destination $extractDir -Force
                }

                Write-Status -Level "OK" -Message "已部署至固定資料夾: $extractDir"
            } finally {
                if (Test-Path $tmpDir) {
                    Remove-Item -Path $tmpDir -Recurse -Force -ErrorAction SilentlyContinue
                }
            }
        }
    } elseif ($assetName -match '\.(exe|bat|cmd|ps1|jar)$') {
        if (-not (Test-Path $extractDir)) {
            New-Item -Path $extractDir -ItemType Directory -Force | Out-Null
        } else {
            if ($curRecord.FileName -and $curRecord.FileName -ne $assetName) {
                $oldFile = Join-Path $extractDir $curRecord.FileName
                if (Test-Path $oldFile) {
                    Remove-Item -Path $oldFile -Force -ErrorAction SilentlyContinue
                }
            }
        }

        $destFile = Join-Path $extractDir $assetName
        Copy-Item -LiteralPath $outFile -Destination $destFile -Force
        Write-Status -Level "OK" -Message "已部署執行檔至: $destFile"

        if ($assetName -match '\.jar$') {
            $launcherBat = New-JarLauncherBat -ExtractDir $extractDir -JarFileName $assetName -ToolName $Item.Name -ToolsDir $ToolsDir
            Write-Status -Level "OK" -Message "已自動產生雙擊啟動器: $launcherBat"
            if (-not (Find-PortableJavaExe -ToolsDir $ToolsDir)) {
                Write-Status -Level "WARN" -Message "目前尚未安裝 Java，建議同步勾選下載「OpenJDK 21 (Temurin JRE)」以執行此工具。"
            }
        }
    }

    $State[$projKey] = @{
        Tag       = $latestTag
        FileName  = $assetName
        Folder    = $folderName
        LatestTag = $latestTag
        CheckedAt = (Get-Date).ToString("o")
    }
    Save-PtmcStateFile -DownloadDir $DownloadDir -State $State
}

function Remove-PortableManagedProject {
    param(
        [hashtable]$Item,
        [string]$ToolsDir,
        [string]$DownloadDir,
        [hashtable]$State,
        [switch]$SkipConfirm
    )
    $projKey    = Get-PtmcProjectKey -Item $Item
    $folderName = Get-PtmcFolderName -Item $Item
    $extractDir = Join-Path $ToolsDir $folderName
    $curRecord  = $State[$projKey]

    if (-not (Test-Path $extractDir) -and -not $curRecord) {
        Write-Host "[提示] $($Item.Name) 尚未下載或安裝。" -ForegroundColor DarkGray
        return
    }

    if (-not $SkipConfirm) {
        $ok = Confirm-CursorYesNo -Prompt "確定要刪除 $($Item.Name) ($extractDir 與下載檔) 嗎？" -DefaultYes $false
        if (-not $ok) {
            Write-Host "[取消] 未刪除 $($Item.Name)。" -ForegroundColor DarkGray
            return
        }
    }

    if (Test-Path $extractDir) {
        Remove-Item -Path $extractDir -Recurse -Force -ErrorAction SilentlyContinue
        Write-Status -Level "WARN" -Message "已移除資料夾: $extractDir"
    }

    if ($curRecord -and $curRecord.FileName) {
        $zipPath = Join-Path $DownloadDir $curRecord.FileName
        if (Test-Path $zipPath) {
            Remove-Item -Path $zipPath -Force -ErrorAction SilentlyContinue
            Write-Status -Level "WARN" -Message "已移除下載檔: $zipPath"
        }
        $partPath = "$zipPath.part"
        if (Test-Path $partPath) {
            Remove-Item -Path $partPath -Force -ErrorAction SilentlyContinue
        }
    }

    if ($State.ContainsKey($projKey)) {
        $State.Remove($projKey)
        Save-PtmcStateFile -DownloadDir $DownloadDir -State $State
    }
    Write-Status -Level "OK" -Message "$($Item.Name) 已清除完畢。"
}

function Show-PortableToolsMenu {
    param([string]$RootDir)
    if (-not (Test-InternetConnection)) { return }

    $cfg  = Get-WinToolConfig -RootDir $RootDir
    $list = @($cfg.PortableTools)

    if ($list.Count -eq 0) {
        Write-Status -Level "WARN" -Message "config.psd1 中尚未設定任何 PortableTools 項目。"
        Wait-UserPause -Message "<< 按 Enter 繼續 >>"
        return
    }

    $toolsDir    = "C:\Tools"
    $downloadDir = Join-Path $toolsDir "_Download"
    $latestCache = @{}

    # 載入 30 分鐘內的歷史快取，降低 GitHub API Rate Limit 風險
    $stateCache = Get-PtmcStateFile -DownloadDir $downloadDir
    foreach ($key in $stateCache.Keys) {
        $rec = $stateCache[$key]
        if ($rec.LatestTag -and $rec.CheckedAt) {
            try {
                $elapsed = ((Get-Date) - [DateTime]::Parse($rec.CheckedAt)).TotalMinutes
                if ($elapsed -lt 30) {
                    $latestCache[$key] = $rec.LatestTag
                }
            } catch {}
        }
    }

    $div = Get-LineDivider

    $actionButtons = @(
        @{
            Id     = "CHECK_ALL"
            Key    = "C"
            Label  = "檢查所有專案最新版本"
            Action = {
                param($picked)
                Write-Host ""
                Write-Status -Level "INFO" -Message "正在向 GitHub API 查詢最新版本..."
                foreach ($item in $list) {
                    $pKey = Get-PtmcProjectKey -Item $item
                    if ([string]::IsNullOrWhiteSpace($item.Repo)) {
                        $latestCache[$pKey] = "官網直連"
                        continue
                    }
                    try {
                        $rel = Get-GitHubReleaseInfo -Repo $item.Repo -Tag $item.Tag
                        $latestCache[$pKey] = $rel.tag_name
                        if (-not $stateCache[$pKey]) { $stateCache[$pKey] = @{} }
                        $stateCache[$pKey].LatestTag = $rel.tag_name
                        $stateCache[$pKey].CheckedAt = (Get-Date).ToString("o")
                    } catch {
                        $latestCache[$pKey] = "查詢失敗"
                    }
                }
                Save-PtmcStateFile -DownloadDir $downloadDir -State $stateCache
                Write-Status -Level "OK" -Message "已完成所有專案版本檢查。"
                Start-Sleep -Milliseconds 600
                return "REFRESH"
            }
        },
        @{
            Id     = "DELETE_PICKED"
            Key    = "Del"
            Label  = "移除已勾選的工具（或游標所在工具按 Delete 鍵）"
            Action = {
                param($picked)
                if ($null -eq $picked -or $picked.Count -eq 0) {
                    Write-Host ""
                    Write-Status -Level "WARN" -Message "請先使用 Space 勾選要移除的工具，或在清單列上直接按 Delete 鍵。"
                    Start-Sleep -Milliseconds 1100
                    return "REFRESH"
                }
                Clear-Host
                Show-Header -Subtitle "移除免安裝工具" -RootDir $RootDir

                $targetNames = ($picked | ForEach-Object { $list[$_ - 1].Name }) -join "、"
                Write-Host "`n即將移除以下 $($picked.Count) 項工具及其資料夾、下載檔：" -ForegroundColor Cyan
                Write-Host "  $targetNames" -ForegroundColor White

                $ok = Confirm-CursorYesNo -Prompt "確定要執行批次移除嗎？" -DefaultYes $false
                if (-not $ok) {
                    Write-Host "`n[取消] 已取消移除作業。" -ForegroundColor DarkGray
                    Start-Sleep -Milliseconds 700
                    return "REFRESH"
                }

                Write-Host ""
                foreach ($idx in $picked) {
                    Remove-PortableManagedProject -Item $list[$idx - 1] -ToolsDir $toolsDir -DownloadDir $downloadDir -State $stateCache -SkipConfirm
                }
                Wait-UserPause -Message "<< 作業完成，按 Enter 繼續 >>"
                return "CLEAR_SELECTION"
            }
        },
        @{
            Id     = "OPEN_DIR"
            Key    = "O"
            Label  = "開啟資料夾 ($toolsDir)"
            Action = {
                param($picked)
                if (-not (Test-Path $toolsDir)) {
                    New-Item -Path $toolsDir -ItemType Directory -Force | Out-Null
                }
                Start-Process explorer.exe $toolsDir
                return "REFRESH"
            }
        },
        @{
            Id     = "BACK"
            Key    = "0"
            Label  = "返回主選單"
            Action = {
                param($picked)
                return "RETURN"
            }
        }
    )

    $customKeyHandler = {
        param($keyInfo, $currGlobalIdx, $pickedArr)
        if ($keyInfo.Key -eq [System.ConsoleKey]::Delete) {
            if ($null -ne $pickedArr -and $pickedArr.Count -gt 0) {
                Clear-Host
                Show-Header -Subtitle "移除免安裝工具" -RootDir $RootDir

                $targetNames = ($pickedArr | ForEach-Object { $list[$_ - 1].Name }) -join "、"
                Write-Host "`n即將移除以下 $($pickedArr.Count) 項工具及其資料夾、下載檔：" -ForegroundColor Cyan
                Write-Host "  $targetNames" -ForegroundColor White

                $ok = Confirm-CursorYesNo -Prompt "確定要執行批次移除嗎？" -DefaultYes $false
                if ($ok) {
                    Write-Host ""
                    foreach ($idx in $pickedArr) {
                        Remove-PortableManagedProject -Item $list[$idx - 1] -ToolsDir $toolsDir -DownloadDir $downloadDir -State $stateCache -SkipConfirm
                    }
                    Wait-UserPause -Message "<< 作業完成，按 Enter 繼續 >>"
                    return "CLEAR_SELECTION"
                } else {
                    Write-Host "`n[取消] 已取消移除作業。" -ForegroundColor DarkGray
                    Start-Sleep -Milliseconds 700
                    return "REFRESH"
                }
            } elseif ($currGlobalIdx -ge 0 -and $currGlobalIdx -lt $list.Count) {
                Clear-Host
                Show-Header -Subtitle "移除免安裝工具" -RootDir $RootDir
                Remove-PortableManagedProject -Item $list[$currGlobalIdx] -ToolsDir $toolsDir -DownloadDir $downloadDir -State $stateCache
                Wait-UserPause -Message "<< 作業完成，按 Enter 繼續 >>"
                return "REFRESH"
            }
        }
        return $null
    }

    Invoke-MultiSelectMenu `
        -Subtitle "免安裝工具管理中心" `
        -Items $list `
        -LayoutMode "SingleColumnDetail" `
        -PageSize 12 `
        -RootDir $RootDir `
        -RenderHeaderExtra {
            $hdrPrefix = "             "
            $hdrCol1   = Format-PadRight "工具名稱" 32
            $hdrCol2   = Format-PadRight "已下載版本" 18
            $hdrCol3   = "最新版本 / 來源狀態"
            Write-Host "$hdrPrefix$hdrCol1$hdrCol2$hdrCol3" -ForegroundColor DarkGray
            Write-Host $div -ForegroundColor DarkCyan
        } `
        -FormatItem {
            param($item, $globalIdx)
            $pKey       = Get-PtmcProjectKey -Item $item
            $folderName = Get-PtmcFolderName -Item $item
            $folderOk   = Test-Path (Join-Path $toolsDir $folderName)
            $rec        = $stateCache[$pKey]
            $isGitHub   = -not [string]::IsNullOrWhiteSpace($item.Repo)

            $localVer = if ($rec -and $rec.Tag) {
                if ($folderOk) { $rec.Tag } else { "$($rec.Tag)(缺目錄)" }
            } elseif ($folderOk) {
                "已存在(未知版)"
            } else {
                "-"
            }
            $localColor = if ($localVer -eq "-") { "DarkGray" } else { "Cyan" }

            $remoteVer   = if ($isGitHub) { "未檢查" } else { "官網直連" }
            $remoteColor = "DarkGray"
            if ($isGitHub -and $latestCache.ContainsKey($pKey)) {
                $rTag = $latestCache[$pKey]
                if ($rec -and $rec.Tag -eq $rTag -and $folderOk) {
                    $remoteVer   = "$rTag (已是最新)"
                    $remoteColor = "Green"
                } elseif ($rec -and $rec.Tag -and $rec.Tag -ne $rTag -and $rTag -ne "查詢失敗") {
                    $remoteVer   = "$rTag [有更新!]"
                    $remoteColor = "Yellow"
                } elseif ($rTag -eq "查詢失敗") {
                    $remoteVer   = $rTag
                    $remoteColor = "Red"
                } else {
                    $remoteVer   = $rTag
                    $remoteColor = "White"
                }
            } elseif ($isGitHub -and $item.Tag) {
                $remoteVer = "指定: $($item.Tag)"
            }

            return @{
                Name      = $item.Name
                Col2      = $localVer
                Col2Color = $localColor
                Col3      = $remoteVer
                Col3Color = $remoteColor
                Desc      = $item.Desc
            }
        } `
        -ExecutePrefix "下載 / 更新已勾選的工具：" `
        -OnExecuteSelected {
            param($pickedIndices)
            Clear-Host
            Show-Header -Subtitle "免安裝工具下載與部署" -RootDir $RootDir

            foreach ($idx in $pickedIndices) {
                try {
                    $targetItem = $list[$idx - 1]
                    $pKey = Get-PtmcProjectKey -Item $targetItem
                    Invoke-PortableToolInstall -Item $targetItem -ToolsDir $toolsDir -DownloadDir $downloadDir -State $stateCache
                    if ($stateCache[$pKey]) {
                        $latestCache[$pKey] = $stateCache[$pKey].Tag
                    }
                } catch {
                    Write-Status -Level "ERR" -Message $_.Exception.Message
                }
            }
            Wait-UserPause -Message "<< 作業完成，按 Enter 繼續 >>"
            return "REFRESH"
        } `
        -ActionButtons $actionButtons `
        -CustomKeyHandler $customKeyHandler
}

# --- app_software.ps1 ---

# ==============================================================================
# app_software.ps1 - WinGet 常用與內建軟體批次安裝與全機更新模組 (v0.4.2)
# ==============================================================================

function Show-SoftwareInstallMenu {
    param([string]$RootDir)
    if (-not (Test-InternetConnection)) { return }
    if (-not (Confirm-WinGetReady)) { return }

    $cfg  = Get-WinToolConfig -RootDir $RootDir
    $list = @($cfg.SoftwareList)

    if ($list.Count -eq 0) {
        Write-Status -Level "WARN" -Message "config.psd1 中尚未設定任何 SoftwareList 項目。"
        Wait-UserPause -Message "<< 按 Enter 繼續 >>"
        return
    }

    Write-Status -Level "INFO" -Message "正在比對本機已安裝軟體狀態..."
    $script:installedSet = Get-InstalledWinGetIds

    $invokeInstallIndices = {
        param([int[]]$Indices)
        $validIndices = [System.Collections.Generic.List[int]]::new()
        foreach ($n in @($Indices)) {
            if ($n -ge 1 -and $n -le $list.Count -and -not $validIndices.Contains($n)) {
                [void]$validIndices.Add($n)
            }
        }
        if ($validIndices.Count -eq 0) { return }

        Clear-Host
        Show-Header -Subtitle "批次安裝進度" -RootDir $RootDir

        $total = $validIndices.Count
        $step  = 0
        foreach ($idx in $validIndices) {
            $step++
            $app = $list[$idx - 1]

            if ($script:installedSet.Contains($app.Id)) {
                Write-Host "`n[$step/$total] 跳過已安裝：$($app.Name)" -ForegroundColor DarkGray
                continue
            }

            Write-Host "`n[$step/$total] 正在安裝: $($app.Name) ($($app.Id))" -ForegroundColor Cyan
            winget install --id "$($app.Id)" --source "$($app.Src)" --silent --accept-package-agreements --accept-source-agreements
            $exitCode = $LASTEXITCODE

            # 0x8A150010 (-1978335216): 安裝程式雜湊值不符 (常見於 LINE 等官方直接覆蓋安裝檔的軟體)
            if ($exitCode -eq -1978335216) {
                Write-Status -Level "WARN" -Message "$($app.Name) 官方安裝檔雜湊值 (Hash) 尚未更新，正嘗試略過雜湊驗證重新安裝..."
                winget install --id "$($app.Id)" --source "$($app.Src)" --silent --ignore-security-hash --accept-package-agreements --accept-source-agreements
                $exitCode = $LASTEXITCODE
            }

            # 0x8A15002B (-1978335189): 已經安裝且無可用更新
            if ($exitCode -eq 0 -or $exitCode -eq -1978335189) {
                Write-Status -Level "OK" -Message "$($app.Name) 安裝完成（或已是最新版本）。"
                [void]$script:installedSet.Add($app.Id)
            } else {
                $hexCode = "0x{0:X8}" -f $exitCode
                Write-Status -Level "ERR" -Message "$($app.Name) 安裝失敗 (錯誤碼: $hexCode)。"
            }
        }
        Wait-UserPause -Message "<< 批次作業完成，按 Enter 繼續 >>"
    }

    $actionButtons = @(
        @{
            Id     = "SCAN"
            Key    = "F"
            Label  = "重新掃描本機已安裝狀態"
            Action = {
                param($picked)
                Write-Host ""
                Write-Status -Level "INFO" -Message "正在重新掃描本機已安裝軟體狀態..."
                $script:installedSet = Get-InstalledWinGetIds -ForceRefresh
                return "REFRESH"
            }
        },
        @{
            Id     = "GUIDE"
            Key    = "N"
            Label  = "NVCleanstall 中文說明對照表"
            Action = {
                param($picked)
                Show-NVCleanstallGuide
                return "REFRESH"
            }
        },
        @{
            Id     = "BACK"
            Key    = "0"
            Label  = "返回主選單"
            Action = {
                param($picked)
                return "RETURN"
            }
        }
    )

    Invoke-MultiSelectMenu `
        -Subtitle "常用與內建軟體安裝" `
        -Items $list `
        -LayoutMode "DoubleColumn" `
        -PageSize 30 `
        -RootDir $RootDir `
        -FormatItem {
            param($item, $globalIdx)
            $isDone = $script:installedSet.Contains($item.Id)
            return @{
                Cat      = $item.Cat
                Name     = $item.Name
                Tag      = if ($isDone) { "[已裝]" } else { "" }
                TagColor = "Green"
                Desc     = $item.Desc
            }
        } `
        -ExecutePrefix "安裝已勾選的項目：" `
        -OnExecuteSelected {
            param($pickedIndices)
            & $invokeInstallIndices -Indices $pickedIndices
            return "REFRESH"
        } `
        -ActionButtons $actionButtons
}

function Invoke-SystemSoftwareUpdate {
    if (-not (Test-InternetConnection)) { return }
    if (-not (Confirm-WinGetReady)) { return }

    Show-Header -Subtitle "全機軟體更新 (WinGet)"
    Write-Status -Level "STEP" -Message "[1/2] 正在自動更新所有已知版本軟體..."
    winget upgrade --all --silent --accept-package-agreements --accept-source-agreements

    Write-Host ""
    Write-Status -Level "WARN" -Message "[2/2] 以下為版號未知 (Unknown) 或被跳過的軟體："
    winget upgrade --include-unknown
    Write-Host "`n[提示] 若需強制更新特定軟體，請執行: winget upgrade --id <套件ID> --include-unknown" -ForegroundColor DarkGray
    Wait-UserPause -Message "<< 按 Enter 返回主選單 >>"
}

# --- app_tweaks.ps1 ---

# ==============================================================================
# app_tweaks.ps1 - 系統調校、註冊表、電源計畫與 Defender 控制模組 (v0.4.0)
# ==============================================================================

$script:DefenderStateCache = $null

function Set-ContextMenuStyle {
    param([bool]$Classic)
    $clsids = @(
        "{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}",
        "{51668040-5e31-4023-bbe3-149163bd80f1}"
    )

    foreach ($id in $clsids) {
        $regPath = "HKCU:\Software\Classes\CLSID\$id"
        if ($Classic) {
            Set-RegistryValue -Path "$regPath\InprocServer32" -Name "(Default)" -Value "" -Type "String"
        } else {
            if (Test-Path $regPath) {
                Remove-Item -Path $regPath -Recurse -Force
            }
        }
    }

    if ($Classic) {
        Write-Status -Level "OK" -Message "已切換為「傳統右鍵風格 (支援 Win11 26H2)」"
    } else {
        Write-Status -Level "OK" -Message "已還原為「新版 Win11 右鍵風格」"
    }

    Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue
    Start-Process explorer.exe
}

function Enable-UltimatePerformance {
    $templateGuid = "e9a42b02-d5df-448d-aa00-03f14749eb61"
    $listOut = powercfg /list
    $match = $listOut | Select-String -Pattern "([a-f0-9\-]{36}).*(Ultimate|終極效能)"

    if ($match) {
        $guid = $match.Matches[0].Groups[1].Value
        Write-Status -Level "INFO" -Message "找到現有終極效能計畫: $guid"
    } else {
        $dupOut = powercfg -duplicatescheme $templateGuid
        if ($dupOut -match "([a-f0-9\-]{36})") {
            $guid = $Matches[1]
            Write-Status -Level "INFO" -Message "已建立終極效能計畫: $guid"
        } else {
            Write-Status -Level "ERR" -Message "建立電源計畫失敗。"
            return
        }
    }

    powercfg -setactive $guid
    if ($LASTEXITCODE -eq 0) {
        Write-Status -Level "OK" -Message "已啟用「終極效能」電源計畫！"
    } else {
        Write-Status -Level "WARN" -Message "無法自動啟用，正在開啟控制台供手動選擇..."
        Start-Process control.exe -ArgumentList "powercfg.cpl"
    }
}

function Remove-XboxGameBar {
    Write-Status -Level "STEP" -Message "[1/3] 移除 Xbox Game Bar 套件..."
    Get-AppxPackage -AllUsers Microsoft.XboxGamingOverlay | Remove-AppxPackage -ErrorAction SilentlyContinue
    Get-AppxProvisionedPackage -Online | Where-Object { $_.DisplayName -eq 'Microsoft.XboxGamingOverlay' } | Remove-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue

    Write-Status -Level "STEP" -Message "[2/3] 修復 ms-gamebar 協定關聯..."
    if (-not (Test-Path "HKCR:")) {
        New-PSDrive -Name HKCR -PSProvider Registry -Root HKEY_CLASSES_ROOT | Out-Null
    }
    foreach ($proto in @("ms-gamebar", "ms-gamebarservices")) {
        Set-RegistryValue -Path "HKCR:\$proto" -Name "(Default)" -Value "URL:$proto" -Type "String"
        Set-RegistryValue -Path "HKCR:\$proto" -Name "URL Protocol" -Value "" -Type "String"
        Set-RegistryValue -Path "HKCR:\$proto" -Name "NoOpenWith" -Value "" -Type "String"
        Set-RegistryValue -Path "HKCR:\$proto\shell\open\command" -Name "(Default)" -Value "$env:SystemRoot\System32\systray.exe" -Type "String"
    }

    Write-Status -Level "STEP" -Message "[3/3] 停用 Game DVR..."
    Set-RegistryValue -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\GameDVR" -Name "AppCaptureEnabled" -Value 0 -Type "DWord"
    Set-RegistryValue -Path "HKCU:\System\GameConfigStore" -Name "GameDVR_Enabled" -Value 0 -Type "DWord"
    Write-Status -Level "OK" -Message "Xbox Game Bar 已徹底移除！"
}

function Get-DefenderRealtimeState {
    param([switch]$ForceRefresh)
    if ($null -ne $script:DefenderStateCache -and -not $ForceRefresh) {
        return $script:DefenderStateCache
    }

    $regVal = (Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows Defender\Real-Time Protection" -Name "DisableRealtimeMonitoring" -ErrorAction SilentlyContinue).DisableRealtimeMonitoring
    $script:DefenderStateCache = ($regVal -ne 1)
    return $script:DefenderStateCache
}

function Open-DefenderThreatSettings {
    try {
        Start-Process "windowsdefender://threatsettings/" -ErrorAction Stop
    } catch {
        Start-Process "ms-settings:windowsdefender"
    }
}

function Switch-DefenderRealtimeProtection {
    $isEnabled = Get-DefenderRealtimeState -ForceRefresh
    $targetDisable = $isEnabled

    if ($targetDisable) {
        $tamperEnabled = $false
        try {
            $mpStatus = Get-MpComputerStatus -ErrorAction Stop
            if ($mpStatus.IsTamperProtected -eq $true) { $tamperEnabled = $true }
        } catch {
            $tpReg = (Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows Defender\Features" -Name "TamperProtection" -ErrorAction SilentlyContinue).TamperProtection
            if ($tpReg -in @(1, 5)) { $tamperEnabled = $true }
        }

        if ($tamperEnabled) {
            Write-Host ""
            Write-Status -Level "WARN" -Message "偵測到 Windows 安全性「竄改防護」目前為開啟狀態！"
            Write-Host "       由於系統安全機制限制，腳本無法直接關閉即時掃描。" -ForegroundColor Gray
            Write-Host "`n請在即將開啟的「病毒與威脅防護設定」視窗中：" -ForegroundColor Cyan
            Write-Host "  1. 將「即時保護」切換為關閉"
            Write-Host "  2. 往下捲動將「竄改防護」切換為關閉（方便後續腳本直接控制）"
            Write-Host "`n[提示] 3 秒後將自動開啟設定視窗..." -ForegroundColor DarkGray
            Start-Sleep -Seconds 3
            Open-DefenderThreatSettings
            $script:DefenderStateCache = $null
            return
        }
    }

    try {
        Set-MpPreference -DisableRealtimeMonitoring $targetDisable -ErrorAction Stop
        $script:DefenderStateCache = (-not $targetDisable)
        Write-Host ""
        if ($targetDisable) {
            Write-Status -Level "WARN" -Message "已關閉 Windows 安全性「即時保護」掃描！"
        } else {
            Write-Status -Level "OK" -Message "已重新開啟 Windows 安全性「即時保護」掃描！"
        }
    } catch {
        Write-Host ""
        Write-Status -Level "ERR" -Message "變更即時保護狀態失敗：$($_.Exception.Message)"
        Write-Host "[提示] 3 秒後將自動開啟「病毒與威脅防護設定」視窗..." -ForegroundColor Yellow
        Start-Sleep -Seconds 3
        Open-DefenderThreatSettings
        $script:DefenderStateCache = $null
    }
}

function Show-TweaksMenu {
    $items = @(
        @{ Key = "1"; Label = "滑鼠右鍵 › 傳統風格 (支援 Win11 26H2)"; Desc = "展開完整單層右鍵選單並重啟檔案總管"; Action = { Set-ContextMenuStyle -Classic $true } }
        @{ Key = "2"; Label = "滑鼠右鍵 › Win11 新版風格";           Desc = "還原預設現代化精簡右鍵選單";         Action = { Set-ContextMenuStyle -Classic $false } }
        @{ Key = "3"; Label = "電源計畫 › 開啟「終極效能」";          Desc = "解除節能降頻限制以發揮完整硬體效能";   Action = { Enable-UltimatePerformance } }
        @{ Key = "4"; Label = "遊戲元件 › 移除 Xbox Game Bar 並修復連結"; Desc = "徹底移除覆蓋層並修復 ms-gamebar 彈窗"; Action = { Remove-XboxGameBar } }
    )
    Invoke-CursorMenu -Subtitle "系統調校與註冊表" -MenuItems $items
}

# --- core_updater.ps1 ---

# ==============================================================================
# core_updater.ps1 - W11Tool 自動版本更新檢查與下載模組 (v0.4.2)
# ==============================================================================

function Invoke-SelfUpdateCheck {
    param(
        [string]$RootDir = $env:WIN_TOOL_ROOT,
        [switch]$SilentIfLatest
    )

    # 自動檢查模式下，24 小時內已檢查過則直接跳過，避免每次開啟都等待 GitHub API
    $chkFile = Join-Path $env:TEMP "W11Tool_UpdateCheck.txt"
    if ($SilentIfLatest -and (Test-Path $chkFile)) {
        try {
            $lastChk = [DateTime]::Parse((Get-Content $chkFile -Raw).Trim())
            if (((Get-Date) - $lastChk).TotalHours -lt 24) { return }
        } catch {}
    }

    if (-not (Test-InternetConnection -Silent)) { return }

    # 記錄本次檢查時間戳記
    try { (Get-Date).ToString("o") | Set-Content $chkFile -Encoding ASCII -Force } catch {}

    $currentVer = ((Get-AppVersion -RootDir $RootDir) -replace '^[vV]\s*', '').Trim()
    $repo       = "p43200s/W11Tool"

    try {
        $release = Get-GitHubReleaseInfo -Repo $repo -TimeoutSec 12 -UserAgent "W11Tool-Updater"
    } catch {
        if (-not $SilentIfLatest) {
            Write-Status -Level "WARN" -Message $_.Exception.Message
            Wait-UserPause -Message "<< 按 Enter 進入主選單 >>"
        }
        return
    }

    $latestTag = (($release.tag_name) -replace '^[vV]\s*', '').Trim()
    if ([string]::IsNullOrWhiteSpace($latestTag) -or [string]::IsNullOrWhiteSpace($currentVer)) {
        return
    }

    $isNewer = $false
    try {
        $curBase = ($currentVer -split '-')[0]
        $latBase = ($latestTag -split '-')[0]
        $isNewer = ([version]$latBase -gt [version]$curBase)
    } catch {
        $isNewer = ($latestTag -ne $currentVer)
    }

    if (-not $isNewer) {
        if (-not $SilentIfLatest) {
            Write-Status -Level "OK" -Message "目前已是最新版本 (v$currentVer)。"
            Wait-UserPause -Message "<< 按 Enter 進入主選單 >>"
        }
        return
    }

    Write-Host ""
    Write-Status -Level "INFO" -Message "發現新版本！目前版本：v$currentVer  →  最新版本：v$latestTag"
    if ($release.name) {
        Write-Host "       更新說明：$($release.name)" -ForegroundColor Gray
    }

    if (-not (Confirm-CursorYesNo -Prompt "是否立即下載最新版本？" -DefaultYes $true)) {
        Write-Status -Level "WARN" -Message "已略過此次更新。"
        Wait-UserPause -Message "<< 按 Enter 進入主選單 >>"
        return
    }

    $isPackedBat = (-not [string]::IsNullOrWhiteSpace($env:WIN_TOOL_FILE)) -and (Test-Path $env:WIN_TOOL_FILE)
    $asset = $null

    if ($isPackedBat) {
        $asset = @($release.assets) | Where-Object { $_.name -like "W11Tool_*.bat" } | Select-Object -First 1
    }

    if (-not $asset) {
        $asset = @($release.assets) | Select-Object -First 1
    }

    if (-not $asset) {
        Write-Status -Level "WARN" -Message "此 Release 沒有可直接下載的附件，將開啟 GitHub Releases 頁面。"
        Start-Process "https://github.com/$repo/releases/latest"
        Wait-UserPause -Message "<< 按 Enter 進入主選單 >>"
        return
    }

    $targetDir = if ($isPackedBat) { Split-Path -Parent $env:WIN_TOOL_FILE } else { $RootDir }
    $outPath   = Join-Path $targetDir $asset.name

    $dlOk = Invoke-ResumableDownload -Url $asset.browser_download_url -DestinationPath $outPath -DisplayName $asset.name

    if ($dlOk -and (Test-Path $outPath)) {
        Write-Host ""
        Write-Status -Level "OK" -Message "新版已下載至：$outPath"
        Write-Host "       下載資料夾：$targetDir" -ForegroundColor Cyan
        Write-Host "       請關閉目前這個舊版視窗，改執行上方路徑的新版檔案即可。" -ForegroundColor Yellow
        Wait-UserPause -Message "<< 按 Enter 關閉目前視窗 >>"
        exit
    } else {
        Write-Status -Level "ERR" -Message "下載失敗，請稍後再試或手動至 GitHub 下載。"
        Wait-UserPause -Message "<< 按 Enter 進入主選單 >>"
    }
}

# --- ug_nvc.ps1 ---

# ==============================================================================
# ug_nvc.ps1 - NVCleanstall 選項中文速查表 (HTML 輕量版)
# ==============================================================================

function Show-NVCleanstallGuide {
    $html = @'
<!DOCTYPE html>
<html lang="zh-Hant">
<head>
<meta charset="UTF-8">
<title>NVCleanstall 中文說明對照表</title>
<style>
  body { font-family: "Microsoft JhengHei", "Segoe UI", sans-serif; background: #1e1e1e; color: #e0e0e0; margin: 20px auto; max-width: 860px; line-height: 1.5; }
  h2 { color: #4fc1ff; border-bottom: 1px solid #3e3e42; padding-bottom: 6px; margin-top: 24px; font-size: 1.15em; }
  .legend { background: #252526; border: 1px solid #3e3e42; padding: 10px 14px; border-radius: 4px; font-size: 0.9em; }
  .legend span { margin-right: 16px; font-weight: bold; }
  table { width: 100%; border-collapse: collapse; margin-top: 8px; background: #252526; font-size: 0.92em; }
  th, td { border-bottom: 1px solid #3e3e42; padding: 7px 10px; text-align: left; }
  th { background: #333337; color: #fff; }
  tr:nth-child(even) { background: #2a2a2d; }
  .req  { color: #4ec9b0; font-weight: bold; white-space: nowrap; }
  .rec  { color: #569cd6; font-weight: bold; white-space: nowrap; }
  .opt  { color: #dcdcaa; white-space: nowrap; }
  .skip { color: #808080; white-space: nowrap; }
  .warn { color: #f44747; font-weight: bold; white-space: nowrap; }
  .tip  { margin-top: 16px; color: #aaa; font-size: 0.9em; }
</style>
</head>
<body>
  <div class="legend">
    圖例說明：
    <span class="req">● [必勾] 核心必備</span>
    <span class="rec">● [建議] 推薦勾選</span>
    <span class="opt">● [依需求] 視硬體決定</span>
    <span class="skip">● [不勾] 一般免裝</span>
    <span class="warn">● [勿勾] 勾選會異常</span>
  </div>

  <h2>一、 元件選擇 (Select Components)</h2>
  <table>
    <tr><th style="width:32%">英文選項</th><th style="width:10%">建議</th><th>中文功能說明</th></tr>
    <tr><td><b>Display Driver (required)</b></td><td class="req">必勾</td><td>顯示卡核心驅動（系統強制必選）</td></tr>
    <tr><td><b>Legacy Control Panel</b></td><td class="req">必勾</td><td>傳統 NVIDIA 控制面板（解析度、更新率、G-SYNC 設定必備）</td></tr>
    <tr><td><b>HD Audio via HDMI</b></td><td class="opt">依需求</td><td>HDMI / DP 數位音效驅動（螢幕有內建喇叭或接擴大機才需勾）</td></tr>
    <tr><td><b>Microsoft Visual C 2017 Runtimes</b></td><td class="rec">建議</td><td>VC++ 2017 執行時期元件（驅動與遊戲基礎相依套件）</td></tr>
    <tr><td><b>PhysX</b></td><td class="rec">建議</td><td>物理運算引擎（玩 3D 遊戲建議勾選）</td></tr>
    <tr><td><b>USB-C Driver</b></td><td class="skip">不勾</td><td>顯卡 Type-C 介面驅動（僅少數 RTX 20 系列顯卡需要）</td></tr>
    <tr><td><b>FrameView SDK</b></td><td class="skip">不勾</td><td>幀率與功耗監控套件（評測軟體用，一般玩家免裝）</td></tr>
    <tr><td><b>Quadro View</b></td><td class="skip">不勾</td><td>專業繪圖卡桌面視窗分割工具（僅工作站顯卡適用）</td></tr>
    <tr><td><b>Virtual Audio</b></td><td class="skip">不勾</td><td>虛擬音訊裝置（一般使用者免裝）</td></tr>
    <tr><td><b>Telemetry</b></td><td class="warn">勿勾</td><td>遙測數據回傳元件（收集使用習慣，純淨安裝務必不勾）</td></tr>
    <tr><td><b>NV Platform Controllers</b></td><td class="skip">不勾</td><td>筆電平台功耗控制器（桌機免勾）</td></tr>
    <tr><td><b>NVIDIA DLISR</b></td><td class="skip">不勾</td><td>深度學習影像超解析度 SDK 元件（一般遊戲不需要）</td></tr>
    <tr><td><b>NVIDIA App (及下方所有子項目)</b></td><td class="skip">不勾</td><td>新版官方遊戲最佳化與錄影套件（包含 Container / ShadowPlay / Backend）</td></tr>
  </table>

  <h2>二、 安裝微調 (Installation Tweaks)</h2>
  <table>
    <tr><th style="width:36%">英文選項</th><th style="width:10%">建議</th><th>中文功能說明</th></tr>
    <tr><td><b>Disable Installer Telemetry &amp; Advertising</b></td><td class="req">必勾</td><td>停用安裝程式遙測與廣告畫面</td></tr>
    <tr><td><b>Unattended Express Installation</b></td><td class="rec">建議</td><td>無人值守快速安裝（自動完成安裝流程）</td></tr>
    <tr><td><b>Perform a Clean Installation</b></td><td class="rec">建議</td><td>執行全新安裝（清除舊版驅動設定檔與快取）</td></tr>
    <tr><td><b>Add Hardware Support</b></td><td class="skip">不勾</td><td>強制寫入硬體相容性 ID（魔改驅動或特殊筆電才用）</td></tr>
    <tr><td><b>Enable DLSS Indicator</b></td><td class="skip">不勾</td><td>遊戲內左下角顯示 DLSS 版本浮水印（除錯測試用）</td></tr>
    <tr><td><b>Disable Multiplane Overlay (MPO)</b></td><td class="opt">依需求</td><td>停用多平面重疊（若雙螢幕看網頁/影片會閃爍黑屏可勾選修復）</td></tr>
    <tr><td><b>Disable Ansel</b></td><td class="rec">建議</td><td>停用 Ansel 遊戲截圖功能（釋放熱鍵並減少背景掛載）</td></tr>
    <tr><td><b>Show Expert Tweaks</b></td><td class="rec">建議</td><td>展開進階專家微調選項（顯示下方第三區設定）</td></tr>
  </table>

  <h2>三、 進階專家微調 (Show Expert Tweaks)</h2>
  <table>
    <tr><th style="width:38%">英文選項</th><th style="width:10%">建議</th><th>中文功能說明</th></tr>
    <tr><td><b>Disable Driver Telemetry</b></td><td class="rec">建議</td><td>停用驅動程式背景遙測服務</td></tr>
    <tr><td><b>Disable NVIDIA Container</b></td><td class="warn">勿勾</td><td>⚠️ 勾選會導致「NVIDIA 控制面板」無法開啟，千萬別勾</td></tr>
    <tr><td><b>Disable NVIDIA HD Audio device sleep timer</b></td><td class="opt">依需求</td><td>解決 HDMI 螢幕喇叭待機喚醒後前 1~2 秒沒聲音的問題</td></tr>
    <tr><td><b>Enable Message Signaled Interrupts</b></td><td class="rec">建議</td><td>啟用 MSI 中斷模式（降低顯卡與 CPU 通訊延遲）</td></tr>
    <tr><td><b>Disable HDCP</b></td><td class="warn">勿勾</td><td>⚠️ 勾選會導致 Netflix、Disney+ 等串流平台無法看高畫質</td></tr>
    <tr><td><b>Apply NVENC Session Limit Patch</b></td><td class="opt">依需求</td><td>解除 NVENC 同時轉碼數量限制（多開直播或媒體伺服器轉碼用）</td></tr>
    <tr><td><b>Start external application</b></td><td class="skip">不勾</td><td>安裝完成後自動執行自訂外部程式</td></tr>
  </table>

  <div class="tip">💡 提示：勾選完畢後，可點 NVCleanstall 左下角「Save Settings」存成 .ini 檔供下次自動載入。</div>
</body>
</html>
'@

    $outHtml = Join-Path $env:TEMP "W11Tool_NVCleanstall_Guide.html"
    [System.IO.File]::WriteAllText($outHtml, $html, (New-Object System.Text.UTF8Encoding $true))
    Start-Process $outHtml
}

# --- core_menu.ps1 ---

# ==============================================================================
# core_menu.ps1 - W11Tool 主程式進入點與系統狀態儀表板 (v0.4.2 Debug)
# ==============================================================================

$ErrorActionPreference = "Stop"
$RootDir = if ($env:WIN_TOOL_ROOT) { $env:WIN_TOOL_ROOT } else { Split-Path -Parent $PSScriptRoot }

try {
    
    Invoke-SelfUpdateCheck -RootDir $RootDir -SilentIfLatest

    $cfg = Get-WinToolConfig -RootDir $RootDir
    $ver = Get-AppVersion -RootDir $RootDir
    $Host.UI.RawUI.WindowTitle = "$($cfg.AppName) v$ver"

    $global:DefenderMenuItem = @{
        Key      = "R"
        Label    = "Windows 安全性即時保護"
        Desc     = "切換 Windows Defender 即時病毒與威脅防護開關"
        Tag      = "[檢測中]"
        TagColor = "DarkGray"
        Action   = { Switch-DefenderRealtimeProtection }
    }

    $mainMenuItems = @(
        $global:DefenderMenuItem
        @{ Separator = $true }
        @{ Key = "1";  Label = "線上工具庫";             Desc = "即時載入 MAS、Win11Debloat、CTT 等開源工具"; Action = { Show-OnlineToolsMenu -RootDir $RootDir }; NoPause = $true }
        @{ Key = "2";  Label = "系統調校與註冊表";       Desc = "傳統右鍵選單、終極效能電源與移除 Game Bar";   Action = { Show-TweaksMenu }; NoPause = $true }
        @{ Key = "3";  Label = "Office 部署與 KMS 啟動"; Desc = "自動下載 ODT 部署 Office 2024 / 365 與啟動";  Action = { Show-OfficeMenu -RootDir $RootDir }; NoPause = $true }
        @{ Key = "4";  Label = "常用工具安裝";           Desc = "WinGet 雙欄多選批次安裝與 NVCleanstall 對照";  Action = { Show-SoftwareInstallMenu -RootDir $RootDir }; NoPause = $true }
        @{ Key = "5";  Label = "免安裝工具管理中心";     Desc = "追蹤、斷線續傳下載與自動解壓部署免安裝工具";    Action = { Show-PortableToolsMenu -RootDir $RootDir }; NoPause = $true }
        @{ Key = "6";  Label = "系統硬體資訊";           Desc = "開啟 Windows 系統資訊 (msinfo32)";            Action = { Start-Process msinfo32 }; NoPause = $true }
        @{ Separator = $true }
        @{ Key = "99"; Label = "軟體更新";               Desc = "透過 WinGet 批次升級本機所有已安裝軟體";      Action = { Invoke-SystemSoftwareUpdate }; NoPause = $true }
    )

    $mainFooterItems = @(
        @{ Key = "0"; Label = "離開工具箱"; Action = { return "EXIT" }; NoPause = $true }
    )

    $renderMainDashboard = {
        $rtEnabled = Get-DefenderRealtimeState
        $global:DefenderMenuItem.Tag      = if ($rtEnabled) { "[ 啟動 ]" } else { "[ 關閉 ]" }
        $global:DefenderMenuItem.TagColor = if ($rtEnabled) { "Green" } else { "Yellow" }

        $netOk    = Test-InternetConnection -Silent
        $netLabel = if ($netOk) { "已連線" } else { "離線" }
        $netColor = if ($netOk) { "Green" } else { "Red" }

        $sysSummary = Get-SystemSummary
        $div        = Get-LineDivider

        Write-Host " $($sysSummary.Line1)" -ForegroundColor Gray
        Write-Host " $($sysSummary.Line2)" -ForegroundColor Gray
        Write-Host -NoNewline " 網路: " -ForegroundColor Gray
        Write-Host $netLabel -ForegroundColor $netColor
        Write-Host $div -ForegroundColor DarkCyan
    }

    Invoke-CursorMenu `
        -Subtitle "" `
        -MenuItems $mainMenuItems `
        -FooterItems $mainFooterItems `
        -RenderHeaderExtra $renderMainDashboard `
        -RootDir $RootDir
}
catch {
    try { [Console]::CursorVisible = $true } catch {}
    $errReport = @"

==================== [FATAL ERROR] ====================
錯誤訊息: $($_.Exception.Message)
發生位置: $($_.InvocationInfo.ScriptName) 第 $($_.InvocationInfo.ScriptLineNumber) 行
錯誤程式碼: $($_.InvocationInfo.Line.Trim())
堆疊追蹤:
$($_.ScriptStackTrace)
=======================================================
"@
    Write-Host $errReport -ForegroundColor Red
    if ($RootDir) {
        $errReport | Out-File -FilePath (Join-Path $RootDir "error_debug.log") -Encoding UTF8
    }
    Write-Host "詳細錯誤已寫入 error_debug.log，按任意鍵結束..." -ForegroundColor Yellow
    [void][Console]::ReadKey($true)
    exit 1
}
