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