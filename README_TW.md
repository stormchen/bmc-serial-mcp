# 串口 MCP 伺服器（BMC Console 強化版）

[![Rust](https://img.shields.io/badge/rust-1.70+-orange.svg)](https://rust-lang.org)
[![RMCP](https://img.shields.io/badge/RMCP-0.3.2-blue.svg)](https://github.com/modelcontextprotocol/rust-sdk)
[![License](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)

專業的模型上下文協定 (MCP) 串口通訊伺服器。為 AI 助手提供全面的串口通訊功能，專為透過 USB-to-TTL 連接 **BMC Console** 進行除錯與自動化部署而強化。

> 📖 **語言版本**: [English](README.md) | [中文](README_ZH.md)

## ✨ 功能特性

- 🚀 **生產就緒**: 真實硬體整合，提供 6 個串口通訊工具
- 🖥️ **BMC Console 支援**: 專為 IPMI SOL / USB-to-TTL BMC 連線最佳化
- 🧹 **ANSI 自動過濾**: 讀取資料時自動剝除顏色代碼與游標控制序列，讓 AI 分析乾淨文字
- 📦 **TFTP 自動部署**: 一鍵將編譯檔案複製至 Tftpd64，並在 BMC Console 執行下載指令
- 🔌 **跨平台支援**: Windows、Linux、macOS，自動埠偵測
- 📡 **完整串口控制**: 列出埠、連線、傳送/接收資料，完整設定
- 📝 **多種資料格式**: UTF-8、Hex、Base64 編碼支援，帶逾時處理
- ⚡ **高效能**: 基於 Tokio 非同步執行時，支援並行連線

## 🏗️ 架構

```
┌─────────────────┐    ┌──────────────────┐    ┌─────────────────┐
│   MCP 客戶端    │◄──►│  串口 MCP        │◄──►│  BMC Console    │
│   (Claude/AI)   │    │  伺服器          │    │  (USB-to-TTL)   │
└─────────────────┘    └──────────────────┘    └─────────────────┘
                              │
                    ┌─────────┴─────────┐
                    ▼                   ▼
             ┌──────────┐       ┌──────────────┐
             │ ANSI 過濾 │       │ Tftpd64 根目錄│
             │ (自動)   │       │ C:\Program   │
             └──────────┘       │ Files\Tftpd64│
                                └──────────────┘
```

## 🚀 快速開始

### 前置要求

**硬體要求:**
- **串口裝置**: BMC Console（IPMI SOL）、STM32、Arduino、ESP32 或任何 UART 相容裝置
- **連線**: USB 轉串口轉換器（CH340、FTDI、CP2102 等）
- **BMC 部署**: 需安裝 [Tftpd64](https://pjo2.github.io/tftpd64/)，預設根目錄為 `C:\Program Files\Tftpd64`

**軟體要求:**
- Rust 1.70+
- 串口裝置驅動程式（大多數系統自動偵測）

### 安裝

```bash
git clone https://github.com/adancurusul/serial-mcp-server.git
cd serial-mcp-server
cargo build --release
```

### 一鍵建置與注冊（Windows）

專案提供 PowerShell 腳本，自動完成建置與 Claude Code 設定：

```powershell
# 建置 release binary 並自動寫入 ~/.claude/settings.json
.\setup.ps1
```

腳本完成後重啟 Claude Code，即可直接使用所有工具，無需手動編輯設定檔。

### 手動 MCP 客戶端設定

若需手動設定，將以下內容加入 `~/.claude/settings.json`：

**Windows:**
```json
{
  "mcpServers": {
    "serial-bmc": {
      "command": "C:\\Git source\\serial-mcp-server\\target\\release\\serial-mcp-server.exe",
      "args": [],
      "env": {
        "RUST_LOG": "info"
      }
    }
  }
}
```

**macOS/Linux:**
```json
{
  "mcpServers": {
    "serial-bmc": {
      "command": "/path/to/serial-mcp-server/target/release/serial-mcp-server",
      "args": [],
      "env": {
        "RUST_LOG": "info"
      }
    }
  }
}
```

## 🖥️ BMC Console 使用場景

### 基本除錯流程

```
1. 列出可用串口，找到 BMC 連線的 COM 埠
2. 開啟連線（通常 115200 8N1）
3. 讀取 Console 輸出 → ANSI 代碼自動過濾，AI 可直接分析
4. 傳送指令並觀察回應
```

**AI 提示範例:**
```
請連線到 COM3（115200 baud），讀取 BMC Console 目前輸出，
告訴我系統目前狀態與任何錯誤訊息。
```

### TFTP 自動化部署流程

```
1. 在本機編譯韌體/映像檔
2. 呼叫 bmc_tftp_deploy，指定檔案路徑與 TFTP 伺服器 IP
3. 工具自動：複製檔案 → 發送 tftp 指令 → 等待 done
```

**AI 提示範例:**
```
請將 C:\builds\firmware.bin 部署到 BMC，
TFTP 伺服器 IP 是 192.168.1.100，使用連線 <connection_id>。
```

## 🛠️ 完整工具集（6 個工具）

### 串口基礎工具（5 個）

| 工具 | 描述 | 狀態 |
|------|------|------|
| `list_ports` | 探索系統上可用的串口 | ✅ 生產就緒 |
| `open` | 開啟帶設定的串口連線 | ✅ 生產就緒 |
| `write` | 向已連線裝置傳送資料 | ✅ 生產就緒 |
| `read` | 從裝置讀取資料（ANSI 自動過濾，帶逾時） | ✅ 生產就緒 |
| `close` | 完整關閉串口連線 | ✅ 生產就緒 |

### BMC 部署工具（1 個）

| 工具 | 描述 | 狀態 |
|------|------|------|
| `bmc_tftp_deploy` | 複製檔案至 Tftpd64 → 發送 tftp 下載指令 → 等待完成 | ✅ 生產就緒 |

#### `bmc_tftp_deploy` 參數

| 參數 | 類型 | 必填 | 說明 |
|------|------|------|------|
| `connection_id` | string | ✅ | 已開啟的串口連線 ID |
| `file_path` | string | ✅ | 本機待部署檔案的完整路徑 |
| `server_ip` | string | ✅ | BMC 要從此 IP 下載檔案（即本機 IP） |
| `timeout_ms` | number | — | 等待 `done` 的逾時時間（預設 30000 ms） |

## 🧹 ANSI 過濾說明

BMC Console（尤其是 IPMI SOL）輸出大量 ANSI 轉義字元，例如：

```
\x1B[0;32m[ OK ]\x1B[0m Starting service...
\x1B[2J\x1B[H
```

本伺服器在所有 `read` 操作的 UTF-8 路徑中**自動**過濾這些序列，AI 收到的是乾淨的純文字：

```
[ OK ] Starting service...
```

支援的過濾類型：
- CSI 序列（顏色、粗體、游標移動、清屏等）
- 雙字元 ESC 序列（`\x1Bc` 全重置等）

## 🌍 支援的硬體

### 目標裝置
- **BMC Console**: IPMI SOL、板載管理控制器
- **嵌入式系統**: STM32、Arduino、ESP32、ESP8266
- **工業裝置**: Modbus、RS485 轉換器
- **IoT 裝置**: 帶串口通訊的感測器、執行器

### 串口介面
- **USB 轉串口**: CH340、CH343、FTDI、CP2102
- **內建 USB**: 帶 USB-CDC 的 STM32、Arduino Leonardo
- **硬體 UART**: 直接 UART 連線

### 平台支援

| 平台 | 埠格式 | 範例 |
|------|---------|------|
| Windows | `COMx` | COM1, COM3, COM19 |
| Linux | `/dev/ttyXXX` | /dev/ttyUSB0, /dev/ttyACM0 |
| macOS | `/dev/tty.xxx` | /dev/tty.usbserial-1234 |

## 📦 技術細節

### ANSI 過濾實作
- Regex pattern：`\x1B(?:[@-Z\\-_]|\[[0-?]*[ -/]*[@-~])`
- `OnceLock` 確保 regex 只編譯一次
- 位於 `src/utils.rs` → `DataConverter::strip_ansi()`
- 自動套用於 `encode_data()` 的 UTF-8 路徑

### TFTP 部署實作
- 檔案複製：`std::fs::copy` → `C:\Program Files\Tftpd64\<filename>`
- 指令格式：`tftp -g -r <filename> <server_ip>\r\n`
- 監控迴圈：每 500ms 讀取一批輸出，偵測 `done`（不分大小寫）
- 位於 `src/tools/bmc_deploy.rs`

### 效能特徵
- **非同步架構**: Tokio 執行時，支援並行連線
- **零額外延遲**: ANSI 過濾在記憶體中完成，不影響串口吞吐
- **可配置逾時**: 所有讀寫操作均支援毫秒級逾時設定

## 🧪 測試

### 不需硬體的單元測試

```powershell
.\test.ps1
```

或直接執行：

```powershell
cargo test
```

| 測試項目 | 驗證內容 |
|---------|---------|
| `test_strip_ansi` | ANSI 顏色碼、清屏、ESC reset 是否正確剝除 |
| `test_data_converter_encode_decode` | hex / base64 / text 編解碼正確性 |
| `test_validator` | baud rate、data bits、parity 驗證邏輯 |
| `test_buffer_utils` | buffer 分割與 checksum 計算 |
| `test_escape_unescape` | 特殊字元轉義對稱性 |

### 接上硬體後的整合測試

前置條件：BMC 透過 USB-to-TTL 連接、Tftpd64 已啟動。

| 步驟 | 對 Claude 說 | 驗證點 |
|------|------------|--------|
| 1 | 列出所有串口 | 找到 BMC 的 COM 埠 |
| 2 | 開啟 COM? 115200 baud | 取得 connection_id |
| 3 | 讀取串口輸出 2 秒 | 回傳文字中**不含** `\x1B[` |
| 4 | 部署 `C:\builds\test.bin`，server_ip 填本機 IP | 看到 `TFTP deploy succeeded` |
| 5 | 關閉連線 | 確認釋放 |

## 🙏 致謝

感謝以下開源專案：

- [serialport-rs](https://crates.io/crates/serialport) - 串口通訊函式庫
- [rmcp](https://github.com/modelcontextprotocol/rust-sdk) - Rust MCP SDK
- [tokio](https://tokio.rs/) - 非同步執行時
- [regex](https://crates.io/crates/regex) - 正規表達式引擎（用於 ANSI 過濾）

## 📄 授權條款

本專案採用 MIT 授權條款。詳細資訊請參閱 [LICENSE](LICENSE) 文件。

---

⭐ 如果這個專案對你有幫助，請給我們一個 Star！
