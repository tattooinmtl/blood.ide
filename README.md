# Blood.ide

A full-screen Terminal IDE & capability-isolated AI coding harness written in **Blood**, powered by **MiniMax** (`https://api.minimax.io/v1`).

## Features
- **Full-screen Terminal IDE (`pkg/tui`):** 3-pane split layout with **File Explorer**, **Line-Numbered Code Viewer**, **MiniMax Agent Chat**, **Status Bar**, and a **`Ctrl+M` Model Picker** modal — running on a non-blocking background worker so the UI stays responsive while MiniMax thinks or runs tools.
- **Key-first model discovery:** Immediately queries `GET /v1/models` as soon as `MINIMAX_API_KEY` is provided (env var, startup prompt, or `/key`).
- **Explicit Blood effects:** Separates `HttpClient`, `std.sys.Fs`, `std.sys.Process`, `std.sys.Env`, and `std.sys.Stdio` cleanly behind typed capabilities.
- **Agent coding loop:** Built-in `read_file`, `write_file`, `list_dir`, and `run_cmd` tools with configurable `ToolPolicy`.
- **Dual mode:** Launches the full-screen TUI automatically in interactive terminals, or pass `--cli` (or pipe stdin/stdout) for the classic line-based CLI.

## Keybindings (TUI)
- `Enter` — Send prompt / run slash command (`/key`, `/models`, `/use`, `/base`, `/reset`, `/files`, `/quit`) or open selected file
- `Tab` — Cycle active pane (`Files` → `Editor` → `MiniMax Agent`)
- `Up/Down` or `j/k` — Navigate files or scroll code (`PgUp`/`PgDn` for fast scroll)
- `Ctrl+M` — Toggle MiniMax Model Picker modal
- `Ctrl+R` — Refresh workspace file list
- `Ctrl+C` — Quit

## Quick Start

```bash
export MINIMAX_API_KEY="your-key-here"
# Optional:
# export MINIMAX_BASE_URL="https://api.minimax.io/v1"
# export MINIMAX_MODEL="MiniMax-M2"

blood test
blood run            # Full-screen Terminal IDE (default in TTY)
blood run -- --cli   # Line-based interactive CLI
```

See [plan.md](plan.md) for the full architecture.
