# Blood.ide

A full-screen Terminal IDE & capability-isolated AI coding harness written in **Blood**, powered by **MiniMax** (`https://api.minimax.io/v1`).

## Features
- **Full-screen Terminal IDE (`pkg/tui`):** 3-pane split layout with **File Explorer** (with directory navigation & `..` parent traversal), **Line-Numbered Code Viewer & Inline Editor** (`Ctrl+E` to edit, `Ctrl+S` to save), **MiniMax Agent Chat** with live tool-call notifications, **Status Bar**, and a **`Ctrl+M` Model Picker** modal — running on a non-blocking background worker.
- **Key-first model discovery:** Immediately queries `GET /v1/models` as soon as `MINIMAX_API_KEY` is provided (env var, startup prompt, or `/key`).
- **Explicit Blood effects:** Separates `HttpClient`, `std.sys.Fs`, `std.sys.Process`, `std.sys.Env`, and `std.sys.Stdio` cleanly behind typed capabilities.
- **Agent coding tools:** `read_file`, `edit_file` (targeted substring patch), `write_file`, `grep_search` (recursive workspace search), `list_dir`, and `run_cmd` with configurable `ToolPolicy`.
- **Dual mode:** Launches the full-screen TUI automatically in interactive terminals, or pass `--cli` (or pipe stdin/stdout) for the classic line-based CLI.

## Keybindings (TUI)
- `Enter` — Send prompt / slash command (`/key`, `/models`, `/use`, `/base`, `/reset`, `/files`, `/quit`) or open selected file/directory
- `Tab` — Cycle active pane (`Files` → `Editor` → `MiniMax Agent`)
- `Ctrl+E` — Toggle inline editing in the Editor pane (`Esc` exits edit mode)
- `Ctrl+S` — Save edited file to disk
- `Up/Down` or `j/k` — Navigate files or scroll code (`PgUp`/`PgDn` for fast scroll)
- `Ctrl+M` — Toggle MiniMax Model Picker modal
- `Ctrl+R` — Refresh current directory
- `Ctrl+C` — Quit

## Install the `blood` Command

Run the installer to launch **Blood.ide** from any terminal just by typing `blood` (while `blood build`, `blood test`, `blood check`, etc. still forward seamlessly to the Blood compiler):

**Windows (PowerShell):**
```powershell
git -C C:\Users\ThePa\blood.ide pull
powershell -ExecutionPolicy Bypass -File C:\Users\ThePa\blood.ide\install\install.ps1
. $PROFILE
blood
```

**Linux / macOS:**
```bash
./install/install.sh
export PATH="$HOME/.local/bin:$PATH"
blood
```

## Quick Start

```bash
export MINIMAX_API_KEY="your-key-here"
# Optional:
# export MINIMAX_BASE_URL="https://api.minimax.io/v1"
# export MINIMAX_MODEL="MiniMax-M2"

blood                # Full-screen Terminal IDE (default in TTY)
blood --cli          # Line-based interactive CLI
blood test           # Forwards to the Blood compiler
```

See [plan.md](plan.md) for the full architecture.
