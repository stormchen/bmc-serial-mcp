# setup.ps1 — 一鍵建置 release binary 並注冊到 Claude Code
#
# 執行方式（PowerShell 以系統管理員開啟）：
#   .\setup.ps1
#
# 做了什麼：
#   1. cargo build --release
#   2. 將 MCP server 設定寫入 ~/.claude/settings.json

$ErrorActionPreference = "Stop"

# ── 設定 ──────────────────────────────────────────────────────────
$projectRoot   = $PSScriptRoot
$binaryName    = "serial-mcp-server.exe"
$binaryPath    = Join-Path $projectRoot "target\release\$binaryName"
$settingsPath  = "$env:USERPROFILE\.claude\settings.json"
$mcpServerName = "serial-bmc"
# ──────────────────────────────────────────────────────────────────

# 找 cargo
$cargo = "$env:USERPROFILE\.cargo\bin\cargo.exe"
if (-not (Test-Path $cargo)) {
    Write-Error "找不到 cargo，請先安裝 Rust: https://rustup.rs"
    exit 1
}

Write-Host "=== BMC Serial MCP Server — 一鍵部署 ===" -ForegroundColor Cyan
Write-Host ""

# ── Step 1: 建置 ──
Write-Host "[1/2] 建置 release binary..." -ForegroundColor Yellow
& $cargo build --release --manifest-path "$projectRoot\Cargo.toml" 2>&1

if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ 建置失敗" -ForegroundColor Red
    exit 1
}

if (-not (Test-Path $binaryPath)) {
    Write-Error "建置成功但找不到 binary: $binaryPath"
    exit 1
}

Write-Host "✅ 建置完成: $binaryPath" -ForegroundColor Green
Write-Host ""

# ── Step 2: 更新 Claude Code settings.json ──
Write-Host "[2/2] 注冊 MCP Server 到 Claude Code..." -ForegroundColor Yellow

# 讀取現有設定
if (Test-Path $settingsPath) {
    $settings = Get-Content $settingsPath -Raw -Encoding utf8 | ConvertFrom-Json
} else {
    $settings = [PSCustomObject]@{}
}

# 建立 MCP server 設定物件
$serverConfig = [PSCustomObject]@{
    command = $binaryPath
    args    = @()
    env     = [PSCustomObject]@{ RUST_LOG = "info" }
}

# 更新或新增 mcpServers
if ($null -eq $settings.mcpServers) {
    $settings | Add-Member -NotePropertyName "mcpServers" `
        -NotePropertyValue ([PSCustomObject]@{ $mcpServerName = $serverConfig }) `
        -Force
} else {
    $settings.mcpServers | Add-Member -NotePropertyName $mcpServerName `
        -NotePropertyValue $serverConfig `
        -Force
}

# 寫回檔案（保持 UTF-8 無 BOM）
$json = $settings | ConvertTo-Json -Depth 10
[System.IO.File]::WriteAllText($settingsPath, $json, [System.Text.UTF8Encoding]::new($false))

Write-Host "✅ 已更新: $settingsPath" -ForegroundColor Green
Write-Host ""
Write-Host "=== 完成！請重啟 Claude Code 以套用 MCP 設定 ===" -ForegroundColor Cyan
Write-Host ""
Write-Host "MCP Server 名稱: $mcpServerName"
Write-Host "Binary 路徑:    $binaryPath"
Write-Host ""
Write-Host "可用工具:"
Write-Host "  • list_ports        — 列出串口"
Write-Host "  • open              — 開啟連線"
Write-Host "  • read              — 讀取（ANSI 自動過濾）"
Write-Host "  • write             — 傳送指令"
Write-Host "  • close             — 關閉連線"
Write-Host "  • bmc_tftp_deploy   — TFTP 自動部署"
