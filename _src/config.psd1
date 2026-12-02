@{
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