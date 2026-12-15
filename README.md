# Gemini Live 語音視覺助理 Gemini Live Assistant

[English](README.en.md) | 中文

這是一個**即時語音＋視覺的 AI 助理**：打開網頁、按下開始，就能用麥克風直接跟 AI 說話，AI 也會用聲音回答。打開鏡頭或分享螢幕之後，AI 還能「看到」畫面，針對你給它看的東西回應。

本專案以 LiveKit 官方範例 [gemini-live-quickstart](https://github.com/livekit-examples/gemini-live-quickstart) 為基礎修改而成，主要差異如下：

- 模型改用 `gemini-4-live`（Gemini 4 Live）。想換別的模型，在 `agent/.env.local` 加一行 `GEMINI_LIVE_MODEL=模型名稱` 即可，例如 `gemini-3.8-live`。
- AI 說中文時一律使用繁體中文。
- `livekit-agents` 升級到 1.6 版。
- 加上 Windows 的一鍵啟動／停止腳本（`start.bat`、`stop.bat`）。
- 加上中文的專案總覽文件 [docs/PROJECT-OVERVIEW.md](docs/PROJECT-OVERVIEW.md)，說明架構、API 金鑰、角色設計與多人使用的限制。

## 系統架構

![系統架構圖](docs/images/architecture.png)

整個系統分成四個部分：

| 部分 | 技術 | 負責的工作 |
|---|---|---|
| 前端網站 | Next.js 15 + React 19 | 顯示畫面，並在伺服器端簽發 LiveKit 的連線憑證（token） |
| 媒體伺服器 | LiveKit Cloud | 負責 WebRTC 即時音視訊連線，在使用者和 AI 之間轉送聲音與影像 |
| AI Agent | Python + LiveKit Agents 1.6 | 加入通話房間，把使用者的聲音與影像送給 Gemini，再把回答播回去 |
| 大型語言模型 | Gemini Live API | 即時聽懂語音、看懂影像，直接用語音回答 |

## 需要準備的東西

**帳號與金鑰**：

- [LiveKit Cloud](https://cloud.livekit.io) 帳號（免費方案即可），取得 `LIVEKIT_URL`、`LIVEKIT_API_KEY`、`LIVEKIT_API_SECRET`。
- [Google AI Studio](https://aistudio.google.com/apikey) 的 Gemini API 金鑰（`GOOGLE_API_KEY`）。

**要先安裝的工具**（以 Windows 為例）：

| 工具 | 用途 | 安裝方式 |
|---|---|---|
| uv | Python 套件管理工具，會自動下載 Python 3.11 並建立虛擬環境 | `winget install astral-sh.uv` |
| Node.js 18 以上 | 執行前端網站 | `winget install OpenJS.NodeJS.LTS` |
| pnpm | 前端的套件管理工具 | `npm install -g pnpm` |
| LiveKit CLI（選用） | 可以用 `lk app env -w` 自動寫入 LiveKit 金鑰 | `winget install LiveKit.LiveKitCLI` |

## 安裝

1. 下載程式碼：

   ```bash
   git clone https://github.com/dr-chenglung/gemini-live-assistant.git
   cd gemini-live-assistant
   ```

2. 安裝 AI Agent 的套件。`uv sync` 會照 `uv.lock` 鎖定的版本安裝，主要套件是 `livekit-agents[google,images]` 和 `python-dotenv`：

   ```bash
   cd agent
   uv sync
   cp .env.example .env.local
   ```

   接著編輯 `agent/.env.local`，填入 `LIVEKIT_URL`、`LIVEKIT_API_KEY`、`LIVEKIT_API_SECRET`、`GOOGLE_API_KEY`。

3. 安裝前端網站的套件：

   ```bash
   cd ../frontend
   pnpm install
   cp .env.example .env.local
   ```

   接著編輯 `frontend/.env.local`，填入同一組 `LIVEKIT_URL`、`LIVEKIT_API_KEY`、`LIVEKIT_API_SECRET`。

## 執行

**Windows**：在專案根目錄雙擊 `start.bat`。它會開兩個視窗，分別執行 AI Agent 和前端網站，等網站準備好之後自動打開 <http://localhost:3000>。要結束時執行 `stop.bat`。

**其他系統**：開兩個終端機，分別執行：

```bash
# 終端機 A：AI Agent
cd agent
uv run agent.py dev
```

```bash
# 終端機 B：前端網站
cd frontend
pnpm dev
```

然後用瀏覽器打開 <http://localhost:3000>，按下開始就可以對 AI 說話。畫面下方的控制列可以開關麥克風、鏡頭和螢幕分享。

> 前端固定使用 3000 埠。如果 3000 埠已經被其他程式占用，`start.bat` 會停下來並提示你先關掉那個程式。

## 改變 AI 的角色

AI 的角色設定在 `agent/agent.py` 最上面的 `PERSONA_INSTRUCTIONS` 字串。只要改寫這段文字，就能把它變成英文老師、健身教練或賽事講評員。

## 文件

| 文件 | 內容 |
|---|---|
| [docs/PROJECT-OVERVIEW.md](docs/PROJECT-OVERVIEW.md) | 專案總覽（中文）：Gemini Live 與 Live Translate 的差別、架構、API 金鑰、角色設計與防護、多人同時使用的限制 |
| [docs/livekit-quickstart/](docs/livekit-quickstart/) | LiveKit 官方範例原有的英文文件：[架構](docs/livekit-quickstart/ARCHITECTURE.md)、[客製化](docs/livekit-quickstart/CUSTOMIZATION.md)、[部署](docs/livekit-quickstart/DEPLOY.md)、[問題排除](docs/livekit-quickstart/TROUBLESHOOTING.md) |

## 授權與來源

本專案以 MIT 授權釋出（見 [LICENSE](LICENSE)）。原始程式碼來自 LiveKit 的 [gemini-live-quickstart](https://github.com/livekit-examples/gemini-live-quickstart)，前端源自 [agent-starter-react](https://github.com/livekit-examples/agent-starter-react)，兩者都採用 MIT 授權；原範例的授權條款見 [THIRD_PARTY_LICENSES.md](THIRD_PARTY_LICENSES.md)。
