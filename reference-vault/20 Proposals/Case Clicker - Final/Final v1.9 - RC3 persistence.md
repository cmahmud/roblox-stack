# Final v1.9 — RC3 Persistence

- **Baseline backup:** `Backups/Final v1.8 - verified before RC3.rbxlx` (`SHA-256: 02e916e890d0e9c368d2d93da70b22f3063a48dc37c37cfec949a732896c3dfd`)
- **Canonical build:** `Studio Test Build/Case Clicker - Final.rbxlx` (`SHA-256: 9633326420b304cdb58ebb4004fd4ab214035231436c3d00f5f225de732d3e81`)
- **Builder:** `Evidence/build_rc3_v19.py` (CDATA-only patches + new `DataStoreAdapter` ModuleScript)
- **Diff:** `Evidence/v1.8-to-v1.9-RC3.diff` (50,720 bytes)
- **Extracted sources:** `Evidence/place_sources.luau` (31 modules)
- **Build mode:** Offline only; Roblox Studio untouched; no network, no publishing, no real DataStore/universe accessed.

## Changes

1. **`ServerScriptService/Services/DataStoreAdapter` (new ModuleScript)**
   - `DataStoreAdapter.newReal(opts)` wrapping `DataStoreService:GetDataStore(storeName)` (`GetAsync`, `SetAsync`, `UpdateAsync`, `GetRequestBudgetForRequestType`).
   - `DataStoreAdapter.newMemory(opts)` deterministic in-memory fake store with deep-copy isolation, shared backing table support, fault injection hooks, backup failure hook, and budget override.
2. **`ReplicatedStorage/Shared/Protocol`**
   - Added `Codes.STACK_LIMIT_EXCEEDED` / `Messages.STACK_LIMIT_EXCEEDED = "Inventory stack limit reached."`.
   - Added persistence constants: `DATASTORE_NAME = "CC_Player_v1"`, `TEST_DATASTORE_NAME = "CC_Player_Test_v1"`, `USE_DATASTORE_DEFAULT = true`, `LOCK_LEASE_SECONDS = 300`, `AUTOSAVE_INTERVAL_SECONDS = 90`, `SAVE_MAX_BYTES = 3500000`, `MAX_INVENTORY_STACKS = 1949`.
3. **`ServerScriptService/Services/InventoryService`**
   - Enforces distinct inventory stack cap (`maxStacks`, default `1949`) when inserting new stacks, returning `STACK_LIMIT_EXCEEDED` while still allowing increments to existing stacks.
4. **`ServerScriptService/Services/PlayerDataService`**
   - **Schema v1:** `v`, `meta { schemaVersion, savedAt, sessionLock { jobId, placeId, acquiredAt, expiresAt } }`, `updatedAt`, `saveSeq`, `wallet { balance (decimal string), tickets (decimal string), fraction (0..999,999,999) }`, `rebirth { count }`, `upgrades { click, luck, speed, slots, multi }`, `q3 { qualified, discoveries, rarities, charges }`, `inventory` (`[tostring(localId)] = { q, l, e, r }`), `equipped`, `settings` (`autoSell` always disarmed on rejoin), bounded `processedRequestIds` (FIFO, max 50), bounded `receiptLedger` (FIFO, max 100), `stats { totalClicks, totalOpens, totalSales, receiptCounter, lastReceipt }`.
   - **Session locking & fail-closed load:** `UpdateAsync` with 300 s lease (renewed on autosave). Live lock held by another `jobId` retries with exponential backoff + jitter and kicks with a clear message. Expired lock takeover is allowed and logged. Load errors never create/reset data; player is kicked with `"Couldn't load your data, please rejoin."`. New-player defaults (`10,000` Case-Bux, `0` Tix, empty inventory) apply only when key is `nil`.
   - **Saving:** Dirty tracking (`dirty` flag + `stateRev ~= lastSavedStateRev`), staggered ~90 s autosave, `PlayerRemoving` flush with lock release, `BindToClose` parallel flush (`27s` hosted / `5s` Studio budget), save retries with lock-ownership check inside `UpdateAsync`, and `GetRequestBudgetForRequestType` throttling for non-urgent autosaves. Never saves unloaded/failed/readOnly profiles.
   - **Migration framework:** Version-keyed upgrader registry (includes built-in `0 -> 1`). Backs up raw previous record to `"<key>_bak_v<N>"` before migrating; aborts cleanly if backup or migration fails. Future versions (`> SCHEMA_VERSION`) are rejected without overwriting.
   - **Duplicate protection:** `processedRequestIds` persists across save/load and rebuilds `recentById` on load so replayed `requestId`s after rejoin return `DUPLICATE_IGNORED` without double debit/grant/sale.
   - **Size guard:** JSON-encodes before write; compacts bounded request/receipt logs if `> 3,500,000` bytes; refuses save with `SIZE_EXCEEDED` if still oversized without overwriting previous good data.
   - **Observability:** Structured `[PlayerData] event=...` logs for load/save failures, lock conflicts/takeovers, migrations, budget deferrals, compaction/size errors, `BindToClose`, and Studio fallback — no PII beyond `userId`.
5. **`ServerScriptService/Services/Bootstrap`**
   - `USE_DATASTORE` defaults `true` in hosted places.
   - In Studio, `pcall`s a DataStore read (`__cc_api_probe__`); if API access is unavailable, falls back to `DataStoreAdapter.newMemory` and sends a one-time `"Saving is off in this test session"` notice (Studio only, never hosted).
   - `onPlayerAdded` calls `loadAsync` and kicks on failure; `onPlayerRemoving` calls `unloadAndSaveAsync`; Heartbeat runs staggered `autosaveTick`; `game:BindToClose` runs `flushAllAsync`.
6. **`StarterPlayer/StarterPlayerScripts/TicketDeckV4`**
   - Displays one-time `msg.notice` via the existing `ReconnectToast` banner (no Retry button) for 8 seconds when supplied by the server.

## Verification Results

- **`rbx-headless -p "Studio Test Build/Case Clicker - Final.rbxlx" --check`:** PASS (`Compiled 87 scripts`)
- **Bug caught & fixed during testing:** `releaseLock and nil or self:_buildSessionLock(now)` in `saveAsync` evaluated to the lock table instead of `nil` due to Lua `and/or` semantics; replaced with an explicit `if not releaseLock then`.
- **Headless suites (`--empty --jobs 2`):**
  - `rc1_instantcue_test.luau`: PASS (13 ms)
  - `rc2a_pure_modules_test.luau`: PASS (17 ms)
  - `rc2a_server_core_test.luau`: PASS (20 ms)
  - `rc2a_bootstrap_test.luau`: PASS (32 ms)
  - `rc2b_presenter_protocol_test.luau`: PASS (20 ms)
  - `rc2b_state_stream_test.luau`: PASS (98 ms)
  - `rc3_persistence_test.luau`: PASS (23 ms) — covers first-join defaults, full field round trip incl. exact fractional Tix, load failure kick + failing control, live lock conflict, expired lock takeover, concurrent write rejection (`LOCK_LOST`), `BindToClose` flush, `v0 -> v1` migration + backup + backup-failure abort, future version rejection, replayed `requestId` ignored after rejoin, size guard compaction + refuse-on-overflow, inventory stack cap, budget-aware autosave + dirty tracking, Studio-only saving-off notice gating, and PII-free structured logs.
- **`luau-lsp analyze` (`Unknown global` delta vs v1.8):**
  - `DataStoreAdapter`: `0 -> 1`, delta `{'Enum': 1}`
  - `Protocol`: `0 -> 0`, delta `{}`
  - `InventoryService`: `0 -> 0`, delta `{}`
  - `PlayerDataService`: `0 -> 1`, delta `{'warn': 1}`
  - `Bootstrap`: `11 -> 18`, delta `{'game': 5, 'task': 2}`
  - `TicketDeckV4`: `665 -> 666`, delta `{'task': 1}`
  - **Result:** 0 new non-Roblox `Unknown global` diagnostics.

## Hosted Private Test-Universe Test Plan

### Owner approvals required before running
1. **Private test universe ID** (separate from any production universe; configure `TEST_DATASTORE_NAME = "CC_Player_Test_v1"`).
2. **Enable Studio Access to API Services** on that private test universe (Game Settings → Security) if testing Studio-to-DataStore reads/writes.
3. **Publish permission** to upload `Case Clicker - Final.rbxlx` to the private test universe only (never production/public).

### Manual verification steps in the private test universe
1. **Studio without API access:** Play solo in local Studio → verify one-time `"Saving is off in this test session"` banner appears, gameplay works in-memory, and server output logs `studio_memory_fallback`.
2. **Studio with API access (test universe):** Open cases, earn Case-Bux/fractional Tix, lock an item, change a setting, leave, rejoin → verify exact persistence and absence of the saving-off banner.
3. **Two-server live lock test:** Join server A, teleport/join server B immediately or simulate live lock in `CC_Player_Test_v1` → verify server B retries and kicks with the lock-conflict message without overwriting server A.
4. **Expired lock takeover:** Write an expired `sessionLock` record in test store, join → verify server claims lock and preserves data.
5. **Migration + backup:** Seed a v0 record under `u_<TestUserId>`, join → verify `u_<TestUserId>_bak_v0` is created before migration and migrated v1 profile loads cleanly.
6. **Future version fail-closed:** Seed `v = 99`, join → verify player is kicked with the future-version message and the record is untouched.
7. **Shutdown flush:** Shut down a hosted test server with 2+ players after dirty mutations → verify `bind_to_close_done` logs `saved == total`, `timedOut == false`, and `sessionLock == nil` after rejoin.
8. **Request budget observation:** Monitor `GetRequestBudgetForRequestType` / Creator Dashboard DataStore throttling metrics across 90 s autosave cycles.

## v1.9.1 — RC3 Review Fixes

- **Baseline backup:** `Backups/Final v1.9 - verified before RC3 fixes.rbxlx` (`SHA-256: 9633326420b304cdb58ebb4004fd4ab214035231436c3d00f5f225de732d3e81`)
- **Canonical build:** `Studio Test Build/Case Clicker - Final.rbxlx` (`SHA-256: 154b53bbf2adfb36c0d870a5a4457db9791152e166144a157379a5b75b0e66f5`)
- **Builder:** `Evidence/build_rc3_v191.py` (CDATA-only patches to `DataStoreAdapter`, `PlayerDataService`, `Bootstrap`)
- **Diff:** `Evidence/v1.9-to-v1.9.1-RC3 fixes.diff` (68,194 bytes)
- **Verification:** `rbx-headless -p ... --check` PASS (87 scripts compiled); 7/7 suites PASS (`--empty --jobs 2`): `rc1`, `rc2a_pure_modules`, `rc2a_server_core`, `rc2a_bootstrap`, `rc2b_presenter_protocol`, `rc2b_state_stream`, `rc3_persistence`; `luau-lsp analyze` delta `{}` on all 3 scripts (0 new non-Roblox `Unknown global`).
- **Harness alignment:** Older unit tests (`rc2a_server_core_test`, `rc2a_bootstrap_test`, `rc2b_presenter_protocol_test`, `rc2b_state_stream_test`) explicitly set `isStudio = true` / `RunService.IsStudio() -> true` and fake `player.Parent` so hosted fail-closed behavior and departure checks remain strictly enforced.

| Finding | Fix | Test (`Evidence/rc3_persistence_test.luau`) |
| --- | --- | --- |
| **P1 Stale saves overwrite newer sessions** (1190–1198) | Unique per-load session token (`HttpService:GenerateGUID(false)` via `generateGuid` fallback) + monotonic `lockGen` stored in `meta.sessionLock` (`jobId`, `token`, `gen`, `serverJobId`). Every save/renew/release `UpdateAsync` requires positive ownership (`old` table, matching `jobId`/`token`/`gen`); absent or mismatched lock cancels (`return nil`), marks `lockLost`/`readOnly`/`autosaveStopped`, invokes `onLockLost` kick hook (`Bootstrap` kicks with `KICK_LOCK_LOST`). | Test 16 (+ failing control for absent lock, same-`JobId` unique tokens, `autosaveTick` skip, kick callback). |
| **P1 Corrupt records reset progress** (405–415, 760–763, 802–809, 973–979) | `detectSchemaVersion` checks ALL version fields (`v`, `meta.schemaVersion`, `schemaVersion`) for consistency and valid integer range; `validateV0Record` and `validateV1Record` validate types, ranges, wallet/rebirth/upgrades/q3/inventory rows/equipped/settings before claiming lock or writing. Invalid records return `nil` (no write, no defaults), quarantine raw record via create-if-absent `UpdateAsync` to `<key>_quarantine_<tag>`, log sanitized `load_corrupt`, kick with `KICK_CORRUPT_DATA`/`KICK_FUTURE_VERSION`. `deserializeProfile` asserts validity. | Test 17 (8 corrupt/mismatch fixtures + failing control for `v=99` masked by `meta.schemaVersion=1`). |
| **P1 Migration overwrites intervening commits** (983–1004) | Zero-yield backup-then-migrate pattern: Phase 1 reads raw v0 returning `nil` (`BACKUP_REQUIRED`); Phase 2 writes `<key>_bak_v<N>` via create-if-absent `UpdateAsync`; Phase 3 migrates `deepCopy(old)` purely and idempotently inside the same `UpdateAsync` callback as lock acquisition, re-validates migrated v1 with `validateV1Record`, and attaches `sessionLock` atomically. | Test 18 (concurrent v0 update between Phase 1 and Phase 3 preserves fresh `99999`, backup retains `77777`, failing control). |
| **P1 Dirty mutations disappear during saves** (1177–1208) | Added `dirtyRev` (bumped in `markDirty`/`touchQuoteVersion`/`recordRequest`). Capture `serializedStateRev` and `serializedDirtyRev` at serialization; on save success clear `dirty` only if current revisions equal serialized revisions, otherwise keep `dirty = true` and set `nextAutosaveAt = now` for immediate follow-up save. | Test 19 (in-flight mutation during `onBeforeUpdate` keeps `isDirty == true` and `lastSavedStateRev == 1`; follow-up `autosaveTick` persists `44444` and clears dirty). |
| **P1 Hosted init can silently disable saving** (917–918, 1492–1517) | `Bootstrap` wraps `DataStoreService` and `DataStoreAdapter.newReal` in `pcall`; on hosted servers (`not isStudio`), any init failure sets `persistenceUnavailable = true` (no memory fallback). `PlayerDataService:loadAsync` and `load` fail closed (`SERVICE_UNAVAILABLE`, `KICK_SERVICE_UNAVAILABLE`) unless `isStudio == true`. | Test 20 (hosted `nil` adapter fails closed on both `loadAsync` and `load`; Studio-only memory fallback allowed). |
| **P2 Departed players acquire orphaned profiles** (1072–1074, 1560–1579) | Added `beginJoin` / `cancelJoin` / `isJoinActive` per-join generation tokens; `Bootstrap` passes `joinGen` and `isPlayerStillPresent` and calls `cancelJoin` in `onPlayerRemoving`. `loadAsync` checks departure before each attempt and after `UpdateAsync`; on post-acquire departure it discards the profile without registering for autosave and calls `_releaseOrphanLockAsync` (positive-ownership release only). | Test 21 (delayed departure, pre-acquire cancel, post-acquire orphan lock release, and stolen-lock preservation). |
| **P2 Fake adapter models UpdateAsync faithfully** (132–156) | `DataStoreAdapter.newMemory` tracks per-key `_versions`, retries `transformFn` up to `maxUpdateRetries` when stored data changes before commit (`onTransformAttempt` / `onBeforeCommit`), cancels on `nil`, supports `delaySeconds`/`onDelay`, `throttleCount`/`throttleErrorMessage`, and reports `calls.updateAttempts`. | Test 22 (3-attempt contention retry with mutated values, `nil` cancel, throttle error). |
| **P3 Logs expose identifiers** (378–396, 922, 1048–1052) | Removed routine `load_start` log; redacted `userId`, `key`, `backupKey`, `quarantineKey`, `jobId`, `holderJobId`, `serverJobId`, `token`, `sessionToken` in `sanitizeLogFields`/`formatLogFields`; sanitized error strings (`sanitizeError`) scrub keys, GUIDs, `jobId=`, URLs, and 5+ digit IDs. | Test 15 & Test 23 (zero identifier fields, zero unredacted IDs/keys/GUIDs in `reason`). |

## v1.9.2 — RC3 Final Review Fixes (Offline Patch)

- **Backup:** `Backups/Final v1.9.1 - verified before final RC3 fixes.rbxlx` (`154b53bbf2adfb36c0d870a5a4457db9791152e166144a157379a5b75b0e66f5`)
- **Patcher:** `Evidence/build_rc3_v192.py` (CDATA-only on `PlayerDataService` and `Bootstrap`)
- **Diff:** `Evidence/v1.9.1-to-v1.9.2-RC3 final fixes.diff` (23,227 bytes)
- **Canonical SHA-256:** `92fb688bf7648cad7095abfc745915e676b0d74b6993795ca104094e03d0e18a`
- **Verification:** `rbx-headless -p <staged.rbxlx> --check` PASS (`Compiled 87 scripts`); 7/7 suites PASS (`--empty --jobs 2`, 185 ms); `luau-lsp analyze` new-diagnostic delta `{}` on both `PlayerDataService` and `Bootstrap`.

| Finding | Fix | Test (`Evidence/rc3_persistence_test.luau`) |
| --- | --- | --- |
| **P1 Rapid rejoin reuses a departing profile** (`place_sources.luau` 6733–6735, 7197–7210) | Keyed in-memory profiles by `(userId, joinGen:lockToken)` (`_profiles[userId][entryKey]`, `_activeGen[userId]`, `_unloading[userId][entryKey]`). `unloadAndSaveAsync` marks `unloading = true`, stops autosave, detaches `_activeGen[userId]` before yielding, passes `profile = profile` to `saveAsync`, and removes only its own `entryKey`. `loadAsync` waits (bounded by `UNLOAD_WAIT_SECONDS = 5`, polling `UNLOAD_WAIT_POLL_SECONDS = 0.05`; timeout fails closed with `LOCK_CONFLICT`) for any unloading entry to finish before checking active cache by matching `joinGen`. `Bootstrap` tracks `playerJoinGen[player]` so `onPlayerRemoving` cancels/unloads only the departing player's generation. | Test 24 (delayed unload paused mid-`UpdateAsync`, departing profile hidden during unload, rapid rejoin waits and loads fresh `77777` with distinct `joinGen`/`lockToken`, old unload preserves new profile, stale `gen1` unload returns `NOT_LOADED`, bounded timeout fails closed). |
| **P1 Oversized decimal values silently reset** (`place_sources.luau` 5682–5702, 5764–5776, 6603–6605) | Added `MAX_SAFE = 9007199254740991`, `MAX_SAFE_STR = "9007199254740991"`, `MAX_RAW_DECIMAL_LEN = 32`, `parseStrictWholeDecimal`, and `requireWholeDecimal`; removed permissive `parseWholeDecimal`. `isNonNegInt`, `isPosInt`, `isNonNegWholeValue`, and `isPosWholeValue` strictly enforce safe-integer range and digit limits before claiming the lock. `validateV0Record` validates nested `wallet`/`rebirth` numeric fields; `validateV1Record` also validates optional `row.v`. `builtInMigration0To1` and `deserializeProfile` assert strict validity and never substitute defaults for present-but-invalid numeric fields. | Test 25 (400-digit `tickets`, Case-Bux `9007199254740992`, `"9007199254740993"`, and `1e20` rejected as `CORRUPT_DATA`, original record untouched, lock not claimed, quarantined, `deserializeProfile` throws; `MAX_SAFE` boundary accepted). |
| **P3 Error redaction misses short identifiers** (`place_sources.luau` 5779–5794) | Expanded `sanitizeError` to redact any `key=value` / `key: value` where key matches `user`, `uid`, `id`, `token`, `key`, `session`, or `job` (case-insensitive substring), plus URLs, `u_*` keys, GUIDs, and any remaining digit run `>= 4` (preserving 3-digit HTTP codes like `502`). | Test 26 (`userId=1234`, `token=abc123`, `uid=42`, `id=9`, `key=k7`, `Session: s_9`, `JOB: j-99`, `4321`, and GUID redacted; `502` preserved). |
