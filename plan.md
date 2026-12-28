# Plan: Blood Coding Harness for MiniMax (`api.minimax.io`)

## 1. Goal
Build a lightweight, reliable coding harness written in **Blood** that connects to **MiniMax** (`https://api.minimax.io/v1`), automatically fetches and lists available models as soon as an API key is configured, and enables an AI coding loop with file and shell tools.

---

## 2. Core Principles
- **Key-first discovery:** Never hardcode model IDs as the only option. As soon as `MINIMAX_API_KEY` is set (env var or interactive prompt), immediately call `GET /v1/models` and display the returned list.
- **Explicit capabilities/effects:** Isolate network I/O (`HttpClient`), filesystem reads/writes (`std.sys.Fs`), shell execution (`std.sys.Process`), environment access (`std.sys.Env`), and terminal I/O (`std.sys.Stdio`) into clear modules so the AI agent cannot silently run unintended actions.
- **Minimal dependencies:** Rely on Blood's standard library (`std.json`, `std.sys.*`, `std.bytes`, `std.text`), wrapping HTTP, JSON, env vars, and process execution behind clean internal interfaces.
- **Configurable endpoint:** Support `MINIMAX_BASE_URL` override (default: `https://api.minimax.io/v1`).

---

## 3. Architecture & File Layout

```text
blood-minimax-harness/
├── package.blood        # Blood package manifest
├── plan.md              # Architecture and implementation plan
├── config.blood         # Env var loading (MINIMAX_API_KEY, MINIMAX_BASE_URL, MINIMAX_MODEL)
├── minimax.blood        # HTTP client service + layer: fetch_models(), chat_completion()
├── tools.blood          # Agent tools: read_file, write_file, list_dir, run_cmd
├── agent.blood          # Prompt loop, tool-call dispatch, conversation state
├── cli.blood            # Interactive CLI (/models, /use, /key, /base, /reset, /help, /exit)
└── main.blood           # Entry point
```

---

## 4. Usage

```bash
export MINIMAX_API_KEY="your-key-here"
# Optional overrides:
# export MINIMAX_BASE_URL="https://api.minimax.io/v1"
# export MINIMAX_MODEL="MiniMax-M2"

blood run
```

Interactive commands:
- `/models` — fetch and display available models from `GET /v1/models`
- `/use <model-id|index>` — select active model
- `/key <api-key>` — set API key and immediately discover available models
- `/base <url>` — set MiniMax API base URL
- `/reset` — clear conversation history
- `/help` — show command help
- `/exit` — quit the harness
