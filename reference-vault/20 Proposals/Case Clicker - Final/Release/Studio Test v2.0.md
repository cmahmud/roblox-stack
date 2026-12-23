# Studio Test v2.0 (RC6 server-authoritative Equip + v1.9.5 polish)

- **Date:** 2026-12-19
- **Tested version:** `v2.0` (RC6)
- **Tested SHA-256 (verified at session start):** `00a2cd93d3742525aba3413050dcd7bbca3afe0baeeb2c02b5fc6c783d2ae6cc`
- **Place open in Studio:** `/private/tmp/cc-studio-test/Case Clicker - Final v1.9.3 test copy.rbxlx` (never saved, closed, or reopened; left open in Edit)
- **External disk change note:** At 22:30 (during this test run), `Studio Test Build/Case Clicker - Final.rbxlx` was modified externally to SHA-256 `4651651d9846807b0caeeba79f97e0ff263453d6fb1e5ca839806fc3fa220754`. This test run did **not** modify that file; all Studio checks below executed against the exact synced `00a2cd93...` script sources.

## Session Sync & Verification (Edit vs Canonical v2.0)

- Scripts total: **87** (`0` added, `0` removed, `10` changed from v1.9.4 → v2.0).
- All 10 changed scripts synced via `execute_luau` (`TicketDeckV4` via `ScriptEditorService:UpdateSourceAsync`, 28 exact ops); **10/10** matched canonical v2.0 by exact UTF-8 byte length + CRC32 (`0` mismatches, `0` `CCLocalEarnedSwordpack` references):
  - `ReplicatedStorage/Shared/Protocol`: len `4772`, crc `815e1e20`
  - `ServerScriptService/Config/EquipAllowlist`: len `38394`, crc `9b827a73`
  - `ServerScriptService/Services/Bootstrap`: len `19868`, crc `48d5ec2c`
  - `ServerScriptService/Services/EconomyService`: len `6232`, crc `1d469650`
  - `ServerScriptService/Services/EquipService`: len `12065`, crc `79f497bb`
  - `ServerScriptService/Services/InventoryService`: len `7698`, crc `8d285314`
  - `ServerScriptService/Services/NetRouter`: len `16217`, crc `cee3edd3`
  - `ServerScriptService/Services/PlayerDataService`: len `67095`, crc `efdce3c2`
  - `ServerScriptService/Services/RebirthService`: len `3377`, crc `58906bb2`
  - `StarterPlayer/StarterPlayerScripts/TicketDeckV4`: len `1267067`, crc `161f7c7d`
- Temporary in-session `BindableFunction` QA hook (`ServerStorage.__CC_V20_QA`) was used in Play only for seeding ≥1B wallet, granting representative slot/oversized/ineligible items, spam-testing `NetRouter`, and simulating packet drops. Removed in Edit after Play and verified restored: `Bootstrap` len `19868`, crc `48d5ec2c`, `qaLeftover=false`.

## Check-by-Check Results

| # | Check | Status | Evidence |
|---|---|---|---|
| 1 | Unmodified v2.0 boot & console | **PASS** | `Ready=true`, `ServerAuthorityActive=true`, `Rig=R6`, `Balance=10000`, `Tix=0`, `SavingNoticeShown=true`. Console: `[PlayerData] studio_memory_fallback` + `load_new`; **0 errors/warnings** from game scripts. Screenshot: [v2.0-boot.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v2.0-boot.jpg). |
| 2 | Natural case open → Reward window Equip/Unequip | **PASS** | Opened Common qty 1 via UI (`10,000 → 7,500`). Rolled `Duskeye Egg of the Crossroads (×1)` (`24826625`, Hat). Reward window showed `EQUIP` beside `KEEP`; clicking `EQUIP` flipped button to `UNEQUIP` and server `HumanoidDescription` updated to `HatAccessory=24826625` (`AccCount=1`). Unequip detached (`HatAccessory=""`, `AccCount=0`). Screenshot: [v2.0-reward-equip.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v2.0-reward-equip.jpg). |
| 3 | Inventory Equip/Unequip & footer label | **PASS** | `Keep` moved item to Inventory; footer displays `"Server wear"`. Clicking `Equip` in `TileActions` attached `24826625` on server R6 (`AccCount=1`). Screenshot: [v2.0-inventory-equip.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v2.0-inventory-equip.jpg). |
| 4 | Respawn re-apply (`CharacterAdded`) | **PASS** | Server `plr:LoadCharacter()` spawned new R6 character; `HatAccessory="24826625"` and `AccCount=1` re-applied automatically. |
| 5 | Sell last copy of equipped item → detach | **PASS** | Sold `24826625` via `TileActions` → `ConfirmSale`; `Balance=11781`, `InvQty=0`, `LastAction=Sold`, server detached immediately (`HatAccessory=""`, `AccCount=0`). |
| 6 | R6 visual fit — all 8 rigid accessory slot types (via QA grant hook) | **PASS** | All 8/8 attached simultaneously on R6 (`EQUIPPED_COUNT=8`, `ACC_COUNT=8`): Hat `4771632715` (`Eggmunition`), Hair `11452955059` (`Elton John - Classic Hair`), Face `2528066922` (`Catrin Dia de Muertos Mask` / `Creepy Eye Shades`), Neck `402757021` (`Recycled Cardboard Scarf`), Shoulder `3581868178` (`Goldrow`), Front `10161485821` (`BURBERRY LOLA BAG - HYDRO 1.0`), Back `19398258` (`Swordpack`, legacy baseline centered on back), Waist `3798231832` (`Party Unicorn Floatie`). Screenshots: [v2.0-r6-all8-front.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v2.0-r6-all8-front.jpg), [v2.0-r6-all8-back.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v2.0-r6-all8-back.jpg). |
| 7 | Oversized/legacy hat & same-slot swap | **PASS** | Granted and equipped `1402319378` (`Glitz and Glitter Heart Top Hat`). Swapped out `4771632715` cleanly (`SWAP ok=true unequipped=4771632715 hatField="1402319378"`). Screenshot: [v2.0-r6-oversized-hat.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v2.0-r6-oversized-hat.jpg). |
| 8 | Ineligible item server reject (`335133696`) | **PASS** | Server `EquipService:equip` returned `ok=false code=EQUIP_NOT_ALLOWED`. |
| 9 | Cap 8 & rapid equip spam rate-limit | **PASS (note)** | All 8 distinct slots equipped simultaneously. 12 alternating `Equip`/`Unequip` intents through `NetRouter`: requests 1–8 `ok=true` (`burst=4` per endpoint name: 4 `Equip` + 4 `Unequip`), requests 9–12 `ok=false code=RATE_LIMITED`, zero errors. |
| 10 | Rebirth resets Case-Bux to `10,000` + lock retain / unlock detach | **PASS** | Seeded `balance=1,500,000,000`, locked+equipped Swordpack (`19398258`), unlocked+equipped Heart Top Hat (`1402319378`). Confirm copy showed `"Case-Bux (to 10,000) & unlocked items"`. Post-rebirth: `bal=10000`, `tix=1`, `frac=500005911`, `invCount=1`, `eq=[19398258]`, `Hat=""`, `Back="19398258"`, `AccCount=1`. Screenshots: [v2.0-rebirth-confirm.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v2.0-rebirth-confirm.jpg), [v2.0-rebirth-reward.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v2.0-rebirth-reward.jpg), [v2.0-portrait-rebirth-reward.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v2.0-portrait-rebirth-reward.jpg). |
| 11 | Polish: Phone portrait `"Can't wear"` fits (87×87 tile) | **FAIL** | In iPhone 17 Pro Portrait (401×778), `Item335133696` `TileActions` `Equip` quadrant (48×48) renders `"Can't wear"` with `TextScaled=false`, `TextSize=16`, `TextBounds=63×16` inside `44×17` (`TextFits=false`), visually overflowing both sides. See Bug #1 below. Screenshot: [v2.0-portrait-cantwear.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v2.0-portrait-cantwear.jpg). |
| 12 | Polish: Phone portrait Cases Skip spacing | **PASS** | `SkipAnimation` right edge `184+151=335`, `CloseCases` left edge `345` → **10.0 px gap** (up from 3 px in v1.9.4). Screenshot: [v2.0-portrait-cases-skip.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v2.0-portrait-cases-skip.jpg). |
| 13 | Polish: Phone landscape Cases scrolls to all 7 | **PASS** | In iPhone 17 Pro Landscape (750×381): `CasesCount=7 [Common..Divine]`, `ScrollingEnabled=true`, `ScrollBarThickness=6`, `VerticalScrollBarInset=ScrollBar`, `CanvasY=336`, `WindowY=144`, `MaxScroll=192`, `DivineInView=true`. Screenshot: [v2.0-landscape-cases-scroll.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v2.0-landscape-cases-scroll.jpg). |
| 14 | Polish: Watchdog Retry toast copy | **PASS** | Dropped `OpenCase` + `RequestSnapshot` via QA hook, tapped Open. At `38.2s`, `ReconnectToast` displayed `LBL Text="Reconnecting…"` + `BTN Retry` (`LBL Label="Retry"`), zero duplicate word. Restoring handlers and clicking `Retry` cleared `OpenInFlight=false`, `Reconnecting=false`, `RetryVis=false`, `Balance=10000`. Screenshot: [v2.0-watchdog-retry.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v2.0-watchdog-retry.jpg). |
| 15 | Console errors/warnings (game scripts) | **PASS** | **0 errors/warnings** from game scripts across the entire session. (One error line came from the test runner's own `AssistantCommand` `string.format` call.) |

## Bugs Found

### Bug #1 (P2 — UI Polish): Portrait `TileActions` `"Can't wear"` overflows 48×48 button
- **Location:** `StarterPlayer/StarterPlayerScripts/TicketDeckV4` (`key()` non-picture caption).
- **Cause:** `sign.TextScaled=true; sign.TextWrapped=false` — in Roblox Engine, setting `TextWrapped = false` silently forces `TextScaled` back to `false`. Even though `UITextSizeConstraint` (`MinTextSize=8, MaxTextSize=fs`) is attached, `TextScaled` is `false` at runtime.
- **Measured (iPhone 17 Pro Portrait, 401×778):** `Equip` button `48×48`, caption `AbsoluteSize=44×17`, `TextSize=16.0`, `TextScaled=false`, `TextBounds=63×16`, `TextFits=false`.
- **Repro:**
  1. Emulate iPhone 17 Pro Portrait (`401×778`).
  2. Have an ineligible item in Inventory (e.g., pending ID `335133696`).
  3. Open Inventory and tap the `87×87` tile to open `TileActions`.
  4. Observe `"Can't wear"` overflowing left and right outside the top-right `Equip` quadrant.
- **Suggested fix (not applied here):** Set `sign.TextWrapped = true` (or remove `sign.TextWrapped = false` after `sign.TextScaled = true`, or shorten label).

## Notes (non-blocking)
- `NetRouter` applies `Protocol.RateLimits.Equip` (`burst = 4, refillPerSec = 2`) independently per endpoint string (`"Equip"` vs `"Unequip"`), so alternating spam allows 4 `Equip` + 4 `Unequip` before throttling both.
- Simulator restored to default (`StopSimulationAsync()`). Play stopped; place left open in Edit without saving.
- Screenshots saved in `Evidence/Studio/v2.0-*.jpg` (13 files).
