# Blood.ide

A lightweight, capability-isolated AI coding IDE & harness written in **Blood**, powered by **MiniMax** (`https://api.minimax.io/v1`).

## Features
- **Key-first model discovery:** Immediately queries `GET /v1/models` as soon as `MINIMAX_API_KEY` is provided (env var, startup prompt, or `/key`).
- **Explicit Blood effects:** Separates `HttpClient`, `std.sys.Fs`, `std.sys.Process`, `std.sys.Env`, and `std.sys.Stdio` cleanly behind typed capabilities.
- **Agent coding loop:** Built-in `read_file`, `write_file`, `list_dir`, and `run_cmd` tools with configurable `ToolPolicy`.
- **Zero external Blood package dependencies:** Built directly on Blood's standard library.

## Quick Start

```bash
export MINIMAX_API_KEY="your-key-here"
# Optional:
# export MINIMAX_BASE_URL="https://api.minimax.io/v1"
# export MINIMAX_MODEL="MiniMax-M2"

blood test
blood run
```

See [plan.md](plan.md) for the full architecture and interactive commands.
