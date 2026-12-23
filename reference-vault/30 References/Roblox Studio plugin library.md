# Roblox Studio plugin library

[[REF-005|Toolchain]] · [[ROBLOX_STUDIO_MCP|Studio MCP]] · [[REF-007|Playtests]]

Search this page before starting a new editor tool. The Studio Plugin Specialist owns plugin source and isolated fixtures. Keep player-facing systems in their game projects.

## Selection Report · v0.1 · 21 December 2026

[Reusable source](https://github.com/cmahmud/mstack/blob/main/skills/roblox-plugin-dev/assets/SelectionReport.server.luau) · [Development workflow](https://github.com/cmahmud/mstack/blob/main/skills/roblox-plugin-dev/SKILL.md)

Local source at `~/.agents/skills/roblox-plugin-dev/assets/SelectionReport.server.luau`. SHA-256 `9c198b8e6a0a3de495bf4132f68f66bbbb394c0cdd40ae7740a74878f4d09884`.

**Purpose** — Click Selection Report under Authoring Checks to print selected root count and directly selected BaseParts. A selected Model contributes one root and zero direct parts, regardless of descendants. Reads Selection only. No network, edits or runtime scripts.

**Evidence** — Rojo built a model with one Script. A Lune mock passed empty, part, model and mixed selections over two load/unload cycles. The click connection disconnected on unload. Studio MCP advertised inspection tools. **Live Studio PASS** · 21 December 2026 · 0.751.0.7511598. In an isolated local place, toolbar clicks produced the following counts before and after closing and reopening the place. Nine clicks gave nine Output lines, including a repeated single-part control. The unrelated RbxUI Connect plugin logged ConnectFail at startup. No Selection Report errors. Both sessions closed without saving and the temporary plugin was removed.

| Selection | Selected / direct parts | After reopen |
|---|---|---|
| Empty | 0 / 0 | 0 / 0 |
| Part | 1 / 1 | 1 / 1 |
| Model containing a Part | 1 / 0 | 1 / 0 |
| Model and Part | 2 / 1 | 2 / 1 |

Evidence from Studio CreatorOutput, 07:08:08–07:09:54 UTC. Reopen verified reload across sessions. In-place hot reload also passed in a separate session (07:14 UTC). With Studio’s Reload plugins on file changed enabled, the original → QA Live → original sequence produced one matching Output line per click, each reporting 2 selected and 1 direct part. The same place stayed open. Restored the setting to off and removed the test install. The MCP debug API required a permission unavailable to the unpublished fixture.

**RbxUI Connect 1.0.0** — Studio showed Conectado a RbxUI Studio and the loopback server confirmed SelectionQA as active. Local LaunchAgent com.cmahmud.rbxui-local serves the editor at http://localhost:5170/studio/. No game uploads or UI installs tested.

**Studio check** — In a blank place test a Part and Model together. Expect exactly one Output line with two selected and one direct part. Reload and repeat. Verify selection and scene stay unchanged. Remove only the test plugin afterward.

## Candidate tools · ideas only

| Tool | First useful action | Verification |
|---|---|---|
| World Builder | Preview a placement grid | Cancel leaves no parts, Undo reverses one placement |
| UI Designer | Flag clipped text at a chosen viewport | Compare with phone emulation |
| VFX Studio | Preview one cleared effect | Stop removes emitters and connections |
| Economy Inspector | Summarize an offline reward table | Match a hand-calculated expected value |
| Game Auditor | List missing references without editing | Detect a seeded broken reference and pass a clean control |

## Register a reusable plugin

Record name, version, source revision, owner, purpose, permissions, supported selections, expected output, mock evidence, live Studio build and evidence, limitations, rollback and approval status. Keep candidate and verified tools distinct.
