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