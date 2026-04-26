# test.ps1 — 執行所有單元測試（不需要硬體）

$ErrorActionPreference = "Stop"

# 找 cargo
$cargo = "$env:USERPROFILE\.cargo\bin\cargo.exe"
if (-not (Test-Path $cargo)) {
    Write-Error "找不到 cargo，請先安裝 Rust: https://rustup.rs"
    exit 1
}

$projectRoot = $PSScriptRoot
Write-Host "=== BMC Serial MCP Server — 單元測試 ===" -ForegroundColor Cyan
Write-Host "專案路徑: $projectRoot"
Write-Host ""

# 執行測試
Write-Host ">>> cargo test" -ForegroundColor Yellow
& $cargo test --manifest-path "$projectRoot\Cargo.toml" 2>&1

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "✅ 所有測試通過" -ForegroundColor Green
} else {
    Write-Host ""
    Write-Host "❌ 測試失敗，請查看上方錯誤訊息" -ForegroundColor Red
    exit 1
}
