# ==============================================================================
# ui_multiselect_menu.psm1 - 雙區多選分頁引擎 (Invoke-MultiSelectMenu)
# 支援 DoubleColumn (雙欄網格) 與 SingleColumnDetail (單欄明細)
# ==============================================================================

function Format-SelectedIndexSummary {
    param([System.Collections.Generic.HashSet[int]]$SelectedSet)
    if ($null -eq $SelectedSet -or $SelectedSet.Count -eq 0) { return "（尚未勾選任何項目）" }
    return Limit-StringDisplayWidth -Text ((@($SelectedSet | Sort-Object)) -join ", ") -MaxWidth 62
}

function Write-MultiSelectDoubleCell {
    param(
        [hashtable]$CellData,
        [int]$ColWidth,
        [bool]$IsSelected,
        [bool]$IsChecked
    )
    $bg      = if ($IsSelected) { @{ BackgroundColor = "DarkCyan" } } else { @{} }
    $pointer = if ($IsSelected) { "▶ " } else { "  " }
    $chkBox  = if ($IsChecked)  { "[○]" } else { "[$([char]0x3000)]" }
    $numStr  = "[{0,2}]" -f $CellData.Number
    $catStr  = if ($CellData.Cat) { "[$($CellData.Cat)] " } else { "" }
    $tagStr  = if ($CellData.Tag) { [string]$CellData.Tag } else { "" }

    $tagW    = if ($tagStr) { (Get-VisualWidth -Text $tagStr) + 1 } else { 0 }
    $nameMax = [Math]::Max(6, $ColWidth - 12 - $tagW)
    $nameStr = Format-PadRight -Text "$catStr$($CellData.Name)" -Width $nameMax

    Write-Host $pointer -NoNewline -ForegroundColor $(if ($IsSelected) { "Yellow" } else { "White" }) @bg
    Write-Host $chkBox -NoNewline -ForegroundColor $(if ($IsChecked) { "Green" } elseif ($IsSelected) { "Gray" } else { "DarkGray" }) @bg
    Write-Host " $numStr " -NoNewline -ForegroundColor $(if ($IsSelected) { "Yellow" } else { "Cyan" }) @bg
    Write-Host $nameStr -NoNewline -ForegroundColor White @bg
    if ($tagStr) {
        $tagFg = if ($CellData.TagColor) { $CellData.TagColor } else { "Green" }
        Write-Host " $tagStr" -NoNewline -ForegroundColor $tagFg @bg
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
    if ($pair.CursorY -ge 0) { try { [Console]::SetCursorPosition(0, $pair.CursorY) } catch {} }

    $left = $pair.Left
    Write-MultiSelectDoubleCell -CellData $left -ColWidth $ColWidth -IsSelected ($CursorZone -eq 0 -and $CursorItemPos -eq $left.PagePos) -IsChecked ($SelectedSet.Contains($left.Number))

    if ($null -ne $pair.Right) {
        Write-Host " │ " -NoNewline -ForegroundColor DarkGray
        $right = $pair.Right
        Write-MultiSelectDoubleCell -CellData $right -ColWidth $ColWidth -IsSelected ($CursorZone -eq 0 -and $CursorItemPos -eq $right.PagePos) -IsChecked ($SelectedSet.Contains($right.Number))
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
        [bool]$IsChecked
    )
    if ($DetailEntry.CursorY -ge 0) { try { [Console]::SetCursorPosition(0, $DetailEntry.CursorY) } catch {} }

    $bg      = if ($IsSelected) { @{ BackgroundColor = "DarkCyan" } } else { @{} }
    $pointer = if ($IsSelected) { "▶ " } else { "  " }
    $chkBox  = if ($IsChecked)  { "[○]" } else { "[$([char]0x3000)]" }
    $numStr  = "[{0,2}]" -f $DetailEntry.Number

    $col1W   = 32; $col2W = 18; $col3W = [Math]::Max(15, $Width - 12 - $col1W - $col2W)
    $nameCol = Format-PadRight -Text $DetailEntry.Name -Width $col1W
    $c2Text  = Format-PadRight -Text ([string]$DetailEntry.Col2) -Width $col2W
    $c3Text  = Format-PadRight -Text ([string]$DetailEntry.Col3) -Width $col3W
    $c2Color = if ($DetailEntry.Col2Color) { $DetailEntry.Col2Color } else { "Cyan" }
    $c3Color = if ($DetailEntry.Col3Color) { $DetailEntry.Col3Color } else { "DarkGray" }

    Write-Host $pointer -NoNewline -ForegroundColor $(if ($IsSelected) { "Yellow" } else { "White" }) @bg
    Write-Host $chkBox -NoNewline -ForegroundColor $(if ($IsChecked) { "Green" } elseif ($IsSelected) { "Gray" } else { "DarkGray" }) @bg
    Write-Host " $numStr " -NoNewline -ForegroundColor $(if ($IsSelected) { "Yellow" } else { "Cyan" }) @bg
    Write-Host $nameCol -NoNewline -ForegroundColor White @bg
    Write-Host $c2Text -NoNewline -ForegroundColor $c2Color @bg
    Write-Host $c3Text -ForegroundColor $c3Color @bg
}

function Write-MultiSelectActionRow {
    param(
        [hashtable]$ActionBtn,
        [int]$Width,
        [bool]$IsSelected,
        [System.Collections.Generic.HashSet[int]]$SelectedSet
    )
    if ($ActionBtn.CursorY -ge 0) { try { [Console]::SetCursorPosition(0, $ActionBtn.CursorY) } catch {} }

    $bg      = if ($IsSelected) { @{ BackgroundColor = "DarkCyan" } } else { @{} }
    $pointer = if ($IsSelected) { " ▶ " } else { "   " }
    $label   = if ($ActionBtn.IsPrimaryExecute) {
        $prefix = if ($ActionBtn.ExecutePrefix) { $ActionBtn.ExecutePrefix } else { "執行已勾選的項目：" }
        "$prefix$(Format-SelectedIndexSummary -SelectedSet $SelectedSet)"
    } elseif ($ActionBtn.Key) {
        "[{0}] {1}" -f ([string]$ActionBtn.Key).ToUpper(), $ActionBtn.Label
    } else {
        [string]$ActionBtn.Label
    }

    $fg = if ($ActionBtn.IsPrimaryExecute) {
        if ($SelectedSet.Count -gt 0) { "Green" } elseif ($IsSelected) { "Yellow" } else { "DarkGray" }
    } elseif ($IsSelected) { "Yellow" } else { "White" }

    Write-Host (Format-PadRight -Text "$pointer$label" -Width $Width) -ForegroundColor $fg @bg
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

    $w             = [int]$global:WinToolWidth
    $colWidth      = [Math]::Floor(($w - 3) / 2)
    $selectedSet   = [System.Collections.Generic.HashSet[int]]::new()
    $page          = 0
    $cursorZone    = 0
    $cursorItemPos = 0
    $cursorActPos  = 0
    $formatCache   = @{}

    while ($true) {
        $totalItems = $Items.Count
        $totalPages = [Math]::Max(1, [Math]::Ceiling($totalItems / $PageSize))
        $page       = [Math]::Max(0, [Math]::Min($page, $totalPages - 1))

        $pageTag = if ($totalPages -gt 1) { "第 $($page + 1) / $totalPages 頁 (已勾選 $($selectedSet.Count) 項)" } else { "已勾選 $($selectedSet.Count) 項" }
        Show-Header -Subtitle $Subtitle -RightTag $pageTag -RootDir $RootDir
        if ($null -ne $RenderHeaderExtra) { & $RenderHeaderExtra }

        $startIdx  = $page * $PageSize
        $endIdx    = [Math]::Min($startIdx + $PageSize - 1, $totalItems - 1)
        $pageCount = if ($totalItems -gt 0) { $endIdx - $startIdx + 1 } else { 0 }

        $pageCells = [System.Collections.Generic.List[hashtable]]::new()
        for ($i = 0; $i -lt $pageCount; $i++) {
            $globalIdx = $startIdx + $i
            if (-not $formatCache.ContainsKey($globalIdx)) {
                $formatCache[$globalIdx] = & $FormatItem $Items[$globalIdx] $globalIdx
            }
            $formatted = $formatCache[$globalIdx].Clone()
            $formatted["Number"]  = $globalIdx + 1
            $formatted["PagePos"] = $i
            [void]$pageCells.Add($formatted)
        }

        if ($pageCount -eq 0) { $cursorZone = 1 }
        elseif ($cursorItemPos -ge $pageCount) { $cursorItemPos = $pageCount - 1 }

        $rowPairs = @(); $halfRows = 0; $detailRows = @()

        if ($LayoutMode -eq "DoubleColumn") {
            $halfRows = [Math]::Ceiling($pageCount / 2)
            for ($r = 0; $r -lt $halfRows; $r++) {
                $rowY = -1; try { $rowY = [Console]::CursorTop } catch {}
                $rightPos  = $r + $halfRows
                $rightCell = if ($rightPos -lt $pageCount) { $pageCells[$rightPos] } else { $null }
                $rowPairs += @{ RowIndex = $r; CursorY = $rowY; Left = $pageCells[$r]; Right = $rightCell }
                Write-MultiSelectDoubleRow -RowIndex $r -RowPairs $rowPairs -ColWidth $colWidth -CursorZone $cursorZone -CursorItemPos $cursorItemPos -SelectedSet $selectedSet
            }
        } else {
            for ($i = 0; $i -lt $pageCount; $i++) {
                $rowY = -1; try { $rowY = [Console]::CursorTop } catch {}
                $entry = $pageCells[$i]; $entry["CursorY"] = $rowY; $detailRows += $entry
                Write-MultiSelectDetailRow -DetailEntry $entry -Width $w -IsSelected ($cursorZone -eq 0 -and $cursorItemPos -eq $i) -IsChecked ($selectedSet.Contains($entry.Number))
            }
        }

        Write-Host (Get-LineDivider) -ForegroundColor DarkCyan
        $runtimeActions = [System.Collections.Generic.List[hashtable]]::new()
        [void]$runtimeActions.Add(@{ Id = "__EXEC__"; IsPrimaryExecute = $true; ExecutePrefix = $ExecutePrefix; Key = ""; Label = ""; CursorY = -1 })
        foreach ($btn in $ActionButtons) {
            if ($null -ne $btn) {
                [void]$runtimeActions.Add(@{ Id = $btn.Id; IsPrimaryExecute = $false; Key = $btn.Key; Label = $btn.Label; Action = $btn.Action; CursorY = -1 })
            }
        }
        if ($cursorActPos -ge $runtimeActions.Count) { $cursorActPos = 0 }

        for ($a = 0; $a -lt $runtimeActions.Count; $a++) {
            $aY = -1; try { $aY = [Console]::CursorTop } catch {}
            $runtimeActions[$a].CursorY = $aY
            Write-MultiSelectActionRow -ActionBtn $runtimeActions[$a] -Width $w -IsSelected ($cursorZone -eq 1 -and $cursorActPos -eq $a) -SelectedSet $selectedSet
        }

        Write-Host (Get-LineDivider) -ForegroundColor DarkCyan
        $descBarY = -1; try { $descBarY = [Console]::CursorTop } catch {}
        Write-Host ""
        Write-Host (Get-LineDivider) -ForegroundColor DarkCyan
        $pageNavHint = if ($totalPages -gt 1) { " │ PgUp/PgDn 翻頁" } else { "" }
        Write-Host " 操作：↑↓←→ 移動 │ Enter/Space 勾選或執行 │ Tab 跳至底部動作列$pageNavHint │ Esc 返回" -ForegroundColor DarkGray
        Write-Host (Get-LineDivider) -ForegroundColor DarkCyan
        $bottomY = -1; try { $bottomY = [Console]::CursorTop } catch {}

        $updateMultiDescBar = {
            if ($descBarY -lt 0) { return }
            try { [Console]::SetCursorPosition(0, $descBarY) } catch {}
            $descTxt = if ($cursorZone -eq 0 -and $pageCount -gt 0) {
                $currCell = $pageCells[$cursorItemPos]; if ($currCell.Desc) { $currCell.Desc } else { $currCell.Name }
            } elseif ($cursorZone -eq 1 -and $runtimeActions.Count -gt 0) {
                $currBtn = $runtimeActions[$cursorActPos]; if ($currBtn.IsPrimaryExecute) { "立即批次執行所有已勾選的項目" } else { $currBtn.Label }
            } else { "" }
            Write-Host (Format-PadRight -Text " 說明：$descTxt" -Width $w) -NoNewline -ForegroundColor Cyan
        }

        $redrawItemPos = {
            param([int]$Pos)
            if ($Pos -lt 0 -or $Pos -ge $pageCount) { return }
            if ($LayoutMode -eq "DoubleColumn") {
                $rIdx = if ($Pos -lt $halfRows) { $Pos } else { $Pos - $halfRows }
                Write-MultiSelectDoubleRow -RowIndex $rIdx -RowPairs $rowPairs -ColWidth $colWidth -CursorZone $cursorZone -CursorItemPos $cursorItemPos -SelectedSet $selectedSet
            } else {
                $ent = $detailRows[$Pos]
                Write-MultiSelectDetailRow -DetailEntry $ent -Width $w -IsSelected ($cursorZone -eq 0 -and $cursorItemPos -eq $Pos) -IsChecked ($selectedSet.Contains($ent.Number))
            }
            & $updateMultiDescBar
        }

        $redrawActionPos = {
            param([int]$ActPos)
            if ($ActPos -lt 0 -or $ActPos -ge $runtimeActions.Count) { return }
            Write-MultiSelectActionRow -ActionBtn $runtimeActions[$ActPos] -Width $w -IsSelected ($cursorZone -eq 1 -and $cursorActPos -eq $ActPos) -SelectedSet $selectedSet
            & $updateMultiDescBar
        }

        & $updateMultiDescBar

        try { [Console]::CursorVisible = $false } catch {}
        try {
            while ($true) {
                $keyInfo   = [Console]::ReadKey($true)
                $vKey      = $keyInfo.Key
                $charUpper = ([string]$keyInfo.KeyChar).ToUpper()

                if ($vKey -in @([ConsoleKey]::PageDown, [ConsoleKey]::PageUp) -and $totalPages -gt 1) {
                    $delta = if ($vKey -eq [ConsoleKey]::PageDown) { 1 } else { -1 }
                    $page  = ($page + $delta + $totalPages) % $totalPages
                    $cursorZone = 0; $cursorItemPos = 0
                    break
                }

                if ($vKey -eq [ConsoleKey]::Tab) {
                    if ($cursorZone -eq 0) {
                        $oldItem = $cursorItemPos; $cursorZone = 1; $cursorActPos = 0
                        & $redrawItemPos $oldItem; & $redrawActionPos 0
                    } elseif ($pageCount -gt 0) {
                        $oldAct = $cursorActPos; $cursorZone = 0
                        & $redrawActionPos $oldAct; & $redrawItemPos $cursorItemPos
                    }
                    continue
                }

                if ($vKey -eq [ConsoleKey]::UpArrow) {
                    if ($cursorZone -eq 1) {
                        $oldAct = $cursorActPos
                        if ($cursorActPos -gt 0) {
                            $cursorActPos--; & $redrawActionPos $oldAct; & $redrawActionPos $cursorActPos
                        } elseif ($pageCount -gt 0) {
                            $cursorZone = 0
                            $cursorItemPos = if ($LayoutMode -eq "DoubleColumn") { $halfRows - 1 } else { $pageCount - 1 }
                            & $redrawActionPos $oldAct; & $redrawItemPos $cursorItemPos
                        }
                    } else {
                        $oldItem = $cursorItemPos
                        $atTop   = if ($LayoutMode -eq "DoubleColumn") { $cursorItemPos -eq 0 -or $cursorItemPos -eq $halfRows } else { $cursorItemPos -eq 0 }
                        if ($atTop) {
                            $cursorZone = 1; $cursorActPos = $runtimeActions.Count - 1
                            & $redrawItemPos $oldItem; & $redrawActionPos $cursorActPos
                        } else {
                            $cursorItemPos--; & $redrawItemPos $oldItem; & $redrawItemPos $cursorItemPos
                        }
                    }
                    continue
                }

                if ($vKey -eq [ConsoleKey]::DownArrow) {
                    if ($cursorZone -eq 0) {
                        $oldItem  = $cursorItemPos
                        $atBottom = if ($LayoutMode -eq "DoubleColumn") { $cursorItemPos -eq ($halfRows - 1) -or $cursorItemPos -eq ($pageCount - 1) } else { $cursorItemPos -eq ($pageCount - 1) }
                        if ($atBottom) {
                            $cursorZone = 1; $cursorActPos = 0
                            & $redrawItemPos $oldItem; & $redrawActionPos 0
                        } else {
                            $cursorItemPos++; & $redrawItemPos $oldItem; & $redrawItemPos $cursorItemPos
                        }
                    } else {
                        $oldAct = $cursorActPos
                        if ($cursorActPos -lt ($runtimeActions.Count - 1)) {
                            $cursorActPos++; & $redrawActionPos $oldAct; & $redrawActionPos $cursorActPos
                        } elseif ($pageCount -gt 0) {
                            $cursorZone = 0; $cursorItemPos = 0
                            & $redrawActionPos $oldAct; & $redrawItemPos 0
                        }
                    }
                    continue
                }

                if ($vKey -in @([ConsoleKey]::LeftArrow, [ConsoleKey]::RightArrow) -and $cursorZone -eq 0 -and $LayoutMode -eq "DoubleColumn" -and $pageCount -gt $halfRows) {
                    $oldItem = $cursorItemPos
                    $cursorItemPos = if ($cursorItemPos -lt $halfRows) { [Math]::Min($cursorItemPos + $halfRows, $pageCount - 1) } else { $cursorItemPos - $halfRows }
                    if ($oldItem -ne $cursorItemPos) { & $redrawItemPos $oldItem; & $redrawItemPos $cursorItemPos }
                    continue
                }

                $restoreCursor = {
                    if ($bottomY -ge 0) { try { [Console]::SetCursorPosition(0, $bottomY) } catch {} }
                    try { [Console]::CursorVisible = $true } catch {}
                }

                if ($vKey -eq [ConsoleKey]::Escape) { & $restoreCursor; return }

                if ($vKey -in @([ConsoleKey]::Spacebar, [ConsoleKey]::Enter) -or $keyInfo.KeyChar -eq ' ') {
                    if ($cursorZone -eq 0 -and $pageCount -gt 0) {
                        $itemNum = $pageCells[$cursorItemPos].Number
                        if (-not $selectedSet.Remove($itemNum)) { [void]$selectedSet.Add($itemNum) }
                        & $redrawItemPos $cursorItemPos
                        & $redrawActionPos 0
                        try {
                            $newTag   = if ($totalPages -gt 1) { "第 $($page + 1) / $totalPages 頁 (已勾選 $($selectedSet.Count) 項)" } else { "已勾選 $($selectedSet.Count) 項" }
                            $rightStr = "$newTag "
                            [Console]::SetCursorPosition([Math]::Max(0, $w - (Get-VisualWidth -Text $rightStr)), 1)
                            Write-Host $rightStr -NoNewline -ForegroundColor Yellow
                        } catch {}
                        continue
                    }

                    if ($cursorZone -eq 1) {
                        $btn = $runtimeActions[$cursorActPos]
                        if ($btn.IsPrimaryExecute) {
                            if ($selectedSet.Count -eq 0) { continue }
                            & $restoreCursor
                            $execRes = & $OnExecuteSelected ([int[]]@($selectedSet | Sort-Object))
                            [void]$selectedSet.Clear()
                            $formatCache.Clear()
                            if ($execRes -eq "RETURN") { return }
                            if ($execRes -eq "EXIT")   { exit 0 }
                            break
                        } elseif ($btn.Action) {
                            & $restoreCursor
                            $btnRes = & $btn.Action ([int[]]@($selectedSet | Sort-Object))
                            $formatCache.Clear()
                            if ($btnRes -eq "CLEAR_SELECTION") { [void]$selectedSet.Clear() }
                            elseif ($btnRes -eq "RETURN") { return }
                            elseif ($btnRes -eq "EXIT")   { exit 0 }
                            break
                        }
                    }
                }

                if ($null -ne $CustomKeyHandler) {
                    $currGlobalIdx = if ($cursorZone -eq 0 -and $pageCount -gt 0) { $startIdx + $cursorItemPos } else { -1 }
                    & $restoreCursor
                    $customRes = & $CustomKeyHandler $keyInfo $currGlobalIdx ([int[]]@($selectedSet | Sort-Object))
                    if ($customRes -eq "RETURN")  { return }
                    if ($customRes -eq "EXIT")    { exit 0 }
                    if ($customRes -eq "REFRESH") { $formatCache.Clear(); break }
                    try { [Console]::CursorVisible = $false } catch {}
                }

                if (-not [string]::IsNullOrWhiteSpace($charUpper)) {
                    $matchedBtn = $runtimeActions | Where-Object { -not $_.IsPrimaryExecute -and $_.Key -and (([string]$_.Key).ToUpper() -eq $charUpper) } | Select-Object -First 1
                    if ($null -ne $matchedBtn -and $matchedBtn.Action) {
                        & $restoreCursor
                        $btnRes = & $matchedBtn.Action ([int[]]@($selectedSet | Sort-Object))
                        $formatCache.Clear()
                        if ($btnRes -eq "CLEAR_SELECTION") { [void]$selectedSet.Clear() }
                        elseif ($btnRes -eq "RETURN") { return }
                        elseif ($btnRes -eq "EXIT")   { exit 0 }
                        break
                    }
                }
            }
        }
        finally {
            try { [Console]::CursorVisible = $true } catch {}
        }
    }
}

Export-ModuleMember -Function Invoke-MultiSelectMenu