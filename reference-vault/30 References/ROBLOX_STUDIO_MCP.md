# Roblox Studio MCP Integration

**Infrastructure & tooling record · Research only · 13 December 2026**

Configured the official built-in Roblox Studio MCP server for the `ROBLOX` project under T3 Code, preserving existing MCP configurations and restricting availability to this project only. **No Roblox place was modified, no assets were imported, no Open Cloud permissions were enabled, and no gameplay development has begun.**

- **Official documentation:** [Roblox Studio MCP](https://create.roblox.com/docs/studio/mcp)
- **Executable:** `/Applications/RobloxStudio.app/Contents/MacOS/StudioMCP` (`StudioMCP 1.0.0 (bdf1489)`)
- **Roblox Studio process observed:** `0.750.0.7502041` (arm64 macOS)

---

## 1. T3 Code Configuration & Project Scoping

Configured via `t3_mcp_server_update` (without editing `settings.json`):

| Setting | Value |
|---|---|
| **Project** | `ROBLOX` (`projectId`: `2b9a4bc4-36dc-4c78-8120-b10f6656639a`, `workspaceRoot`: `~/ROBLOX`) |
| **Server name** | `roblox-studio` |
| **Enabled** | `true` |
| **Command** | `/Applications/RobloxStudio.app/Contents/MacOS/StudioMCP` |
| **Args / Env** | `[]` / `{}` |
| **Environment-level servers** | `{}` (verified via `t3_mcp_servers_read()` — not exposed to other projects) |

### Multi-model routing compatibility

- T3 Code injects project-scoped MCP servers for agents running in this project across routed providers without altering `~/.config/t3-pstack/quota/quota_policy.py` or Mistral pacing scripts.
- Existing environment-level and project-level MCP configurations were checked via `t3_mcp_servers_read` prior to registration (`{}`), so nothing was overwritten.

---

## 2. Read-Only Connectivity & Tool Validation

Tested directly over `stdio` JSON-RPC against the active Roblox Studio session (`studio_id`: `829b0875-3d26-48c6-aa77-cff83684be6b`, `Place1`, `mode`: `Edit`, `persistedToCloud`: `false`):

| Check | Result | Details |
|---|---|---|
| `initialize` & `tools/list` | **PASS** | `protocolVersion: 2024-11-05`, `serverInfo: RobloxStudio 1.0.0`; **36 tools** (`14` `readOnlyHint: true`, `22` write/other) |
| `list_roblox_studios` | **PASS** | Returned `829b0875-3d26-48c6-aa77-cff83684be6b` (`mode: Edit`, `persistedToCloud: false`) |
| `get_studio_state` | **PASS** | Confirmed `Current Studio Mode: Edit`, `Available DataModels: Edit` |
| `search_game_tree` (`datamodel_type: "Edit"`, `maxDepth: 1`) | **PASS** | Returned `Place1` DataModel hierarchy (`Workspace`, `RunService`, `GuiService`, `CollectionService`, etc.) |

*Operational note:* `StudioMCP` bridges to Studio over a local WebSocket; allowing ~1–1.5s after `notifications/initialized` (or calling `list_roblox_studios` first) ensures the WebSocket handshake settles before issuing `search_game_tree`.

## 2b. Native T3 Code Session & Multi-Provider Verification

- **Why Studio shows `"No clients connected"` in an existing thread:** T3 Code injects project-scoped MCP servers when an agent session **starts** (`docs/user/tools.md`). Because this parent thread started before `t3_mcp_server_update` added `roblox-studio`, `StudioMCP` is not running for this session (`pgrep -fl StudioMCP` returned none between turns). **Starting a new T3 Code thread/session in `ROBLOX` is required** for the main coordinator session to load `roblox-studio` and keep `StudioMCP` connected.
- **Codex (`codex/gpt-6-luna`, fresh delegated session):** **PASS** — natively discovered 47 `mcp__roblox_studio__*` tools and invoked `list_roblox_studios` and `get_studio_state` (`829b0875-3d26-48c6-aa77-cff83684be6b`, `Place1`, `Edit`).
- **Antigravity (`antigravity/gemini-4-neon`, fresh delegated session):** **PASS** — natively discovered `roblox-studio` in `<mcp_servers>` (47 lazy tools via `call_mcp_tool`) and invoked `list_roblox_studios` and `get_studio_state` (`829b0875-3d26-48c6-aa77-cff83684be6b`, `Place1`, `Edit`).
- **Claude (`claudeAgent`):** Not invoked live because `quota_policy.py` reports `claude: blocked`; T3 Code's `docs/user/tools.md` confirms project-scoped `command` MCP servers are injected for Claude, Codex, and Antigravity at session start (whereas Pi / Muse Code are not supported).

---

## 3. Read-Only vs. Write Tool Inventory

- **14 Read-only tools (`readOnlyHint: true`):** `search_game_tree`, `script_search`, `skill`, `get_console_output`, `http_get`, `script_read`, `screen_capture`, `get_studio_state`, `script_grep`, `wait_job_finished`, `list_skills`, `inspect_instance`, `search_asset`, `list_roblox_studios`.
- **22 Write/action tools (keep unused during research phase):** `upload_image`, `open_cloud_invoke`, `subagent`, `multi_edit`, `execute_luau`, `user_mouse_input`, `auto_setup_avatar`, `store_image`, `character_navigation`, `user_keyboard_input`, `generate_scene`, `start_stop_play`, `generate_procedural_model`, `generate_animation`, `segment_mesh`, `create_skill`, `generate_avatar`, `generate_mesh`, `generate_material`, `generate_texture`, `edit_skill`, `insert_asset`.
