# Case Clicker Final — RC2 & RC3 Implementation Design Spec

- **Status:** Design only (no place or script edits made; RC1 QA strip runs separately)
- **Target builds:** RC2a (server modules & services behind flag) → RC2b (client switch) → RC3 (persistence)
- **Baseline audited:** `Case Clicker - Final.rbxlx` (`666962564f0889c56f27197c40f857e65087d152809a2262c85491554b7ff4ed`), [RC Audit.md](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Release/RC%20Audit.md), [Policy Review.md](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Release/Policy%20Review.md), [Final exact quantity and rebirth.luau](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Final%20exact%20quantity%20and%20rebirth.luau)
- **Key architectural rule:** Use **classic server-authoritative remotes**, **not** Roblox's beta physics "Server Authority" (`Workspace.AuthorityMode = Enum.AuthorityMode.Server` / `RunService:BindToSimulation`), which is designed for physics/movement rollback netcode and does not fit a UI-driven economy game ([Server Authority docs](https://create.roblox.com/docs/physics/server-authority), [BindToSimulation](https://create.roblox.com/docs/reference/engine/classes/RunService#BindToSimulation)).

---

## 1. Module Layout & Trust Boundary

### 1.1 Server-Only Storage (NEVER replicated to clients)
Keeping case pools, ticket tables, and rarity weights strictly under `ServerScriptService` guarantees **hidden odds** when Case-Bux is earn-only ([Policy Review.md](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Release/Policy%20Review.md)).

| Path | Origin | Contents |
|---|---|---|
| `ServerScriptService/Config/CaseConfig.luau` | Moved from `20_CCOfficialCopyCaseConfig.luau` | 7 cases: prices, rarity % weights, ticket counts, total tickets (`7,756,200`) |
| `ServerScriptService/Config/RewardPools/Data01..08.luau` | Moved from `12..19_CCOfficialCopyData01..08.luau` | All 1,949 reward rows (`localId`, `catalogueId`, `name`, `rarity`, `unitValue`, `art`) |
| `ServerScriptService/Config/LootRng.luau` | Extracted from `11_TicketDeckV4.client.luau:668-715`, `:3461-3481` | `luckTiltWeights`, `luckNormalizedOdds`, `luckPickRarity`, `Stack.roll` using server `Random.new()` |
| `ServerScriptService/Config/Q3Credits.luau` | Extracted from `11_TicketDeckV4.client.luau:619-627` | `Q3_CASE_CREDITS` (`{0,0,0,16,28,44,44}`), discovery/rarity thresholds (`30`, `3`), charge cap (`88`) |
| `ServerScriptService/Config/EquipAllowlist.luau` | New (starting with `19398258` Swordpack) | Vetted `assetId`, `AssetTypeId`, `HumanoidDescription` field, R6/R15 flags |

### 1.2 Shared Pure Modules (`ReplicatedStorage/Shared`)
Pure, side-effect-free Luau modules safe for both server validation and client UI preview. **No odds tables, no full pool rows, no DataStore/Marketplace calls.**

| Path | Responsibility |
|---|---|
| `ReplicatedStorage/Shared/RebirthArith.luau` | Exact integer/decimal-string math from [Final exact quantity and rebirth.luau](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Final%20exact%20quantity%20and%20rebirth.luau) (`checkedSum`, `checkedProduct`, `quote`, `exactTix`, `spendTix`; remainder in billionths `0..999,999,999`) |
| `ReplicatedStorage/Shared/QtyQuote.luau` | `Qty.parse`, `Qty.quote(price, level, balance, highestUnit, requested)` (server computes `highestUnit` & authoritative quote; client uses only for live picker display) |
| `ReplicatedStorage/Shared/ClickFormula.luau` | Pure Q3 click math (`q3BonusForRank`, `q3ClickTotal` with `1.93` multiplier, `Q3_EARLY_RANK=20`, `Q3_DIVISOR=18`) |
| `ReplicatedStorage/Shared/UpgradeCatalog.luau` | Upgrade IDs (`click`, `luck`, `speed`, `slots`, `multi`), prices/steps/growth/limits, currency (`Case-Bux` / `Tix`), `permanent` flag, display formatter |
| `ReplicatedStorage/Shared/SettingsSchema.luau` | Extracted from `11_TicketDeckV4.client.luau:200-345`: keys, defaults, categories, bounds, `parseRap`, `normalize`, Auto-Sell disarm rules |
| `ReplicatedStorage/Shared/CaseDisplayCatalog.luau` | Public client metadata **only**: `caseId`, `name`, `price`, icon/mesh refs (no rarity weights, no ticket counts, no item drop lists) |
| `ReplicatedStorage/Shared/Protocol.luau` | Remote names, rejection codes, player-facing error strings, schema version constant (`SCHEMA_VERSION = 1`), rate-limit constants |
| `ReplicatedStorage/Shared/Format.luau` | Compact number/value formatting, decimal string display |

### 1.3 Server Services (`ServerScriptService/Services`)

| Service | Owns |
|---|---|
| `NetRouter.server.luau` | Creates `ReplicatedStorage/Remotes`, binds handlers, enforces type checks, rate limits, single-flight lock, and `requestId` dedupe |
| `PlayerDataService.luau` | Load/save/session-lock (`UpdateAsync`), autosave, `PlayerRemoving`, `BindToClose`, migrations, backup keys, receipt ledger, safe-mode/kick on load failure |
| `EconomyService.luau` | `balance` (decimal string / safe int), `tickets` (whole Tix), `rebirth.fraction` (integer `0..999,999,999`), click validation (anti-autoclicker + Q3 charges), `OpenCase` / `OpenAgain` orchestration |
| `InventoryService.luau` | Per-player stacks (`id`, `quantity`, `locked`, `equipped`, `recent`), `grantCopy`, `quoteSell`, `sell`, `setLock`, `rebirthSnapshot`, `rebirthReset`, server-side version counter |
| `UpgradeService.luau` | `click`, `luck`, `speed`, `slots` (unavailable/locked), `multi` (permanent Tix). Always re-quotes at commit |
| `RebirthService.luau` | Generates versioned `RebirthQuote`, validates quote at `RebirthCommit`, atomically resets standard state & retains locked/permanent state |
| `EntitlementService.luau` | `MarketplaceService:UserOwnsGamePassAsync` (cached, `pcall`), `PromptGamePassPurchaseFinished` (server-only), `PolicyService:GetPolicyInfoForPlayerAsync` (`ArePaidRandomItemsRestricted`) |
| `EquipService.luau` | Server-replicated accessory wear from `EquipAllowlist`, re-applied on `CharacterAdded`, cleared on unequip/sell/rebirth |

---

## 2. Remote API & Security Contract

**Rule:** Never trust the client ([RemoteEvents & Security](https://create.roblox.com/docs/scripting/events/remote)). Never call `RemoteFunction:InvokeClient()`.

### 2.1 Transport Choice
- **Client → Server requests requiring a response (`OpenCase`, `OpenAgain`, `Sell`, `BuyUpgrade`, `BuyMultiOpen`, `RebirthQuote`, `RebirthCommit`):** `RemoteFunction` returning `{ ok, code, message, data?, delta? }`. Bounded, never yields on external HTTP inside the lock.
- **High-frequency / fire-and-forget intents (`Click`, `SetLock`, `Equip`, `Unequip`, `SetSetting`):** `RemoteEvent` (`OnServerEvent`). Server replies via push delta on error or state change.
- **Server → Client state sync:** `RemoteEvent` (`StateSnapshot` on join/resync, `StateDelta` after mutations).
- **Client-side animation:** Purely cosmetic; triggered only after server returns the committed receipt.

### 2.2 Global Validation & Abuse Guards (`NetRouter`)
1. **Strict schema:** Reject non-table payloads, unknown keys, missing required fields, wrong `typeof`, `NaN` (`x ~= x`), `±inf` (`math.abs(x) == math.huge`), non-integers (`x % 1 ~= 0`), negative numbers, strings `> 64` chars or containing invalid UTF-8/control chars.
2. **Per-player rate limits (server `os.clock()`):**
   - `Click`: max 16 clicks/sec (token bucket: burst 4, refill 12/sec; sustained anti-autoclicker ceiling). Excess clicks dropped silently or return `RATE_LIMITED`.
   - `OpenCase` / `OpenAgain`: min 250ms between commits (even with Skip on).
   - `Sell`, `SetLock`, `Equip`, `Unequip`, `BuyUpgrade`, `BuyMultiOpen`, `RebirthQuote`, `RebirthCommit`: 10/sec burst, 4/sec sustained.
   - `SetSetting`: 10/sec burst, 4/sec sustained (debounce UI slider drags client-side).
3. **Single-flight per player:** `inFlight[player]` mutex wraps every mutating economic call (`OpenCase`, `OpenAgain`, `Sell`, `BuyUpgrade`, `BuyMultiOpen`, `RebirthCommit`). Concurrent calls return `BUSY` immediately.
4. **Idempotency (`requestId`):** Mutating remotes accept a client-generated `requestId` (string, `8..64` chars, `[A-Za-z0-9_-]`). Server checks a per-player ring buffer of the last `50` processed IDs (`recentRequests`). Duplicate `requestId` returns the cached receipt with `code = "DUPLICATE_IGNORED"` without re-debiting or re-granting.
5. **Recheck at commit:** Every purchase/sell/rebirth recomputes cost, balance, lock state, and `quoteVersion` server-side at commit time. Never accept prices, values, odds, item IDs, or payouts from the client.

### 2.3 Endpoint Table

| Remote | Type | Payload | Key Checks | Response / Push |
|---|---|---|---|---|
| `Click` | `RE` | `{ clientSeq?: int }` | Loaded, not read-only, rate limit | Server updates `balance` & `q3.charges`; pushes throttled `StateDelta` (≤10 Hz) |
| `OpenCase` | `RF` | `{ caseId: int(1..7), qty: int, requestId: str }` | Single-flight, dedupe, `qty >= 1`, `qty <= multiLevel`, `balance >= price*qty`, inventory capacity ok | `{ ok, receipt: { id, caseId, qty, cost, item: { id, catalogueId, name, rarity, unitValue }, q3 }, delta }` |
| `OpenAgain` | `RF` | `{ requestId: str }` | Uses server-recorded `lastReceipt.{caseId, qty}` (never client qty). If unaffordable, returns `INSUFFICIENT_FUNDS` with picker fallback hint | Same as `OpenCase` |
| `Sell` | `RF` | `{ stackId: int, qty?: int, quoteVersion: int, requestId: str }` | Stack exists, `not locked`, `invVersion == quoteVersion` (or stack value/qty unchanged), `qty` optional (omit = whole stack) | `{ ok, soldQty, payout, delta }` |
| `SetLock` | `RE` | `{ stackId: int, locked: bool }` | Stack exists | Pushes `StateDelta` (`invVersion`, stack `locked`) |
| `Equip` / `Unequip` | `RE` | `{ stackId: int }` / `{ stackId?: int }` | Stack exists, `qty > 0`, `id` in `EquipAllowlist`, valid R6/R15 rig | Server attaches/removes accessory; pushes `StateDelta` |
| `BuyUpgrade` | `RF` | `{ kind: "click"\|"luck"\|"speed", requestId: str }` | Rejects `"slots"` (`UNAVAILABLE`), checks cap (`speed=50`, `luck=100`), re-quotes cost against `balance` | `{ ok, kind, newLevel, cost, delta }` |
| `BuyMultiOpen` | `RF` | `{ requestId: str }` | Whole Tix only via `RebirthArith.spendTix` (preserves `rebirth.fraction`) | `{ ok, newLevel, costTix, delta }` |
| `RebirthQuote` | `RF` | `{}` | Computes fresh exact quote from `balance`, unlocked inventory, `tickets`, `fraction`, `rebirth.count` | `{ ok, quote: { quoteVersion, eligible, wealth, shortfall, projectedWhole, projectedFraction, earnedWhole, nextWhole, nextFraction, unlockedStacks, lockedStacks, lockedEquipped } }` |
| `RebirthCommit` | `RF` | `{ quoteVersion: int, requestId: str }` | `quoteVersion == currentVersion`, `eligible == true`, single-flight, dedupe, atomic reset | `{ ok, awardedWhole, awardedExact, rebirthCount, snapshot }` |
| `SetSetting` | `RE` | `{ key: str, value: any }` | Validated via `SettingsSchema.normalize`; `skipAnimation=true` requires server `skipOwned`; `autoSell=true` requires threshold & rarity set (disarms on filter edit) | Pushes `StateDelta` on change or reject |

### 2.4 Rejection Codes & Player-Facing Messages

| Code | Player-Facing Message |
|---|---|
| `NOT_LOADED` | `"Loading your profile. Please wait a moment."` |
| `READ_ONLY` | `"Data service unavailable — actions paused to protect your items."` |
| `INVALID_PAYLOAD` | `"Request could not be processed."` |
| `RATE_LIMITED` | `"You're doing that too fast. Try again in a moment."` |
| `BUSY` | `"Another action is still finishing."` |
| `DUPLICATE_IGNORED` | *(silent replay of cached receipt)* |
| `INSUFFICIENT_FUNDS` | `"Not enough Case-Bux."` / `"Not enough Tix."` |
| `LIMIT_EXCEEDED` | `"Quantity exceeds your Multi-Open limit."` |
| `CAPACITY_EXCEEDED` | `"Inventory value limit reached."` |
| `ITEM_LOCKED` | `"Unlock this item before selling."` |
| `STALE_QUOTE` | `"Values changed. Please review and confirm again."` |
| `UNAVAILABLE` | `"This option is currently unavailable."` |
| `CAP_REACHED` | `"Already at maximum level."` |
| `GAMEPASS_REQUIRED` | `"Requires the Skip Animation pass."` |
| `NOT_ELIGIBLE` | `"Need 1B eligible wealth to rebirth."` |
| `EQUIP_NOT_ALLOWED` | `"This item cannot be equipped yet."` |

---

## 3. Opening Flow & Click Income

### 3.1 Case Opening Flow
1. Client sends `OpenCase { caseId, qty, requestId }`.
2. Server validates payload, single-flight, `requestId` dedupe, `qty <= multiLevel`, `balance >= price * qty`.
3. Server **atomically before returning**:
   - Debits `price * qty` from `balance` (exact integer check via `QtyQuote`).
   - Rolls **one** item via `LootRng`:
     - If `luckLevel == 0`: uniform integer `1..totalTickets` via `rng:NextInteger`.
     - If `luckLevel > 0`: `luckTiltWeights` (`w_i' = w_i * (1 + 0.013 * k)^(i - lo)`), normalized, pick rarity with `rng:NextNumber()`, pick uniform item inside rarity tier bucket.
   - Calls `InventoryService:grantCopy(item, qty)` (creates or increments stack by `qty`).
   - Updates `lastReceipt = { caseId, qty, receiptId }` and `recentRequests[requestId]`.
   - Calls Q3 progression (`q3RecordOpening`) **once per accepted opening** (ignores `qty`): records new discovery ID & rarity; qualifies at `>= 30` discoveries & `>= 3` rarities; credits charges (`{0,0,0,16,28,44,44}` capped at `88`) only when qualified.
4. Server returns committed receipt + `StateDelta`.
5. Client renders purely cosmetic reveal:
   - Duration: `math.max(3.0, 8.0 - 0.1 * speedLevel)` seconds (min `3.0s` at level `50`), midpoint deceleration curve (existing `OpeningMotion`).
   - **Skip Animation** (`skipOwned && settings.skipAnimation`): bypasses reel entirely, reveals item immediately, plays `instantCue()` indexed by **rarity `1..7`** with fallback `1` (fixes the RC Audit `:4205` `itemIndex` bug).
   - **Open Again**: calls `OpenAgain { requestId }` reusing server's `lastReceipt.qty`. If server returns `INSUFFICIENT_FUNDS`, client opens the quantity picker prefilled with `lastReceipt.qty` (retaining prior receipt on cancel).

### 3.2 Click Income
- Formula (`ClickFormula.luau`):
  - `base = 10 + 5 * clickLevel`
  - `bonus = math.floor(math.max(0, clickLevel - 20)^2 / 18)`
  - `basePaid = math.floor(base * 1.93 + 0.5)`
  - If `boostActive` and `q3.charges > 0` and `bonus > 0`: decrement `q3.charges` by `1`, pay `math.floor((base + bonus) * 1.93 + 0.5)`; else pay `basePaid`.
- Server tracks `clicks` token bucket (burst 4, refill 12/s, hard cap 16/s). Rejecting excess clicks prevents autoclicker exploits while feeling responsive for real taps.

---

## 4. Rebirth & Exact Arithmetic

Reuses [RebirthArith.luau](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Final%20exact%20quantity%20and%20rebirth.luau) on the server as single source of truth.

- **Units:** `balance` and `tickets` are nonnegative exact integers (number if `<= 9007199254740991`, decimal string if larger). `rebirth.fraction` is an integer count of **billionths** of 1 Tix (`0..999,999,999`).
- **Eligible wealth:** `wealth = balance + sum(row.quantity * row.unitValue for row in inventory where not row.locked)`. **Locked items are excluded even if equipped.**
- **Conversion:** Every `1,000,000,000` eligible wealth converts to `1` Tix. Remainder adds to `rebirth.fraction`; carry `>= 1,000,000,000` yields `+1` whole Tix and `fraction -= 1,000,000,000`.
- **Eligibility:** `wealth >= 1,000,000,000`.
- **Quote versioning:** `quoteVersion` increments on every change to `balance`, `tickets`, `fraction`, `rebirth.count`, or `invVersion`. `RebirthCommit` rejects stale quotes (`STALE_QUOTE`).
- **Atomic Reset vs Retain:**

| Reset on Rebirth | Retained on Rebirth |
|---|---|
| `balance` → `"0"` | Locked inventory stacks (exact qty, lock & equipped flags) |
| Unlocked inventory stacks (incl. unlocked equipped) | `tickets` (whole Tix + earned) & `rebirth.fraction` |
| Standard upgrades (`click`, `luck`, `speed`, `slots`) → `0` | Permanent `multi` upgrade level |
| Q3 run (`qualified`, `discoveries`, `rarities`, `charges`) | Owned Gamepasses & Settings preferences |
| `lastReceipt` cleared | `rebirth.count` (incremented by `1`) |

---

## 5. Persistence Design (`DataStoreService`)

### 5.1 Schema v1 (Exact Fields)
Single primary DataStore: `DataStoreService:GetDataStore("CC_Player_v1")`. Key format: `u_<UserId>`.

```lua
-- Serialized JSON per player key
{
  v = 1,                           -- schema version (int)
  lock = {                         -- session lock
    jobId = game.JobId,            -- string ("" in Studio)
    acquiredAt = 1766194500,       -- os.time() UTC seconds
    expiresAt = 1766194800,        -- acquiredAt + 300 (5 min lease)
  },
  updatedAt = 1766194500,
  saveSeq = 12,                    -- monotonic counter

  wallet = {
    balance = "10000",             -- decimal string (exact)
    tickets = "0",                 -- decimal string (exact whole Tix)
    fraction = 0,                  -- int 0..999,999,999 (billionths of 1 Tix)
  },
  rebirth = { count = 0 },
  upgrades = { click = 0, luck = 0, speed = 0, slots = 0, multi = 1 },
  q3 = {
    qualified = false,
    discoveries = {},              -- compact array of int item IDs (max 1,949)
    rarities = {},                 -- compact array of int 1..7
    charges = 0,                   -- int 0..88
  },
  -- Keyed by tostring(localId). Unit value/name/rarity derived from server pool!
  inventory = {
    -- ["42"] = { q = 3, l = false, e = false, r = 17 }
  },
  equipped = {},                   -- array of vetted assetId strings
  settings = {
    skipAnimation = false, saleConfirm = true, tradeRequests = true,
    uiScale = 100, hudTransparency = 20, overheadRap = true,
    walletPosition = "Top center",
    masterVolume = 100, ambienceVolume = 100, uiVolume = 100, radiosVolume = 100,
    graphicsPreset = "Auto", shadows = true, particles = true,
    environmentEffects = true, reducedMotion = false,
    -- autoSell intentionally NOT persisted armed; defaults false on rejoin
    autoSellRarities = {}, autoSellMaxRap = 0,
  },
  -- Duplicate protection ledger (last 50 mutating requestIds, FIFO)
  recentRequests = {
    -- { id = "req_abc123", code = "OK", ts = 1766194500 }
  },
  -- Optional future DevProduct receipts (PurchaseId strings, last 100)
  receiptLedger = {},
}
```

### 5.2 Session Locking & Failure Policy
- **Load (`Players:GetPlayers()` + `PlayerAdded`):** Catch already-connected players with `task.spawn` before/after connecting `PlayerAdded` ([PlayerAdded guidance](https://create.roblox.com/docs/reference/engine/classes/Players#PlayerAdded)).
- **Acquire lock via `UpdateAsync`:**
  - If `old == nil`: initialize Schema v1 with our `lock`.
  - If `old.lock` exists and `old.lock.jobId ~= game.JobId` and `os.time() < old.lock.expiresAt`: return `nil` (abort write), wait and retry with exponential backoff (`1s, 2s, 4s, 8s`, jitter ±25%, max 5 attempts).
  - If lock expired (`os.time() >= old.lock.expiresAt`) or same `jobId` or unlocked (`old.lock == nil`): claim lock with new `expiresAt = os.time() + 300`.
- **Never reset on load failure:** If all retries fail or the JSON is corrupted/unknown future version (`old.v > SCHEMA_VERSION`), **do NOT write defaults**. Kick the player with `"Could not load your save safely. Please rejoin shortly."` (preferred fail-closed policy so economy cannot drift). Keep a secondary backup flag option (`READ_ONLY`) for graceful degradation when a live service warning occurs.
- **Note on `MemoryStoreService`:** Not required for v1. Pure `DataStoreService` `UpdateAsync` session locking avoids an extra dependency and handles single-server ownership reliably ([DataStore vs MemoryStore](https://create.roblox.com/docs/cloud-services/memory-stores)). Consider adding a MemoryStore TTL lock gate only if cross-server trading or rapid teleporting is added later.

### 5.3 Save Cadence, Leave & Shutdown
- **Autosave:** Every `90s` per player (staggered with random `0..30s` initial offset so players don't spike simultaneously). Refreshes `lock.expiresAt = os.time() + 300` while holding the lock.
- **Leave (`PlayerRemoving`):** Wait for any `inFlight` mutation to finish (up to 5s), then `UpdateAsync` to write final state and clear `lock = nil`. Only write if `old.lock.jobId == game.JobId` (never clobber another server's newer lock).
- **`game:BindToClose()`:** Roblox enforces a **30-second hard shutdown cap** ([DataModel:BindToClose](https://create.roblox.com/docs/reference/engine/classes/DataModel#BindToClose)). Spawn concurrent `task.spawn` threads for every remaining player, release locks, and wait until all finish or `27s` elapses. In Studio, skip or cap wait to `5s` only when `RunService:IsStudio()`.
- **Pre-check size:** Serialize with `HttpService:JSONEncode` inside `UpdateAsync` and assert `#encoded <= 4_194_304` (4 MB limit; [DataStore Limits](https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits)).

### 5.4 Migration & Rollback Strategy
- `MIGRATIONS = { [1] = function(data) ... data.v = 2; return data end, ... }`.
- On load, while `data.v < SCHEMA_VERSION`, first write a snapshot to backup DataStore `CC_Player_Backup` key `u_<UserId>_v<oldV>` before applying in-memory upgraders.
- On deserialization failure or validation error, refuse to overwrite primary key; alert server logs for manual rollback from `CC_Player_Backup`.

### 5.5 Size Bounds & Request Budget Math
- **Data size (worst case):**
  - `inventory`: max `1,949` distinct item IDs × ~`40` bytes JSON = ~`78 KB`.
  - `q3.discoveries`: max `1,949` ints × ~`5` bytes = ~`10 KB`.
  - `recentRequests` (50 entries) + `receiptLedger` (100 entries) = ~`12 KB`.
  - **Total worst-case profile ≈ `105 KB`** (~`2.5%` of the **4 MB** per-key limit). No sharding needed.
- **Request budgets ([DataStore limits](https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits)):**
  - `UpdateAsync` consumes **1 Read + 1 Write** budget unit and has a **~6s per-key cooldown**.
  - Check `DataStoreService:GetRequestBudgetForRequestType(Enum.DataStoreRequestType.UpdateAsync)` before non-urgent autosaves.
  - For **`N` players** on a server with `90s` autosave:
    - Steady-state saves: `0.67 * N` `UpdateAsync`/min.
    - Even at `N = 30` players: ~`20` `UpdateAsync`/min (well below typical `60 + N*10` scaling).
    - Worst-case `BindToClose` burst (`N = 30` simultaneous saves): `30` `UpdateAsync` calls in parallel, taking `1–3s` well inside the `30s` shutdown window.

---

## 6. Client Refactor Plan (`TicketDeckV4`, ~11k lines)

Minimal-diff strategy: keep all layout, styling, tweens, audio, and `OpeningMotion` intact; swap out direct state mutation for `NetClient` intent calls + server snapshot/delta binding.

### 6.1 What Moves / Becomes a Presenter

| Area in `11_TicketDeckV4.client.luau` | Action |
|---|---|
| Wallet `balance`, `tickets` (`:48-50`, `:956-965`, `:4179`) | Read-only mirror updated only by `StateSnapshot`/`StateDelta` |
| `Qty.quote` (`:3488-3515`) & `openingQuote` | Keep for live picker preview only; server validates on `OpenCase` |
| `Stack.roll`, `luckTiltWeights` (`:668-715`, `:3461-3481`) | **Delete from client** (hidden odds!) |
| `CCOfficialCopyCaseConfig`, `CCOfficialCopyData01..08` | **Delete from client**; replace with `CaseDisplayCatalog` |
| Open handler (`:4160-4200`) | Call `NetClient.openCase(caseId, qty)`; run `OpeningMotion` + `instantCue()` (fixed rarity `1..7` lookup) on receipt |
| `InventoryModel` (`:1650-1950`) | Becomes read-only cache hydrated from server; `sell`/`lock`/`equip` send remotes |
| `Upgrades` model (`:8827-8906`) | Presenter reading server levels + `UpgradeCatalog` formulas for display |
| `Rebirth` (`:393-520`, `:9475-9520`) | Calls `RebirthQuote` when modal opens, `RebirthCommit{quoteVersion}` on confirm |
| `q3TapOutcome` / `q3RecordOpening` (`:614-795`) | Delete mutators; HUD reads `q3` state from server snapshot/delta |
| `Settings` (`:200-345`) | Keep local immediate UI preview; send `SetSetting` (debounced) to persist |
| `CCLocalEarnedSwordpack` (`:5027-5131`) | Remove local torso attach once `EquipService` ships (RC6) |

### 6.2 Incremental Promotion Order
- **RC2a (Server Core + Flag):** Add `ReplicatedStorage/Shared/*`, `ServerScriptService/Config/*`, and `ServerScriptService/Services/*` (with in-memory `PlayerDataService` mock adapter behind `USE_DATASTORE = false`). Client unchanged; flag `USE_SERVER_ECONOMY = false` so builds remain green.
- **RC2b (Client Switch):** Refactor `TicketDeckV4` per §6.1, remove odds/pools from client, enable `USE_SERVER_ECONOMY = true`. Verify in `rbx-headless` + Studio `Players=2`.
- **RC3 (Persistence):** Flip `USE_DATASTORE = true` in `PlayerDataService` with `UpdateAsync` session locking, retries, autosave, `BindToClose`, migrations, and backup keys. Verify in a private hosted test universe.

---

## 7. Test Plan

### 7.1 `rbx-headless` Pure-Module & Logic Tests (deterministic seeds)
Run with `--jobs 2` against `--empty` or detached test fixtures; every check pairs a **positive** and a **failing control**:
- **`RebirthArith`:** `999,999,999` → ineligible; `1B + 500M` → `earned=1, nextFraction=500M`; carry `500M + 500M` → `+1` whole Tix, `fraction=0`; `spendTix(1, 500M, 2)` fails; `spendTix(1, 500M, 1)` retains `500M`; decimal strings `> 2^53 - 1`.
- **`QtyQuote`:** valid `2500 × 2`, `MAX` cap under balance, `shortfall`, `limit` (`> multiLevel`), `quantity` (`1.5`, `0`, `""`, `"NaN"`, `"-1"`, `math.huge`), overflow (`MAX_SAFE - 1 + 3`).
- **`ClickFormula` & `Q3Credits`:** rank `<= 20` bonus `0`; rank `> 20` quadratic bonus; qualification gate (`30` discoveries + `3` rarities); charge cap `88`; Multi-Open ignores qty for credit.
- **`LootRng`:** `luck=0` matches ticket totals (`7,756,200`); `luck=100` shifts mass strictly to higher tiers; `instantCue` rarity lookup safe across all `1,949` item IDs.
- **`SettingsSchema`:** `skipAnimation=true` without `skipOwned` rejected (`gamepass-required`); `autoSell=true` without threshold/rarities rejected; filter change disarms `autoSell`.
- **Simulated `NetRouter` / `PlayerDataService`:** duplicate `requestId` returns cached receipt; concurrent single-flight returns `BUSY`; locked-item sell rejected; stale `quoteVersion` rejected; rate-limit burst dropped; `UpdateAsync` lock conflict retries & never resets on load error; Schema v1 JSON size assertion `< 200 KB` at max 1,949 stacks.

### 7.2 Studio Multi-Client Test (`Players = 2`)
- Independent wallets, inventories, upgrades, and Q3 charges between Player 1 and Player 2.
- Verify `CaseConfig` and `RewardPools` are **absent** from client `ReplicatedStorage` / `PlayerScripts`.
- Test concurrent `OpenCase` / `Sell` / `BuyUpgrade` / `RebirthCommit`, `OpenAgain` fallback to picker when short on funds, and Skip Animation immediate reveal.
- Confirm client cannot spoof prices/odds via injected remote payloads.

### 7.3 Hosted Private Test Universe (requires owner test Universe ID)
- Real `DataStoreService` save/rejoin, teleport/crash lock expiry, `BindToClose` shutdown flush, and corrupted-record fail-closed kick.
- Real `MarketplaceService:UserOwnsGamePassAsync` + `PromptGamePassPurchaseFinished` and `PolicyService:GetPolicyInfoForPlayerAsync` (`ArePaidRandomItemsRestricted`) with Studio Player Emulator.
- Real mobile/desktop latency check and multi-player soak before RC4+ / launch.

---

## 8. Official Roblox Documentation References
- Data Stores & Error Codes / Limits (4 MB, budgets, `UpdateAsync`): https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits
- DataModel:BindToClose (30s limit): https://create.roblox.com/docs/reference/engine/classes/DataModel#BindToClose
- Memory Stores (vs DataStores): https://create.roblox.com/docs/cloud-services/memory-stores
- Remote Events & Security: https://create.roblox.com/docs/scripting/events/remote
- Server Authority (physics/rollback netcode, not used here): https://create.roblox.com/docs/physics/server-authority
- RunService:BindToSimulation: https://create.roblox.com/docs/reference/engine/classes/RunService#BindToSimulation
- Players.PlayerAdded: https://create.roblox.com/docs/reference/engine/classes/Players#PlayerAdded
- MarketplaceService Passes: https://create.roblox.com/docs/production/monetization/passes
- PolicyService: https://create.roblox.com/docs/reference/engine/classes/PolicyService#GetPolicyInfoForPlayerAsync
