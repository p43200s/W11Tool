# ==============================================================================
# ui_engine.psm1 - W11Tool 終端機無閃爍互動 UI 引擎 (v0.4.0)
# 支援：全形/半形字寬精準對齊、單選游標選單、雙區雙欄/雙行多選分頁引擎
# ==============================================================================

$global:WinToolWidth = 100

# ==============================================================================
# 0. 終端機 IME 輸入法狀態控制（進入選單自動切英文，避免注音攔截空白鍵）
# ==============================================================================
if (-not ([System.Management.Automation.PSTypeName]'WinToolImeHelper').Type) {
    Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;

public static class WinToolImeHelper {
    [DllImport("kernel32.dll")]
    private static extern IntPtr GetConsoleWindow();

    [DllImport("user32.dll")]
    private static extern IntPtr GetForegroundWindow();

    [DllImport("imm32.dll")]
    private static extern IntPtr ImmGetDefaultIMEWnd(IntPtr hWnd);

    [DllImport("user32.dll", CharSet = CharSet.Auto)]
    private static extern IntPtr SendMessage(IntPtr hWnd, uint Msg, IntPtr wParam, IntPtr lParam);

    [DllImport("user32.dll")]
    private static extern short GetAsyncKeyState(int vKey);

    private const uint WM_IME_CONTROL = 0x0283;
    private const int IMC_GETOPENSTATUS = 0x0005;
    private const int IMC_SETOPENSTATUS = 0x0006;
    private const int VK_SPACE = 0x20;

    private static IntPtr GetTargetImeWindow() {
        IntPtr hWnd = GetConsoleWindow();
        if (hWnd == IntPtr.Zero) hWnd = GetForegroundWindow();
        if (hWnd == IntPtr.Zero) return IntPtr.Zero;
        return ImmGetDefaultIMEWnd(hWnd);
    }

    public static bool SetEnglishMode() {
        try {
            IntPtr imeWnd = GetTargetImeWindow();
            if (imeWnd == IntPtr.Zero) return false;
            bool wasOpen = SendMessage(imeWnd, WM_IME_CONTROL, (IntPtr)IMC_GETOPENSTATUS, IntPtr.Zero) != IntPtr.Zero;
            if (wasOpen) {
                SendMessage(imeWnd, WM_IME_CONTROL, (IntPtr)IMC_SETOPENSTATUS, IntPtr.Zero);
            }
            return wasOpen;
        } catch {
            return false;
        }
    }

    public static void RestoreImeMode(bool shouldOpen) {
        if (!shouldOpen) return;
        try {
            IntPtr imeWnd = GetTargetImeWindow();
            if (imeWnd != IntPtr.Zero) {
                SendMessage(imeWnd, WM_IME_CONTROL, (IntPtr)IMC_SETOPENSTATUS, (IntPtr)1);
            }
        } catch {}
    }

    public static bool IsPhysicalSpacePressed() {
        try {
            return (GetAsyncKeyState(VK_SPACE) & 0x8000) != 0;
        } catch {
            return false;
        }
    }
}
"@ -ErrorAction SilentlyContinue
}

# ==============================================================================
# 1. 寬字元計算、截斷與基礎排版輔助
# ==============================================================================
function Get-LineDivider {
    param([string]$Char = "─")
    return ($Char * $global:WinToolWidth)
}

function Get-VisualWidth {
    param([string]$Text)
    if ([string]::IsNullOrEmpty($Text)) { return 0 }
    $visWidth = 0
    foreach ($char in $Text.ToCharArray()) {
        $code = [int]$char
        if (($code -ge 0x1100 -and $code -le 0x115F) -or
            ($code -ge 0x2E80 -and $code -le 0x9FFF) -or
            ($code -ge 0xAC00 -and $code -le 0xD7AF) -or
            ($code -ge 0xF900 -and $code -le 0xFAFF) -or
            ($code -ge 0xFE10 -and $code -le 0xFE19) -or
            ($code -ge 0xFE30 -and $code -le 0xFE6F) -or
            ($code -ge 0xFF00 -and $code -le 0xFF60) -or
            ($code -ge 0xFFE0 -and $code -le 0xFFE6)) {
            $visWidth += 2
        } else {
            $visWidth += 1
        }
    }
    return $visWidth
}

function Limit-StringDisplayWidth {
    param(
        [string]$Text,
        [int]$MaxWidth
    )
    if ([string]::IsNullOrEmpty($Text) -or $MaxWidth -le 0) { return "" }
    if ((Get-VisualWidth -Text $Text) -le $MaxWidth) { return $Text }
    if ($MaxWidth -le 3) { return "." * $MaxWidth }

    $targetW = $MaxWidth - 3
    $accW    = 0
    $sb      = [System.Text.StringBuilder]::new()

    foreach ($char in $Text.ToCharArray()) {
        $charW = Get-VisualWidth -Text ([string]$char)
        if (($accW + $charW) -gt $targetW) { break }
        [void]$sb.Append($char)
        $accW += $charW
    }
    return "$($sb.ToString())..."
}

function Format-PadRight {
    param(
        [string]$Text,
        [int]$Width
    )
    $clipped  = Limit-StringDisplayWidth -Text $Text -MaxWidth $Width
    $visWidth = Get-VisualWidth -Text $clipped
    $pad      = [Math]::Max(0, $Width - $visWidth)
    return $clipped + (" " * $pad)
}

function Write-Status {
    param(
        [ValidateSet("INFO", "OK", "WARN", "ERR", "STEP")]
        [string]$Level = "INFO",
        [string]$Message
    )
    $colorMap = @{
        "INFO" = "Cyan"
        "OK"   = "Green"
        "WARN" = "Yellow"
        "ERR"  = "Red"
        "STEP" = "Magenta"
    }
    Write-Host "[$Level] " -NoNewline -ForegroundColor $colorMap[$Level]
    Write-Host $Message
}

function Show-Header {
    param(
        [string]$Subtitle = "",
        [string]$RightTag = "",
        [string]$RootDir = $env:WIN_TOOL_ROOT
    )
    Clear-Host
    $cfg = Get-WinToolConfig -RootDir $RootDir
    $ver = Get-AppVersion -RootDir $RootDir
    $div = Get-LineDivider
    $w   = [int]$global:WinToolWidth

    Write-Host $div -ForegroundColor DarkCyan
    $baseTitle = " $($cfg.AppName) v$ver"
    $leftTitle = if ($Subtitle) { "$baseTitle  ›  $Subtitle" } else { $baseTitle }

    if (-not [string]::IsNullOrWhiteSpace($RightTag)) {
        $rightStr = "$RightTag "
        $rightW   = Get-VisualWidth -Text $rightStr
        $leftW    = [Math]::Max(10, $w - $rightW)
        Write-Host -NoNewline (Format-PadRight -Text $leftTitle -Width $leftW) -ForegroundColor Cyan
        Write-Host $rightStr -ForegroundColor Yellow
    } else {
        Write-Host $leftTitle -ForegroundColor Cyan
    }
    Write-Host $div -ForegroundColor DarkCyan
}

function Show-Footer {
    param([string]$HintText = " [ 0] 返回主選單")
    $div = Get-LineDivider
    if ($HintText) {
        Write-Host $div -ForegroundColor DarkCyan
        Write-Host $HintText -ForegroundColor DarkGray
    }
    Write-Host $div -ForegroundColor DarkCyan
}

function Wait-UserPause {
    param([string]$Message = "<< 按 Enter 繼續 >>")
    Write-Host ""
    Write-Host $Message -ForegroundColor Yellow
    while ($true) {
        $key = [Console]::ReadKey($true)
        if ($key.Key -eq [ConsoleKey]::Enter) { break }
    }
}

# ==============================================================================
# 2. 單選游標選單引擎 (Invoke-CursorMenu)
#    支援 ↑/↓ 移動游標 ▶、Enter 執行、Esc / 0 返回、單鍵與雙位數快捷鍵 (如 99)
# ==============================================================================
function Write-CursorMenuRow {
    param(
        [hashtable]$Item,
        [int]$KeyColWidth,
        [int]$Width,
        [bool]$IsSelected,
        [int]$CursorY = -1,
        [bool]$ShowDesc = $false
    )

    if ($CursorY -ge 0) {
        try { [Console]::SetCursorPosition(0, $CursorY) } catch {}
    }

    $pointer = if ($IsSelected) { " ▶ " } else { "   " }
    $keyStr  = if ($Item.Key) { ([string]$Item.Key).ToUpper() } else { "" }
    $keyBox  = if ($keyStr.Length -ge 2) { "[$keyStr]" } else { "[ $keyStr]" }
    $keyText = Format-PadRight -Text $keyBox -Width $KeyColWidth

    $labelText = [string]$Item.Label
    $descText  = if ($ShowDesc -and $Item.Desc) { [string]$Item.Desc } else { "" }
    $tagText   = if ($Item.Tag)  { [string]$Item.Tag }  else { "" }

    $usedW = (Get-VisualWidth -Text $pointer) + $KeyColWidth + 1
    $tagW  = if ($tagText) { (Get-VisualWidth -Text $tagText) + 2 } else { 0 }
    $mainW = [Math]::Max(10, $Width - $usedW - $tagW)

    if ($IsSelected) {
        $bg = "DarkCyan"
        Write-Host $pointer -NoNewline -ForegroundColor Yellow -BackgroundColor $bg
        Write-Host "$keyText " -NoNewline -ForegroundColor Yellow -BackgroundColor $bg

        if ($descText) {
            $lblPart = "$labelText  "
            $lblW    = Get-VisualWidth -Text $lblPart
            if ($lblW -lt ($mainW - 6)) {
                $remDesc = Limit-StringDisplayWidth -Text $descText -MaxWidth ($mainW - $lblW)
                $padLen  = [Math]::Max(0, $mainW - $lblW - (Get-VisualWidth -Text $remDesc))
                Write-Host $lblPart -NoNewline -ForegroundColor White -BackgroundColor $bg
                Write-Host ($remDesc + (" " * $padLen)) -NoNewline -ForegroundColor Gray -BackgroundColor $bg
            } else {
                Write-Host (Format-PadRight -Text $labelText -Width $mainW) -NoNewline -ForegroundColor White -BackgroundColor $bg
            }
        } else {
            Write-Host (Format-PadRight -Text $labelText -Width $mainW) -NoNewline -ForegroundColor White -BackgroundColor $bg
        }

        if ($tagText) {
            $tagFg = if ($Item.TagColor) { $Item.TagColor } else { "Green" }
            Write-Host " $tagText " -ForegroundColor $tagFg -BackgroundColor $bg
        } else {
            Write-Host "" -BackgroundColor $bg
        }
    } else {
        Write-Host $pointer -NoNewline -ForegroundColor Cyan
        Write-Host "$keyText " -NoNewline -ForegroundColor Yellow

        if ($descText) {
            $lblPart = "$labelText  "
            $lblW    = Get-VisualWidth -Text $lblPart
            if ($lblW -lt ($mainW - 6)) {
                $remDesc = Limit-StringDisplayWidth -Text $descText -MaxWidth ($mainW - $lblW)
                $padLen  = [Math]::Max(0, $mainW - $lblW - (Get-VisualWidth -Text $remDesc))
                Write-Host $lblPart -NoNewline -ForegroundColor White
                Write-Host ($remDesc + (" " * $padLen)) -NoNewline -ForegroundColor DarkGray
            } else {
                Write-Host (Format-PadRight -Text $labelText -Width $mainW) -NoNewline -ForegroundColor White
            }
        } else {
            Write-Host (Format-PadRight -Text $labelText -Width $mainW) -NoNewline -ForegroundColor White
        }

        if ($tagText) {
            $tagFg = if ($Item.TagColor) { $Item.TagColor } else { "Green" }
            Write-Host " $tagText " -ForegroundColor $tagFg
        } else {
            Write-Host ""
        }
    }
}

function Invoke-CursorMenu {
    param(
        [string]$Subtitle = "",
        [array]$MenuItems,
        [array]$FooterItems = @(
            @{ Key = "0"; Label = "返回主選單"; Action = { return "RETURN" }; NoPause = $true }
        ),
        [scriptblock]$RenderHeaderExtra = $null,
        [scriptblock]$CustomKeyHandler = $null,
        [string]$RootDir = $env:WIN_TOOL_ROOT
    )

    $w             = [int]$global:WinToolWidth
    $selectedIndex = 0
    $digitBuffer   = ""
    $lastDigitTime = [DateTime]::MinValue
    $showInlineDesc = $false

    while ($true) {
        Show-Header -Subtitle $Subtitle -RootDir $RootDir

        if ($null -ne $RenderHeaderExtra) {
            & $RenderHeaderExtra
        }

        $selectableEntries = [System.Collections.Generic.List[PSCustomObject]]::new()

        # 計算快捷鍵欄位寬度
        $keyColWidth = 4
        foreach ($m in @($MenuItems) + @($FooterItems)) {
            if ($null -ne $m -and -not $m.Separator -and $m.Key) {
                $kStr = ([string]$m.Key).Trim()
                $boxW = if ($kStr.Length -ge 2) { $kStr.Length + 2 } else { 4 }
                if ($boxW -gt $keyColWidth) { $keyColWidth = $boxW }
            }
        }

        # 繪製主選單區
        foreach ($item in $MenuItems) {
            if ($null -eq $item) { continue }
            if ($item.Separator) {
                Write-Host ""
                continue
            }
            $rowY = -1
            try { $rowY = [Console]::CursorTop } catch {}
            [void]$selectableEntries.Add([PSCustomObject]@{
                Item    = $item
                CursorY = $rowY
            })
            Write-CursorMenuRow -Item $item -KeyColWidth $keyColWidth -Width $w -IsSelected $false -ShowDesc $showInlineDesc
        }

        # 繪製底部功能區（如返回 / 離開）
        if ($null -ne $FooterItems -and $FooterItems.Count -gt 0) {
            Write-Host (Get-LineDivider) -ForegroundColor DarkCyan
            foreach ($fItem in $FooterItems) {
                if ($null -eq $fItem) { continue }
                $fRowY = -1
                try { $fRowY = [Console]::CursorTop } catch {}
                [void]$selectableEntries.Add([PSCustomObject]@{
                    Item    = $fItem
                    CursorY = $fRowY
                })
                Write-CursorMenuRow -Item $fItem -KeyColWidth $keyColWidth -Width $w -IsSelected $false -ShowDesc $showInlineDesc
            }
        }

        # 繪製動態功能說明列
        Write-Host (Get-LineDivider) -ForegroundColor DarkCyan
        $descBarY = -1
        try { $descBarY = [Console]::CursorTop } catch {}
        Write-Host ""
        Write-Host (Get-LineDivider) -ForegroundColor DarkCyan
        $modeLabel = if ($showInlineDesc) { "隱藏列表說明" } else { "顯示全部說明" }
        Write-Host " 操作提示：↑↓ 移動游標  │  Enter 確認  │  H $modeLabel  │  Esc / 0 返回" -ForegroundColor DarkGray
        Write-Host (Get-LineDivider) -ForegroundColor DarkCyan
        $bottomY = -1
        try { $bottomY = [Console]::CursorTop } catch {}

        if ($selectableEntries.Count -eq 0) { return }
        if ($selectedIndex -ge $selectableEntries.Count) {
            $selectedIndex = $selectableEntries.Count - 1
        }

        # 局部更新底部說明列的閉包
        $updateDescBar = {
            param([hashtable]$TargetItem)
            if ($descBarY -ge 0) {
                try { [Console]::SetCursorPosition(0, $descBarY) } catch {}
                $descTxt = if ($TargetItem.Desc) { $TargetItem.Desc } else { $TargetItem.Label }
                $lineOut = Format-PadRight -Text " 說明：$descTxt" -Width $w
                Write-Host $lineOut -NoNewline -ForegroundColor Cyan
            }
        }

        # 高亮初始選取列並更新底部說明
        $initEntry = $selectableEntries[$selectedIndex]
        Write-CursorMenuRow -Item $initEntry.Item -KeyColWidth $keyColWidth -Width $w -IsSelected $true -CursorY $initEntry.CursorY -ShowDesc $showInlineDesc
        & $updateDescBar $initEntry.Item

        $digitBuffer = ""

        $wasImeOpen = [WinToolImeHelper]::SetEnglishMode()
        try { [Console]::CursorVisible = $false } catch {}
        try {
            while ($true) {
                $keyInfo   = [Console]::ReadKey($true)
                $vKey      = $keyInfo.Key
                $charUpper = ([string]$keyInfo.KeyChar).ToUpper()

                # 0. H 鍵切換是否在列表右側展開所有說明文字
                if ($vKey -eq [ConsoleKey]::H) {
                    $hasHotkeyH = $selectableEntries | Where-Object { $_.Item.Key -and $_.Item.Key.ToUpper() -eq "H" }
                    if ($null -eq $hasHotkeyH) {
                        $showInlineDesc = -not $showInlineDesc
                        break
                    }
                }

                # 1. 上下方向鍵移動游標
                if ($vKey -eq [ConsoleKey]::UpArrow) {
                    $digitBuffer = ""
                    $prevIdx = $selectedIndex
                    $selectedIndex = if ($selectedIndex -gt 0) { $selectedIndex - 1 } else { $selectableEntries.Count - 1 }
                    if ($prevIdx -ne $selectedIndex) {
                        $oldE = $selectableEntries[$prevIdx]
                        $newE = $selectableEntries[$selectedIndex]
                        Write-CursorMenuRow -Item $oldE.Item -KeyColWidth $keyColWidth -Width $w -IsSelected $false -CursorY $oldE.CursorY -ShowDesc $showInlineDesc
                        Write-CursorMenuRow -Item $newE.Item -KeyColWidth $keyColWidth -Width $w -IsSelected $true -CursorY $newE.CursorY -ShowDesc $showInlineDesc
                        & $updateDescBar $newE.Item
                    }
                    continue
                }
                if ($vKey -eq [ConsoleKey]::DownArrow) {
                    $digitBuffer = ""
                    $prevIdx = $selectedIndex
                    $selectedIndex = if ($selectedIndex -lt ($selectableEntries.Count - 1)) { $selectedIndex + 1 } else { 0 }
                    if ($prevIdx -ne $selectedIndex) {
                        $oldE = $selectableEntries[$prevIdx]
                        $newE = $selectableEntries[$selectedIndex]
                        Write-CursorMenuRow -Item $oldE.Item -KeyColWidth $keyColWidth -Width $w -IsSelected $false -CursorY $oldE.CursorY -ShowDesc $showInlineDesc
                        Write-CursorMenuRow -Item $newE.Item -KeyColWidth $keyColWidth -Width $w -IsSelected $true -CursorY $newE.CursorY -ShowDesc $showInlineDesc
                        & $updateDescBar $newE.Item
                    }
                    continue
                }

                # 將游標歸位並恢復顯示後再執行動作或退出
                $restoreCursor = {
                    if ($bottomY -ge 0) { try { [Console]::SetCursorPosition(0, $bottomY) } catch {} }
                    try { [Console]::CursorVisible = $true } catch {}
                }

                # 2. Esc 返回
                if ($vKey -eq [ConsoleKey]::Escape) {
                    & $restoreCursor
                    return
                }

                # 3. Enter 執行目前游標所在項目
                if ($vKey -eq [ConsoleKey]::Enter) {
                    & $restoreCursor
                    $targetItem = $selectableEntries[$selectedIndex].Item
                    if ($targetItem.Action) {
                        try {
                            $res = & $targetItem.Action
                            if ($res -eq "RETURN") { return }
                            if ($res -eq "EXIT")   { exit 0 }
                            if (-not $targetItem.NoPause) {
                                Wait-UserPause
                            }
                        } catch {
                            Write-Host ""
                            Write-Status -Level "ERR" -Message $_.Exception.Message
                            Wait-UserPause
                        }
                    }
                    break
                }

                # 4. 自訂按鍵攔截器（例如主選單的 R 切換即時保護）
                if ($null -ne $CustomKeyHandler) {
                    & $restoreCursor
                    $customRes = & $CustomKeyHandler $keyInfo
                    if ($customRes -eq "RETURN")  { return }
                    if ($customRes -eq "EXIT")    { exit 0 }
                    if ($customRes -eq "REFRESH") { break }
                    try { [Console]::CursorVisible = $false } catch {}
                }

                # 5. 快捷鍵直達（支援單鍵如 1, 0, R 以及雙位數連按如 99）
                if (-not [string]::IsNullOrWhiteSpace($charUpper)) {
                    $now = Get-Date
                    if ($charUpper -match '^\d$') {
                        if (($now - $lastDigitTime).TotalMilliseconds -gt 700) {
                            $digitBuffer = $charUpper
                        } else {
                            $digitBuffer += $charUpper
                        }
                        $lastDigitTime = $now
                    } else {
                        $digitBuffer = $charUpper
                    }

                    # 優先比對完整緩衝區（例如 "99"）
                    $matchedEntry = $selectableEntries | Where-Object {
                        $_.Item.Key -and (([string]$_.Item.Key).ToUpper() -eq $digitBuffer)
                    } | Select-Object -First 1

                    # 若無雙位數匹配且緩衝區為數字，則檢查是否存在以該數字開頭的多位數熱鍵（如 9 -> 等待第二個 9）
                    if ($null -eq $matchedEntry -and $digitBuffer.Length -eq 1 -and $digitBuffer -match '^\d$') {
                        $hasMultiPrefix = $selectableEntries | Where-Object {
                            $_.Item.Key -and $_.Item.Key.Length -gt 1 -and $_.Item.Key.StartsWith($digitBuffer)
                        } | Select-Object -First 1

                        if ($null -ne $hasMultiPrefix) {
                            # 同時先將游標移至單碼匹配項（若有）並短暫等待第二鍵
                            $singleMatch = $selectableEntries | Where-Object {
                                $_.Item.Key -and (([string]$_.Item.Key).ToUpper() -eq $digitBuffer)
                            } | Select-Object -First 1
                            if ($null -eq $singleMatch) {
                                # 等待 450ms 看使用者是否接著按第二碼（例如 9 -> 9）
                                $waitEnd = (Get-Date).AddMilliseconds(450)
                                while ((Get-Date) -lt $waitEnd) {
                                    if ([Console]::KeyAvailable) { break }
                                    Start-Sleep -Milliseconds 25
                                }
                                if ([Console]::KeyAvailable) { continue }
                            }
                        }
                    }

                    if ($null -ne $matchedEntry) {
                        $digitBuffer = ""
                        & $restoreCursor
                        $targetItem = $matchedEntry.Item
                        if ($targetItem.Action) {
                            try {
                                $res = & $targetItem.Action
                                if ($res -eq "RETURN") { return }
                                if ($res -eq "EXIT")   { exit 0 }
                                if (-not $targetItem.NoPause) {
                                    Wait-UserPause
                                }
                            } catch {
                                Write-Host ""
                                Write-Status -Level "ERR" -Message $_.Exception.Message
                                Wait-UserPause
                            }
                        }
                        break
                    }
                }
            }
        }
        finally {
            [WinToolImeHelper]::RestoreImeMode($wasImeOpen)
            try { [Console]::CursorVisible = $true } catch {}
        }
    }
}

# ==============================================================================
# 3. 雙區多選分頁引擎 (Invoke-MultiSelectMenu)
#    支援模式：
#      - DoubleColumn       : 雙欄網格（每頁 24 筆，左右欄 12 列）
#      - SingleColumnDetail : 單欄雙行明細（每頁 6 筆，主列 + 說明列）
#    操作邏輯：
#      - 上半部清單區：↑↓←→ 移動游標、Space / Enter 切換勾選狀態 ([   ] / [ ○ ])
#      - 下半部動作區：從清單區往下移動或按 Tab 快跳進入底部按鈕列，按 Enter 執行
#      - 翻頁與熱鍵：PageUp / PageDown 翻頁（跨頁保留勾選）、單鍵熱鍵直達、Esc 返回
# ==============================================================================
function Format-SelectedIndexSummary {
    param([System.Collections.Generic.HashSet[int]]$SelectedSet)
    if ($null -eq $SelectedSet -or $SelectedSet.Count -eq 0) {
        return "（尚未勾選任何項目）"
    }
    $sorted = @($SelectedSet | Sort-Object)
    $text   = $sorted -join ", "
    return Limit-StringDisplayWidth -Text $text -MaxWidth 62
}

function Write-MultiSelectDoubleCell {
    param(
        [hashtable]$CellData,
        [int]$ColWidth,
        [bool]$IsSelected,
        [bool]$IsChecked
    )
    $pointer = if ($IsSelected) { "▶ " } else { "  " }
    $chkBox  = if ($IsChecked)  { "[○]" } else { "[$([char]0x3000)]" }
    $numStr  = "[{0,2}]" -f $CellData.Number
    $catStr  = if ($CellData.Cat) { "[$($CellData.Cat)] " } else { "" }
    $tagStr  = if ($CellData.Tag) { [string]$CellData.Tag } else { "" }

    $prefixW = 2 + 4 + 1 + 4 + 1 # "▶ " (2) + "[○]" (4) + " " (1) + "[ 1]" (4) + " " (1) = 12
    $tagW    = if ($tagStr) { (Get-VisualWidth -Text $tagStr) + 1 } else { 0 }
    $nameMax = [Math]::Max(6, $ColWidth - $prefixW - $tagW)
    $nameStr = Format-PadRight -Text "$catStr$($CellData.Name)" -Width $nameMax

    if ($IsSelected) {
        $bg = "DarkCyan"
        Write-Host $pointer -NoNewline -ForegroundColor Yellow -BackgroundColor $bg
        Write-Host $chkBox -NoNewline -ForegroundColor $(if ($IsChecked) { "Green" } else { "Gray" }) -BackgroundColor $bg
        Write-Host " $numStr " -NoNewline -ForegroundColor Yellow -BackgroundColor $bg
        Write-Host $nameStr -NoNewline -ForegroundColor White -BackgroundColor $bg
        if ($tagStr) {
            $tagFg = if ($CellData.TagColor) { $CellData.TagColor } else { "Green" }
            Write-Host " $tagStr" -NoNewline -ForegroundColor $tagFg -BackgroundColor $bg
        }
    } else {
        Write-Host $pointer -NoNewline
        Write-Host $chkBox -NoNewline -ForegroundColor $(if ($IsChecked) { "Green" } else { "DarkGray" })
        Write-Host " $numStr " -NoNewline -ForegroundColor Cyan
        Write-Host $nameStr -NoNewline -ForegroundColor White
        if ($tagStr) {
            $tagFg = if ($CellData.TagColor) { $CellData.TagColor } else { "Green" }
            Write-Host " $tagStr" -NoNewline -ForegroundColor $tagFg
        }
    }
}

function Write-MultiSelectDoubleRow {
    param(
        [int]$RowIndex,
        [array]$RowPairs,
        [int]$ColWidth,
        [int]$CursorZone,
        [int]$CursorItemPos,
        [System.Collections.Generic.HashSet[int]]$SelectedSet
    )
    $pair = $RowPairs[$RowIndex]
    if ($pair.CursorY -ge 0) {
        try { [Console]::SetCursorPosition(0, $pair.CursorY) } catch {}
    }

    $leftCell  = $pair.Left
    $leftSel   = ($CursorZone -eq 0 -and $CursorItemPos -eq $leftCell.PagePos)
    $leftChk   = $SelectedSet.Contains($leftCell.Number)
    Write-MultiSelectDoubleCell -CellData $leftCell -ColWidth $ColWidth -IsSelected $leftSel -IsChecked $leftChk

    if ($null -ne $pair.Right) {
        Write-Host " │ " -NoNewline -ForegroundColor DarkGray
        $rightCell = $pair.Right
        $rightSel  = ($CursorZone -eq 0 -and $CursorItemPos -eq $rightCell.PagePos)
        $rightChk  = $SelectedSet.Contains($rightCell.Number)
        Write-MultiSelectDoubleCell -CellData $rightCell -ColWidth $ColWidth -IsSelected $rightSel -IsChecked $rightChk
    } else {
        Write-Host (" " * ($ColWidth + 3)) -NoNewline
    }
    Write-Host ""
}

function Write-MultiSelectDetailRow {
    param(
        [hashtable]$DetailEntry,
        [int]$Width,
        [bool]$IsSelected,
        [bool]$IsChecked,
        [bool]$ShowDesc = $false
    )
    if ($DetailEntry.CursorY -ge 0) {
        try { [Console]::SetCursorPosition(0, $DetailEntry.CursorY) } catch {}
    }

    $pointer = if ($IsSelected) { "▶ " } else { "  " }
    $chkBox  = if ($IsChecked)  { "[○]" } else { "[$([char]0x3000)]" }
    $numStr  = "[{0,2}]" -f $DetailEntry.Number

    $col1W   = 32
    $col2W   = 18
    $col3W   = [Math]::Max(15, $Width - 12 - $col1W - $col2W)

    $nameCol = Format-PadRight -Text $DetailEntry.Name -Width $col1W
    $c2Text  = Format-PadRight -Text ([string]$DetailEntry.Col2) -Width $col2W
    $c3Text  = Format-PadRight -Text ([string]$DetailEntry.Col3) -Width $col3W

    $c2Color = if ($DetailEntry.Col2Color) { $DetailEntry.Col2Color } else { "Cyan" }
    $c3Color = if ($DetailEntry.Col3Color) { $DetailEntry.Col3Color } else { "DarkGray" }

    if ($IsSelected) {
        $bg = "DarkCyan"
        Write-Host $pointer -NoNewline -ForegroundColor Yellow -BackgroundColor $bg
        Write-Host $chkBox -NoNewline -ForegroundColor $(if ($IsChecked) { "Green" } else { "Gray" }) -BackgroundColor $bg
        Write-Host " $numStr " -NoNewline -ForegroundColor Yellow -BackgroundColor $bg
        Write-Host $nameCol -NoNewline -ForegroundColor White -BackgroundColor $bg
        Write-Host $c2Text -NoNewline -ForegroundColor $c2Color -BackgroundColor $bg
        Write-Host $c3Text -ForegroundColor $c3Color -BackgroundColor $bg

        if ($ShowDesc) {
            $descLine = if ($DetailEntry.Desc) { "        └─ $($DetailEntry.Desc)" } else { "" }
            Write-Host (Format-PadRight -Text $descLine -Width $Width) -ForegroundColor Gray -BackgroundColor $bg
        }
    } else {
        Write-Host $pointer -NoNewline
        Write-Host $chkBox -NoNewline -ForegroundColor $(if ($IsChecked) { "Green" } else { "DarkGray" })
        Write-Host " $numStr " -NoNewline -ForegroundColor Cyan
        Write-Host $nameCol -NoNewline -ForegroundColor White
        Write-Host $c2Text -NoNewline -ForegroundColor $c2Color
        Write-Host $c3Text -ForegroundColor $c3Color

        if ($ShowDesc) {
            $descLine = if ($DetailEntry.Desc) { "        └─ $($DetailEntry.Desc)" } else { "" }
            Write-Host (Format-PadRight -Text $descLine -Width $Width) -ForegroundColor DarkGray
        }
    }
}

function Write-MultiSelectActionRow {
    param(
        [hashtable]$ActionBtn,
        [int]$Width,
        [bool]$IsSelected,
        [System.Collections.Generic.HashSet[int]]$SelectedSet
    )
    if ($ActionBtn.CursorY -ge 0) {
        try { [Console]::SetCursorPosition(0, $ActionBtn.CursorY) } catch {}
    }

    $pointer = if ($IsSelected) { " ▶ " } else { "   " }
    $label   = if ($ActionBtn.IsPrimaryExecute) {
        $prefix = if ($ActionBtn.ExecutePrefix) { $ActionBtn.ExecutePrefix } else { "執行已勾選的項目：" }
        $sumStr = Format-SelectedIndexSummary -SelectedSet $SelectedSet
        "$prefix$sumStr"
    } elseif ($ActionBtn.Key) {
        "[{0}] {1}" -f ([string]$ActionBtn.Key).ToUpper(), $ActionBtn.Label
    } else {
        [string]$ActionBtn.Label
    }

    $lineText = Format-PadRight -Text "$pointer$label" -Width $Width

    if ($IsSelected) {
        $bg = "DarkCyan"
        $fg = if ($ActionBtn.IsPrimaryExecute -and $SelectedSet.Count -gt 0) { "Green" } else { "Yellow" }
        Write-Host $lineText -ForegroundColor $fg -BackgroundColor $bg
    } else {
        $fg = if ($ActionBtn.IsPrimaryExecute) {
            if ($SelectedSet.Count -gt 0) { "Green" } else { "DarkGray" }
        } else {
            "White"
        }
        Write-Host $lineText -ForegroundColor $fg
    }
}

function Invoke-MultiSelectMenu {
    param(
        [string]$Subtitle = "",
        [array]$Items,
        [ValidateSet("DoubleColumn", "SingleColumnDetail")]
        [string]$LayoutMode = "DoubleColumn",
        [int]$PageSize = 24,
        [scriptblock]$FormatItem,
        [scriptblock]$RenderHeaderExtra = $null,
        [string]$ExecutePrefix = "執行已勾選的項目：",
        [scriptblock]$OnExecuteSelected,
        [array]$ActionButtons = @(),
        [scriptblock]$CustomKeyHandler = $null,
        [string]$RootDir = $env:WIN_TOOL_ROOT
    )

    $w              = [int]$global:WinToolWidth
    $colWidth       = [Math]::Floor(($w - 3) / 2)
    $selectedSet    = [System.Collections.Generic.HashSet[int]]::new()
    $page           = 0
    $showInlineDesc = $false

    # 游標狀態：Zone 0 = 上半部清單區；Zone 1 = 下半部動作按鈕區
    $cursorZone    = 0
    $cursorItemPos = 0
    $cursorActPos  = 0

    while ($true) {
        # SingleColumnDetail 預設隱藏第二行說明時，單頁顯示數量自動加倍（畫面更緊湊）
        $effPageSize = if ($LayoutMode -eq "SingleColumnDetail" -and -not $showInlineDesc) { $PageSize * 2 } else { $PageSize }
        $totalItems  = $Items.Count
        $totalPages  = [Math]::Max(1, [Math]::Ceiling($totalItems / $effPageSize))
        if ($page -ge $totalPages) { $page = $totalPages - 1 }
        if ($page -lt 0) { $page = 0 }

        $pageTag = if ($totalPages -gt 1) { "第 $($page + 1) / $totalPages 頁 (已勾選 $($selectedSet.Count) 項)" } else { "已勾選 $($selectedSet.Count) 項" }
        Show-Header -Subtitle $Subtitle -RightTag $pageTag -RootDir $RootDir

        if ($null -ne $RenderHeaderExtra) {
            & $RenderHeaderExtra
        }

        $startIdx   = $page * $effPageSize
        $endIdx     = [Math]::Min($startIdx + $effPageSize - 1, $totalItems - 1)
        $pageCount  = if ($totalItems -gt 0) { $endIdx - $startIdx + 1 } else { 0 }

        # 格式化本頁項目
        $pageCells = [System.Collections.Generic.List[hashtable]]::new()
        for ($i = 0; $i -lt $pageCount; $i++) {
            $globalIdx = $startIdx + $i
            $formatted = & $FormatItem $Items[$globalIdx] $globalIdx
            $formatted["Number"]  = $globalIdx + 1
            $formatted["PagePos"] = $i
            [void]$pageCells.Add($formatted)
        }

        if ($pageCount -eq 0) {
            $cursorZone = 1
        } elseif ($cursorItemPos -ge $pageCount) {
            $cursorItemPos = $pageCount - 1
        }

        $rowPairs    = @()
        $halfRows    = 0
        $detailRows  = @()

        # 1. 繪製上半部清單勾選區
        if ($LayoutMode -eq "DoubleColumn") {
            $halfRows = [Math]::Ceiling($pageCount / 2)
            for ($r = 0; $r -lt $halfRows; $r++) {
                $rowY = -1
                try { $rowY = [Console]::CursorTop } catch {}
                $leftCell  = $pageCells[$r]
                $rightPos  = $r + $halfRows
                $rightCell = if ($rightPos -lt $pageCount) { $pageCells[$rightPos] } else { $null }

                $pair = @{
                    RowIndex = $r
                    CursorY  = $rowY
                    Left     = $leftCell
                    Right    = $rightCell
                }
                $rowPairs += $pair
                Write-MultiSelectDoubleRow -RowIndex $r -RowPairs $rowPairs -ColWidth $colWidth -CursorZone $cursorZone -CursorItemPos $cursorItemPos -SelectedSet $selectedSet
            }
        } else {
            for ($i = 0; $i -lt $pageCount; $i++) {
                $rowY = -1
                try { $rowY = [Console]::CursorTop } catch {}
                $entry = $pageCells[$i]
                $entry["CursorY"] = $rowY
                $detailRows += $entry
                $isSel = ($cursorZone -eq 0 -and $cursorItemPos -eq $i)
                $isChk = $selectedSet.Contains($entry.Number)
                Write-MultiSelectDetailRow -DetailEntry $entry -Width $w -IsSelected $isSel -IsChecked $isChk -ShowDesc $showInlineDesc
            }
        }

        # 2. 繪製下半部動作按鈕區
        Write-Host (Get-LineDivider) -ForegroundColor DarkCyan

        $runtimeActions = [System.Collections.Generic.List[hashtable]]::new()
        [void]$runtimeActions.Add(@{
            Id               = "__EXEC__"
            IsPrimaryExecute = $true
            ExecutePrefix    = $ExecutePrefix
            Key              = ""
            Label            = ""
            CursorY          = -1
        })

        foreach ($btn in $ActionButtons) {
            if ($null -eq $btn) { continue }
            [void]$runtimeActions.Add(@{
                Id               = $btn.Id
                IsPrimaryExecute = $false
                Key              = $btn.Key
                Label            = $btn.Label
                Action           = $btn.Action
                CursorY          = -1
            })
        }

        if ($cursorActPos -ge $runtimeActions.Count) {
            $cursorActPos = 0
        }

        for ($a = 0; $a -lt $runtimeActions.Count; $a++) {
            $aY = -1
            try { $aY = [Console]::CursorTop } catch {}
            $runtimeActions[$a].CursorY = $aY
            $isActSel = ($cursorZone -eq 1 -and $cursorActPos -eq $a)
            Write-MultiSelectActionRow -ActionBtn $runtimeActions[$a] -Width $w -IsSelected $isActSel -SelectedSet $selectedSet
        }

        # 3. 繪製底部動態功能說明列
        Write-Host (Get-LineDivider) -ForegroundColor DarkCyan
        $descBarY = -1
        try { $descBarY = [Console]::CursorTop } catch {}
        Write-Host ""
        Write-Host (Get-LineDivider) -ForegroundColor DarkCyan
        $pageNavHint = if ($totalPages -gt 1) { " │ PgUp/PgDn 翻頁" } else { "" }
        $toggleHint  = if ($LayoutMode -eq "SingleColumnDetail") { if ($showInlineDesc) { " │ H 收合說明" } else { " │ H 展開說明" } } else { "" }
        Write-Host " 操作：↑↓←→ 移動 │ Space/Enter 勾選或執行 │ Tab 跳至底部動作列$pageNavHint$toggleHint │ Esc 返回" -ForegroundColor DarkGray
        Write-Host (Get-LineDivider) -ForegroundColor DarkCyan
        $bottomY = -1
        try { $bottomY = [Console]::CursorTop } catch {}

        # 更新底部動態說明列的閉包
        $updateMultiDescBar = {
            if ($descBarY -lt 0) { return }
            try { [Console]::SetCursorPosition(0, $descBarY) } catch {}
            $descTxt = ""
            if ($cursorZone -eq 0 -and $pageCount -gt 0) {
                $currCell = $pageCells[$cursorItemPos]
                $descTxt  = if ($currCell.Desc) { $currCell.Desc } else { $currCell.Name }
            } elseif ($cursorZone -eq 1 -and $runtimeActions.Count -gt 0) {
                $currBtn  = $runtimeActions[$cursorActPos]
                $descTxt  = if ($currBtn.IsPrimaryExecute) { "立即批次執行所有已勾選的項目" } else { $currBtn.Label }
            }
            $lineOut = Format-PadRight -Text " 說明：$descTxt" -Width $w
            Write-Host $lineOut -NoNewline -ForegroundColor Cyan
        }

        # 局部重繪輔助閉包
        $redrawItemPos = {
            param([int]$Pos)
            if ($Pos -lt 0 -or $Pos -ge $pageCount) { return }
            if ($LayoutMode -eq "DoubleColumn") {
                $rIdx = if ($Pos -lt $halfRows) { $Pos } else { $Pos - $halfRows }
                Write-MultiSelectDoubleRow -RowIndex $rIdx -RowPairs $rowPairs -ColWidth $colWidth -CursorZone $cursorZone -CursorItemPos $cursorItemPos -SelectedSet $selectedSet
            } else {
                $ent   = $detailRows[$Pos]
                $isSel = ($cursorZone -eq 0 -and $cursorItemPos -eq $Pos)
                $isChk = $selectedSet.Contains($ent.Number)
                Write-MultiSelectDetailRow -DetailEntry $ent -Width $w -IsSelected $isSel -IsChecked $isChk -ShowDesc $showInlineDesc
            }
            & $updateMultiDescBar
        }

        $redrawActionPos = {
            param([int]$ActPos)
            if ($ActPos -lt 0 -or $ActPos -ge $runtimeActions.Count) { return }
            $isActSel = ($cursorZone -eq 1 -and $cursorActPos -eq $ActPos)
            Write-MultiSelectActionRow -ActionBtn $runtimeActions[$ActPos] -Width $w -IsSelected $isActSel -SelectedSet $selectedSet
            & $updateMultiDescBar
        }

        & $updateMultiDescBar

        $digitBuffer = ""

        $wasImeOpen = [WinToolImeHelper]::SetEnglishMode()
        try { [Console]::CursorVisible = $false } catch {}
        try {
            while ($true) {
                $keyInfo   = [Console]::ReadKey($true)
                $vKey      = $keyInfo.Key
                $charUpper = ([string]$keyInfo.KeyChar).ToUpper()

                # 0. H 鍵切換明細說明展開/收合（僅在 SingleColumnDetail 且無 H 快捷鍵衝突時生效）
                if ($vKey -eq [ConsoleKey]::H -and $LayoutMode -eq "SingleColumnDetail") {
                    $hasHotkeyH = $runtimeActions | Where-Object { -not $_.IsPrimaryExecute -and $_.Key -and $_.Key.ToUpper() -eq "H" }
                    if ($null -eq $hasHotkeyH) {
                        $showInlineDesc = -not $showInlineDesc
                        break
                    }
                }

                # 1. PageUp / PageDown 翻頁（跨頁保留 $selectedSet）
                if ($vKey -eq [ConsoleKey]::PageDown) {
                    if ($totalPages -gt 1) {
                        $page = ($page + 1) % $totalPages
                        $cursorZone    = 0
                        $cursorItemPos = 0
                        break
                    }
                    continue
                }
                if ($vKey -eq [ConsoleKey]::PageUp) {
                    if ($totalPages -gt 1) {
                        $page = ($page - 1 + $totalPages) % $totalPages
                        $cursorZone    = 0
                        $cursorItemPos = 0
                        break
                    }
                    continue
                }

                # 2. Tab 鍵：在「清單勾選區」與「底部動作按鈕區」之間一鍵快跳
                if ($vKey -eq [ConsoleKey]::Tab) {
                    if ($cursorZone -eq 0) {
                        $oldItem = $cursorItemPos
                        $cursorZone   = 1
                        $cursorActPos = 0
                        & $redrawItemPos $oldItem
                        & $redrawActionPos 0
                    } elseif ($pageCount -gt 0) {
                        $oldAct = $cursorActPos
                        $cursorZone = 0
                        & $redrawActionPos $oldAct
                        & $redrawItemPos $cursorItemPos
                    }
                    continue
                }

                # 3. 四向方向鍵純粹移動游標（支援跨區移動與雙欄左右切換）
                if ($vKey -eq [ConsoleKey]::UpArrow) {
                    if ($cursorZone -eq 1) {
                        if ($cursorActPos -gt 0) {
                            $oldAct = $cursorActPos
                            $cursorActPos--
                            & $redrawActionPos $oldAct
                            & $redrawActionPos $cursorActPos
                        } elseif ($pageCount -gt 0) {
                            $oldAct = $cursorActPos
                            $cursorZone = 0
                            if ($LayoutMode -eq "DoubleColumn") {
                                # 回到左欄最後一列
                                $cursorItemPos = $halfRows - 1
                            } else {
                                $cursorItemPos = $pageCount - 1
                            }
                            & $redrawActionPos $oldAct
                            & $redrawItemPos $cursorItemPos
                        }
                    } else {
                        $oldItem = $cursorItemPos
                        if ($LayoutMode -eq "DoubleColumn") {
                            if ($cursorItemPos -eq 0 -or $cursorItemPos -eq $halfRows) {
                                # 頂端往上移進入底部動作按鈕區最後一顆
                                $cursorZone   = 1
                                $cursorActPos = $runtimeActions.Count - 1
                                & $redrawItemPos $oldItem
                                & $redrawActionPos $cursorActPos
                            } else {
                                $cursorItemPos--
                                & $redrawItemPos $oldItem
                                & $redrawItemPos $cursorItemPos
                            }
                        } else {
                            if ($cursorItemPos -gt 0) {
                                $cursorItemPos--
                                & $redrawItemPos $oldItem
                                & $redrawItemPos $cursorItemPos
                            } else {
                                $cursorZone   = 1
                                $cursorActPos = $runtimeActions.Count - 1
                                & $redrawItemPos $oldItem
                                & $redrawActionPos $cursorActPos
                            }
                        }
                    }
                    continue
                }

                if ($vKey -eq [ConsoleKey]::DownArrow) {
                    if ($cursorZone -eq 0) {
                        $oldItem = $cursorItemPos
                        if ($LayoutMode -eq "DoubleColumn") {
                            $isLeftBottom  = ($cursorItemPos -eq ($halfRows - 1))
                            $isRightBottom = ($cursorItemPos -eq ($pageCount - 1))
                            if ($isLeftBottom -or $isRightBottom) {
                                $cursorZone   = 1
                                $cursorActPos = 0
                                & $redrawItemPos $oldItem
                                & $redrawActionPos 0
                            } else {
                                $cursorItemPos++
                                & $redrawItemPos $oldItem
                                & $redrawItemPos $cursorItemPos
                            }
                        } else {
                            if ($cursorItemPos -lt ($pageCount - 1)) {
                                $cursorItemPos++
                                & $redrawItemPos $oldItem
                                & $redrawItemPos $cursorItemPos
                            } else {
                                $cursorZone   = 1
                                $cursorActPos = 0
                                & $redrawItemPos $oldItem
                                & $redrawActionPos 0
                            }
                        }
                    } else {
                        $oldAct = $cursorActPos
                        if ($cursorActPos -lt ($runtimeActions.Count - 1)) {
                            $cursorActPos++
                            & $redrawActionPos $oldAct
                            & $redrawActionPos $cursorActPos
                        } elseif ($pageCount -gt 0) {
                            $cursorZone    = 0
                            $cursorItemPos = 0
                            & $redrawActionPos $oldAct
                            & $redrawItemPos 0
                        }
                    }
                    continue
                }

                if ($vKey -eq [ConsoleKey]::LeftArrow -or $vKey -eq [ConsoleKey]::RightArrow) {
                    if ($cursorZone -eq 0 -and $LayoutMode -eq "DoubleColumn" -and $pageCount -gt $halfRows) {
                        $oldItem = $cursorItemPos
                        if ($cursorItemPos -lt $halfRows) {
                            $targetRight = $cursorItemPos + $halfRows
                            if ($targetRight -lt $pageCount) {
                                $cursorItemPos = $targetRight
                            } else {
                                $cursorItemPos = $pageCount - 1
                            }
                        } else {
                            $cursorItemPos = $cursorItemPos - $halfRows
                        }
                        if ($oldItem -ne $cursorItemPos) {
                            & $redrawItemPos $oldItem
                            & $redrawItemPos $cursorItemPos
                        }
                    }
                    continue
                }

                $restoreCursor = {
                    if ($bottomY -ge 0) { try { [Console]::SetCursorPosition(0, $bottomY) } catch {} }
                    try { [Console]::CursorVisible = $true } catch {}
                }

                # 4. Esc 返回主選單
                if ($vKey -eq [ConsoleKey]::Escape) {
                    & $restoreCursor
                    return
                }

                # 5. Space 或 Enter：在清單區切換勾選；在底部按鈕區執行動作
                $isSpaceKey = ($vKey -eq [ConsoleKey]::Spacebar) -or ($keyInfo.KeyChar -eq ' ') -or ([WinToolImeHelper]::IsPhysicalSpacePressed())
                if ($isSpaceKey -or $vKey -eq [ConsoleKey]::Enter) {
                    if ($cursorZone -eq 0 -and $pageCount -gt 0) {
                        $itemNum = $pageCells[$cursorItemPos].Number
                        if ($selectedSet.Contains($itemNum)) {
                            [void]$selectedSet.Remove($itemNum)
                        } else {
                            [void]$selectedSet.Add($itemNum)
                        }
                        & $redrawItemPos $cursorItemPos
                        # 同步更新底部主執行按鈕的編號清單與分頁標題已勾選數
                        & $redrawActionPos 0
                        try {
                            $newTag = if ($totalPages -gt 1) { "第 $($page + 1) / $totalPages 頁 (已勾選 $($selectedSet.Count) 項)" } else { "已勾選 $($selectedSet.Count) 項" }
                            $rightStr = "$newTag "
                            $rightW   = Get-VisualWidth -Text $rightStr
                            [Console]::SetCursorPosition([Math]::Max(0, $w - $rightW), 1)
                            Write-Host $rightStr -NoNewline -ForegroundColor Yellow
                        } catch {}
                        continue
                    }

                    if ($cursorZone -eq 1) {
                        $btn = $runtimeActions[$cursorActPos]
                        if ($btn.IsPrimaryExecute) {
                            if ($selectedSet.Count -eq 0) { continue }
                            & $restoreCursor
                            $pickedArr = [int[]]@($selectedSet | Sort-Object)
                            $execRes   = & $OnExecuteSelected $pickedArr
                            [void]$selectedSet.Clear()
                            if ($execRes -eq "RETURN") { return }
                            if ($execRes -eq "EXIT")   { exit 0 }
                            break
                        } elseif ($btn.Action) {
                            & $restoreCursor
                            $pickedArr = [int[]]@($selectedSet | Sort-Object)
                            $btnRes    = & $btn.Action $pickedArr
                            if ($btnRes -eq "CLEAR_SELECTION") {
                                [void]$selectedSet.Clear()
                            } elseif ($btnRes -eq "RETURN") {
                                return
                            } elseif ($btnRes -eq "EXIT") {
                                exit 0
                            }
                            break
                        }
                    }
                }

                # 6. 自訂按鍵攔截器（例如按 D 刪除目前游標所在的 GitHub 專案）
                if ($null -ne $CustomKeyHandler) {
                    $currGlobalIdx = if ($cursorZone -eq 0 -and $pageCount -gt 0) { $startIdx + $cursorItemPos } else { -1 }
                    $pickedArr     = [int[]]@($selectedSet | Sort-Object)
                    & $restoreCursor
                    $customRes = & $CustomKeyHandler $keyInfo $currGlobalIdx $pickedArr
                    if ($customRes -eq "RETURN")  { return }
                    if ($customRes -eq "EXIT")    { exit 0 }
                    if ($customRes -eq "REFRESH") { break }
                    try { [Console]::CursorVisible = $false } catch {}
                }

                # 7. 底部動作按鈕單鍵熱鍵直達（如 F、N、C、O、0）
                if (-not [string]::IsNullOrWhiteSpace($charUpper)) {
                    $matchedBtn = $runtimeActions | Where-Object {
                        -not $_.IsPrimaryExecute -and $_.Key -and (([string]$_.Key).ToUpper() -eq $charUpper)
                    } | Select-Object -First 1

                    if ($null -ne $matchedBtn -and $matchedBtn.Action) {
                        & $restoreCursor
                        $pickedArr = [int[]]@($selectedSet | Sort-Object)
                        $btnRes    = & $matchedBtn.Action $pickedArr
                        if ($btnRes -eq "CLEAR_SELECTION") {
                            [void]$selectedSet.Clear()
                        } elseif ($btnRes -eq "RETURN") {
                            return
                        } elseif ($btnRes -eq "EXIT") {
                            exit 0
                        }
                        break
                    }
                }
            }
        }
        finally {
            [WinToolImeHelper]::RestoreImeMode($wasImeOpen)
            try { [Console]::CursorVisible = $true } catch {}
        }
    }
}

Export-ModuleMember -Function Get-LineDivider, Get-VisualWidth, Limit-StringDisplayWidth, Format-PadRight, Write-Status, Show-Header, Show-Footer, Wait-UserPause, Invoke-CursorMenu, Invoke-MultiSelectMenu