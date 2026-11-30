# W11Tool v0.3.4 (Standalone PowerShell Edition)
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
    DefaultVer = "0.3.4"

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
        @{ Cat = "工具"; Name = "7-Zip";                        Id = "7zip.7zip";                               Src = "winget" }
        @{ Cat = "工具"; Name = "Wintoys";                      Id = "9P8LTPGCBZXD";                            Src = "msstore" }
        @{ Cat = "工具"; Name = "Microsoft PowerToys";          Id = "Microsoft.PowerToys";                     Src = "winget" }
        @{ Cat = "Google"; Name = "Chrome";                     Id = "Google.Chrome";                           Src = "winget" }
        @{ Cat = "Google"; Name = "Google Drive";               Id = "Google.GoogleDrive";                      Src = "winget" }
        @{ Cat = "Google"; Name = "Chrome Remote Desktop";      Id = "Google.ChromeRemoteDesktopHost";          Src = "winget" }
        @{ Cat = "網路"; Name = "Firefox";                      Id = "Mozilla.Firefox";                         Src = "winget" }
        @{ Cat = "網路"; Name = "AnyDesk";                      Id = "AnyDesk.AnyDesk";                         Src = "winget" }
        @{ Cat = "網路"; Name = "qBittorrent";                  Id = "qBittorrent.qBittorrent";                 Src = "winget" }
        @{ Cat = "通訊"; Name = "LINE";                         Id = "LINE.LINE";                               Src = "winget" }
        @{ Cat = "通訊"; Name = "Discord";                      Id = "Discord.Discord";                         Src = "winget" }
        @{ Cat = "遊戲"; Name = "Steam";                        Id = "Valve.Steam";                             Src = "winget" }
        @{ Cat = "編輯"; Name = "Notepad++";                    Id = "Notepad++.Notepad++";                     Src = "winget" }
        @{ Cat = "編輯"; Name = "Obsidian";                     Id = "Obsidian.Obsidian";                       Src = "winget" }
        @{ Cat = "編輯"; Name = "Stirling PDF";                 Id = "StirlingTools.StirlingPDF";               Src = "winget" }
        @{ Cat = "媒體"; Name = "VLC";                          Id = "VideoLAN.VLC";                            Src = "winget" }
        @{ Cat = "媒體"; Name = "PotPlayer";                    Id = "Daum.PotPlayer";                          Src = "winget" }
        @{ Cat = "媒體"; Name = "K-Lite Codec Pack Standard";   Id = "CodecGuide.K-LiteCodecPack.Standard";     Src = "winget" }
        @{ Cat = "媒體"; Name = "XnView MP";                    Id = "XnSoft.XnViewMP";                         Src = "winget" }
        @{ Cat = "驅動"; Name = "Logitech G HUB";               Id = "Logitech.GHUB";                           Src = "winget" }
        @{ Cat = "驅動"; Name = "Logitech Options+";            Id = "Logitech.OptionsPlus";                    Src = "winget" }
        @{ Cat = "驅動"; Name = "MSI Center";                   Id = "9NVMNJCR03XV";                            Src = "msstore" }
        @{ Cat = "驅動"; Name = "Razer Central";                Id = "Razer.RazerCentral";                      Src = "winget" }
        @{ Cat = "驅動"; Name = "Display Driver Uninstaller";   Id = "Wagnardsoft.DisplayDriverUninstaller";    Src = "winget" }
        @{ Cat = "驅動"; Name = "NVCleanstall";                 Id = "TechPowerUp.NVCleanstall";                Src = "winget" }
        @{ Cat = "監控"; Name = "CPU-Z";                        Id = "CPUID.CPU-Z";                             Src = "winget" }
        @{ Cat = "監控"; Name = "GPU-Z";                        Id = "TechPowerUp.GPU-Z";                       Src = "winget" }
        @{ Cat = "監控"; Name = "HWMonitor";                    Id = "CPUID.HWMonitor";                         Src = "winget" }
        @{ Cat = "監控"; Name = "CrystalDiskInfo";              Id = "CrystalMarkSOFTWARE.CrystalDiskInfo";     Src = "winget" }
        @{ Cat = "監控"; Name = "HWiNFO";                       Id = "REALiX.HWiNFO";                           Src = "winget" }
        @{ Cat = "美工"; Name = "GIMP";                         Id = "GIMP.GIMP.3";                             Src = "winget" }
        @{ Cat = "美工"; Name = "Krita";                        Id = "KDE.Krita";                               Src = "winget" }
        @{ Cat = "美工"; Name = "Inkscape";                     Id = "Inkscape.Inkscape";                       Src = "winget" }
        @{ Cat = "美工"; Name = "Paint.NET";                    Id = "dotPDN.PaintDotNet";                      Src = "winget" }
        @{ Cat = "美工"; Name = "Blender";                      Id = "BlenderFoundation.Blender";               Src = "winget" }
        @{ Cat = "元件"; Name = "Java Runtime Environment";     Id = "Oracle.JavaRuntimeEnvironment";           Src = "winget" }
        @{ Cat = "元件"; Name = "VC++ 2015-2022 (x64)";          Id = "Microsoft.VCRedist.2015+.x64";           Src = "winget" }
        @{ Cat = "元件"; Name = "VC++ 2015-2022 (x86)";          Id = "Microsoft.VCRedist.2015+.x86";           Src = "winget" }
        @{ Cat = "元件"; Name = ".NET 8 Desktop Runtime";        Id = "Microsoft.DotNet.DesktopRuntime.8";      Src = "winget" }
        @{ Cat = "元件"; Name = ".NET 9 Desktop Runtime";        Id = "Microsoft.DotNet.DesktopRuntime.9";      Src = "winget" }
        @{ Cat = "元件"; Name = ".NET 10 Desktop Runtime";       Id = "Microsoft.DotNet.DesktopRuntime.10";     Src = "winget" }
        @{ Cat = "內建"; Name = "Microsoft 小畫家";             Id = "9PCFS5B6T720";                             Src = "msstore" }
        @{ Cat = "內建"; Name = "Windows 小算盤";               Id = "9WZDNCRFHVN5";                             Src = "msstore" }
        @{ Cat = "內建"; Name = "Microsoft 相片";               Id = "9FZBMKLG03D3";                             Src = "msstore" }
        @{ Cat = "內建"; Name = "剪取工具";                     Id = "9MZ95KL8MR0L";                             Src = "msstore" }
        @{ Cat = "內建"; Name = "Windows 終端機";               Id = "9NBLGGH4MS6B";                             Src = "msstore" }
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
$global:WinToolVersion = "0.3.4"
$src_utils = [System.Text.Encoding]::UTF8.GetString([Convert]::FromBase64String("JGdsb2JhbDpQcm9ncmVzc1ByZWZlcmVuY2UgPSAnU2lsZW50bHlDb250aW51ZScNCltOZXQuU2VydmljZVBvaW50TWFuYWdlcl06OlNlY3VyaXR5UHJvdG9jb2wgPSBbTmV0LlNlY3VyaXR5UHJvdG9jb2xUeXBlXTo6VGxzMTIgLWJvciBbTmV0LlNlY3VyaXR5UHJvdG9jb2xUeXBlXTo6VGxzMTMNCg0KJHNjcmlwdDpOZXRDaGVja2VkICAgICAgPSAkZmFsc2UNCiRzY3JpcHQ6V2luR2V0Q2hlY2tlZCAgID0gJGZhbHNlDQokc2NyaXB0OlN5c1N1bW1hcnlDYWNoZSA9ICRudWxsDQokc2NyaXB0Okluc3RhbGxlZElkU2V0ICA9ICRudWxsDQoNCmZ1bmN0aW9uIEdldC1XaW5Ub29sQ29uZmlnIHsNCiAgICBwYXJhbShbc3RyaW5nXSRSb290RGlyID0gJGVudjpXSU5fVE9PTF9ST09UKQ0KICAgIGlmICgkZ2xvYmFsOldpblRvb2xDb25maWcpIHsgcmV0dXJuICRnbG9iYWw6V2luVG9vbENvbmZpZyB9DQogICAgJGdsb2JhbDpXaW5Ub29sQ29uZmlnID0gSW1wb3J0LVBvd2VyU2hlbGxEYXRhRmlsZSAoSm9pbi1QYXRoICRSb290RGlyICJfbW9kdWxlc1xjb25maWcucHNkMSIpDQogICAgcmV0dXJuICRnbG9iYWw6V2luVG9vbENvbmZpZw0KfQ0KDQpmdW5jdGlvbiBHZXQtQXBwVmVyc2lvbiB7DQogICAgcGFyYW0oW3N0cmluZ10kUm9vdERpciA9ICRlbnY6V0lOX1RPT0xfUk9PVCkNCiAgICBpZiAoJGdsb2JhbDpXaW5Ub29sVmVyc2lvbikgeyByZXR1cm4gJGdsb2JhbDpXaW5Ub29sVmVyc2lvbiB9DQoNCiAgICAkZm9sZGVyTmFtZSA9IGlmICgkUm9vdERpcikgeyBTcGxpdC1QYXRoICRSb290RGlyIC1MZWFmIH0gZWxzZSB7ICIiIH0NCiAgICBpZiAoJGZvbGRlck5hbWUgLW1hdGNoICcoW1xkXC5dKykkJykgew0KICAgICAgICAkZ2xvYmFsOldpblRvb2xWZXJzaW9uID0gJE1hdGNoZXNbMV0NCiAgICB9IGVsc2Ugew0KICAgICAgICAkY2ZnID0gR2V0LVdpblRvb2xDb25maWcgLVJvb3REaXIgJFJvb3REaXINCiAgICAgICAgJGdsb2JhbDpXaW5Ub29sVmVyc2lvbiA9IGlmICgkY2ZnLkRlZmF1bHRWZXIpIHsgJGNmZy5EZWZhdWx0VmVyIH0gZWxzZSB7ICIwLjAzIiB9DQogICAgfQ0KICAgIHJldHVybiAkZ2xvYmFsOldpblRvb2xWZXJzaW9uDQp9DQoNCmZ1bmN0aW9uIEdldC1TeXN0ZW1TdW1tYXJ5IHsNCiAgICBpZiAoJHNjcmlwdDpTeXNTdW1tYXJ5Q2FjaGUpIHsgcmV0dXJuICRzY3JpcHQ6U3lzU3VtbWFyeUNhY2hlIH0NCg0KICAgIHRyeSB7DQogICAgICAgICRvc0luZm8gID0gR2V0LUl0ZW1Qcm9wZXJ0eSAiSEtMTTpcU09GVFdBUkVcTWljcm9zb2Z0XFdpbmRvd3MgTlRcQ3VycmVudFZlcnNpb24iIC1FcnJvckFjdGlvbiBTaWxlbnRseUNvbnRpbnVlDQogICAgICAgICRlZGl0aW9uID0gKCRvc0luZm8uUHJvZHVjdE5hbWUgLXJlcGxhY2UgJ1dpbmRvd3MgJywgJ1dpbicgLXJlcGxhY2UgJ0VudGVycHJpc2UnLCAnRW50JyAtcmVwbGFjZSAnUHJvZmVzc2lvbmFsJywgJ1BybycpDQogICAgICAgIGlmICgkb3NJbmZvLkN1cnJlbnRCdWlsZE51bWJlciAtZ2UgMjIwMDApIHsgJGVkaXRpb24gPSAkZWRpdGlvbiAtcmVwbGFjZSAnV2luMTAnLCAnV2luMTEnIH0NCiAgICAgICAgJGRpc3BWZXIgPSBpZiAoJG9zSW5mby5EaXNwbGF5VmVyc2lvbikgeyAkb3NJbmZvLkRpc3BsYXlWZXJzaW9uIH0gZWxzZSB7ICIiIH0NCiAgICAgICAgJGJ1aWxkICAgPSAkb3NJbmZvLkN1cnJlbnRCdWlsZE51bWJlcg0KDQogICAgICAgICRjcHVSYXcgID0gKEdldC1DaW1JbnN0YW5jZSBXaW4zMl9Qcm9jZXNzb3IgLUVycm9yQWN0aW9uIFNpbGVudGx5Q29udGludWUgfCBTZWxlY3QtT2JqZWN0IC1GaXJzdCAxKS5OYW1lDQogICAgICAgICRjcHVOYW1lID0gKCRjcHVSYXcgLXJlcGxhY2UgJ1woUlwpfFwoVE1cKXxDUFV8UHJvY2Vzc29yfEAuKnx3aXRoIFJhZGVvbi4qfFxkKy1Db3JlJywgJycgLXJlcGxhY2UgJ1xzKycsICcgJykuVHJpbSgpDQogICAgICAgIGlmICgkY3B1TmFtZS5MZW5ndGggLWd0IDMwKSB7ICRjcHVOYW1lID0gJGNwdU5hbWUuU3Vic3RyaW5nKDAsIDMwKS5UcmltKCkgfQ0KDQogICAgICAgICMg6K6A5Y+W5Li75qmf5p2/5bug54mM6IiH5Z6L6Jmf77yM5Lim57K+57Ch5bi46KaLIE9FTSDlu6DniYzlhajlkI0NCiAgICAgICAgJG1iSW5mbyA9IEdldC1DaW1JbnN0YW5jZSBXaW4zMl9CYXNlQm9hcmQgLUVycm9yQWN0aW9uIFNpbGVudGx5Q29udGludWUgfCBTZWxlY3QtT2JqZWN0IC1GaXJzdCAxDQogICAgICAgICRtZmdSYXcgPSBpZiAoJG1iSW5mby5NYW51ZmFjdHVyZXIpIHsgJG1iSW5mby5NYW51ZmFjdHVyZXIuVHJpbSgpIH0gZWxzZSB7ICIiIH0NCiAgICAgICAgJG1mZyA9IHN3aXRjaCAtUmVnZXggKCRtZmdSYXcpIHsNCiAgICAgICAgICAgICdBU1VTVGVLJyAgICB7ICdBU1VTJzsgYnJlYWsgfQ0KICAgICAgICAgICAgJ01pY3JvLVN0YXInIHsgJ01TSSc7IGJyZWFrIH0NCiAgICAgICAgICAgICdHaWdhYnl0ZScgICB7ICdHaWdhYnl0ZSc7IGJyZWFrIH0NCiAgICAgICAgICAgICdBU1JvY2snICAgICB7ICdBU1JvY2snOyBicmVhayB9DQogICAgICAgICAgICAnQklPU1RBUicgICAgeyAnQklPU1RBUic7IGJyZWFrIH0NCiAgICAgICAgICAgICdDb2xvcmZ1bCcgICB7ICdDb2xvcmZ1bCc7IGJyZWFrIH0NCiAgICAgICAgICAgICdEZWxsJyAgICAgICB7ICdEZWxsJzsgYnJlYWsgfQ0KICAgICAgICAgICAgJ0hld2xldHR8SFAnIHsgJ0hQJzsgYnJlYWsgfQ0KICAgICAgICAgICAgJ0xlbm92bycgICAgIHsgJ0xlbm92byc7IGJyZWFrIH0NCiAgICAgICAgICAgICdBY2VyJyAgICAgICB7ICdBY2VyJzsgYnJlYWsgfQ0KICAgICAgICAgICAgZGVmYXVsdCAgICAgIHsgKCRtZmdSYXcgLXJlcGxhY2UgJ1RvIGJlIGZpbGxlZCBieSBPXC5FXC5NXC58RGVmYXVsdCBzdHJpbmd8U3lzdGVtIG1hbnVmYWN0dXJlcicsICcnKS5UcmltKCkgfQ0KICAgICAgICB9DQoNCiAgICAgICAgJHByb2RSYXcgPSBpZiAoJG1iSW5mby5Qcm9kdWN0KSB7ICRtYkluZm8uUHJvZHVjdCB9IGVsc2UgeyAi5pyq55+l5Z6L6JmfIiB9DQogICAgICAgICRwcm9kICAgID0gKCRwcm9kUmF3IC1yZXBsYWNlICdUbyBiZSBmaWxsZWQgYnkgT1wuRVwuTVwufERlZmF1bHQgc3RyaW5nfFN5c3RlbSBQcm9kdWN0IE5hbWUnLCAn5pyq55+l5Z6L6JmfJyAtcmVwbGFjZSAnXHMrJywgJyAnKS5UcmltKCkNCg0KICAgICAgICAjIOiLpeW7oOeJjOWtmOWcqOS4lOWei+iZn+mWi+mgreWwmuacquWMheWQq+ipsuW7oOeJjO+8iOWmgiBBU1VTIC8gUk9HIC8gVFVG77yJ77yM5YmH6Ieq5YuV6KOc5LiK5bug54mM5YmN57a0DQogICAgICAgICRtYk5hbWUgPSBpZiAoJG1mZyAtYW5kICRwcm9kIC1uZSAi5pyq55+l5Z6L6JmfIiAtYW5kICRwcm9kIC1ub3RtYXRjaCAiXigkbWZnfFJPR3xUVUZ8TUFHfE1QR3xNRUd8UFJPKVxiIikgew0KICAgICAgICAgICAgIiRtZmcgJHByb2QiDQogICAgICAgIH0gZWxzZSB7DQogICAgICAgICAgICAkcHJvZA0KICAgICAgICB9DQogICAgICAgIGlmICgkbWJOYW1lLkxlbmd0aCAtZ3QgMjgpIHsgJG1iTmFtZSA9ICRtYk5hbWUuU3Vic3RyaW5nKDAsIDI4KS5UcmltKCkgfQ0KDQogICAgICAgICRyYW1CeXRlcyA9IChHZXQtQ2ltSW5zdGFuY2UgV2luMzJfQ29tcHV0ZXJTeXN0ZW0gLUVycm9yQWN0aW9uIFNpbGVudGx5Q29udGludWUpLlRvdGFsUGh5c2ljYWxNZW1vcnkNCiAgICAgICAgJHJhbUdCICAgID0gaWYgKCRyYW1CeXRlcykgeyBbTWF0aF06OlJvdW5kKCRyYW1CeXRlcyAvIDFHQikgfSBlbHNlIHsgMCB9DQoNCiAgICAgICAgJHNjcmlwdDpTeXNTdW1tYXJ5Q2FjaGUgPSBAew0KICAgICAgICAgICAgTGluZTEgPSAiQ1BVOiAkY3B1TmFtZSDilIIgTUI6ICRtYk5hbWUg4pSCIFJBTTogJHtyYW1HQn1HQiINCiAgICAgICAgICAgIExpbmUyID0gIk9TOiAkZWRpdGlvbiAkZGlzcFZlciAoJGJ1aWxkKSINCiAgICAgICAgfQ0KICAgIH0gY2F0Y2ggew0KICAgICAgICAkc2NyaXB0OlN5c1N1bW1hcnlDYWNoZSA9IEB7DQogICAgICAgICAgICBMaW5lMSA9ICJDUFU6IOacquefpSDilIIgTUI6IOacquefpSDilIIgUkFNOiDmnKrnn6UiDQogICAgICAgICAgICBMaW5lMiA9ICJPUzogV2luZG93cyAxMSINCiAgICAgICAgfQ0KICAgIH0NCiAgICByZXR1cm4gJHNjcmlwdDpTeXNTdW1tYXJ5Q2FjaGUNCn0NCg0KZnVuY3Rpb24gUmVzb2x2ZS1NdWx0aVNlbGVjdGlvbiB7DQogICAgcGFyYW0oDQogICAgICAgIFtzdHJpbmddJElucHV0U3RyLA0KICAgICAgICBbaW50XSRNYXhDb3VudA0KICAgICkNCiAgICBbU3lzdGVtLkNvbGxlY3Rpb25zLkdlbmVyaWMuTGlzdFtpbnRdXSRzZWxlY3RlZCA9IFtTeXN0ZW0uQ29sbGVjdGlvbnMuR2VuZXJpYy5MaXN0W2ludF1dOjpuZXcoKQ0KICAgIGlmIChbc3RyaW5nXTo6SXNOdWxsT3JXaGl0ZVNwYWNlKCRJbnB1dFN0cikgLW9yICRNYXhDb3VudCAtbGUgMCkgew0KICAgICAgICByZXR1cm4gW2ludFtdXUAoKQ0KICAgIH0NCg0KICAgICR0b2tlbnMgPSAkSW5wdXRTdHIgLXNwbGl0ICdbLFxzXSsnIHwgV2hlcmUtT2JqZWN0IHsgJF8gLW5lICIiIH0NCg0KICAgIGZvcmVhY2ggKCR0IGluICR0b2tlbnMpIHsNCiAgICAgICAgaWYgKCR0IC1tYXRjaCAnXihcZCspLShcZCspJCcpIHsNCiAgICAgICAgICAgICRzdGFydCA9IFtpbnRdJE1hdGNoZXNbMV0NCiAgICAgICAgICAgICRlbmQgICA9IFtpbnRdJE1hdGNoZXNbMl0NCiAgICAgICAgICAgIGlmICgkc3RhcnQgLWxlICRlbmQpIHsNCiAgICAgICAgICAgICAgICBmb3IgKCRuID0gJHN0YXJ0OyAkbiAtbGUgJGVuZDsgJG4rKykgew0KICAgICAgICAgICAgICAgICAgICBpZiAoJG4gLWdlIDEgLWFuZCAkbiAtbGUgJE1heENvdW50IC1hbmQgLW5vdCAkc2VsZWN0ZWQuQ29udGFpbnMoJG4pKSB7DQogICAgICAgICAgICAgICAgICAgICAgICBbdm9pZF0kc2VsZWN0ZWQuQWRkKCRuKQ0KICAgICAgICAgICAgICAgICAgICB9DQogICAgICAgICAgICAgICAgfQ0KICAgICAgICAgICAgfQ0KICAgICAgICB9IGVsc2VpZiAoJHQgLW1hdGNoICdeXGQrJCcpIHsNCiAgICAgICAgICAgICRuID0gW2ludF0kdA0KICAgICAgICAgICAgaWYgKCRuIC1nZSAxIC1hbmQgJG4gLWxlICRNYXhDb3VudCAtYW5kIC1ub3QgJHNlbGVjdGVkLkNvbnRhaW5zKCRuKSkgew0KICAgICAgICAgICAgICAgIFt2b2lkXSRzZWxlY3RlZC5BZGQoJG4pDQogICAgICAgICAgICB9DQogICAgICAgIH0NCiAgICB9DQogICAgcmV0dXJuIFtpbnRbXV0kc2VsZWN0ZWQuVG9BcnJheSgpDQp9DQoNCmZ1bmN0aW9uIFRlc3QtSW50ZXJuZXRDb25uZWN0aW9uIHsNCiAgICBwYXJhbShbc3dpdGNoXSRTaWxlbnQpDQogICAgaWYgKCRzY3JpcHQ6TmV0Q2hlY2tlZCkgeyByZXR1cm4gJHRydWUgfQ0KDQogICAgJGVuZHBvaW50cyA9IEAoDQogICAgICAgIEB7IEhvc3QgPSAiMS4xLjEuMSI7IFBvcnQgPSA0NDMgfSwNCiAgICAgICAgQHsgSG9zdCA9ICI4LjguOC44IjsgUG9ydCA9IDUzIH0sDQogICAgICAgIEB7IEhvc3QgPSAiMjIzLjUuNS41IjsgUG9ydCA9IDUzIH0NCiAgICApDQoNCiAgICBmb3JlYWNoICgkZXAgaW4gJGVuZHBvaW50cykgew0KICAgICAgICAkdGNwID0gTmV3LU9iamVjdCBTeXN0ZW0uTmV0LlNvY2tldHMuVGNwQ2xpZW50DQogICAgICAgIHRyeSB7DQogICAgICAgICAgICAkaWFyID0gJHRjcC5CZWdpbkNvbm5lY3QoJGVwLkhvc3QsICRlcC5Qb3J0LCAkbnVsbCwgJG51bGwpDQogICAgICAgICAgICBpZiAoJGlhci5Bc3luY1dhaXRIYW5kbGUuV2FpdE9uZSgxMjAwLCAkZmFsc2UpIC1hbmQgJHRjcC5Db25uZWN0ZWQpIHsNCiAgICAgICAgICAgICAgICAkdGNwLkVuZENvbm5lY3QoJGlhcikNCiAgICAgICAgICAgICAgICAkc2NyaXB0Ok5ldENoZWNrZWQgPSAkdHJ1ZQ0KICAgICAgICAgICAgICAgIHJldHVybiAkdHJ1ZQ0KICAgICAgICAgICAgfQ0KICAgICAgICB9IGNhdGNoIHsNCiAgICAgICAgICAgICMg5ZiX6Kmm5LiL5LiA5YCL56+A6bueDQogICAgICAgIH0gZmluYWxseSB7DQogICAgICAgICAgICAkdGNwLkNsb3NlKCkNCiAgICAgICAgfQ0KICAgIH0NCg0KICAgIGlmICgtbm90ICRTaWxlbnQpIHsNCiAgICAgICAgV3JpdGUtSG9zdCAiYG5bRVJSXSDnhKHms5XpgKPnt5roh7PntrLpmpvntrLot6/vvIzoq4vmqqLmn6XntrLot6/oqK3lrprjgIIiIC1Gb3JlZ3JvdW5kQ29sb3IgUmVkDQogICAgICAgIFdhaXQtVXNlclBhdXNlIC1NZXNzYWdlICI8PCDmjIkgRW50ZXIg57m857qMID4+Ig0KICAgIH0NCiAgICByZXR1cm4gJGZhbHNlDQp9DQoNCmZ1bmN0aW9uIENvbmZpcm0tV2luR2V0UmVhZHkgew0KICAgIGlmICgkc2NyaXB0OldpbkdldENoZWNrZWQpIHsgcmV0dXJuICR0cnVlIH0NCiAgICBXcml0ZS1Ib3N0ICJbSU5GT10g6amX6K2JIFdpbkdldCDlpZfku7bnrqHnkIblk6EuLi4iIC1Gb3JlZ3JvdW5kQ29sb3IgRGFya0dyYXkNCg0KICAgICR3ZyA9IEdldC1Db21tYW5kIHdpbmdldCAtRXJyb3JBY3Rpb24gU2lsZW50bHlDb250aW51ZQ0KICAgIGlmICgtbm90ICR3Zykgew0KICAgICAgICBXcml0ZS1Ib3N0ICJbRklYXSDlmJfoqabph43mlrDoqLvlhoogQXBwIEluc3RhbGxlci4uLiIgLUZvcmVncm91bmRDb2xvciBZZWxsb3cNCiAgICAgICAgR2V0LUFwcHhQYWNrYWdlIC1BbGxVc2VycyBNaWNyb3NvZnQuRGVza3RvcEFwcEluc3RhbGxlciB8IEZvckVhY2gtT2JqZWN0IHsNCiAgICAgICAgICAgIEFkZC1BcHB4UGFja2FnZSAtRGlzYWJsZURldmVsb3BtZW50TW9kZSAtUmVnaXN0ZXIgKEpvaW4tUGF0aCAkXy5JbnN0YWxsTG9jYXRpb24gIkFwcFhNYW5pZmVzdC54bWwiKSAtRXJyb3JBY3Rpb24gU2lsZW50bHlDb250aW51ZQ0KICAgICAgICB9DQogICAgICAgIFN0YXJ0LVNsZWVwIC1TZWNvbmRzIDINCiAgICAgICAgJHdnID0gR2V0LUNvbW1hbmQgd2luZ2V0IC1FcnJvckFjdGlvbiBTaWxlbnRseUNvbnRpbnVlDQogICAgfQ0KDQogICAgaWYgKC1ub3QgJHdnKSB7DQogICAgICAgIFdyaXRlLUhvc3QgIltFUlJdIFdpbkdldCDnhKHms5Xkvb/nlKjvvIzoq4voh7MgTWljcm9zb2Z0IFN0b3JlIOabtOaWsOOAjOaHieeUqOeoi+W8j+Wuieijneeoi+W8jyAoQXBwIEluc3RhbGxlcinjgI3jgIIiIC1Gb3JlZ3JvdW5kQ29sb3IgUmVkDQogICAgICAgIFdhaXQtVXNlclBhdXNlIC1NZXNzYWdlICI8PCDmjIkgRW50ZXIg57m857qMID4+Ig0KICAgICAgICByZXR1cm4gJGZhbHNlDQogICAgfQ0KDQogICAgd2luZ2V0IHNvdXJjZSBsaXN0ID4kbnVsbCAyPiYxDQogICAgaWYgKCRMQVNURVhJVENPREUgLW5lIDApIHsNCiAgICAgICAgV3JpdGUtSG9zdCAiW0ZJWF0g6YeN572u5Lim5pu05pawIFdpbkdldCDkvobmupAuLi4iIC1Gb3JlZ3JvdW5kQ29sb3IgWWVsbG93DQogICAgICAgIHdpbmdldCBzb3VyY2UgcmVzZXQgLS1mb3JjZSA+JG51bGwgMj4mMQ0KICAgICAgICB3aW5nZXQgc291cmNlIHVwZGF0ZSA+JG51bGwgMj4mMQ0KICAgIH0NCg0KICAgICRzY3JpcHQ6V2luR2V0Q2hlY2tlZCA9ICR0cnVlDQogICAgcmV0dXJuICR0cnVlDQp9DQoNCmZ1bmN0aW9uIEdldC1JbnN0YWxsZWRXaW5HZXRJZHMgew0KICAgIHBhcmFtKFtzd2l0Y2hdJEZvcmNlUmVmcmVzaCkNCiAgICBpZiAoJHNjcmlwdDpJbnN0YWxsZWRJZFNldCAtYW5kIC1ub3QgJEZvcmNlUmVmcmVzaCkgew0KICAgICAgICByZXR1cm4gJHNjcmlwdDpJbnN0YWxsZWRJZFNldA0KICAgIH0NCg0KICAgICRzZXQgPSBbU3lzdGVtLkNvbGxlY3Rpb25zLkdlbmVyaWMuSGFzaFNldFtzdHJpbmddXTo6bmV3KFtTeXN0ZW0uU3RyaW5nQ29tcGFyZXJdOjpPcmRpbmFsSWdub3JlQ2FzZSkNCiAgICB0cnkgew0KICAgICAgICAkcmF3TGlzdCA9IHdpbmdldCBsaXN0IC0tYWNjZXB0LXNvdXJjZS1hZ3JlZW1lbnRzIDI+JG51bGwNCiAgICAgICAgZm9yZWFjaCAoJGxpbmUgaW4gJHJhd0xpc3QpIHsNCiAgICAgICAgICAgICMg5pO35Y+W5qiZ5rqW5aWX5Lu2IElEICjljIXlkKvpu57omZ/lpoIgVmFsdmUuU3RlYW0g5oiWIDEyIOeivOiLseaVuCBNU1N0b3JlIElEIOWmgiA5UDhMVFBHQ0JaWEQpDQogICAgICAgICAgICBpZiAoJGxpbmUgLW1hdGNoICdccyhbQS1aYS16MC05XC1cK10rKD86XC5bQS1aYS16MC05XC1cK10rKSt8OVtBLVowLTldezExfSlccycpIHsNCiAgICAgICAgICAgICAgICBbdm9pZF0kc2V0LkFkZCgkTWF0Y2hlc1sxXSkNCiAgICAgICAgICAgIH0NCiAgICAgICAgfQ0KICAgIH0gY2F0Y2ggew0KICAgICAgICAjIOW/veeVpeaOg+aPj+eVsOW4uO+8jOWbnuWCs+epuumbhuWQiOS4jeW9semfv+Wuieijnea1geeoiw0KICAgIH0NCiAgICAkc2NyaXB0Okluc3RhbGxlZElkU2V0ID0gJHNldA0KICAgIHJldHVybiAkc2V0DQp9DQoNCmZ1bmN0aW9uIFNldC1SZWdpc3RyeVZhbHVlIHsNCiAgICBwYXJhbSgNCiAgICAgICAgW3N0cmluZ10kUGF0aCwNCiAgICAgICAgW3N0cmluZ10kTmFtZSwNCiAgICAgICAgW29iamVjdF0kVmFsdWUsDQogICAgICAgIFtzdHJpbmddJFR5cGUgPSAiRFdvcmQiDQogICAgKQ0KICAgIGlmICgtbm90IChUZXN0LVBhdGggJFBhdGgpKSB7DQogICAgICAgIE5ldy1JdGVtIC1QYXRoICRQYXRoIC1Gb3JjZSB8IE91dC1OdWxsDQogICAgfQ0KICAgIE5ldy1JdGVtUHJvcGVydHkgLVBhdGggJFBhdGggLU5hbWUgJE5hbWUgLVZhbHVlICRWYWx1ZSAtUHJvcGVydHlUeXBlICRUeXBlIC1Gb3JjZSB8IE91dC1OdWxsDQp9DQo="))
New-Module -Name "WinToolUtils" -ScriptBlock ([ScriptBlock]::Create($src_utils)) | Import-Module -Force
$src_ui = [System.Text.Encoding]::UTF8.GetString([Convert]::FromBase64String("JGdsb2JhbDpXaW5Ub29sV2lkdGggPSAxMDANCg0KZnVuY3Rpb24gR2V0LUxpbmVEaXZpZGVyIHsNCiAgICBwYXJhbShbc3RyaW5nXSRDaGFyID0gIuKUgCIpDQogICAgcmV0dXJuICgkQ2hhciAqICRnbG9iYWw6V2luVG9vbFdpZHRoKQ0KfQ0KDQpmdW5jdGlvbiBHZXQtVmlzdWFsV2lkdGggew0KICAgIHBhcmFtKFtzdHJpbmddJFRleHQpDQogICAgaWYgKFtzdHJpbmddOjpJc051bGxPckVtcHR5KCRUZXh0KSkgeyByZXR1cm4gMCB9DQogICAgJHZpc1dpZHRoID0gMA0KICAgIGZvcmVhY2ggKCRjaGFyIGluICRUZXh0LlRvQ2hhckFycmF5KCkpIHsNCiAgICAgICAgJGNvZGUgPSBbaW50XSRjaGFyDQogICAgICAgICMg5bi46KaLIEJveCBEcmF3aW5nICgweDI1MDAtMHgyNTdGKSDoiIfllq7lr6zmqJnpu54gKOWmgiDigLogMHgyMDNBKSDoppbngrogMSDmoLzvvJtDSksg6IiH5YWo5b2i56ym6Jmf6KaW54K6IDIg5qC8DQogICAgICAgIGlmICgoJGNvZGUgLWdlIDB4MTEwMCAtYW5kICRjb2RlIC1sZSAweEZGRUYpIC1vciAoJGNvZGUgLWdlIDB4MkU4MCAtYW5kICRjb2RlIC1sZSAweDlGRkYpKSB7DQogICAgICAgICAgICAkdmlzV2lkdGggKz0gMg0KICAgICAgICB9IGVsc2Ugew0KICAgICAgICAgICAgJHZpc1dpZHRoICs9IDENCiAgICAgICAgfQ0KICAgIH0NCiAgICByZXR1cm4gJHZpc1dpZHRoDQp9DQoNCmZ1bmN0aW9uIEZvcm1hdC1QYWRSaWdodCB7DQogICAgcGFyYW0oW3N0cmluZ10kVGV4dCwgW2ludF0kV2lkdGgpDQogICAgJHZpc1dpZHRoID0gR2V0LVZpc3VhbFdpZHRoIC1UZXh0ICRUZXh0DQogICAgJHBhZCA9IFtNYXRoXTo6TWF4KDAsICRXaWR0aCAtICR2aXNXaWR0aCkNCiAgICByZXR1cm4gJFRleHQgKyAoIiAiICogJHBhZCkNCn0NCg0KZnVuY3Rpb24gV3JpdGUtU3RhdHVzIHsNCiAgICBwYXJhbSgNCiAgICAgICAgW1ZhbGlkYXRlU2V0KCJJTkZPIiwgIk9LIiwgIldBUk4iLCAiRVJSIiwgIlNURVAiKV0NCiAgICAgICAgW3N0cmluZ10kTGV2ZWwgPSAiSU5GTyIsDQogICAgICAgIFtzdHJpbmddJE1lc3NhZ2UNCiAgICApDQogICAgJGNvbG9yTWFwID0gQHsNCiAgICAgICAgIklORk8iID0gIkN5YW4iDQogICAgICAgICJPSyIgICA9ICJHcmVlbiINCiAgICAgICAgIldBUk4iID0gIlllbGxvdyINCiAgICAgICAgIkVSUiIgID0gIlJlZCINCiAgICAgICAgIlNURVAiID0gIk1hZ2VudGEiDQogICAgfQ0KICAgIFdyaXRlLUhvc3QgIlskTGV2ZWxdICIgLU5vTmV3bGluZSAtRm9yZWdyb3VuZENvbG9yICRjb2xvck1hcFskTGV2ZWxdDQogICAgV3JpdGUtSG9zdCAkTWVzc2FnZQ0KfQ0KDQpmdW5jdGlvbiBTaG93LUhlYWRlciB7DQogICAgcGFyYW0oDQogICAgICAgIFtzdHJpbmddJFN1YnRpdGxlID0gIiIsDQogICAgICAgIFtzdHJpbmddJFJvb3REaXIgPSAkZW52OldJTl9UT09MX1JPT1QNCiAgICApDQogICAgQ2xlYXItSG9zdA0KICAgICRjZmcgPSBHZXQtV2luVG9vbENvbmZpZyAtUm9vdERpciAkUm9vdERpcg0KICAgICR2ZXIgPSBHZXQtQXBwVmVyc2lvbiAtUm9vdERpciAkUm9vdERpcg0KICAgICRkaXYgPSBHZXQtTGluZURpdmlkZXINCg0KICAgIFdyaXRlLUhvc3QgJGRpdiAtRm9yZWdyb3VuZENvbG9yIERhcmtDeWFuDQogICAgJGJhc2VUaXRsZSA9ICIgJCgkY2ZnLkFwcE5hbWUpIHYkdmVyIg0KICAgICR0aXRsZSA9IGlmICgkU3VidGl0bGUpIHsgIiRiYXNlVGl0bGUgIOKAuiAgJFN1YnRpdGxlIiB9IGVsc2UgeyAkYmFzZVRpdGxlIH0NCiAgICBXcml0ZS1Ib3N0ICR0aXRsZSAtRm9yZWdyb3VuZENvbG9yIEN5YW4NCiAgICBXcml0ZS1Ib3N0ICRkaXYgLUZvcmVncm91bmRDb2xvciBEYXJrQ3lhbg0KfQ0KDQpmdW5jdGlvbiBTaG93LUZvb3RlciB7DQogICAgcGFyYW0oW3N0cmluZ10kSGludFRleHQgPSAiIFsgMF0g6L+U5Zue5Li76YG45ZauIikNCiAgICAkZGl2ID0gR2V0LUxpbmVEaXZpZGVyDQogICAgaWYgKCRIaW50VGV4dCkgew0KICAgICAgICBXcml0ZS1Ib3N0ICRkaXYgLUZvcmVncm91bmRDb2xvciBEYXJrQ3lhbg0KICAgICAgICBXcml0ZS1Ib3N0ICRIaW50VGV4dA0KICAgIH0NCiAgICBXcml0ZS1Ib3N0ICRkaXYgLUZvcmVncm91bmRDb2xvciBEYXJrQ3lhbg0KfQ0KDQpmdW5jdGlvbiBTaG93LVR3b0NvbHVtbkdyaWQgew0KICAgIHBhcmFtKA0KICAgICAgICBbYXJyYXldJEl0ZW1zLA0KICAgICAgICBbc2NyaXB0YmxvY2tdJEZvcm1hdExhYmVsLA0KICAgICAgICBbc2NyaXB0YmxvY2tdJEdldFRhZyA9ICRudWxsDQogICAgKQ0KICAgICRjb2xXaWR0aCA9IFtNYXRoXTo6Rmxvb3IoKCRnbG9iYWw6V2luVG9vbFdpZHRoIC0gMykgLyAyKQ0KICAgICRoYWxmICAgICA9IFtNYXRoXTo6Q2VpbGluZygkSXRlbXMuQ291bnQgLyAyKQ0KDQogICAgZm9yICgkaSA9IDA7ICRpIC1sdCAkaGFsZjsgJGkrKykgew0KICAgICAgICAkbGVmdElkeCAgPSAkaSArIDENCiAgICAgICAgJGxlZnRUZXh0ID0gJiAkRm9ybWF0TGFiZWwgJEl0ZW1zWyRpXSAkbGVmdElkeA0KICAgICAgICAkbGVmdFRhZyAgPSBpZiAoJEdldFRhZykgeyAmICRHZXRUYWcgJEl0ZW1zWyRpXSB9IGVsc2UgeyAiIiB9DQogICAgICAgICRsZWZ0QmFzZSA9ICIgW3swLDJ9XSB7MX0iIC1mICRsZWZ0SWR4LCAkbGVmdFRleHQNCg0KICAgICAgICBpZiAoJGxlZnRUYWcpIHsNCiAgICAgICAgICAgICR0YWdTcGFjZSA9IFtNYXRoXTo6TWF4KDEsICRjb2xXaWR0aCAtIChHZXQtVmlzdWFsV2lkdGggJGxlZnRCYXNlKSAtIChHZXQtVmlzdWFsV2lkdGggJGxlZnRUYWcpKQ0KICAgICAgICAgICAgV3JpdGUtSG9zdCAtTm9OZXdsaW5lICRsZWZ0QmFzZQ0KICAgICAgICAgICAgV3JpdGUtSG9zdCAtTm9OZXdsaW5lICgiICIgKiAkdGFnU3BhY2UpDQogICAgICAgICAgICBXcml0ZS1Ib3N0IC1Ob05ld2xpbmUgJGxlZnRUYWcgLUZvcmVncm91bmRDb2xvciBHcmVlbg0KICAgICAgICB9IGVsc2Ugew0KICAgICAgICAgICAgV3JpdGUtSG9zdCAtTm9OZXdsaW5lIChGb3JtYXQtUGFkUmlnaHQgJGxlZnRCYXNlICRjb2xXaWR0aCkNCiAgICAgICAgfQ0KDQogICAgICAgICRyaWdodElkeCA9ICRpICsgJGhhbGYgKyAxDQogICAgICAgIGlmICgkcmlnaHRJZHggLWxlICRJdGVtcy5Db3VudCkgew0KICAgICAgICAgICAgV3JpdGUtSG9zdCAtTm9OZXdsaW5lICIg4pSCICIgLUZvcmVncm91bmRDb2xvciBEYXJrR3JheQ0KICAgICAgICAgICAgJHJpZ2h0VGV4dCA9ICYgJEZvcm1hdExhYmVsICRJdGVtc1skcmlnaHRJZHggLSAxXSAkcmlnaHRJZHgNCiAgICAgICAgICAgICRyaWdodFRhZyAgPSBpZiAoJEdldFRhZykgeyAmICRHZXRUYWcgJEl0ZW1zWyRyaWdodElkeCAtIDFdIH0gZWxzZSB7ICIiIH0NCiAgICAgICAgICAgICRyaWdodEJhc2UgPSAiIFt7MCwyfV0gezF9IiAtZiAkcmlnaHRJZHgsICRyaWdodFRleHQNCg0KICAgICAgICAgICAgaWYgKCRyaWdodFRhZykgew0KICAgICAgICAgICAgICAgICRyVGFnU3BhY2UgPSBbTWF0aF06Ok1heCgxLCAkY29sV2lkdGggLSAoR2V0LVZpc3VhbFdpZHRoICRyaWdodEJhc2UpIC0gKEdldC1WaXN1YWxXaWR0aCAkcmlnaHRUYWcpKQ0KICAgICAgICAgICAgICAgIFdyaXRlLUhvc3QgLU5vTmV3bGluZSAkcmlnaHRCYXNlDQogICAgICAgICAgICAgICAgV3JpdGUtSG9zdCAtTm9OZXdsaW5lICgiICIgKiAkclRhZ1NwYWNlKQ0KICAgICAgICAgICAgICAgIFdyaXRlLUhvc3QgJHJpZ2h0VGFnIC1Gb3JlZ3JvdW5kQ29sb3IgR3JlZW4NCiAgICAgICAgICAgIH0gZWxzZSB7DQogICAgICAgICAgICAgICAgV3JpdGUtSG9zdCAkcmlnaHRCYXNlDQogICAgICAgICAgICB9DQogICAgICAgIH0gZWxzZSB7DQogICAgICAgICAgICBXcml0ZS1Ib3N0ICIiDQogICAgICAgIH0NCiAgICB9DQp9DQoNCiMg6YCa55So6LOH5paZ6amF5YuV6YG45Zau5byV5pOODQpmdW5jdGlvbiBJbnZva2UtTWVudUxvb3Agew0KICAgIHBhcmFtKA0KICAgICAgICBbc3RyaW5nXSRTdWJ0aXRsZSwNCiAgICAgICAgW2FycmF5XSRNZW51SXRlbXMsDQogICAgICAgIFtzdHJpbmddJFByb21wdCA9ICLoq4vovLjlhaXpgbjpoIUiDQogICAgKQ0KICAgIHdoaWxlICgkdHJ1ZSkgew0KICAgICAgICBTaG93LUhlYWRlciAtU3VidGl0bGUgJFN1YnRpdGxlDQogICAgICAgIGZvcmVhY2ggKCRpdGVtIGluICRNZW51SXRlbXMpIHsNCiAgICAgICAgICAgIGlmICgkaXRlbS5TZXBhcmF0b3IpIHsNCiAgICAgICAgICAgICAgICBXcml0ZS1Ib3N0ICIiDQogICAgICAgICAgICAgICAgY29udGludWUNCiAgICAgICAgICAgIH0NCiAgICAgICAgICAgIFdyaXRlLUhvc3QgKCIgW3swLDJ9XSB7MX0iIC1mICRpdGVtLktleSwgJGl0ZW0uTGFiZWwpDQogICAgICAgIH0NCiAgICAgICAgU2hvdy1Gb290ZXINCiAgICAgICAgJG9wdCA9IChSZWFkLUhvc3QgJFByb21wdCkuVHJpbSgpDQogICAgICAgIGlmICgkb3B0IC1lcSAiMCIpIHsgcmV0dXJuIH0NCg0KICAgICAgICAkbWF0Y2hlZCA9ICRNZW51SXRlbXMgfCBXaGVyZS1PYmplY3QgeyAtbm90ICRfLlNlcGFyYXRvciAtYW5kICRfLktleSAtZXEgJG9wdCB9IHwgU2VsZWN0LU9iamVjdCAtRmlyc3QgMQ0KICAgICAgICBpZiAoJG1hdGNoZWQgLWFuZCAkbWF0Y2hlZC5BY3Rpb24pIHsNCiAgICAgICAgICAgIHRyeSB7DQogICAgICAgICAgICAgICAgJiAkbWF0Y2hlZC5BY3Rpb24NCiAgICAgICAgICAgICAgICBpZiAoLW5vdCAkbWF0Y2hlZC5Ob1BhdXNlKSB7DQogICAgICAgICAgICAgICAgICAgIFdhaXQtVXNlclBhdXNlDQogICAgICAgICAgICAgICAgfQ0KICAgICAgICAgICAgfSBjYXRjaCB7DQogICAgICAgICAgICAgICAgV3JpdGUtU3RhdHVzIC1MZXZlbCAiRVJSIiAtTWVzc2FnZSAkXy5FeGNlcHRpb24uTWVzc2FnZQ0KICAgICAgICAgICAgICAgIFdhaXQtVXNlclBhdXNlDQogICAgICAgICAgICB9DQogICAgICAgIH0NCiAgICB9DQp9DQoNCiMg6YCa55So5YiG6aCB6YG45Zau5byV5pOOICjmlK/mj7Qg4oaQL+KGkiDoiIcgUGFnZVVwL1BhZ2VEb3duIOe/u+mgge+8jOS4puS/neeVmeebtOaOpei8uOWFpeaMh+S7pCkNCiMg6YCa55So5YiG6aCB6YG45Zau5byV5pOOICjlhajnqIvmjqXnrqHmjInpjbXovLjlhaXvvJrmlK/mj7TpmqjmmYIg4oaQL+KGki9QZ1VwL1BnRG4g57+76aCB5Lim5L+d55WZ5bey6Ly45YWl5paH5a2X44CBQmFja3NwYWNlIOWIqumZpCkNCmZ1bmN0aW9uIEludm9rZS1QYWdlZE1lbnUgew0KICAgIHBhcmFtKA0KICAgICAgICBbc3RyaW5nXSRTdWJ0aXRsZSwNCiAgICAgICAgW2FycmF5XSRJdGVtcywNCiAgICAgICAgW2ludF0kUGFnZVNpemUgPSA2LA0KICAgICAgICBbc3dpdGNoXSRDb21wYWN0LA0KICAgICAgICBbc2NyaXB0YmxvY2tdJFJlbmRlckhlYWRlckV4dHJhID0gJG51bGwsDQogICAgICAgIFtzY3JpcHRibG9ja10kUmVuZGVySXRlbSwNCiAgICAgICAgW3NjcmlwdGJsb2NrXSRSZW5kZXJGb290ZXJDb21tYW5kcyA9ICRudWxsLA0KICAgICAgICBbc2NyaXB0YmxvY2tdJE9uQ29tbWFuZA0KICAgICkNCg0KICAgICRwYWdlICAgID0gMA0KICAgICRpbnB1dFNiID0gTmV3LU9iamVjdCBTeXN0ZW0uVGV4dC5TdHJpbmdCdWlsZGVyDQoNCiAgICB3aGlsZSAoJHRydWUpIHsNCiAgICAgICAgJHRvdGFsUGFnZXMgPSBbTWF0aF06Ok1heCgxLCBbTWF0aF06OkNlaWxpbmcoJEl0ZW1zLkNvdW50IC8gJFBhZ2VTaXplKSkNCiAgICAgICAgaWYgKCRwYWdlIC1nZSAkdG90YWxQYWdlcykgeyAkcGFnZSA9ICR0b3RhbFBhZ2VzIC0gMSB9DQogICAgICAgIGlmICgkcGFnZSAtbHQgMCkgeyAkcGFnZSA9IDAgfQ0KDQogICAgICAgICRwYWdlSGludCA9IGlmICgkdG90YWxQYWdlcyAtZ3QgMSkgeyAiJFN1YnRpdGxlICBb56ysICQoJHBhZ2UgKyAxKSAvICR0b3RhbFBhZ2VzIOmggV0iIH0gZWxzZSB7ICRTdWJ0aXRsZSB9DQogICAgICAgIFNob3ctSGVhZGVyIC1TdWJ0aXRsZSAkcGFnZUhpbnQNCg0KICAgICAgICBpZiAoJFJlbmRlckhlYWRlckV4dHJhKSB7DQogICAgICAgICAgICAmICRSZW5kZXJIZWFkZXJFeHRyYQ0KICAgICAgICB9DQoNCiAgICAgICAgJHN0YXJ0SWR4ID0gJHBhZ2UgKiAkUGFnZVNpemUNCiAgICAgICAgJGVuZElkeCAgID0gW01hdGhdOjpNaW4oJHN0YXJ0SWR4ICsgJFBhZ2VTaXplIC0gMSwgJEl0ZW1zLkNvdW50IC0gMSkNCg0KICAgICAgICBmb3IgKCRpID0gJHN0YXJ0SWR4OyAkaSAtbGUgJGVuZElkeDsgJGkrKykgew0KICAgICAgICAgICAgJiAkUmVuZGVySXRlbSAkSXRlbXNbJGldICRpDQogICAgICAgICAgICBpZiAoLW5vdCAkQ29tcGFjdCAtYW5kICRpIC1sdCAkZW5kSWR4KSB7DQogICAgICAgICAgICAgICAgV3JpdGUtSG9zdCAiIg0KICAgICAgICAgICAgfQ0KICAgICAgICB9DQoNCiAgICAgICAgaWYgKCRSZW5kZXJGb290ZXJDb21tYW5kcykgew0KICAgICAgICAgICAgJiAkUmVuZGVyRm9vdGVyQ29tbWFuZHMNCiAgICAgICAgfQ0KDQogICAgICAgICRuYXZIaW50ID0gaWYgKCR0b3RhbFBhZ2VzIC1ndCAxKSB7DQogICAgICAgICAgICAiIFsgMF0g6L+U5Zue5Li76YG45ZauICAgIOKUgiAgICBb4oaQIC8gUGdVcF0g5LiK5LiA6aCBICAgIFvihpIgLyBQZ0RuXSDkuIvkuIDpoIEiDQogICAgICAgIH0gZWxzZSB7DQogICAgICAgICAgICAiIFsgMF0g6L+U5Zue5Li76YG45ZauIg0KICAgICAgICB9DQogICAgICAgIFNob3ctRm9vdGVyIC1IaW50VGV4dCAkbmF2SGludA0KDQogICAgICAgICMg5Y2w5Ye65o+Q56S66Kme6IiH55uu5YmN5bey6Ly45YWl55qE57ep6KGd5Y2A5YWn5a6577yI57+76aCB5b6M5pyD6Ieq5YuV5L+d55WZ5bey5omT55qE5a2X77yJDQogICAgICAgIFdyaXRlLUhvc3QgLU5vTmV3bGluZSAoIuiri+i8uOWFpeaMh+S7pDogIiArICRpbnB1dFNiLlRvU3RyaW5nKCkpDQoNCiAgICAgICAgIyDlhaflsaTpgJDpjbXoroDlj5bov7TlnIgNCiAgICAgICAgd2hpbGUgKCR0cnVlKSB7DQogICAgICAgICAgICAka2V5SW5mbyA9IFtDb25zb2xlXTo6UmVhZEtleSgkdHJ1ZSkNCg0KICAgICAgICAgICAgIyAxLiDpmqjmmYLmlJTmiKrnv7vpoIHpjbXvvIjljbPkvb/lt7LntpPovLjlhaXkuIDljYrnmoTmlbjlrZfkuZ/og73nm7TmjqXnv7vpoIHvvIzkuJTkuI3nlKLnlJ/kuoLnorzvvIkNCiAgICAgICAgICAgIGlmICgka2V5SW5mby5LZXkgLWVxIFtDb25zb2xlS2V5XTo6UGFnZURvd24gLW9yICRrZXlJbmZvLktleSAtZXEgW0NvbnNvbGVLZXldOjpSaWdodEFycm93KSB7DQogICAgICAgICAgICAgICAgaWYgKCR0b3RhbFBhZ2VzIC1ndCAxKSB7DQogICAgICAgICAgICAgICAgICAgICRwYWdlID0gKCRwYWdlICsgMSkgJSAkdG90YWxQYWdlcw0KICAgICAgICAgICAgICAgICAgICBicmVhaw0KICAgICAgICAgICAgICAgIH0NCiAgICAgICAgICAgICAgICBjb250aW51ZQ0KICAgICAgICAgICAgfQ0KICAgICAgICAgICAgaWYgKCRrZXlJbmZvLktleSAtZXEgW0NvbnNvbGVLZXldOjpQYWdlVXAgLW9yICRrZXlJbmZvLktleSAtZXEgW0NvbnNvbGVLZXldOjpMZWZ0QXJyb3cpIHsNCiAgICAgICAgICAgICAgICBpZiAoJHRvdGFsUGFnZXMgLWd0IDEpIHsNCiAgICAgICAgICAgICAgICAgICAgJHBhZ2UgPSAoJHBhZ2UgLSAxICsgJHRvdGFsUGFnZXMpICUgJHRvdGFsUGFnZXMNCiAgICAgICAgICAgICAgICAgICAgYnJlYWsNCiAgICAgICAgICAgICAgICB9DQogICAgICAgICAgICAgICAgY29udGludWUNCiAgICAgICAgICAgIH0NCg0KICAgICAgICAgICAgIyAyLiDlv73nlaXkuIrkuIvmlrnlkJHpjbXoiIflip/og73pjbXvvIzpmLLmraLntYLnq6/mqZ/ljbDlh7rnlbDluLjmjqfliLblrZflhYMNCiAgICAgICAgICAgIGlmICgka2V5SW5mby5LZXkgLWVxIFtDb25zb2xlS2V5XTo6VXBBcnJvdyAtb3IgJGtleUluZm8uS2V5IC1lcSBbQ29uc29sZUtleV06OkRvd25BcnJvdykgew0KICAgICAgICAgICAgICAgIGNvbnRpbnVlDQogICAgICAgICAgICB9DQoNCiAgICAgICAgICAgICMgMy4gRXNj77ya6Iul5pyJ6Ly45YWl5paH5a2X5YmH5YWI5riF56m66Ly45YWl5qGG77yb6Iul6Ly45YWl5qGG5bey56m65YmH55u05o6l6L+U5Zue5Li76YG45ZauDQogICAgICAgICAgICBpZiAoJGtleUluZm8uS2V5IC1lcSBbQ29uc29sZUtleV06OkVzY2FwZSkgew0KICAgICAgICAgICAgICAgIGlmICgkaW5wdXRTYi5MZW5ndGggLWd0IDApIHsNCiAgICAgICAgICAgICAgICAgICAgJGNsZWFyV2lkdGggPSBHZXQtVmlzdWFsV2lkdGggLVRleHQgJGlucHV0U2IuVG9TdHJpbmcoKQ0KICAgICAgICAgICAgICAgICAgICBXcml0ZS1Ib3N0IC1Ob05ld2xpbmUgKCgiYGIiICogJGNsZWFyV2lkdGgpICsgKCIgIiAqICRjbGVhcldpZHRoKSArICgiYGIiICogJGNsZWFyV2lkdGgpKQ0KICAgICAgICAgICAgICAgICAgICBbdm9pZF0kaW5wdXRTYi5DbGVhcigpDQogICAgICAgICAgICAgICAgICAgIGNvbnRpbnVlDQogICAgICAgICAgICAgICAgfSBlbHNlIHsNCiAgICAgICAgICAgICAgICAgICAgcmV0dXJuDQogICAgICAgICAgICAgICAgfQ0KICAgICAgICAgICAgfQ0KDQogICAgICAgICAgICAjIDQuIEJhY2tzcGFjZe+8mueyvua6luWIqumZpOacgOW+jOS4gOWAi+Wtl+WFg++8iOebuOWuueWFqOW9oi/kuK3mlofpm5nlgI3lr6zluqbpgIDmoLzvvIkNCiAgICAgICAgICAgIGlmICgka2V5SW5mby5LZXkgLWVxIFtDb25zb2xlS2V5XTo6QmFja3NwYWNlKSB7DQogICAgICAgICAgICAgICAgaWYgKCRpbnB1dFNiLkxlbmd0aCAtZ3QgMCkgew0KICAgICAgICAgICAgICAgICAgICAkbGFzdENoYXIgID0gJGlucHV0U2JbJGlucHV0U2IuTGVuZ3RoIC0gMV0uVG9TdHJpbmcoKQ0KICAgICAgICAgICAgICAgICAgICAkY2hhcldpZHRoID0gR2V0LVZpc3VhbFdpZHRoIC1UZXh0ICRsYXN0Q2hhcg0KICAgICAgICAgICAgICAgICAgICBbdm9pZF0kaW5wdXRTYi5SZW1vdmUoJGlucHV0U2IuTGVuZ3RoIC0gMSwgMSkNCiAgICAgICAgICAgICAgICAgICAgV3JpdGUtSG9zdCAtTm9OZXdsaW5lICgoImBiIiAqICRjaGFyV2lkdGgpICsgKCIgIiAqICRjaGFyV2lkdGgpICsgKCJgYiIgKiAkY2hhcldpZHRoKSkNCiAgICAgICAgICAgICAgICB9DQogICAgICAgICAgICAgICAgY29udGludWUNCiAgICAgICAgICAgIH0NCg0KICAgICAgICAgICAgIyA1LiBFbnRlcu+8mumAgeWHuuebruWJjee3qeihneWNgOeahOWujOaVtOaMh+S7pA0KICAgICAgICAgICAgaWYgKCRrZXlJbmZvLktleSAtZXEgW0NvbnNvbGVLZXldOjpFbnRlcikgew0KICAgICAgICAgICAgICAgIFdyaXRlLUhvc3QgIiINCiAgICAgICAgICAgICAgICAkcmF3ID0gJGlucHV0U2IuVG9TdHJpbmcoKS5UcmltKCkNCiAgICAgICAgICAgICAgICBbdm9pZF0kaW5wdXRTYi5DbGVhcigpDQoNCiAgICAgICAgICAgICAgICBpZiAoJHJhdyAtZXEgIjAiKSB7IHJldHVybiB9DQogICAgICAgICAgICAgICAgaWYgKFtzdHJpbmddOjpJc051bGxPcldoaXRlU3BhY2UoJHJhdykpIHsgYnJlYWsgfQ0KDQogICAgICAgICAgICAgICAgJGFjdGlvblJlc3VsdCA9ICYgJE9uQ29tbWFuZCAkcmF3DQogICAgICAgICAgICAgICAgaWYgKCRhY3Rpb25SZXN1bHQgLWVxICJFWElUIikgeyByZXR1cm4gfQ0KICAgICAgICAgICAgICAgIGJyZWFrDQogICAgICAgICAgICB9DQoNCiAgICAgICAgICAgICMgNi4g5LiA6Iis5Y+v5YiX5Y2w5a2X5YWD77yI5pW45a2X44CB6Iux5paH44CB6YCX6Jmf44CB56m655m9562J77yJ77ya5Yqg5YWl57ep6KGd5Y2A5Lim6aGv56S65Zyo55Wr6Z2i5LiKDQogICAgICAgICAgICBpZiAoLW5vdCBbY2hhcl06OklzQ29udHJvbCgka2V5SW5mby5LZXlDaGFyKSkgew0KICAgICAgICAgICAgICAgIFt2b2lkXSRpbnB1dFNiLkFwcGVuZCgka2V5SW5mby5LZXlDaGFyKQ0KICAgICAgICAgICAgICAgIFdyaXRlLUhvc3QgLU5vTmV3bGluZSAka2V5SW5mby5LZXlDaGFyDQogICAgICAgICAgICB9DQogICAgICAgIH0NCiAgICB9DQp9DQoNCmZ1bmN0aW9uIFdhaXQtVXNlclBhdXNlIHsNCiAgICBwYXJhbShbc3RyaW5nXSRNZXNzYWdlID0gIjw8IOaMiSBFbnRlciDnubznuowgPj4iKQ0KICAgIFdyaXRlLUhvc3QgIiINCiAgICBXcml0ZS1Ib3N0ICRNZXNzYWdlIC1Gb3JlZ3JvdW5kQ29sb3IgWWVsbG93DQogICAgd2hpbGUgKCR0cnVlKSB7DQogICAgICAgICRrZXkgPSBbQ29uc29sZV06OlJlYWRLZXkoJHRydWUpDQogICAgICAgIGlmICgka2V5LktleSAtZXEgW0NvbnNvbGVLZXldOjpFbnRlcikgeyBicmVhayB9DQogICAgfQ0KfQ0K"))
New-Module -Name "WinToolUi" -ScriptBlock ([ScriptBlock]::Create($src_ui)) | Import-Module -Force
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

function Get-GitHubReleaseInfo {
    param(
        [string]$Repo,
        [string]$Tag = ""
    )
    $headers = @{
        "User-Agent" = "W11Tool-PowerShell"
        "Accept"     = "application/vnd.github+json"
    }
    if ($env:GITHUB_TOKEN) {
        $headers["Authorization"] = "Bearer $($env:GITHUB_TOKEN)"
    }

    $apiUrl = if ([string]::IsNullOrWhiteSpace($Tag)) {
        "https://api.github.com/repos/$Repo/releases/latest"
    } else {
        "https://api.github.com/repos/$Repo/releases/tags/$Tag"
    }

    try {
        return Invoke-RestMethod -Uri $apiUrl -Headers $headers -TimeoutSec 15 -ErrorAction Stop
    } catch {
        $statusCode = $null
        if ($_.Exception.PSObject.Properties.Match('Response').Count -gt 0 -and $_.Exception.Response) {
            try {
                $statusCode = [int]$_.Exception.Response.StatusCode
            } catch {
                try {
                    $statusCode = [int]$_.Exception.Response.StatusCode.value__
                } catch {}
            }
        }

        if ($statusCode -eq 403) {
            throw "GitHub API 請求次數已達上限 (Rate Limit)，請稍後再試。"
        } elseif ($statusCode -eq 404) {
            throw "找不到專案 ($Repo) 或指定的版本標籤 ($Tag)。"
        } else {
            throw "無法取得 GitHub Release 資訊：$($_.Exception.Message)"
        }
    }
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

    $pattern = if ($Item.Pattern) { $Item.Pattern } else { "*" }
    $matched = @($assets | Where-Object { $_.name -like $pattern })

    $targetAsset = $null
    if ($matched.Count -eq 1) {
        $targetAsset = $matched[0]
    } else {
        $candidateList = if ($matched.Count -gt 1) { $matched } else { $assets }
        Write-Status -Level "INFO" -Message "版本 $latestTag 找到多個檔案，請選擇要下載的項目："
        for ($i = 0; $i -lt $candidateList.Count; $i++) {
            $sizeMB = [Math]::Round($candidateList[$i].size / 1MB, 2)
            Write-Host ("  [{0}] {1} ({2} MB)" -f ($i + 1), $candidateList[$i].name, $sizeMB)
        }
        Write-Host "  [0] 跳過此專案"
        $pick = (Read-Host "請輸入編號").Trim()
        if ($pick -match '^\d+$' -and [int]$pick -ge 1 -and [int]$pick -le $candidateList.Count) {
            $targetAsset = $candidateList[[int]$pick - 1]
        } else {
            Write-Host "[跳過] 已取消 $($Item.Name)。" -ForegroundColor DarkGray
            return
        }
    }

    if (-not (Test-Path $DownloadDir)) {
        New-Item -Path $DownloadDir -ItemType Directory -Force | Out-Null
    }

    $outFile = Join-Path $DownloadDir $targetAsset.name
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
                Write-Host "[清理] 已移除舊版壓縮檔: $($curRecord.FileName)" -ForegroundColor DarkGray
            }
        }

        $sizeMB = [Math]::Round($targetAsset.size / 1MB, 2)
        Write-Status -Level "STEP" -Message "版本: $latestTag | 檔案: $($targetAsset.name) ($sizeMB MB)"
        & curl.exe -L -# "$($targetAsset.browser_download_url)" -o "$outFile"
        if ($LASTEXITCODE -ne 0 -or -not (Test-Path $outFile)) {
            Write-Status -Level "ERR" -Message "$($targetAsset.name) 下載失敗。"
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
    } elseif ($targetAsset.name -match '\.exe$') {
        if (-not (Test-Path $extractDir)) {
            New-Item -Path $extractDir -ItemType Directory -Force | Out-Null
        } else {
            if ($curRecord.FileName -and $curRecord.FileName -ne $targetAsset.name) {
                $oldExe = Join-Path $extractDir $curRecord.FileName
                if (Test-Path $oldExe) {
                    Remove-Item -Path $oldExe -Force -ErrorAction SilentlyContinue
                }
            }
        }

        $destExe = Join-Path $extractDir $targetAsset.name
        Copy-Item -LiteralPath $outFile -Destination $destExe -Force
        Write-Status -Level "OK" -Message "已部署執行檔至: $destExe"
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
            Write-Status -Level "WARN" -Message "已移除壓縮檔: $zipPath"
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
    $list = $cfg.GitHubList

    if (-not $list -or $list.Count -eq 0) {
        Write-Status -Level "WARN" -Message "config.psd1 中尚未設定任何 GitHubList 項目。"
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

    Invoke-PagedMenu -Subtitle "GitHub 管理中心" -Items $list -PageSize 6 `
        -RenderHeaderExtra {
            $hdrCol1 = Format-PadRight " 編號 / 專案名稱" 38
            $hdrCol2 = Format-PadRight "已下載版本" 16
            $hdrCol3 = "最新版本 / 狀態"
            Write-Host "$hdrCol1$hdrCol2$hdrCol3" -ForegroundColor DarkGray
            Write-Host $div -ForegroundColor DarkCyan
        } `
        -RenderItem {
            param($item, $idx)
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

            $remoteVer = if ($latestCache.ContainsKey($item.Repo)) {
                $latestCache[$item.Repo]
            } elseif ($item.Tag) {
                "指定: $($item.Tag)"
            } else {
                "未檢查"
            }

            $col1 = Format-PadRight (" [{0,2}] {1}" -f ($idx + 1), $item.Name) 38
            $col2 = Format-PadRight $localVer 16

            Write-Host -NoNewline $col1
            Write-Host -NoNewline $col2 -ForegroundColor $(if ($localVer -eq "-") { "DarkGray" } else { "Cyan" })

            if ($latestCache.ContainsKey($item.Repo)) {
                $rTag = $latestCache[$item.Repo]
                if ($rec -and $rec.Tag -eq $rTag -and $folderOk) {
                    Write-Host "$rTag (已是最新)" -ForegroundColor Green
                } elseif ($rec -and $rec.Tag -and $rec.Tag -ne $rTag) {
                    Write-Host "$rTag [有更新!]" -ForegroundColor Yellow
                } else {
                    Write-Host $rTag -ForegroundColor White
                }
            } else {
                Write-Host $remoteVer -ForegroundColor DarkGray
            }

            if ($item.Desc) {
                Write-Host ("      └─ {0}" -f $item.Desc) -ForegroundColor DarkGray
            }
        } `
        -RenderFooterCommands {
            Write-Host $div -ForegroundColor DarkCyan
            $ghLeft1  = Format-PadRight " [數字] 下載 / 更新 (如: 1,2)" 42
            $ghRight1 = "[C] 檢查所有專案最新版本"
            Write-Host "$ghLeft1$ghRight1"

            $ghLeft2  = Format-PadRight " [D 數字] 刪除專案 (如: D 1)" 42
            $ghRight2 = "[O] 開啟資料夾 ($toolsDir)"
            Write-Host "$ghLeft2$ghRight2"
        } `
        -OnCommand {
            param($raw)
            $state = Get-GitHubStateFile -DownloadDir $downloadDir

            if ($raw -ieq "O") {
                if (-not (Test-Path $toolsDir)) { New-Item -Path $toolsDir -ItemType Directory -Force | Out-Null }
                Start-Process explorer.exe $toolsDir
                return
            }

            if ($raw -ieq "C") {
                Write-Host ""
                Write-Status -Level "INFO" -Message "正在向 GitHub API 查詢最新版本..."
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
                return
            }

            if ($raw -match '^[Dd]\s*(.+)$') {
                $delTargets = Resolve-MultiSelection -InputStr $Matches[1] -MaxCount $list.Count
                foreach ($idx in $delTargets) {
                    Remove-GitHubManagedProject -Item $list[$idx - 1] -ToolsDir $toolsDir -DownloadDir $downloadDir -State $state
                }
                Wait-UserPause -Message "<< 按 Enter 繼續 >>"
                return
            }

            $indices = Resolve-MultiSelection -InputStr $raw -MaxCount $list.Count
            if ($indices.Count -eq 0) { return }

            foreach ($idx in $indices) {
                try {
                    Invoke-GitHubAssetInstall -Item $list[$idx - 1] -ToolsDir $toolsDir -DownloadDir $downloadDir -State $state
                    if ($state[$list[$idx - 1].Repo]) {
                        $latestCache[$list[$idx - 1].Repo] = $state[$list[$idx - 1].Repo].Tag
                    }
                } catch {
                    Write-Status -Level "ERR" -Message $_.Exception.Message
                }
            }
            Wait-UserPause -Message "<< 作業完成，按 Enter 繼續 >>"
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
        & curl.exe -L -s "$link" -o "$tmpInstaller"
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
        @{ Key = "1"; Label = "安裝 Office 2024 Standard";                        Action = { Invoke-OfficeDeploy -RootDir $RootDir -Type "2024_STD" } }
        @{ Key = "2"; Label = "啟動 Office 2024 Standard (自動 KMS)";             Action = { Invoke-OfficeKmsActivate -RootDir $RootDir } }
        @{ Key = "3"; Label = "安裝 Office 365 Home";                             Action = { Invoke-OfficeDeploy -RootDir $RootDir -Type "365_HOME" } }
        @{ Key = "4"; Label = "安裝 Office 365 Business";                         Action = { Invoke-OfficeDeploy -RootDir $RootDir -Type "365_BUS" } }
        @{ Key = "5"; Label = "精簡已安裝的 Office 元件 (移除 OneDrive/Teams 等)";  Action = { Invoke-OfficeDeploy -RootDir $RootDir -Type "REMOVE_APPS" -SkipDownload $true } }
        @{ Key = "6"; Label = "開啟微軟官方 XML 自訂工具網頁";                      Action = { Start-Process "https://config.office.com/deploymentsettings" }; NoPause = $true }
    )
    Invoke-MenuLoop -Subtitle "Office 部署與啟動" -MenuItems $items
}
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
    $list = $cfg.OnlineTools

    if (-not $list -or $list.Count -eq 0) {
        Write-Status -Level "WARN" -Message "config.psd1 中尚未設定任何 OnlineTools 項目。"
        Wait-UserPause -Message "<< 按 Enter 繼續 >>"
        return
    }

    Invoke-PagedMenu -Subtitle "線上工具庫" -Items $list -PageSize 6 `
        -RenderItem {
            param($t, $idx)
            Write-Host (" [{0,2}] {1}" -f ($idx + 1), $t.Name) -ForegroundColor White
            if ($t.Desc) {
                $hostDomain = ([uri]$t.Url).Host
                Write-Host ("      └─ {0} ({1})" -f $t.Desc, $hostDomain) -ForegroundColor DarkGray
            }
        } `
        -OnCommand {
            param($raw)
            if ($raw -match '^\d+$') {
                $idx = [int]$raw
                if ($idx -ge 1 -and $idx -le $list.Count) {
                    try {
                        Invoke-OnlineToolItem -Tool $list[$idx - 1]
                    } catch {
                        Write-Status -Level "ERR" -Message "執行失敗：$($_.Exception.Message)"
                    }
                    Wait-UserPause -Message "<< 按 Enter 繼續 >>"
                }
            }
        }
}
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
    $installedSet = Get-InstalledWinGetIds

    $invokeInstallIndices = {
        param([int[]]$Indices)
        $validIndices = [System.Collections.Generic.List[int]]::new()
        foreach ($n in @($Indices)) {
            if ($n -ge 1 -and $n -le $list.Count -and -not $validIndices.Contains($n)) {
                [void]$validIndices.Add($n)
            }
        }
        if ($validIndices.Count -eq 0) { return }

        $total = $validIndices.Count
        $step  = 0
        foreach ($idx in $validIndices) {
            $step++
            $app = $list[$idx - 1]

            if ($installedSet.Contains($app.Id)) {
                Write-Host "`n[$step/$total] 跳過已安裝：$($app.Name)" -ForegroundColor DarkGray
                continue
            }

            Write-Host "`n[$step/$total] 正在安裝: $($app.Name) ($($app.Id))" -ForegroundColor Cyan
            winget install --id "$($app.Id)" --source "$($app.Src)" --silent --accept-package-agreements --accept-source-agreements
            if ($LASTEXITCODE -eq 0) {
                Write-Status -Level "OK" -Message "$($app.Name) 安裝成功。"
                [void]$installedSet.Add($app.Id)
            } else {
                Write-Status -Level "WARN" -Message "$($app.Name) 已是最新版本或安裝異常。"
            }
        }
        Wait-UserPause -Message "<< 批次作業完成，按 Enter 繼續 >>"
    }

    $pageSize = 40
    $pageRows = @()
    for ($start = 0; $start -lt $list.Count; $start += $pageSize) {
        $end = [Math]::Min($start + $pageSize - 1, $list.Count - 1)
        $pageRows += ,@($start..$end)
    }

    $div      = Get-LineDivider
    $colWidth = [Math]::Floor(($global:WinToolWidth - 3) / 2)

    Invoke-PagedMenu -Subtitle "常用與內建軟體安裝" -Items $pageRows -PageSize 1 -Compact `
        -RenderItem {
            param($sliceIndices, $pageIdx)
            $slice = @($sliceIndices | ForEach-Object {
                [PSCustomObject]@{
                    GlobalIdx = $_
                    Item      = $list[$_]
                }
            })
            $half = [Math]::Ceiling($slice.Count / 2)

            for ($r = 0; $r -lt $half; $r++) {
                $leftEntry = $slice[$r]
                $leftNum   = $leftEntry.GlobalIdx + 1
                $leftBase  = " [{0,2}] [{1}] {2}" -f $leftNum, $leftEntry.Item.Cat, $leftEntry.Item.Name
                $leftDone  = $installedSet.Contains($leftEntry.Item.Id)
                $leftTag   = if ($leftDone) { "[已裝]" } else { "" }

                if ($leftDone) {
                    $lSpace = [Math]::Max(1, $colWidth - (Get-VisualWidth $leftBase) - (Get-VisualWidth $leftTag))
                    Write-Host -NoNewline $leftBase
                    Write-Host -NoNewline (" " * $lSpace)
                    Write-Host -NoNewline $leftTag -ForegroundColor Green
                } else {
                    Write-Host -NoNewline (Format-PadRight $leftBase $colWidth)
                }

                $rightPos = $r + $half
                if ($rightPos -lt $slice.Count) {
                    Write-Host -NoNewline " │ " -ForegroundColor DarkGray
                    $rightEntry = $slice[$rightPos]
                    $rightNum   = $rightEntry.GlobalIdx + 1
                    $rightBase  = " [{0,2}] [{1}] {2}" -f $rightNum, $rightEntry.Item.Cat, $rightEntry.Item.Name
                    $rightDone  = $installedSet.Contains($rightEntry.Item.Id)
                    $rightTag   = if ($rightDone) { "[已裝]" } else { "" }

                    if ($rightDone) {
                        $rSpace = [Math]::Max(1, $colWidth - (Get-VisualWidth $rightBase) - (Get-VisualWidth $rightTag))
                        Write-Host -NoNewline $rightBase
                        Write-Host -NoNewline (" " * $rSpace)
                        Write-Host $rightTag -ForegroundColor Green
                    } else {
                        Write-Host $rightBase
                    }
                } else {
                    Write-Host ""
                }
            }
        } `
        -RenderFooterCommands {
            Write-Host $div -ForegroundColor DarkCyan
            Write-Host " [數字] 多選安裝 (如: 1,3,5-8)  │  [F] 重新掃描狀態  │  [N] NVCleanstall 說明對照表"
        } `
        -OnCommand {
            param($raw)
            if ($raw -ieq "N") {
                Show-NVCleanstallGuide
                return
            }

            if ($raw -ieq "F") {
                Write-Host ""
                Write-Status -Level "INFO" -Message "正在重新掃描本機已安裝軟體狀態..."
                $installedSet = Get-InstalledWinGetIds -ForceRefresh
                return
            }

            $parsed = @(Resolve-MultiSelection -InputStr $raw -MaxCount $list.Count)
            if ($parsed.Count -gt 0) {
                & $invokeInstallIndices -Indices $parsed
            }
        }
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
        @{ Key = "1"; Label = "滑鼠右鍵 › 傳統風格 (支援 Win11 26H2)"; Action = { Set-ContextMenuStyle -Classic $true } }
        @{ Key = "2"; Label = "滑鼠右鍵 › Win11 新版風格";            Action = { Set-ContextMenuStyle -Classic $false } }
        @{ Key = "3"; Label = "電源計畫 › 開啟「終極效能」";           Action = { Enable-UltimatePerformance } }
        @{ Key = "4"; Label = "遊戲元件 › 移除 Xbox Game Bar 並修復連結"; Action = { Remove-XboxGameBar } }
    )
    Invoke-MenuLoop -Subtitle "系統調校與註冊表" -MenuItems $items
}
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
    $repo = "p43200s/W11Tool"
    $apiUrl = "https://api.github.com/repos/$repo/releases/latest"

    $headers = @{
        "User-Agent" = "W11Tool-Updater"
        "Accept"     = "application/vnd.github+json"
    }

    try {
        $release = Invoke-RestMethod -Uri $apiUrl -Headers $headers -TimeoutSec 12 -ErrorAction Stop
    } catch {
        if (-not $SilentIfLatest) {
            Write-Status -Level "WARN" -Message "無法檢查 GitHub 更新：$($_.Exception.Message)"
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
    $outPath = Join-Path $targetDir $asset.name

    Write-Status -Level "STEP" -Message "正在下載 $($asset.name)..."
    & curl.exe -L -# "$($asset.browser_download_url)" -o "$outPath"

    if ($LASTEXITCODE -eq 0 -and (Test-Path $outPath)) {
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
$ErrorActionPreference = "Stop"
$RootDir = if ($env:WIN_TOOL_ROOT) { $env:WIN_TOOL_ROOT } else { Split-Path -Parent $PSScriptRoot }

if (-not (Get-Module -Name "WinToolUtils")) {

}
if (-not (Get-Module -Name "WinToolUI")) {

}



Invoke-SelfUpdateCheck -RootDir $RootDir -SilentIfLatest

while ($true) {
    $cfg = Get-WinToolConfig -RootDir $RootDir
    $ver = Get-AppVersion -RootDir $RootDir
    $Host.UI.RawUI.WindowTitle = "$($cfg.AppName) v$ver"

    $rtEnabled = Get-DefenderRealtimeState
    $rtState   = if ($rtEnabled) { "開" } else { "關" }
    $rtColor   = if ($rtEnabled) { "Green" } else { "Yellow" }

    $netOk    = Test-InternetConnection -Silent
    $netLabel = if ($netOk) { "已連線" } else { "離線" }
    $netColor = if ($netOk) { "Green" } else { "Red" }

    $sysSummary = Get-SystemSummary
    $div        = Get-LineDivider

    Show-Header -RootDir $RootDir
    Write-Host " $($sysSummary.Line1)" -ForegroundColor Gray
    Write-Host " $($sysSummary.Line2)" -ForegroundColor Gray
    Write-Host -NoNewline " 網路: " -ForegroundColor Gray
    Write-Host -NoNewline $netLabel -ForegroundColor $netColor
    Write-Host -NoNewline " │ Windows 安全性即時保護：" -ForegroundColor Gray
    Write-Host -NoNewline $rtState -ForegroundColor $rtColor
    Write-Host "（按 R 切換）" -ForegroundColor Gray
    Write-Host $div -ForegroundColor DarkCyan

    Write-Host " [ 1] 線上工具庫"
    Write-Host " [ 2] 系統調校與註冊表"
    Write-Host " [ 3] Office 部署與 KMS 啟動"
    Write-Host " [ 4] 常用工具安裝"
    Write-Host " [ 5] GitHub 專案管理中心"
    Write-Host " [ 6] 系統硬體資訊"
    Write-Host ""
    Write-Host " [99] 軟體更新"
    Show-Footer -HintText " [ 0] 離開"

    $choice = (Read-Host "請輸入選項").Trim()

    if ($choice -eq "0") { exit }

    if ($choice -ieq "R") {
        Switch-DefenderRealtimeProtection
        Wait-UserPause -Message "<< 按 Enter 繼續 >>"
        continue
    }

    try {
        switch ($choice) {
            "1"  { Show-OnlineToolsMenu -RootDir $RootDir }
            "2"  { Show-TweaksMenu }
            "3"  { Show-OfficeMenu -RootDir $RootDir }
            "4"  { Show-SoftwareInstallMenu -RootDir $RootDir }
            "5"  { Show-GitHubDownloadMenu -RootDir $RootDir }
            "6"  { Start-Process msinfo32 }
            "99" { Invoke-SystemSoftwareUpdate }
        }
    } catch {
        Write-Host ""
        Write-Status -Level "ERR" -Message $_.Exception.Message
        Wait-UserPause -Message "<< 按 Enter 繼續 >>"
    }
}
