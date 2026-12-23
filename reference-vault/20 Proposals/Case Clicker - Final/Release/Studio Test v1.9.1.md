# Studio Test Report — Case Clicker Final v1.9.1

- **Test copy:** `/private/tmp/cc-studio-test/Case Clicker - Final v1.9.1 test copy.rbxlx`
- **SHA-256 (before):** `154b53bbf2adfb36c0d870a5a4457db9791152e166144a157379a5b75b0e66f5`
- **SHA-256 (after):** `154b53bbf2adfb36c0d870a5a4457db9791152e166144a157379a5b75b0e66f5` (unchanged)
- **Mode:** Official Roblox Studio Play Solo (no code edits, `save_place` never called)
- **Viewport:** `1223 × 588`
- **Boot screenshot:** [v1.9.1-boot.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v1.9.1-boot.jpg)
- **Overall result:** **FAIL (P0 boot blocker in client presenter `TicketDeckV4`)**

## Critical Bug Found (P0 — Client Fails to Boot)

- **File/Script:** `StarterPlayer/StarterPlayerScripts/TicketDeckV4`
- **Lines:** `7`, `592`, `595`
- **Root cause:**
  - Line 7 binds `local RS=game:GetService("RunService")`
  - Line 592 calls `local NetShared = RS:WaitForChild("Shared")`
  - Line 595 calls `local RemotesFolder = RS:WaitForChild(NetProtocol.REMOTES_FOLDER)`
  - Every other `RS:`/`RS.` call in `TicketDeckV4` (lines 1006, 2499, 2646, 2669, 3378, 3485, 3863, 3867, 5129, 5142, 5504, 8870) correctly expects `RunService` (`RS:IsStudio()`, `RS.RenderStepped`).
- **Expected:** `NetShared` and `RemotesFolder` resolve from `game:GetService("ReplicatedStorage")` so the client presenter connects to `ReplicatedStorage/Remotes` and builds the UI.
- **Actual:** `TicketDeckV4` yields indefinitely on `Run Service:WaitForChild("Shared")`. No HUD, dock, wallet, Cases, Inventory, Shop, Rebirth, Upgrades, Settings, ReconnectToast, or Studio saving-off banner ever renders (only the 3D world, avatar, and `TicketDeckLiveCatalogueL9` button render).
- **Exact fix needed (not applied in this read-only test):** Replace `RS` on lines 592 and 595 with `game:GetService("ReplicatedStorage")` (e.g. a dedicated local `RepS`).

## Secondary Finding

- `ReplicatedStorage:GetAttribute("ServerAuthorityActive")` is **`nil`** (not `true` as expected by the v1.7.4 test script; only `ServerAuthority = true` is set). `Bootstrap` never sets `ServerAuthorityActive`.

## Exact Console Output (Play Solo)

```text
[PlayerData] event=studio_memory_fallback notice=Saving is off in this test session
[PlayerData] event=load_new saveSeq=1 schemaVersion=1
Infinite yield possible on 'Run Service:WaitForChild("Shared")'
Stack Begin
Script 'Players.p1lr.PlayerScripts.TicketDeckV4', Line 592
Stack End
```

No other errors or warnings were logged during Play.

## Check-by-Check Results

Because `TicketDeckV4` hangs at line 592, **all UI/visual/mobile/animation checks are BLOCKED**. Server-side protocol behavior was probed directly from Client via `ReplicatedStorage.Remotes` (no scripts edited):

| # | Check | Status | Evidence |
|---|---|---|---|
| 1 | Boot & start state | **FAIL** | Client hangs at `TicketDeckV4:592` (`Infinite yield possible on 'Run Service:WaitForChild("Shared")'`). Server start state via `RequestSnapshot` is valid: `wallet={balance:10000, tickets:0, fraction:0}`, `inventory={}`, `notice="Saving is off in this test session"`, `stateRev=1`. |
| 2 | Server authority & hidden odds | **PASS (with note)** | `ReplicatedStorage.ServerAuthority == true`. `ReplicatedStorage/Remotes` has **0 `RemoteFunctions`** and **15 `RemoteEvents`** (14 client events + `StateDelta`). Zero forbidden odds/pool modules (`CCOfficialCopy*`, `CaseConfig`, `RewardPools`, `Odds`, `CasePools`) in `ReplicatedStorage`, `StarterPlayer`, `StarterGui`. Note: `ServerAuthorityActive` attribute is `nil`. |
| 3 | Click income & Q3 boost | **PARTIAL (server PASS / UI BLOCKED)** | Firing `Remotes.Click` pushed `balance=10019` (+19) with `boosted`, `base`, `bonus`, `earned`, `charges` fields. UI click button unreachable due to boot hang. |
| 4 | Open Common qty 1, reel, reward, Open Again, double-tap | **PARTIAL (server PASS / UI BLOCKED)** | `OpenCase({caseId=1, qty=1})` debited `2500` (`10019 → 7519`), returned receipt `id=1`, `Gold Headphones` (`unitValue=7753`, `rarity=1`), and 8 display-only `reelStrip` decoys. Duplicate `requestId` returned `code="DUPLICATE_IGNORED"`. `qty=99` returned `LIMIT_EXCEEDED` (`"Quantity exceeds your Multi-Open limit."`). Rapid burst returned `RATE_LIMITED`. Reel animation, reward window, and Open Again UI blocked by boot hang. |
| 5 | Partial sell & lock protection | **PARTIAL / BLOCKED** | `SetLock(true)` and `SetLock(false)` returned `ok=true, code="OK"`. `Sell` with mismatched `quoteVersion` properly returned `STALE_QUOTE`. Full UI partial-sell & lock verification blocked by boot hang. |
| 6 | Upgrades (`speed` / `luck`) | **PARTIAL (server PASS / UI BLOCKED)** | `BuyUpgrade({kind="speed"})` succeeded (`ok=true, newLevel=1, cost=1000`; balance `7519 → 6519`, confirmed in snapshot). Opening duration UI reduction blocked by boot hang. |
| 7 | Rebirth (ineligible + eligible) | **PARTIAL (ineligible PASS / eligible BLOCKED)** | `RebirthQuote` returned `ok=true, code="OK"`; `RebirthCommit` while ineligible returned `ok=false, code="NOT_ELIGIBLE", msg="Need 1B eligible wealth to rebirth."`. Eligible ≥1B UI flow blocked by boot hang. |
| 8 | Text / visual checklist (v1.8) | **BLOCKED** | `TicketDeckV4` UI never builds due to line 592 hang. Only the 3D world and `TicketDeckLiveCatalogueL9` button render (see [v1.9.1-boot.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v1.9.1-boot.jpg)). |
| 9 | Mobile (portrait & landscape) | **BLOCKED** | Deferred until `TicketDeckV4:592/595` boot hang is fixed. |
| 10 | Watchdog / resync / 30 s Retry | **BLOCKED** | `ReconnectToast` never builds due to `TicketDeckV4:592` hang. Bonus check: `SetSetting({key="skipAnimation", value=true})` without pass returned `ok=false, code="GAMEPASS_REQUIRED"`. |

## Teardown Note

- `start_stop_play(is_start=false)` succeeded (`Game Stopped`).
- `close_place` timed out after 60 s waiting on **Studio's save prompt**. Per instructions, `save_place` was **never** called. The owner can dismiss the Save prompt ("Don't Save") to close the test copy.
- SHA-256 re-verified after stop: `154b53bbf2adfb36c0d870a5a4457db9791152e166144a157379a5b75b0e66f5` (exact match).
