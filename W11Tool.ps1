# W11Tool v0.4.0 (Standalone PowerShell Edition)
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
    DefaultVer = "0.4.0"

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

    # GitHub Releases 工具下載清單
    GitHubList = @(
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
    )
}
$global:WinToolVersion = "0.4.0"
$src_core_utils = [System.Text.Encoding]::UTF8.GetString([Convert]::FromBase64String("JGdsb2JhbDpQcm9ncmVzc1ByZWZlcmVuY2UgPSAnU2lsZW50bHlDb250aW51ZScNCltOZXQuU2VydmljZVBvaW50TWFuYWdlcl06OlNlY3VyaXR5UHJvdG9jb2wgPSBbTmV0LlNlY3VyaXR5UHJvdG9jb2xUeXBlXTo6VGxzMTIgLWJvciBbTmV0LlNlY3VyaXR5UHJvdG9jb2xUeXBlXTo6VGxzMTMNCg0KJHNjcmlwdDpOZXRDaGVja2VkICAgICAgPSAkZmFsc2UNCiRzY3JpcHQ6V2luR2V0Q2hlY2tlZCAgID0gJGZhbHNlDQokc2NyaXB0OlN5c1N1bW1hcnlDYWNoZSA9ICRudWxsDQokc2NyaXB0Okluc3RhbGxlZElkU2V0ICA9ICRudWxsDQoNCmZ1bmN0aW9uIEdldC1XaW5Ub29sQ29uZmlnIHsNCiAgICBwYXJhbShbc3RyaW5nXSRSb290RGlyID0gJGVudjpXSU5fVE9PTF9ST09UKQ0KICAgIGlmICgkbnVsbCAtbmUgJGdsb2JhbDpXaW5Ub29sQ29uZmlnKSB7IHJldHVybiAkZ2xvYmFsOldpblRvb2xDb25maWcgfQ0KICAgICRjZmdGaWxlID0gSm9pbi1QYXRoICRSb290RGlyICJfc3JjXGNvcmVfY29uZmlnLnBzZDEiDQogICAgaWYgKFRlc3QtUGF0aCAkY2ZnRmlsZSkgew0KICAgICAgICAkZ2xvYmFsOldpblRvb2xDb25maWcgPSBJbXBvcnQtUG93ZXJTaGVsbERhdGFGaWxlICRjZmdGaWxlDQogICAgICAgIHJldHVybiAkZ2xvYmFsOldpblRvb2xDb25maWcNCiAgICB9DQogICAgdGhyb3cgIuaJvuS4jeWIsOioreWumuaqlO+8miRjZmdGaWxl77yM5LiU6KiY5oa26auU5Lit5pyq5rOo5YWlIFdpblRvb2xDb25maWfjgIIiDQp9DQoNCmZ1bmN0aW9uIEdldC1BcHBWZXJzaW9uIHsNCiAgICBwYXJhbShbc3RyaW5nXSRSb290RGlyID0gJGVudjpXSU5fVE9PTF9ST09UKQ0KICAgIGlmICgkZ2xvYmFsOldpblRvb2xWZXJzaW9uKSB7IHJldHVybiAkZ2xvYmFsOldpblRvb2xWZXJzaW9uIH0NCg0KICAgICRmb2xkZXJOYW1lID0gaWYgKCRSb290RGlyKSB7IFNwbGl0LVBhdGggJFJvb3REaXIgLUxlYWYgfSBlbHNlIHsgIiIgfQ0KICAgIGlmICgkZm9sZGVyTmFtZSAtbWF0Y2ggJyhbXGRcLl0rKSQnKSB7DQogICAgICAgICRnbG9iYWw6V2luVG9vbFZlcnNpb24gPSAkTWF0Y2hlc1sxXQ0KICAgIH0gZWxzZSB7DQogICAgICAgICRjZmcgPSBHZXQtV2luVG9vbENvbmZpZyAtUm9vdERpciAkUm9vdERpcg0KICAgICAgICAkZ2xvYmFsOldpblRvb2xWZXJzaW9uID0gaWYgKCRjZmcuRGVmYXVsdFZlcikgeyAkY2ZnLkRlZmF1bHRWZXIgfSBlbHNlIHsgIjAuMDMiIH0NCiAgICB9DQogICAgcmV0dXJuICRnbG9iYWw6V2luVG9vbFZlcnNpb24NCn0NCg0KZnVuY3Rpb24gR2V0LVN5c3RlbVN1bW1hcnkgew0KICAgIGlmICgkc2NyaXB0OlN5c1N1bW1hcnlDYWNoZSkgeyByZXR1cm4gJHNjcmlwdDpTeXNTdW1tYXJ5Q2FjaGUgfQ0KDQogICAgdHJ5IHsNCiAgICAgICAgJG9zSW5mbyAgPSBHZXQtSXRlbVByb3BlcnR5ICJIS0xNOlxTT0ZUV0FSRVxNaWNyb3NvZnRcV2luZG93cyBOVFxDdXJyZW50VmVyc2lvbiIgLUVycm9yQWN0aW9uIFNpbGVudGx5Q29udGludWUNCiAgICAgICAgJGVkaXRpb24gPSAoJG9zSW5mby5Qcm9kdWN0TmFtZSAtcmVwbGFjZSAnV2luZG93cyAnLCAnV2luJyAtcmVwbGFjZSAnRW50ZXJwcmlzZScsICdFbnQnIC1yZXBsYWNlICdQcm9mZXNzaW9uYWwnLCAnUHJvJykNCiAgICAgICAgaWYgKCRvc0luZm8uQ3VycmVudEJ1aWxkTnVtYmVyIC1nZSAyMjAwMCkgeyAkZWRpdGlvbiA9ICRlZGl0aW9uIC1yZXBsYWNlICdXaW4xMCcsICdXaW4xMScgfQ0KICAgICAgICAkZGlzcFZlciA9IGlmICgkb3NJbmZvLkRpc3BsYXlWZXJzaW9uKSB7ICRvc0luZm8uRGlzcGxheVZlcnNpb24gfSBlbHNlIHsgIiIgfQ0KICAgICAgICAkYnVpbGQgICA9ICRvc0luZm8uQ3VycmVudEJ1aWxkTnVtYmVyDQoNCiAgICAgICAgJGNwdVJhdyAgPSAoR2V0LUNpbUluc3RhbmNlIFdpbjMyX1Byb2Nlc3NvciAtRXJyb3JBY3Rpb24gU2lsZW50bHlDb250aW51ZSB8IFNlbGVjdC1PYmplY3QgLUZpcnN0IDEpLk5hbWUNCiAgICAgICAgJGNwdU5hbWUgPSAoJGNwdVJhdyAtcmVwbGFjZSAnXChSXCl8XChUTVwpfENQVXxQcm9jZXNzb3J8QC4qfHdpdGggUmFkZW9uLip8XGQrLUNvcmUnLCAnJyAtcmVwbGFjZSAnXHMrJywgJyAnKS5UcmltKCkNCiAgICAgICAgaWYgKCRjcHVOYW1lLkxlbmd0aCAtZ3QgMzApIHsgJGNwdU5hbWUgPSAkY3B1TmFtZS5TdWJzdHJpbmcoMCwgMzApLlRyaW0oKSB9DQoNCiAgICAgICAgIyDoroDlj5bkuLvmqZ/mnb/lu6DniYzoiIflnovomZ/vvIzkuKbnsr7nsKHluLjoposgT0VNIOW7oOeJjOWFqOWQjQ0KICAgICAgICAkbWJJbmZvID0gR2V0LUNpbUluc3RhbmNlIFdpbjMyX0Jhc2VCb2FyZCAtRXJyb3JBY3Rpb24gU2lsZW50bHlDb250aW51ZSB8IFNlbGVjdC1PYmplY3QgLUZpcnN0IDENCiAgICAgICAgJG1mZ1JhdyA9IGlmICgkbWJJbmZvLk1hbnVmYWN0dXJlcikgeyAkbWJJbmZvLk1hbnVmYWN0dXJlci5UcmltKCkgfSBlbHNlIHsgIiIgfQ0KICAgICAgICAkbWZnID0gc3dpdGNoIC1SZWdleCAoJG1mZ1Jhdykgew0KICAgICAgICAgICAgJ0FTVVNUZUsnICAgIHsgJ0FTVVMnOyBicmVhayB9DQogICAgICAgICAgICAnTWljcm8tU3RhcicgeyAnTVNJJzsgYnJlYWsgfQ0KICAgICAgICAgICAgJ0dpZ2FieXRlJyAgIHsgJ0dpZ2FieXRlJzsgYnJlYWsgfQ0KICAgICAgICAgICAgJ0FTUm9jaycgICAgIHsgJ0FTUm9jayc7IGJyZWFrIH0NCiAgICAgICAgICAgICdCSU9TVEFSJyAgICB7ICdCSU9TVEFSJzsgYnJlYWsgfQ0KICAgICAgICAgICAgJ0NvbG9yZnVsJyAgIHsgJ0NvbG9yZnVsJzsgYnJlYWsgfQ0KICAgICAgICAgICAgJ0RlbGwnICAgICAgIHsgJ0RlbGwnOyBicmVhayB9DQogICAgICAgICAgICAnSGV3bGV0dHxIUCcgeyAnSFAnOyBicmVhayB9DQogICAgICAgICAgICAnTGVub3ZvJyAgICAgeyAnTGVub3ZvJzsgYnJlYWsgfQ0KICAgICAgICAgICAgJ0FjZXInICAgICAgIHsgJ0FjZXInOyBicmVhayB9DQogICAgICAgICAgICBkZWZhdWx0ICAgICAgeyAoJG1mZ1JhdyAtcmVwbGFjZSAnVG8gYmUgZmlsbGVkIGJ5IE9cLkVcLk1cLnxEZWZhdWx0IHN0cmluZ3xTeXN0ZW0gbWFudWZhY3R1cmVyJywgJycpLlRyaW0oKSB9DQogICAgICAgIH0NCg0KICAgICAgICAkcHJvZFJhdyA9IGlmICgkbWJJbmZvLlByb2R1Y3QpIHsgJG1iSW5mby5Qcm9kdWN0IH0gZWxzZSB7ICLmnKrnn6XlnovomZ8iIH0NCiAgICAgICAgJHByb2QgICAgPSAoJHByb2RSYXcgLXJlcGxhY2UgJ1RvIGJlIGZpbGxlZCBieSBPXC5FXC5NXC58RGVmYXVsdCBzdHJpbmd8U3lzdGVtIFByb2R1Y3QgTmFtZScsICfmnKrnn6XlnovomZ8nIC1yZXBsYWNlICdccysnLCAnICcpLlRyaW0oKQ0KDQogICAgICAgICMg6Iul5bug54mM5a2Y5Zyo5LiU5Z6L6Jmf6ZaL6aCt5bCa5pyq5YyF5ZCr6Kmy5bug54mM77yI5aaCIEFTVVMgLyBST0cgLyBUVUbvvInvvIzliYfoh6rli5Xoo5zkuIrlu6DniYzliY3ntrQNCiAgICAgICAgJG1iTmFtZSA9IGlmICgkbWZnIC1hbmQgJHByb2QgLW5lICLmnKrnn6XlnovomZ8iIC1hbmQgJHByb2QgLW5vdG1hdGNoICJeKCRtZmd8Uk9HfFRVRnxNQUd8TVBHfE1FR3xQUk8pXGIiKSB7DQogICAgICAgICAgICAiJG1mZyAkcHJvZCINCiAgICAgICAgfSBlbHNlIHsNCiAgICAgICAgICAgICRwcm9kDQogICAgICAgIH0NCiAgICAgICAgaWYgKCRtYk5hbWUuTGVuZ3RoIC1ndCAyOCkgeyAkbWJOYW1lID0gJG1iTmFtZS5TdWJzdHJpbmcoMCwgMjgpLlRyaW0oKSB9DQoNCiAgICAgICAgJHJhbUJ5dGVzID0gKEdldC1DaW1JbnN0YW5jZSBXaW4zMl9Db21wdXRlclN5c3RlbSAtRXJyb3JBY3Rpb24gU2lsZW50bHlDb250aW51ZSkuVG90YWxQaHlzaWNhbE1lbW9yeQ0KICAgICAgICAkcmFtR0IgICAgPSBpZiAoJHJhbUJ5dGVzKSB7IFtNYXRoXTo6Um91bmQoJHJhbUJ5dGVzIC8gMUdCKSB9IGVsc2UgeyAwIH0NCg0KICAgICAgICAkc2NyaXB0OlN5c1N1bW1hcnlDYWNoZSA9IEB7DQogICAgICAgICAgICBMaW5lMSA9ICJDUFU6ICRjcHVOYW1lIOKUgiBNQjogJG1iTmFtZSDilIIgUkFNOiAke3JhbUdCfUdCIg0KICAgICAgICAgICAgTGluZTIgPSAiT1M6ICRlZGl0aW9uICRkaXNwVmVyICgkYnVpbGQpIg0KICAgICAgICB9DQogICAgfSBjYXRjaCB7DQogICAgICAgICRzY3JpcHQ6U3lzU3VtbWFyeUNhY2hlID0gQHsNCiAgICAgICAgICAgIExpbmUxID0gIkNQVTog5pyq55+lIOKUgiBNQjog5pyq55+lIOKUgiBSQU06IOacquefpSINCiAgICAgICAgICAgIExpbmUyID0gIk9TOiBXaW5kb3dzIDExIg0KICAgICAgICB9DQogICAgfQ0KICAgIHJldHVybiAkc2NyaXB0OlN5c1N1bW1hcnlDYWNoZQ0KfQ0KDQpmdW5jdGlvbiBSZXNvbHZlLU11bHRpU2VsZWN0aW9uIHsNCiAgICBwYXJhbSgNCiAgICAgICAgW3N0cmluZ10kSW5wdXRTdHIsDQogICAgICAgIFtpbnRdJE1heENvdW50DQogICAgKQ0KICAgIFtTeXN0ZW0uQ29sbGVjdGlvbnMuR2VuZXJpYy5MaXN0W2ludF1dJHNlbGVjdGVkID0gW1N5c3RlbS5Db2xsZWN0aW9ucy5HZW5lcmljLkxpc3RbaW50XV06Om5ldygpDQogICAgaWYgKFtzdHJpbmddOjpJc051bGxPcldoaXRlU3BhY2UoJElucHV0U3RyKSAtb3IgJE1heENvdW50IC1sZSAwKSB7DQogICAgICAgIHJldHVybiBbaW50W11dQCgpDQogICAgfQ0KDQogICAgJHRva2VucyA9ICRJbnB1dFN0ciAtc3BsaXQgJ1ssXHNdKycgfCBXaGVyZS1PYmplY3QgeyAkXyAtbmUgIiIgfQ0KDQogICAgZm9yZWFjaCAoJHQgaW4gJHRva2Vucykgew0KICAgICAgICBpZiAoJHQgLW1hdGNoICdeKFxkKyktKFxkKykkJykgew0KICAgICAgICAgICAgJHN0YXJ0ID0gW2ludF0kTWF0Y2hlc1sxXQ0KICAgICAgICAgICAgJGVuZCAgID0gW2ludF0kTWF0Y2hlc1syXQ0KICAgICAgICAgICAgaWYgKCRzdGFydCAtbGUgJGVuZCkgew0KICAgICAgICAgICAgICAgIGZvciAoJG4gPSAkc3RhcnQ7ICRuIC1sZSAkZW5kOyAkbisrKSB7DQogICAgICAgICAgICAgICAgICAgIGlmICgkbiAtZ2UgMSAtYW5kICRuIC1sZSAkTWF4Q291bnQgLWFuZCAtbm90ICRzZWxlY3RlZC5Db250YWlucygkbikpIHsNCiAgICAgICAgICAgICAgICAgICAgICAgIFt2b2lkXSRzZWxlY3RlZC5BZGQoJG4pDQogICAgICAgICAgICAgICAgICAgIH0NCiAgICAgICAgICAgICAgICB9DQogICAgICAgICAgICB9DQogICAgICAgIH0gZWxzZWlmICgkdCAtbWF0Y2ggJ15cZCskJykgew0KICAgICAgICAgICAgJG4gPSBbaW50XSR0DQogICAgICAgICAgICBpZiAoJG4gLWdlIDEgLWFuZCAkbiAtbGUgJE1heENvdW50IC1hbmQgLW5vdCAkc2VsZWN0ZWQuQ29udGFpbnMoJG4pKSB7DQogICAgICAgICAgICAgICAgW3ZvaWRdJHNlbGVjdGVkLkFkZCgkbikNCiAgICAgICAgICAgIH0NCiAgICAgICAgfQ0KICAgIH0NCiAgICByZXR1cm4gW2ludFtdXSRzZWxlY3RlZC5Ub0FycmF5KCkNCn0NCg0KZnVuY3Rpb24gVGVzdC1JbnRlcm5ldENvbm5lY3Rpb24gew0KICAgIHBhcmFtKFtzd2l0Y2hdJFNpbGVudCkNCiAgICBpZiAoJHNjcmlwdDpOZXRDaGVja2VkKSB7IHJldHVybiAkdHJ1ZSB9DQoNCiAgICAkZW5kcG9pbnRzID0gQCgNCiAgICAgICAgQHsgSG9zdCA9ICIxLjEuMS4xIjsgUG9ydCA9IDQ0MyB9LA0KICAgICAgICBAeyBIb3N0ID0gIjguOC44LjgiOyBQb3J0ID0gNTMgfSwNCiAgICAgICAgQHsgSG9zdCA9ICIyMjMuNS41LjUiOyBQb3J0ID0gNTMgfQ0KICAgICkNCg0KICAgIGZvcmVhY2ggKCRlcCBpbiAkZW5kcG9pbnRzKSB7DQogICAgICAgICR0Y3AgPSBOZXctT2JqZWN0IFN5c3RlbS5OZXQuU29ja2V0cy5UY3BDbGllbnQNCiAgICAgICAgdHJ5IHsNCiAgICAgICAgICAgICRpYXIgPSAkdGNwLkJlZ2luQ29ubmVjdCgkZXAuSG9zdCwgJGVwLlBvcnQsICRudWxsLCAkbnVsbCkNCiAgICAgICAgICAgIGlmICgkaWFyLkFzeW5jV2FpdEhhbmRsZS5XYWl0T25lKDEyMDAsICRmYWxzZSkgLWFuZCAkdGNwLkNvbm5lY3RlZCkgew0KICAgICAgICAgICAgICAgICR0Y3AuRW5kQ29ubmVjdCgkaWFyKQ0KICAgICAgICAgICAgICAgICRzY3JpcHQ6TmV0Q2hlY2tlZCA9ICR0cnVlDQogICAgICAgICAgICAgICAgcmV0dXJuICR0cnVlDQogICAgICAgICAgICB9DQogICAgICAgIH0gY2F0Y2ggew0KICAgICAgICAgICAgIyDlmJfoqabkuIvkuIDlgIvnr4Dpu54NCiAgICAgICAgfSBmaW5hbGx5IHsNCiAgICAgICAgICAgICR0Y3AuQ2xvc2UoKQ0KICAgICAgICB9DQogICAgfQ0KDQogICAgaWYgKC1ub3QgJFNpbGVudCkgew0KICAgICAgICBXcml0ZS1Ib3N0ICJgbltFUlJdIOeEoeazlemAo+e3muiHs+e2sumam+e2sui3r++8jOiri+aqouafpee2sui3r+ioreWumuOAgiIgLUZvcmVncm91bmRDb2xvciBSZWQNCiAgICAgICAgV2FpdC1Vc2VyUGF1c2UgLU1lc3NhZ2UgIjw8IOaMiSBFbnRlciDnubznuowgPj4iDQogICAgfQ0KICAgIHJldHVybiAkZmFsc2UNCn0NCg0KZnVuY3Rpb24gQ29uZmlybS1XaW5HZXRSZWFkeSB7DQogICAgaWYgKCRzY3JpcHQ6V2luR2V0Q2hlY2tlZCkgeyByZXR1cm4gJHRydWUgfQ0KICAgIFdyaXRlLUhvc3QgIltJTkZPXSDpqZforYkgV2luR2V0IOWll+S7tueuoeeQhuWToS4uLiIgLUZvcmVncm91bmRDb2xvciBEYXJrR3JheQ0KDQogICAgJHdnID0gR2V0LUNvbW1hbmQgd2luZ2V0IC1FcnJvckFjdGlvbiBTaWxlbnRseUNvbnRpbnVlDQogICAgaWYgKC1ub3QgJHdnKSB7DQogICAgICAgIFdyaXRlLUhvc3QgIltGSVhdIOWYl+ippumHjeaWsOiou+WGiiBBcHAgSW5zdGFsbGVyLi4uIiAtRm9yZWdyb3VuZENvbG9yIFllbGxvdw0KICAgICAgICBHZXQtQXBweFBhY2thZ2UgLUFsbFVzZXJzIE1pY3Jvc29mdC5EZXNrdG9wQXBwSW5zdGFsbGVyIHwgRm9yRWFjaC1PYmplY3Qgew0KICAgICAgICAgICAgQWRkLUFwcHhQYWNrYWdlIC1EaXNhYmxlRGV2ZWxvcG1lbnRNb2RlIC1SZWdpc3RlciAoSm9pbi1QYXRoICRfLkluc3RhbGxMb2NhdGlvbiAiQXBwWE1hbmlmZXN0LnhtbCIpIC1FcnJvckFjdGlvbiBTaWxlbnRseUNvbnRpbnVlDQogICAgICAgIH0NCiAgICAgICAgU3RhcnQtU2xlZXAgLVNlY29uZHMgMg0KICAgICAgICAkd2cgPSBHZXQtQ29tbWFuZCB3aW5nZXQgLUVycm9yQWN0aW9uIFNpbGVudGx5Q29udGludWUNCiAgICB9DQoNCiAgICBpZiAoLW5vdCAkd2cpIHsNCiAgICAgICAgV3JpdGUtSG9zdCAiW0VSUl0gV2luR2V0IOeEoeazleS9v+eUqO+8jOiri+iHsyBNaWNyb3NvZnQgU3RvcmUg5pu05paw44CM5oeJ55So56iL5byP5a6J6KOd56iL5byPIChBcHAgSW5zdGFsbGVyKeOAjeOAgiIgLUZvcmVncm91bmRDb2xvciBSZWQNCiAgICAgICAgV2FpdC1Vc2VyUGF1c2UgLU1lc3NhZ2UgIjw8IOaMiSBFbnRlciDnubznuowgPj4iDQogICAgICAgIHJldHVybiAkZmFsc2UNCiAgICB9DQoNCiAgICB3aW5nZXQgc291cmNlIGxpc3QgPiRudWxsIDI+JjENCiAgICBpZiAoJExBU1RFWElUQ09ERSAtbmUgMCkgew0KICAgICAgICBXcml0ZS1Ib3N0ICJbRklYXSDph43nva7kuKbmm7TmlrAgV2luR2V0IOS+hua6kC4uLiIgLUZvcmVncm91bmRDb2xvciBZZWxsb3cNCiAgICAgICAgd2luZ2V0IHNvdXJjZSByZXNldCAtLWZvcmNlID4kbnVsbCAyPiYxDQogICAgICAgIHdpbmdldCBzb3VyY2UgdXBkYXRlID4kbnVsbCAyPiYxDQogICAgfQ0KDQogICAgJHNjcmlwdDpXaW5HZXRDaGVja2VkID0gJHRydWUNCiAgICByZXR1cm4gJHRydWUNCn0NCg0KZnVuY3Rpb24gR2V0LUluc3RhbGxlZFdpbkdldElkcyB7DQogICAgcGFyYW0oW3N3aXRjaF0kRm9yY2VSZWZyZXNoKQ0KICAgIGlmICgkc2NyaXB0Okluc3RhbGxlZElkU2V0IC1hbmQgLW5vdCAkRm9yY2VSZWZyZXNoKSB7DQogICAgICAgIHJldHVybiAsJHNjcmlwdDpJbnN0YWxsZWRJZFNldA0KICAgIH0NCg0KICAgICRzZXQgPSBbU3lzdGVtLkNvbGxlY3Rpb25zLkdlbmVyaWMuSGFzaFNldFtzdHJpbmddXTo6bmV3KFtTeXN0ZW0uU3RyaW5nQ29tcGFyZXJdOjpPcmRpbmFsSWdub3JlQ2FzZSkNCg0KICAgICMgMS4g6YCP6YGOIFdpbkdldCDljK/lh7ogSlNPTiDmuIXllq7vvIjntZDmp4vljJbovLjlh7rvvIzkuI3lj5foppbnqpflr6zluqblvbHpn7/vvIzkuZ/kuI3mnIPmlLnororoppbnqpflpKflsI/vvIkNCiAgICAkdG1wSnNvbiA9IEpvaW4tUGF0aCAkZW52OlRFTVAgIndpbmdldF9pbnN0YWxsZWRfJChbZ3VpZF06Ok5ld0d1aWQoKS5Ub1N0cmluZygnTicpKS5qc29uIg0KICAgIHRyeSB7DQogICAgICAgIHdpbmdldCBleHBvcnQgLW8gIiR0bXBKc29uIiAtLWFjY2VwdC1zb3VyY2UtYWdyZWVtZW50cyA+JG51bGwgMj4mMQ0KICAgICAgICBpZiAoVGVzdC1QYXRoICR0bXBKc29uKSB7DQogICAgICAgICAgICAkZXhwb3J0RGF0YSA9IEdldC1Db250ZW50ICR0bXBKc29uIC1SYXcgLUVuY29kaW5nIFVURjggfCBDb252ZXJ0RnJvbS1Kc29uDQogICAgICAgICAgICBmb3JlYWNoICgkc3JjIGluICRleHBvcnREYXRhLlNvdXJjZXMpIHsNCiAgICAgICAgICAgICAgICBmb3JlYWNoICgkcGtnIGluICRzcmMuUGFja2FnZXMpIHsNCiAgICAgICAgICAgICAgICAgICAgaWYgKCRwa2cuUGFja2FnZUlkZW50aWZpZXIpIHsNCiAgICAgICAgICAgICAgICAgICAgICAgIFt2b2lkXSRzZXQuQWRkKCRwa2cuUGFja2FnZUlkZW50aWZpZXIpDQogICAgICAgICAgICAgICAgICAgIH0NCiAgICAgICAgICAgICAgICB9DQogICAgICAgICAgICB9DQogICAgICAgIH0NCiAgICB9IGNhdGNoIHsNCiAgICAgICAgIyDlv73nlaXljK/lh7rnlbDluLgNCiAgICB9IGZpbmFsbHkgew0KICAgICAgICBpZiAoVGVzdC1QYXRoICR0bXBKc29uKSB7IFJlbW92ZS1JdGVtICR0bXBKc29uIC1Gb3JjZSAtRXJyb3JBY3Rpb24gU2lsZW50bHlDb250aW51ZSB9DQogICAgfQ0KDQogICAgIyAyLiDlhaflu7ogU3RvcmUgQXBwIOWBtea4rA0KICAgICRhcHB4TWFwID0gQHsNCiAgICAgICAgIk1pY3Jvc29mdC5QYWludCIgICAgICAgICAgICAgPSAiOVBDRlM1QjZUNzIwIg0KICAgICAgICAiTWljcm9zb2Z0LldpbmRvd3NDYWxjdWxhdG9yIiA9ICI5V1pETkNSRkhWTjUiDQogICAgICAgICJNaWNyb3NvZnQuV2luZG93cy5QaG90b3MiICAgID0gIjlGWkJNS0xHMDNEMyINCiAgICAgICAgIk1pY3Jvc29mdC5TY3JlZW5Ta2V0Y2giICAgICAgPSAiOU1aOTVLTDhNUjBMIg0KICAgICAgICAiTWljcm9zb2Z0LldpbmRvd3NUZXJtaW5hbCIgICA9ICI5TkJMR0dINE1TNkIiDQogICAgICAgICJNaWNyb3NvZnQuUG93ZXJUb3lzIiAgICAgICAgID0gIk1pY3Jvc29mdC5Qb3dlclRveXMiDQogICAgfQ0KICAgICRpbnN0YWxsZWRBcHB4ID0gQChHZXQtQXBweFBhY2thZ2UgLUVycm9yQWN0aW9uIFNpbGVudGx5Q29udGludWUpLk5hbWUNCiAgICBmb3JlYWNoICgka2V5IGluICRhcHB4TWFwLktleXMpIHsNCiAgICAgICAgaWYgKCRpbnN0YWxsZWRBcHB4IC1jb250YWlucyAka2V5KSB7DQogICAgICAgICAgICBbdm9pZF0kc2V0LkFkZCgkYXBweE1hcFska2V5XSkNCiAgICAgICAgfQ0KICAgIH0NCg0KICAgICMgMy4g5bi46KaL5YKz57Wx5a6J6KOd6Lev5b6R6KOc6b2KDQogICAgaWYgKChUZXN0LVBhdGggIiRlbnY6UHJvZ3JhbUZpbGVzXDctWmlwXDd6LmV4ZSIpIC1vciAoVGVzdC1QYXRoICIke2VudjpQcm9ncmFtRmlsZXMoeDg2KX1cNy1aaXBcN3ouZXhlIikpIHsNCiAgICAgICAgW3ZvaWRdJHNldC5BZGQoIjd6aXAuN3ppcCIpDQogICAgfQ0KICAgIGlmICgoVGVzdC1QYXRoICIkZW52OlByb2dyYW1GaWxlc1xQb3dlclRveXNcUG93ZXJUb3lzLmV4ZSIpIC1vciAoVGVzdC1QYXRoICIkZW52OkxPQ0FMQVBQREFUQVxQb3dlclRveXNcUG93ZXJUb3lzLmV4ZSIpKSB7DQogICAgICAgIFt2b2lkXSRzZXQuQWRkKCJNaWNyb3NvZnQuUG93ZXJUb3lzIikNCiAgICB9DQoNCiAgICAkc2NyaXB0Okluc3RhbGxlZElkU2V0ID0gJHNldA0KICAgIHJldHVybiAsJHNldA0KfQ0KDQpmdW5jdGlvbiBTZXQtUmVnaXN0cnlWYWx1ZSB7DQogICAgcGFyYW0oDQogICAgICAgIFtzdHJpbmddJFBhdGgsDQogICAgICAgIFtzdHJpbmddJE5hbWUsDQogICAgICAgIFtvYmplY3RdJFZhbHVlLA0KICAgICAgICBbc3RyaW5nXSRUeXBlID0gIkRXb3JkIg0KICAgICkNCiAgICBpZiAoLW5vdCAoVGVzdC1QYXRoICRQYXRoKSkgew0KICAgICAgICBOZXctSXRlbSAtUGF0aCAkUGF0aCAtRm9yY2UgfCBPdXQtTnVsbA0KICAgIH0NCiAgICBOZXctSXRlbVByb3BlcnR5IC1QYXRoICRQYXRoIC1OYW1lICROYW1lIC1WYWx1ZSAkVmFsdWUgLVByb3BlcnR5VHlwZSAkVHlwZSAtRm9yY2UgfCBPdXQtTnVsbA0KfQ0K"))
New-Module -Name "WinToolCore_Utils" -ScriptBlock ([ScriptBlock]::Create($src_core_utils)) | Import-Module -Force
$src_ui_engine = [System.Text.Encoding]::UTF8.GetString([Convert]::FromBase64String("IyA9PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT0NCiMgdWlfZW5naW5lLnBzbTEgLSBXMTFUb29sIOe1guerr+apn+eEoemWg+eIjeS6kuWLlSBVSSDlvJXmk44gKHYwLjQuMCkNCiMg5pSv5o+077ya5YWo5b2iL+WNiuW9ouWtl+WvrOeyvua6luWwjem9iuOAgeWWrumBuOa4uOaomemBuOWWruOAgembmeWNgOmbmeashC/pm5nooYzlpJrpgbjliIbpoIHlvJXmk44NCiMgPT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09DQoNCiRnbG9iYWw6V2luVG9vbFdpZHRoID0gMTAwDQoNCiMgPT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09DQojIDAuIOe1guerr+apnyBJTUUg6Ly45YWl5rOV54uA5oWL5o6n5Yi277yI6YCy5YWl6YG45Zau6Ieq5YuV5YiH6Iux5paH77yM6YG/5YWN5rOo6Z+z5pSU5oiq56m655m96Y2177yJDQojID09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PQ0KaWYgKC1ub3QgKFtTeXN0ZW0uTWFuYWdlbWVudC5BdXRvbWF0aW9uLlBTVHlwZU5hbWVdJ1dpblRvb2xJbWVIZWxwZXInKS5UeXBlKSB7DQogICAgQWRkLVR5cGUgLVR5cGVEZWZpbml0aW9uIEAiDQp1c2luZyBTeXN0ZW07DQp1c2luZyBTeXN0ZW0uUnVudGltZS5JbnRlcm9wU2VydmljZXM7DQoNCnB1YmxpYyBzdGF0aWMgY2xhc3MgV2luVG9vbEltZUhlbHBlciB7DQogICAgW0RsbEltcG9ydCgia2VybmVsMzIuZGxsIildDQogICAgcHJpdmF0ZSBzdGF0aWMgZXh0ZXJuIEludFB0ciBHZXRDb25zb2xlV2luZG93KCk7DQoNCiAgICBbRGxsSW1wb3J0KCJ1c2VyMzIuZGxsIildDQogICAgcHJpdmF0ZSBzdGF0aWMgZXh0ZXJuIEludFB0ciBHZXRGb3JlZ3JvdW5kV2luZG93KCk7DQoNCiAgICBbRGxsSW1wb3J0KCJpbW0zMi5kbGwiKV0NCiAgICBwcml2YXRlIHN0YXRpYyBleHRlcm4gSW50UHRyIEltbUdldERlZmF1bHRJTUVXbmQoSW50UHRyIGhXbmQpOw0KDQogICAgW0RsbEltcG9ydCgidXNlcjMyLmRsbCIsIENoYXJTZXQgPSBDaGFyU2V0LkF1dG8pXQ0KICAgIHByaXZhdGUgc3RhdGljIGV4dGVybiBJbnRQdHIgU2VuZE1lc3NhZ2UoSW50UHRyIGhXbmQsIHVpbnQgTXNnLCBJbnRQdHIgd1BhcmFtLCBJbnRQdHIgbFBhcmFtKTsNCg0KICAgIFtEbGxJbXBvcnQoInVzZXIzMi5kbGwiKV0NCiAgICBwcml2YXRlIHN0YXRpYyBleHRlcm4gc2hvcnQgR2V0QXN5bmNLZXlTdGF0ZShpbnQgdktleSk7DQoNCiAgICBwcml2YXRlIGNvbnN0IHVpbnQgV01fSU1FX0NPTlRST0wgPSAweDAyODM7DQogICAgcHJpdmF0ZSBjb25zdCBpbnQgSU1DX0dFVE9QRU5TVEFUVVMgPSAweDAwMDU7DQogICAgcHJpdmF0ZSBjb25zdCBpbnQgSU1DX1NFVE9QRU5TVEFUVVMgPSAweDAwMDY7DQogICAgcHJpdmF0ZSBjb25zdCBpbnQgVktfU1BBQ0UgPSAweDIwOw0KDQogICAgcHJpdmF0ZSBzdGF0aWMgSW50UHRyIEdldFRhcmdldEltZVdpbmRvdygpIHsNCiAgICAgICAgSW50UHRyIGhXbmQgPSBHZXRDb25zb2xlV2luZG93KCk7DQogICAgICAgIGlmIChoV25kID09IEludFB0ci5aZXJvKSBoV25kID0gR2V0Rm9yZWdyb3VuZFdpbmRvdygpOw0KICAgICAgICBpZiAoaFduZCA9PSBJbnRQdHIuWmVybykgcmV0dXJuIEludFB0ci5aZXJvOw0KICAgICAgICByZXR1cm4gSW1tR2V0RGVmYXVsdElNRVduZChoV25kKTsNCiAgICB9DQoNCiAgICBwdWJsaWMgc3RhdGljIGJvb2wgU2V0RW5nbGlzaE1vZGUoKSB7DQogICAgICAgIHRyeSB7DQogICAgICAgICAgICBJbnRQdHIgaW1lV25kID0gR2V0VGFyZ2V0SW1lV2luZG93KCk7DQogICAgICAgICAgICBpZiAoaW1lV25kID09IEludFB0ci5aZXJvKSByZXR1cm4gZmFsc2U7DQogICAgICAgICAgICBib29sIHdhc09wZW4gPSBTZW5kTWVzc2FnZShpbWVXbmQsIFdNX0lNRV9DT05UUk9MLCAoSW50UHRyKUlNQ19HRVRPUEVOU1RBVFVTLCBJbnRQdHIuWmVybykgIT0gSW50UHRyLlplcm87DQogICAgICAgICAgICBpZiAod2FzT3Blbikgew0KICAgICAgICAgICAgICAgIFNlbmRNZXNzYWdlKGltZVduZCwgV01fSU1FX0NPTlRST0wsIChJbnRQdHIpSU1DX1NFVE9QRU5TVEFUVVMsIEludFB0ci5aZXJvKTsNCiAgICAgICAgICAgIH0NCiAgICAgICAgICAgIHJldHVybiB3YXNPcGVuOw0KICAgICAgICB9IGNhdGNoIHsNCiAgICAgICAgICAgIHJldHVybiBmYWxzZTsNCiAgICAgICAgfQ0KICAgIH0NCg0KICAgIHB1YmxpYyBzdGF0aWMgdm9pZCBSZXN0b3JlSW1lTW9kZShib29sIHNob3VsZE9wZW4pIHsNCiAgICAgICAgaWYgKCFzaG91bGRPcGVuKSByZXR1cm47DQogICAgICAgIHRyeSB7DQogICAgICAgICAgICBJbnRQdHIgaW1lV25kID0gR2V0VGFyZ2V0SW1lV2luZG93KCk7DQogICAgICAgICAgICBpZiAoaW1lV25kICE9IEludFB0ci5aZXJvKSB7DQogICAgICAgICAgICAgICAgU2VuZE1lc3NhZ2UoaW1lV25kLCBXTV9JTUVfQ09OVFJPTCwgKEludFB0cilJTUNfU0VUT1BFTlNUQVRVUywgKEludFB0cikxKTsNCiAgICAgICAgICAgIH0NCiAgICAgICAgfSBjYXRjaCB7fQ0KICAgIH0NCg0KICAgIHB1YmxpYyBzdGF0aWMgYm9vbCBJc1BoeXNpY2FsU3BhY2VQcmVzc2VkKCkgew0KICAgICAgICB0cnkgew0KICAgICAgICAgICAgcmV0dXJuIChHZXRBc3luY0tleVN0YXRlKFZLX1NQQUNFKSAmIDB4ODAwMCkgIT0gMDsNCiAgICAgICAgfSBjYXRjaCB7DQogICAgICAgICAgICByZXR1cm4gZmFsc2U7DQogICAgICAgIH0NCiAgICB9DQp9DQoiQCAtRXJyb3JBY3Rpb24gU2lsZW50bHlDb250aW51ZQ0KfQ0KDQojID09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PQ0KIyAxLiDlr6zlrZflhYPoqIjnrpfjgIHmiKrmlrfoiIfln7rnpI7mjpLniYjovJTliqkNCiMgPT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09DQpmdW5jdGlvbiBHZXQtTGluZURpdmlkZXIgew0KICAgIHBhcmFtKFtzdHJpbmddJENoYXIgPSAi4pSAIikNCiAgICByZXR1cm4gKCRDaGFyICogJGdsb2JhbDpXaW5Ub29sV2lkdGgpDQp9DQoNCmZ1bmN0aW9uIEdldC1WaXN1YWxXaWR0aCB7DQogICAgcGFyYW0oW3N0cmluZ10kVGV4dCkNCiAgICBpZiAoW3N0cmluZ106OklzTnVsbE9yRW1wdHkoJFRleHQpKSB7IHJldHVybiAwIH0NCiAgICAkdmlzV2lkdGggPSAwDQogICAgZm9yZWFjaCAoJGNoYXIgaW4gJFRleHQuVG9DaGFyQXJyYXkoKSkgew0KICAgICAgICAkY29kZSA9IFtpbnRdJGNoYXINCiAgICAgICAgaWYgKCgkY29kZSAtZ2UgMHgxMTAwIC1hbmQgJGNvZGUgLWxlIDB4MTE1RikgLW9yDQogICAgICAgICAgICAoJGNvZGUgLWdlIDB4MkU4MCAtYW5kICRjb2RlIC1sZSAweDlGRkYpIC1vcg0KICAgICAgICAgICAgKCRjb2RlIC1nZSAweEFDMDAgLWFuZCAkY29kZSAtbGUgMHhEN0FGKSAtb3INCiAgICAgICAgICAgICgkY29kZSAtZ2UgMHhGOTAwIC1hbmQgJGNvZGUgLWxlIDB4RkFGRikgLW9yDQogICAgICAgICAgICAoJGNvZGUgLWdlIDB4RkUxMCAtYW5kICRjb2RlIC1sZSAweEZFMTkpIC1vcg0KICAgICAgICAgICAgKCRjb2RlIC1nZSAweEZFMzAgLWFuZCAkY29kZSAtbGUgMHhGRTZGKSAtb3INCiAgICAgICAgICAgICgkY29kZSAtZ2UgMHhGRjAwIC1hbmQgJGNvZGUgLWxlIDB4RkY2MCkgLW9yDQogICAgICAgICAgICAoJGNvZGUgLWdlIDB4RkZFMCAtYW5kICRjb2RlIC1sZSAweEZGRTYpKSB7DQogICAgICAgICAgICAkdmlzV2lkdGggKz0gMg0KICAgICAgICB9IGVsc2Ugew0KICAgICAgICAgICAgJHZpc1dpZHRoICs9IDENCiAgICAgICAgfQ0KICAgIH0NCiAgICByZXR1cm4gJHZpc1dpZHRoDQp9DQoNCmZ1bmN0aW9uIExpbWl0LVN0cmluZ0Rpc3BsYXlXaWR0aCB7DQogICAgcGFyYW0oDQogICAgICAgIFtzdHJpbmddJFRleHQsDQogICAgICAgIFtpbnRdJE1heFdpZHRoDQogICAgKQ0KICAgIGlmIChbc3RyaW5nXTo6SXNOdWxsT3JFbXB0eSgkVGV4dCkgLW9yICRNYXhXaWR0aCAtbGUgMCkgeyByZXR1cm4gIiIgfQ0KICAgIGlmICgoR2V0LVZpc3VhbFdpZHRoIC1UZXh0ICRUZXh0KSAtbGUgJE1heFdpZHRoKSB7IHJldHVybiAkVGV4dCB9DQogICAgaWYgKCRNYXhXaWR0aCAtbGUgMykgeyByZXR1cm4gIi4iICogJE1heFdpZHRoIH0NCg0KICAgICR0YXJnZXRXID0gJE1heFdpZHRoIC0gMw0KICAgICRhY2NXICAgID0gMA0KICAgICRzYiAgICAgID0gW1N5c3RlbS5UZXh0LlN0cmluZ0J1aWxkZXJdOjpuZXcoKQ0KDQogICAgZm9yZWFjaCAoJGNoYXIgaW4gJFRleHQuVG9DaGFyQXJyYXkoKSkgew0KICAgICAgICAkY2hhclcgPSBHZXQtVmlzdWFsV2lkdGggLVRleHQgKFtzdHJpbmddJGNoYXIpDQogICAgICAgIGlmICgoJGFjY1cgKyAkY2hhclcpIC1ndCAkdGFyZ2V0VykgeyBicmVhayB9DQogICAgICAgIFt2b2lkXSRzYi5BcHBlbmQoJGNoYXIpDQogICAgICAgICRhY2NXICs9ICRjaGFyVw0KICAgIH0NCiAgICByZXR1cm4gIiQoJHNiLlRvU3RyaW5nKCkpLi4uIg0KfQ0KDQpmdW5jdGlvbiBGb3JtYXQtUGFkUmlnaHQgew0KICAgIHBhcmFtKA0KICAgICAgICBbc3RyaW5nXSRUZXh0LA0KICAgICAgICBbaW50XSRXaWR0aA0KICAgICkNCiAgICAkY2xpcHBlZCAgPSBMaW1pdC1TdHJpbmdEaXNwbGF5V2lkdGggLVRleHQgJFRleHQgLU1heFdpZHRoICRXaWR0aA0KICAgICR2aXNXaWR0aCA9IEdldC1WaXN1YWxXaWR0aCAtVGV4dCAkY2xpcHBlZA0KICAgICRwYWQgICAgICA9IFtNYXRoXTo6TWF4KDAsICRXaWR0aCAtICR2aXNXaWR0aCkNCiAgICByZXR1cm4gJGNsaXBwZWQgKyAoIiAiICogJHBhZCkNCn0NCg0KZnVuY3Rpb24gV3JpdGUtU3RhdHVzIHsNCiAgICBwYXJhbSgNCiAgICAgICAgW1ZhbGlkYXRlU2V0KCJJTkZPIiwgIk9LIiwgIldBUk4iLCAiRVJSIiwgIlNURVAiKV0NCiAgICAgICAgW3N0cmluZ10kTGV2ZWwgPSAiSU5GTyIsDQogICAgICAgIFtzdHJpbmddJE1lc3NhZ2UNCiAgICApDQogICAgJGNvbG9yTWFwID0gQHsNCiAgICAgICAgIklORk8iID0gIkN5YW4iDQogICAgICAgICJPSyIgICA9ICJHcmVlbiINCiAgICAgICAgIldBUk4iID0gIlllbGxvdyINCiAgICAgICAgIkVSUiIgID0gIlJlZCINCiAgICAgICAgIlNURVAiID0gIk1hZ2VudGEiDQogICAgfQ0KICAgIFdyaXRlLUhvc3QgIlskTGV2ZWxdICIgLU5vTmV3bGluZSAtRm9yZWdyb3VuZENvbG9yICRjb2xvck1hcFskTGV2ZWxdDQogICAgV3JpdGUtSG9zdCAkTWVzc2FnZQ0KfQ0KDQpmdW5jdGlvbiBTaG93LUhlYWRlciB7DQogICAgcGFyYW0oDQogICAgICAgIFtzdHJpbmddJFN1YnRpdGxlID0gIiIsDQogICAgICAgIFtzdHJpbmddJFJpZ2h0VGFnID0gIiIsDQogICAgICAgIFtzdHJpbmddJFJvb3REaXIgPSAkZW52OldJTl9UT09MX1JPT1QNCiAgICApDQogICAgQ2xlYXItSG9zdA0KICAgICRjZmcgPSBHZXQtV2luVG9vbENvbmZpZyAtUm9vdERpciAkUm9vdERpcg0KICAgICR2ZXIgPSBHZXQtQXBwVmVyc2lvbiAtUm9vdERpciAkUm9vdERpcg0KICAgICRkaXYgPSBHZXQtTGluZURpdmlkZXINCiAgICAkdyAgID0gW2ludF0kZ2xvYmFsOldpblRvb2xXaWR0aA0KDQogICAgV3JpdGUtSG9zdCAkZGl2IC1Gb3JlZ3JvdW5kQ29sb3IgRGFya0N5YW4NCiAgICAkYmFzZVRpdGxlID0gIiAkKCRjZmcuQXBwTmFtZSkgdiR2ZXIiDQogICAgJGxlZnRUaXRsZSA9IGlmICgkU3VidGl0bGUpIHsgIiRiYXNlVGl0bGUgIOKAuiAgJFN1YnRpdGxlIiB9IGVsc2UgeyAkYmFzZVRpdGxlIH0NCg0KICAgIGlmICgtbm90IFtzdHJpbmddOjpJc051bGxPcldoaXRlU3BhY2UoJFJpZ2h0VGFnKSkgew0KICAgICAgICAkcmlnaHRTdHIgPSAiJFJpZ2h0VGFnICINCiAgICAgICAgJHJpZ2h0VyAgID0gR2V0LVZpc3VhbFdpZHRoIC1UZXh0ICRyaWdodFN0cg0KICAgICAgICAkbGVmdFcgICAgPSBbTWF0aF06Ok1heCgxMCwgJHcgLSAkcmlnaHRXKQ0KICAgICAgICBXcml0ZS1Ib3N0IC1Ob05ld2xpbmUgKEZvcm1hdC1QYWRSaWdodCAtVGV4dCAkbGVmdFRpdGxlIC1XaWR0aCAkbGVmdFcpIC1Gb3JlZ3JvdW5kQ29sb3IgQ3lhbg0KICAgICAgICBXcml0ZS1Ib3N0ICRyaWdodFN0ciAtRm9yZWdyb3VuZENvbG9yIFllbGxvdw0KICAgIH0gZWxzZSB7DQogICAgICAgIFdyaXRlLUhvc3QgJGxlZnRUaXRsZSAtRm9yZWdyb3VuZENvbG9yIEN5YW4NCiAgICB9DQogICAgV3JpdGUtSG9zdCAkZGl2IC1Gb3JlZ3JvdW5kQ29sb3IgRGFya0N5YW4NCn0NCg0KZnVuY3Rpb24gU2hvdy1Gb290ZXIgew0KICAgIHBhcmFtKFtzdHJpbmddJEhpbnRUZXh0ID0gIiBbIDBdIOi/lOWbnuS4u+mBuOWWriIpDQogICAgJGRpdiA9IEdldC1MaW5lRGl2aWRlcg0KICAgIGlmICgkSGludFRleHQpIHsNCiAgICAgICAgV3JpdGUtSG9zdCAkZGl2IC1Gb3JlZ3JvdW5kQ29sb3IgRGFya0N5YW4NCiAgICAgICAgV3JpdGUtSG9zdCAkSGludFRleHQgLUZvcmVncm91bmRDb2xvciBEYXJrR3JheQ0KICAgIH0NCiAgICBXcml0ZS1Ib3N0ICRkaXYgLUZvcmVncm91bmRDb2xvciBEYXJrQ3lhbg0KfQ0KDQpmdW5jdGlvbiBXYWl0LVVzZXJQYXVzZSB7DQogICAgcGFyYW0oW3N0cmluZ10kTWVzc2FnZSA9ICI8PCDmjIkgRW50ZXIg57m857qMID4+IikNCiAgICBXcml0ZS1Ib3N0ICIiDQogICAgV3JpdGUtSG9zdCAkTWVzc2FnZSAtRm9yZWdyb3VuZENvbG9yIFllbGxvdw0KICAgIHdoaWxlICgkdHJ1ZSkgew0KICAgICAgICAka2V5ID0gW0NvbnNvbGVdOjpSZWFkS2V5KCR0cnVlKQ0KICAgICAgICBpZiAoJGtleS5LZXkgLWVxIFtDb25zb2xlS2V5XTo6RW50ZXIpIHsgYnJlYWsgfQ0KICAgIH0NCn0NCg0KIyA9PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT0NCiMgMi4g5Zau6YG45ri45qiZ6YG45Zau5byV5pOOIChJbnZva2UtQ3Vyc29yTWVudSkNCiMgICAg5pSv5o+0IOKGkS/ihpMg56e75YuV5ri45qiZIOKWtuOAgUVudGVyIOWft+ihjOOAgUVzYyAvIDAg6L+U5Zue44CB5Zau6Y216IiH6ZuZ5L2N5pW45b+r5o236Y21ICjlpoIgOTkpDQojID09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PQ0KZnVuY3Rpb24gV3JpdGUtQ3Vyc29yTWVudVJvdyB7DQogICAgcGFyYW0oDQogICAgICAgIFtoYXNodGFibGVdJEl0ZW0sDQogICAgICAgIFtpbnRdJEtleUNvbFdpZHRoLA0KICAgICAgICBbaW50XSRXaWR0aCwNCiAgICAgICAgW2Jvb2xdJElzU2VsZWN0ZWQsDQogICAgICAgIFtpbnRdJEN1cnNvclkgPSAtMSwNCiAgICAgICAgW2Jvb2xdJFNob3dEZXNjID0gJGZhbHNlDQogICAgKQ0KDQogICAgaWYgKCRDdXJzb3JZIC1nZSAwKSB7DQogICAgICAgIHRyeSB7IFtDb25zb2xlXTo6U2V0Q3Vyc29yUG9zaXRpb24oMCwgJEN1cnNvclkpIH0gY2F0Y2gge30NCiAgICB9DQoNCiAgICAkcG9pbnRlciA9IGlmICgkSXNTZWxlY3RlZCkgeyAiIOKWtiAiIH0gZWxzZSB7ICIgICAiIH0NCiAgICAka2V5U3RyICA9IGlmICgkSXRlbS5LZXkpIHsgKFtzdHJpbmddJEl0ZW0uS2V5KS5Ub1VwcGVyKCkgfSBlbHNlIHsgIiIgfQ0KICAgICRrZXlCb3ggID0gaWYgKCRrZXlTdHIuTGVuZ3RoIC1nZSAyKSB7ICJbJGtleVN0cl0iIH0gZWxzZSB7ICJbICRrZXlTdHJdIiB9DQogICAgJGtleVRleHQgPSBGb3JtYXQtUGFkUmlnaHQgLVRleHQgJGtleUJveCAtV2lkdGggJEtleUNvbFdpZHRoDQoNCiAgICAkbGFiZWxUZXh0ID0gW3N0cmluZ10kSXRlbS5MYWJlbA0KICAgICRkZXNjVGV4dCAgPSBpZiAoJFNob3dEZXNjIC1hbmQgJEl0ZW0uRGVzYykgeyBbc3RyaW5nXSRJdGVtLkRlc2MgfSBlbHNlIHsgIiIgfQ0KICAgICR0YWdUZXh0ICAgPSBpZiAoJEl0ZW0uVGFnKSAgeyBbc3RyaW5nXSRJdGVtLlRhZyB9ICBlbHNlIHsgIiIgfQ0KDQogICAgJHVzZWRXID0gKEdldC1WaXN1YWxXaWR0aCAtVGV4dCAkcG9pbnRlcikgKyAkS2V5Q29sV2lkdGggKyAxDQogICAgJHRhZ1cgID0gaWYgKCR0YWdUZXh0KSB7IChHZXQtVmlzdWFsV2lkdGggLVRleHQgJHRhZ1RleHQpICsgMiB9IGVsc2UgeyAwIH0NCiAgICAkbWFpblcgPSBbTWF0aF06Ok1heCgxMCwgJFdpZHRoIC0gJHVzZWRXIC0gJHRhZ1cpDQoNCiAgICBpZiAoJElzU2VsZWN0ZWQpIHsNCiAgICAgICAgJGJnID0gIkRhcmtDeWFuIg0KICAgICAgICBXcml0ZS1Ib3N0ICRwb2ludGVyIC1Ob05ld2xpbmUgLUZvcmVncm91bmRDb2xvciBZZWxsb3cgLUJhY2tncm91bmRDb2xvciAkYmcNCiAgICAgICAgV3JpdGUtSG9zdCAiJGtleVRleHQgIiAtTm9OZXdsaW5lIC1Gb3JlZ3JvdW5kQ29sb3IgWWVsbG93IC1CYWNrZ3JvdW5kQ29sb3IgJGJnDQoNCiAgICAgICAgaWYgKCRkZXNjVGV4dCkgew0KICAgICAgICAgICAgJGxibFBhcnQgPSAiJGxhYmVsVGV4dCAgIg0KICAgICAgICAgICAgJGxibFcgICAgPSBHZXQtVmlzdWFsV2lkdGggLVRleHQgJGxibFBhcnQNCiAgICAgICAgICAgIGlmICgkbGJsVyAtbHQgKCRtYWluVyAtIDYpKSB7DQogICAgICAgICAgICAgICAgJHJlbURlc2MgPSBMaW1pdC1TdHJpbmdEaXNwbGF5V2lkdGggLVRleHQgJGRlc2NUZXh0IC1NYXhXaWR0aCAoJG1haW5XIC0gJGxibFcpDQogICAgICAgICAgICAgICAgJHBhZExlbiAgPSBbTWF0aF06Ok1heCgwLCAkbWFpblcgLSAkbGJsVyAtIChHZXQtVmlzdWFsV2lkdGggLVRleHQgJHJlbURlc2MpKQ0KICAgICAgICAgICAgICAgIFdyaXRlLUhvc3QgJGxibFBhcnQgLU5vTmV3bGluZSAtRm9yZWdyb3VuZENvbG9yIFdoaXRlIC1CYWNrZ3JvdW5kQ29sb3IgJGJnDQogICAgICAgICAgICAgICAgV3JpdGUtSG9zdCAoJHJlbURlc2MgKyAoIiAiICogJHBhZExlbikpIC1Ob05ld2xpbmUgLUZvcmVncm91bmRDb2xvciBHcmF5IC1CYWNrZ3JvdW5kQ29sb3IgJGJnDQogICAgICAgICAgICB9IGVsc2Ugew0KICAgICAgICAgICAgICAgIFdyaXRlLUhvc3QgKEZvcm1hdC1QYWRSaWdodCAtVGV4dCAkbGFiZWxUZXh0IC1XaWR0aCAkbWFpblcpIC1Ob05ld2xpbmUgLUZvcmVncm91bmRDb2xvciBXaGl0ZSAtQmFja2dyb3VuZENvbG9yICRiZw0KICAgICAgICAgICAgfQ0KICAgICAgICB9IGVsc2Ugew0KICAgICAgICAgICAgV3JpdGUtSG9zdCAoRm9ybWF0LVBhZFJpZ2h0IC1UZXh0ICRsYWJlbFRleHQgLVdpZHRoICRtYWluVykgLU5vTmV3bGluZSAtRm9yZWdyb3VuZENvbG9yIFdoaXRlIC1CYWNrZ3JvdW5kQ29sb3IgJGJnDQogICAgICAgIH0NCg0KICAgICAgICBpZiAoJHRhZ1RleHQpIHsNCiAgICAgICAgICAgICR0YWdGZyA9IGlmICgkSXRlbS5UYWdDb2xvcikgeyAkSXRlbS5UYWdDb2xvciB9IGVsc2UgeyAiR3JlZW4iIH0NCiAgICAgICAgICAgIFdyaXRlLUhvc3QgIiAkdGFnVGV4dCAiIC1Gb3JlZ3JvdW5kQ29sb3IgJHRhZ0ZnIC1CYWNrZ3JvdW5kQ29sb3IgJGJnDQogICAgICAgIH0gZWxzZSB7DQogICAgICAgICAgICBXcml0ZS1Ib3N0ICIiIC1CYWNrZ3JvdW5kQ29sb3IgJGJnDQogICAgICAgIH0NCiAgICB9IGVsc2Ugew0KICAgICAgICBXcml0ZS1Ib3N0ICRwb2ludGVyIC1Ob05ld2xpbmUgLUZvcmVncm91bmRDb2xvciBDeWFuDQogICAgICAgIFdyaXRlLUhvc3QgIiRrZXlUZXh0ICIgLU5vTmV3bGluZSAtRm9yZWdyb3VuZENvbG9yIFllbGxvdw0KDQogICAgICAgIGlmICgkZGVzY1RleHQpIHsNCiAgICAgICAgICAgICRsYmxQYXJ0ID0gIiRsYWJlbFRleHQgICINCiAgICAgICAgICAgICRsYmxXICAgID0gR2V0LVZpc3VhbFdpZHRoIC1UZXh0ICRsYmxQYXJ0DQogICAgICAgICAgICBpZiAoJGxibFcgLWx0ICgkbWFpblcgLSA2KSkgew0KICAgICAgICAgICAgICAgICRyZW1EZXNjID0gTGltaXQtU3RyaW5nRGlzcGxheVdpZHRoIC1UZXh0ICRkZXNjVGV4dCAtTWF4V2lkdGggKCRtYWluVyAtICRsYmxXKQ0KICAgICAgICAgICAgICAgICRwYWRMZW4gID0gW01hdGhdOjpNYXgoMCwgJG1haW5XIC0gJGxibFcgLSAoR2V0LVZpc3VhbFdpZHRoIC1UZXh0ICRyZW1EZXNjKSkNCiAgICAgICAgICAgICAgICBXcml0ZS1Ib3N0ICRsYmxQYXJ0IC1Ob05ld2xpbmUgLUZvcmVncm91bmRDb2xvciBXaGl0ZQ0KICAgICAgICAgICAgICAgIFdyaXRlLUhvc3QgKCRyZW1EZXNjICsgKCIgIiAqICRwYWRMZW4pKSAtTm9OZXdsaW5lIC1Gb3JlZ3JvdW5kQ29sb3IgRGFya0dyYXkNCiAgICAgICAgICAgIH0gZWxzZSB7DQogICAgICAgICAgICAgICAgV3JpdGUtSG9zdCAoRm9ybWF0LVBhZFJpZ2h0IC1UZXh0ICRsYWJlbFRleHQgLVdpZHRoICRtYWluVykgLU5vTmV3bGluZSAtRm9yZWdyb3VuZENvbG9yIFdoaXRlDQogICAgICAgICAgICB9DQogICAgICAgIH0gZWxzZSB7DQogICAgICAgICAgICBXcml0ZS1Ib3N0IChGb3JtYXQtUGFkUmlnaHQgLVRleHQgJGxhYmVsVGV4dCAtV2lkdGggJG1haW5XKSAtTm9OZXdsaW5lIC1Gb3JlZ3JvdW5kQ29sb3IgV2hpdGUNCiAgICAgICAgfQ0KDQogICAgICAgIGlmICgkdGFnVGV4dCkgew0KICAgICAgICAgICAgJHRhZ0ZnID0gaWYgKCRJdGVtLlRhZ0NvbG9yKSB7ICRJdGVtLlRhZ0NvbG9yIH0gZWxzZSB7ICJHcmVlbiIgfQ0KICAgICAgICAgICAgV3JpdGUtSG9zdCAiICR0YWdUZXh0ICIgLUZvcmVncm91bmRDb2xvciAkdGFnRmcNCiAgICAgICAgfSBlbHNlIHsNCiAgICAgICAgICAgIFdyaXRlLUhvc3QgIiINCiAgICAgICAgfQ0KICAgIH0NCn0NCg0KZnVuY3Rpb24gSW52b2tlLUN1cnNvck1lbnUgew0KICAgIHBhcmFtKA0KICAgICAgICBbc3RyaW5nXSRTdWJ0aXRsZSA9ICIiLA0KICAgICAgICBbYXJyYXldJE1lbnVJdGVtcywNCiAgICAgICAgW2FycmF5XSRGb290ZXJJdGVtcyA9IEAoDQogICAgICAgICAgICBAeyBLZXkgPSAiMCI7IExhYmVsID0gIui/lOWbnuS4u+mBuOWWriI7IEFjdGlvbiA9IHsgcmV0dXJuICJSRVRVUk4iIH07IE5vUGF1c2UgPSAkdHJ1ZSB9DQogICAgICAgICksDQogICAgICAgIFtzY3JpcHRibG9ja10kUmVuZGVySGVhZGVyRXh0cmEgPSAkbnVsbCwNCiAgICAgICAgW3NjcmlwdGJsb2NrXSRDdXN0b21LZXlIYW5kbGVyID0gJG51bGwsDQogICAgICAgIFtzdHJpbmddJFJvb3REaXIgPSAkZW52OldJTl9UT09MX1JPT1QNCiAgICApDQoNCiAgICAkdyAgICAgICAgICAgICA9IFtpbnRdJGdsb2JhbDpXaW5Ub29sV2lkdGgNCiAgICAkc2VsZWN0ZWRJbmRleCA9IDANCiAgICAkZGlnaXRCdWZmZXIgICA9ICIiDQogICAgJGxhc3REaWdpdFRpbWUgPSBbRGF0ZVRpbWVdOjpNaW5WYWx1ZQ0KICAgICRzaG93SW5saW5lRGVzYyA9ICRmYWxzZQ0KDQogICAgd2hpbGUgKCR0cnVlKSB7DQogICAgICAgIFNob3ctSGVhZGVyIC1TdWJ0aXRsZSAkU3VidGl0bGUgLVJvb3REaXIgJFJvb3REaXINCg0KICAgICAgICBpZiAoJG51bGwgLW5lICRSZW5kZXJIZWFkZXJFeHRyYSkgew0KICAgICAgICAgICAgJiAkUmVuZGVySGVhZGVyRXh0cmENCiAgICAgICAgfQ0KDQogICAgICAgICRzZWxlY3RhYmxlRW50cmllcyA9IFtTeXN0ZW0uQ29sbGVjdGlvbnMuR2VuZXJpYy5MaXN0W1BTQ3VzdG9tT2JqZWN0XV06Om5ldygpDQoNCiAgICAgICAgIyDoqIjnrpflv6vmjbfpjbXmrITkvY3lr6zluqYNCiAgICAgICAgJGtleUNvbFdpZHRoID0gNA0KICAgICAgICBmb3JlYWNoICgkbSBpbiBAKCRNZW51SXRlbXMpICsgQCgkRm9vdGVySXRlbXMpKSB7DQogICAgICAgICAgICBpZiAoJG51bGwgLW5lICRtIC1hbmQgLW5vdCAkbS5TZXBhcmF0b3IgLWFuZCAkbS5LZXkpIHsNCiAgICAgICAgICAgICAgICAka1N0ciA9IChbc3RyaW5nXSRtLktleSkuVHJpbSgpDQogICAgICAgICAgICAgICAgJGJveFcgPSBpZiAoJGtTdHIuTGVuZ3RoIC1nZSAyKSB7ICRrU3RyLkxlbmd0aCArIDIgfSBlbHNlIHsgNCB9DQogICAgICAgICAgICAgICAgaWYgKCRib3hXIC1ndCAka2V5Q29sV2lkdGgpIHsgJGtleUNvbFdpZHRoID0gJGJveFcgfQ0KICAgICAgICAgICAgfQ0KICAgICAgICB9DQoNCiAgICAgICAgIyDnuaroo73kuLvpgbjllq7ljYANCiAgICAgICAgZm9yZWFjaCAoJGl0ZW0gaW4gJE1lbnVJdGVtcykgew0KICAgICAgICAgICAgaWYgKCRudWxsIC1lcSAkaXRlbSkgeyBjb250aW51ZSB9DQogICAgICAgICAgICBpZiAoJGl0ZW0uU2VwYXJhdG9yKSB7DQogICAgICAgICAgICAgICAgV3JpdGUtSG9zdCAiIg0KICAgICAgICAgICAgICAgIGNvbnRpbnVlDQogICAgICAgICAgICB9DQogICAgICAgICAgICAkcm93WSA9IC0xDQogICAgICAgICAgICB0cnkgeyAkcm93WSA9IFtDb25zb2xlXTo6Q3Vyc29yVG9wIH0gY2F0Y2gge30NCiAgICAgICAgICAgIFt2b2lkXSRzZWxlY3RhYmxlRW50cmllcy5BZGQoW1BTQ3VzdG9tT2JqZWN0XUB7DQogICAgICAgICAgICAgICAgSXRlbSAgICA9ICRpdGVtDQogICAgICAgICAgICAgICAgQ3Vyc29yWSA9ICRyb3dZDQogICAgICAgICAgICB9KQ0KICAgICAgICAgICAgV3JpdGUtQ3Vyc29yTWVudVJvdyAtSXRlbSAkaXRlbSAtS2V5Q29sV2lkdGggJGtleUNvbFdpZHRoIC1XaWR0aCAkdyAtSXNTZWxlY3RlZCAkZmFsc2UgLVNob3dEZXNjICRzaG93SW5saW5lRGVzYw0KICAgICAgICB9DQoNCiAgICAgICAgIyDnuaroo73lupXpg6jlip/og73ljYDvvIjlpoLov5Tlm54gLyDpm6LplovvvIkNCiAgICAgICAgaWYgKCRudWxsIC1uZSAkRm9vdGVySXRlbXMgLWFuZCAkRm9vdGVySXRlbXMuQ291bnQgLWd0IDApIHsNCiAgICAgICAgICAgIFdyaXRlLUhvc3QgKEdldC1MaW5lRGl2aWRlcikgLUZvcmVncm91bmRDb2xvciBEYXJrQ3lhbg0KICAgICAgICAgICAgZm9yZWFjaCAoJGZJdGVtIGluICRGb290ZXJJdGVtcykgew0KICAgICAgICAgICAgICAgIGlmICgkbnVsbCAtZXEgJGZJdGVtKSB7IGNvbnRpbnVlIH0NCiAgICAgICAgICAgICAgICAkZlJvd1kgPSAtMQ0KICAgICAgICAgICAgICAgIHRyeSB7ICRmUm93WSA9IFtDb25zb2xlXTo6Q3Vyc29yVG9wIH0gY2F0Y2gge30NCiAgICAgICAgICAgICAgICBbdm9pZF0kc2VsZWN0YWJsZUVudHJpZXMuQWRkKFtQU0N1c3RvbU9iamVjdF1Aew0KICAgICAgICAgICAgICAgICAgICBJdGVtICAgID0gJGZJdGVtDQogICAgICAgICAgICAgICAgICAgIEN1cnNvclkgPSAkZlJvd1kNCiAgICAgICAgICAgICAgICB9KQ0KICAgICAgICAgICAgICAgIFdyaXRlLUN1cnNvck1lbnVSb3cgLUl0ZW0gJGZJdGVtIC1LZXlDb2xXaWR0aCAka2V5Q29sV2lkdGggLVdpZHRoICR3IC1Jc1NlbGVjdGVkICRmYWxzZSAtU2hvd0Rlc2MgJHNob3dJbmxpbmVEZXNjDQogICAgICAgICAgICB9DQogICAgICAgIH0NCg0KICAgICAgICAjIOe5quijveWLleaFi+WKn+iDveiqquaYjuWIlw0KICAgICAgICBXcml0ZS1Ib3N0IChHZXQtTGluZURpdmlkZXIpIC1Gb3JlZ3JvdW5kQ29sb3IgRGFya0N5YW4NCiAgICAgICAgJGRlc2NCYXJZID0gLTENCiAgICAgICAgdHJ5IHsgJGRlc2NCYXJZID0gW0NvbnNvbGVdOjpDdXJzb3JUb3AgfSBjYXRjaCB7fQ0KICAgICAgICBXcml0ZS1Ib3N0ICIiDQogICAgICAgIFdyaXRlLUhvc3QgKEdldC1MaW5lRGl2aWRlcikgLUZvcmVncm91bmRDb2xvciBEYXJrQ3lhbg0KICAgICAgICAkbW9kZUxhYmVsID0gaWYgKCRzaG93SW5saW5lRGVzYykgeyAi6Zqx6JeP5YiX6KGo6Kqq5piOIiB9IGVsc2UgeyAi6aGv56S65YWo6YOo6Kqq5piOIiB9DQogICAgICAgIFdyaXRlLUhvc3QgIiDmk43kvZzmj5DnpLrvvJrihpHihpMg56e75YuV5ri45qiZICDilIIgIEVudGVyIOeiuuiqjSAg4pSCICBIICRtb2RlTGFiZWwgIOKUgiAgRXNjIC8gMCDov5Tlm54iIC1Gb3JlZ3JvdW5kQ29sb3IgRGFya0dyYXkNCiAgICAgICAgV3JpdGUtSG9zdCAoR2V0LUxpbmVEaXZpZGVyKSAtRm9yZWdyb3VuZENvbG9yIERhcmtDeWFuDQogICAgICAgICRib3R0b21ZID0gLTENCiAgICAgICAgdHJ5IHsgJGJvdHRvbVkgPSBbQ29uc29sZV06OkN1cnNvclRvcCB9IGNhdGNoIHt9DQoNCiAgICAgICAgaWYgKCRzZWxlY3RhYmxlRW50cmllcy5Db3VudCAtZXEgMCkgeyByZXR1cm4gfQ0KICAgICAgICBpZiAoJHNlbGVjdGVkSW5kZXggLWdlICRzZWxlY3RhYmxlRW50cmllcy5Db3VudCkgew0KICAgICAgICAgICAgJHNlbGVjdGVkSW5kZXggPSAkc2VsZWN0YWJsZUVudHJpZXMuQ291bnQgLSAxDQogICAgICAgIH0NCg0KICAgICAgICAjIOWxgOmDqOabtOaWsOW6lemDqOiqquaYjuWIl+eahOmWieWMhQ0KICAgICAgICAkdXBkYXRlRGVzY0JhciA9IHsNCiAgICAgICAgICAgIHBhcmFtKFtoYXNodGFibGVdJFRhcmdldEl0ZW0pDQogICAgICAgICAgICBpZiAoJGRlc2NCYXJZIC1nZSAwKSB7DQogICAgICAgICAgICAgICAgdHJ5IHsgW0NvbnNvbGVdOjpTZXRDdXJzb3JQb3NpdGlvbigwLCAkZGVzY0JhclkpIH0gY2F0Y2gge30NCiAgICAgICAgICAgICAgICAkZGVzY1R4dCA9IGlmICgkVGFyZ2V0SXRlbS5EZXNjKSB7ICRUYXJnZXRJdGVtLkRlc2MgfSBlbHNlIHsgJFRhcmdldEl0ZW0uTGFiZWwgfQ0KICAgICAgICAgICAgICAgICRsaW5lT3V0ID0gRm9ybWF0LVBhZFJpZ2h0IC1UZXh0ICIg6Kqq5piO77yaJGRlc2NUeHQiIC1XaWR0aCAkdw0KICAgICAgICAgICAgICAgIFdyaXRlLUhvc3QgJGxpbmVPdXQgLU5vTmV3bGluZSAtRm9yZWdyb3VuZENvbG9yIEN5YW4NCiAgICAgICAgICAgIH0NCiAgICAgICAgfQ0KDQogICAgICAgICMg6auY5Lqu5Yid5aeL6YG45Y+W5YiX5Lim5pu05paw5bqV6YOo6Kqq5piODQogICAgICAgICRpbml0RW50cnkgPSAkc2VsZWN0YWJsZUVudHJpZXNbJHNlbGVjdGVkSW5kZXhdDQogICAgICAgIFdyaXRlLUN1cnNvck1lbnVSb3cgLUl0ZW0gJGluaXRFbnRyeS5JdGVtIC1LZXlDb2xXaWR0aCAka2V5Q29sV2lkdGggLVdpZHRoICR3IC1Jc1NlbGVjdGVkICR0cnVlIC1DdXJzb3JZICRpbml0RW50cnkuQ3Vyc29yWSAtU2hvd0Rlc2MgJHNob3dJbmxpbmVEZXNjDQogICAgICAgICYgJHVwZGF0ZURlc2NCYXIgJGluaXRFbnRyeS5JdGVtDQoNCiAgICAgICAgJGRpZ2l0QnVmZmVyID0gIiINCg0KICAgICAgICAkd2FzSW1lT3BlbiA9IFtXaW5Ub29sSW1lSGVscGVyXTo6U2V0RW5nbGlzaE1vZGUoKQ0KICAgICAgICB0cnkgeyBbQ29uc29sZV06OkN1cnNvclZpc2libGUgPSAkZmFsc2UgfSBjYXRjaCB7fQ0KICAgICAgICB0cnkgew0KICAgICAgICAgICAgd2hpbGUgKCR0cnVlKSB7DQogICAgICAgICAgICAgICAgJGtleUluZm8gICA9IFtDb25zb2xlXTo6UmVhZEtleSgkdHJ1ZSkNCiAgICAgICAgICAgICAgICAkdktleSAgICAgID0gJGtleUluZm8uS2V5DQogICAgICAgICAgICAgICAgJGNoYXJVcHBlciA9IChbc3RyaW5nXSRrZXlJbmZvLktleUNoYXIpLlRvVXBwZXIoKQ0KDQogICAgICAgICAgICAgICAgIyAwLiBIIOmNteWIh+aPm+aYr+WQpuWcqOWIl+ihqOWPs+WBtOWxlemWi+aJgOacieiqquaYjuaWh+Wtlw0KICAgICAgICAgICAgICAgIGlmICgkdktleSAtZXEgW0NvbnNvbGVLZXldOjpIKSB7DQogICAgICAgICAgICAgICAgICAgICRoYXNIb3RrZXlIID0gJHNlbGVjdGFibGVFbnRyaWVzIHwgV2hlcmUtT2JqZWN0IHsgJF8uSXRlbS5LZXkgLWFuZCAkXy5JdGVtLktleS5Ub1VwcGVyKCkgLWVxICJIIiB9DQogICAgICAgICAgICAgICAgICAgIGlmICgkbnVsbCAtZXEgJGhhc0hvdGtleUgpIHsNCiAgICAgICAgICAgICAgICAgICAgICAgICRzaG93SW5saW5lRGVzYyA9IC1ub3QgJHNob3dJbmxpbmVEZXNjDQogICAgICAgICAgICAgICAgICAgICAgICBicmVhaw0KICAgICAgICAgICAgICAgICAgICB9DQogICAgICAgICAgICAgICAgfQ0KDQogICAgICAgICAgICAgICAgIyAxLiDkuIrkuIvmlrnlkJHpjbXnp7vli5XmuLjmqJkNCiAgICAgICAgICAgICAgICBpZiAoJHZLZXkgLWVxIFtDb25zb2xlS2V5XTo6VXBBcnJvdykgew0KICAgICAgICAgICAgICAgICAgICAkZGlnaXRCdWZmZXIgPSAiIg0KICAgICAgICAgICAgICAgICAgICAkcHJldklkeCA9ICRzZWxlY3RlZEluZGV4DQogICAgICAgICAgICAgICAgICAgICRzZWxlY3RlZEluZGV4ID0gaWYgKCRzZWxlY3RlZEluZGV4IC1ndCAwKSB7ICRzZWxlY3RlZEluZGV4IC0gMSB9IGVsc2UgeyAkc2VsZWN0YWJsZUVudHJpZXMuQ291bnQgLSAxIH0NCiAgICAgICAgICAgICAgICAgICAgaWYgKCRwcmV2SWR4IC1uZSAkc2VsZWN0ZWRJbmRleCkgew0KICAgICAgICAgICAgICAgICAgICAgICAgJG9sZEUgPSAkc2VsZWN0YWJsZUVudHJpZXNbJHByZXZJZHhdDQogICAgICAgICAgICAgICAgICAgICAgICAkbmV3RSA9ICRzZWxlY3RhYmxlRW50cmllc1skc2VsZWN0ZWRJbmRleF0NCiAgICAgICAgICAgICAgICAgICAgICAgIFdyaXRlLUN1cnNvck1lbnVSb3cgLUl0ZW0gJG9sZEUuSXRlbSAtS2V5Q29sV2lkdGggJGtleUNvbFdpZHRoIC1XaWR0aCAkdyAtSXNTZWxlY3RlZCAkZmFsc2UgLUN1cnNvclkgJG9sZEUuQ3Vyc29yWSAtU2hvd0Rlc2MgJHNob3dJbmxpbmVEZXNjDQogICAgICAgICAgICAgICAgICAgICAgICBXcml0ZS1DdXJzb3JNZW51Um93IC1JdGVtICRuZXdFLkl0ZW0gLUtleUNvbFdpZHRoICRrZXlDb2xXaWR0aCAtV2lkdGggJHcgLUlzU2VsZWN0ZWQgJHRydWUgLUN1cnNvclkgJG5ld0UuQ3Vyc29yWSAtU2hvd0Rlc2MgJHNob3dJbmxpbmVEZXNjDQogICAgICAgICAgICAgICAgICAgICAgICAmICR1cGRhdGVEZXNjQmFyICRuZXdFLkl0ZW0NCiAgICAgICAgICAgICAgICAgICAgfQ0KICAgICAgICAgICAgICAgICAgICBjb250aW51ZQ0KICAgICAgICAgICAgICAgIH0NCiAgICAgICAgICAgICAgICBpZiAoJHZLZXkgLWVxIFtDb25zb2xlS2V5XTo6RG93bkFycm93KSB7DQogICAgICAgICAgICAgICAgICAgICRkaWdpdEJ1ZmZlciA9ICIiDQogICAgICAgICAgICAgICAgICAgICRwcmV2SWR4ID0gJHNlbGVjdGVkSW5kZXgNCiAgICAgICAgICAgICAgICAgICAgJHNlbGVjdGVkSW5kZXggPSBpZiAoJHNlbGVjdGVkSW5kZXggLWx0ICgkc2VsZWN0YWJsZUVudHJpZXMuQ291bnQgLSAxKSkgeyAkc2VsZWN0ZWRJbmRleCArIDEgfSBlbHNlIHsgMCB9DQogICAgICAgICAgICAgICAgICAgIGlmICgkcHJldklkeCAtbmUgJHNlbGVjdGVkSW5kZXgpIHsNCiAgICAgICAgICAgICAgICAgICAgICAgICRvbGRFID0gJHNlbGVjdGFibGVFbnRyaWVzWyRwcmV2SWR4XQ0KICAgICAgICAgICAgICAgICAgICAgICAgJG5ld0UgPSAkc2VsZWN0YWJsZUVudHJpZXNbJHNlbGVjdGVkSW5kZXhdDQogICAgICAgICAgICAgICAgICAgICAgICBXcml0ZS1DdXJzb3JNZW51Um93IC1JdGVtICRvbGRFLkl0ZW0gLUtleUNvbFdpZHRoICRrZXlDb2xXaWR0aCAtV2lkdGggJHcgLUlzU2VsZWN0ZWQgJGZhbHNlIC1DdXJzb3JZICRvbGRFLkN1cnNvclkgLVNob3dEZXNjICRzaG93SW5saW5lRGVzYw0KICAgICAgICAgICAgICAgICAgICAgICAgV3JpdGUtQ3Vyc29yTWVudVJvdyAtSXRlbSAkbmV3RS5JdGVtIC1LZXlDb2xXaWR0aCAka2V5Q29sV2lkdGggLVdpZHRoICR3IC1Jc1NlbGVjdGVkICR0cnVlIC1DdXJzb3JZICRuZXdFLkN1cnNvclkgLVNob3dEZXNjICRzaG93SW5saW5lRGVzYw0KICAgICAgICAgICAgICAgICAgICAgICAgJiAkdXBkYXRlRGVzY0JhciAkbmV3RS5JdGVtDQogICAgICAgICAgICAgICAgICAgIH0NCiAgICAgICAgICAgICAgICAgICAgY29udGludWUNCiAgICAgICAgICAgICAgICB9DQoNCiAgICAgICAgICAgICAgICAjIOWwh+a4uOaomeatuOS9jeS4puaBouW+qemhr+ekuuW+jOWGjeWft+ihjOWLleS9nOaIlumAgOWHug0KICAgICAgICAgICAgICAgICRyZXN0b3JlQ3Vyc29yID0gew0KICAgICAgICAgICAgICAgICAgICBpZiAoJGJvdHRvbVkgLWdlIDApIHsgdHJ5IHsgW0NvbnNvbGVdOjpTZXRDdXJzb3JQb3NpdGlvbigwLCAkYm90dG9tWSkgfSBjYXRjaCB7fSB9DQogICAgICAgICAgICAgICAgICAgIHRyeSB7IFtDb25zb2xlXTo6Q3Vyc29yVmlzaWJsZSA9ICR0cnVlIH0gY2F0Y2gge30NCiAgICAgICAgICAgICAgICB9DQoNCiAgICAgICAgICAgICAgICAjIDIuIEVzYyDov5Tlm54NCiAgICAgICAgICAgICAgICBpZiAoJHZLZXkgLWVxIFtDb25zb2xlS2V5XTo6RXNjYXBlKSB7DQogICAgICAgICAgICAgICAgICAgICYgJHJlc3RvcmVDdXJzb3INCiAgICAgICAgICAgICAgICAgICAgcmV0dXJuDQogICAgICAgICAgICAgICAgfQ0KDQogICAgICAgICAgICAgICAgIyAzLiBFbnRlciDln7fooYznm67liY3muLjmqJnmiYDlnKjpoIXnm64NCiAgICAgICAgICAgICAgICBpZiAoJHZLZXkgLWVxIFtDb25zb2xlS2V5XTo6RW50ZXIpIHsNCiAgICAgICAgICAgICAgICAgICAgJiAkcmVzdG9yZUN1cnNvcg0KICAgICAgICAgICAgICAgICAgICAkdGFyZ2V0SXRlbSA9ICRzZWxlY3RhYmxlRW50cmllc1skc2VsZWN0ZWRJbmRleF0uSXRlbQ0KICAgICAgICAgICAgICAgICAgICBpZiAoJHRhcmdldEl0ZW0uQWN0aW9uKSB7DQogICAgICAgICAgICAgICAgICAgICAgICB0cnkgew0KICAgICAgICAgICAgICAgICAgICAgICAgICAgICRyZXMgPSAmICR0YXJnZXRJdGVtLkFjdGlvbg0KICAgICAgICAgICAgICAgICAgICAgICAgICAgIGlmICgkcmVzIC1lcSAiUkVUVVJOIikgeyByZXR1cm4gfQ0KICAgICAgICAgICAgICAgICAgICAgICAgICAgIGlmICgkcmVzIC1lcSAiRVhJVCIpICAgeyBleGl0IDAgfQ0KICAgICAgICAgICAgICAgICAgICAgICAgICAgIGlmICgtbm90ICR0YXJnZXRJdGVtLk5vUGF1c2UpIHsNCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgV2FpdC1Vc2VyUGF1c2UNCiAgICAgICAgICAgICAgICAgICAgICAgICAgICB9DQogICAgICAgICAgICAgICAgICAgICAgICB9IGNhdGNoIHsNCiAgICAgICAgICAgICAgICAgICAgICAgICAgICBXcml0ZS1Ib3N0ICIiDQogICAgICAgICAgICAgICAgICAgICAgICAgICAgV3JpdGUtU3RhdHVzIC1MZXZlbCAiRVJSIiAtTWVzc2FnZSAkXy5FeGNlcHRpb24uTWVzc2FnZQ0KICAgICAgICAgICAgICAgICAgICAgICAgICAgIFdhaXQtVXNlclBhdXNlDQogICAgICAgICAgICAgICAgICAgICAgICB9DQogICAgICAgICAgICAgICAgICAgIH0NCiAgICAgICAgICAgICAgICAgICAgYnJlYWsNCiAgICAgICAgICAgICAgICB9DQoNCiAgICAgICAgICAgICAgICAjIDQuIOiHquioguaMiemNteaUlOaIquWZqO+8iOS+i+WmguS4u+mBuOWWrueahCBSIOWIh+aPm+WNs+aZguS/neitt++8iQ0KICAgICAgICAgICAgICAgIGlmICgkbnVsbCAtbmUgJEN1c3RvbUtleUhhbmRsZXIpIHsNCiAgICAgICAgICAgICAgICAgICAgJiAkcmVzdG9yZUN1cnNvcg0KICAgICAgICAgICAgICAgICAgICAkY3VzdG9tUmVzID0gJiAkQ3VzdG9tS2V5SGFuZGxlciAka2V5SW5mbw0KICAgICAgICAgICAgICAgICAgICBpZiAoJGN1c3RvbVJlcyAtZXEgIlJFVFVSTiIpICB7IHJldHVybiB9DQogICAgICAgICAgICAgICAgICAgIGlmICgkY3VzdG9tUmVzIC1lcSAiRVhJVCIpICAgIHsgZXhpdCAwIH0NCiAgICAgICAgICAgICAgICAgICAgaWYgKCRjdXN0b21SZXMgLWVxICJSRUZSRVNIIikgeyBicmVhayB9DQogICAgICAgICAgICAgICAgICAgIHRyeSB7IFtDb25zb2xlXTo6Q3Vyc29yVmlzaWJsZSA9ICRmYWxzZSB9IGNhdGNoIHt9DQogICAgICAgICAgICAgICAgfQ0KDQogICAgICAgICAgICAgICAgIyA1LiDlv6vmjbfpjbXnm7TpgZTvvIjmlK/mj7Tllq7pjbXlpoIgMSwgMCwgUiDku6Xlj4rpm5nkvY3mlbjpgKPmjInlpoIgOTnvvIkNCiAgICAgICAgICAgICAgICBpZiAoLW5vdCBbc3RyaW5nXTo6SXNOdWxsT3JXaGl0ZVNwYWNlKCRjaGFyVXBwZXIpKSB7DQogICAgICAgICAgICAgICAgICAgICRub3cgPSBHZXQtRGF0ZQ0KICAgICAgICAgICAgICAgICAgICBpZiAoJGNoYXJVcHBlciAtbWF0Y2ggJ15cZCQnKSB7DQogICAgICAgICAgICAgICAgICAgICAgICBpZiAoKCRub3cgLSAkbGFzdERpZ2l0VGltZSkuVG90YWxNaWxsaXNlY29uZHMgLWd0IDcwMCkgew0KICAgICAgICAgICAgICAgICAgICAgICAgICAgICRkaWdpdEJ1ZmZlciA9ICRjaGFyVXBwZXINCiAgICAgICAgICAgICAgICAgICAgICAgIH0gZWxzZSB7DQogICAgICAgICAgICAgICAgICAgICAgICAgICAgJGRpZ2l0QnVmZmVyICs9ICRjaGFyVXBwZXINCiAgICAgICAgICAgICAgICAgICAgICAgIH0NCiAgICAgICAgICAgICAgICAgICAgICAgICRsYXN0RGlnaXRUaW1lID0gJG5vdw0KICAgICAgICAgICAgICAgICAgICB9IGVsc2Ugew0KICAgICAgICAgICAgICAgICAgICAgICAgJGRpZ2l0QnVmZmVyID0gJGNoYXJVcHBlcg0KICAgICAgICAgICAgICAgICAgICB9DQoNCiAgICAgICAgICAgICAgICAgICAgIyDlhKrlhYjmr5TlsI3lrozmlbTnt6nooZ3ljYDvvIjkvovlpoIgIjk5Iu+8iQ0KICAgICAgICAgICAgICAgICAgICAkbWF0Y2hlZEVudHJ5ID0gJHNlbGVjdGFibGVFbnRyaWVzIHwgV2hlcmUtT2JqZWN0IHsNCiAgICAgICAgICAgICAgICAgICAgICAgICRfLkl0ZW0uS2V5IC1hbmQgKChbc3RyaW5nXSRfLkl0ZW0uS2V5KS5Ub1VwcGVyKCkgLWVxICRkaWdpdEJ1ZmZlcikNCiAgICAgICAgICAgICAgICAgICAgfSB8IFNlbGVjdC1PYmplY3QgLUZpcnN0IDENCg0KICAgICAgICAgICAgICAgICAgICAjIOiLpeeEoembmeS9jeaVuOWMuemFjeS4lOe3qeihneWNgOeCuuaVuOWtl++8jOWJh+aqouafpeaYr+WQpuWtmOWcqOS7peipsuaVuOWtl+mWi+mgreeahOWkmuS9jeaVuOeGsemNte+8iOWmgiA5IC0+IOetieW+heesrOS6jOWAiyA577yJDQogICAgICAgICAgICAgICAgICAgIGlmICgkbnVsbCAtZXEgJG1hdGNoZWRFbnRyeSAtYW5kICRkaWdpdEJ1ZmZlci5MZW5ndGggLWVxIDEgLWFuZCAkZGlnaXRCdWZmZXIgLW1hdGNoICdeXGQkJykgew0KICAgICAgICAgICAgICAgICAgICAgICAgJGhhc011bHRpUHJlZml4ID0gJHNlbGVjdGFibGVFbnRyaWVzIHwgV2hlcmUtT2JqZWN0IHsNCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAkXy5JdGVtLktleSAtYW5kICRfLkl0ZW0uS2V5Lkxlbmd0aCAtZ3QgMSAtYW5kICRfLkl0ZW0uS2V5LlN0YXJ0c1dpdGgoJGRpZ2l0QnVmZmVyKQ0KICAgICAgICAgICAgICAgICAgICAgICAgfSB8IFNlbGVjdC1PYmplY3QgLUZpcnN0IDENCg0KICAgICAgICAgICAgICAgICAgICAgICAgaWYgKCRudWxsIC1uZSAkaGFzTXVsdGlQcmVmaXgpIHsNCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAjIOWQjOaZguWFiOWwh+a4uOaomeenu+iHs+WWrueivOWMuemFjemghe+8iOiLpeacie+8ieS4puefreaaq+etieW+heesrOS6jOmNtQ0KICAgICAgICAgICAgICAgICAgICAgICAgICAgICRzaW5nbGVNYXRjaCA9ICRzZWxlY3RhYmxlRW50cmllcyB8IFdoZXJlLU9iamVjdCB7DQogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICRfLkl0ZW0uS2V5IC1hbmQgKChbc3RyaW5nXSRfLkl0ZW0uS2V5KS5Ub1VwcGVyKCkgLWVxICRkaWdpdEJ1ZmZlcikNCiAgICAgICAgICAgICAgICAgICAgICAgICAgICB9IHwgU2VsZWN0LU9iamVjdCAtRmlyc3QgMQ0KICAgICAgICAgICAgICAgICAgICAgICAgICAgIGlmICgkbnVsbCAtZXEgJHNpbmdsZU1hdGNoKSB7DQogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICMg562J5b6FIDQ1MG1zIOeci+S9v+eUqOiAheaYr+WQpuaOpeiRl+aMieesrOS6jOeivO+8iOS+i+WmgiA5IC0+IDnvvIkNCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgJHdhaXRFbmQgPSAoR2V0LURhdGUpLkFkZE1pbGxpc2Vjb25kcyg0NTApDQogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIHdoaWxlICgoR2V0LURhdGUpIC1sdCAkd2FpdEVuZCkgew0KICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgaWYgKFtDb25zb2xlXTo6S2V5QXZhaWxhYmxlKSB7IGJyZWFrIH0NCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIFN0YXJ0LVNsZWVwIC1NaWxsaXNlY29uZHMgMjUNCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgfQ0KICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBpZiAoW0NvbnNvbGVdOjpLZXlBdmFpbGFibGUpIHsgY29udGludWUgfQ0KICAgICAgICAgICAgICAgICAgICAgICAgICAgIH0NCiAgICAgICAgICAgICAgICAgICAgICAgIH0NCiAgICAgICAgICAgICAgICAgICAgfQ0KDQogICAgICAgICAgICAgICAgICAgIGlmICgkbnVsbCAtbmUgJG1hdGNoZWRFbnRyeSkgew0KICAgICAgICAgICAgICAgICAgICAgICAgJGRpZ2l0QnVmZmVyID0gIiINCiAgICAgICAgICAgICAgICAgICAgICAgICYgJHJlc3RvcmVDdXJzb3INCiAgICAgICAgICAgICAgICAgICAgICAgICR0YXJnZXRJdGVtID0gJG1hdGNoZWRFbnRyeS5JdGVtDQogICAgICAgICAgICAgICAgICAgICAgICBpZiAoJHRhcmdldEl0ZW0uQWN0aW9uKSB7DQogICAgICAgICAgICAgICAgICAgICAgICAgICAgdHJ5IHsNCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgJHJlcyA9ICYgJHRhcmdldEl0ZW0uQWN0aW9uDQogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIGlmICgkcmVzIC1lcSAiUkVUVVJOIikgeyByZXR1cm4gfQ0KICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBpZiAoJHJlcyAtZXEgIkVYSVQiKSAgIHsgZXhpdCAwIH0NCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgaWYgKC1ub3QgJHRhcmdldEl0ZW0uTm9QYXVzZSkgew0KICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgV2FpdC1Vc2VyUGF1c2UNCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgfQ0KICAgICAgICAgICAgICAgICAgICAgICAgICAgIH0gY2F0Y2ggew0KICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBXcml0ZS1Ib3N0ICIiDQogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIFdyaXRlLVN0YXR1cyAtTGV2ZWwgIkVSUiIgLU1lc3NhZ2UgJF8uRXhjZXB0aW9uLk1lc3NhZ2UNCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgV2FpdC1Vc2VyUGF1c2UNCiAgICAgICAgICAgICAgICAgICAgICAgICAgICB9DQogICAgICAgICAgICAgICAgICAgICAgICB9DQogICAgICAgICAgICAgICAgICAgICAgICBicmVhaw0KICAgICAgICAgICAgICAgICAgICB9DQogICAgICAgICAgICAgICAgfQ0KICAgICAgICAgICAgfQ0KICAgICAgICB9DQogICAgICAgIGZpbmFsbHkgew0KICAgICAgICAgICAgW1dpblRvb2xJbWVIZWxwZXJdOjpSZXN0b3JlSW1lTW9kZSgkd2FzSW1lT3BlbikNCiAgICAgICAgICAgIHRyeSB7IFtDb25zb2xlXTo6Q3Vyc29yVmlzaWJsZSA9ICR0cnVlIH0gY2F0Y2gge30NCiAgICAgICAgfQ0KICAgIH0NCn0NCg0KIyA9PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT0NCiMgMy4g6ZuZ5Y2A5aSa6YG45YiG6aCB5byV5pOOIChJbnZva2UtTXVsdGlTZWxlY3RNZW51KQ0KIyAgICDmlK/mj7TmqKHlvI/vvJoNCiMgICAgICAtIERvdWJsZUNvbHVtbiAgICAgICA6IOmbmeashOe2suagvO+8iOavj+mggSAyNCDnrYbvvIzlt6blj7PmrIQgMTIg5YiX77yJDQojICAgICAgLSBTaW5nbGVDb2x1bW5EZXRhaWwgOiDllq7mrITpm5nooYzmmI7ntLDvvIjmr4/poIEgNiDnrYbvvIzkuLvliJcgKyDoqqrmmI7liJfvvIkNCiMgICAg5pON5L2c6YKP6Lyv77yaDQojICAgICAgLSDkuIrljYrpg6jmuIXllq7ljYDvvJrihpHihpPihpDihpIg56e75YuV5ri45qiZ44CBU3BhY2UgLyBFbnRlciDliIfmj5vli77pgbjni4DmhYsgKFsgICBdIC8gWyDil4sgXSkNCiMgICAgICAtIOS4i+WNiumDqOWLleS9nOWNgO+8muW+nua4heWWruWNgOW+gOS4i+enu+WLleaIluaMiSBUYWIg5b+r6Lez6YCy5YWl5bqV6YOo5oyJ6YiV5YiX77yM5oyJIEVudGVyIOWft+ihjA0KIyAgICAgIC0g57+76aCB6IiH54ax6Y2177yaUGFnZVVwIC8gUGFnZURvd24g57+76aCB77yI6Leo6aCB5L+d55WZ5Yu+6YG477yJ44CB5Zau6Y2154ax6Y2155u06YGU44CBRXNjIOi/lOWbng0KIyA9PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT0NCmZ1bmN0aW9uIEZvcm1hdC1TZWxlY3RlZEluZGV4U3VtbWFyeSB7DQogICAgcGFyYW0oW1N5c3RlbS5Db2xsZWN0aW9ucy5HZW5lcmljLkhhc2hTZXRbaW50XV0kU2VsZWN0ZWRTZXQpDQogICAgaWYgKCRudWxsIC1lcSAkU2VsZWN0ZWRTZXQgLW9yICRTZWxlY3RlZFNldC5Db3VudCAtZXEgMCkgew0KICAgICAgICByZXR1cm4gIu+8iOWwmuacquWLvumBuOS7u+S9lemgheebru+8iSINCiAgICB9DQogICAgJHNvcnRlZCA9IEAoJFNlbGVjdGVkU2V0IHwgU29ydC1PYmplY3QpDQogICAgJHRleHQgICA9ICRzb3J0ZWQgLWpvaW4gIiwgIg0KICAgIHJldHVybiBMaW1pdC1TdHJpbmdEaXNwbGF5V2lkdGggLVRleHQgJHRleHQgLU1heFdpZHRoIDYyDQp9DQoNCmZ1bmN0aW9uIFdyaXRlLU11bHRpU2VsZWN0RG91YmxlQ2VsbCB7DQogICAgcGFyYW0oDQogICAgICAgIFtoYXNodGFibGVdJENlbGxEYXRhLA0KICAgICAgICBbaW50XSRDb2xXaWR0aCwNCiAgICAgICAgW2Jvb2xdJElzU2VsZWN0ZWQsDQogICAgICAgIFtib29sXSRJc0NoZWNrZWQNCiAgICApDQogICAgJHBvaW50ZXIgPSBpZiAoJElzU2VsZWN0ZWQpIHsgIuKWtiAiIH0gZWxzZSB7ICIgICIgfQ0KICAgICRjaGtCb3ggID0gaWYgKCRJc0NoZWNrZWQpICB7ICJb4peLXSIgfSBlbHNlIHsgIlskKFtjaGFyXTB4MzAwMCldIiB9DQogICAgJG51bVN0ciAgPSAiW3swLDJ9XSIgLWYgJENlbGxEYXRhLk51bWJlcg0KICAgICRjYXRTdHIgID0gaWYgKCRDZWxsRGF0YS5DYXQpIHsgIlskKCRDZWxsRGF0YS5DYXQpXSAiIH0gZWxzZSB7ICIiIH0NCiAgICAkdGFnU3RyICA9IGlmICgkQ2VsbERhdGEuVGFnKSB7IFtzdHJpbmddJENlbGxEYXRhLlRhZyB9IGVsc2UgeyAiIiB9DQoNCiAgICAkcHJlZml4VyA9IDIgKyA0ICsgMSArIDQgKyAxICMgIuKWtiAiICgyKSArICJb4peLXSIgKDQpICsgIiAiICgxKSArICJbIDFdIiAoNCkgKyAiICIgKDEpID0gMTINCiAgICAkdGFnVyAgICA9IGlmICgkdGFnU3RyKSB7IChHZXQtVmlzdWFsV2lkdGggLVRleHQgJHRhZ1N0cikgKyAxIH0gZWxzZSB7IDAgfQ0KICAgICRuYW1lTWF4ID0gW01hdGhdOjpNYXgoNiwgJENvbFdpZHRoIC0gJHByZWZpeFcgLSAkdGFnVykNCiAgICAkbmFtZVN0ciA9IEZvcm1hdC1QYWRSaWdodCAtVGV4dCAiJGNhdFN0ciQoJENlbGxEYXRhLk5hbWUpIiAtV2lkdGggJG5hbWVNYXgNCg0KICAgIGlmICgkSXNTZWxlY3RlZCkgew0KICAgICAgICAkYmcgPSAiRGFya0N5YW4iDQogICAgICAgIFdyaXRlLUhvc3QgJHBvaW50ZXIgLU5vTmV3bGluZSAtRm9yZWdyb3VuZENvbG9yIFllbGxvdyAtQmFja2dyb3VuZENvbG9yICRiZw0KICAgICAgICBXcml0ZS1Ib3N0ICRjaGtCb3ggLU5vTmV3bGluZSAtRm9yZWdyb3VuZENvbG9yICQoaWYgKCRJc0NoZWNrZWQpIHsgIkdyZWVuIiB9IGVsc2UgeyAiR3JheSIgfSkgLUJhY2tncm91bmRDb2xvciAkYmcNCiAgICAgICAgV3JpdGUtSG9zdCAiICRudW1TdHIgIiAtTm9OZXdsaW5lIC1Gb3JlZ3JvdW5kQ29sb3IgWWVsbG93IC1CYWNrZ3JvdW5kQ29sb3IgJGJnDQogICAgICAgIFdyaXRlLUhvc3QgJG5hbWVTdHIgLU5vTmV3bGluZSAtRm9yZWdyb3VuZENvbG9yIFdoaXRlIC1CYWNrZ3JvdW5kQ29sb3IgJGJnDQogICAgICAgIGlmICgkdGFnU3RyKSB7DQogICAgICAgICAgICAkdGFnRmcgPSBpZiAoJENlbGxEYXRhLlRhZ0NvbG9yKSB7ICRDZWxsRGF0YS5UYWdDb2xvciB9IGVsc2UgeyAiR3JlZW4iIH0NCiAgICAgICAgICAgIFdyaXRlLUhvc3QgIiAkdGFnU3RyIiAtTm9OZXdsaW5lIC1Gb3JlZ3JvdW5kQ29sb3IgJHRhZ0ZnIC1CYWNrZ3JvdW5kQ29sb3IgJGJnDQogICAgICAgIH0NCiAgICB9IGVsc2Ugew0KICAgICAgICBXcml0ZS1Ib3N0ICRwb2ludGVyIC1Ob05ld2xpbmUNCiAgICAgICAgV3JpdGUtSG9zdCAkY2hrQm94IC1Ob05ld2xpbmUgLUZvcmVncm91bmRDb2xvciAkKGlmICgkSXNDaGVja2VkKSB7ICJHcmVlbiIgfSBlbHNlIHsgIkRhcmtHcmF5IiB9KQ0KICAgICAgICBXcml0ZS1Ib3N0ICIgJG51bVN0ciAiIC1Ob05ld2xpbmUgLUZvcmVncm91bmRDb2xvciBDeWFuDQogICAgICAgIFdyaXRlLUhvc3QgJG5hbWVTdHIgLU5vTmV3bGluZSAtRm9yZWdyb3VuZENvbG9yIFdoaXRlDQogICAgICAgIGlmICgkdGFnU3RyKSB7DQogICAgICAgICAgICAkdGFnRmcgPSBpZiAoJENlbGxEYXRhLlRhZ0NvbG9yKSB7ICRDZWxsRGF0YS5UYWdDb2xvciB9IGVsc2UgeyAiR3JlZW4iIH0NCiAgICAgICAgICAgIFdyaXRlLUhvc3QgIiAkdGFnU3RyIiAtTm9OZXdsaW5lIC1Gb3JlZ3JvdW5kQ29sb3IgJHRhZ0ZnDQogICAgICAgIH0NCiAgICB9DQp9DQoNCmZ1bmN0aW9uIFdyaXRlLU11bHRpU2VsZWN0RG91YmxlUm93IHsNCiAgICBwYXJhbSgNCiAgICAgICAgW2ludF0kUm93SW5kZXgsDQogICAgICAgIFthcnJheV0kUm93UGFpcnMsDQogICAgICAgIFtpbnRdJENvbFdpZHRoLA0KICAgICAgICBbaW50XSRDdXJzb3Jab25lLA0KICAgICAgICBbaW50XSRDdXJzb3JJdGVtUG9zLA0KICAgICAgICBbU3lzdGVtLkNvbGxlY3Rpb25zLkdlbmVyaWMuSGFzaFNldFtpbnRdXSRTZWxlY3RlZFNldA0KICAgICkNCiAgICAkcGFpciA9ICRSb3dQYWlyc1skUm93SW5kZXhdDQogICAgaWYgKCRwYWlyLkN1cnNvclkgLWdlIDApIHsNCiAgICAgICAgdHJ5IHsgW0NvbnNvbGVdOjpTZXRDdXJzb3JQb3NpdGlvbigwLCAkcGFpci5DdXJzb3JZKSB9IGNhdGNoIHt9DQogICAgfQ0KDQogICAgJGxlZnRDZWxsICA9ICRwYWlyLkxlZnQNCiAgICAkbGVmdFNlbCAgID0gKCRDdXJzb3Jab25lIC1lcSAwIC1hbmQgJEN1cnNvckl0ZW1Qb3MgLWVxICRsZWZ0Q2VsbC5QYWdlUG9zKQ0KICAgICRsZWZ0Q2hrICAgPSAkU2VsZWN0ZWRTZXQuQ29udGFpbnMoJGxlZnRDZWxsLk51bWJlcikNCiAgICBXcml0ZS1NdWx0aVNlbGVjdERvdWJsZUNlbGwgLUNlbGxEYXRhICRsZWZ0Q2VsbCAtQ29sV2lkdGggJENvbFdpZHRoIC1Jc1NlbGVjdGVkICRsZWZ0U2VsIC1Jc0NoZWNrZWQgJGxlZnRDaGsNCg0KICAgIGlmICgkbnVsbCAtbmUgJHBhaXIuUmlnaHQpIHsNCiAgICAgICAgV3JpdGUtSG9zdCAiIOKUgiAiIC1Ob05ld2xpbmUgLUZvcmVncm91bmRDb2xvciBEYXJrR3JheQ0KICAgICAgICAkcmlnaHRDZWxsID0gJHBhaXIuUmlnaHQNCiAgICAgICAgJHJpZ2h0U2VsICA9ICgkQ3Vyc29yWm9uZSAtZXEgMCAtYW5kICRDdXJzb3JJdGVtUG9zIC1lcSAkcmlnaHRDZWxsLlBhZ2VQb3MpDQogICAgICAgICRyaWdodENoayAgPSAkU2VsZWN0ZWRTZXQuQ29udGFpbnMoJHJpZ2h0Q2VsbC5OdW1iZXIpDQogICAgICAgIFdyaXRlLU11bHRpU2VsZWN0RG91YmxlQ2VsbCAtQ2VsbERhdGEgJHJpZ2h0Q2VsbCAtQ29sV2lkdGggJENvbFdpZHRoIC1Jc1NlbGVjdGVkICRyaWdodFNlbCAtSXNDaGVja2VkICRyaWdodENoaw0KICAgIH0gZWxzZSB7DQogICAgICAgIFdyaXRlLUhvc3QgKCIgIiAqICgkQ29sV2lkdGggKyAzKSkgLU5vTmV3bGluZQ0KICAgIH0NCiAgICBXcml0ZS1Ib3N0ICIiDQp9DQoNCmZ1bmN0aW9uIFdyaXRlLU11bHRpU2VsZWN0RGV0YWlsUm93IHsNCiAgICBwYXJhbSgNCiAgICAgICAgW2hhc2h0YWJsZV0kRGV0YWlsRW50cnksDQogICAgICAgIFtpbnRdJFdpZHRoLA0KICAgICAgICBbYm9vbF0kSXNTZWxlY3RlZCwNCiAgICAgICAgW2Jvb2xdJElzQ2hlY2tlZCwNCiAgICAgICAgW2Jvb2xdJFNob3dEZXNjID0gJGZhbHNlDQogICAgKQ0KICAgIGlmICgkRGV0YWlsRW50cnkuQ3Vyc29yWSAtZ2UgMCkgew0KICAgICAgICB0cnkgeyBbQ29uc29sZV06OlNldEN1cnNvclBvc2l0aW9uKDAsICREZXRhaWxFbnRyeS5DdXJzb3JZKSB9IGNhdGNoIHt9DQogICAgfQ0KDQogICAgJHBvaW50ZXIgPSBpZiAoJElzU2VsZWN0ZWQpIHsgIuKWtiAiIH0gZWxzZSB7ICIgICIgfQ0KICAgICRjaGtCb3ggID0gaWYgKCRJc0NoZWNrZWQpICB7ICJb4peLXSIgfSBlbHNlIHsgIlskKFtjaGFyXTB4MzAwMCldIiB9DQogICAgJG51bVN0ciAgPSAiW3swLDJ9XSIgLWYgJERldGFpbEVudHJ5Lk51bWJlcg0KDQogICAgJGNvbDFXICAgPSAzMg0KICAgICRjb2wyVyAgID0gMTgNCiAgICAkY29sM1cgICA9IFtNYXRoXTo6TWF4KDE1LCAkV2lkdGggLSAxMiAtICRjb2wxVyAtICRjb2wyVykNCg0KICAgICRuYW1lQ29sID0gRm9ybWF0LVBhZFJpZ2h0IC1UZXh0ICREZXRhaWxFbnRyeS5OYW1lIC1XaWR0aCAkY29sMVcNCiAgICAkYzJUZXh0ICA9IEZvcm1hdC1QYWRSaWdodCAtVGV4dCAoW3N0cmluZ10kRGV0YWlsRW50cnkuQ29sMikgLVdpZHRoICRjb2wyVw0KICAgICRjM1RleHQgID0gRm9ybWF0LVBhZFJpZ2h0IC1UZXh0IChbc3RyaW5nXSREZXRhaWxFbnRyeS5Db2wzKSAtV2lkdGggJGNvbDNXDQoNCiAgICAkYzJDb2xvciA9IGlmICgkRGV0YWlsRW50cnkuQ29sMkNvbG9yKSB7ICREZXRhaWxFbnRyeS5Db2wyQ29sb3IgfSBlbHNlIHsgIkN5YW4iIH0NCiAgICAkYzNDb2xvciA9IGlmICgkRGV0YWlsRW50cnkuQ29sM0NvbG9yKSB7ICREZXRhaWxFbnRyeS5Db2wzQ29sb3IgfSBlbHNlIHsgIkRhcmtHcmF5IiB9DQoNCiAgICBpZiAoJElzU2VsZWN0ZWQpIHsNCiAgICAgICAgJGJnID0gIkRhcmtDeWFuIg0KICAgICAgICBXcml0ZS1Ib3N0ICRwb2ludGVyIC1Ob05ld2xpbmUgLUZvcmVncm91bmRDb2xvciBZZWxsb3cgLUJhY2tncm91bmRDb2xvciAkYmcNCiAgICAgICAgV3JpdGUtSG9zdCAkY2hrQm94IC1Ob05ld2xpbmUgLUZvcmVncm91bmRDb2xvciAkKGlmICgkSXNDaGVja2VkKSB7ICJHcmVlbiIgfSBlbHNlIHsgIkdyYXkiIH0pIC1CYWNrZ3JvdW5kQ29sb3IgJGJnDQogICAgICAgIFdyaXRlLUhvc3QgIiAkbnVtU3RyICIgLU5vTmV3bGluZSAtRm9yZWdyb3VuZENvbG9yIFllbGxvdyAtQmFja2dyb3VuZENvbG9yICRiZw0KICAgICAgICBXcml0ZS1Ib3N0ICRuYW1lQ29sIC1Ob05ld2xpbmUgLUZvcmVncm91bmRDb2xvciBXaGl0ZSAtQmFja2dyb3VuZENvbG9yICRiZw0KICAgICAgICBXcml0ZS1Ib3N0ICRjMlRleHQgLU5vTmV3bGluZSAtRm9yZWdyb3VuZENvbG9yICRjMkNvbG9yIC1CYWNrZ3JvdW5kQ29sb3IgJGJnDQogICAgICAgIFdyaXRlLUhvc3QgJGMzVGV4dCAtRm9yZWdyb3VuZENvbG9yICRjM0NvbG9yIC1CYWNrZ3JvdW5kQ29sb3IgJGJnDQoNCiAgICAgICAgaWYgKCRTaG93RGVzYykgew0KICAgICAgICAgICAgJGRlc2NMaW5lID0gaWYgKCREZXRhaWxFbnRyeS5EZXNjKSB7ICIgICAgICAgIOKUlOKUgCAkKCREZXRhaWxFbnRyeS5EZXNjKSIgfSBlbHNlIHsgIiIgfQ0KICAgICAgICAgICAgV3JpdGUtSG9zdCAoRm9ybWF0LVBhZFJpZ2h0IC1UZXh0ICRkZXNjTGluZSAtV2lkdGggJFdpZHRoKSAtRm9yZWdyb3VuZENvbG9yIEdyYXkgLUJhY2tncm91bmRDb2xvciAkYmcNCiAgICAgICAgfQ0KICAgIH0gZWxzZSB7DQogICAgICAgIFdyaXRlLUhvc3QgJHBvaW50ZXIgLU5vTmV3bGluZQ0KICAgICAgICBXcml0ZS1Ib3N0ICRjaGtCb3ggLU5vTmV3bGluZSAtRm9yZWdyb3VuZENvbG9yICQoaWYgKCRJc0NoZWNrZWQpIHsgIkdyZWVuIiB9IGVsc2UgeyAiRGFya0dyYXkiIH0pDQogICAgICAgIFdyaXRlLUhvc3QgIiAkbnVtU3RyICIgLU5vTmV3bGluZSAtRm9yZWdyb3VuZENvbG9yIEN5YW4NCiAgICAgICAgV3JpdGUtSG9zdCAkbmFtZUNvbCAtTm9OZXdsaW5lIC1Gb3JlZ3JvdW5kQ29sb3IgV2hpdGUNCiAgICAgICAgV3JpdGUtSG9zdCAkYzJUZXh0IC1Ob05ld2xpbmUgLUZvcmVncm91bmRDb2xvciAkYzJDb2xvcg0KICAgICAgICBXcml0ZS1Ib3N0ICRjM1RleHQgLUZvcmVncm91bmRDb2xvciAkYzNDb2xvcg0KDQogICAgICAgIGlmICgkU2hvd0Rlc2MpIHsNCiAgICAgICAgICAgICRkZXNjTGluZSA9IGlmICgkRGV0YWlsRW50cnkuRGVzYykgeyAiICAgICAgICDilJTilIAgJCgkRGV0YWlsRW50cnkuRGVzYykiIH0gZWxzZSB7ICIiIH0NCiAgICAgICAgICAgIFdyaXRlLUhvc3QgKEZvcm1hdC1QYWRSaWdodCAtVGV4dCAkZGVzY0xpbmUgLVdpZHRoICRXaWR0aCkgLUZvcmVncm91bmRDb2xvciBEYXJrR3JheQ0KICAgICAgICB9DQogICAgfQ0KfQ0KDQpmdW5jdGlvbiBXcml0ZS1NdWx0aVNlbGVjdEFjdGlvblJvdyB7DQogICAgcGFyYW0oDQogICAgICAgIFtoYXNodGFibGVdJEFjdGlvbkJ0biwNCiAgICAgICAgW2ludF0kV2lkdGgsDQogICAgICAgIFtib29sXSRJc1NlbGVjdGVkLA0KICAgICAgICBbU3lzdGVtLkNvbGxlY3Rpb25zLkdlbmVyaWMuSGFzaFNldFtpbnRdXSRTZWxlY3RlZFNldA0KICAgICkNCiAgICBpZiAoJEFjdGlvbkJ0bi5DdXJzb3JZIC1nZSAwKSB7DQogICAgICAgIHRyeSB7IFtDb25zb2xlXTo6U2V0Q3Vyc29yUG9zaXRpb24oMCwgJEFjdGlvbkJ0bi5DdXJzb3JZKSB9IGNhdGNoIHt9DQogICAgfQ0KDQogICAgJHBvaW50ZXIgPSBpZiAoJElzU2VsZWN0ZWQpIHsgIiDilrYgIiB9IGVsc2UgeyAiICAgIiB9DQogICAgJGxhYmVsICAgPSBpZiAoJEFjdGlvbkJ0bi5Jc1ByaW1hcnlFeGVjdXRlKSB7DQogICAgICAgICRwcmVmaXggPSBpZiAoJEFjdGlvbkJ0bi5FeGVjdXRlUHJlZml4KSB7ICRBY3Rpb25CdG4uRXhlY3V0ZVByZWZpeCB9IGVsc2UgeyAi5Z+36KGM5bey5Yu+6YG455qE6aCF55uu77yaIiB9DQogICAgICAgICRzdW1TdHIgPSBGb3JtYXQtU2VsZWN0ZWRJbmRleFN1bW1hcnkgLVNlbGVjdGVkU2V0ICRTZWxlY3RlZFNldA0KICAgICAgICAiJHByZWZpeCRzdW1TdHIiDQogICAgfSBlbHNlaWYgKCRBY3Rpb25CdG4uS2V5KSB7DQogICAgICAgICJbezB9XSB7MX0iIC1mIChbc3RyaW5nXSRBY3Rpb25CdG4uS2V5KS5Ub1VwcGVyKCksICRBY3Rpb25CdG4uTGFiZWwNCiAgICB9IGVsc2Ugew0KICAgICAgICBbc3RyaW5nXSRBY3Rpb25CdG4uTGFiZWwNCiAgICB9DQoNCiAgICAkbGluZVRleHQgPSBGb3JtYXQtUGFkUmlnaHQgLVRleHQgIiRwb2ludGVyJGxhYmVsIiAtV2lkdGggJFdpZHRoDQoNCiAgICBpZiAoJElzU2VsZWN0ZWQpIHsNCiAgICAgICAgJGJnID0gIkRhcmtDeWFuIg0KICAgICAgICAkZmcgPSBpZiAoJEFjdGlvbkJ0bi5Jc1ByaW1hcnlFeGVjdXRlIC1hbmQgJFNlbGVjdGVkU2V0LkNvdW50IC1ndCAwKSB7ICJHcmVlbiIgfSBlbHNlIHsgIlllbGxvdyIgfQ0KICAgICAgICBXcml0ZS1Ib3N0ICRsaW5lVGV4dCAtRm9yZWdyb3VuZENvbG9yICRmZyAtQmFja2dyb3VuZENvbG9yICRiZw0KICAgIH0gZWxzZSB7DQogICAgICAgICRmZyA9IGlmICgkQWN0aW9uQnRuLklzUHJpbWFyeUV4ZWN1dGUpIHsNCiAgICAgICAgICAgIGlmICgkU2VsZWN0ZWRTZXQuQ291bnQgLWd0IDApIHsgIkdyZWVuIiB9IGVsc2UgeyAiRGFya0dyYXkiIH0NCiAgICAgICAgfSBlbHNlIHsNCiAgICAgICAgICAgICJXaGl0ZSINCiAgICAgICAgfQ0KICAgICAgICBXcml0ZS1Ib3N0ICRsaW5lVGV4dCAtRm9yZWdyb3VuZENvbG9yICRmZw0KICAgIH0NCn0NCg0KZnVuY3Rpb24gSW52b2tlLU11bHRpU2VsZWN0TWVudSB7DQogICAgcGFyYW0oDQogICAgICAgIFtzdHJpbmddJFN1YnRpdGxlID0gIiIsDQogICAgICAgIFthcnJheV0kSXRlbXMsDQogICAgICAgIFtWYWxpZGF0ZVNldCgiRG91YmxlQ29sdW1uIiwgIlNpbmdsZUNvbHVtbkRldGFpbCIpXQ0KICAgICAgICBbc3RyaW5nXSRMYXlvdXRNb2RlID0gIkRvdWJsZUNvbHVtbiIsDQogICAgICAgIFtpbnRdJFBhZ2VTaXplID0gMjQsDQogICAgICAgIFtzY3JpcHRibG9ja10kRm9ybWF0SXRlbSwNCiAgICAgICAgW3NjcmlwdGJsb2NrXSRSZW5kZXJIZWFkZXJFeHRyYSA9ICRudWxsLA0KICAgICAgICBbc3RyaW5nXSRFeGVjdXRlUHJlZml4ID0gIuWft+ihjOW3suWLvumBuOeahOmgheebru+8miIsDQogICAgICAgIFtzY3JpcHRibG9ja10kT25FeGVjdXRlU2VsZWN0ZWQsDQogICAgICAgIFthcnJheV0kQWN0aW9uQnV0dG9ucyA9IEAoKSwNCiAgICAgICAgW3NjcmlwdGJsb2NrXSRDdXN0b21LZXlIYW5kbGVyID0gJG51bGwsDQogICAgICAgIFtzdHJpbmddJFJvb3REaXIgPSAkZW52OldJTl9UT09MX1JPT1QNCiAgICApDQoNCiAgICAkdyAgICAgICAgICAgICAgPSBbaW50XSRnbG9iYWw6V2luVG9vbFdpZHRoDQogICAgJGNvbFdpZHRoICAgICAgID0gW01hdGhdOjpGbG9vcigoJHcgLSAzKSAvIDIpDQogICAgJHNlbGVjdGVkU2V0ICAgID0gW1N5c3RlbS5Db2xsZWN0aW9ucy5HZW5lcmljLkhhc2hTZXRbaW50XV06Om5ldygpDQogICAgJHBhZ2UgICAgICAgICAgID0gMA0KICAgICRzaG93SW5saW5lRGVzYyA9ICRmYWxzZQ0KDQogICAgIyDmuLjmqJnni4DmhYvvvJpab25lIDAgPSDkuIrljYrpg6jmuIXllq7ljYDvvJtab25lIDEgPSDkuIvljYrpg6jli5XkvZzmjInpiJXljYANCiAgICAkY3Vyc29yWm9uZSAgICA9IDANCiAgICAkY3Vyc29ySXRlbVBvcyA9IDANCiAgICAkY3Vyc29yQWN0UG9zICA9IDANCg0KICAgIHdoaWxlICgkdHJ1ZSkgew0KICAgICAgICAjIFNpbmdsZUNvbHVtbkRldGFpbCDpoJDoqK3pmrHol4/nrKzkuozooYzoqqrmmI7mmYLvvIzllq7poIHpoa/npLrmlbjph4/oh6rli5XliqDlgI3vvIjnlavpnaLmm7Tnt4rmuYrvvIkNCiAgICAgICAgJGVmZlBhZ2VTaXplID0gaWYgKCRMYXlvdXRNb2RlIC1lcSAiU2luZ2xlQ29sdW1uRGV0YWlsIiAtYW5kIC1ub3QgJHNob3dJbmxpbmVEZXNjKSB7ICRQYWdlU2l6ZSAqIDIgfSBlbHNlIHsgJFBhZ2VTaXplIH0NCiAgICAgICAgJHRvdGFsSXRlbXMgID0gJEl0ZW1zLkNvdW50DQogICAgICAgICR0b3RhbFBhZ2VzICA9IFtNYXRoXTo6TWF4KDEsIFtNYXRoXTo6Q2VpbGluZygkdG90YWxJdGVtcyAvICRlZmZQYWdlU2l6ZSkpDQogICAgICAgIGlmICgkcGFnZSAtZ2UgJHRvdGFsUGFnZXMpIHsgJHBhZ2UgPSAkdG90YWxQYWdlcyAtIDEgfQ0KICAgICAgICBpZiAoJHBhZ2UgLWx0IDApIHsgJHBhZ2UgPSAwIH0NCg0KICAgICAgICAkcGFnZVRhZyA9IGlmICgkdG90YWxQYWdlcyAtZ3QgMSkgeyAi56ysICQoJHBhZ2UgKyAxKSAvICR0b3RhbFBhZ2VzIOmggSAo5bey5Yu+6YG4ICQoJHNlbGVjdGVkU2V0LkNvdW50KSDpoIUpIiB9IGVsc2UgeyAi5bey5Yu+6YG4ICQoJHNlbGVjdGVkU2V0LkNvdW50KSDpoIUiIH0NCiAgICAgICAgU2hvdy1IZWFkZXIgLVN1YnRpdGxlICRTdWJ0aXRsZSAtUmlnaHRUYWcgJHBhZ2VUYWcgLVJvb3REaXIgJFJvb3REaXINCg0KICAgICAgICBpZiAoJG51bGwgLW5lICRSZW5kZXJIZWFkZXJFeHRyYSkgew0KICAgICAgICAgICAgJiAkUmVuZGVySGVhZGVyRXh0cmENCiAgICAgICAgfQ0KDQogICAgICAgICRzdGFydElkeCAgID0gJHBhZ2UgKiAkZWZmUGFnZVNpemUNCiAgICAgICAgJGVuZElkeCAgICAgPSBbTWF0aF06Ok1pbigkc3RhcnRJZHggKyAkZWZmUGFnZVNpemUgLSAxLCAkdG90YWxJdGVtcyAtIDEpDQogICAgICAgICRwYWdlQ291bnQgID0gaWYgKCR0b3RhbEl0ZW1zIC1ndCAwKSB7ICRlbmRJZHggLSAkc3RhcnRJZHggKyAxIH0gZWxzZSB7IDAgfQ0KDQogICAgICAgICMg5qC85byP5YyW5pys6aCB6aCF55uuDQogICAgICAgICRwYWdlQ2VsbHMgPSBbU3lzdGVtLkNvbGxlY3Rpb25zLkdlbmVyaWMuTGlzdFtoYXNodGFibGVdXTo6bmV3KCkNCiAgICAgICAgZm9yICgkaSA9IDA7ICRpIC1sdCAkcGFnZUNvdW50OyAkaSsrKSB7DQogICAgICAgICAgICAkZ2xvYmFsSWR4ID0gJHN0YXJ0SWR4ICsgJGkNCiAgICAgICAgICAgICRmb3JtYXR0ZWQgPSAmICRGb3JtYXRJdGVtICRJdGVtc1skZ2xvYmFsSWR4XSAkZ2xvYmFsSWR4DQogICAgICAgICAgICAkZm9ybWF0dGVkWyJOdW1iZXIiXSAgPSAkZ2xvYmFsSWR4ICsgMQ0KICAgICAgICAgICAgJGZvcm1hdHRlZFsiUGFnZVBvcyJdID0gJGkNCiAgICAgICAgICAgIFt2b2lkXSRwYWdlQ2VsbHMuQWRkKCRmb3JtYXR0ZWQpDQogICAgICAgIH0NCg0KICAgICAgICBpZiAoJHBhZ2VDb3VudCAtZXEgMCkgew0KICAgICAgICAgICAgJGN1cnNvclpvbmUgPSAxDQogICAgICAgIH0gZWxzZWlmICgkY3Vyc29ySXRlbVBvcyAtZ2UgJHBhZ2VDb3VudCkgew0KICAgICAgICAgICAgJGN1cnNvckl0ZW1Qb3MgPSAkcGFnZUNvdW50IC0gMQ0KICAgICAgICB9DQoNCiAgICAgICAgJHJvd1BhaXJzICAgID0gQCgpDQogICAgICAgICRoYWxmUm93cyAgICA9IDANCiAgICAgICAgJGRldGFpbFJvd3MgID0gQCgpDQoNCiAgICAgICAgIyAxLiDnuaroo73kuIrljYrpg6jmuIXllq7li77pgbjljYANCiAgICAgICAgaWYgKCRMYXlvdXRNb2RlIC1lcSAiRG91YmxlQ29sdW1uIikgew0KICAgICAgICAgICAgJGhhbGZSb3dzID0gW01hdGhdOjpDZWlsaW5nKCRwYWdlQ291bnQgLyAyKQ0KICAgICAgICAgICAgZm9yICgkciA9IDA7ICRyIC1sdCAkaGFsZlJvd3M7ICRyKyspIHsNCiAgICAgICAgICAgICAgICAkcm93WSA9IC0xDQogICAgICAgICAgICAgICAgdHJ5IHsgJHJvd1kgPSBbQ29uc29sZV06OkN1cnNvclRvcCB9IGNhdGNoIHt9DQogICAgICAgICAgICAgICAgJGxlZnRDZWxsICA9ICRwYWdlQ2VsbHNbJHJdDQogICAgICAgICAgICAgICAgJHJpZ2h0UG9zICA9ICRyICsgJGhhbGZSb3dzDQogICAgICAgICAgICAgICAgJHJpZ2h0Q2VsbCA9IGlmICgkcmlnaHRQb3MgLWx0ICRwYWdlQ291bnQpIHsgJHBhZ2VDZWxsc1skcmlnaHRQb3NdIH0gZWxzZSB7ICRudWxsIH0NCg0KICAgICAgICAgICAgICAgICRwYWlyID0gQHsNCiAgICAgICAgICAgICAgICAgICAgUm93SW5kZXggPSAkcg0KICAgICAgICAgICAgICAgICAgICBDdXJzb3JZICA9ICRyb3dZDQogICAgICAgICAgICAgICAgICAgIExlZnQgICAgID0gJGxlZnRDZWxsDQogICAgICAgICAgICAgICAgICAgIFJpZ2h0ICAgID0gJHJpZ2h0Q2VsbA0KICAgICAgICAgICAgICAgIH0NCiAgICAgICAgICAgICAgICAkcm93UGFpcnMgKz0gJHBhaXINCiAgICAgICAgICAgICAgICBXcml0ZS1NdWx0aVNlbGVjdERvdWJsZVJvdyAtUm93SW5kZXggJHIgLVJvd1BhaXJzICRyb3dQYWlycyAtQ29sV2lkdGggJGNvbFdpZHRoIC1DdXJzb3Jab25lICRjdXJzb3Jab25lIC1DdXJzb3JJdGVtUG9zICRjdXJzb3JJdGVtUG9zIC1TZWxlY3RlZFNldCAkc2VsZWN0ZWRTZXQNCiAgICAgICAgICAgIH0NCiAgICAgICAgfSBlbHNlIHsNCiAgICAgICAgICAgIGZvciAoJGkgPSAwOyAkaSAtbHQgJHBhZ2VDb3VudDsgJGkrKykgew0KICAgICAgICAgICAgICAgICRyb3dZID0gLTENCiAgICAgICAgICAgICAgICB0cnkgeyAkcm93WSA9IFtDb25zb2xlXTo6Q3Vyc29yVG9wIH0gY2F0Y2gge30NCiAgICAgICAgICAgICAgICAkZW50cnkgPSAkcGFnZUNlbGxzWyRpXQ0KICAgICAgICAgICAgICAgICRlbnRyeVsiQ3Vyc29yWSJdID0gJHJvd1kNCiAgICAgICAgICAgICAgICAkZGV0YWlsUm93cyArPSAkZW50cnkNCiAgICAgICAgICAgICAgICAkaXNTZWwgPSAoJGN1cnNvclpvbmUgLWVxIDAgLWFuZCAkY3Vyc29ySXRlbVBvcyAtZXEgJGkpDQogICAgICAgICAgICAgICAgJGlzQ2hrID0gJHNlbGVjdGVkU2V0LkNvbnRhaW5zKCRlbnRyeS5OdW1iZXIpDQogICAgICAgICAgICAgICAgV3JpdGUtTXVsdGlTZWxlY3REZXRhaWxSb3cgLURldGFpbEVudHJ5ICRlbnRyeSAtV2lkdGggJHcgLUlzU2VsZWN0ZWQgJGlzU2VsIC1Jc0NoZWNrZWQgJGlzQ2hrIC1TaG93RGVzYyAkc2hvd0lubGluZURlc2MNCiAgICAgICAgICAgIH0NCiAgICAgICAgfQ0KDQogICAgICAgICMgMi4g57mq6KO95LiL5Y2K6YOo5YuV5L2c5oyJ6YiV5Y2ADQogICAgICAgIFdyaXRlLUhvc3QgKEdldC1MaW5lRGl2aWRlcikgLUZvcmVncm91bmRDb2xvciBEYXJrQ3lhbg0KDQogICAgICAgICRydW50aW1lQWN0aW9ucyA9IFtTeXN0ZW0uQ29sbGVjdGlvbnMuR2VuZXJpYy5MaXN0W2hhc2h0YWJsZV1dOjpuZXcoKQ0KICAgICAgICBbdm9pZF0kcnVudGltZUFjdGlvbnMuQWRkKEB7DQogICAgICAgICAgICBJZCAgICAgICAgICAgICAgID0gIl9fRVhFQ19fIg0KICAgICAgICAgICAgSXNQcmltYXJ5RXhlY3V0ZSA9ICR0cnVlDQogICAgICAgICAgICBFeGVjdXRlUHJlZml4ICAgID0gJEV4ZWN1dGVQcmVmaXgNCiAgICAgICAgICAgIEtleSAgICAgICAgICAgICAgPSAiIg0KICAgICAgICAgICAgTGFiZWwgICAgICAgICAgICA9ICIiDQogICAgICAgICAgICBDdXJzb3JZICAgICAgICAgID0gLTENCiAgICAgICAgfSkNCg0KICAgICAgICBmb3JlYWNoICgkYnRuIGluICRBY3Rpb25CdXR0b25zKSB7DQogICAgICAgICAgICBpZiAoJG51bGwgLWVxICRidG4pIHsgY29udGludWUgfQ0KICAgICAgICAgICAgW3ZvaWRdJHJ1bnRpbWVBY3Rpb25zLkFkZChAew0KICAgICAgICAgICAgICAgIElkICAgICAgICAgICAgICAgPSAkYnRuLklkDQogICAgICAgICAgICAgICAgSXNQcmltYXJ5RXhlY3V0ZSA9ICRmYWxzZQ0KICAgICAgICAgICAgICAgIEtleSAgICAgICAgICAgICAgPSAkYnRuLktleQ0KICAgICAgICAgICAgICAgIExhYmVsICAgICAgICAgICAgPSAkYnRuLkxhYmVsDQogICAgICAgICAgICAgICAgQWN0aW9uICAgICAgICAgICA9ICRidG4uQWN0aW9uDQogICAgICAgICAgICAgICAgQ3Vyc29yWSAgICAgICAgICA9IC0xDQogICAgICAgICAgICB9KQ0KICAgICAgICB9DQoNCiAgICAgICAgaWYgKCRjdXJzb3JBY3RQb3MgLWdlICRydW50aW1lQWN0aW9ucy5Db3VudCkgew0KICAgICAgICAgICAgJGN1cnNvckFjdFBvcyA9IDANCiAgICAgICAgfQ0KDQogICAgICAgIGZvciAoJGEgPSAwOyAkYSAtbHQgJHJ1bnRpbWVBY3Rpb25zLkNvdW50OyAkYSsrKSB7DQogICAgICAgICAgICAkYVkgPSAtMQ0KICAgICAgICAgICAgdHJ5IHsgJGFZID0gW0NvbnNvbGVdOjpDdXJzb3JUb3AgfSBjYXRjaCB7fQ0KICAgICAgICAgICAgJHJ1bnRpbWVBY3Rpb25zWyRhXS5DdXJzb3JZID0gJGFZDQogICAgICAgICAgICAkaXNBY3RTZWwgPSAoJGN1cnNvclpvbmUgLWVxIDEgLWFuZCAkY3Vyc29yQWN0UG9zIC1lcSAkYSkNCiAgICAgICAgICAgIFdyaXRlLU11bHRpU2VsZWN0QWN0aW9uUm93IC1BY3Rpb25CdG4gJHJ1bnRpbWVBY3Rpb25zWyRhXSAtV2lkdGggJHcgLUlzU2VsZWN0ZWQgJGlzQWN0U2VsIC1TZWxlY3RlZFNldCAkc2VsZWN0ZWRTZXQNCiAgICAgICAgfQ0KDQogICAgICAgICMgMy4g57mq6KO95bqV6YOo5YuV5oWL5Yqf6IO96Kqq5piO5YiXDQogICAgICAgIFdyaXRlLUhvc3QgKEdldC1MaW5lRGl2aWRlcikgLUZvcmVncm91bmRDb2xvciBEYXJrQ3lhbg0KICAgICAgICAkZGVzY0JhclkgPSAtMQ0KICAgICAgICB0cnkgeyAkZGVzY0JhclkgPSBbQ29uc29sZV06OkN1cnNvclRvcCB9IGNhdGNoIHt9DQogICAgICAgIFdyaXRlLUhvc3QgIiINCiAgICAgICAgV3JpdGUtSG9zdCAoR2V0LUxpbmVEaXZpZGVyKSAtRm9yZWdyb3VuZENvbG9yIERhcmtDeWFuDQogICAgICAgICRwYWdlTmF2SGludCA9IGlmICgkdG90YWxQYWdlcyAtZ3QgMSkgeyAiIOKUgiBQZ1VwL1BnRG4g57+76aCBIiB9IGVsc2UgeyAiIiB9DQogICAgICAgICR0b2dnbGVIaW50ICA9IGlmICgkTGF5b3V0TW9kZSAtZXEgIlNpbmdsZUNvbHVtbkRldGFpbCIpIHsgaWYgKCRzaG93SW5saW5lRGVzYykgeyAiIOKUgiBIIOaUtuWQiOiqquaYjiIgfSBlbHNlIHsgIiDilIIgSCDlsZXplovoqqrmmI4iIH0gfSBlbHNlIHsgIiIgfQ0KICAgICAgICBXcml0ZS1Ib3N0ICIg5pON5L2c77ya4oaR4oaT4oaQ4oaSIOenu+WLlSDilIIgU3BhY2UvRW50ZXIg5Yu+6YG45oiW5Z+36KGMIOKUgiBUYWIg6Lez6Iez5bqV6YOo5YuV5L2c5YiXJHBhZ2VOYXZIaW50JHRvZ2dsZUhpbnQg4pSCIEVzYyDov5Tlm54iIC1Gb3JlZ3JvdW5kQ29sb3IgRGFya0dyYXkNCiAgICAgICAgV3JpdGUtSG9zdCAoR2V0LUxpbmVEaXZpZGVyKSAtRm9yZWdyb3VuZENvbG9yIERhcmtDeWFuDQogICAgICAgICRib3R0b21ZID0gLTENCiAgICAgICAgdHJ5IHsgJGJvdHRvbVkgPSBbQ29uc29sZV06OkN1cnNvclRvcCB9IGNhdGNoIHt9DQoNCiAgICAgICAgIyDmm7TmlrDlupXpg6jli5XmhYvoqqrmmI7liJfnmoTplonljIUNCiAgICAgICAgJHVwZGF0ZU11bHRpRGVzY0JhciA9IHsNCiAgICAgICAgICAgIGlmICgkZGVzY0JhclkgLWx0IDApIHsgcmV0dXJuIH0NCiAgICAgICAgICAgIHRyeSB7IFtDb25zb2xlXTo6U2V0Q3Vyc29yUG9zaXRpb24oMCwgJGRlc2NCYXJZKSB9IGNhdGNoIHt9DQogICAgICAgICAgICAkZGVzY1R4dCA9ICIiDQogICAgICAgICAgICBpZiAoJGN1cnNvclpvbmUgLWVxIDAgLWFuZCAkcGFnZUNvdW50IC1ndCAwKSB7DQogICAgICAgICAgICAgICAgJGN1cnJDZWxsID0gJHBhZ2VDZWxsc1skY3Vyc29ySXRlbVBvc10NCiAgICAgICAgICAgICAgICAkZGVzY1R4dCAgPSBpZiAoJGN1cnJDZWxsLkRlc2MpIHsgJGN1cnJDZWxsLkRlc2MgfSBlbHNlIHsgJGN1cnJDZWxsLk5hbWUgfQ0KICAgICAgICAgICAgfSBlbHNlaWYgKCRjdXJzb3Jab25lIC1lcSAxIC1hbmQgJHJ1bnRpbWVBY3Rpb25zLkNvdW50IC1ndCAwKSB7DQogICAgICAgICAgICAgICAgJGN1cnJCdG4gID0gJHJ1bnRpbWVBY3Rpb25zWyRjdXJzb3JBY3RQb3NdDQogICAgICAgICAgICAgICAgJGRlc2NUeHQgID0gaWYgKCRjdXJyQnRuLklzUHJpbWFyeUV4ZWN1dGUpIHsgIueri+WNs+aJueasoeWft+ihjOaJgOacieW3suWLvumBuOeahOmgheebriIgfSBlbHNlIHsgJGN1cnJCdG4uTGFiZWwgfQ0KICAgICAgICAgICAgfQ0KICAgICAgICAgICAgJGxpbmVPdXQgPSBGb3JtYXQtUGFkUmlnaHQgLVRleHQgIiDoqqrmmI7vvJokZGVzY1R4dCIgLVdpZHRoICR3DQogICAgICAgICAgICBXcml0ZS1Ib3N0ICRsaW5lT3V0IC1Ob05ld2xpbmUgLUZvcmVncm91bmRDb2xvciBDeWFuDQogICAgICAgIH0NCg0KICAgICAgICAjIOWxgOmDqOmHjee5qui8lOWKqemWieWMhQ0KICAgICAgICAkcmVkcmF3SXRlbVBvcyA9IHsNCiAgICAgICAgICAgIHBhcmFtKFtpbnRdJFBvcykNCiAgICAgICAgICAgIGlmICgkUG9zIC1sdCAwIC1vciAkUG9zIC1nZSAkcGFnZUNvdW50KSB7IHJldHVybiB9DQogICAgICAgICAgICBpZiAoJExheW91dE1vZGUgLWVxICJEb3VibGVDb2x1bW4iKSB7DQogICAgICAgICAgICAgICAgJHJJZHggPSBpZiAoJFBvcyAtbHQgJGhhbGZSb3dzKSB7ICRQb3MgfSBlbHNlIHsgJFBvcyAtICRoYWxmUm93cyB9DQogICAgICAgICAgICAgICAgV3JpdGUtTXVsdGlTZWxlY3REb3VibGVSb3cgLVJvd0luZGV4ICRySWR4IC1Sb3dQYWlycyAkcm93UGFpcnMgLUNvbFdpZHRoICRjb2xXaWR0aCAtQ3Vyc29yWm9uZSAkY3Vyc29yWm9uZSAtQ3Vyc29ySXRlbVBvcyAkY3Vyc29ySXRlbVBvcyAtU2VsZWN0ZWRTZXQgJHNlbGVjdGVkU2V0DQogICAgICAgICAgICB9IGVsc2Ugew0KICAgICAgICAgICAgICAgICRlbnQgICA9ICRkZXRhaWxSb3dzWyRQb3NdDQogICAgICAgICAgICAgICAgJGlzU2VsID0gKCRjdXJzb3Jab25lIC1lcSAwIC1hbmQgJGN1cnNvckl0ZW1Qb3MgLWVxICRQb3MpDQogICAgICAgICAgICAgICAgJGlzQ2hrID0gJHNlbGVjdGVkU2V0LkNvbnRhaW5zKCRlbnQuTnVtYmVyKQ0KICAgICAgICAgICAgICAgIFdyaXRlLU11bHRpU2VsZWN0RGV0YWlsUm93IC1EZXRhaWxFbnRyeSAkZW50IC1XaWR0aCAkdyAtSXNTZWxlY3RlZCAkaXNTZWwgLUlzQ2hlY2tlZCAkaXNDaGsgLVNob3dEZXNjICRzaG93SW5saW5lRGVzYw0KICAgICAgICAgICAgfQ0KICAgICAgICAgICAgJiAkdXBkYXRlTXVsdGlEZXNjQmFyDQogICAgICAgIH0NCg0KICAgICAgICAkcmVkcmF3QWN0aW9uUG9zID0gew0KICAgICAgICAgICAgcGFyYW0oW2ludF0kQWN0UG9zKQ0KICAgICAgICAgICAgaWYgKCRBY3RQb3MgLWx0IDAgLW9yICRBY3RQb3MgLWdlICRydW50aW1lQWN0aW9ucy5Db3VudCkgeyByZXR1cm4gfQ0KICAgICAgICAgICAgJGlzQWN0U2VsID0gKCRjdXJzb3Jab25lIC1lcSAxIC1hbmQgJGN1cnNvckFjdFBvcyAtZXEgJEFjdFBvcykNCiAgICAgICAgICAgIFdyaXRlLU11bHRpU2VsZWN0QWN0aW9uUm93IC1BY3Rpb25CdG4gJHJ1bnRpbWVBY3Rpb25zWyRBY3RQb3NdIC1XaWR0aCAkdyAtSXNTZWxlY3RlZCAkaXNBY3RTZWwgLVNlbGVjdGVkU2V0ICRzZWxlY3RlZFNldA0KICAgICAgICAgICAgJiAkdXBkYXRlTXVsdGlEZXNjQmFyDQogICAgICAgIH0NCg0KICAgICAgICAmICR1cGRhdGVNdWx0aURlc2NCYXINCg0KICAgICAgICAkZGlnaXRCdWZmZXIgPSAiIg0KDQogICAgICAgICR3YXNJbWVPcGVuID0gW1dpblRvb2xJbWVIZWxwZXJdOjpTZXRFbmdsaXNoTW9kZSgpDQogICAgICAgIHRyeSB7IFtDb25zb2xlXTo6Q3Vyc29yVmlzaWJsZSA9ICRmYWxzZSB9IGNhdGNoIHt9DQogICAgICAgIHRyeSB7DQogICAgICAgICAgICB3aGlsZSAoJHRydWUpIHsNCiAgICAgICAgICAgICAgICAka2V5SW5mbyAgID0gW0NvbnNvbGVdOjpSZWFkS2V5KCR0cnVlKQ0KICAgICAgICAgICAgICAgICR2S2V5ICAgICAgPSAka2V5SW5mby5LZXkNCiAgICAgICAgICAgICAgICAkY2hhclVwcGVyID0gKFtzdHJpbmddJGtleUluZm8uS2V5Q2hhcikuVG9VcHBlcigpDQoNCiAgICAgICAgICAgICAgICAjIDAuIEgg6Y215YiH5o+b5piO57Sw6Kqq5piO5bGV6ZaLL+aUtuWQiO+8iOWDheWcqCBTaW5nbGVDb2x1bW5EZXRhaWwg5LiU54ShIEgg5b+r5o236Y216KGd56qB5pmC55Sf5pWI77yJDQogICAgICAgICAgICAgICAgaWYgKCR2S2V5IC1lcSBbQ29uc29sZUtleV06OkggLWFuZCAkTGF5b3V0TW9kZSAtZXEgIlNpbmdsZUNvbHVtbkRldGFpbCIpIHsNCiAgICAgICAgICAgICAgICAgICAgJGhhc0hvdGtleUggPSAkcnVudGltZUFjdGlvbnMgfCBXaGVyZS1PYmplY3QgeyAtbm90ICRfLklzUHJpbWFyeUV4ZWN1dGUgLWFuZCAkXy5LZXkgLWFuZCAkXy5LZXkuVG9VcHBlcigpIC1lcSAiSCIgfQ0KICAgICAgICAgICAgICAgICAgICBpZiAoJG51bGwgLWVxICRoYXNIb3RrZXlIKSB7DQogICAgICAgICAgICAgICAgICAgICAgICAkc2hvd0lubGluZURlc2MgPSAtbm90ICRzaG93SW5saW5lRGVzYw0KICAgICAgICAgICAgICAgICAgICAgICAgYnJlYWsNCiAgICAgICAgICAgICAgICAgICAgfQ0KICAgICAgICAgICAgICAgIH0NCg0KICAgICAgICAgICAgICAgICMgMS4gUGFnZVVwIC8gUGFnZURvd24g57+76aCB77yI6Leo6aCB5L+d55WZICRzZWxlY3RlZFNldO+8iQ0KICAgICAgICAgICAgICAgIGlmICgkdktleSAtZXEgW0NvbnNvbGVLZXldOjpQYWdlRG93bikgew0KICAgICAgICAgICAgICAgICAgICBpZiAoJHRvdGFsUGFnZXMgLWd0IDEpIHsNCiAgICAgICAgICAgICAgICAgICAgICAgICRwYWdlID0gKCRwYWdlICsgMSkgJSAkdG90YWxQYWdlcw0KICAgICAgICAgICAgICAgICAgICAgICAgJGN1cnNvclpvbmUgICAgPSAwDQogICAgICAgICAgICAgICAgICAgICAgICAkY3Vyc29ySXRlbVBvcyA9IDANCiAgICAgICAgICAgICAgICAgICAgICAgIGJyZWFrDQogICAgICAgICAgICAgICAgICAgIH0NCiAgICAgICAgICAgICAgICAgICAgY29udGludWUNCiAgICAgICAgICAgICAgICB9DQogICAgICAgICAgICAgICAgaWYgKCR2S2V5IC1lcSBbQ29uc29sZUtleV06OlBhZ2VVcCkgew0KICAgICAgICAgICAgICAgICAgICBpZiAoJHRvdGFsUGFnZXMgLWd0IDEpIHsNCiAgICAgICAgICAgICAgICAgICAgICAgICRwYWdlID0gKCRwYWdlIC0gMSArICR0b3RhbFBhZ2VzKSAlICR0b3RhbFBhZ2VzDQogICAgICAgICAgICAgICAgICAgICAgICAkY3Vyc29yWm9uZSAgICA9IDANCiAgICAgICAgICAgICAgICAgICAgICAgICRjdXJzb3JJdGVtUG9zID0gMA0KICAgICAgICAgICAgICAgICAgICAgICAgYnJlYWsNCiAgICAgICAgICAgICAgICAgICAgfQ0KICAgICAgICAgICAgICAgICAgICBjb250aW51ZQ0KICAgICAgICAgICAgICAgIH0NCg0KICAgICAgICAgICAgICAgICMgMi4gVGFiIOmNte+8muWcqOOAjOa4heWWruWLvumBuOWNgOOAjeiIh+OAjOW6lemDqOWLleS9nOaMiemIleWNgOOAjeS5i+mWk+S4gOmNteW/q+i3sw0KICAgICAgICAgICAgICAgIGlmICgkdktleSAtZXEgW0NvbnNvbGVLZXldOjpUYWIpIHsNCiAgICAgICAgICAgICAgICAgICAgaWYgKCRjdXJzb3Jab25lIC1lcSAwKSB7DQogICAgICAgICAgICAgICAgICAgICAgICAkb2xkSXRlbSA9ICRjdXJzb3JJdGVtUG9zDQogICAgICAgICAgICAgICAgICAgICAgICAkY3Vyc29yWm9uZSAgID0gMQ0KICAgICAgICAgICAgICAgICAgICAgICAgJGN1cnNvckFjdFBvcyA9IDANCiAgICAgICAgICAgICAgICAgICAgICAgICYgJHJlZHJhd0l0ZW1Qb3MgJG9sZEl0ZW0NCiAgICAgICAgICAgICAgICAgICAgICAgICYgJHJlZHJhd0FjdGlvblBvcyAwDQogICAgICAgICAgICAgICAgICAgIH0gZWxzZWlmICgkcGFnZUNvdW50IC1ndCAwKSB7DQogICAgICAgICAgICAgICAgICAgICAgICAkb2xkQWN0ID0gJGN1cnNvckFjdFBvcw0KICAgICAgICAgICAgICAgICAgICAgICAgJGN1cnNvclpvbmUgPSAwDQogICAgICAgICAgICAgICAgICAgICAgICAmICRyZWRyYXdBY3Rpb25Qb3MgJG9sZEFjdA0KICAgICAgICAgICAgICAgICAgICAgICAgJiAkcmVkcmF3SXRlbVBvcyAkY3Vyc29ySXRlbVBvcw0KICAgICAgICAgICAgICAgICAgICB9DQogICAgICAgICAgICAgICAgICAgIGNvbnRpbnVlDQogICAgICAgICAgICAgICAgfQ0KDQogICAgICAgICAgICAgICAgIyAzLiDlm5vlkJHmlrnlkJHpjbXntJTnsrnnp7vli5XmuLjmqJnvvIjmlK/mj7Tot6jljYDnp7vli5XoiIfpm5nmrITlt6blj7PliIfmj5vvvIkNCiAgICAgICAgICAgICAgICBpZiAoJHZLZXkgLWVxIFtDb25zb2xlS2V5XTo6VXBBcnJvdykgew0KICAgICAgICAgICAgICAgICAgICBpZiAoJGN1cnNvclpvbmUgLWVxIDEpIHsNCiAgICAgICAgICAgICAgICAgICAgICAgIGlmICgkY3Vyc29yQWN0UG9zIC1ndCAwKSB7DQogICAgICAgICAgICAgICAgICAgICAgICAgICAgJG9sZEFjdCA9ICRjdXJzb3JBY3RQb3MNCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAkY3Vyc29yQWN0UG9zLS0NCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAmICRyZWRyYXdBY3Rpb25Qb3MgJG9sZEFjdA0KICAgICAgICAgICAgICAgICAgICAgICAgICAgICYgJHJlZHJhd0FjdGlvblBvcyAkY3Vyc29yQWN0UG9zDQogICAgICAgICAgICAgICAgICAgICAgICB9IGVsc2VpZiAoJHBhZ2VDb3VudCAtZ3QgMCkgew0KICAgICAgICAgICAgICAgICAgICAgICAgICAgICRvbGRBY3QgPSAkY3Vyc29yQWN0UG9zDQogICAgICAgICAgICAgICAgICAgICAgICAgICAgJGN1cnNvclpvbmUgPSAwDQogICAgICAgICAgICAgICAgICAgICAgICAgICAgaWYgKCRMYXlvdXRNb2RlIC1lcSAiRG91YmxlQ29sdW1uIikgew0KICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAjIOWbnuWIsOW3puashOacgOW+jOS4gOWIlw0KICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAkY3Vyc29ySXRlbVBvcyA9ICRoYWxmUm93cyAtIDENCiAgICAgICAgICAgICAgICAgICAgICAgICAgICB9IGVsc2Ugew0KICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAkY3Vyc29ySXRlbVBvcyA9ICRwYWdlQ291bnQgLSAxDQogICAgICAgICAgICAgICAgICAgICAgICAgICAgfQ0KICAgICAgICAgICAgICAgICAgICAgICAgICAgICYgJHJlZHJhd0FjdGlvblBvcyAkb2xkQWN0DQogICAgICAgICAgICAgICAgICAgICAgICAgICAgJiAkcmVkcmF3SXRlbVBvcyAkY3Vyc29ySXRlbVBvcw0KICAgICAgICAgICAgICAgICAgICAgICAgfQ0KICAgICAgICAgICAgICAgICAgICB9IGVsc2Ugew0KICAgICAgICAgICAgICAgICAgICAgICAgJG9sZEl0ZW0gPSAkY3Vyc29ySXRlbVBvcw0KICAgICAgICAgICAgICAgICAgICAgICAgaWYgKCRMYXlvdXRNb2RlIC1lcSAiRG91YmxlQ29sdW1uIikgew0KICAgICAgICAgICAgICAgICAgICAgICAgICAgIGlmICgkY3Vyc29ySXRlbVBvcyAtZXEgMCAtb3IgJGN1cnNvckl0ZW1Qb3MgLWVxICRoYWxmUm93cykgew0KICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAjIOmgguerr+W+gOS4iuenu+mAsuWFpeW6lemDqOWLleS9nOaMiemIleWNgOacgOW+jOS4gOmhhg0KICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAkY3Vyc29yWm9uZSAgID0gMQ0KICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAkY3Vyc29yQWN0UG9zID0gJHJ1bnRpbWVBY3Rpb25zLkNvdW50IC0gMQ0KICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAmICRyZWRyYXdJdGVtUG9zICRvbGRJdGVtDQogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICYgJHJlZHJhd0FjdGlvblBvcyAkY3Vyc29yQWN0UG9zDQogICAgICAgICAgICAgICAgICAgICAgICAgICAgfSBlbHNlIHsNCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgJGN1cnNvckl0ZW1Qb3MtLQ0KICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAmICRyZWRyYXdJdGVtUG9zICRvbGRJdGVtDQogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICYgJHJlZHJhd0l0ZW1Qb3MgJGN1cnNvckl0ZW1Qb3MNCiAgICAgICAgICAgICAgICAgICAgICAgICAgICB9DQogICAgICAgICAgICAgICAgICAgICAgICB9IGVsc2Ugew0KICAgICAgICAgICAgICAgICAgICAgICAgICAgIGlmICgkY3Vyc29ySXRlbVBvcyAtZ3QgMCkgew0KICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAkY3Vyc29ySXRlbVBvcy0tDQogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICYgJHJlZHJhd0l0ZW1Qb3MgJG9sZEl0ZW0NCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgJiAkcmVkcmF3SXRlbVBvcyAkY3Vyc29ySXRlbVBvcw0KICAgICAgICAgICAgICAgICAgICAgICAgICAgIH0gZWxzZSB7DQogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICRjdXJzb3Jab25lICAgPSAxDQogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICRjdXJzb3JBY3RQb3MgPSAkcnVudGltZUFjdGlvbnMuQ291bnQgLSAxDQogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICYgJHJlZHJhd0l0ZW1Qb3MgJG9sZEl0ZW0NCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgJiAkcmVkcmF3QWN0aW9uUG9zICRjdXJzb3JBY3RQb3MNCiAgICAgICAgICAgICAgICAgICAgICAgICAgICB9DQogICAgICAgICAgICAgICAgICAgICAgICB9DQogICAgICAgICAgICAgICAgICAgIH0NCiAgICAgICAgICAgICAgICAgICAgY29udGludWUNCiAgICAgICAgICAgICAgICB9DQoNCiAgICAgICAgICAgICAgICBpZiAoJHZLZXkgLWVxIFtDb25zb2xlS2V5XTo6RG93bkFycm93KSB7DQogICAgICAgICAgICAgICAgICAgIGlmICgkY3Vyc29yWm9uZSAtZXEgMCkgew0KICAgICAgICAgICAgICAgICAgICAgICAgJG9sZEl0ZW0gPSAkY3Vyc29ySXRlbVBvcw0KICAgICAgICAgICAgICAgICAgICAgICAgaWYgKCRMYXlvdXRNb2RlIC1lcSAiRG91YmxlQ29sdW1uIikgew0KICAgICAgICAgICAgICAgICAgICAgICAgICAgICRpc0xlZnRCb3R0b20gID0gKCRjdXJzb3JJdGVtUG9zIC1lcSAoJGhhbGZSb3dzIC0gMSkpDQogICAgICAgICAgICAgICAgICAgICAgICAgICAgJGlzUmlnaHRCb3R0b20gPSAoJGN1cnNvckl0ZW1Qb3MgLWVxICgkcGFnZUNvdW50IC0gMSkpDQogICAgICAgICAgICAgICAgICAgICAgICAgICAgaWYgKCRpc0xlZnRCb3R0b20gLW9yICRpc1JpZ2h0Qm90dG9tKSB7DQogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICRjdXJzb3Jab25lICAgPSAxDQogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICRjdXJzb3JBY3RQb3MgPSAwDQogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICYgJHJlZHJhd0l0ZW1Qb3MgJG9sZEl0ZW0NCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgJiAkcmVkcmF3QWN0aW9uUG9zIDANCiAgICAgICAgICAgICAgICAgICAgICAgICAgICB9IGVsc2Ugew0KICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAkY3Vyc29ySXRlbVBvcysrDQogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICYgJHJlZHJhd0l0ZW1Qb3MgJG9sZEl0ZW0NCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgJiAkcmVkcmF3SXRlbVBvcyAkY3Vyc29ySXRlbVBvcw0KICAgICAgICAgICAgICAgICAgICAgICAgICAgIH0NCiAgICAgICAgICAgICAgICAgICAgICAgIH0gZWxzZSB7DQogICAgICAgICAgICAgICAgICAgICAgICAgICAgaWYgKCRjdXJzb3JJdGVtUG9zIC1sdCAoJHBhZ2VDb3VudCAtIDEpKSB7DQogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICRjdXJzb3JJdGVtUG9zKysNCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgJiAkcmVkcmF3SXRlbVBvcyAkb2xkSXRlbQ0KICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAmICRyZWRyYXdJdGVtUG9zICRjdXJzb3JJdGVtUG9zDQogICAgICAgICAgICAgICAgICAgICAgICAgICAgfSBlbHNlIHsNCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgJGN1cnNvclpvbmUgICA9IDENCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgJGN1cnNvckFjdFBvcyA9IDANCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgJiAkcmVkcmF3SXRlbVBvcyAkb2xkSXRlbQ0KICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAmICRyZWRyYXdBY3Rpb25Qb3MgMA0KICAgICAgICAgICAgICAgICAgICAgICAgICAgIH0NCiAgICAgICAgICAgICAgICAgICAgICAgIH0NCiAgICAgICAgICAgICAgICAgICAgfSBlbHNlIHsNCiAgICAgICAgICAgICAgICAgICAgICAgICRvbGRBY3QgPSAkY3Vyc29yQWN0UG9zDQogICAgICAgICAgICAgICAgICAgICAgICBpZiAoJGN1cnNvckFjdFBvcyAtbHQgKCRydW50aW1lQWN0aW9ucy5Db3VudCAtIDEpKSB7DQogICAgICAgICAgICAgICAgICAgICAgICAgICAgJGN1cnNvckFjdFBvcysrDQogICAgICAgICAgICAgICAgICAgICAgICAgICAgJiAkcmVkcmF3QWN0aW9uUG9zICRvbGRBY3QNCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAmICRyZWRyYXdBY3Rpb25Qb3MgJGN1cnNvckFjdFBvcw0KICAgICAgICAgICAgICAgICAgICAgICAgfSBlbHNlaWYgKCRwYWdlQ291bnQgLWd0IDApIHsNCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAkY3Vyc29yWm9uZSAgICA9IDANCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAkY3Vyc29ySXRlbVBvcyA9IDANCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAmICRyZWRyYXdBY3Rpb25Qb3MgJG9sZEFjdA0KICAgICAgICAgICAgICAgICAgICAgICAgICAgICYgJHJlZHJhd0l0ZW1Qb3MgMA0KICAgICAgICAgICAgICAgICAgICAgICAgfQ0KICAgICAgICAgICAgICAgICAgICB9DQogICAgICAgICAgICAgICAgICAgIGNvbnRpbnVlDQogICAgICAgICAgICAgICAgfQ0KDQogICAgICAgICAgICAgICAgaWYgKCR2S2V5IC1lcSBbQ29uc29sZUtleV06OkxlZnRBcnJvdyAtb3IgJHZLZXkgLWVxIFtDb25zb2xlS2V5XTo6UmlnaHRBcnJvdykgew0KICAgICAgICAgICAgICAgICAgICBpZiAoJGN1cnNvclpvbmUgLWVxIDAgLWFuZCAkTGF5b3V0TW9kZSAtZXEgIkRvdWJsZUNvbHVtbiIgLWFuZCAkcGFnZUNvdW50IC1ndCAkaGFsZlJvd3MpIHsNCiAgICAgICAgICAgICAgICAgICAgICAgICRvbGRJdGVtID0gJGN1cnNvckl0ZW1Qb3MNCiAgICAgICAgICAgICAgICAgICAgICAgIGlmICgkY3Vyc29ySXRlbVBvcyAtbHQgJGhhbGZSb3dzKSB7DQogICAgICAgICAgICAgICAgICAgICAgICAgICAgJHRhcmdldFJpZ2h0ID0gJGN1cnNvckl0ZW1Qb3MgKyAkaGFsZlJvd3MNCiAgICAgICAgICAgICAgICAgICAgICAgICAgICBpZiAoJHRhcmdldFJpZ2h0IC1sdCAkcGFnZUNvdW50KSB7DQogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICRjdXJzb3JJdGVtUG9zID0gJHRhcmdldFJpZ2h0DQogICAgICAgICAgICAgICAgICAgICAgICAgICAgfSBlbHNlIHsNCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgJGN1cnNvckl0ZW1Qb3MgPSAkcGFnZUNvdW50IC0gMQ0KICAgICAgICAgICAgICAgICAgICAgICAgICAgIH0NCiAgICAgICAgICAgICAgICAgICAgICAgIH0gZWxzZSB7DQogICAgICAgICAgICAgICAgICAgICAgICAgICAgJGN1cnNvckl0ZW1Qb3MgPSAkY3Vyc29ySXRlbVBvcyAtICRoYWxmUm93cw0KICAgICAgICAgICAgICAgICAgICAgICAgfQ0KICAgICAgICAgICAgICAgICAgICAgICAgaWYgKCRvbGRJdGVtIC1uZSAkY3Vyc29ySXRlbVBvcykgew0KICAgICAgICAgICAgICAgICAgICAgICAgICAgICYgJHJlZHJhd0l0ZW1Qb3MgJG9sZEl0ZW0NCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAmICRyZWRyYXdJdGVtUG9zICRjdXJzb3JJdGVtUG9zDQogICAgICAgICAgICAgICAgICAgICAgICB9DQogICAgICAgICAgICAgICAgICAgIH0NCiAgICAgICAgICAgICAgICAgICAgY29udGludWUNCiAgICAgICAgICAgICAgICB9DQoNCiAgICAgICAgICAgICAgICAkcmVzdG9yZUN1cnNvciA9IHsNCiAgICAgICAgICAgICAgICAgICAgaWYgKCRib3R0b21ZIC1nZSAwKSB7IHRyeSB7IFtDb25zb2xlXTo6U2V0Q3Vyc29yUG9zaXRpb24oMCwgJGJvdHRvbVkpIH0gY2F0Y2gge30gfQ0KICAgICAgICAgICAgICAgICAgICB0cnkgeyBbQ29uc29sZV06OkN1cnNvclZpc2libGUgPSAkdHJ1ZSB9IGNhdGNoIHt9DQogICAgICAgICAgICAgICAgfQ0KDQogICAgICAgICAgICAgICAgIyA0LiBFc2Mg6L+U5Zue5Li76YG45ZauDQogICAgICAgICAgICAgICAgaWYgKCR2S2V5IC1lcSBbQ29uc29sZUtleV06OkVzY2FwZSkgew0KICAgICAgICAgICAgICAgICAgICAmICRyZXN0b3JlQ3Vyc29yDQogICAgICAgICAgICAgICAgICAgIHJldHVybg0KICAgICAgICAgICAgICAgIH0NCg0KICAgICAgICAgICAgICAgICMgNS4gU3BhY2Ug5oiWIEVudGVy77ya5Zyo5riF5Zau5Y2A5YiH5o+b5Yu+6YG477yb5Zyo5bqV6YOo5oyJ6YiV5Y2A5Z+36KGM5YuV5L2cDQogICAgICAgICAgICAgICAgJGlzU3BhY2VLZXkgPSAoJHZLZXkgLWVxIFtDb25zb2xlS2V5XTo6U3BhY2ViYXIpIC1vciAoJGtleUluZm8uS2V5Q2hhciAtZXEgJyAnKSAtb3IgKFtXaW5Ub29sSW1lSGVscGVyXTo6SXNQaHlzaWNhbFNwYWNlUHJlc3NlZCgpKQ0KICAgICAgICAgICAgICAgIGlmICgkaXNTcGFjZUtleSAtb3IgJHZLZXkgLWVxIFtDb25zb2xlS2V5XTo6RW50ZXIpIHsNCiAgICAgICAgICAgICAgICAgICAgaWYgKCRjdXJzb3Jab25lIC1lcSAwIC1hbmQgJHBhZ2VDb3VudCAtZ3QgMCkgew0KICAgICAgICAgICAgICAgICAgICAgICAgJGl0ZW1OdW0gPSAkcGFnZUNlbGxzWyRjdXJzb3JJdGVtUG9zXS5OdW1iZXINCiAgICAgICAgICAgICAgICAgICAgICAgIGlmICgkc2VsZWN0ZWRTZXQuQ29udGFpbnMoJGl0ZW1OdW0pKSB7DQogICAgICAgICAgICAgICAgICAgICAgICAgICAgW3ZvaWRdJHNlbGVjdGVkU2V0LlJlbW92ZSgkaXRlbU51bSkNCiAgICAgICAgICAgICAgICAgICAgICAgIH0gZWxzZSB7DQogICAgICAgICAgICAgICAgICAgICAgICAgICAgW3ZvaWRdJHNlbGVjdGVkU2V0LkFkZCgkaXRlbU51bSkNCiAgICAgICAgICAgICAgICAgICAgICAgIH0NCiAgICAgICAgICAgICAgICAgICAgICAgICYgJHJlZHJhd0l0ZW1Qb3MgJGN1cnNvckl0ZW1Qb3MNCiAgICAgICAgICAgICAgICAgICAgICAgICMg5ZCM5q2l5pu05paw5bqV6YOo5Li75Z+36KGM5oyJ6YiV55qE57eo6Jmf5riF5Zau6IiH5YiG6aCB5qiZ6aGM5bey5Yu+6YG45pW4DQogICAgICAgICAgICAgICAgICAgICAgICAmICRyZWRyYXdBY3Rpb25Qb3MgMA0KICAgICAgICAgICAgICAgICAgICAgICAgdHJ5IHsNCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAkbmV3VGFnID0gaWYgKCR0b3RhbFBhZ2VzIC1ndCAxKSB7ICLnrKwgJCgkcGFnZSArIDEpIC8gJHRvdGFsUGFnZXMg6aCBICjlt7Lli77pgbggJCgkc2VsZWN0ZWRTZXQuQ291bnQpIOmghSkiIH0gZWxzZSB7ICLlt7Lli77pgbggJCgkc2VsZWN0ZWRTZXQuQ291bnQpIOmghSIgfQ0KICAgICAgICAgICAgICAgICAgICAgICAgICAgICRyaWdodFN0ciA9ICIkbmV3VGFnICINCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAkcmlnaHRXICAgPSBHZXQtVmlzdWFsV2lkdGggLVRleHQgJHJpZ2h0U3RyDQogICAgICAgICAgICAgICAgICAgICAgICAgICAgW0NvbnNvbGVdOjpTZXRDdXJzb3JQb3NpdGlvbihbTWF0aF06Ok1heCgwLCAkdyAtICRyaWdodFcpLCAxKQ0KICAgICAgICAgICAgICAgICAgICAgICAgICAgIFdyaXRlLUhvc3QgJHJpZ2h0U3RyIC1Ob05ld2xpbmUgLUZvcmVncm91bmRDb2xvciBZZWxsb3cNCiAgICAgICAgICAgICAgICAgICAgICAgIH0gY2F0Y2gge30NCiAgICAgICAgICAgICAgICAgICAgICAgIGNvbnRpbnVlDQogICAgICAgICAgICAgICAgICAgIH0NCg0KICAgICAgICAgICAgICAgICAgICBpZiAoJGN1cnNvclpvbmUgLWVxIDEpIHsNCiAgICAgICAgICAgICAgICAgICAgICAgICRidG4gPSAkcnVudGltZUFjdGlvbnNbJGN1cnNvckFjdFBvc10NCiAgICAgICAgICAgICAgICAgICAgICAgIGlmICgkYnRuLklzUHJpbWFyeUV4ZWN1dGUpIHsNCiAgICAgICAgICAgICAgICAgICAgICAgICAgICBpZiAoJHNlbGVjdGVkU2V0LkNvdW50IC1lcSAwKSB7IGNvbnRpbnVlIH0NCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAmICRyZXN0b3JlQ3Vyc29yDQogICAgICAgICAgICAgICAgICAgICAgICAgICAgJHBpY2tlZEFyciA9IFtpbnRbXV1AKCRzZWxlY3RlZFNldCB8IFNvcnQtT2JqZWN0KQ0KICAgICAgICAgICAgICAgICAgICAgICAgICAgICRleGVjUmVzICAgPSAmICRPbkV4ZWN1dGVTZWxlY3RlZCAkcGlja2VkQXJyDQogICAgICAgICAgICAgICAgICAgICAgICAgICAgW3ZvaWRdJHNlbGVjdGVkU2V0LkNsZWFyKCkNCiAgICAgICAgICAgICAgICAgICAgICAgICAgICBpZiAoJGV4ZWNSZXMgLWVxICJSRVRVUk4iKSB7IHJldHVybiB9DQogICAgICAgICAgICAgICAgICAgICAgICAgICAgaWYgKCRleGVjUmVzIC1lcSAiRVhJVCIpICAgeyBleGl0IDAgfQ0KICAgICAgICAgICAgICAgICAgICAgICAgICAgIGJyZWFrDQogICAgICAgICAgICAgICAgICAgICAgICB9IGVsc2VpZiAoJGJ0bi5BY3Rpb24pIHsNCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAmICRyZXN0b3JlQ3Vyc29yDQogICAgICAgICAgICAgICAgICAgICAgICAgICAgJHBpY2tlZEFyciA9IFtpbnRbXV1AKCRzZWxlY3RlZFNldCB8IFNvcnQtT2JqZWN0KQ0KICAgICAgICAgICAgICAgICAgICAgICAgICAgICRidG5SZXMgICAgPSAmICRidG4uQWN0aW9uICRwaWNrZWRBcnINCiAgICAgICAgICAgICAgICAgICAgICAgICAgICBpZiAoJGJ0blJlcyAtZXEgIkNMRUFSX1NFTEVDVElPTiIpIHsNCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgW3ZvaWRdJHNlbGVjdGVkU2V0LkNsZWFyKCkNCiAgICAgICAgICAgICAgICAgICAgICAgICAgICB9IGVsc2VpZiAoJGJ0blJlcyAtZXEgIlJFVFVSTiIpIHsNCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgcmV0dXJuDQogICAgICAgICAgICAgICAgICAgICAgICAgICAgfSBlbHNlaWYgKCRidG5SZXMgLWVxICJFWElUIikgew0KICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBleGl0IDANCiAgICAgICAgICAgICAgICAgICAgICAgICAgICB9DQogICAgICAgICAgICAgICAgICAgICAgICAgICAgYnJlYWsNCiAgICAgICAgICAgICAgICAgICAgICAgIH0NCiAgICAgICAgICAgICAgICAgICAgfQ0KICAgICAgICAgICAgICAgIH0NCg0KICAgICAgICAgICAgICAgICMgNi4g6Ieq6KiC5oyJ6Y215pSU5oiq5Zmo77yI5L6L5aaC5oyJIEQg5Yiq6Zmk55uu5YmN5ri45qiZ5omA5Zyo55qEIEdpdEh1YiDlsIjmoYjvvIkNCiAgICAgICAgICAgICAgICBpZiAoJG51bGwgLW5lICRDdXN0b21LZXlIYW5kbGVyKSB7DQogICAgICAgICAgICAgICAgICAgICRjdXJyR2xvYmFsSWR4ID0gaWYgKCRjdXJzb3Jab25lIC1lcSAwIC1hbmQgJHBhZ2VDb3VudCAtZ3QgMCkgeyAkc3RhcnRJZHggKyAkY3Vyc29ySXRlbVBvcyB9IGVsc2UgeyAtMSB9DQogICAgICAgICAgICAgICAgICAgICRwaWNrZWRBcnIgICAgID0gW2ludFtdXUAoJHNlbGVjdGVkU2V0IHwgU29ydC1PYmplY3QpDQogICAgICAgICAgICAgICAgICAgICYgJHJlc3RvcmVDdXJzb3INCiAgICAgICAgICAgICAgICAgICAgJGN1c3RvbVJlcyA9ICYgJEN1c3RvbUtleUhhbmRsZXIgJGtleUluZm8gJGN1cnJHbG9iYWxJZHggJHBpY2tlZEFycg0KICAgICAgICAgICAgICAgICAgICBpZiAoJGN1c3RvbVJlcyAtZXEgIlJFVFVSTiIpICB7IHJldHVybiB9DQogICAgICAgICAgICAgICAgICAgIGlmICgkY3VzdG9tUmVzIC1lcSAiRVhJVCIpICAgIHsgZXhpdCAwIH0NCiAgICAgICAgICAgICAgICAgICAgaWYgKCRjdXN0b21SZXMgLWVxICJSRUZSRVNIIikgeyBicmVhayB9DQogICAgICAgICAgICAgICAgICAgIHRyeSB7IFtDb25zb2xlXTo6Q3Vyc29yVmlzaWJsZSA9ICRmYWxzZSB9IGNhdGNoIHt9DQogICAgICAgICAgICAgICAgfQ0KDQogICAgICAgICAgICAgICAgIyA3LiDlupXpg6jli5XkvZzmjInpiJXllq7pjbXnhrHpjbXnm7TpgZTvvIjlpoIgRuOAgU7jgIFD44CBT+OAgTDvvIkNCiAgICAgICAgICAgICAgICBpZiAoLW5vdCBbc3RyaW5nXTo6SXNOdWxsT3JXaGl0ZVNwYWNlKCRjaGFyVXBwZXIpKSB7DQogICAgICAgICAgICAgICAgICAgICRtYXRjaGVkQnRuID0gJHJ1bnRpbWVBY3Rpb25zIHwgV2hlcmUtT2JqZWN0IHsNCiAgICAgICAgICAgICAgICAgICAgICAgIC1ub3QgJF8uSXNQcmltYXJ5RXhlY3V0ZSAtYW5kICRfLktleSAtYW5kICgoW3N0cmluZ10kXy5LZXkpLlRvVXBwZXIoKSAtZXEgJGNoYXJVcHBlcikNCiAgICAgICAgICAgICAgICAgICAgfSB8IFNlbGVjdC1PYmplY3QgLUZpcnN0IDENCg0KICAgICAgICAgICAgICAgICAgICBpZiAoJG51bGwgLW5lICRtYXRjaGVkQnRuIC1hbmQgJG1hdGNoZWRCdG4uQWN0aW9uKSB7DQogICAgICAgICAgICAgICAgICAgICAgICAmICRyZXN0b3JlQ3Vyc29yDQogICAgICAgICAgICAgICAgICAgICAgICAkcGlja2VkQXJyID0gW2ludFtdXUAoJHNlbGVjdGVkU2V0IHwgU29ydC1PYmplY3QpDQogICAgICAgICAgICAgICAgICAgICAgICAkYnRuUmVzICAgID0gJiAkbWF0Y2hlZEJ0bi5BY3Rpb24gJHBpY2tlZEFycg0KICAgICAgICAgICAgICAgICAgICAgICAgaWYgKCRidG5SZXMgLWVxICJDTEVBUl9TRUxFQ1RJT04iKSB7DQogICAgICAgICAgICAgICAgICAgICAgICAgICAgW3ZvaWRdJHNlbGVjdGVkU2V0LkNsZWFyKCkNCiAgICAgICAgICAgICAgICAgICAgICAgIH0gZWxzZWlmICgkYnRuUmVzIC1lcSAiUkVUVVJOIikgew0KICAgICAgICAgICAgICAgICAgICAgICAgICAgIHJldHVybg0KICAgICAgICAgICAgICAgICAgICAgICAgfSBlbHNlaWYgKCRidG5SZXMgLWVxICJFWElUIikgew0KICAgICAgICAgICAgICAgICAgICAgICAgICAgIGV4aXQgMA0KICAgICAgICAgICAgICAgICAgICAgICAgfQ0KICAgICAgICAgICAgICAgICAgICAgICAgYnJlYWsNCiAgICAgICAgICAgICAgICAgICAgfQ0KICAgICAgICAgICAgICAgIH0NCiAgICAgICAgICAgIH0NCiAgICAgICAgfQ0KICAgICAgICBmaW5hbGx5IHsNCiAgICAgICAgICAgIFtXaW5Ub29sSW1lSGVscGVyXTo6UmVzdG9yZUltZU1vZGUoJHdhc0ltZU9wZW4pDQogICAgICAgICAgICB0cnkgeyBbQ29uc29sZV06OkN1cnNvclZpc2libGUgPSAkdHJ1ZSB9IGNhdGNoIHt9DQogICAgICAgIH0NCiAgICB9DQp9DQo="))
New-Module -Name "WinToolUi_Engine" -ScriptBlock ([ScriptBlock]::Create($src_ui_engine)) | Import-Module -Force
$src_core_downloader = [System.Text.Encoding]::UTF8.GetString([Convert]::FromBase64String("IyA9PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT0NCiMgY29yZV9kb3dubG9hZGVyLnBzbTEgLSDmlK/mj7QgSFRUUCBSYW5nZSDmlrfnt5rnuozlgrPoiIfpgLLluqbpoa/npLrnmoTlhbHnlKjkuIvovInlvJXmk44NCiMgPT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09DQoNCkFkZC1UeXBlIC1Bc3NlbWJseU5hbWUgU3lzdGVtLk5ldC5IdHRwDQoNCmZ1bmN0aW9uIFdyaXRlLURvd25sb2FkU3RhdHVzIHsNCiAgICBwYXJhbSgNCiAgICAgICAgW1ZhbGlkYXRlU2V0KCJJTkZPIiwgIk9LIiwgIldBUk4iLCAiRVJSIiwgIlNURVAiKV0NCiAgICAgICAgW3N0cmluZ10kTGV2ZWwgPSAiSU5GTyIsDQogICAgICAgIFtzdHJpbmddJE1lc3NhZ2UNCiAgICApDQogICAgaWYgKEdldC1Db21tYW5kIC1OYW1lICJXcml0ZS1TdGF0dXMiIC1FcnJvckFjdGlvbiBTaWxlbnRseUNvbnRpbnVlKSB7DQogICAgICAgIFdyaXRlLVN0YXR1cyAtTGV2ZWwgJExldmVsIC1NZXNzYWdlICRNZXNzYWdlDQogICAgfSBlbHNlIHsNCiAgICAgICAgJGNvbG9yTWFwID0gQHsgIklORk8iID0gIkN5YW4iOyAiT0siID0gIkdyZWVuIjsgIldBUk4iID0gIlllbGxvdyI7ICJFUlIiID0gIlJlZCI7ICJTVEVQIiA9ICJNYWdlbnRhIiB9DQogICAgICAgIFdyaXRlLUhvc3QgIlskTGV2ZWxdICIgLU5vTmV3bGluZSAtRm9yZWdyb3VuZENvbG9yICRjb2xvck1hcFskTGV2ZWxdDQogICAgICAgIFdyaXRlLUhvc3QgJE1lc3NhZ2UNCiAgICB9DQp9DQoNCmZ1bmN0aW9uIEludm9rZS1SZXN1bWFibGVEb3dubG9hZCB7DQogICAgcGFyYW0oDQogICAgICAgIFtQYXJhbWV0ZXIoTWFuZGF0b3J5ID0gJHRydWUpXQ0KICAgICAgICBbc3RyaW5nXSRVcmwsDQoNCiAgICAgICAgW1BhcmFtZXRlcihNYW5kYXRvcnkgPSAkdHJ1ZSldDQogICAgICAgIFtzdHJpbmddJERlc3RpbmF0aW9uUGF0aCwNCg0KICAgICAgICBbc3RyaW5nXSREaXNwbGF5TmFtZSA9ICIiLA0KDQogICAgICAgIFtzd2l0Y2hdJFNpbGVudA0KICAgICkNCg0KICAgIGlmIChbc3RyaW5nXTo6SXNOdWxsT3JXaGl0ZVNwYWNlKCREaXNwbGF5TmFtZSkpIHsNCiAgICAgICAgJERpc3BsYXlOYW1lID0gW1N5c3RlbS5JTy5QYXRoXTo6R2V0RmlsZU5hbWUoJERlc3RpbmF0aW9uUGF0aCkNCiAgICB9DQoNCiAgICAkZGVzdERpciA9IFtTeXN0ZW0uSU8uUGF0aF06OkdldERpcmVjdG9yeU5hbWUoJERlc3RpbmF0aW9uUGF0aCkNCiAgICBpZiAoLW5vdCBbc3RyaW5nXTo6SXNOdWxsT3JXaGl0ZVNwYWNlKCRkZXN0RGlyKSAtYW5kIC1ub3QgKFRlc3QtUGF0aCAkZGVzdERpcikpIHsNCiAgICAgICAgTmV3LUl0ZW0gLUl0ZW1UeXBlIERpcmVjdG9yeSAtUGF0aCAkZGVzdERpciAtRm9yY2UgfCBPdXQtTnVsbA0KICAgIH0NCg0KICAgICR0ZW1wUGFydFBhdGggID0gIiREZXN0aW5hdGlvblBhdGgucGFydCINCiAgICAkZXhpc3RpbmdCeXRlcyA9IDBMDQoNCiAgICBpZiAoVGVzdC1QYXRoICR0ZW1wUGFydFBhdGgpIHsNCiAgICAgICAgJGV4aXN0aW5nQnl0ZXMgPSAoR2V0LUl0ZW0gJHRlbXBQYXJ0UGF0aCkuTGVuZ3RoDQogICAgfQ0KDQogICAgJGh0dHBDbGllbnQgPSAkbnVsbA0KICAgICRyZXNwb25zZSAgID0gJG51bGwNCiAgICAkbmV0U3RyZWFtICA9ICRudWxsDQogICAgJGZpbGVTdHJlYW0gPSAkbnVsbA0KDQogICAgdHJ5IHsNCiAgICAgICAgJGhhbmRsZXIgPSBOZXctT2JqZWN0IFN5c3RlbS5OZXQuSHR0cC5IdHRwQ2xpZW50SGFuZGxlcg0KICAgICAgICAkaGFuZGxlci5BbGxvd0F1dG9SZWRpcmVjdCA9ICR0cnVlDQogICAgICAgICRoYW5kbGVyLk1heEF1dG9tYXRpY1JlZGlyZWN0aW9ucyA9IDEwDQoNCiAgICAgICAgJGh0dHBDbGllbnQgPSBOZXctT2JqZWN0IFN5c3RlbS5OZXQuSHR0cC5IdHRwQ2xpZW50KCRoYW5kbGVyKQ0KICAgICAgICAkaHR0cENsaWVudC5UaW1lb3V0ID0gW1N5c3RlbS5UaW1lU3Bhbl06OkZyb21Ib3VycygyKQ0KICAgICAgICAkaHR0cENsaWVudC5EZWZhdWx0UmVxdWVzdEhlYWRlcnMuQWRkKCJVc2VyLUFnZW50IiwgIlcxMVRvb2wtRG93bmxvYWRlci8xLjAiKQ0KDQogICAgICAgICRyZXF1ZXN0ID0gTmV3LU9iamVjdCBTeXN0ZW0uTmV0Lkh0dHAuSHR0cFJlcXVlc3RNZXNzYWdlKFtTeXN0ZW0uTmV0Lkh0dHAuSHR0cE1ldGhvZF06OkdldCwgJFVybCkNCg0KICAgICAgICAjIOiLpeWtmOWcqOaaq+WtmOaqlO+8jOW4tuWFpSBSYW5nZSDmqJnpoK3oq4vmsYLmlrfnt5rnuozlgrMNCiAgICAgICAgaWYgKCRleGlzdGluZ0J5dGVzIC1ndCAwKSB7DQogICAgICAgICAgICAkcmVxdWVzdC5IZWFkZXJzLlJhbmdlID0gTmV3LU9iamVjdCBTeXN0ZW0uTmV0Lkh0dHAuSGVhZGVycy5SYW5nZUhlYWRlclZhbHVlKCRleGlzdGluZ0J5dGVzLCAkbnVsbCkNCiAgICAgICAgICAgIGlmICgtbm90ICRTaWxlbnQpIHsNCiAgICAgICAgICAgICAgICBXcml0ZS1Eb3dubG9hZFN0YXR1cyAtTGV2ZWwgIklORk8iIC1NZXNzYWdlICLlgbXmuKzliLDmnKrlrozmiJDmqpTmoYjvvIzlmJfoqablvp4gJChbTWF0aF06OlJvdW5kKCRleGlzdGluZ0J5dGVzIC8gMU1CLCAyKSkgTUIg6JmV5pa357ea57qM5YKz77yaJERpc3BsYXlOYW1lIg0KICAgICAgICAgICAgfQ0KICAgICAgICB9IGVsc2Ugew0KICAgICAgICAgICAgaWYgKC1ub3QgJFNpbGVudCkgew0KICAgICAgICAgICAgICAgIFdyaXRlLURvd25sb2FkU3RhdHVzIC1MZXZlbCAiU1RFUCIgLU1lc3NhZ2UgIuato+WcqOS4i+i8ie+8miREaXNwbGF5TmFtZSINCiAgICAgICAgICAgIH0NCiAgICAgICAgfQ0KDQogICAgICAgICRyZXNwb25zZSA9ICRodHRwQ2xpZW50LlNlbmRBc3luYygkcmVxdWVzdCwgW1N5c3RlbS5OZXQuSHR0cC5IdHRwQ29tcGxldGlvbk9wdGlvbl06OlJlc3BvbnNlSGVhZGVyc1JlYWQpLkdldEF3YWl0ZXIoKS5HZXRSZXN1bHQoKQ0KDQogICAgICAgICMg6JmV55CGIDQxNiAoUmVxdWVzdGVkIFJhbmdlIE5vdCBTYXRpc2ZpYWJsZSnvvJrpgJrluLjku6PooajmqpTmoYjlt7LlrozmlbTlrZjlnKjmlrwgLnBhcnQg5LitDQogICAgICAgIGlmICgkcmVzcG9uc2UuU3RhdHVzQ29kZSAtZXEgW1N5c3RlbS5OZXQuSHR0cFN0YXR1c0NvZGVdOjpSZXF1ZXN0ZWRSYW5nZU5vdFNhdGlzZmlhYmxlKSB7DQogICAgICAgICAgICBpZiAoVGVzdC1QYXRoICREZXN0aW5hdGlvblBhdGgpIHsgUmVtb3ZlLUl0ZW0gJERlc3RpbmF0aW9uUGF0aCAtRm9yY2UgfQ0KICAgICAgICAgICAgTW92ZS1JdGVtIC1QYXRoICR0ZW1wUGFydFBhdGggLURlc3RpbmF0aW9uICREZXN0aW5hdGlvblBhdGggLUZvcmNlDQogICAgICAgICAgICBpZiAoLW5vdCAkU2lsZW50KSB7DQogICAgICAgICAgICAgICAgV3JpdGUtRG93bmxvYWRTdGF0dXMgLUxldmVsICJPSyIgLU1lc3NhZ2UgIuaqlOahiOW3suWujOaVtOWtmOWcqO+8jOmpl+itieWujOaIkO+8miREaXNwbGF5TmFtZSINCiAgICAgICAgICAgIH0NCiAgICAgICAgICAgIHJldHVybiAkdHJ1ZQ0KICAgICAgICB9DQoNCiAgICAgICAgaWYgKC1ub3QgJHJlc3BvbnNlLklzU3VjY2Vzc1N0YXR1c0NvZGUpIHsNCiAgICAgICAgICAgICRzdGF0dXNDb2RlID0gW2ludF0kcmVzcG9uc2UuU3RhdHVzQ29kZQ0KICAgICAgICAgICAgJHJlYXNvbiAgICAgPSAkcmVzcG9uc2UuUmVhc29uUGhyYXNlDQogICAgICAgICAgICB0aHJvdyAi5Ly65pyN5Zmo5Zue5oeJ6Yyv6KqkIChIVFRQICRzdGF0dXNDb2RlICRyZWFzb24p77yMVVJMOiAkVXJsIg0KICAgICAgICB9DQoNCiAgICAgICAgIyDliKTmlrfkvLrmnI3lmajmmK/lkKbmjqXlj5fnuozlgrMgKDIwNiBQYXJ0aWFsIENvbnRlbnQpIOaIluimgeaxgumHjeaWsOS4i+i8iSAoMjAwIE9LKQ0KICAgICAgICAkaXNSZXN1bWluZyA9ICgkcmVzcG9uc2UuU3RhdHVzQ29kZSAtZXEgW1N5c3RlbS5OZXQuSHR0cFN0YXR1c0NvZGVdOjpQYXJ0aWFsQ29udGVudCkNCiAgICAgICAgaWYgKCRleGlzdGluZ0J5dGVzIC1ndCAwIC1hbmQgLW5vdCAkaXNSZXN1bWluZykgew0KICAgICAgICAgICAgaWYgKC1ub3QgJFNpbGVudCkgew0KICAgICAgICAgICAgICAgIFdyaXRlLURvd25sb2FkU3RhdHVzIC1MZXZlbCAiV0FSTiIgLU1lc3NhZ2UgIuebruaomeS8uuacjeWZqOS4jeaUr+aPtOaWt+e3mue6jOWCs++8jOWwh+W+numgremWi+Wni+S4i+i8iS4uLiINCiAgICAgICAgICAgIH0NCiAgICAgICAgICAgICRleGlzdGluZ0J5dGVzID0gMEwNCiAgICAgICAgfQ0KDQogICAgICAgICRjb250ZW50TGVuZ3RoID0gJHJlc3BvbnNlLkNvbnRlbnQuSGVhZGVycy5Db250ZW50TGVuZ3RoDQogICAgICAgICR0b3RhbEJ5dGVzICAgID0gaWYgKCRudWxsIC1uZSAkY29udGVudExlbmd0aCkgeyAkZXhpc3RpbmdCeXRlcyArICRjb250ZW50TGVuZ3RoIH0gZWxzZSB7IC0xTCB9DQoNCiAgICAgICAgJGZpbGVNb2RlICAgPSBpZiAoJGlzUmVzdW1pbmcgLWFuZCAkZXhpc3RpbmdCeXRlcyAtZ3QgMCkgeyBbU3lzdGVtLklPLkZpbGVNb2RlXTo6QXBwZW5kIH0gZWxzZSB7IFtTeXN0ZW0uSU8uRmlsZU1vZGVdOjpDcmVhdGUgfQ0KICAgICAgICAkZmlsZVN0cmVhbSA9IE5ldy1PYmplY3QgU3lzdGVtLklPLkZpbGVTdHJlYW0oJHRlbXBQYXJ0UGF0aCwgJGZpbGVNb2RlLCBbU3lzdGVtLklPLkZpbGVBY2Nlc3NdOjpXcml0ZSwgW1N5c3RlbS5JTy5GaWxlU2hhcmVdOjpOb25lLCA2NTUzNikNCiAgICAgICAgJG5ldFN0cmVhbSAgPSAkcmVzcG9uc2UuQ29udGVudC5SZWFkQXNTdHJlYW1Bc3luYygpLkdldEF3YWl0ZXIoKS5HZXRSZXN1bHQoKQ0KDQogICAgICAgICRidWZmZXIgICAgICAgICAgPSBOZXctT2JqZWN0IGJ5dGVbXSA2NTUzNg0KICAgICAgICAkZG93bmxvYWRlZEJ5dGVzID0gJGV4aXN0aW5nQnl0ZXMNCiAgICAgICAgJHN0b3B3YXRjaCAgICAgICA9IFtTeXN0ZW0uRGlhZ25vc3RpY3MuU3RvcHdhdGNoXTo6U3RhcnROZXcoKQ0KICAgICAgICAkbGFzdFVwZGF0ZU1zICAgID0gMEwNCiAgICAgICAgJGxhc3RCeXRlcyAgICAgICA9ICRkb3dubG9hZGVkQnl0ZXMNCg0KICAgICAgICB3aGlsZSAoKCRieXRlc1JlYWQgPSAkbmV0U3RyZWFtLlJlYWQoJGJ1ZmZlciwgMCwgJGJ1ZmZlci5MZW5ndGgpKSAtZ3QgMCkgew0KICAgICAgICAgICAgJGZpbGVTdHJlYW0uV3JpdGUoJGJ1ZmZlciwgMCwgJGJ5dGVzUmVhZCkNCiAgICAgICAgICAgICRkb3dubG9hZGVkQnl0ZXMgKz0gJGJ5dGVzUmVhZA0KDQogICAgICAgICAgICBpZiAoLW5vdCAkU2lsZW50KSB7DQogICAgICAgICAgICAgICAgJGVsYXBzZWRNcyA9ICRzdG9wd2F0Y2guRWxhcHNlZE1pbGxpc2Vjb25kcw0KICAgICAgICAgICAgICAgIGlmICgoJGVsYXBzZWRNcyAtICRsYXN0VXBkYXRlTXMpIC1nZSAyMDApIHsNCiAgICAgICAgICAgICAgICAgICAgJGRlbHRhU2VjID0gKCRlbGFwc2VkTXMgLSAkbGFzdFVwZGF0ZU1zKSAvIDEwMDAuMA0KICAgICAgICAgICAgICAgICAgICAkc3BlZWRNQnMgPSBpZiAoJGRlbHRhU2VjIC1ndCAwKSB7ICgoJGRvd25sb2FkZWRCeXRlcyAtICRsYXN0Qnl0ZXMpIC8gMU1CKSAvICRkZWx0YVNlYyB9IGVsc2UgeyAwIH0NCiAgICAgICAgICAgICAgICAgICAgJGRsTUIgICAgID0gW01hdGhdOjpSb3VuZCgkZG93bmxvYWRlZEJ5dGVzIC8gMU1CLCAyKQ0KDQogICAgICAgICAgICAgICAgICAgIGlmICgkdG90YWxCeXRlcyAtZ3QgMCkgew0KICAgICAgICAgICAgICAgICAgICAgICAgJHRvdE1CICAgPSBbTWF0aF06OlJvdW5kKCR0b3RhbEJ5dGVzIC8gMU1CLCAyKQ0KICAgICAgICAgICAgICAgICAgICAgICAgJHBlcmNlbnQgPSBbTWF0aF06OlJvdW5kKCgkZG93bmxvYWRlZEJ5dGVzIC8gJHRvdGFsQnl0ZXMpICogMTAwLCAxKQ0KICAgICAgICAgICAgICAgICAgICAgICAgJGJhckxlbiAgPSAyNQ0KICAgICAgICAgICAgICAgICAgICAgICAgJGZpbGxlZCAgPSBbTWF0aF06OkZsb29yKCgkcGVyY2VudCAvIDEwMCkgKiAkYmFyTGVuKQ0KICAgICAgICAgICAgICAgICAgICAgICAgJGJhciAgICAgPSAoIiMiICogJGZpbGxlZCkgKyAoIi0iICogKCRiYXJMZW4gLSAkZmlsbGVkKSkNCiAgICAgICAgICAgICAgICAgICAgICAgIFdyaXRlLUhvc3QgKCJgciAgW3swfV0gezEsNTpOMX0lIHwgezJ9IC8gezN9IE1CIHwgezQsNTpOMn0gTUIvcyAgICIgLWYgJGJhciwgJHBlcmNlbnQsICRkbE1CLCAkdG90TUIsICRzcGVlZE1CcykgLU5vTmV3bGluZSAtRm9yZWdyb3VuZENvbG9yIEN5YW4NCiAgICAgICAgICAgICAgICAgICAgfSBlbHNlIHsNCiAgICAgICAgICAgICAgICAgICAgICAgIFdyaXRlLUhvc3QgKCJgciAg5bey5LiL6LyJOiB7MH0gTUIgfCDpgJ/luqY6IHsxLDU6TjJ9IE1CL3MgICAiIC1mICRkbE1CLCAkc3BlZWRNQnMpIC1Ob05ld2xpbmUgLUZvcmVncm91bmRDb2xvciBDeWFuDQogICAgICAgICAgICAgICAgICAgIH0NCg0KICAgICAgICAgICAgICAgICAgICAkbGFzdFVwZGF0ZU1zID0gJGVsYXBzZWRNcw0KICAgICAgICAgICAgICAgICAgICAkbGFzdEJ5dGVzICAgID0gJGRvd25sb2FkZWRCeXRlcw0KICAgICAgICAgICAgICAgIH0NCiAgICAgICAgICAgIH0NCiAgICAgICAgfQ0KDQogICAgICAgICRmaWxlU3RyZWFtLkZsdXNoKCkNCiAgICAgICAgJGZpbGVTdHJlYW0uQ2xvc2UoKQ0KICAgICAgICAkZmlsZVN0cmVhbSA9ICRudWxsDQogICAgICAgICRuZXRTdHJlYW0uQ2xvc2UoKQ0KICAgICAgICAkbmV0U3RyZWFtID0gJG51bGwNCg0KICAgICAgICBpZiAoLW5vdCAkU2lsZW50KSB7IFdyaXRlLUhvc3QgIiIgfQ0KDQogICAgICAgIGlmICgkdG90YWxCeXRlcyAtZ3QgMCAtYW5kICRkb3dubG9hZGVkQnl0ZXMgLWx0ICR0b3RhbEJ5dGVzKSB7DQogICAgICAgICAgICB0aHJvdyAi6YCj57ea5oSP5aSW5Lit5pa377yM5qqU5qGI5bCa5pyq5LiL6LyJ5a6M5pW0ICgkZG93bmxvYWRlZEJ5dGVzIC8gJHRvdGFsQnl0ZXMgYnl0ZXMp44CC5LiL5qyh5Z+36KGM5bCH6Ieq5YuV57qM5YKz44CCIg0KICAgICAgICB9DQoNCiAgICAgICAgaWYgKFRlc3QtUGF0aCAkRGVzdGluYXRpb25QYXRoKSB7IFJlbW92ZS1JdGVtICREZXN0aW5hdGlvblBhdGggLUZvcmNlIH0NCiAgICAgICAgTW92ZS1JdGVtIC1QYXRoICR0ZW1wUGFydFBhdGggLURlc3RpbmF0aW9uICREZXN0aW5hdGlvblBhdGggLUZvcmNlDQoNCiAgICAgICAgaWYgKC1ub3QgJFNpbGVudCkgew0KICAgICAgICAgICAgV3JpdGUtRG93bmxvYWRTdGF0dXMgLUxldmVsICJPSyIgLU1lc3NhZ2UgIuS4i+i8ieWujOaIkO+8miREaXNwbGF5TmFtZSINCiAgICAgICAgfQ0KICAgICAgICByZXR1cm4gJHRydWUNCiAgICB9DQogICAgY2F0Y2ggew0KICAgICAgICBpZiAoLW5vdCAkU2lsZW50KSB7IFdyaXRlLUhvc3QgIiIgfQ0KICAgICAgICAkZXJyTXNnID0gJF8uRXhjZXB0aW9uLk1lc3NhZ2UNCiAgICAgICAgaWYgKCRfLkV4Y2VwdGlvbi5Jbm5lckV4Y2VwdGlvbikgew0KICAgICAgICAgICAgJGVyck1zZyArPSAiICgkKCRfLkV4Y2VwdGlvbi5Jbm5lckV4Y2VwdGlvbi5NZXNzYWdlKSkiDQogICAgICAgIH0NCiAgICAgICAgV3JpdGUtRG93bmxvYWRTdGF0dXMgLUxldmVsICJFUlIiIC1NZXNzYWdlICLkuIvovInnmbznlJ/pjK/oqqQgWyREaXNwbGF5TmFtZV3vvJokZXJyTXNnIg0KICAgICAgICBXcml0ZS1Ib3N0ICIgIFvmj5DnpLpdIOW3suS/neeVmeaaq+WtmOmAsuW6puaqlCAoLnBhcnQp77yM5o6S6Zmk57ay6Lev5ZWP6aGM5b6M6YeN5paw5Z+36KGM5Y2z5Y+v57m857qM5LiL6LyJ44CCIiAtRm9yZWdyb3VuZENvbG9yIERhcmtHcmF5DQogICAgICAgIHJldHVybiAkZmFsc2UNCiAgICB9DQogICAgZmluYWxseSB7DQogICAgICAgIGlmICgkbnVsbCAtbmUgJGZpbGVTdHJlYW0pIHsgJGZpbGVTdHJlYW0uRGlzcG9zZSgpIH0NCiAgICAgICAgaWYgKCRudWxsIC1uZSAkbmV0U3RyZWFtKSAgeyAkbmV0U3RyZWFtLkRpc3Bvc2UoKSB9DQogICAgICAgIGlmICgkbnVsbCAtbmUgJHJlc3BvbnNlKSAgIHsgJHJlc3BvbnNlLkRpc3Bvc2UoKSB9DQogICAgICAgIGlmICgkbnVsbCAtbmUgJGh0dHBDbGllbnQpIHsgJGh0dHBDbGllbnQuRGlzcG9zZSgpIH0NCiAgICB9DQp9DQo="))
New-Module -Name "WinToolCore_Downloader" -ScriptBlock ([ScriptBlock]::Create($src_core_downloader)) | Import-Module -Force
$src_core_github_api = [System.Text.Encoding]::UTF8.GetString([Convert]::FromBase64String("IyA9PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT0NCiMgY29yZV9naXRodWJfYXBpLnBzbTEgLSDlhbHnlKggR2l0SHViIFJlbGVhc2VzIEFQSSDmn6XoqaLoiIfpjK/oqqTomZXnkIbmqKHntYQNCiMgPT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09DQoNCmZ1bmN0aW9uIEdldC1HaXRIdWJBcGlIZWFkZXJzIHsNCiAgICBwYXJhbSgNCiAgICAgICAgW3N0cmluZ10kVXNlckFnZW50ID0gIlcxMVRvb2wtUG93ZXJTaGVsbCINCiAgICApDQogICAgJGhlYWRlcnMgPSBAew0KICAgICAgICAiVXNlci1BZ2VudCIgPSAkVXNlckFnZW50DQogICAgICAgICJBY2NlcHQiICAgICA9ICJhcHBsaWNhdGlvbi92bmQuZ2l0aHViK2pzb24iDQogICAgfQ0KICAgIGlmICgtbm90IFtzdHJpbmddOjpJc051bGxPcldoaXRlU3BhY2UoJGVudjpHSVRIVUJfVE9LRU4pKSB7DQogICAgICAgICRoZWFkZXJzWyJBdXRob3JpemF0aW9uIl0gPSAiQmVhcmVyICQoJGVudjpHSVRIVUJfVE9LRU4pIg0KICAgIH0NCiAgICByZXR1cm4gJGhlYWRlcnMNCn0NCg0KZnVuY3Rpb24gR2V0LUdpdEh1YlJlbGVhc2VJbmZvIHsNCiAgICBwYXJhbSgNCiAgICAgICAgW1BhcmFtZXRlcihNYW5kYXRvcnkgPSAkdHJ1ZSldDQogICAgICAgIFtzdHJpbmddJFJlcG8sDQoNCiAgICAgICAgW3N0cmluZ10kVGFnID0gIiIsDQoNCiAgICAgICAgW2ludF0kVGltZW91dFNlYyA9IDE1LA0KDQogICAgICAgIFtzdHJpbmddJFVzZXJBZ2VudCA9ICJXMTFUb29sLVBvd2VyU2hlbGwiDQogICAgKQ0KDQogICAgJGhlYWRlcnMgPSBHZXQtR2l0SHViQXBpSGVhZGVycyAtVXNlckFnZW50ICRVc2VyQWdlbnQNCiAgICAkYXBpVXJsICA9IGlmIChbc3RyaW5nXTo6SXNOdWxsT3JXaGl0ZVNwYWNlKCRUYWcpKSB7DQogICAgICAgICJodHRwczovL2FwaS5naXRodWIuY29tL3JlcG9zLyRSZXBvL3JlbGVhc2VzL2xhdGVzdCINCiAgICB9IGVsc2Ugew0KICAgICAgICAiaHR0cHM6Ly9hcGkuZ2l0aHViLmNvbS9yZXBvcy8kUmVwby9yZWxlYXNlcy90YWdzLyRUYWciDQogICAgfQ0KDQogICAgdHJ5IHsNCiAgICAgICAgcmV0dXJuIEludm9rZS1SZXN0TWV0aG9kIC1VcmkgJGFwaVVybCAtSGVhZGVycyAkaGVhZGVycyAtVGltZW91dFNlYyAkVGltZW91dFNlYyAtRXJyb3JBY3Rpb24gU3RvcA0KICAgIH0NCiAgICBjYXRjaCB7DQogICAgICAgICRzdGF0dXNDb2RlID0gJG51bGwNCiAgICAgICAgJHJlc2V0SGludCAgPSAiIg0KDQogICAgICAgIGlmICgkXy5FeGNlcHRpb24uUFNPYmplY3QuUHJvcGVydGllcy5NYXRjaCgnUmVzcG9uc2UnKS5Db3VudCAtZ3QgMCAtYW5kICRfLkV4Y2VwdGlvbi5SZXNwb25zZSkgew0KICAgICAgICAgICAgJHJlc3AgPSAkXy5FeGNlcHRpb24uUmVzcG9uc2UNCiAgICAgICAgICAgIHRyeSB7DQogICAgICAgICAgICAgICAgJHN0YXR1c0NvZGUgPSBbaW50XSRyZXNwLlN0YXR1c0NvZGUNCiAgICAgICAgICAgIH0gY2F0Y2ggew0KICAgICAgICAgICAgICAgIHRyeSB7ICRzdGF0dXNDb2RlID0gW2ludF0kcmVzcC5TdGF0dXNDb2RlLnZhbHVlX18gfSBjYXRjaCB7fQ0KICAgICAgICAgICAgfQ0KDQogICAgICAgICAgICB0cnkgew0KICAgICAgICAgICAgICAgICRyZXNldFVuaXggPSAkcmVzcC5IZWFkZXJzWyJYLVJhdGVMaW1pdC1SZXNldCJdDQogICAgICAgICAgICAgICAgaWYgKCRyZXNldFVuaXggLW1hdGNoICdeXGQrJCcpIHsNCiAgICAgICAgICAgICAgICAgICAgJHJlc2V0VGltZSA9IFtEYXRlVGltZU9mZnNldF06OkZyb21Vbml4VGltZVNlY29uZHMoW2xvbmddJHJlc2V0VW5peCkuTG9jYWxEYXRlVGltZS5Ub1N0cmluZygiSEg6bW06c3MiKQ0KICAgICAgICAgICAgICAgICAgICAkcmVzZXRIaW50ID0gIu+8iOmgkOioiCAkcmVzZXRUaW1lIOmHjee9rumFjemhje+8jOaIluioreWumiBHSVRIVUJfVE9LRU4g55Kw5aKD6K6K5pW45o+Q6auY5LiK6ZmQ77yJIg0KICAgICAgICAgICAgICAgIH0NCiAgICAgICAgICAgIH0gY2F0Y2gge30NCiAgICAgICAgfQ0KDQogICAgICAgIGlmICgkc3RhdHVzQ29kZSAtZXEgNDAzKSB7DQogICAgICAgICAgICB0aHJvdyAiR2l0SHViIEFQSSDoq4vmsYLmrKHmlbjlt7LpgZTkuIrpmZAgKFJhdGUgTGltaXQpJHJlc2V0SGludOOAgiINCiAgICAgICAgfSBlbHNlaWYgKCRzdGF0dXNDb2RlIC1lcSA0MDQpIHsNCiAgICAgICAgICAgIHRocm93ICLmib7kuI3liLDlsIjmoYggKCRSZXBvKSDmiJbmjIflrprnmoTniYjmnKzmqJnnsaQgKCRUYWcp44CCIg0KICAgICAgICB9IGVsc2Ugew0KICAgICAgICAgICAgdGhyb3cgIueEoeazleWPluW+lyBHaXRIdWIgUmVsZWFzZSDos4foqIogKCRSZXBvKe+8miQoJF8uRXhjZXB0aW9uLk1lc3NhZ2UpIg0KICAgICAgICB9DQogICAgfQ0KfQ0KDQpmdW5jdGlvbiBTZWxlY3QtR2l0SHViUmVsZWFzZUFzc2V0IHsNCiAgICBwYXJhbSgNCiAgICAgICAgW1BhcmFtZXRlcihNYW5kYXRvcnkgPSAkdHJ1ZSldDQogICAgICAgICRSZWxlYXNlLA0KDQogICAgICAgIFtzdHJpbmddJFBhdHRlcm4gPSAiKiIsDQoNCiAgICAgICAgW3N3aXRjaF0kQWxsb3dJbnRlcmFjdGl2ZQ0KICAgICkNCg0KICAgICRhc3NldHMgPSBAKCRSZWxlYXNlLmFzc2V0cykNCiAgICBpZiAoJGFzc2V0cy5Db3VudCAtZXEgMCkgew0KICAgICAgICByZXR1cm4gJG51bGwNCiAgICB9DQoNCiAgICAkZWZmZWN0aXZlUGF0dGVybiA9IGlmIChbc3RyaW5nXTo6SXNOdWxsT3JXaGl0ZVNwYWNlKCRQYXR0ZXJuKSkgeyAiKiIgfSBlbHNlIHsgJFBhdHRlcm4gfQ0KICAgICRtYXRjaGVkID0gQCgkYXNzZXRzIHwgV2hlcmUtT2JqZWN0IHsgJF8ubmFtZSAtbGlrZSAkZWZmZWN0aXZlUGF0dGVybiB9KQ0KDQogICAgaWYgKCRtYXRjaGVkLkNvdW50IC1lcSAxKSB7DQogICAgICAgIHJldHVybiAkbWF0Y2hlZFswXQ0KICAgIH0NCg0KICAgIGlmICgtbm90ICRBbGxvd0ludGVyYWN0aXZlKSB7DQogICAgICAgIGlmICgkbWF0Y2hlZC5Db3VudCAtZ3QgMSkgeyByZXR1cm4gJG1hdGNoZWRbMF0gfQ0KICAgICAgICByZXR1cm4gKCRhc3NldHMgfCBTZWxlY3QtT2JqZWN0IC1GaXJzdCAxKQ0KICAgIH0NCg0KICAgICRjYW5kaWRhdGVMaXN0ID0gaWYgKCRtYXRjaGVkLkNvdW50IC1ndCAxKSB7ICRtYXRjaGVkIH0gZWxzZSB7ICRhc3NldHMgfQ0KICAgICR0YWdOYW1lICAgICAgID0gJFJlbGVhc2UudGFnX25hbWUNCg0KICAgIGlmIChHZXQtQ29tbWFuZCAtTmFtZSAiV3JpdGUtU3RhdHVzIiAtRXJyb3JBY3Rpb24gU2lsZW50bHlDb250aW51ZSkgew0KICAgICAgICBXcml0ZS1TdGF0dXMgLUxldmVsICJJTkZPIiAtTWVzc2FnZSAi54mI5pysICR0YWdOYW1lIOaJvuWIsOWkmuWAi+aqlOahiO+8jOiri+mBuOaTh+imgeS4i+i8ieeahOmgheebru+8miINCiAgICB9IGVsc2Ugew0KICAgICAgICBXcml0ZS1Ib3N0ICJbSU5GT10g54mI5pysICR0YWdOYW1lIOaJvuWIsOWkmuWAi+aqlOahiO+8jOiri+mBuOaTh+imgeS4i+i8ieeahOmgheebru+8miIgLUZvcmVncm91bmRDb2xvciBDeWFuDQogICAgfQ0KDQogICAgZm9yICgkaSA9IDA7ICRpIC1sdCAkY2FuZGlkYXRlTGlzdC5Db3VudDsgJGkrKykgew0KICAgICAgICAkc2l6ZU1CID0gW01hdGhdOjpSb3VuZCgkY2FuZGlkYXRlTGlzdFskaV0uc2l6ZSAvIDFNQiwgMikNCiAgICAgICAgV3JpdGUtSG9zdCAoIiAgW3swfV0gezF9ICh7Mn0gTUIpIiAtZiAoJGkgKyAxKSwgJGNhbmRpZGF0ZUxpc3RbJGldLm5hbWUsICRzaXplTUIpDQogICAgfQ0KICAgIFdyaXRlLUhvc3QgIiAgWzBdIOi3s+mBjuatpOWwiOahiCINCg0KICAgICRwaWNrID0gKFJlYWQtSG9zdCAi6KuL6Ly45YWl57eo6JmfIikuVHJpbSgpDQogICAgaWYgKCRwaWNrIC1tYXRjaCAnXlxkKyQnIC1hbmQgW2ludF0kcGljayAtZ2UgMSAtYW5kIFtpbnRdJHBpY2sgLWxlICRjYW5kaWRhdGVMaXN0LkNvdW50KSB7DQogICAgICAgIHJldHVybiAkY2FuZGlkYXRlTGlzdFtbaW50XSRwaWNrIC0gMV0NCiAgICB9DQogICAgcmV0dXJuICRudWxsDQp9DQo="))
New-Module -Name "WinToolCore_Github_Api" -ScriptBlock ([ScriptBlock]::Create($src_core_github_api)) | Import-Module -Force
# ==============================================================================
# app_github.ps1 - GitHub Releases 免安裝專案下載、部署與版本追蹤模組 (v0.4.0)
# ==============================================================================

function Get-GitHubStateFile {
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

function Save-GitHubStateFile {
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

function Invoke-GitHubAssetInstall {
    param(
        [hashtable]$Item,
        [string]$ToolsDir,
        [string]$DownloadDir,
        [hashtable]$State
    )
    $repoName   = ($Item.Repo -split '/')[-1]
    $extractDir = Join-Path $ToolsDir $repoName
    $curRecord  = if ($State[$Item.Repo]) { $State[$Item.Repo] } else { @{} }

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

    if (-not (Test-Path $DownloadDir)) {
        New-Item -Path $DownloadDir -ItemType Directory -Force | Out-Null
    }

    $outFile      = Join-Path $DownloadDir $targetAsset.name
    $needDownload = $true

    if ((Test-Path $outFile) -and $curRecord.Tag -eq $latestTag -and $curRecord.FileName -eq $targetAsset.name) {
        Write-Status -Level "OK" -Message "_Download 已存在相同版本檔案 ($($targetAsset.name) / $latestTag)，跳過下載。"
        $needDownload = $false
    } elseif (Test-Path $outFile) {
        $reDl = (Read-Host "[提示] _Download 已存在同名檔案 $($targetAsset.name)，是否重新下載覆蓋？(y/N)").Trim()
        if ($reDl -ine "Y") { $needDownload = $false }
    }

    if ($needDownload) {
        if ($curRecord.FileName -and $curRecord.FileName -ne $targetAsset.name) {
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

        $sizeMB = [Math]::Round($targetAsset.size / 1MB, 2)
        Write-Status -Level "INFO" -Message "版本: $latestTag | 檔案: $($targetAsset.name) ($sizeMB MB)"

        $dlOk = Invoke-ResumableDownload -Url $targetAsset.browser_download_url -DestinationPath $outFile -DisplayName $targetAsset.name
        if (-not $dlOk -or -not (Test-Path $outFile)) {
            return
        }
        Write-Status -Level "OK" -Message "檔案已儲存至: $outFile"
    }

    if ($targetAsset.name -match '\.zip$') {
        $doExtract = $true
        if (Test-Path $extractDir) {
            Write-Status -Level "WARN" -Message "目標資料夾已存在: $extractDir"
            $ov = (Read-Host "是否清空舊資料夾並以新版本覆蓋？(Y/n)").Trim()
            if ($ov -ne "" -and $ov -ine "Y") {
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
    } elseif ($targetAsset.name -match '\.(exe|bat|cmd|ps1)$') {
        if (-not (Test-Path $extractDir)) {
            New-Item -Path $extractDir -ItemType Directory -Force | Out-Null
        } else {
            if ($curRecord.FileName -and $curRecord.FileName -ne $targetAsset.name) {
                $oldFile = Join-Path $extractDir $curRecord.FileName
                if (Test-Path $oldFile) {
                    Remove-Item -Path $oldFile -Force -ErrorAction SilentlyContinue
                }
            }
        }

        $destFile = Join-Path $extractDir $targetAsset.name
        Copy-Item -LiteralPath $outFile -Destination $destFile -Force
        Write-Status -Level "OK" -Message "已部署執行檔至: $destFile"
    }

    $State[$Item.Repo] = @{
        Tag       = $latestTag
        FileName  = $targetAsset.name
        Folder    = $repoName
        LatestTag = $latestTag
        CheckedAt = (Get-Date).ToString("o")
    }
    Save-GitHubStateFile -DownloadDir $DownloadDir -State $State
}

function Remove-GitHubManagedProject {
    param(
        [hashtable]$Item,
        [string]$ToolsDir,
        [string]$DownloadDir,
        [hashtable]$State
    )
    $repoName   = ($Item.Repo -split '/')[-1]
    $extractDir = Join-Path $ToolsDir $repoName
    $curRecord  = $State[$Item.Repo]

    if (-not (Test-Path $extractDir) -and -not $curRecord) {
        Write-Host "[提示] $($Item.Name) 尚未下載或安裝。" -ForegroundColor DarkGray
        return
    }

    $confirm = (Read-Host "[確認] 確定要刪除 $($Item.Name) ($extractDir 與下載檔) 嗎？(y/N)").Trim()
    if ($confirm -ine "Y") {
        Write-Host "[取消] 未刪除 $($Item.Name)。" -ForegroundColor DarkGray
        return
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

    if ($State.ContainsKey($Item.Repo)) {
        $State.Remove($Item.Repo)
        Save-GitHubStateFile -DownloadDir $DownloadDir -State $State
    }
    Write-Status -Level "OK" -Message "$($Item.Name) 已清除完畢。"
}

function Show-GitHubDownloadMenu {
    param([string]$RootDir)
    if (-not (Test-InternetConnection)) { return }

    $cfg  = Get-WinToolConfig -RootDir $RootDir
    $list = @($cfg.GitHubList)

    if ($list.Count -eq 0) {
        Write-Status -Level "WARN" -Message "core_config.psd1 中尚未設定任何 GitHubList 項目。"
        Wait-UserPause -Message "<< 按 Enter 繼續 >>"
        return
    }

    $toolsDir    = "C:\Tools"
    $downloadDir = Join-Path $toolsDir "_Download"
    $latestCache = @{}

    # 載入 30 分鐘內的歷史快取，降低 GitHub API Rate Limit 風險
    $initState = Get-GitHubStateFile -DownloadDir $downloadDir
    foreach ($repoKey in $initState.Keys) {
        $rec = $initState[$repoKey]
        if ($rec.LatestTag -and $rec.CheckedAt) {
            try {
                $elapsed = ((Get-Date) - [DateTime]::Parse($rec.CheckedAt)).TotalMinutes
                if ($elapsed -lt 30) {
                    $latestCache[$repoKey] = $rec.LatestTag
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
                $state = Get-GitHubStateFile -DownloadDir $downloadDir
                foreach ($item in $list) {
                    try {
                        $rel = Get-GitHubReleaseInfo -Repo $item.Repo -Tag $item.Tag
                        $latestCache[$item.Repo] = $rel.tag_name
                        if (-not $state[$item.Repo]) { $state[$item.Repo] = @{} }
                        $state[$item.Repo].LatestTag = $rel.tag_name
                        $state[$item.Repo].CheckedAt = (Get-Date).ToString("o")
                    } catch {
                        $latestCache[$item.Repo] = "查詢失敗"
                    }
                }
                Save-GitHubStateFile -DownloadDir $downloadDir -State $state
                Write-Status -Level "OK" -Message "已完成所有專案版本檢查。"
                Start-Sleep -Milliseconds 600
                return "REFRESH"
            }
        },
        @{
            Id     = "DELETE_PICKED"
            Key    = "D"
            Label  = "移除已勾選的專案（或游標所在專案）"
            Action = {
                param($picked)
                if ($null -eq $picked -or $picked.Count -eq 0) {
                    Write-Host ""
                    Write-Status -Level "WARN" -Message "請先使用 Space 勾選要移除的專案，或在清單列上直接按 D 鍵。"
                    Start-Sleep -Milliseconds 1100
                    return "REFRESH"
                }
                Clear-Host
                Show-Header -Subtitle "移除 GitHub 專案" -RootDir $RootDir
                $state = Get-GitHubStateFile -DownloadDir $downloadDir
                foreach ($idx in $picked) {
                    Remove-GitHubManagedProject -Item $list[$idx - 1] -ToolsDir $toolsDir -DownloadDir $downloadDir -State $state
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

    # 若未勾選項目且游標停留在清單列上，直接按 D 可移除游標所在的單一專案
    $customKeyHandler = {
        param($keyInfo, $currGlobalIdx, $pickedArr)
        if ($keyInfo.Key -eq [System.ConsoleKey]::D -and ($null -eq $pickedArr -or $pickedArr.Count -eq 0) -and $currGlobalIdx -ge 0 -and $currGlobalIdx -lt $list.Count) {
            Clear-Host
            Show-Header -Subtitle "移除 GitHub 專案" -RootDir $RootDir
            $state = Get-GitHubStateFile -DownloadDir $downloadDir
            Remove-GitHubManagedProject -Item $list[$currGlobalIdx] -ToolsDir $toolsDir -DownloadDir $downloadDir -State $state
            Wait-UserPause -Message "<< 作業完成，按 Enter 繼續 >>"
            return "REFRESH"
        }
        return $null
    }

    Invoke-MultiSelectMenu `
        -Subtitle "GitHub 專案管理中心" `
        -Items $list `
        -LayoutMode "SingleColumnDetail" `
        -PageSize 6 `
        -RootDir $RootDir `
        -RenderHeaderExtra {
            $hdrPrefix = "             " # 對齊 "▶ [ ○ ] [ 1] " (13 格)
            $hdrCol1   = Format-PadRight "專案名稱" 32
            $hdrCol2   = Format-PadRight "已下載版本" 18
            $hdrCol3   = "最新版本 / 狀態"
            Write-Host "$hdrPrefix$hdrCol1$hdrCol2$hdrCol3" -ForegroundColor DarkGray
            Write-Host $div -ForegroundColor DarkCyan
        } `
        -FormatItem {
            param($item, $globalIdx)
            $state    = Get-GitHubStateFile -DownloadDir $downloadDir
            $repoName = ($item.Repo -split '/')[-1]
            $folderOk = Test-Path (Join-Path $toolsDir $repoName)
            $rec      = $state[$item.Repo]

            $localVer = if ($rec -and $rec.Tag) {
                if ($folderOk) { $rec.Tag } else { "$($rec.Tag)(缺目錄)" }
            } elseif ($folderOk) {
                "已存在(未知版)"
            } else {
                "-"
            }
            $localColor = if ($localVer -eq "-") { "DarkGray" } else { "Cyan" }

            $remoteVer   = "未檢查"
            $remoteColor = "DarkGray"
            if ($latestCache.ContainsKey($item.Repo)) {
                $rTag = $latestCache[$item.Repo]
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
            } elseif ($item.Tag) {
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
        -ExecutePrefix "下載 / 更新已勾選的專案：" `
        -OnExecuteSelected {
            param($pickedIndices)
            Clear-Host
            Show-Header -Subtitle "GitHub 專案下載與部署" -RootDir $RootDir
            $state = Get-GitHubStateFile -DownloadDir $downloadDir

            foreach ($idx in $pickedIndices) {
                try {
                    $targetItem = $list[$idx - 1]
                    Invoke-GitHubAssetInstall -Item $targetItem -ToolsDir $toolsDir -DownloadDir $downloadDir -State $state
                    if ($state[$targetItem.Repo]) {
                        $latestCache[$targetItem.Repo] = $state[$targetItem.Repo].Tag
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
# ==============================================================================
# app_online.ps1 - 線上 PowerShell 工具即時載入執行模組 (v0.4.0)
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
        Write-Status -Level "WARN" -Message "core_config.psd1 中尚未設定任何 OnlineTools 項目。"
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
# ==============================================================================
# app_software.ps1 - WinGet 常用與內建軟體批次安裝與全機更新模組 (v0.4.0)
# ==============================================================================

function Show-SoftwareInstallMenu {
    param([string]$RootDir)
    if (-not (Test-InternetConnection)) { return }
    if (-not (Confirm-WinGetReady)) { return }

    $cfg  = Get-WinToolConfig -RootDir $RootDir
    $list = @($cfg.SoftwareList)

    if ($list.Count -eq 0) {
        Write-Status -Level "WARN" -Message "core_config.psd1 中尚未設定任何 SoftwareList 項目。"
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
        -PageSize 24 `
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

    try {
        $mpStatus = Get-MpComputerStatus -ErrorAction Stop
        $script:DefenderStateCache = [bool]$mpStatus.RealTimeProtectionEnabled
    } catch {
        $regVal = (Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows Defender\Real-Time Protection" -Name "DisableRealtimeMonitoring" -ErrorAction SilentlyContinue).DisableRealtimeMonitoring
        $script:DefenderStateCache = ($regVal -ne 1)
    }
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
# ==============================================================================
# core_updater.ps1 - W11Tool 自動版本更新檢查與下載模組 (v0.4.0)
# ==============================================================================

function Invoke-SelfUpdateCheck {
    param(
        [string]$RootDir = $env:WIN_TOOL_ROOT,
        [switch]$SilentIfLatest
    )

    if (-not (Test-InternetConnection -Silent)) {
        Start-Sleep -Seconds 1
        if (-not (Test-InternetConnection -Silent)) {
            return
        }
    }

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

    $ans = (Read-Host "是否立即下載最新版本？(Y/n)").Trim()
    if ($ans -ne "" -and $ans -ine "Y") {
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
function Show-NVCleanstallGuide {
    Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

    [xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="NVCleanstall 中文說明對照表" Height="720" Width="760"
        WindowStartupLocation="CenterScreen" Background="#1E1E1E" Foreground="#E0E0E0"
        FontFamily="Microsoft JhengHei UI, Segoe UI" FontSize="13.5">
    <Grid Margin="14">
        <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>

        <Border Grid.Row="0" Background="#252526" BorderBrush="#3E3E42" BorderThickness="1" CornerRadius="4" Padding="10" Margin="0,0,0,10">
            <StackPanel Orientation="Horizontal">
                <TextBlock Text="圖例說明：" FontWeight="Bold" Foreground="#CCCCCC" Margin="0,0,12,0"/>
                <TextBlock Text="● [必勾] 核心必備" Foreground="#4EC9B0" FontWeight="Bold" Margin="0,0,14,0"/>
                <TextBlock Text="● [建議] 推薦勾選" Foreground="#569CD6" FontWeight="Bold" Margin="0,0,14,0"/>
                <TextBlock Text="● [依需求] 視硬體決定" Foreground="#DCDCAA" Margin="0,0,14,0"/>
                <TextBlock Text="● [勿勾] 勾選會異常" Foreground="#F44747" FontWeight="Bold"/>
            </StackPanel>
        </Border>

        <ScrollViewer Grid.Row="1" VerticalScrollBarVisibility="Auto" Padding="0,0,6,0">
            <StackPanel>
                <!-- 第一部分 -->
                <TextBlock Text="一、 元件選擇 (Select Components)" FontSize="16" FontWeight="Bold" Foreground="#4FC1FF" Margin="0,4,0,8"/>
                <DataGrid Name="Grid1" AutoGenerateColumns="False" IsReadOnly="True" HeadersVisibility="Column"
                          Background="#252526" RowBackground="#252526" AlternatingRowBackground="#2D2D30"
                          Foreground="#E0E0E0" GridLinesVisibility="Horizontal" HorizontalGridLinesBrush="#3E3E42"
                          BorderBrush="#3E3E42" CanUserResizeRows="False" SelectionMode="Single" Margin="0,0,0,16">
                    <DataGrid.Resources>
                        <Style TargetType="DataGridColumnHeader">
                            <Setter Property="Background" Value="#333337"/>
                            <Setter Property="Foreground" Value="#FFFFFF"/>
                            <Setter Property="FontWeight" Value="Bold"/>
                            <Setter Property="Padding" Value="8,6"/>
                        </Style>
                        <Style TargetType="DataGridCell">
                            <Setter Property="Padding" Value="8,5"/>
                            <Setter Property="Template">
                                <Setter.Value>
                                    <ControlTemplate TargetType="DataGridCell">
                                        <Border Padding="{TemplateBinding Padding}" Background="{TemplateBinding Background}">
                                            <ContentPresenter VerticalAlignment="Center"/>
                                        </Border>
                                    </ControlTemplate>
                                </Setter.Value>
                            </Setter>
                        </Style>
                    </DataGrid.Resources>
                    <DataGrid.Columns>
                        <DataGridTextColumn Header="英文選項" Binding="{Binding Name}" Width="230" FontWeight="SemiBold"/>
                        <DataGridTextColumn Header="建議" Binding="{Binding Tag}" Width="65">
                            <DataGridTextColumn.ElementStyle>
                                <Style TargetType="TextBlock">
                                    <Setter Property="Foreground" Value="{Binding Color}"/>
                                    <Setter Property="FontWeight" Value="Bold"/>
                                </Style>
                            </DataGridTextColumn.ElementStyle>
                        </DataGridTextColumn>
                        <DataGridTextColumn Header="中文功能說明" Binding="{Binding Desc}" Width="*"/>
                    </DataGrid.Columns>
                </DataGrid>

                <!-- 第二部分 -->
                <TextBlock Text="二、 安裝微調 (Installation Tweaks)" FontSize="16" FontWeight="Bold" Foreground="#4FC1FF" Margin="0,4,0,8"/>
                <DataGrid Name="Grid2" AutoGenerateColumns="False" IsReadOnly="True" HeadersVisibility="Column"
                          Background="#252526" RowBackground="#252526" AlternatingRowBackground="#2D2D30"
                          Foreground="#E0E0E0" GridLinesVisibility="Horizontal" HorizontalGridLinesBrush="#3E3E42"
                          BorderBrush="#3E3E42" CanUserResizeRows="False" SelectionMode="Single" Margin="0,0,0,16">
                    <DataGrid.Resources>
                        <Style TargetType="DataGridColumnHeader">
                            <Setter Property="Background" Value="#333337"/>
                            <Setter Property="Foreground" Value="#FFFFFF"/>
                            <Setter Property="FontWeight" Value="Bold"/>
                            <Setter Property="Padding" Value="8,6"/>
                        </Style>
                        <Style TargetType="DataGridCell">
                            <Setter Property="Padding" Value="8,5"/>
                            <Setter Property="Template">
                                <Setter.Value>
                                    <ControlTemplate TargetType="DataGridCell">
                                        <Border Padding="{TemplateBinding Padding}" Background="{TemplateBinding Background}">
                                            <ContentPresenter VerticalAlignment="Center"/>
                                        </Border>
                                    </ControlTemplate>
                                </Setter.Value>
                            </Setter>
                        </Style>
                    </DataGrid.Resources>
                    <DataGrid.Columns>
                        <DataGridTextColumn Header="英文選項" Binding="{Binding Name}" Width="260" FontWeight="SemiBold"/>
                        <DataGridTextColumn Header="建議" Binding="{Binding Tag}" Width="65">
                            <DataGridTextColumn.ElementStyle>
                                <Style TargetType="TextBlock">
                                    <Setter Property="Foreground" Value="{Binding Color}"/>
                                    <Setter Property="FontWeight" Value="Bold"/>
                                </Style>
                            </DataGridTextColumn.ElementStyle>
                        </DataGridTextColumn>
                        <DataGridTextColumn Header="中文功能說明" Binding="{Binding Desc}" Width="*"/>
                    </DataGrid.Columns>
                </DataGrid>

                <!-- 第三部分 -->
                <TextBlock Text="三、 進階專家微調 (Show Expert Tweaks)" FontSize="16" FontWeight="Bold" Foreground="#4FC1FF" Margin="0,4,0,8"/>
                <DataGrid Name="Grid3" AutoGenerateColumns="False" IsReadOnly="True" HeadersVisibility="Column"
                          Background="#252526" RowBackground="#252526" AlternatingRowBackground="#2D2D30"
                          Foreground="#E0E0E0" GridLinesVisibility="Horizontal" HorizontalGridLinesBrush="#3E3E42"
                          BorderBrush="#3E3E42" CanUserResizeRows="False" SelectionMode="Single" Margin="0,0,0,8">
                    <DataGrid.Resources>
                        <Style TargetType="DataGridColumnHeader">
                            <Setter Property="Background" Value="#333337"/>
                            <Setter Property="Foreground" Value="#FFFFFF"/>
                            <Setter Property="FontWeight" Value="Bold"/>
                            <Setter Property="Padding" Value="8,6"/>
                        </Style>
                        <Style TargetType="DataGridCell">
                            <Setter Property="Padding" Value="8,5"/>
                            <Setter Property="Template">
                                <Setter.Value>
                                    <ControlTemplate TargetType="DataGridCell">
                                        <Border Padding="{TemplateBinding Padding}" Background="{TemplateBinding Background}">
                                            <ContentPresenter VerticalAlignment="Center"/>
                                        </Border>
                                    </ControlTemplate>
                                </Setter.Value>
                            </Setter>
                        </Style>
                    </DataGrid.Resources>
                    <DataGrid.Columns>
                        <DataGridTextColumn Header="英文選項" Binding="{Binding Name}" Width="280" FontWeight="SemiBold"/>
                        <DataGridTextColumn Header="建議" Binding="{Binding Tag}" Width="65">
                            <DataGridTextColumn.ElementStyle>
                                <Style TargetType="TextBlock">
                                    <Setter Property="Foreground" Value="{Binding Color}"/>
                                    <Setter Property="FontWeight" Value="Bold"/>
                                </Style>
                            </DataGridTextColumn.ElementStyle>
                        </DataGridTextColumn>
                        <DataGridTextColumn Header="中文功能說明" Binding="{Binding Desc}" Width="*"/>
                    </DataGrid.Columns>
                </DataGrid>
            </StackPanel>
        </ScrollViewer>

        <DockPanel Grid.Row="2" Margin="0,10,0,0">
            <TextBlock Text="💡 提示：勾選完畢後，可點 NVCleanstall 左下角「Save Settings」存成 .ini 檔供下次自動載入。"
                       Foreground="#AAAAAA" VerticalAlignment="Center"/>
            <Button Name="BtnClose" Content="關閉視窗 (Esc)" Width="120" Height="30" HorizontalAlignment="Right"
                    Background="#0E639C" Foreground="White" BorderThickness="0" FontWeight="Bold" Cursor="Hand"/>
        </DockPanel>
    </Grid>
</Window>
"@

    $reader = New-Object System.Xml.XmlNodeReader $xaml
    $window = [Windows.Markup.XamlReader]::Load($reader)

    $cReq  = "#4EC9B0" # 必勾
    $cRec  = "#569CD6" # 建議
    $cOpt  = "#DCDCAA" # 依需求
    $cSkip = "#808080" # 不勾
    $cWarn = "#F44747" # 勿勾

    $window.FindName("Grid1").ItemsSource = @(
        [PSCustomObject]@{ Name = "Display Driver (required)";          Tag = "必勾";   Color = $cReq;  Desc = "顯示卡核心驅動（系統強制必選）" }
        [PSCustomObject]@{ Name = "Legacy Control Panel";               Tag = "必勾";   Color = $cReq;  Desc = "傳統 NVIDIA 控制面板（解析度、更新率、G-SYNC 設定必備）" }
        [PSCustomObject]@{ Name = "HD Audio via HDMI";                  Tag = "依需求"; Color = $cOpt;  Desc = "HDMI / DP 數位音效驅動（螢幕有內建喇叭或接擴大機才需勾）" }
        [PSCustomObject]@{ Name = "Microsoft Visual C 2017 Runtimes";   Tag = "建議";   Color = $cRec;  Desc = "VC++ 2017 執行時期元件（驅動與遊戲基礎相依套件）" }
        [PSCustomObject]@{ Name = "PhysX";                              Tag = "建議";   Color = $cRec;  Desc = "物理運算引擎（玩 3D 遊戲建議勾選）" }
        [PSCustomObject]@{ Name = "USB-C Driver";                       Tag = "不勾";   Color = $cSkip; Desc = "顯卡 Type-C 介面驅動（僅少數 RTX 20 系列顯卡需要）" }
        [PSCustomObject]@{ Name = "FrameView SDK";                      Tag = "不勾";   Color = $cSkip; Desc = "幀率與功耗監控套件（評測軟體用，一般玩家免裝）" }
        [PSCustomObject]@{ Name = "Quadro View";                        Tag = "不勾";   Color = $cSkip; Desc = "專業繪圖卡桌面視窗分割工具（僅工作站顯卡適用）" }
        [PSCustomObject]@{ Name = "Virtual Audio";                      Tag = "不勾";   Color = $cSkip; Desc = "虛擬音訊裝置（一般使用者免裝）" }
        [PSCustomObject]@{ Name = "Telemetry";                          Tag = "勿勾";   Color = $cWarn; Desc = "遙測數據回傳元件（收集使用習慣，純淨安裝務必不勾）" }
        [PSCustomObject]@{ Name = "NV Platform Controllers";            Tag = "不勾";   Color = $cSkip; Desc = "筆電平台功耗控制器（桌機免勾）" }
        [PSCustomObject]@{ Name = "NVIDIA DLISR";                       Tag = "不勾";   Color = $cSkip; Desc = "深度學習影像超解析度 SDK 元件（一般遊戲不需要）" }
        [PSCustomObject]@{ Name = "NVIDIA App (及下方所有子項目)";      Tag = "不勾";   Color = $cSkip; Desc = "新版官方遊戲最佳化與錄影套件（包含 Container / ShadowPlay / Backend）" }
    )

    $window.FindName("Grid2").ItemsSource = @(
        [PSCustomObject]@{ Name = "Disable Installer Telemetry & Advertising"; Tag = "必勾";   Color = $cReq;  Desc = "停用安裝程式遙測與廣告畫面" }
        [PSCustomObject]@{ Name = "Unattended Express Installation";           Tag = "建議";   Color = $cRec;  Desc = "無人值守快速安裝（自動完成安裝流程）" }
        [PSCustomObject]@{ Name = "Perform a Clean Installation";              Tag = "建議";   Color = $cRec;  Desc = "執行全新安裝（清除舊版驅動設定檔與快取）" }
        [PSCustomObject]@{ Name = "Add Hardware Support";                      Tag = "不勾";   Color = $cSkip; Desc = "強制寫入硬體相容性 ID（魔改驅動或特殊筆電才用）" }
        [PSCustomObject]@{ Name = "Enable DLSS Indicator";                     Tag = "不勾";   Color = $cSkip; Desc = "遊戲內左下角顯示 DLSS 版本浮水印（除錯測試用）" }
        [PSCustomObject]@{ Name = "Disable Multiplane Overlay (MPO)";          Tag = "依需求"; Color = $cOpt;  Desc = "停用多平面重疊（若雙螢幕看網頁/影片會閃爍黑屏可勾選修復）" }
        [PSCustomObject]@{ Name = "Disable Ansel";                             Tag = "建議";   Color = $cRec;  Desc = "停用 Ansel 遊戲截圖功能（釋放熱鍵並減少背景掛載）" }
        [PSCustomObject]@{ Name = "Show Expert Tweaks";                        Tag = "建議";   Color = $cRec;  Desc = "展開進階專家微調選項（顯示下方第三區設定）" }
    )

    $window.FindName("Grid3").ItemsSource = @(
        [PSCustomObject]@{ Name = "Disable Driver Telemetry";                  Tag = "建議";   Color = $cRec;  Desc = "停用驅動程式背景遙測服務" }
        [PSCustomObject]@{ Name = "Disable NVIDIA Container";                  Tag = "勿勾";   Color = $cWarn; Desc = "⚠️ 勾選會導致「NVIDIA 控制面板」無法開啟，千萬別勾" }
        [PSCustomObject]@{ Name = "Disable NVIDIA HD Audio device sleep timer";Tag = "依需求"; Color = $cOpt;  Desc = "解決 HDMI 螢幕喇叭待機喚醒後前 1~2 秒沒聲音的問題" }
        [PSCustomObject]@{ Name = "Enable Message Signaled Interrupts";        Tag = "建議";   Color = $cRec;  Desc = "啟用 MSI 中斷模式（降低顯卡與 CPU 通訊延遲）" }
        [PSCustomObject]@{ Name = "Disable HDCP";                              Tag = "勿勾";   Color = $cWarn; Desc = "⚠️ 勾選會導致 Netflix、Disney+ 等串流平台無法看高畫質" }
        [PSCustomObject]@{ Name = "Apply NVENC Session Limit Patch";           Tag = "依需求"; Color = $cOpt;  Desc = "解除 NVENC 同時轉碼數量限制（多開直播或媒體伺服器轉碼用）" }
        [PSCustomObject]@{ Name = "Start external application";                Tag = "不勾";   Color = $cSkip; Desc = "安裝完成後自動執行自訂外部程式" }
    )

    $window.FindName("BtnClose").Add_Click({ $window.Close() })
    $window.Add_KeyDown({
        if ($_.Key -eq [System.Windows.Input.Key]::Escape) { $window.Close() }
    })

    [void]$window.ShowDialog()
}
# ==============================================================================
# core_menu.ps1 - W11Tool 主程式進入點與系統狀態儀表板 (v0.4.0)
# ==============================================================================

$ErrorActionPreference = "Stop"
$RootDir = if ($env:WIN_TOOL_ROOT) { $env:WIN_TOOL_ROOT } else { Split-Path -Parent $PSScriptRoot }


Invoke-SelfUpdateCheck -RootDir $RootDir -SilentIfLatest

$cfg = Get-WinToolConfig -RootDir $RootDir
$ver = Get-AppVersion -RootDir $RootDir
$Host.UI.RawUI.WindowTitle = "$($cfg.AppName) v$ver"

$mainMenuItems = @(
    @{ Key = "1";  Label = "線上工具庫";             Desc = "即時載入 MAS、Win11Debloat、CTT 等開源工具"; Action = { Show-OnlineToolsMenu -RootDir $RootDir }; NoPause = $true }
    @{ Key = "2";  Label = "系統調校與註冊表";       Desc = "傳統右鍵選單、終極效能電源與移除 Game Bar";   Action = { Show-TweaksMenu }; NoPause = $true }
    @{ Key = "3";  Label = "Office 部署與 KMS 啟動"; Desc = "自動下載 ODT 部署 Office 2024 / 365 與啟動";  Action = { Show-OfficeMenu -RootDir $RootDir }; NoPause = $true }
    @{ Key = "4";  Label = "常用工具安裝";           Desc = "WinGet 雙欄多選批次安裝與 NVCleanstall 對照";  Action = { Show-SoftwareInstallMenu -RootDir $RootDir }; NoPause = $true }
    @{ Key = "5";  Label = "GitHub 專案管理中心";    Desc = "追蹤、斷線續傳下載與部署免安裝開源工具";      Action = { Show-GitHubDownloadMenu -RootDir $RootDir }; NoPause = $true }
    @{ Key = "6";  Label = "系統硬體資訊";           Desc = "開啟 Windows 系統資訊 (msinfo32)";            Action = { Start-Process msinfo32 }; NoPause = $true }
    @{ Separator = $true }
    @{ Key = "99"; Label = "軟體更新";               Desc = "透過 WinGet 批次升級本機所有已安裝軟體";      Action = { Invoke-SystemSoftwareUpdate }; NoPause = $true }
)

$mainFooterItems = @(
    @{ Key = "0"; Label = "離開工具箱"; Action = { return "EXIT" }; NoPause = $true }
)

$renderMainDashboard = {
    $rtEnabled = Get-DefenderRealtimeState
    $rtState   = if ($rtEnabled) { "開" } else { "關" }
    $rtColor   = if ($rtEnabled) { "Green" } else { "Yellow" }

    $netOk    = Test-InternetConnection -Silent
    $netLabel = if ($netOk) { "已連線" } else { "離線" }
    $netColor = if ($netOk) { "Green" } else { "Red" }

    $sysSummary = Get-SystemSummary
    $div        = Get-LineDivider

    Write-Host " $($sysSummary.Line1)" -ForegroundColor Gray
    Write-Host " $($sysSummary.Line2)" -ForegroundColor Gray
    Write-Host -NoNewline " 網路: " -ForegroundColor Gray
    Write-Host -NoNewline $netLabel -ForegroundColor $netColor
    Write-Host -NoNewline " │ Windows 安全性即時保護：" -ForegroundColor Gray
    Write-Host -NoNewline $rtState -ForegroundColor $rtColor
    Write-Host "（按 R 切換）" -ForegroundColor Gray
    Write-Host $div -ForegroundColor DarkCyan
}

$mainCustomKeyHandler = {
    param($keyInfo)
    if ($keyInfo.Key -eq [System.ConsoleKey]::R) {
        Switch-DefenderRealtimeProtection
        Wait-UserPause -Message "<< 按 Enter 繼續 >>"
        return "REFRESH"
    }
    return $null
}

Invoke-CursorMenu `
    -Subtitle "" `
    -MenuItems $mainMenuItems `
    -FooterItems $mainFooterItems `
    -RenderHeaderExtra $renderMainDashboard `
    -CustomKeyHandler $mainCustomKeyHandler `
    -RootDir $RootDir
