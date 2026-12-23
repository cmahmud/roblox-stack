# Studio Test v1.9.3

- **Date:** 2026-12-19
- **Canonical SHA-256:** `b9a25f3f3f4c55fa051aa8039a592b5624d7084e60a5921a62461fa3d8bf018a`
- **Test copy:** `/private/tmp/cc-studio-test/Case Clicker - Final v1.9.3 test copy.rbxlx` (SHA verified identical before and after test)
- **Screenshot:** [v1.9.3-boot.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v1.9.3-boot.jpg)

## Exact Console Output (Play Solo)

```text
[PlayerData] event=studio_memory_fallback notice=Saving is off in this test session
[PlayerData] event=load_new saveSeq=1 schemaVersion=1
Unable to assign property Font. EnumItem, number, or string expected, got nil
Stack Begin
Script 'Players.p1lr.PlayerScripts.TicketDeckV4', Line 71 - function label
Script 'Players.p1lr.PlayerScripts.TicketDeckV4', Line 11131
Stack End
```

No `RunService:WaitForChild("Shared")` yield occurred — the v1.9.2 P0 hang is resolved.

## New P0 Bug Found in Studio

- **Location:** `TicketDeckV4:11131` and `TicketDeckV4:11137` (inside `ReconnectToast` setup)
- **Error:** `Unable to assign property Font. EnumItem, number, or string expected, got nil`
- **Cause:** `fonts` table at line 19 defines only `{body, bold, head, number}`. Both lines pass `"ui"` as `selectedFont` to `label(...)`.
- **Steps to reproduce:** Open v1.9.3 test copy in Roblox Studio and start Play Solo.
- **Impact:** Script aborts at line 11131 before `StateDelta` / server-stream listeners connect (line 11149+) and before `sf:SetAttribute("ServerAuthorityActive", true)` (line 11255). UI renders visually (`Ready = true` at line 11121), but cannot receive server updates or drive interactive flows.
- **Audit:** Scanned all `label(...)` calls in `TicketDeckV4` — **only** lines 11131 and 11137 pass an invalid font key (`"ui"`).
- **Recommended fix (next build v1.9.4):** Change `"ui"` to `"body"` (or `"bold"`) on lines 11131 and 11137, and add a static lint check for valid `label(...)` font keys.

## Check-by-Check Results

| # | Check | Status | Evidence |
|---|---|---|---|
| 1 | Boot & start state | **FAIL (new P0 at line 11131)** | v1.9.2 hang fixed; UI renders (`Ready_SG=true`, 7-button dock, wallet `10,000` / `0`, Discoveries `0/30`). Crashes at `TicketDeckV4:11131` (`fonts["ui"] == nil`), leaving `ServerAuthorityActive_SG=nil` and `StateDelta` unbound. Server `RequestSnapshot` returned `notice="Saving is off in this test session"`. |
| 2 | Server authority & hidden odds | **PASS** | `ReplicatedStorage.ServerAuthority == true`, `0 RemoteFunctions`, `15 RemoteEvents`, 0 forbidden odds/pool modules (`CCOfficialCopy*`, `CaseConfig`, `RewardPools`, `Odds`, `CasePools`) in `ReplicatedStorage`/`StarterPlayer`/`StarterGui`. |
| 3 | Click income & Q3 boost | **PARTIAL (server PASS / UI BLOCKED)** | `Remotes.Click` pushed `{balance, base, bonus, boosted, charges, earned, msgType, quoteVersion, stateRev}` (`10000 → 10019`). UI button blocked by line 11131 abort. |
| 4 | Open Common qty 1, reel, reward, Open Again, double-tap | **PARTIAL (server PASS / UI BLOCKED)** | `Remotes.OpenCase({caseId=1, qty=1})` succeeded (`-2500`, returned `ack`, `balance`, `invRow`, `lastReceipt`, `receipt`, `reelStrip`, `stateRev`). UI reel/reward/Open Again blocked by line 11131 abort. |
| 5 | Partial sell & lock protection | **BLOCKED** | Interactive UI blocked by line 11131 abort. |
| 6 | Upgrades (`speed` / `luck`) | **PARTIAL (server PASS / UI BLOCKED)** | `Remotes.BuyUpgrade({kind="speed"})` succeeded (`10019 → 7519 → 6519` across open+upgrade, confirmed in subsequent `RequestSnapshot` at `stateRev=10`). UI reduction blocked by line 11131 abort. |
| 7 | Rebirth (ineligible + eligible) | **BLOCKED** | Interactive UI blocked by line 11131 abort. |
| 8 | Text / visual checklist (v1.8) | **PARTIAL PASS** | Screenshot [v1.9.3-boot.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v1.9.3-boot.jpg) shows clean 7-button dock (`CLICK FOR CASE-BUX`, `CASES`, `INVENTORY`, `SHOP`, `REBIRTH`, `UPGRADES`, `SETTINGS`), Trade/Market hidden, wallet `10,000` / `0`, `@p1lr / 0 VALUE`, no dev labels on boot HUD. Modal text checks blocked by line 11131 abort. |
| 9 | Mobile (portrait & landscape) | **BLOCKED** | Deferred until `TicketDeckV4:11131, 11137` font crash is fixed. |
| 10 | Watchdog / resync / 30 s Retry | **BLOCKED** | `ReconnectToast` frame exists (`vis=false`), empty because line 11131 crashed while constructing its `Text` label. |

## Teardown Note

- `start_stop_play(is_start=false)` succeeded (`Game Stopped`).
- `close_place` timed out after 60 s waiting on Studio's save prompt (`save_place` was **never** called). Needs owner to click **Don't Save** to close the test copy.
- Canonical and test copy SHA-256 both re-verified unchanged: `b9a25f3f3f4c55fa051aa8039a592b5624d7084e60a5921a62461fa3d8bf018a`.
