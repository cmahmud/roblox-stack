# Final v2.1.3 — Server-Side R6 Spawn Enforcement

- **Date:** 2026-12-20
- **Previous canonical (v2.1.2):** `abc4c7111bf821338cdadfe1852645dbaf7a4713b86d075ab2309e6f6a0ec8db`
- **Backup (byte-verified):** `Backups/Final v2.1.2 - verified before R6 enforcement.rbxlx` (`abc4c7111bf821338cdadfe1852645dbaf7a4713b86d075ab2309e6f6a0ec8db`)
- **New canonical (v2.1.3):** `Studio Test Build/Case Clicker - Final.rbxlx` (`e169b2d9c502fb0527f3b122d40bbd44b7fc7f1c1c78e7cde6dd9c150628155f`)
- **Build script:** `Evidence/build_v213_r6_spawn.py`
- **Diff:** `Evidence/v2.1.2-to-v2.1.3-R6 spawn.diff`
- **Extracted sources:** `Evidence/place_sources.luau` (90 scripts)
- **New test suite:** `Evidence/v213_r6_spawn_test.luau`

## Root Cause

In the published private test universe (`10791243107`), local 2-player Studio servers spawned players as `Enum.HumanoidRigType.R15` despite `StarterPlayer.GameSettingsAvatar = 0`, because published experiences use the universe's avatar setting. That caused `EquipService` (R6-only) to reject equip attempts with `EQUIP_RIG_UNSUPPORTED`.

## Fix

1. **New `ServerScriptService/Services/R6SpawnService`:**
   - Spawns clean native R6 characters via `Players:CreateHumanoidModelFromDescriptionAsync(desc, Enum.HumanoidRigType.R6)` using an empty `HumanoidDescription` (consistent with `StarterPlayer.LoadCharacterAppearance = false`).
   - Validates the created model has a `Humanoid` with `RigType == Enum.HumanoidRigType.R6` (destroys and retries otherwise).
   - Places the character above an enabled `SpawnLocation` (respecting `player.RespawnLocation` if set and enabled, else cycling enabled `SpawnLocation`s; falls back to `CFrame.new(0, 5, 0)`).
   - Applies `StarterPlayer` movement defaults (`WalkSpeed`, `UseJumpPower`, `JumpPower`, `JumpHeight`, `MaxSlopeAngle`, `BreakJointsOnDeath`).
   - Destroys the previous character model after assigning `player.Character = model`.
   - Binds `Humanoid.Died` → waits `Players.RespawnTime` (fallback `5s`) → spawns a fresh R6 character.
   - Retries creation failures with capped exponential backoff (`{1, 2, 4, 8, 15, 30}`s), logging warnings and never giving up while the player remains in-server.
   - Generation-guards all async paths and cancels cleanly in `clearPlayer(player)` on `PlayerRemoving`.
2. **`ServerScriptService/Services/Bootstrap`:**
   - Initializes `R6SpawnService` and calls `disableAutoLoads()`.
   - In `onPlayerAdded`, connects `CharacterAdded`/`CharacterRemoving` and `createReconciler(player, uid)` **before** calling `r6Spawner:spawnPlayer(player)`, so all consumers fire once per spawn.
   - In `onPlayerRemoving`, calls `r6Spawner:clearPlayer(player)`.
3. **`Players.CharacterAutoLoads` XML property:** `true` → `false`.

## Offline Gates

| Gate | Result |
|---|---|
| Backup byte-verify (`cmp` + SHA-256) | **PASS** (`abc4c7111bf821338cdadfe1852645dbaf7a4713b86d075ab2309e6f6a0ec8db`) |
| `build_v213_r6_spawn.py` lints (`RC5 v2.1` + `v2.1.3 R6 spawn`) | **PASS** |
| `luau-lsp analyze` (`R6SpawnService`, `Bootstrap`) | **PASS** (0 non-Roblox Unknown globals, 0 syntax errors) |
| `rbx-headless -p "Case Clicker - Final.rbxlx" --check` | **PASS** (90 scripts compiled in 1903 ms) |
| Existing 10 suites (`--empty --jobs 2`) | **PASS** (10/10) |
| New `v213_r6_spawn_test.luau` (`--empty --jobs 2`) | **PASS** (5/5, including R15 `EQUIP_RIG_UNSUPPORTED` failing control) |

## Studio Play Verification (Single Player, Unsaved/Unpublished)

- **Place:** `Case Clicker (Private Test)` (universe `10791243107`, place `133744165255328`).
- **In-session sync:** 90 scripts; exact UTF-8 byte length + CRC32 verified for `R6SpawnService` (`9351`, `0x21cd1789`) and `Bootstrap` (`26379`, `0x12172530`); `Players.CharacterAutoLoads = false`.
- **Spawn:** `p1lr` spawned at `(-23.7, 4, 49.2)` (`Creek Trail Spawn`) as `Enum.HumanoidRigType.R6` with `Head`, `Torso`, `Animate`, `LoadCharacterAppearance = false`, `CharacterAutoLoads = false`. Client showed `TicketTag_876031042` and `ClassicStyle` (`Sage wool`, `Enum.Material.Fabric`).
- **Equip / Unequip:** `Equip(24826625)` → `OK` (`BlueCloudEgg` mounted); `Unequip(24826625)` → `OK` (removed).
- **VIP / Custom Tag (QA hook):** `ServerStorage.CC_QA_PassOverrides = "all"` → `SetCustomTag("R6Test", "#81E4BE")` → `OK` (`CC_OverheadBadges` with `VIPBadge` and `  [R6Test]  `).
- **Reset / Respawn:** Set `Humanoid.Health = 0` → old char destroyed, new R6 char spawned in `5.21s` (`RespawnTime = 5`); `BlueCloudEgg`, `CC_OverheadBadges` (`VIPBadge` + `  [R6Test]  `), `TicketTag_876031042`, and `ClassicStyle` (`Sage wool`) all re-applied automatically.
- **Console:** 0 errors, 0 warnings (`[PlayerData] event=load_ok saveSeq=16 schemaVersion=1`).
- **Cleanup:** `ServerStorage.CC_QA_PassOverrides` cleared to `nil` (confirmed in Edit); Play stopped; Edit left unsaved and unpublished.

## Notes

- Because `p1lr` used the real `CC_Player_v1` DataStore (`saveSeq=16`), `24826625` was unequipped before stopping Play. The `SetCustomTag("R6Test", "#81E4BE")` test value was written to the session profile while testing under `CC_QA_PassOverrides="all"`.
- No `save_place` or publish was performed. Local 2-player Studio multiplayer re-verification is still recommended before publishing v2.1.3.

---

## v2.1.4 — Independent Review Fixes

- **Previous canonical (v2.1.3):** `e169b2d9c502fb0527f3b122d40bbd44b7fc7f1c1c78e7cde6dd9c150628155f`
- **Backup (byte-verified):** `Backups/Final v2.1.3 - verified before spawn fixes.rbxlx` (`e169b2d9c502fb0527f3b122d40bbd44b7fc7f1c1c78e7cde6dd9c150628155f`)
- **New canonical (v2.1.4):** `Studio Test Build/Case Clicker - Final.rbxlx` (`586866b59292311d2c3ad0f20fdfec92e9ec9eddb858e70f4026e3555c351660`)
- **Build script:** `Evidence/build_v214_spawn_fixes.py`
- **Diff:** `Evidence/v2.1.3-to-v2.1.4-spawn fixes.diff`
- **Extracted sources:** `Evidence/place_sources.luau` (90 scripts)

### Fixes Applied

1. **(P1) Adopt pre-existing R6 characters:** Added `R6SpawnService:adoptCharacter(player, char)` and called it in `Bootstrap.onPlayerAdded` when an R6 character is already present, binding `Humanoid.Died` + generation tracking with zero double spawn (and spawning immediately if the pre-existing character is dead or non-R6).
2. **(P2) Respect `SpawnLocation.Neutral` and `TeamColor`:** Updated `_getSpawnCFrame` to prefer enabled non-neutral pads matching `player.Team.TeamColor` (when `player.Neutral == false`), then enabled neutral pads, then any enabled pad, then `CFrame.new(0, 5, 0)`. `RespawnLocation` is also checked for neutral/team compatibility.
3. **(P2) Shutdown invalidation in `BindToClose`:** Added `R6SpawnService:shutdown()` (sets `_shuttingDown = true`, bumps generations, disconnects all `Died` listeners, clears `_states`) and called it **before** `playerData:flushAllAsync(...)` in `BindToClose`. Guarded `spawnPlayer`, `adoptCharacter`, `_attemptSpawn`, `_scheduleRetry`, and `_bindDied` timers/callbacks.

### v2.1.4 Gates

| Gate | Result |
|---|---|
| Backup byte-verify (`cmp` + SHA-256) | **PASS** (`e169b2d9c502fb0527f3b122d40bbd44b7fc7f1c1c78e7cde6dd9c150628155f`) |
| `build_v214_spawn_fixes.py` lints | **PASS** |
| `luau-lsp analyze` (`R6SpawnService`, `Bootstrap`) | **PASS** (0 non-Roblox Unknown globals, 0 syntax errors) |
| `rbx-headless -p "Case Clicker - Final.rbxlx" --check` | **PASS** (90 scripts compiled in 1735 ms) |
| All 11 suites (`--empty --jobs 2`) | **PASS** (11/11; `v213_r6_spawn_test.luau` extended to 8/8 including adopt, team/neutral, shutdown, and R15 failing control) |

### v2.1.4 Studio Quick Verify (Single Player, Unsaved/Unpublished)

- **Sync (len + CRC32):** `R6SpawnService` (`12138`, `0x84f00339`), `Bootstrap` (`26452`, `0xdfec1fbb`), `Players.CharacterAutoLoads = false`.
- **Play:** Initial spawn `Enum.HumanoidRigType.R6` at `(-23.7, 4, 49.2)`; reset (`Health = 0`) → old char destroyed, respawned as new `Enum.HumanoidRigType.R6` in `5.18s`.
- **Console:** 0 errors, 0 warnings (`[PlayerData] event=load_ok saveSeq=17 schemaVersion=1`).
- **State:** Play stopped; Edit left unsaved and unpublished.
