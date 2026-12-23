# __PROJECT_NAME__

## Layout
- `src/server/` -> `ServerScriptService`
- `src/client/` -> `StarterPlayer.StarterPlayerScripts`
- `src/shared/` -> `ReplicatedStorage`
- `tests/` -> logic tests + negative control (`rbx-headless` or `lune`)
- `scripts/check.py` -> build, sourcemap, lint, format, typecheck, tests

## Commands
- Verify: `python3 scripts/check.py` (Windows: `python scripts/check.py`)
- Build: `rojo build default.project.json -o build/place.rbxlx`
- Test: `lune run tests/pass.test.luau`, or `rbx-headless --empty --plain tests/pass.test.luau`

## Rules
- Use files + Rojo for code; use Studio MCP for playtests and visual checks.
- Keep one Studio writer at a time.
- Done requires real command/test evidence, not prose.
- Never upload assets or publish places without explicit owner approval.
- Opt out of AI training for project code and assets.
- Keep specs and design decisions in the Obsidian vault: `<VAULT_NOTE_PATH>`.
- Keep large binaries and media (`*.rbxl`, `*.rbxlx`, `*.mp4`, `*.mov`) out of git.
