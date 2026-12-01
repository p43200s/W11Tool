@echo off
chcp 65001 >nul
net session >nul 2>&1 || (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)
set "WIN_TOOL_ROOT=%~dp0"
if "%WIN_TOOL_ROOT:~-1%"=="\" set "WIN_TOOL_ROOT=%WIN_TOOL_ROOT:~0,-1%"
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "try { & '%WIN_TOOL_ROOT%\_src\core_menu.ps1' } catch { Write-Host \"`n[FATAL ERROR] $($_.Exception.Message)\" -ForegroundColor Red; Write-Host $_.ScriptStackTrace -ForegroundColor DarkGray; Read-Host '按 Enter 結束' }"