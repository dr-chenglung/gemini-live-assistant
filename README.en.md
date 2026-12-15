# Gemini Live Assistant

English | [中文](README.md)

This is a **real-time voice and vision AI assistant**. You open a web page, press Start, and talk to the AI with your microphone. The AI answers with its own voice. When you turn on your camera or share your screen, the AI can also see the picture and talk about what you show it.

This project is based on the LiveKit example [gemini-live-quickstart](https://github.com/livekit-examples/gemini-live-quickstart). The main changes are:

- The model is `gemini-4-live` (Gemini 4 Live). To use another model, add one line `GEMINI_LIVE_MODEL=<model name>` to `agent/.env.local`, for example `gemini-3.8-live`.
- When the AI speaks Chinese, it always uses Traditional Chinese.
- `livekit-agents` is updated to version 1.6.
- There are one-click start and stop scripts for Windows (`start.bat`, `stop.bat`).
- There is a project overview in Chinese, [docs/PROJECT-OVERVIEW.md](docs/PROJECT-OVERVIEW.md). It explains the architecture, the API keys, persona design, and the limits when many people use the app at the same time.

## Architecture

![Architecture](docs/images/architecture.png)

The system has four parts:

| Part | Technology | What it does |
|---|---|---|
| Web frontend | Next.js 15 + React 19 | Shows the user interface. Its server creates the LiveKit access token. |
| Media server | LiveKit Cloud | Handles the real-time WebRTC connection. It carries voice and video between the user and the AI. |
| AI agent | Python + LiveKit Agents 1.6 | Joins the call room, sends the user's voice and video to Gemini, and plays the answer back. |
| Language model | Gemini Live API | Understands voice and images in real time and answers with voice. |

## What you need

**Accounts and keys:**

- A [LiveKit Cloud](https://cloud.livekit.io) account (the free plan is enough). You need `LIVEKIT_URL`, `LIVEKIT_API_KEY`, and `LIVEKIT_API_SECRET`.
- A Gemini API key (`GOOGLE_API_KEY`) from [Google AI Studio](https://aistudio.google.com/apikey).

**Tools to install** (Windows commands shown):

| Tool | Purpose | How to install |
|---|---|---|
| uv | Python package manager. It downloads Python 3.11 and creates the virtual environment for you. | `winget install astral-sh.uv` |
| Node.js 18 or newer | Runs the web frontend | `winget install OpenJS.NodeJS.LTS` |
| pnpm | Package manager for the frontend | `npm install -g pnpm` |
| LiveKit CLI (optional) | `lk app env -w` can write the LiveKit keys into the env files for you | `winget install LiveKit.LiveKitCLI` |

## Install

1. Get the code:

   ```bash
   git clone https://github.com/dr-chenglung/gemini-live-assistant.git
   cd gemini-live-assistant
   ```

2. Install the packages for the AI agent. `uv sync` installs the exact versions in `uv.lock`. The main packages are `livekit-agents[google,images]` and `python-dotenv`.

   ```bash
   cd agent
   uv sync
   cp .env.example .env.local
   ```

   Then open `agent/.env.local` and fill in `LIVEKIT_URL`, `LIVEKIT_API_KEY`, `LIVEKIT_API_SECRET`, and `GOOGLE_API_KEY`.

3. Install the packages for the web frontend:

   ```bash
   cd ../frontend
   pnpm install
   cp .env.example .env.local
   ```

   Then open `frontend/.env.local` and fill in the same `LIVEKIT_URL`, `LIVEKIT_API_KEY`, and `LIVEKIT_API_SECRET`.

## Run

**Windows:** double-click `start.bat` in the project folder. It opens two windows, one for the AI agent and one for the frontend. When the web page is ready, it opens <http://localhost:3000> for you. Run `stop.bat` to stop both.

**Other systems:** open two terminals and run:

```bash
# Terminal A: the AI agent
cd agent
uv run agent.py dev
```

```bash
# Terminal B: the web frontend
cd frontend
pnpm dev
```

Then open <http://localhost:3000> in your browser, press Start, and talk to the AI. The control bar at the bottom turns the microphone, camera, and screen share on and off.

> The frontend always uses port 3000. If another program already uses port 3000, `start.bat` stops and tells you to close that program first.

## Change the AI's role

The AI's role is the `PERSONA_INSTRUCTIONS` text at the top of `agent/agent.py`. Change this text to turn the AI into, for example, an English teacher, a fitness coach, or a sports commentator.

## Documents

| Document | Content |
|---|---|
| [docs/PROJECT-OVERVIEW.md](docs/PROJECT-OVERVIEW.md) | Project overview (in Chinese): Gemini Live vs. Live Translate, architecture, API keys, persona design and safety rules, limits for many users |
| [docs/livekit-quickstart/](docs/livekit-quickstart/) | The original English documents from the LiveKit example: [Architecture](docs/livekit-quickstart/ARCHITECTURE.md), [Customization](docs/livekit-quickstart/CUSTOMIZATION.md), [Deploy](docs/livekit-quickstart/DEPLOY.md), [Troubleshooting](docs/livekit-quickstart/TROUBLESHOOTING.md) |

## License and credits

This project uses the MIT License (see [LICENSE](LICENSE)). The original code comes from LiveKit's [gemini-live-quickstart](https://github.com/livekit-examples/gemini-live-quickstart). The frontend comes from [agent-starter-react](https://github.com/livekit-examples/agent-starter-react). Both use the MIT License, and the original license is in [THIRD_PARTY_LICENSES.md](THIRD_PARTY_LICENSES.md).
