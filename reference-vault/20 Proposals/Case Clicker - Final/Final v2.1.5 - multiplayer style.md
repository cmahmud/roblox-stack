# Final v2.1.5 — Multiplayer ClassicStyle, Replicated Inventory Value & Default R6 BodyColors

- **Date:** 2026-12-20
- **Previous canonical (v2.1.4):** `586866b59292311d2c3ad0f20fdfec92e9ec9eddb858e70f4026e3555c351660`
- **Backup (byte-verified):** `Backups/Final v2.1.4 - verified before multiplayer style.rbxlx` (`586866b59292311d2c3ad0f20fdfec92e9ec9eddb858e70f4026e3555c351660`)
- **New canonical (v2.1.5):** `Studio Test Build/Case Clicker - Final.rbxlx` (`2901528ad81b8484b0962c1e16252896b9371fd0d0e51377e1231faf9dc5e864`)
- **Build script:** `Evidence/build_v215_mp_style.py`
- **Diff:** `Evidence/v2.1.4-to-v2.1.5-multiplayer style.diff`
- **Extracted sources:** `Evidence/place_sources.luau` (90 scripts)
- **New test suite:** `Evidence/v215_mp_style_test.luau`

## Root Cause

1. In `TicketDeckV4`, `ClassicStyle` and the overhead `VALUE` label read only the local player's `sf:GetAttribute("InventoryRAP")` (`local amount = mine and sf:GetAttribute("InventoryRAP") or 0`). Other players were always painted as tier 0 with no/hidden value.
2. `R6SpawnService` spawned from an empty `HumanoidDescription`, leaving all 6 server-side `BodyColors` (and server `BasePart.Color`) at pure black `#000000`.

## Changes

1. **`ServerScriptService/Services/InventoryService`:**
   - Added `VALUE_ATTR = "CC_InventoryValue"`, `VALUE_PUBLISH_INTERVAL = 0.5`, `normalizeValue(v)`, and `newValuePublisher(deps)`.
   - Computes authoritative integer value via `InventoryService:totals(profile)` (exact match with client `InventoryModel:totals()`: sum of `row.value * row.quantity` across unlocked + locked stacks).
   - Throttles/coalesces updates to `<= ~2/s` per player (`0.5s` min interval), skips redundant unchanged writes, never trusts client values, and cancels pending timers in `clearPlayer(userId)`.
2. **`ServerScriptService/Services/Bootstrap`:**
   - Wired `InventoryService.onMutate` to `invValuePublisher:schedule(plr, profile)` (covers open, sell, rebirth, and any other inventory mutation).
   - Calls `invValuePublisher:publishNow(player, profile)` immediately on profile load and `invValuePublisher:clearPlayer(uid)` on `PlayerRemoving`.
3. **`ServerScriptService/Services/R6SpawnService`:**
   - Sets all 6 `HumanoidDescription` body colors (`HeadColor`, `TorsoColor`, `LeftArmColor`, `RightArmColor`, `LeftLegColor`, `RightLegColor`) to `Color3.fromRGB(232, 229, 219)` (`#E8E5DB`), matching `ClassicStyle` tier-0 (`"Classic"`), so no client or server view ever sees pure black `#000000` or flashes unrelated colors before client painting.
4. **`StarterPlayerScripts/TicketDeckV4`:**
   - Reads replicated `who:GetAttribute("CC_InventoryValue")` for **every** player (local player falls back to `sf:GetAttribute("InventoryRAP")` before replication).
   - Paints `ClassicStyle` and updates `rapLabel.Text` (`VALUE`) for **every** player; subscribes to `who:GetAttributeChangedSignal("CC_InventoryValue")` for every player.
   - `rap.Visible` (initial and in Settings `overheadRap` toggle) applies to all players instead of `who == lp` only.
   - Keeps existing tiers/bands, materials, `ClassicLookTier` (local only), and local appearance unchanged.

## Offline Gates

| Gate | Result |
|---|---|
| Backup byte-verify (`cmp` + SHA-256) | **PASS** (`586866b59292311d2c3ad0f20fdfec92e9ec9eddb858e70f4026e3555c351660`) |
| `build_v215_mp_style.py` lints (`RC5 v2.1` + `v2.1.5`) | **PASS** |
| `luau-lsp analyze` (`InventoryService`, `Bootstrap`, `R6SpawnService`, `TicketDeckV4`) | **PASS** (0 syntax errors, 0 non-Roblox `UnknownGlobal`) |
| `rbx-headless -p "Case Clicker - Final.rbxlx" --check` | **PASS** (90 scripts compiled in 1610 ms) |
| Existing 11 suites (`--empty --jobs 2`) | **PASS** (11/11) |
| New `v215_mp_style_test.luau` (`--empty --jobs 2`) | **PASS** (7/7: formula match, load/open/sell/rebirth updates, throttle/coalesce <= 2/s, `clearPlayer`, spoofed-attr failing control, R6 default BodyColors) |

## Studio Verify (Single Player, Unsaved/Unpublished)

- **Place:** `Case Clicker (Private Test)` (`133744165255328`).
- **In-session sync (UTF-8 len + CRC32):**
  - `InventoryService`: `10935` / `0x952cba5d` (**OK**)
  - `Bootstrap`: `27085` / `0x27bbe463` (**OK**)
  - `R6SpawnService`: `12591` / `0xc60a58ee` (**OK**)
  - `TicketDeckV4`: `1274644` / `0x2f20826d` (**OK**)
- **Server Play:** `p1lr` (`876031042`), `CC_InventoryValue = 6418`, `RigType = Enum.HumanoidRigType.R6`, all 6 `BodyColors` = `#E8E5DB`, `ServerHead.Color = #E8E5DB`, `ServerTorso.Color = #E8E5DB`.
- **Client Play:** `CC_InventoryValue = 6418`, `InventoryRAP = 6418`, `ClassicLookTier = Sage wool`, `TagRAP.Text = 6,418 VALUE`, `TagRAP.Visible = true`, `ClientHead.Color = #6A9361`, `ClientHead.Material = Enum.Material.Fabric`.
- **Console:** 0 errors, 0 warnings (`[PlayerData] event=load_ok saveSeq=19 schemaVersion=1`).
- **State:** Play stopped; Edit left unsaved and unpublished. A 2-player visual check will be run later with the owner starting the test.

---

## v2.1.6 — Independent Review Fixes

- **Previous canonical (v2.1.5):** `2901528ad81b8484b0962c1e16252896b9371fd0d0e51377e1231faf9dc5e864`
- **Backup (byte-verified):** `Backups/Final v2.1.5 - verified before style fixes.rbxlx` (`2901528ad81b8484b0962c1e16252896b9371fd0d0e51377e1231faf9dc5e864`)
- **New canonical (v2.1.6):** `Studio Test Build/Case Clicker - Final.rbxlx` (`72479c2b7e5fc7a09d6cd984b448b9774eb61f6b40723f31487889dbd8413b59`)
- **Build script:** `Evidence/build_v216_style_fixes.py`
- **Diff:** `Evidence/v2.1.5-to-v2.1.6-style fixes.diff`
- **Extracted sources:** `Evidence/place_sources.luau` (90 scripts)

### Fixes Applied

1. **(P2, `TicketDeckV4`):** Replaced the 12 s `WaitForChild("Head", 12)` / `WaitForChild("Humanoid", 12)` timeout with an event-driven `charWatchers` (`ChildAdded` / `ChildRemoved`) binder that mounts `TicketTag_` and `ClassicStyle` whenever both `Head` and `Humanoid` are present, rebinds if either is replaced, and disconnects all listeners cleanly on `CharacterRemoving` / `PlayerRemoving`.
2. **(P2, `Bootstrap` + `InventoryService`):** Rechecked `isActive()`, `playerData:isJoinActive(uid, joinGen)`, and `player.Parent == Players` immediately after `passPerks:refilterSavedTag(profile, uid)` yields and before calling `invValuePublisher:publishNow(player, profile)`. Also guarded `InventoryService.newValuePublisher`'s `ensureState()` with `isPresent(player)` so neither `publishNow` nor `schedule` can create state for a departed player.

### v2.1.6 Gates

| Gate | Result |
|---|---|
| Backup byte-verify (`cmp` + SHA-256) | **PASS** (`2901528ad81b8484b0962c1e16252896b9371fd0d0e51377e1231faf9dc5e864`) |
| `build_v216_style_fixes.py` lints | **PASS** |
| `luau-lsp analyze` (`InventoryService`, `Bootstrap`, `TicketDeckV4`) | **PASS** (0 syntax errors, 0 non-Roblox `UnknownGlobal`) |
| `rbx-headless -p "Case Clicker - Final.rbxlx" --check` | **PASS** (90 scripts compiled in 1633 ms) |
| All 12 suites (`--empty --jobs 2`) | **PASS** (12/12; `v215_mp_style_test.luau` extended to 9/9 with late `Head`, replaced `Head`, leave-during-yield, and failing control) |

### v2.1.6 Studio Quick Check (Single Player, Unsaved/Unpublished)

- **Sync (UTF-8 len + CRC32):** `InventoryService` (`11024`, `0x8c6f8f3d`), `Bootstrap` (`27282`, `0x9d099810`), `TicketDeckV4` (`1275491`, `0xdc490b6a`) — all **OK**.
- **Server Play:** `CC_InventoryValue = 6418`, `RigType = R6`, `BodyColors.Head/Torso = #E8E5DB`.
- **Client Play:** `CC_InventoryValue = 6418`, `InventoryRAP = 6418`, `ClassicLookTier = Sage wool`, `TagRAP.Text = 6,418 VALUE`, `TagRAP.Visible = true`, `ClientHead = #6A9361 Fabric`.
- **Console:** 0 errors, 0 warnings (`[PlayerData] event=load_ok saveSeq=20 schemaVersion=1`).
- **State:** Play stopped; Edit left unsaved and unpublished.
