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