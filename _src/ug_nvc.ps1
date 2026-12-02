# ==============================================================================
# ug_nvc.ps1 - NVCleanstall 選項中文速查表 (HTML 輕量版)
# ==============================================================================

function Show-NVCleanstallGuide {
    $html = @'
<!DOCTYPE html>
<html lang="zh-Hant">
<head>
<meta charset="UTF-8">
<title>NVCleanstall 中文說明對照表</title>
<style>
  body { font-family: "Microsoft JhengHei", "Segoe UI", sans-serif; background: #1e1e1e; color: #e0e0e0; margin: 20px auto; max-width: 860px; line-height: 1.5; }
  h2 { color: #4fc1ff; border-bottom: 1px solid #3e3e42; padding-bottom: 6px; margin-top: 24px; font-size: 1.15em; }
  .legend { background: #252526; border: 1px solid #3e3e42; padding: 10px 14px; border-radius: 4px; font-size: 0.9em; }
  .legend span { margin-right: 16px; font-weight: bold; }
  table { width: 100%; border-collapse: collapse; margin-top: 8px; background: #252526; font-size: 0.92em; }
  th, td { border-bottom: 1px solid #3e3e42; padding: 7px 10px; text-align: left; }
  th { background: #333337; color: #fff; }
  tr:nth-child(even) { background: #2a2a2d; }
  .req  { color: #4ec9b0; font-weight: bold; white-space: nowrap; }
  .rec  { color: #569cd6; font-weight: bold; white-space: nowrap; }
  .opt  { color: #dcdcaa; white-space: nowrap; }
  .skip { color: #808080; white-space: nowrap; }
  .warn { color: #f44747; font-weight: bold; white-space: nowrap; }
  .tip  { margin-top: 16px; color: #aaa; font-size: 0.9em; }
</style>
</head>
<body>
  <div class="legend">
    圖例說明：
    <span class="req">● [必勾] 核心必備</span>
    <span class="rec">● [建議] 推薦勾選</span>
    <span class="opt">● [依需求] 視硬體決定</span>
    <span class="skip">● [不勾] 一般免裝</span>
    <span class="warn">● [勿勾] 勾選會異常</span>
  </div>

  <h2>一、 元件選擇 (Select Components)</h2>
  <table>
    <tr><th style="width:32%">英文選項</th><th style="width:10%">建議</th><th>中文功能說明</th></tr>
    <tr><td><b>Display Driver (required)</b></td><td class="req">必勾</td><td>顯示卡核心驅動（系統強制必選）</td></tr>
    <tr><td><b>Legacy Control Panel</b></td><td class="req">必勾</td><td>傳統 NVIDIA 控制面板（解析度、更新率、G-SYNC 設定必備）</td></tr>
    <tr><td><b>HD Audio via HDMI</b></td><td class="opt">依需求</td><td>HDMI / DP 數位音效驅動（螢幕有內建喇叭或接擴大機才需勾）</td></tr>
    <tr><td><b>Microsoft Visual C 2017 Runtimes</b></td><td class="rec">建議</td><td>VC++ 2017 執行時期元件（驅動與遊戲基礎相依套件）</td></tr>
    <tr><td><b>PhysX</b></td><td class="rec">建議</td><td>物理運算引擎（玩 3D 遊戲建議勾選）</td></tr>
    <tr><td><b>USB-C Driver</b></td><td class="skip">不勾</td><td>顯卡 Type-C 介面驅動（僅少數 RTX 20 系列顯卡需要）</td></tr>
    <tr><td><b>FrameView SDK</b></td><td class="skip">不勾</td><td>幀率與功耗監控套件（評測軟體用，一般玩家免裝）</td></tr>
    <tr><td><b>Quadro View</b></td><td class="skip">不勾</td><td>專業繪圖卡桌面視窗分割工具（僅工作站顯卡適用）</td></tr>
    <tr><td><b>Virtual Audio</b></td><td class="skip">不勾</td><td>虛擬音訊裝置（一般使用者免裝）</td></tr>
    <tr><td><b>Telemetry</b></td><td class="warn">勿勾</td><td>遙測數據回傳元件（收集使用習慣，純淨安裝務必不勾）</td></tr>
    <tr><td><b>NV Platform Controllers</b></td><td class="skip">不勾</td><td>筆電平台功耗控制器（桌機免勾）</td></tr>
    <tr><td><b>NVIDIA DLISR</b></td><td class="skip">不勾</td><td>深度學習影像超解析度 SDK 元件（一般遊戲不需要）</td></tr>
    <tr><td><b>NVIDIA App (及下方所有子項目)</b></td><td class="skip">不勾</td><td>新版官方遊戲最佳化與錄影套件（包含 Container / ShadowPlay / Backend）</td></tr>
  </table>

  <h2>二、 安裝微調 (Installation Tweaks)</h2>
  <table>
    <tr><th style="width:36%">英文選項</th><th style="width:10%">建議</th><th>中文功能說明</th></tr>
    <tr><td><b>Disable Installer Telemetry &amp; Advertising</b></td><td class="req">必勾</td><td>停用安裝程式遙測與廣告畫面</td></tr>
    <tr><td><b>Unattended Express Installation</b></td><td class="rec">建議</td><td>無人值守快速安裝（自動完成安裝流程）</td></tr>
    <tr><td><b>Perform a Clean Installation</b></td><td class="rec">建議</td><td>執行全新安裝（清除舊版驅動設定檔與快取）</td></tr>
    <tr><td><b>Add Hardware Support</b></td><td class="skip">不勾</td><td>強制寫入硬體相容性 ID（魔改驅動或特殊筆電才用）</td></tr>
    <tr><td><b>Enable DLSS Indicator</b></td><td class="skip">不勾</td><td>遊戲內左下角顯示 DLSS 版本浮水印（除錯測試用）</td></tr>
    <tr><td><b>Disable Multiplane Overlay (MPO)</b></td><td class="opt">依需求</td><td>停用多平面重疊（若雙螢幕看網頁/影片會閃爍黑屏可勾選修復）</td></tr>
    <tr><td><b>Disable Ansel</b></td><td class="rec">建議</td><td>停用 Ansel 遊戲截圖功能（釋放熱鍵並減少背景掛載）</td></tr>
    <tr><td><b>Show Expert Tweaks</b></td><td class="rec">建議</td><td>展開進階專家微調選項（顯示下方第三區設定）</td></tr>
  </table>

  <h2>三、 進階專家微調 (Show Expert Tweaks)</h2>
  <table>
    <tr><th style="width:38%">英文選項</th><th style="width:10%">建議</th><th>中文功能說明</th></tr>
    <tr><td><b>Disable Driver Telemetry</b></td><td class="rec">建議</td><td>停用驅動程式背景遙測服務</td></tr>
    <tr><td><b>Disable NVIDIA Container</b></td><td class="warn">勿勾</td><td>⚠️ 勾選會導致「NVIDIA 控制面板」無法開啟，千萬別勾</td></tr>
    <tr><td><b>Disable NVIDIA HD Audio device sleep timer</b></td><td class="opt">依需求</td><td>解決 HDMI 螢幕喇叭待機喚醒後前 1~2 秒沒聲音的問題</td></tr>
    <tr><td><b>Enable Message Signaled Interrupts</b></td><td class="rec">建議</td><td>啟用 MSI 中斷模式（降低顯卡與 CPU 通訊延遲）</td></tr>
    <tr><td><b>Disable HDCP</b></td><td class="warn">勿勾</td><td>⚠️ 勾選會導致 Netflix、Disney+ 等串流平台無法看高畫質</td></tr>
    <tr><td><b>Apply NVENC Session Limit Patch</b></td><td class="opt">依需求</td><td>解除 NVENC 同時轉碼數量限制（多開直播或媒體伺服器轉碼用）</td></tr>
    <tr><td><b>Start external application</b></td><td class="skip">不勾</td><td>安裝完成後自動執行自訂外部程式</td></tr>
  </table>

  <div class="tip">💡 提示：勾選完畢後，可點 NVCleanstall 左下角「Save Settings」存成 .ini 檔供下次自動載入。</div>
</body>
</html>
'@

    $outHtml = Join-Path $env:TEMP "W11Tool_NVCleanstall_Guide.html"
    [System.IO.File]::WriteAllText($outHtml, $html, (New-Object System.Text.UTF8Encoding $true))
    Start-Process $outHtml
}