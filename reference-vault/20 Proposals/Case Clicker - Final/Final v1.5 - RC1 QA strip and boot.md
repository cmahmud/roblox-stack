# Final v1.5 — RC1: QA Strip, Release Boot & `instantCue()` Pitch Fix

- **Base (v1.4):** `Backups/Final v1.4 - verified before release work.rbxlx` (`666962564f0889c56f27197c40f857e65087d152809a2262c85491554b7ff4ed`) — verified untouched.
- **Canonical (v1.5 / RC1):** `Studio Test Build/Case Clicker - Final.rbxlx` (`df9457adddfcebe1c36bcf3ee21065107c57eaf313ae2f8bd352a8d0e507433b`).
- **Scope:** Offline CDATA-only edit of `01_CCLiveCatalogueL9.client.luau` and `11_TicketDeckV4.client.luau`. No other scripts or XML outside those two `ProtectedString` blocks changed.

## Changes

### 1. QA & test tooling removed (archived in `Evidence/RC1 removed QA tooling.luau`)
Line refs refer to v1.4 extracted sources:
- `11_TicketDeckV4.client.luau:650-655` — removed `q3ApplyJumpState`.
- `11_TicketDeckV4.client.luau:727-736` — removed `baseline`-mode freeze branch in `q3RecordOpening` (locked to Q3 rules).
- `11_TicketDeckV4.client.luau:865-873` — removed `q3DumpLog` (QA-only).
- `11_TicketDeckV4.client.luau:884-897` — removed `q3PublicState` (QA-only).
- `11_TicketDeckV4.client.luau:914-930` — removed `Q3QABar`, `Q3QAMode`, `Q3QAJump` HUD buttons.
- `11_TicketDeckV4.client.luau:941-955` — simplified `q3RefreshHud()` to drop `QA: Q3` / `QA: BASE` and `q3QaBar` visibility toggles.
- `11_TicketDeckV4.client.luau:975`, `:4181` — locked `q3Active = true` and removed `q3State.mode == "q3"` guard in case opening.
- `11_TicketDeckV4.client.luau:1282-1296` — removed `q3QaBar` layout block.
- `11_TicketDeckV4.client.luau:10985-11040` — removed `q3SetMode`, `q3JumpLateSnapshot` (`balance = 10000000`, `click = 300`, `speed = 50`), QA button connections, and `Q3QA` `BindableFunction`.
- Starting state verified unchanged: `STARTING_CASE_BUX = 10000`, `Tix = 0`, empty inventory, `Random.new()`.

### 2. `instantCue()` pitch lookup bug fix
- `11_TicketDeckV4.client.luau:4203-4206` (v1.4) indexed the 7-entry pitch table by `itemIndex` (`sample.id`, `1..1949`), returning `nil` for any item ID `> 7` and throwing inside `math.clamp(rate, .60, 2.18)`.
- Fixed to look up rarity (`entry.rarity` or legacy `entry[2]`) against `INSTANT_PITCHES = {1, 1.12, 1.25, 1.335, 1.50, 1.665, 1.875}` with safe fallback to `1`.

### 3. Release boot guards & decisions
- `11_TicketDeckV4.client.luau:8` — removed `if not RS:IsStudio() or game.PlaceId~=0 then return end` so core gameplay boots in hosted places.
- `01_CCLiveCatalogueL9.client.luau:1-2` — removed `RunService` + `if not RunService:IsStudio() or game.PlaceId~=0 then return end` so the catalogue dependency boots in hosted places.
- `11_TicketDeckV4.client.luau:4980` — removed matching `if not RS:IsStudio() or game.PlaceId~=0` check in Catalogue route `resolve()` so the Catalogue tab connects in hosted places.
- **Kept Studio-only (`59_Catalogue Owned Wear A6.server.luau:3`):** intentionally kept `if not RunService:IsStudio() or game.PlaceId~=0 then return end` so the free A6 try-on remote (`10476359`, `11884330`) is NOT exposed in hosted games.
- **Unchanged (`11_TicketDeckV4.client.luau:4955` post-patch, `:5035` v1.4):** client-only earned Swordpack (`19398258`) equip guard left untouched per RC1 scope ("do not change Equip beyond the above"); scheduled for RC6 server-replicated equip.
- **Other `IsStudio()` checks:** world/preview/debug helpers remain gated behind `RunService:IsStudio()`.
- **`historySeeds` (`01_CCLiveCatalogueL9.client.luau`):** left internal as historical catalogue evidence annotations (not a QA cheat/hook).

## Verification & Results
- **XML parse & script diff:** Strict `xml.etree.ElementTree.parse` succeeded (65 scripts). Only `01_CCLiveCatalogueL9.client.luau` and `11_TicketDeckV4.client.luau` changed.
- **QA grep:** Zero occurrences of `Q3QA`, `QA: JUMP`, `Q3QABar`, `Q3QAMode`, `Q3QAJump`, `q3ApplyJumpState`, `q3SetMode`, `q3JumpLateSnapshot` across all 65 patched scripts.
- **Remaining `PlaceId` checks:** Only `59_Catalogue Owned Wear A6.server.luau:3` and `11_TicketDeckV4.client.luau:4955` (both intentional).
- **Headless compile check:** `~/.local/bin/rbx-headless -p "Studio Test Build/Case Clicker - Final.rbxlx" --check` → `PASS <check> (seed 1, 1857 ms) / Compiled 65 scripts / 1/1 passed`.
- **Headless `instantCue` regression test:** `~/.local/bin/rbx-headless --empty --jobs 2 Evidence/rc1_instantcue_test.luau` → `PASS (seed 1, 15 ms)` covering rarities `1..7`, large indices (`8, 42, 128, 500, 1000, 1949`), full 1,949-item sweep, fallback safety, legacy tuple fallback, and 2/2 failing controls reproducing the v1.4 `nil` clamp crash.

## Deliverables
- [v1.4-to-v1.5-RC1.diff](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/v1.4-to-v1.5-RC1.diff)
- [RC1 removed QA tooling.luau](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/RC1%20removed%20QA%20tooling.luau)
- [rc1_instantcue_test.luau](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/rc1_instantcue_test.luau)
- [SHA256SUMS.txt](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/SHA256SUMS.txt)

## v1.5.1 — RC1 review fixes (`CCLiveCatalogueL9`)

- **Backup (v1.5):** `Backups/Final v1.5 - verified before RC1 fixes.rbxlx` (`df9457adddfcebe1c36bcf3ee21065107c57eaf313ae2f8bd352a8d0e507433b`) — verified untouched.
- **Canonical (v1.5.1):** `Studio Test Build/Case Clicker - Final.rbxlx` (`1ed974aacbbea04e36b7e3bb042ea0e1c410b6ea457a0cec089476698cab5b00`).
- **Scope:** Offline CDATA-only edit of `LocalScript` `CCLiveCatalogueL9` only. No other scripts or XML changed.
- **Changes (`Evidence/v1.5-to-v1.5.1-RC1 fixes.diff`):**
  - Added `local RunService=game:GetService("RunService")` and `local studioLocal=RunService:IsStudio() and game.PlaceId==0` matching the A6 server gate.
  - **P2 (`canWear`):** gated `canWear(r)` behind `studioLocal` so hosted play hides the Wear/Try On action and blocks `wearIntent()` when the Studio-only A6 wear remote is absent.
  - **P3 (historical research annotations & filter):** gated `historySeeds` detail label (`HistoricalEvidence`), `historySeeds` search matching, and the `{"historical","LEGACY"}` scope tab behind `studioLocal`. Ordinary players still see item name, thumbnail, type, and 3D Preview.
- **Verification:**
  - Strict XML parse & script diff: 65 scripts total; only `CCLiveCatalogueL9` Source changed.
  - `~/.local/bin/rbx-headless -p "Studio Test Build/Case Clicker - Final.rbxlx" --check` → `PASS <check> (seed 1, 1759 ms) / Compiled 65 scripts / 1/1 passed`.
  - `~/.local/bin/rbx-headless --empty --jobs 2 Evidence/rc1_instantcue_test.luau` → `PASS (seed 1, 14 ms)`.
