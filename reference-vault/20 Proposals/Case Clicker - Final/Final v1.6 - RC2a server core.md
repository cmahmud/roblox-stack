# Case Clicker Final v1.6 — RC2a Server Core

- **Base place:** `Backups/Final v1.5.1 - verified before RC2a.rbxlx` (`1ed974aacbbea04e36b7e3bb042ea0e1c410b6ea457a0cec089476698cab5b00`)
- **Canonical output:** `Studio Test Build/Case Clicker - Final.rbxlx` (`9bdc86cba5557f2a510b16e4dc83d8662fb51137d589d1524e7385f0071bea9c`)
- **Diff:** [v1.5.1-to-v1.6-RC2a.diff](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/v1.5.1-to-v1.6-RC2a.diff)
- **Existing scripts changed:** None (all 65 original scripts verified byte-identical, including `TicketDeckV4`).
- **Network / Studio / DataStore:** Offline only. No Roblox Studio/MCP, no uploads/publishing, no DataStore calls (`USE_DATASTORE = false` in `PlayerDataService`).

## 1. Feature Flag
- `ReplicatedStorage` attribute **`ServerAuthority`** defaults to **`false`** (set by `ServerScriptService/Services/Bootstrap` if `nil`).
- When `false`, the server core initializes cleanly, loads `PoolRegistry`, and creates `ReplicatedStorage/Remotes` (`7` `RemoteFunction`s, `5` client `RemoteEvent`s, `2` server `RemoteEvent`s), but rejects mutating calls with `UNAVAILABLE` so the existing `TicketDeckV4` client continues working unchanged until RC2b.

## 2. Added Instances (4 Folders, 30 Scripts)
### `ReplicatedStorage/Shared` (pure, side-effect-free, zero odds tables)
- `Format` (`ModuleScript`) — compact/comma display helpers.
- `Protocol` (`ModuleScript`) — remote names, rejection codes, messages, `SCHEMA_VERSION = 1`, `SERVER_AUTHORITY_ATTR = "ServerAuthority"`, rate-limit config.
- `RebirthArith` (`ModuleScript`) — exact integer/decimal-string math from [Final exact quantity and rebirth.luau](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Final%20exact%20quantity%20and%20rebirth.luau).
- `QtyQuote` (`ModuleScript`) — exact safe-integer quantity quote/parse/debit/credit helpers.
- `ClickFormula` (`ModuleScript`) — Q3 click math (`base = 10 + 5*lvl`, `bonus = floor(max(0, lvl-20)^2 / 18)`, `1.93×` multiplier) and cosmetic `openingDurationSeconds` (`max(3.0, 8.0 - 0.1*speed)`).
- `UpgradeCatalog` (`ModuleScript`) — exact 5 upgrades (`click`, `luck` `round(500×1.1416^k)` cap `100`, `speed` cap `50`, `slots` unavailable, `multi` permanent Tix).
- `SettingsSchema` (`ModuleScript`) — extracted from `TicketDeckV4:200-355` (categories, defaults, bounds, `skipOwned` gate, Auto-Sell disarm on filter edit).
- `CaseDisplayCatalog` (`ModuleScript`) — public metadata only (`caseId`, `name`, `price` for cases `1..7`). No rarity weights, ticket counts, or item pools.

### `ServerScriptService/Config` (server-only, never replicated)
- `CaseConfig` (`ModuleScript`) — exact copy of `CCOfficialCopyCaseConfig` (`7,756,200` tickets per case).
- `RewardPools/Data01..Data08` (`ModuleScript` × 8) — exact copies of `CCOfficialCopyData01..08` (`1,949` rows).
- `PoolRegistry` (`ModuleScript`) — server-only loader matching `OfficialRegistry`.
- `LootRng` (`ModuleScript`) — `luckTiltWeights` (`1 + 0.013*k`), `luckNormalizedOdds`, `luckPickRarity`, `roll` using server `Random.new()`.
- `Q3Credits` (`ModuleScript`) — qualification (`30` discoveries, `3` rarities), credits `{0,0,0,16,28,44,44}`, charge cap `88`.
- `EquipAllowlist` (`ModuleScript`) — vetted allowlist starting with Swordpack (`19398258`).

### `ServerScriptService/Services`
- `PlayerDataService` (`ModuleScript`) — in-memory Schema v1 profile store (`USE_DATASTORE = false`), `requestId` ring buffer (last `50`), `serializeForSave` matching RC3 schema, `snapshot`.
- `InventoryService` (`ModuleScript`) — stacks, locks, capacity, `quoteSell`, `sell` (`invVersion` check), `rebirthSnapshot`, `rebirthReset`.
- `UpgradeService` (`ModuleScript`) — `quote`, `buy` (`slots` → `UNAVAILABLE`, `luck` cap → `CAP_REACHED`), `buyMultiOpen` (whole Tix only via `RebirthArith.spendTix`, preserves fraction).
- `RebirthService` (`ModuleScript`) — `quote` and atomic `commit` (`quoteVersion` check, resets wallet/unlocked stock/standard upgrades/Q3/`lastReceipt`, retains locked items + their equipped state + Tix/fraction + permanent `multi`).
- `EconomyService` (`ModuleScript`) — `click` (Q3 boost charges), `openCase` (atomic debit, single roll × qty, `Q3Credits.recordOpening` once per opening), `openAgain` (server `lastReceipt.{caseId, qty}`).
- `EntitlementService` (`ModuleScript`) — server-side adapter stub (`skipOwned` defaults `false` until RC3/RC4 wires `MarketplaceService`/`PolicyService`).
- `EquipService` (`ModuleScript`) — allowlist validation for `equip`/`unequip` (server `HumanoidDescription` attachment deferred to RC6).
- `NetRouter` (`ModuleScript`) — strict payload validation (`NaN`, `±inf`, non-int, negative, unknown keys, string length/control chars), per-player token-bucket rate limits, single-flight lock, `requestId` dedupe (`DUPLICATE_IGNORED`), all 12 endpoints.
- `Bootstrap` (`Script`) — sets `ServerAuthority=false` default, initializes `PoolRegistry` and `Remotes` folder, connects `Players` and remote handlers.

## 3. Verification
- **XML & preservation:** Valid XML, unique referents, 65 original scripts byte-identical, 30 new scripts added (total `95`).
- **`rbx-headless -p "Studio Test Build/Case Clicker - Final.rbxlx" --check`:** `PASS` (`Compiled 95 scripts`, `1702 ms`).
- **`rbx-headless --empty --jobs 2`:**
  - [rc2a_pure_modules_test.luau](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/rc2a_pure_modules_test.luau): `PASS` (`20 ms`) — `PoolRegistry` (`1,949` rows, `7,756,200` tickets), hidden-odds check on `CaseDisplayCatalog`, client formula parity (click, duration, luck price, luck tilt), `RebirthArith` carry, `QtyQuote` failing controls, `Q3Credits` gate/cap, `SettingsSchema` guards, `EquipAllowlist`, `Format`.
  - [rc2a_server_core_test.luau](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/rc2a_server_core_test.luau): `PASS` (`21 ms`) — starting state, `OpenCase`, duplicate `requestId` dedupe, `OpenCase`/`Click` rate limits, `NaN`/`inf`/negative/float/limit/shortfall/unknown-key failing controls, lock + sell locked rejection, unlock + sell + double sell rejection, `luck` cap 100, `slots` unavailable, Swordpack allowlist equip, rebirth stale quote rejection, two-rebirth fractional carry + retain/reset, `BuyMultiOpen` fraction preservation, `skipAnimation` pass gate, `OpenAgain` short funds.
- **Not covered offline:** Live Studio execution, client-server replication timing, `DataStoreService` persistence (RC3), `MarketplaceService`/`PolicyService` (RC3/RC4), `HumanoidDescription` avatar attachment (RC6).

## 4. Deviations from Design Spec
- `Bootstrap.server.luau` uses `ReplicatedStorage` attribute **`ServerAuthority = false`** (matching the RC2a task brief) rather than `USE_SERVER_ECONOMY`.
- `NetRouter` is split into a pure `ModuleScript` (with injectable clock and services for `rbx-headless` testing) plus a thin `Bootstrap` `Script` that wires Roblox instances/remotes.
- `PoolRegistry.luau` was added under `ServerScriptService/Config` so `CaseConfig` and `RewardPools/Data01..08` are loaded and validated once on the server without duplicating `OfficialRegistry` logic.
- Client copies of `CCOfficialCopyCaseConfig` and `CCOfficialCopyData01..08` were **not** deleted yet because `TicketDeckV4` still requires them when `ServerAuthority == false`.

## 5. RC2b TODO List
1. Refactor `TicketDeckV4` to add `NetClient` wrapper and bind wallet, inventory, upgrades, Q3, settings, and rebirth modals to `StateSnapshot`/`StateDelta` when `ServerAuthority == true`.
2. **Delete client copies** of `CCOfficialCopyCaseConfig`, `CCOfficialCopyData01..08`, `Stack.roll`, and `luckTiltWeights` from `TicketDeckV4` / `StarterPlayerScripts` so odds are strictly server-only (`CaseDisplayCatalog` only on client).
3. Wire `OpenCase` / `OpenAgain` receipt reveal to existing `OpeningMotion` and fix `instantCue()` rarity `1..7` lookup if still present after v1.5.1 rebase.
4. Flip `ReplicatedStorage:SetAttribute("ServerAuthority", true)` and verify with Studio `Players = 2` (confirm `CaseConfig`/`RewardPools` absent from client, independent player wallets, spoofed payload rejection).
5. In RC3, enable `USE_DATASTORE = true` in `PlayerDataService` with `UpdateAsync` session locking, retries, autosave, `BindToClose`, migrations, and backup keys.

## 6. v1.6.1 — RC2a Review Fixes
- **Backup:** `Backups/Final v1.6 - verified before RC2a fixes.rbxlx` (`9bdc86cba5557f2a510b16e4dc83d8662fb51137d589d1524e7385f0071bea9c`)
- **Canonical output:** `Studio Test Build/Case Clicker - Final.rbxlx` (`0bf6a3be4ea61928f3925fbaf793c5a7d0c5b5fa25433ea79b546803f22fa06c`)
- **Diff:** [v1.6-to-v1.6.1-RC2a fixes.diff](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/v1.6-to-v1.6.1-RC2a%20fixes.diff) (`244` lines, CDATA-only edits to 5 RC2a scripts; all 65 original scripts + 25 other RC2a scripts verified byte-identical).
- **Build & extract script:** [build_rc2a_v161.py](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/build_rc2a_v161.py) (generates [place_sources.luau](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/place_sources.luau) directly from the `.rbxlx`).

### Fixed Findings
- **P1 (server-derived Q3 boost):** `EconomyService:click(profile)` and `NetRouter` ignore client-supplied `boost` flags and auto-spend a charge whenever `profile.q3.charges > 0 and bonus > 0`, matching `TicketDeckV4.luau:907` (`q3Active = true`).
- **P3 (atomic boosted click overflow):** `EconomyService:click` validates `QtyQuote.credit(profile.wallet.balance, total)` before decrementing `profile.q3.charges` or bumping `quoteVersion`.
- **P2 (sell/rebirth unequip atomicity):** `InventoryService:sell` unequips and removes `row.assetId` from `profile.equipped` when selling the last copy of an equipped stack and includes `unequippedAssetId` + `equipped` in the delta; `InventoryService:rebirthReset` clears unlocked equipped entries from `profile.equipped` directly.
- **P2 (`SetSetting` delta):** `NetRouter` returns `P.ok(data, data)` so `Bootstrap` pushes the updated settings via `StateDelta`.
- **P2 (click push coalescing & spam throttle):** Added `CLICK_PUSH_INTERVAL = 0.1` (≤10 Hz) and `CLICK_ERR_INTERVAL = 1.0` in `Protocol`; `Bootstrap` coalesces accepted `Click` `StateDelta` pushes per player via dirty flag + `RunService.Heartbeat` flush, throttles repeated click errors per player/code, clears stale pending click deltas on non-`Click` deltas/snapshots, and cleans up per-player state on `PlayerRemoving`.

### Verification
- `rbx-headless -p "Studio Test Build/Case Clicker - Final.rbxlx" --check`: `PASS` (`Compiled 95 scripts`, `1712 ms`).
- `rbx-headless --empty --jobs 2 Evidence/rc2a_*.luau`: `3/3 passed` (`44 ms`) loading actual extracted script sources from `Evidence/place_sources.luau`:
  - [rc2a_pure_modules_test.luau](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/rc2a_pure_modules_test.luau): `PASS` (`22 ms`)
  - [rc2a_server_core_test.luau](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/rc2a_server_core_test.luau): `PASS` (`22 ms`)
  - [rc2a_bootstrap_test.luau](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/rc2a_bootstrap_test.luau): `PASS` (`34 ms`) — drives actual `Bootstrap` script with fake players, remotes, `RunService.Heartbeat`, and virtual clock (`ServerAuthority` off & on, click coalescing ≤10 Hz, rate-limit spam throttle, `SetSetting` delta, stale click clear on `OpenCase`, `PlayerRemoving` cleanup).


## v1.6.2 — Click delta flush fix (2026-12-19)

- **Backup:** `Backups/Final v1.6.1 - verified before click flush fix.rbxlx` (`0bf6a3be4ea61928f3925fbaf793c5a7d0c5b5fa25433ea79b546803f22fa06c`).
- **Canonical:** `Studio Test Build/Case Clicker - Final.rbxlx` (`45b98624e89010d8b3b748fa3afd4eb6ab33b664ee0aeb4e1ff97da513b227fd`).
- **Change (CDATA-only, `ServerScriptService/Services/Bootstrap`):** Added `flushPendingClickNow(uid, now)` and called it in both non-click delta paths (`RemoteFunctions` `OnServerInvoke` and non-`Click` `ClientEvents` `OnServerEvent`) so a pending coalesced click delta is flushed before the non-click delta instead of dropped. `StateSnapshot` in `onPlayerAdded` still replaces it.
- **Diff:** `Evidence/v1.6.1-to-v1.6.2-click flush.diff`.
- **Verification:** `rbx-headless -p <place> --check` PASS (95 scripts); `Evidence/rc2a_bootstrap_test.luau` (including new click→click→`SetSetting` regression and failing control), `rc2a_pure_modules_test.luau`, and `rc2a_server_core_test.luau` all PASS (`--empty --jobs 2`).
