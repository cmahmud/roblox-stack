# Final v2.0 — RC6 server-authoritative Equip

- **Date:** 2026-12-19
- **Canonical build:** `Studio Test Build/Case Clicker - Final.rbxlx`
- **SHA-256 (v2.0 RC6):** `00a2cd93d3742525aba3413050dcd7bbca3afe0baeeb2c02b5fc6c783d2ae6cc`
- **Backups:**
  - v1.9.4 (`ec8ab43c00d86e5709d9b37a77f2e48eb28f80eb9702d313319502013a939a7f`) → `Backups/Final v1.9.4 - verified before studio polish.rbxlx`
  - v1.9.5 (`707f64417dd3951005f84b893d28985decf75d3e02e20c4e0c088f4dc4aec7ec`) → `Backups/Final v1.9.5 - verified before RC6 server equip.rbxlx`
- **Diffs:**
  - `Evidence/v1.9.4-to-v1.9.5-studio polish.diff` (133 lines)
  - `Evidence/v1.9.5-to-v2.0-rc6-server-equip.diff` (1,461 lines)
- **Builders & tests:**
  - `Evidence/build_v195_studio_polish.py`
  - `Evidence/build_rc6_v20.py`
  - `Evidence/rc6_server_equip_test.luau`

## Promotion 1 — v1.9.5 Studio polish (from `Release/Studio Test v1.9.4.md`)

1. **Inventory `TileActions` label clipping (87×87 portrait tile):** renamed `"No wear"` → `"Can't wear"` and added 2 px side inset + `TextScaled` + `UITextSizeConstraint` (`MinTextSize = 8`, `MaxTextSize = fs`) in `key()` non-picture captions.
2. **Retry toast duplicate text:** changed `"Reconnecting… Retry"` → `"Reconnecting…"` (button remains `"Retry"`).
3. **Phone landscape Cases scrolling:** set `VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar`, 6 px higher-contrast scrollbar (`#4F6372`), `rw = w - 8` clearance, and landscape `y0 = 52` (`h < 320`) / `60` (`h >= 320`). All 7 cases remain reachable via scrolling (`CanvasSize = 7 * step`).
4. **Skip animation PASS spacing next to close `X`:** shifted `rightEdge` from `w - 51` to `w - 58` (3 px → 10 px gap).
5. **Rebirth Case-Bux reset (owner decision):** `RebirthService` resets `profile.wallet.balance` to `Protocol.STARTING_CASE_BUX` (`10,000`, passed from `Bootstrap`) instead of `0`; fractional Tix carry unchanged. Client Rebirth confirmation copy updated to `"Case-Bux (to 10,000) & unlocked items"`. Headless suites updated with explicit failing control against the old `0` reset.

## Promotion 2 — v2.0 RC6 server-authoritative Equip

### Architecture

- Replaced the client-local `CCLocalEarnedSwordpack` torso attach in `TicketDeckV4` with server-authoritative `EquipService` (`ServerScriptService/Services/EquipService`).
- Events-only protocol (`Equip` / `Unequip` intents, acks + `invRow`/`unequippedRow`/`equipped` deltas on `StateDelta`).
- Applies accessories via `Humanoid:GetAppliedDescription()` (cloned) → comma-list update for the item's `AssetTypeId` field → `Humanoid:ApplyDescription(desc)` on **R6** characters only. No Roblox account grants, no `InsertService` of arbitrary models, no Gear/Tools ever.
- Rate limit: `Protocol.RateLimits.Equip = { burst = 4, refillPerSec = 2 }`.
- Max equipped cap: **`EquipAllowlist.MAX_EQUIPPED = 8`** (max 1 equipped case item per supported rigid accessory slot type). Non-managed base avatar accessories in the same comma list are preserved.
- Atomic semantics:
  - `ApplyDescription` failure returns `EQUIP_APPLY_FAILED` (`"Couldn't apply this accessory right now."`) with zero state/version change.
  - Selling the last copy of an equipped stack detaches it atomically (`unequippedAssetId` + `detachFromCharacter`).
  - Rebirth reset detaches unlocked equipped items (`unequippedAssetIds` + `detachFromCharacter`) while keeping locked equipped items.
  - Respawn (`CharacterAdded`) and rejoin (post-load) call `EquipService:reapplyProfile`, sanitizing any disallowed/unowned IDs.
- Client UI:
  - Inventory `TileActions` and Reward window (for eligible **unsold** rewards only) share the same server `Equip`/`Unequip` path using server-supplied `invRow.equippable`.
  - Ineligible items display `"Can't wear"`.
  - Inventory footer label updated from `"Local wear"` → `"Server wear"`.

### Generated Server-Only Allowlist (`ServerScriptService/Config/EquipAllowlist`)

Generated deterministically from `RewardPools/Data01..08` cross-checked against `L7CatalogueData01..09`, the 63 `partnerImageHold` IDs from `CCLiveCatalogueL9`, and pending ID `335133696`. Zero `AssetTypeId` mismatches.

| AssetTypeId | `HumanoidDescription` Field | Slot | Code-Eligible Count | Studio-Verified |
|---:|---|---|---:|---:|
| 8 | `HatAccessory` | Hat | 1,518 | 0 |
| 41 | `HairAccessory` | Hair | 45 | 0 |
| 42 | `FaceAccessory` | Face | 151 | 0 |
| 43 | `NeckAccessory` | Neck | 90 | 0 |
| 44 | `ShouldersAccessory` | Shoulder | 48 | 0 |
| 45 | `FrontAccessory` | Front | 20 | 0 |
| 46 | `BackAccessory` | Back | 65 | 0 |
| 47 | `WaistAccessory` | Waist | 12 | 0 |
| **Total** | | | **1,949** | **0** |

Exclusions enforced in `EquipAllowlist`:
- **Gear (`19`):** 320 in `L7CatalogueData` (0 in reward pools; never loads).
- **Classic face (`18`):** 2 in `L7CatalogueData`.
- **Layered clothing (`67`, `68`, `72`):** 6 in `L7CatalogueData` (Jacket 3, Sweater 1, Dress/skirt 2).
- **Partner holds:** 63 IDs explicitly excluded (`0` in reward pools).
- **Pending:** `335133696` explicitly excluded (`0` in reward pools).
- **Legacy baseline target:** Swordpack `19398258` (`BackAccessory`, type 46) is flagged `legacyTarget = true` and remains `verification = "code-eligible"` until verified on the RC6 server path in official Studio.

## Headless Verification (offline)

- `rbx-headless --project "Studio Test Build/Case Clicker - Final.rbxlx" --check`: **PASS** (87/87 scripts compiled).
- All 9 Evidence suites (`--empty --jobs 2`): **9/9 PASS** in 241 ms, including `rc6_server_equip_test.luau` (allowlist & exclusions, comma-list preservation, same-slot swap, cap enforcement, `ApplyDescription` failure rollback, sell-last-copy detach, rebirth detach/retain, respawn reapply, rejoin sanitization, R15 rejection, rate limit, `CCLocalEarnedSwordpack` removal).
- `luau-lsp analyze` across all 10 modified scripts: **0 new non-Roblox `Unknown global`s** (only standard Roblox global `Enum` in `EquipService`).
- Static lints: 0 RunService child lookups, 0 invalid `label()` font keys, 0 `CCLocalEarnedSwordpack` occurrences.

## Studio Test Steps (live official Studio, R6)

> Visual fit is **not** claimed verified yet. Run these in official Roblox Studio Play Solo (desktop + iPhone 17 Pro portrait & landscape) before flipping any item into `STUDIO_VERIFIED`:

1. **R6 fit — representative slot types (1+ each):**
   - **Hat (8):** equip a hat from Inventory and from the Reward window; verify position on head and base hat preserved in comma list.
   - **Hair (41):** equip hair; verify no clipping with head/face.
   - **Face accessory (42):** equip glasses/mask; verify alignment with face decals.
   - **Neck (43):** equip a collar/scarf; verify torso/head seam.
   - **Shoulder (44):** equip shoulder accessory (`ShouldersAccessory` field); verify attachment point.
   - **Front (45):** equip front accessory; verify no Z-fighting with torso.
   - **Back (46):** equip **Swordpack (`19398258`)** first as the legacy baseline; verify orientation/offset and Unequip.
   - **Waist (47):** equip waist accessory; verify hip height on R6.
2. **Oversized / legacy items:** spot-check 2–3 tall/wide Classic hats and check camera/HUD visibility.
3. **Slot swap & cap:** equip a second Hat; confirm first Hat flips to `Equip` in Inventory and detaches from character.
4. **Unavailable / error path:** simulate or test an unavailable asset ID (or temporarily inject a bad ID); confirm clear error toast `"Couldn't apply this accessory right now."` and zero state change.
5. **Sell last copy & Rebirth:** sell the last copy of an equipped item → detaches immediately; rebirth with 1 unlocked equipped item and 1 locked equipped item (e.g. Swordpack) → unlocked detaches, locked stays equipped.
6. **Respawn & rejoin:** reset character (`CharacterAdded`) → equipped set re-applies cleanly; rejoin (when saving is enabled) → equipped set re-applies cleanly from persisted profile.
7. **Mobile buttons & v1.9.5 polish:**
   - Portrait Inventory 87×87 tile: confirm `"Can't wear"` does not clip.
   - Portrait Cases: confirm `"Skip animation PASS"` has clear gap from `X`.
   - Landscape Cases: scroll from `COMMON` to `DIVINE` and confirm all 7 cases are reachable.
   - Reward window: confirm `EQUIP` / `UNEQUIP` sits cleanly beside `KEEP` for eligible unsold rewards and hides on sold rewards.
   - Watchdog Retry toast: confirm `"Reconnecting…"` + `"Retry"` button with no duplicate word.

## v2.0.1 — Non-yielding Equip Transactions & AppearanceReconciler

- **SHA-256 (v2.0.1):** `cf451e3dab8219cc30332077d9c0d041c6cea7c3742b595ca76cd84a4b20ecb3`
- **Backup (v2.0):** `Backups/Final v2.0 - verified before equip reconcile.rbxlx` (`00a2cd93d3742525aba3413050dcd7bbca3afe0baeeb2c02b5fc6c783d2ae6cc`)
- **Diff:** `Evidence/v2.0-to-v2.0.1-equip reconcile.diff` (972 lines)
- **Builder:** `Evidence/build_rc6_v201.py`

### Changes (fixes P1 + P2 review findings)

1. **Pure synchronous `Equip`/`Unequip` inside per-player single-flight (`EquipService`, `NetRouter`):**
   - Removed all `ApplyDescription` calls from `EquipService:equip` and `EquipService:unequip`; both are pure synchronous profile mutations (ownership, allowlist, live-rig R6 check when spawned, 1-per-slot swap, `MAX_EQUIPPED` cap).
   - Wrapped `Equip` and `Unequip` in `NetRouter`'s `withSingleFlight` (same path as `Sell`/`RebirthCommit`), preventing concurrent same-slot/cap bypass and stale ownership commits.
   - Added `NetRouter:runServerMutation(userId, fn)` and `EquipService:unequipByAssetId(profile, assetId)` for server-initiated mutations under the same `profile.inFlight` lock.
   - Added `EquipService:sanitizeProfile(profile)` (synchronous, no yield).
2. **Derived-state `AppearanceReconciler` (`EquipService.AppearanceReconciler`, `Bootstrap`):**
   - Per-player reconciler applies `profile.equipped` to the **current** character after any equip-mutating commit (`Equip`, `Unequip`, last-copy `Sell`, `RebirthCommit`), on `CharacterAdded`, and on failure retry with capped exponential backoff (`1s, 2s, 4s, 8s`, 5 total attempts).
   - Idempotent and generation-guarded: captures character + humanoid + monotonic token before yielding; after `ApplyDescription` returns, if character/humanoid changed or a newer token exists, discards the stale result and re-runs against the current character. If stale on the **same** character/humanoid, merges attempted additions into `_appliedIds` so any write completed during the yield is cleanly stripped on the next pass.
   - **Own-avatar preservation rule:** builds the updated `HumanoidDescription` from the humanoid's current description, subtracting only IDs previously added by the game and adding desired IDs. *(Edge case: because `HumanoidDescription` stores flat CSV strings without provenance tags, if a player's own avatar wears the exact same asset ID that the game adds and later unequips, removing it will remove that ID from the CSV.)*
   - **Failure rule:** transient failures retry with backoff. After 5 failed attempts for newly-desired assets, isolates the offending ID(s) (keeping good items equipped), marks them skipped for the current character session, unequips them via `NetRouter:runServerMutation`, and emits `StateDelta` with `equipNotice = "That item couldn't be worn right now"`. Detach-only failures never fake or block `Sell`/`RebirthCommit` acks.
   - **Client (`TicketDeckV4`):** handles `msg.equipNotice` separately from `msg.notice` so it refreshes Inventory/Reward or shows an error toast without triggering the reconnect overlay.
   - **Cleanup:** disconnects `CharacterAdded` and `CharacterRemoving`, invalidates tokens, and cancels pending retries in `destroy()` on `PlayerRemoving`.

### Offline Verification

- **Lints:** 0 `RunService` child lookups, 0 invalid `label()` font keys, 0 `CCLocalEarnedSwordpack`.
- **`rbx-headless --project "Studio Test Build/Case Clicker - Final.rbxlx" --check`:** PASS (87/87 scripts compiled, 1,797 ms).
- **Evidence suites (`--empty --jobs 2`):** 9/9 PASS (including `rc6_server_equip_test.luau`: sync single-flight, sell-during-yield, concurrent same-slot/cap, respawn-during-yield, detach retry backoff, persistent asset failure + notice, connection cleanup, and 4 failing controls reproducing each old v2.0 bug).
- **`luau-lsp analyze`** (`EquipService`, `NetRouter`, `Bootstrap`, `TicketDeckV4`): 0 non-Roblox `Unknown global`s.
- **Not verified offline:** Live Studio R6 visual rendering/attachment and real Roblox `ApplyDescription` network behavior (another worker is testing Studio).

## v2.0.2 — Stateless Baseline AppearanceReconciler

- **SHA-256 (v2.0.2):** `4651651d9846807b0caeeba79f97e0ff263453d6fb1e5ca839806fc3fa220754`
- **Backup (v2.0.1):** `Backups/Final v2.0.1 - verified before baseline reconcile.rbxlx` (`cf451e3dab8219cc30332077d9c0d041c6cea7c3742b595ca76cd84a4b20ecb3`)
- **Diff:** `Evidence/v2.0.1-to-v2.0.2-baseline reconcile.diff` (640 lines; `ServerScriptService/Services/EquipService` only)
- **Builder:** `Evidence/build_rc6_v202.py`

### Changes (fixes both v2.0.1 P2 AppearanceReconciler findings)

1. **Removed incremental `_appliedIds` tracking entirely (stateless target model):**
   - Eliminates the stale-detach early-exit bug (`equip -> unequip -> re-equip` during a yielding detach leaving the character missing `A` while `_appliedIds == desiredSet`).
   - Eliminates the baseline-stripping bug (pre-existing avatar accessory `A` getting recorded as game-applied when equipping earned `A` and stripped on unequip).
   - `getAppliedIds()` and `_appliedIds` are completely removed from `EquipService`.
2. **Per-character baseline capture (`_captureBaseline`):**
   - On each `CharacterAdded` (and first sight of a `(char, hum)` pair), clones and stores the spawned humanoid's `HumanoidDescription` and its deduped accessory IDs across the 8 `EquipAllowlist.FIELDS` **before** any game `ApplyDescription`.
   - Because `StarterPlayer.LoadCharacterAppearance = false` (per C1), the baseline is whatever the spawned clean R6 humanoid has.
   - `CharacterRemoving` / `destroy()` clear and destroy the stored baseline clone; `CharacterAdded` clears the previous generation's baseline so the next reconcile captures the new character's baseline before applying.
3. **Target computation & read-back verification (`_buildTarget`, `_applyAndVerify`):**
   - `TARGET = baseline accessory fields ∪ profile.equipped` (deduped per field by `AssetType`; `profile.equipped` capped by `maxEquipped`, baseline accessories never count against the cap).
   - **Documented behavior:** unequipping an earned item whose ID is also in the baseline leaves it worn because it belongs to the player's own baseline.
   - Each reconcile pass builds a fresh description clone from the stored baseline with `TARGET` accessories, applies it via `ApplyDescription`, then **reads** the humanoid's actual applied description and checks `setsEqual(actualSet, targetSet)`. Converged only when equal; otherwise retries with bounded backoff (`1s, 2s, 4s, 8s`, 5 total attempts) and existing generation/character guards.
   - Removals are never computed from history.
4. **Preserved from v2.0.1:**
   - Pure synchronous `Equip`/`Unequip`/`unequipByAssetId`/`sanitizeProfile` inside `NetRouter` single-flight.
   - Persistent asset failure isolates offending newly-desired IDs (excluding baseline IDs), unequips via `NetRouter:runServerMutation`, and emits `equipNotice = "That item couldn't be worn right now"`.
   - Detach-only / baseline-only mismatches never unequip baseline items.
   - Event disconnection and token/retry cleanup on `destroy()`.

### Offline Verification

- **Lints (`python3 Evidence/build_rc6_v202.py --lint-only`):** PASS (`0` RunService child lookups, `0` invalid `label()` font keys, `0` `CCLocalEarnedSwordpack`, `0` `_appliedIds`).
- **`rbx-headless --project "Studio Test Build/Case Clicker - Final.rbxlx" --check`:** PASS (87/87 scripts compiled, 1,925 ms).
- **Evidence suites (`--empty --jobs 2`):** 9/9 PASS (including expanded `rc6_server_equip_test.luau`: `equip -> unequip -> re-equip` during yielding detach, baseline `A` + earned `A` + unequip preservation & dedupe, lagging read-back retry backoff, sell/respawn during yield, persistent asset failure + notice, cleanup, and 6 failing controls covering old v2.0 bugs and both v2.0.1 P2 findings).
- **`luau-lsp analyze`** (`EquipService`, `NetRouter`, `Bootstrap`, `TicketDeckV4`): 0 non-Roblox `Unknown global`s.
- **Not verified offline:** Live Studio R6 rendering/attachments and real Roblox `ApplyDescription` network behavior.

## v2.0.3 — Portrait `TileActions` Label Fit Fix

- **SHA-256 (v2.0.3):** `9fb1c6f84c33e14c9c07342f5e1b068053f17bce9ad13525311f41fb3ce8087d`
- **Backup (v2.0.2):** `Backups/Final v2.0.2 - verified before label fix.rbxlx` (`4651651d9846807b0caeeba79f97e0ff263453d6fb1e5ca839806fc3fa220754`)
- **Diff:** `Evidence/v2.0.2-to-v2.0.3-label fit.diff` (13 lines; `StarterPlayer/StarterPlayerScripts/TicketDeckV4` only)
- **Builder:** `Evidence/build_rc6_v203.py`

### Changes (fixes Studio Test v2.0 Bug #1)

1. **`TicketDeckV4` `TileActions` `key()` caption (`line 6107`):**
   - Changed `sign.TextScaled=true;sign.TextWrapped=false` → `sign.TextWrapped=true;sign.TextScaled=true`.
   - In Roblox Engine, setting `TextWrapped=false` resets `TextScaled=false`, disabling the attached `UITextSizeConstraint` (`MinTextSize=8, MaxTextSize=fs`) and causing `"Can't wear"` to overflow the `48×48` portrait button (`TextBounds=63×16` inside `44×17`, `TextFits=false`).
2. **Audit of other `TextScaled`/`TextWrapped` sites (left unchanged to avoid unrequested layout changes):**
   - `place_sources.luau:18473-18478` (`bval`/`tval`): sets `TextWrapped=false` **before** `fitCaption` sets `TextScaled=true` (safe).
   - `place_sources.luau:26068-26069` (Shop `text()`), `27314` (Upgrades `text()`), `27994` (Rebirth `text()`): follow the same `TextScaled=true; TextWrapped=false` (or `wrap==true`) pattern and reset `TextScaled=false` when unwrapped. Noted for a follow-up pass if any of those labels clip.

### Offline Verification

- **Lints (`python3 Evidence/build_rc6_v203.py --lint-only`):** PASS (`0` RunService child lookups, `0` invalid `label()` font keys, `0` `CCLocalEarnedSwordpack`, `0` `_appliedIds`, `sign.TextWrapped=true;sign.TextScaled=true` verified).
- **`rbx-headless --project "Studio Test Build/Case Clicker - Final.rbxlx" --check`:** PASS (87/87 scripts compiled, 1,795 ms).
- **Evidence suites (`--empty --jobs 2`):** 9/9 PASS (`rc1_instantcue_test`, `rc2a_pure_modules_test`, `rc2a_server_core_test`, `rc2a_bootstrap_test`, `rc2b_presenter_protocol_test`, `rc2b_state_stream_test`, `rc3_persistence_test`, `v193_boot_test`, `rc6_server_equip_test`).
- **`luau-lsp analyze`** (`EquipService`, `NetRouter`, `Bootstrap`, `TicketDeckV4`): 0 non-Roblox `Unknown global`s (only Roblox global `Content` in `TicketDeckV4`).
