# Studio Test v2.1.2 — Local Multiplayer (2 Players)

> **Scope note:** This is a **local Studio "Clients and Servers" (2 Players) test**, **NOT** a live Roblox multi-server test.

- **Date:** 2026-12-20
- **Tested version:** `v2.1.2` (`Case Clicker - Final.rbxlx`)
- **Canonical SHA-256:** `abc4c7111bf821338cdadfe1852645dbaf7a4713b86d075ab2309e6f6a0ec8db` (**verified**)
- **Edit session sync:** 89 scripts present in Edit; verified exact UTF-8 length + CRC32 match against `Evidence/place_sources.luau` for all 8 modified RC5/v2.1.2 scripts (`PassConfig`, `PassPerksService`, `Protocol`, `EntitlementService`, `PlayerDataService`, `NetRouter`, `Bootstrap`, `TicketDeckV4`).
- **Studio place:** `Case Clicker (Private Test)` (universe `10791243107`, place `133744165255328`).
- **Test instances:**
  - Edit: `4f0b03fb-f77e-46a5-9a54-3e76633bba57`
  - Server: `fc6c0eb3-90ea-4c59-a2ea-1720c4fc0b2d`
  - Client 1 (`Player1`, `UserId = -1`): `b7f040a6-0b79-46d0-99ab-4b0ef64dfc43`
  - Client 2 (`Player2`, `UserId = -2`): `9182d3c1-4c08-4900-98e3-f3a0e14632b6`
- **Hard limits honored:** No `save_place`, no publish, no uploads/sales, no game settings/visibility/permissions changed, canonical `.rbxlx` untouched.
- **QA attributes cleared:** `ServerStorage.CC_QA_PassOverrides`, `CC_QA_PassOverrides_-1`, and `CC_QA_PassOverrides_-2` cleared to `nil` on both Server and Edit; all `CC_*` player attributes returned to `false`; `Player1` restored via `LoadCharacter()`.
- **Screenshots:** `screen_capture` on the secondary local-server client window returned `"No Roblox Studio instances are connected."` (the MCP capture bridge only tracks the focused responsive instance), so no `Evidence/Studio/v2.1.2-mp-*.jpg` images could be saved.

## DataStore Handling for Negative Local-Server UserIds

`Bootstrap` (`lines 69–89`) probes `DataStoreService:GetDataStore("CC_Player_v1"):GetAsync("__cc_api_probe__")` in Studio. Because **Studio API Services are enabled** on universe `10791243107`, the probe **succeeded** and `PlayerDataService` used the **real `CC_Player_v1` DataStore** — it does **not** check for negative UserIds or fall back to `CC_Studio_Memory_v1`.

Confirmed via read-only `GetAsync` on the Server:
- `u_-1` exists in `CC_Player_v1` (`load_new saveSeq=1`, autosaved through `saveSeq=4`).
- `u_-2` exists in `CC_Player_v1` (`load_new saveSeq=1`, autosaved through `saveSeq=2`).
- No extra synthetic keys were written during testing.

**Recommendation:** Guard `userId < 0` in `Bootstrap` (Studio branch) so local multiplayer test players use `CC_Studio_Memory_v1` instead of writing keys to `CC_Player_v1`.

## Check Results (1–6)

| # | Check | Status | Evidence |
|---|---|---|---|
| 1 | Both players boot, separate state, 0 errors | **PASS** | Server, Client 1, and Client 2 all reported **0 errors, 0 warnings**. `SoundService.DefaultListenerLocation = Enum.ListenerLocation.Character` on all 3 DataModels. `Player1` (`-1`): `wallet.balance = 6045 → 3564` after click + Common case open (`mp_c1_opn_001`), `stateRev = 59`, inventory `{ 152980754 ("Black Iron Fabergé Egg"), 2620478831 ("Pizza Bandit") }`. `Player2` (`-2`): `wallet.balance = 10000`, `stateRev = 3`, inventory `{}`, equipped `{}`. |
| 2 | Replication (equip & unequip visible on Client 2) | **PARTIAL / PASS (R15 spawn finding)** | **Default spawn finding:** Both `Player1` and `Player2` spawned as **`Enum.HumanoidRigType.R15`** in local multiplayer. Unmodified `Equip` (`152980754`) returned `EQUIP_RIG_UNSUPPORTED` (`"Wear requires an R6 character."`). Game settings were not modified. **With temporary in-session R6 character on `Player1`:** `Equip` (`152980754`) → `OK`; `BlackIronFabergeEggofElegance` appeared on `Player1.Character` on Server, Client 1, **and Client 2**. `Unequip` (`152980754`) → `OK`; accessory removed on Server, Client 1, **and Client 2**. |
| 3 | VIP + Custom Tag (per-user override for `Player1` only) | **PASS** | Set `CC_QA_PassOverrides_-1 = "vip,tag"` (plus global `CC_QA_PassOverrides = ""` to trigger watcher — see finding below). `Player1`: `CC_VIP=true`, `CC_CustomTagAllowed=true`, `CC_RadioOwned=false`, `CC_SkipOwned=false`. `Player2`: all `false`. `Player1` `SetCustomTag("MPTag", "#81E4BE")` → `OK`. **Client 2** saw `Player1.Character.Head.CC_OverheadBadges` (`offset (0, 3.05, 0)`) with `VIPBadge` (`"  VIP  "`, `#ffd166`, `visible=true`) and `CustomTagLabel` (`"  [MPTag]  "`, `#81e4be`, `visible=true`). `Player2` had no badges. Clearing `CC_QA_PassOverrides_-1` + triggering global watcher removed `CC_OverheadBadges` on Server and **Client 2** (`false`). |
| 4 | Radio (cross-client rig, volume & mute other radios) | **PASS** | Set `CC_QA_PassOverrides_-1 = "radio"` (`Player1` `CC_RadioOwned=true`, `Player2` `false`). `Player1` `SetRadio(play, "15930255433")` → `OK`. **Client 2** observed `Player1.Character.HumanoidRootPart.CC_RadioRig.CC_RadioPlayer` (`Asset="rbxassetid://15930255433"`, `IsReady=true`, `IsPlaying=true`, `CC_RadioOwnerUserId=-1`) wired via `CC_RadioWire` to `HumanoidRootPart.CC_RadioEmitter`. `Player2` (no Radio pass) saw both `Radios volume` and `Mute other players' radios` in Settings → Audio: `radiosVolume=25` → `Player1`'s `CC_RadioPlayer.Volume = 0.25` on Client 2; toggling `muteOtherRadios` ON (`#d3f2e5`) → `Volume = 0` on **Client 2** while **Client 1** stayed `Volume = 1`; toggling OFF restored `0.25`; reset `radiosVolume=100` restored `1.0`. `Player1` `SetRadio(stop)` → `OK`, `CC_RadioRig` destroyed. |
| 5 | Isolation / abuse & rate-limit independence | **PASS** | With `CC_QA_PassOverrides_-1 = "all"` and `Player2` having no passes/items: `Player2` `SetCustomTag` → `GAMEPASS_REQUIRED`; `SetRadio` → `GAMEPASS_REQUIRED`; `Equip(152980754)` → `NOT_FOUND`; `SetLock(152980754)` → `NOT_FOUND`; `Sell(152980754)` → `NOT_FOUND`. `Player1`'s `152980754` stayed owned and unlocked. **Rate limits:** `Player2` burst `OpenCase` (`mp_c2_rlpair_1..2`) → `OK`, `RATE_LIMITED` (`mp_ab_rl_1..6` also produced 1 `OK` + 5 `RATE_LIMITED`); `Player1` `OpenCase` (`mp_c1_rlpair_1`) immediately afterward returned **`OK`**. |
| 6 | Leave / rejoin & server shutdown (`BindToClose`) | **NEEDS OWNER** | Cannot cleanly trigger client disconnect/rejoin or local-server shutdown via MCP tools without risking closing the owner's windows. Owner should click **Stop** in Studio's Test tab to complete shutdown and check Output for clean `BindToClose` / `releaseLock=true` logs. |

## Console Output Summary

- **Server (`fc6c0eb3...`):** 0 errors, 0 warnings. Only `[PlayerData] event=load_new` (`saveSeq=1`) and `event=save_ok` (`saveSeq=2..4` for `u_-1`, `saveSeq=2` for `u_-2`).
- **Client 1 (`b7f040a6...`):** 0 errors, 0 warnings.
- **Client 2 (`9182d3c1...`):** 0 errors, 0 warnings.

## Findings / Action Items

1. **R15 spawn in local multiplayer:** Studio "Clients and Servers" spawned `Player1`/`Player2` as **R15**, causing `EquipService` to reject with `EQUIP_RIG_UNSUPPORTED`. Confirm Game Settings → Avatar → Avatar Type is locked to **R6** for the target universe (or support R15 if intended).
2. **Real DataStore used for negative UserIds:** `Bootstrap` writes `u_-1` and `u_-2` to `CC_Player_v1` in Studio when API Services are enabled. Consider routing `userId < 0` in Studio to `CC_Studio_Memory_v1`.
3. **Minor (QA hook):** `Bootstrap:630` only watches `GetAttributeChangedSignal("CC_QA_PassOverrides")`, not per-user `CC_QA_PassOverrides_<userId>`. Changing a per-user override doesn't push live until the global attribute changes.
4. **Minor (MCP screenshot):** `screen_capture` failed on the secondary local-server client window (`"No Roblox Studio instances are connected."`).
5. **Cleanup:** All QA attributes (`CC_QA_PassOverrides`, `CC_QA_PassOverrides_-1`, `CC_QA_PassOverrides_-2`) are cleared to `nil` on Server and Edit. Place remains open, unsaved, and unpublished. Owner to click **Stop** to finish Check 6 (`BindToClose`).

## v2.1.4 retest

- **Date:** 2026-12-20
- **Canonical SHA-256:** `586866b59292311d2c3ad0f20fdfec92e9ec9eddb858e70f4026e3555c351660` (**verified**)
- **Scope:** Local Studio "Clients and Servers" (2 Players) — **NOT** a live Roblox server.
- **Test instances:**
  - Edit: `4f0b03fb-f77e-46a5-9a54-3e76633bba57`
  - Server: `1b47a0cf-0eff-4e2d-b328-0442fa8562a5`
  - Client 1 (`Player1`, `UserId = -1`): `be9583d2-c506-4827-9489-bae9bd483ad3`
  - Client 2 (`Player2`, `UserId = -2`): `a6b0a626-d17d-42fc-8874-9b1eda7e05e4`

| # | Check | Status | Evidence |
|---|---|---|---|
| 1 | `R6SpawnService` & `CharacterAutoLoads=false` | **PASS** | `ServerScriptService.Services.R6SpawnService` present (`true`); `Players.CharacterAutoLoads = false`. Both players loaded cleanly (`load_ok saveSeq=6` for `Player1`, `load_ok saveSeq=5` for `Player2`). |
| 2 | Both players spawned R6 + face decal + ClassicStyle body colors/material | **PASS (face visibility finding)** | Both `Player1` and `Player2` spawned naturally as **`Enum.HumanoidRigType.R6`** on Server, Client 1, and Client 2. **Face decal:** **YES** — both `Head`s have `face:Decal` (`texture="rbxasset://textures/face.png"`, `face=Enum.NormalId.Front`, `transparency=0`) on Server, Client 1, and Client 2. **ClassicStyle body colors/material:** ALL 6 body parts (`Head`, `Torso`, `Left Arm`, `Right Arm`, `Left Leg`, `Right Leg`) and `BodyColors` are **`#000000` (`Really black`, `Enum.Material.Plastic`)** on both players — which explains why the owner saw a **faceless head** (black-line default `face.png` on a `#000000` head is invisible). |
| 3 | Equip/unequip/respawn WITHOUT R6 workaround | **PASS** | `Player1` `Equip(152980754)` → `OK`; `BlackIronFabergeEggofElegance` visible on Server, Client 1, and **Client 2**. `Unequip(152980754)` → `OK`; removed on Client 2. Re-equipped `152980754` → `OK`; reset `Humanoid.Health = 0` → respawned in `5.19s` as **`Enum.HumanoidRigType.R6`** (`hasFace=true`, `headColor="000000"`) with `BlackIronFabergeEggofElegance` **re-applied and visible on Server and Client 2**. |
| 4 | VIP / Custom Tag & Radio visibility on Client 2 | **PASS** | `CC_QA_PassOverrides_-1 = "all"` (+ global toggle to push): `Player1` all `true`, `Player2` all `false`. `Player1` `SetRadio(play, "15930255433")` → `OK`. Client 2 saw `CC_OverheadBadges` (`VIPBadge` `#ffd166`, `CustomTagLabel` `[MPTag]` `#81e4be` persisted & refiltered) and `CC_RadioRig.CC_RadioPlayer` (`Asset="rbxassetid://15930255433"`, `IsReady=true`, `IsPlaying=true`, `CC_RadioOwnerUserId=-1`) wired to `HumanoidRootPart.CC_RadioEmitter`. `SetRadio(stop)` destroyed `CC_RadioRig` (`rigAfterStop=false`). |
| 5 | Shutdown & cleanup | **NEEDS OWNER** | All QA attributes (`CC_QA_PassOverrides`, `CC_QA_PassOverrides_-1`, `CC_QA_PassOverrides_-2`) cleared to `nil` on Server and Edit; all `CC_*` player attributes returned to `false`. Owner to click **Stop** to end the local server and check Output for `BindToClose` / `releaseLock=true`. |

- **Errors / warnings:** **0 errors, 0 warnings** across Server (`load_ok saveSeq=6`, `load_ok saveSeq=5`, `save_ok saveSeq=7`), Client 1, and Client 2.
- **No save/publish performed; no extra DataStore keys written beyond existing `u_-1`/`u_-2`.**
