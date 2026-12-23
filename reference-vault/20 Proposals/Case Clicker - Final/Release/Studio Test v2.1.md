# Studio Test v2.1 (RC5 Gamepasses)

- **Date:** 2026-12-20
- **Tested version:** `v2.1` (RC5 gamepasses)
- **Canonical SHA-256:** `d011fef7524501bfcfe3fd518f4b371e11f57bfd00faf40da2074e9edff88bce` (**verified**)
- **Studio place:** `Case Clicker (Private Test)` (universe `10791243107`, place `133744165255328`), left open in Edit, **unsaved, unpublished**.
- **QA attribute:** `ServerStorage.CC_QA_PassOverrides` cleared to `nil` in Edit.

## Session Sync Verification (Edit vs Canonical v2.1)

- Synced 6 modified scripts + created 2 new ModuleScripts (`PassConfig`, `PassPerksService`) in-session (used `ScriptEditorService:UpdateSourceAsync` for `TicketDeckV4` to bypass the 200 KB `Source` assignment limit).
- Verified all **89/89** scripts in Studio by UTF-8 length + CRC32: **0 mismatches**.
  - `ServerScriptService/Config/PassConfig` (`ModuleScript`): len `2084`, crc `6d6e3c88` (**OK**)
  - `ServerScriptService/Services/PassPerksService` (`ModuleScript`): len `14058`, crc `db7cd208` (**OK**)
  - `ReplicatedStorage/Shared/Protocol` (`ModuleScript`): len `5129`, crc `b8eea7fc` (**OK**)
  - `ServerScriptService/Services/EntitlementService` (`ModuleScript`): len `8366`, crc `9ff3c720` (**OK**)
  - `ServerScriptService/Services/PlayerDataService` (`ModuleScript`): len `68497`, crc `b528f105` (**OK**)
  - `ServerScriptService/Services/NetRouter` (`ModuleScript`): len `19971`, crc `f66a0132` (**OK**)
  - `ServerScriptService/Services/Bootstrap` (`Script`): len `25291`, crc `03c880c0` (**OK**)
  - `StarterPlayer/StarterPlayerScripts/TicketDeckV4` (`LocalScript`): len `1274519`, crc `a18c2766` (**OK**)

## Studio Play Results

| # | Check | Status | Notes / Evidence |
|---|---|---|---|
| 1 | Boot & console (real DataStore) | **PASS** | `[PlayerData] event=load_ok saveSeq=5 schemaVersion=1` on Play 1, `saveSeq=7` on Play 2. **0 errors, 0 warnings.** Screenshot: [v2.1-boot.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v2.1-boot.jpg). |
| 2 | Real `UserOwnsGamePassAsync` without override | **NOTE** | Returned **`true` for all 4 passes** (`2132254734`, `2129926683`, `2130628928`, `2130766771`) because the place owner (`p1lr`, userId `876031042`) created those passes and Roblox treats the creator as owning them even when off-sale. Non-owner state was tested using `CC_QA_PassOverrides=""`. |
| 3 | Shop cards (non-owner / `CC_QA_PassOverrides=""`) | **PASS** | Real perk text shown (`"Instantly reveal case rewards · Not available yet"`, `"Gold tag & chat prefix"`, `"Play your audio ID"`, `"Requires VIP · Custom tag"`), off-sale items show `"Off sale"`, footer `"Passes are not available yet"`. **0** matches for `"concept"`, `"sample"`, or `"proposed"`. Screenshot: [v2.1-shop-no-passes.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v2.1-shop-no-passes.jpg). |
| 4 | Server gating without passes (`CC_QA_PassOverrides=""`) | **PASS** | `OpenCase {skip=true}` → `GAMEPASS_REQUIRED` (`"Requires the Skip Animation pass."`); `SetSetting skipAnimation=true` → `GAMEPASS_REQUIRED`; `SetCustomTag` → `GAMEPASS_REQUIRED` (`"Requires both VIP and Custom Tag passes."`); `SetRadio` → `GAMEPASS_REQUIRED` (`"Requires the Radio pass."`). All `CC_*` attributes `false`; `CC_OverheadBadges` absent. |
| 5 | QA override `"all"` push & Shop owned state | **PASS** | All `CC_*` attributes flipped `true` live; Shop shows `"Owned"` on Skip/VIP/Radio/Custom Tag, `"Open Radio"`, and `"Customize"`. Screenshot: [v2.1-shop-all-owned.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v2.1-shop-all-owned.jpg). |
| 6 | Skip Animation (`OpenCase` + `OpenAgain`) | **PASS** | `SetSetting skipAnimation=true` succeeded. `OpenCase` with `skip=true` returned `ok=true`, single receipt `id=8`, `cost=2500`, `skipApplied=true`. Subsequent opens returned `INSUFFICIENT_FUNDS` once the real saved wallet dropped below `2500`. |
| 7 | VIP overhead tag & placement vs `TicketTag_` | **PASS** | `CC_OverheadBadges` at `StudsOffsetWorldSpace (0, 3.05, 0)` cleanly above `TicketTag_876031042` at `(0, 2.08, 0)` (`@p1lr` + `RAP: 49,957`). Zero overlap. Screenshot: [v2.1-vip-overhead.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v2.1-vip-overhead.jpg). |
| 8 | VIP survives respawn | **PASS** | After `p:LoadCharacter()`, `CC_OverheadBadges` re-created with `VIPBadge` visible and saved custom tag `[Rapid2]` intact. |
| 9 | VIP chat `[VIP]` prefix | **PASS** | Sent `"VIP chat prefix test"` to `RBXGeneral`; gold **`[VIP] p1lr:`** prefix rendered live in chat. Visible in [v2.1-vip-overhead.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v2.1-vip-overhead.jpg). |
| 10 | Custom Tag editor UI, save, filter & persistence | **PASS** | Editor shows `"Live tag"`, `"Filtered and shown above your character."`, `"Save Tag"`. Saved & filtered via `TextService:FilterStringAsync` (`Rapid2`, `#81E4BE`). Survived Stop/Play via real DataStore (`saveSeq=7`) and refiltered on join. Screenshot: [v2.1-tag-editor.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v2.1-tag-editor.jpg). |
| 11 | Custom Tag validation & rate limit | **PASS** | Rapid second save → `RATE_LIMITED` (`"You can update your tag once per minute."`). 21-char tag rejected by `PassPerksService.validateTagInput` (`"Tag must be 1-20 characters."`); invalid hex rejected (`"Use six hex digits, e.g. #FFCC63."`). |
| 12 | Custom Tag `"tag"` only (no `vip`) | **PASS** | `CC_QA_PassOverrides="tag"` → `CC_VIP=false`, `CC_CustomTagAllowed=false`, `CC_OverheadBadges` removed, `SetCustomTag` rejected with `GAMEPASS_REQUIRED`. |
| 13 | Radio (`15930255433`, Roblox `Roblox_RetroFluteMusic_01`) | **PASS** | Mounted `CC_RadioRig` (`AudioPlayer` → `Wire` → `AudioEmitter`) on `HumanoidRootPart`: `Asset="rbxassetid://15930255433"`, `IsReady=true`, `IsPlaying=true`, `wireOk=true`, `CC_RadioOwnerUserId=876031042`. `radiosVolume=25` → `Volume=0.25`; `70` → `Volume=0.70`. `Stop` destroyed rig (`rigAfterStop=false`). |
| 14 | Radio rejections (non-audio & garbage ID) | **PASS** | Hat ID `19398258` → `RADIO_INVALID_AUDIO` (`"That audio can't be played here."`). `"not_a_number"` → `INVALID_PAYLOAD` (`"Enter a numeric Roblox audio ID."`). |
| 15 | Clear override revokes perks live | **PASS** | `CC_QA_PassOverrides=""` → `CC_VIP=false`, `CC_CustomTagAllowed=false`, `CC_RadioOwned=false`, `CC_SkipOwned=false`, `skipAnimation=false`, `CC_OverheadBadges` destroyed live. |
| 16 | Phone portrait emulation | **N/A** | `StudioDeviceEmulatorService` is not exposed to `execute_luau` in this Studio build (same as v2.0.3). |

## Console Errors / Warnings

- **0 errors, 0 warnings** from game scripts across both Play sessions.

## Findings / Notes (non-blocking)

1. **Minor:** `SoundService.DefaultListenerLocation` read `Enum.ListenerLocation.Default` after fresh `Play` boot, even though `Bootstrap` runs `pcall(function() SoundService.DefaultListenerLocation = Enum.ListenerLocation.Character end)`. Setting it manually in `execute_luau` on Server succeeded (`okSet=true`, `Enum.ListenerLocation.Character`). Check why `Bootstrap`'s early write didn't stick (likely overwritten or unsupported during initial server bootstrap frame).
2. **Minor:** Tag Editor client preview still displays placeholder `SampleName = "HarborGuide"`, and client `sampleTag()` enforces `1-12` alphanumeric chars while the server accepts `1-20` chars.
3. **Minor:** `AudioPlayer.Volume` started at `1.0` when `CC_RadioRig` first mounted before a `radiosVolume` slider update fired (expected if `radiosVolume` defaults to `100`).
4. **Note:** Real player DataStore now holds the test tag `"Rapid2"` (`#81E4BE`) saved during verification.
5. **Cleanup:** `Play` stopped, `ServerStorage.CC_QA_PassOverrides` cleared to `nil`, place left open in Edit without saving or publishing.

## v2.1.1 retest

2026-12-20 · Private Studio Play, one player, universe 10791243107, place 133744165255328.

- **PASS — Sync.** Canonical SHA-256 `1e2a230bf1479712743fefc28b7ce997a5fb58b9838c15cd5835705a32420d8d`. Applied the RC5 fixes diff to Bootstrap and TicketDeckV4 via UpdateSourceAsync, replaced PassPerksService from place_sources.luau after the first comparison flagged it, then verified 89/89 source byte lengths and CRC32 against place_sources.luau. Set Character in Edit and confirmed Character on server and client at boot.
- **PASS — Audio.** Empty override and CC_RadioOwned false. Settings → Audio showed the Radios volume slider and Mute other players' radios toggle. With all passes and 15930255433, the client DescendantAdded observer saw 0 first, then 0.70 playing at 100 × 70 / 10000 without slider input. Slider to 23% gave 0.23. Temporarily changed the local AudioPlayer owner attribute to 1 to exercise the other-listener branch. Toggle on gave 0 and off restored 0.23. Restored 70%. No second client or audible playback verification.
- **PASS — Pending radio.** A server OnServerEvent listener scheduled the empty override 30 ms after Play for 15930255435. The ack said “Radio request expired.” Workspace observed no CC_RadioRig addition. A separate service fixture calling LoadCharacter inside a simulated successful lookup also expired with zero mount callbacks and no rig. A cached 15930255433 request racing a same-event respawn returned OK and left a rig, so that run did not establish pending lookup timing. Stopped it explicitly.
- **PASS — Tag.** Preview showed p1lr. 21 letters produced “Use 1–20 characters.” and direct server INVALID_PAYLOAD. 20 letters previewed and saved with OK. Immediate retry returned RATE_LIMITED. Restored Rapid2 / #81E4BE with OK after cooldown. In an isolated server instance of PassPerksService, injected a throwing FilterStringAsync. FILTER_FAILED preserved the old display and revision 7, then immediate retry returned RATE_LIMITED. No live filtering outage induced.
- **PASS — Cleanup.** Client and server LogService histories each showed 0 errors and 0 warnings. Cleared the override to nil, stopped Play and verified nil and Character in Edit. Left unsaved and unpublished.
