# ==============================================================================
# core_menu.ps1 - W11Tool 主程式進入點與系統狀態儀表板 (v0.4.2 Debug)
# ==============================================================================

$ErrorActionPreference = "Stop"
$RootDir = if ($env:WIN_TOOL_ROOT) { $env:WIN_TOOL_ROOT } else { Split-Path -Parent $PSScriptRoot }

try {
    # <DEV_ONLY_START>
    Get-ChildItem -Path $PSScriptRoot -Filter "*.psm1" | ForEach-Object {
        Import-Module $_.FullName -Force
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