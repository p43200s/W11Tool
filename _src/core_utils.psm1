$global:ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 -bor [Net.SecurityProtocolType]::Tls13
Add-Type -AssemblyName System.Net.Http

$script:NetChecked      = $false
$script:WinGetChecked   = $false
$script:SysSummaryCache = $null
$script:InstalledIdSet  = $null

function Get-WinToolConfig {
    param([string]$RootDir = $env:WIN_TOOL_ROOT)
    if ($null -ne $global:WinToolConfig) { return $global:WinToolConfig }
    $cfgFile = Join-Path $RootDir "_src\config.psd1"
    if (Test-Path $cfgFile) {
        $global:WinToolConfig = Import-PowerShellDataFile $cfgFile
        return $global:WinToolConfig
    }
    throw "找不到設定檔：$cfgFile，且記憶體中未注入 WinToolConfig。"
}

function Get-AppVersion {
    param([string]$RootDir = $env:WIN_TOOL_ROOT)
    if ($global:WinToolVersion) { return $global:WinToolVersion }

    $folderName = if ($RootDir) { Split-Path $RootDir -Leaf } else { "" }
    if ($folderName -match '([\d\.]+)$') {
        $global:WinToolVersion = $Matches[1]
    } else {
        $cfg = Get-WinToolConfig -RootDir $RootDir
        $global:WinToolVersion = if ($cfg.DefaultVer) { $cfg.DefaultVer } else { "0.03" }
    }
    return $global:WinToolVersion
}

function Get-SystemSummary {
    if ($script:SysSummaryCache) { return $script:SysSummaryCache }

    try {
        $osInfo  = Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion" -ErrorAction SilentlyContinue
        $edition = ($osInfo.ProductName -replace 'Windows ', 'Win' -replace 'Enterprise', 'Ent' -replace 'Professional', 'Pro')
        if ([int]$osInfo.CurrentBuildNumber -ge 22000) { $edition = $edition -replace 'Win10', 'Win11' }
        $dispVer = if ($osInfo.DisplayVersion) { $osInfo.DisplayVersion } else { "" }
        $build   = $osInfo.CurrentBuildNumber

        # 1. CPU 直接讀登錄檔 (免 WMI)
        $cpuRaw  = (Get-ItemProperty "HKLM:\HARDWARE\DESCRIPTION\System\CentralProcessor\0" -Name "ProcessorNameString" -ErrorAction SilentlyContinue).ProcessorNameString
        $cpuName = ($cpuRaw -replace '\(R\)|\(TM\)|CPU|Processor|@.*|with Radeon.*|\d+-Core', '' -replace '\s+', ' ').Trim()
        if ($cpuName.Length -gt 30) { $cpuName = $cpuName.Substring(0, 30).Trim() }

        # 2. 主機板直接讀 BIOS 登錄檔 (免 WMI)
        $biosInfo = Get-ItemProperty "HKLM:\HARDWARE\DESCRIPTION\System\BIOS" -ErrorAction SilentlyContinue
        $mfgRaw   = if ($biosInfo.BaseBoardManufacturer) { $biosInfo.BaseBoardManufacturer.Trim() } else { "" }
        $mfg = switch -Regex ($mfgRaw) {
            'ASUSTeK'    { 'ASUS'; break }
            'Micro-Star' { 'MSI'; break }
            'Gigabyte'   { 'Gigabyte'; break }
            'ASRock'     { 'ASRock'; break }
            'BIOSTAR'    { 'BIOSTAR'; break }
            'Colorful'   { 'Colorful'; break }
            'Dell'       { 'Dell'; break }
            'Hewlett|HP' { 'HP'; break }
            'Lenovo'     { 'Lenovo'; break }
            'Acer'       { 'Acer'; break }
            default      { ($mfgRaw -replace 'To be filled by O\.E\.M\.|Default string|System manufacturer', '').Trim() }
        }

        $prodRaw = if ($biosInfo.BaseBoardProduct) { $biosInfo.BaseBoardProduct } else { "未知型號" }
        $prod    = ($prodRaw -replace 'To be filled by O\.E\.M\.|Default string|System Product Name', '未知型號' -replace '\s+', ' ').Trim()
        $mbName  = if ($mfg -and $prod -ne "未知型號" -and $prod -notmatch "^($mfg|ROG|TUF|MAG|MPG|MEG|PRO)\b") { "$mfg $prod" } else { $prod }
        if ($mbName.Length -gt 28) { $mbName = $mbName.Substring(0, 28).Trim() }

        # 3. 記憶體透過 CIM 讀取 (免現場編譯 C#)
        $csInfo = Get-CimInstance -ClassName Win32_ComputerSystem -Property TotalPhysicalMemory -ErrorAction SilentlyContinue
        $ramGB  = if ($csInfo -and $csInfo.TotalPhysicalMemory) { [Math]::Round($csInfo.TotalPhysicalMemory / 1GB) } else { 0 }

        $script:SysSummaryCache = @{
            Line1 = "CPU: $cpuName │ MB: $mbName │ RAM: ${ramGB}GB"
            Line2 = "OS: $edition $dispVer ($build)"
        }
    } catch {
        $script:SysSummaryCache = @{ Line1 = "CPU: 未知 │ MB: 未知 │ RAM: 未知"; Line2 = "OS: Windows 11" }
    }
    return $script:SysSummaryCache
}

function Test-InternetConnection {
    param([switch]$Silent)
    if ($script:NetChecked) { return $true }

    $tcp = New-Object System.Net.Sockets.TcpClient
    try {
        $iar = $tcp.BeginConnect("8.8.8.8", 53, $null, $null)
        if ($iar.AsyncWaitHandle.WaitOne(800, $false) -and $tcp.Connected) {
            $tcp.EndConnect($iar)
            $script:NetChecked = $true
            return $true
        }
    } catch {} finally {
        $tcp.Close()
    }

    if (-not $Silent) {
        Write-Host "`n[ERR] 無法連線至網際網路 (8.8.8.8)，請檢查網路設定。" -ForegroundColor Red
        Wait-UserPause -Message "<< 按 Enter 繼續 >>"
    }
    return $false
}

function Confirm-WinGetReady {
    if ($script:WinGetChecked) { return $true }
    Write-Host "[INFO] 驗證 WinGet 套件管理員..." -ForegroundColor DarkGray

    $wg = Get-Command winget -ErrorAction SilentlyContinue
    if (-not $wg) {
        Write-Host "[FIX] 嘗試重新註冊 App Installer..." -ForegroundColor Yellow
        Get-AppxPackage -AllUsers Microsoft.DesktopAppInstaller | ForEach-Object {
            Add-AppxPackage -DisableDevelopmentMode -Register (Join-Path $_.InstallLocation "AppXManifest.xml") -ErrorAction SilentlyContinue
        }
        Start-Sleep -Seconds 2
        $wg = Get-Command winget -ErrorAction SilentlyContinue
    }

    if (-not $wg) {
        Write-Host "[ERR] WinGet 無法使用，請至 Microsoft Store 更新「應用程式安裝程式 (App Installer)」。" -ForegroundColor Red
        Wait-UserPause -Message "<< 按 Enter 繼續 >>"
        return $false
    }

    winget source list >$null 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Host "[FIX] 重置並更新 WinGet 來源..." -ForegroundColor Yellow
        winget source reset --force >$null 2>&1
        winget source update >$null 2>&1
    }

    $script:WinGetChecked = $true
    return $true
}

function Get-InstalledWinGetIds {
    param([switch]$ForceRefresh)
    if ($script:InstalledIdSet -and -not $ForceRefresh) {
        return ,$script:InstalledIdSet
    }

    $set = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)

    # 1. 透過 WinGet 匯出 JSON 清單（結構化輸出，不受視窗寬度影響，也不會改變視窗大小）
    $tmpJson = Join-Path $env:TEMP "winget_installed_$([guid]::NewGuid().ToString('N')).json"
    try {
        winget export -o "$tmpJson" --accept-source-agreements >$null 2>&1
        if (Test-Path $tmpJson) {
            $exportData = Get-Content $tmpJson -Raw -Encoding UTF8 | ConvertFrom-Json
            foreach ($src in $exportData.Sources) {
                foreach ($pkg in $src.Packages) {
                    if ($pkg.PackageIdentifier) {
                        [void]$set.Add($pkg.PackageIdentifier)
                    }
                }
            }
        }
    } catch {
        # 忽略匯出異常
    } finally {
        if (Test-Path $tmpJson) { Remove-Item $tmpJson -Force -ErrorAction SilentlyContinue }
    }

    # 2. 內建 Store App 偵測（限定查詢 Microsoft.* 套件以加快掃描速度）
    $appxMap = @{
        "Microsoft.Paint"             = "9PCFS5B6T720"
        "Microsoft.WindowsCalculator" = "9WZDNCRFHVN5"
        "Microsoft.Windows.Photos"    = "9FZBMKLG03D3"
        "Microsoft.ScreenSketch"      = "9MZ95KL8MR0L"
        "Microsoft.WindowsTerminal"   = "9NBLGGH4MS6B"
        "Microsoft.PowerToys"         = "Microsoft.PowerToys"
    }
    $installedAppx = @(Get-AppxPackage -Name "Microsoft.*" -ErrorAction SilentlyContinue).Name
    foreach ($key in $appxMap.Keys) {
        if ($installedAppx -contains $key) {
            [void]$set.Add($appxMap[$key])
        }
    }

    # 3. 常見傳統安裝路徑補齊
    if ((Test-Path "$env:ProgramFiles\7-Zip\7z.exe") -or (Test-Path "${env:ProgramFiles(x86)}\7-Zip\7z.exe")) {
        [void]$set.Add("7zip.7zip")
    }
    if ((Test-Path "$env:ProgramFiles\PowerToys\PowerToys.exe") -or (Test-Path "$env:LOCALAPPDATA\PowerToys\PowerToys.exe")) {
        [void]$set.Add("Microsoft.PowerToys")
    }

    $script:InstalledIdSet = $set
    return ,$set
}

function Set-RegistryValue {
    param(
        [string]$Path,
        [string]$Name,
        [object]$Value,
        [string]$Type = "DWord"
    )
    if (-not (Test-Path $Path)) {
        New-Item -Path $Path -Force | Out-Null
    }
    New-ItemProperty -Path $Path -Name $Name -Value $Value -PropertyType $Type -Force | Out-Null
}

Export-ModuleMember -Function Get-WinToolConfig, Get-AppVersion, Get-SystemSummary, Test-InternetConnection, Confirm-WinGetReady, Get-InstalledWinGetIds, Set-RegistryValue