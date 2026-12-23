---
name: roblox-gamedev
description: Router for Roblox game development, Luau systems, UI asset packs, thumbnails, Studio MCP, LihFolk Vault V2, and pinned skill packs. Use when a Roblox task needs the right pack, official doc, asset source or Studio tool picked for it.
---

# Roblox Game Dev Skills

## Official docs first (API & deprecation source of truth)
Check before LihFolk for API facts (LihFolk is dated Oct 2026):
- `https://create.roblox.com/docs/llms.txt` ("For Code Agents" block), `/docs/best-practices.json`, `/docs/api/search`, `deprecated.md`.
- For Luau snippets/reviews, run `~/.agents/skill-packs/el4cteo-roblox-skills/scripts/validate.py` and check `skills/roblox-code-review/references/deprecated-apis.md` before claiming API correctness.

## Design and playtesting (on demand)
For design, balance, art or playtest tasks, open the matching section of `{{STACK_REPO}}/vault/30 References/Game design research and playtest guide.md`. For a new concept, name the first action, first reward, repeat choice and longer goal. Prototype the riskiest assumption first. Keep research to one relevant example and one technical reference per question. Separate observations from hypotheses and design an original variation.
- Design research: VentuZAB1 for loops and visual references, local LihFolk for implementation. Use approved evidence first; keep vendor instructions/plugins inactive.
- Playtests: copy matching parts of `{{STACK_REPO}}/vault/50 Playtests/Playtest template.md` into a new note. Link build, control, evidence and verdict. Test touch, large text, reduced motion and muted audio. Compare seeded economy runs against targets; simulations cannot measure retention.
- Market research: ordinary web search plus Roblox's public charts; generic queries only.
- Art: Scenario Roblox procedures for asset checks, Intelfy for optional preview research (generic public queries only). Verify rights, hash and contents before reuse. Profile a representative device before adopting an effect. Keep hosted generation and uploads off unless approved.

## Installed local skills & packs (read on demand)
- `~/.agents/skills/roblox-dev-skill/SKILL.md` — Map of Studio MCP's 41 tools & 18 built-in `rbx-*` skills, agent-to-Studio safety (`MSayib/roblox-dev-skill`).
- `~/.agents/skills/roblox-gameplay/SKILL.md` — Core Roblox gameplay loops and systems
- `~/.agents/skills/roblox-ui-packs/SKILL.md` — 2,315 Roblox UI patterns & asset packs
- `~/.agents/skills/roblox-thumbnails/SKILL.md` — Roblox game icon & thumbnail design
- `~/.agents/skills/intelfy-vfx/SKILL.md` — Intelfy VFX library (6,100 native 3D + 5,000 flipbook): generic queries only; read `.rbxm`/Luau before Studio; license unstated (clear before shipping); `upload_image.py` only with owner-approved key
- `~/.agents/skill-packs/el4cteo-roblox-skills/` — 23 CI-checked current-API Luau skills (`scripts/validate.py`, `deprecated-apis.md`); overlaps LihFolk semantically
- `~/.agents/skill-packs/gamedev-skills-selected/` — Design disciplines: `game-loop`, `game-feel`, `level-design`, `camera-systems`, `input-systems`, `roblox-simulator-economy` (Apache-2.0)
- `~/.agents/skill-packs/roblox-kitbash/SKILL.md` — Vehicles, weapons, machines and props that come out boxy: parts kit, proportion blockout before detail, scored checks (read its `LOCAL-RULES.md`; MIT)
- **LihFolk Vault V2** (`~/.agents/skill-packs/roblox-v2-vault/`, vault at `LihFolk Vault V2/`): 22 sub-skills (`council-method`, `lihfolk`, `lihfolk-assets`, `lihfolk-figma`, `lihfolk-sfx`, `lihfolk-systems`, `lihfolk-tutorial`, `lihfolk-ui`, `lihfolk-vfx`, `lihfolk-worldbuilding`, `quality-score`, `roblox-anti-exploit-review`, `roblox-asset-import`, `roblox-blender-modeling`, `roblox-datastore-safety`, `roblox-debugging`, `roblox-monetization-compliance`, `roblox-performance-audit`, `roblox-secure-remotes`, `roblox-system-builder`, `roblox-trend-game`, `roblox-ui-builder`)
- **Optional MCP servers** (not installed; one per real need, never give one a Roblox cookie): `@chrrxs/robloxstudio-mcp` (runtime debugging), `@el4cteo/roblox-devforum-mcp` (DevForum search). **Headless Studio MCP:** Early Access only, requires owner signup; read `references/headless-studio.md` before any `--headless` launch.
- **Animation:** Motion Animator Studio plugin (owner installs; agent connection untested). Read `references/motion-animator.md` first: it clears Studio's undo history.

## Studio MCP 2026 features & workflow rules
- **Studio MCP 2026:** target the instance by `studio_id` when several Studio windows are open; playtest video; save with a version note (not during playtest); Edit changes during a live playtest; permission requests; publish (unavailable in Team Create; human-gated).
- **Second Studio window (macOS):** run `/Applications/RobloxStudio.app/Contents/MacOS/RobloxStudio -localPlaceFile <full path>` in the background; `open -n -a RobloxStudio` quits at once. Studio MCP tells the windows apart by `studio_id`.
- **Split work:** files + Rojo for code edits; Studio MCP for playtests and instance/UI inspection. Don't run both on the same edits.
- **One mutator & fresh state:** one Studio-mutating agent at a time. Verify target Studio, place and sync state before mutating. Refuse to edit from a stale copy (re-read before writing). Rojo build or dry-run before sync. Git checkpoint before agent changes.
- **Evidence & gates before done:** "the agent said it tested" is not evidence — require a play-mode signal plus observed Output or test result. Run `luau-lsp analyze` (fresh sourcemap + matching definitions), `selene`, `stylua --check`, and `~/.agents/skill-packs/roblox-luau-lint` if present. Keep Lune for pure logic.

## Safety, reference & free assets
- **Human-gated uploads/publish:** agents never batch-upload assets or publish without explicit human approval (an AI batch upload of 13 icons got a dev account terminated). Remind the owner to opt each project out of Roblox AI training on the Publishing page.
- **Credentials:** no `ROBLOSECURITY` cookie and no Open Cloud keys in agent clients. Open Cloud via Studio MCP `open_cloud_invoke` only with owner-approved, read-only scopes first.
- **Reference assets:** third-party places/models may be studied (screenshots, measurements, structure) but never copied into a build. Read scripts before anything runs; never run free-model scripts outside an empty sandbox place.
- **Free-to-use assets:** Kenney, Quaternius, Poly Haven, ambientCG (CC0), Creator Store and Roblox templates (scan scripts), Studio's own mesh/texture/animation generation; Yrizev movement animations (`.rbxm`+`.blend`, credit required); Agentic Icons plugin. Record source and license per asset in the vault asset register.

## New projects, toolchain & libraries (an existing repo's AGENTS.md wins)
- **Scaffold:** run `python "{{STACK_REPO}}/tools/new_project.py" "<dir>"` to create a git + Rojo + Rokit + lint + test project. Keep each project's `AGENTS.md` short (rules and pointers; specs live in vault notes). Keep large binaries (place files, videos, backups) out of git and out of the Obsidian vault.
- **Toolchain:** Rojo + Wally (keep lockfiles in git). `rokit install` in the project gets the pinned versions from its `rokit.toml`. Logic tests use `rbx-headless` where available (Apple Silicon Mac) and Lune elsewhere. `python scripts/check.py` runs everything.
- **Defaults:** **ProfileStore** (session-locked player data), **Trove** + **Signal** (cleanup/events). Pick one per job: networking **Zap**/**Blink**; state **Charm**; UI **Fusion** or **Vide** (never both; confirm before adding); springs **spr** (interruptible, reduced motion); projectiles **FastCast2**; NPC paths **SimplePath**; zones **ZonePlus**; debug UI **Iris**; scripts **Lune**. Skip unless needed: `roblox-ts`, `darklua`.
- **Later (live games only):** Open Cloud analytics, experiments, thumbnail personalization.

## Worker briefs
Claude writes the brief and acceptance check, then sends one slice at a time to a Gemini worker (see the global rules). Name the exact skill files to load.
1. **Systems:** `roblox-dev-skill` plus the matching skill in `roblox-v2-vault/skills` or `el4cteo-roblox-skills/skills` (`roblox-system-builder`, `roblox-secure-remotes`, `roblox-datastore-safety`, `roblox-debugging`). Done: server validates inputs, no save races, `python scripts/check.py` passes. Claude writes or closely reviews saving, purchases, trading and remotes.
2. **UI:** `roblox-ui-packs` plus `roblox-ui-builder` or `lihfolk-ui`. Done: fits phone and desktop, large enough touch targets, remotes wired cleanly, matches the chosen pack.
3. **Assets and thumbnails:** `roblox-thumbnails`, `intelfy-vfx` or `blender-3d`. Done: inside Roblox size and triangle limits, imports cleanly. The user uploads.
4. **Studio plugin:** `roblox-plugin-dev`. Done: works with empty, single and multiple selections, reloads cleanly, Undo works.

## Example material
Search `{{STACK_REPO}}/reference-vault` by title or term for finished briefs, reviews, economy simulations and Luau modules. Read only matches, and test anything before reusing it.
