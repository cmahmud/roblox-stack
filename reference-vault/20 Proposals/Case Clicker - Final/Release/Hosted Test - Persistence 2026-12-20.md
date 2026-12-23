# Hosted Test — Persistence (2026-12-20)

> **Scope note:** This test ran in **Roblox Studio Play** against the **real cloud DataStore** of the owner-approved private test experience (`Case Clicker (Private Test)`, Universe `10791243107`, Place `133744165255328`). It is **not** a live multi-server test.

- **Build:** Case Clicker `v2.0.3` (source SHA-256 `9fb1c6f84c33e14c9c07342f5e1b068053f17bce9ad13525311f41fb3ce8087d`)
- **Experience:** `Case Clicker (Private Test)` — Universe `10791243107`, Place `133744165255328` (`PRIVATE`)
- **DataStore:** `CC_Player_v1`, key `u_876031042`
- **Settings enabled by owner prior to run:** `Enable Studio Access to API Services`, `Allow Mesh / Image APIs`
- **Final Studio mode:** `Edit` (not saved locally, not published)

## Summary

| # | Test | Result | Evidence / Values |
|---|------|--------|-------------------|
| 0 | Bonus live lock-conflict check (initial Play overlapped an active session with `serverJobId` acquired at `1797745530`, `expiresAt=1797745830`) | **PASS** (observed) | Failed closed after 5 retries: `load_lock_conflict attempt=1..5`, `load_fail reason=LOCK_CONFLICT`, kick message `"Your data is currently open in another server. Please rejoin shortly."` Once that session exited, lock cleared cleanly (`sessionLock=nil`, `saveSeq=2`). |
| 1 | Probe store (`cc_probe:GetAsync("probe")`) + `EditableImage` / Upgrade artwork | **PASS** | `probeOk=true`, `probeVal="nil"`. Zero `EditableImage` / Upgrade artwork errors in console. `AssetService:CreateEditableImage({ Size = Vector2.new(8, 8) })` returned `ok=true` (immediately destroyed). |
| 2 | Load existing profile (Play #1) | **PASS** | Console: `[PlayerData] event=load_ok saveSeq=2 schemaVersion=1`. No `"Saving is off in this test session"` notice in console or `PlayerGui`. Lock acquired: `hasLock=true`, `gen=1`, `acquiredAt=1797745647`, `expiresAt=1797745947`. Baseline (not fresh; prior session had played): `balance="91"`, `tickets="0"`, `fraction=0`, `upgrades.speed=4`, pre-existing inventory stacks `100933389` (`q=1,r=5`) and `76692407` (`q=1,r=6`). |
| 3 | Mutate via normal remotes with fresh `requestId`s | **PASS** | Sent 128 `Click` events (`pst_click_0001`..`pst_click_0128`, +19 each: `91 -> 110 -> 2523`). Sent `OpenCase` (`caseId=1`, `qty=1`, `requestId="pst_open_0001"`, cost `2500`). Result: `ok=true`, `code="OK"`, balance `2523 -> 23`, won `"Egg of Space"` (`id=152980628`, `rarity=1`, `unitValue=1385`, `qty=1`, `receipt.id=7`). `StateDelta` errors: `0`. |
| 4 | Stop Play (`onPlayerRemoving` / `BindToClose` save & lock release) | **PASS** | Console: `bind_to_close_start timeoutSec=5 total=0`, `bind_to_close_done failed=0 saved=0 timedOut=false total=0`, `save_ok bytes=3080 releaseLock=true saveSeq=3`. Raw `GetAsync`: `hasLock=false`, `saveSeq=3`, `wallet.balance="23"`, 3 inventory stacks (`76692407`, `100933389`, `152980628`). |
| 5 | Reload Play #2 (verify persistence & clean lock reacquire) | **PASS** | Console: `[PlayerData] event=load_ok saveSeq=3 schemaVersion=1` (no stale-lock wait, no corruption quarantine). Client `RequestSnapshot` returned `wallet={balance=23, tickets=0, fraction=0}` and `lastReceipt.requestId="pst_open_0001"`. Server raw `GetAsync`: `hasLock=true`, `gen=1`, `acquiredAt=1797745708`, `expiresAt=1797746008`, `saveSeq=3`, 3 inventory stacks including `152980628` (`q=1,l=false,e=false,r=7`). On Stop Play: `save_ok bytes=3080 releaseLock=true saveSeq=4`. |
| 6 | Raw record inspection (`CC_Player_v1` / `u_876031042`) | **PASS** | `v=1`, `meta.schemaVersion=1`, `saveSeq=4`, `savedAt=1797745724`, `meta.sessionLock=nil` (`hasLock=false`), `wallet={balance="23", tickets="0", fraction=0}`, `rebirth={count=0}`, `upgrades={luck=0, speed=4, multi=1, slots=0, click=0}`, `equipped=[]`, `inventory={"76692407":{"q":1,"l":false,"e":false,"r":6},"100933389":{"q":1,"l":false,"e":false,"r":5},"152980628":{"q":1,"l":false,"e":false,"r":7}}`, `stats.receiptCounter=7`, `stats.lastReceipt={id=7, requestId="pst_open_0001", caseId=1, cost=2500, item="Egg of Space"}`, `processedRequestIdsCount=15`. |
| 7 | Console errors & warnings | **PASS** | Play #1, Play #2, and Stop Play: **0 errors, 0 warnings** (no `EditableImage`, no `StudioAccessToApisNotAllowed`, no `Saving is off`). Only the initial Play #0 overlapped an active server lock and logged expected `load_lock_conflict` (x5) + `load_fail reason=LOCK_CONFLICT`. |

## Minor Observations (Non-Blocking)

- `stats.totalClicks` and `stats.totalOpens` remained `0` in the saved record despite 128 clicks and 1 case open (`stats.receiptCounter` did increment to `7`). Worth confirming in a future code check whether those counters are intentionally unused or missing increments.
- `processedRequestIdsCount` was `15` after 128 clicks + 1 open (expected if only non-click/bounded endpoints or a compact window are persisted; `COMPACT_REQUEST_LIMIT=20` in `PlayerDataService`).
- Because `inventory` is a dictionary keyed by string `localId`, initial inspection with `#raw.inventory` showed `0`; checking keys directly showed the 3 stacks (`76692407`, `100933389`, `152980628`).
- `onPlayerRemoving` saved and released the lock before `BindToClose` ran, so `bind_to_close_start` reported `total=0` cleanly.

## Console Logs Captured

- **Play #0 (active external lock overlap):**
  - `[PlayerData] event=load_lock_conflict attempt=1..5`
  - `[PlayerData] event=load_fail reason=LOCK_CONFLICT`
  - `Server Kick Message: Your data is currently open in another server. Please rejoin shortly.; Metadata:`
- **Play #1:**
  - `[PlayerData] event=load_ok saveSeq=2 schemaVersion=1`
  - `[PlayerData] event=bind_to_close_start timeoutSec=5 total=0`
  - `[PlayerData] event=bind_to_close_done failed=0 saved=0 timedOut=false total=0`
  - `[PlayerData] event=save_ok bytes=3080 releaseLock=true saveSeq=3`
- **Play #2:**
  - `[PlayerData] event=load_ok saveSeq=3 schemaVersion=1`
  - `[PlayerData] event=bind_to_close_start timeoutSec=5 total=0`
  - `[PlayerData] event=bind_to_close_done failed=0 saved=0 timedOut=false total=0`
  - `[PlayerData] event=save_ok bytes=3080 releaseLock=true saveSeq=4`

## Screenshots

- [persist-1-loaded.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/persist-1-loaded.jpg)
- [persist-2-mutated.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/persist-2-mutated.jpg)
- [persist-3-reloaded.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/persist-3-reloaded.jpg)

## Not Done (Per Hard Limits)

- No publish, visibility change, passes, sales, uploads, or QA grant hooks.
- Place not saved locally; canonical file and other experiences untouched.
- No live multi-server test performed (still required before launch).
