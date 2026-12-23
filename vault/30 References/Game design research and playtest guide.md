# Game design research and playtest guide

[[Toolchain and libraries]] · [[Playtest template]] · [[Register|Asset register]]

## Pick one question before opening a library

| Question | First lookup | What to bring back |
|---|---|---|
| Why would a player repeat the loop? | [VentuZAB1, 02 Game Design](https://github.com/VentuZAB1/Roblox-Obsidian-Vault/tree/4ee57758b037e88ac4f53b5fc3616ff823ac7a6c/02%20Game%20Design) then one public example in 01 Games | One player choice, the feedback delay and a competing explanation. Popularity alone cannot explain retention. |
| Is the reward readable on a phone? | Installed LihFolk V2 sections 05 and 42, then VentuZAB1 section 04 | Record the first tap, a misread and the smallest viewport tested. Check with audio and motion off. |
| Is progression too fast? | LihFolk 48 and your economy targets | Compare time to first meaningful choice and next affordable upgrade across fixed seeds. Report the median and slow tail separately. |
| Can the world guide players without arrows? | LihFolk 33 and Scenario environment | Block out a route with original shapes. Record the first wrong turn before adding detail. |
| Is a reward effect worth its cost? | Intelfy preview, Scenario VFX/audio and performance, [MicroProfiler](https://create.roblox.com/docs/performance-optimization/microprofiler) | Compare no effect, one short burst and a reduced-motion state at identical camera and quality. Measure frame time and recognition on a real low-end device. |
| Will a mesh survive import? | Scenario assets and Blender | Verify scale, pivot, normals, collision and material count on one original prop in Studio before batching. |

## What to keep separate

- [LihFolk V2](https://github.com/lihfolk-cy/v2-vault) stays the local technical reference. [VentuZAB1](https://github.com/VentuZAB1/Roblox-Obsidian-Vault/tree/4ee57758b037e88ac4f53b5fc3616ff823ac7a6c) includes its own LihFolk section. Read focused design notes on demand. Avoid duplicating that collection, vendor plugins and media.
- [Intelfy VFX](https://github.com/Intelfy-Co/virality-skills/blob/d764dc56ad8bc406d8c5c975b74f4192ca5a74f4/skills/intelfy-vfx/SKILL.md) supports native effects and flipbooks. Its documented public lookup budget is 10 requests/minute/IP including files. Preview at authoring time only. Check each asset’s rights and contents separately. 
- [Scenario Roblox guides](https://github.com/scenario-labs/skills/blob/208936255772598e9e64f83a5f6873ea882c474f/skills/game-engines/roblox/README.md) provide focused review criteria. Read the relevant rubric without activating scripts, accounts or hosted generation. No private footage, project files or prompts sent to vendors.
- [Obsidian Bases](https://help.obsidian.md/bases) can group later tests by system and verdict. Start with linked Markdown records so the existing backup covers them. Avoid a new plugin or bulk migration.

## Run a design experiment

Copy [[Playtest template]] into **50 Playtests**. Connect the concept, prototype, result and decision with links. This borrows the navigation idea from [GameDevHub](https://github.com/bottomupgames/GameDevHub) without installing a second vault.

1. Start with a dated observation in [Core Gameplay Loops](https://github.com/VentuZAB1/Roblox-Obsidian-Vault/blob/4ee57758b037e88ac4f53b5fc3616ff823ac7a6c/02%20Game%20Design/Core%20Gameplay%20Loops.md). Record what the player did separately from your explanation. Pick a distinct variation and a way to disprove your explanation.
2. Define the first action, reward, reason to repeat and longer goal. [Prototype](https://create.roblox.com/docs/production/game-design/prototyping) only the uncertain part. For a collection prototype, ask a new player to open a free case, identify the reward, find it and decide what to do next. Give no hints. If retrieval fails, compare a direct inventory shortcut against the unchanged flow with fresh testers. Hold odds, rewards and effects fixed.
3. For [onboarding](https://create.roblox.com/docs/production/game-design/onboarding), record each step reached, elapsed time, first wrong tap and exits. Keep first visits separate from repeat attempts. Check touch, muted audio, grayscale, reduced motion, contrast and large text against [Roblox accessibility guidance](https://create.roblox.com/docs/production/publishing/accessibility). Report counts and unresolved questions for small groups.
4. Use [funnel events](https://create.roblox.com/docs/production/analytics/funnel-events) only in an authorized live experience. Studio and offline simulations cannot establish [D1/D7 retention](https://create.roblox.com/docs/production/analytics/retention). No telemetry was enabled.

## Test the economy separately

Sum probability × reward across outcomes, subtract the cost, and compare with the intended progression curve. Check probability totals, expected inflows, repeatable sinks and net balances. Compare matched seeds across controls, including unlucky runs, collectors and high-frequency players. Record median and slow-tail time to afford the next choice, plus the fraction that never reach it. Test event multipliers and stockpiling. Preserve intentional early surpluses. See [Balance virtual economies](https://create.roblox.com/docs/production/game-design/balance-virtual-economies).

## Art and performance checks

- Before export record triangles, UVs, bounds, material count, texture sizes, pivot and orientation. After import measure the actual size in studs and verify orientation, collisions and appearance in Studio. Check current validation rules for the intended asset class. [Blender workflow](https://create.roblox.com/docs/art/blender) · [Scenario procedures](https://github.com/scenario-labs/skills/blob/208936255772598e9e64f83a5f6873ea882c474f/skills/game-engines/roblox/scenario-roblox-assets/references/procedures.md)
- Preview a candidate effect outside the place, verify the hash against its source and follow the [[Register|asset register]]. Keep gameplay decisions on the server. On the client, verify effect placement, timing, cancellation, cleanup and visibility of the next action. Compare native and flipbook cost on the target device.
- Set frame-time, memory and initial-load targets for the project before testing. Repeat the heaviest scene after 10–15 minutes of active play on a lower-end phone. Record the device and graphics setting. [Hardware testing](https://create.roblox.com/docs/performance-optimization/test-on-hardware)

## Find previous experiments

The optional native Bases view below lists copied review notes. Ordinary Markdown links work without Bases. 

```base
filters:
  and:
    - 'file.inFolder("50 Playtests")'
    - 'file.hasTag("roblox-playtest")'
views:
  - type: table
    name: Playtests
    order:
      - file.name
      - system
      - verdict
      - file.mtime
```
