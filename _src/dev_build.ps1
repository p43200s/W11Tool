param([string]$RootDir = (Split-Path -Parent $PSScriptRoot))
$ErrorActionPreference = "Stop"

$modulesDir = Join-Path $RootDir "_src"
$configPath = Join-Path $modulesDir "core_config.psd1"
$configRaw  = Get-Content $configPath -Raw -Encoding UTF8
$configData = Import-PowerShellDataFile -Path $configPath

$verTag = $configData.DefaultVer

$batName = "W11Tool_$verTag.bat"
$batPath = Join-Path $RootDir $batName

$ps1Name = "W11Tool.ps1"
$ps1Path = Join-Path $RootDir $ps1Name

Write-Host "[INFO] 正在動態組裝單一執行檔 ($batName 與 $ps1Name)..." -ForegroundColor Cyan

# 依相依順序動態掃描並封裝所有 .psm1 模組
$psmOrdered = @(
    "core_utils.psm1",
    "ui_engine.psm1",
    "core_downloader.psm1",
    "core_github_api.psm1"
)
$allPsm = Get-ChildItem -Path $modulesDir -Filter "*.psm1" | Sort-Object {
    $idx = $psmOrdered.IndexOf($_.Name)
    if ($idx -ge 0) { $idx } else { 999 }
}, Name

# ==========================================
# 1. 組裝共用 PowerShell 核心腳本內容
# ==========================================
$coreSb = New-Object System.Text.StringBuilder

# 注入全域設定與版本
[void]$coreSb.AppendLine('$global:WinToolConfig = ' + $configRaw)
[void]$coreSb.AppendLine('$global:WinToolVersion = "' + $verTag + '"')

# 動態注入所有 .psm1 模組
foreach ($psm in $allPsm) {
    $modName = "WinTool" + (Get-Culture).TextInfo.ToTitleCase($psm.BaseName)
    $psmRaw  = (Get-Content $psm.FullName -Raw -Encoding UTF8) -replace '(?m)^\s*Export-ModuleMember.*$', ''
    $psmB64  = [Convert]::ToBase64String([System.Text.Encoding]::UTF8.GetBytes($psmRaw))
    [void]$coreSb.AppendLine("`$src_$($psm.BaseName) = [System.Text.Encoding]::UTF8.GetString([Convert]::FromBase64String(`"$psmB64`"))")
    [void]$coreSb.AppendLine("New-Module -Name `"$modName`" -ScriptBlock ([ScriptBlock]::Create(`$src_$($psm.BaseName))) | Import-Module -Force")
}

# 動態注入所有功能 .ps1 腳本 (排除 core_menu.ps1 與 dev_*，最後再放入 core_menu.ps1)
$featureScripts = Get-ChildItem -Path $modulesDir -Filter "*.ps1" | Where-Object { $_.Name -ne "core_menu.ps1" -and $_.Name -notlike "dev_*" } | Sort-Object Name
foreach ($scr in $featureScripts) {
    [void]$coreSb.AppendLine((Get-Content $scr.FullName -Raw -Encoding UTF8))
}

$menuRaw = Get-Content (Join-Path $modulesDir "core_menu.ps1") -Raw -Encoding UTF8
$menuRaw = $menuRaw -replace '(?s)# <DEV_ONLY_START>.*?# <DEV_ONLY_END>\r?\n?', ''
[void]$coreSb.AppendLine($menuRaw)

$coreBody = $coreSb.ToString()

# ==========================================
# 2. 輸出 Polyglot 單一執行檔 (.bat)
# ==========================================
$batSb = New-Object System.Text.StringBuilder
[void]$batSb.AppendLine('<# :')
[void]$batSb.AppendLine('@echo off')
[void]$batSb.AppendLine('chcp 65001 >nul')
[void]$batSb.AppendLine('net session >nul 2>&1')
[void]$batSb.AppendLine('if errorlevel 1 (')
[void]$batSb.AppendLine('    powershell -NoProfile -Command "Start-Process -FilePath ''%~f0'' -Verb RunAs"')
[void]$batSb.AppendLine('    exit /b')
[void]$batSb.AppendLine(')')
[void]$batSb.AppendLine('set "WIN_TOOL_ROOT=%~dp0"')
[void]$batSb.AppendLine('if "%WIN_TOOL_ROOT:~-1%"=="\" set "WIN_TOOL_ROOT=%WIN_TOOL_ROOT:~0,-1%"')
[void]$batSb.AppendLine('set "WIN_TOOL_FILE=%~f0"')
[void]$batSb.AppendLine('powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "try { & ([ScriptBlock]::Create((Get-Content -LiteralPath $env:WIN_TOOL_FILE -Raw -Encoding UTF8))) } catch { Write-Host \"`n[FATAL ERROR] $($_.Exception.Message)\" -ForegroundColor Red; Write-Host $_.ScriptStackTrace -ForegroundColor DarkGray; Read-Host ''按 Enter 結束'' }"')
[void]$batSb.AppendLine('exit /b %ERRORLEVEL%')
[void]$batSb.AppendLine('#>')
[void]$batSb.AppendLine('')
[void]$batSb.Append($coreBody)

# ==========================================
# 3. 輸出純 PowerShell 單一腳本 (.ps1)
# ==========================================
$ps1Sb = New-Object System.Text.StringBuilder
[void]$ps1Sb.AppendLine('# W11Tool v' + $verTag + ' (Standalone PowerShell Edition)')
[void]$ps1Sb.AppendLine('$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)')
[void]$ps1Sb.AppendLine('if (-not $isAdmin) {')
[void]$ps1Sb.AppendLine('    if ($PSCommandPath) {')
[void]$ps1Sb.AppendLine('        Start-Process powershell.exe -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`"" -Verb RunAs')
[void]$ps1Sb.AppendLine('        exit')
[void]$ps1Sb.AppendLine('    } else {')
[void]$ps1Sb.AppendLine('        Write-Warning "偵測到目前非系統管理員權限，請以「系統管理員身分」開啟終端機後再執行遠端指令！"')
[void]$ps1Sb.AppendLine('        return')
[void]$ps1Sb.AppendLine('    }')
[void]$ps1Sb.AppendLine('}')
[void]$ps1Sb.AppendLine('if ([string]::IsNullOrWhiteSpace($env:WIN_TOOL_ROOT)) {')
[void]$ps1Sb.AppendLine('    $env:WIN_TOOL_ROOT = if ($PSCommandPath) { Split-Path -Parent $PSCommandPath } else { "C:\Tools\W11Tool" }')
[void]$ps1Sb.AppendLine('}')
[void]$ps1Sb.AppendLine('if (-not (Test-Path $env:WIN_TOOL_ROOT)) { New-Item -Path $env:WIN_TOOL_ROOT -ItemType Directory -Force | Out-Null }')
[void]$ps1Sb.AppendLine('if ($PSCommandPath) { $env:WIN_TOOL_FILE = $PSCommandPath }')
[void]$ps1Sb.AppendLine('')
[void]$ps1Sb.Append($coreBody)

# 寫入檔案：.bat 必須維持無 BOM（避免 cmd.exe 誤判首行）；.ps1 必須加上 BOM（讓 PS 5.1 正確識別 UTF-8）
$utf8NoBom   = New-Object System.Text.UTF8Encoding $false
$utf8WithBom = New-Object System.Text.UTF8Encoding $true

[System.IO.File]::WriteAllText($batPath, $batSb.ToString(), $utf8NoBom)
[System.IO.File]::WriteAllText($ps1Path, $ps1Sb.ToString(), $utf8WithBom)

$batSizeKB = [Math]::Round((Get-Item $batPath).Length / 1KB, 1)
$ps1SizeKB = [Math]::Round((Get-Item $ps1Path).Length / 1KB, 1)

Write-Host "[SUCCESS] 打包完成：" -ForegroundColor Green
Write-Host "  1. 批次執行檔：$batName ($batSizeKB KB)" -ForegroundColor Cyan
Write-Host "  2. 純腳本檔案：$ps1Name ($ps1SizeKB KB)" -ForegroundColor Cyan