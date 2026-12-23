---
name: gamedev
description: Game-development mode. Use when building, prototyping, balancing or shipping a game (Roblox first; also 3D assets). Picks the right skill, splits work between Claude and Gemini, and sets the done-checks. Not for ordinary app work.
---

# Game-dev mode

## 1. Load only what the task needs
| Need | Load |
|---|---|
| Roblox code, systems, toolchain, libraries, Studio | `~/.agents/skills/roblox-gamedev/SKILL.md` |
| Current Roblox and Luau facts, Studio MCP tools | `~/.agents/skills/roblox-dev-skill/SKILL.md` |
| Studio plugins and editor tools | `~/.agents/skills/roblox-plugin-dev/SKILL.md` |
| Balancing, progression, pacing | `~/.agents/skills/roblox-gameplay/SKILL.md` |
| Shops, HUDs, inventories, UI packs | `~/.agents/skills/roblox-ui-packs/SKILL.md` |
| Icons, thumbnails | `~/.agents/skills/roblox-thumbnails/SKILL.md` |
| Ready-made VFX | `~/.agents/skills/intelfy-vfx/SKILL.md` (license not stated: clear each effect before shipping) |
| Game loop, game feel, level design, camera, input, simulator economy | the matching folder in `~/.agents/skill-packs/gamedev-skills-selected/` |
| 3D models, materials, rigs | `~/.agents/skills/blender-3d/SKILL.md` |
| Notes, decisions, playtests | `~/.agents/skills/obsidian-vault/SKILL.md` |
| Stress-test an idea | `grilling` |

New project: `python "{{STACK_REPO}}/tools/new_project.py" "<dir>"`.

## 2. Workflow
1. **Brief (Claude, plan mode):** core loop, session length, phone and desktop, and how we know it works. Name the first action, first reward, reason to repeat and longer goal. For an existing game read its `AGENTS.md` and linked notes first.
2. **Prototype the riskiest part first.** One playable loop before content.
3. **Build in slices.** Claude writes a brief per slice; a Gemini worker builds it; Claude reads the diff and runs the checks. One slice at a time.
4. **Test in the right place.** Pure logic: `python scripts/check.py`. Rendering, input, replication and saving: real Roblox Studio.
5. **Look at it.** For visible work put `Make visuals look better.` in the brief, then compare a Studio screenshot with the reference and fix the worst problems. Two rounds at most.
6. **Write it down.** Decisions and playtest results go in the vault.

## 3. Rules
- Server validates and rate-limits every remote. Player data uses session locking (ProfileStore).
- Use references for quality and genre. Don't copy another game's name, characters, art, music or maps.
- Free assets need a source and license in `40 Assets/Register.md`, and their scripts read before use.
- Publishing, uploads, monetization and Open Cloud need the user's OK each time.
