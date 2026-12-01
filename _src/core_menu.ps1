# ==============================================================================
# core_menu.ps1 - W11Tool 主程式進入點與系統狀態儀表板 (v0.4.0)
# ==============================================================================

$ErrorActionPreference = "Stop"
$RootDir = if ($env:WIN_TOOL_ROOT) { $env:WIN_TOOL_ROOT } else { Split-Path -Parent $PSScriptRoot }

# <DEV_ONLY_START>
foreach ($modFile in @("core_utils.psm1", "ui_engine.psm1", "core_downloader.psm1", "core_github_api.psm1")) {
    $modPath = Join-Path $PSScriptRoot $modFile
    if (Test-Path $modPath) {
        Import-Module $modPath -Force
    }
}

Get-ChildItem -Path $PSScriptRoot -Filter "*.ps1" | Where-Object {
    $_.Name -ne "core_menu.ps1" -and $_.Name -notlike "dev_*"
} | ForEach-Object {
    . $_.FullName
}
# <DEV_ONLY_END>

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