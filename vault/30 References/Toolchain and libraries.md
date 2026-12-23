# Toolchain and libraries

Versions are pinned in each project's `rokit.toml`.

| Tool | Job |
|---|---|
| Rokit | Installs the exact tool versions a project asks for |
| Rojo | Syncs code files into Studio |
| Wally | Downloads Luau packages |
| StyLua · Selene · luau-lsp | Format · lint · type checks |
| Lune | Runs logic tests outside Studio |
| rbx-headless | Closer Roblox simulation for tests. Ready-made build for Apple Silicon Macs only |
| Studio MCP | Lets an agent inspect, playtest and screenshot in Studio |

## Libraries: pick one per job, only when needed
- **Player data:** ProfileStore (stops two servers saving over each other)
- **Cleanup and events:** Trove, Signal
- **Networking:** Zap or Blink
- **State:** Charm. **UI:** Fusion or Vide, not both. **Springs:** spr
- **Projectiles:** FastCast2. **NPC paths:** SimplePath. **Zones:** ZonePlus

## Official docs
- [Creator Hub](https://create.roblox.com/docs) · [version for agents](https://create.roblox.com/docs/llms.txt) · [Studio MCP](https://create.roblox.com/docs/studio/mcp)

## Free assets
Kenney, Quaternius, Poly Haven and ambientCG are CC0. Creator Store items can contain scripts: read them first. Record everything in the [[Register]].
