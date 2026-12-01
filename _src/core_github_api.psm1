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

Export-ModuleMember -Function Get-GitHubApiHeaders, Get-GitHubReleaseInfo, Select-GitHubReleaseAsset