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