param([string]$RootDir = (Split-Path -Parent $PSScriptRoot))
$ErrorActionPreference = "Stop"

$modulesDir = Join-Path $RootDir "_src"
$configPath = Join-Path $modulesDir "config.psd1"
$configRaw  = Get-Content $configPath -Raw -Encoding UTF8
$configData = Import-PowerShellDataFile -Path $configPath

$verTag  = $configData.DefaultVer
$batName = "W11Tool_$verTag.bat"
$batPath = Join-Path $RootDir $batName
$ps1Name = "W11Tool.ps1"
$ps1Path = Join-Path $RootDir $ps1Name

Write-Host "[INFO] 正在組裝單一執行檔 ($batName 與 $ps1Name)..." -ForegroundColor Cyan

# ==========================================
# 1. 組裝共用 PowerShell 核心腳本內容 (純文字合併)
# ==========================================
$coreChunks = [System.Collections.Generic.List[string]]::new()

# 注入全域設定與版本
$coreChunks.Add('$global:WinToolConfig = ' + $configRaw.Trim())
$coreChunks.Add('$global:WinToolVersion = "' + $verTag + '"')

# 明確定義模組與功能腳本載入優先順序（排除進入點與開發工具）
$priorityMap = @{
    "core_utils.psm1" = 1
    "ui_core.psm1"    = 2
}

$sourceFiles = Get-ChildItem -Path $modulesDir -File | Where-Object {
    $_.Extension -in @(".psm1", ".ps1") -and
    $_.Name -ne "core_menu.ps1" -and
    $_.Name -notlike "dev_*"
} | Sort-Object {
    if ($priorityMap.ContainsKey($_.Name)) { $priorityMap[$_.Name] }
    elseif ($_.Extension -eq ".psm1") { 10 }
    else { 20 }
}, Name

foreach ($file in $sourceFiles) {
    $raw = Get-Content $file.FullName -Raw -Encoding UTF8
    if ($file.Extension -eq ".psm1") {
        $raw = $raw -replace '(?m)^\s*Export-ModuleMember.*$', ''
    }
    $coreChunks.Add("# --- $($file.Name) ---")
    $coreChunks.Add($raw.Trim())
}

# 最後放入主進入點 core_menu.ps1，並剔除開發期動態載入區塊
$menuRaw = Get-Content (Join-Path $modulesDir "core_menu.ps1") -Raw -Encoding UTF8
$menuRaw = $menuRaw -replace '(?s)# <DEV_ONLY_START>.*?# <DEV_ONLY_END>\r?\n?', ''
$coreChunks.Add("# --- core_menu.ps1 ---")
$coreChunks.Add($menuRaw.Trim())

$coreBody = $coreChunks -join "`r`n`r`n"

# ==========================================
# 2. 輸出 Polyglot 單一執行檔 (.bat)
# ==========================================
$batHeader = @'
<# :
@echo off
chcp 65001 >nul
net session >nul 2>&1
if errorlevel 1 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)
set "WIN_TOOL_ROOT=%~dp0"
if "%WIN_TOOL_ROOT:~-1%"=="\" set "WIN_TOOL_ROOT=%WIN_TOOL_ROOT:~0,-1%"
set "WIN_TOOL_FILE=%~f0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "try { & '%WIN_TOOL_ROOT%\_src\core_menu.ps1' } catch { Write-Host \"`n[FATAL ERROR] $($_.Exception.Message)\" -ForegroundColor Red; Write-Host $_.ScriptStackTrace -ForegroundColor DarkGray; Read-Host '按 Enter 結束' }"
exit /b %ERRORLEVEL%
#>
'@

# ==========================================
# 3. 輸出純 PowerShell 單一腳本 (.ps1)
# ==========================================
$ps1Header = @"
# W11Tool v$verTag (Standalone PowerShell Edition)
`$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not `$isAdmin) {
    if (`$PSCommandPath) {
        Start-Process powershell.exe -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File ```"`$PSCommandPath```"" -Verb RunAs
        exit
    } else {
        Write-Warning "偵測到目前非系統管理員權限，請以「系統管理員身分」開啟終端機後再執行遠端指令！"
        return
    }
}
if ([string]::IsNullOrWhiteSpace(`$env:WIN_TOOL_ROOT)) {
    `$env:WIN_TOOL_ROOT = if (`$PSCommandPath) { Split-Path -Parent `$PSCommandPath } else { "C:\Tools\W11Tool" }
}
if (-not (Test-Path `$env:WIN_TOOL_ROOT)) { New-Item -Path `$env:WIN_TOOL_ROOT -ItemType Directory -Force | Out-Null }
if (`$PSCommandPath) { `$env:WIN_TOOL_FILE = `$PSCommandPath }
"@

# 寫入檔案：.bat 維持無 BOM（避免 cmd.exe 誤判首行）；.ps1 加上 BOM（讓 PS 5.1 正確識別 UTF-8）
[System.IO.File]::WriteAllText($batPath, "$batHeader`r`n`r`n$coreBody`r`n", (New-Object System.Text.UTF8Encoding $false))
[System.IO.File]::WriteAllText($ps1Path, "$ps1Header`r`n`r`n$coreBody`r`n", (New-Object System.Text.UTF8Encoding $true))

$batSizeKB = [Math]::Round((Get-Item $batPath).Length / 1KB, 1)
$ps1SizeKB = [Math]::Round((Get-Item $ps1Path).Length / 1KB, 1)

Write-Host "[SUCCESS] 打包完成：" -ForegroundColor Green
Write-Host "  1. 批次執行檔：$batName ($batSizeKB KB)" -ForegroundColor Cyan
Write-Host "  2. 純腳本檔案：$ps1Name ($ps1SizeKB KB)" -ForegroundColor Cyan