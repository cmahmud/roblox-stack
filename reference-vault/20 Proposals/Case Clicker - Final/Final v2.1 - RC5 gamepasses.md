# Final v2.1 — RC5 gamepass wiring

- **Date:** 2026-12-20
- **Canonical build:** `Studio Test Build/Case Clicker - Final.rbxlx`
- **SHA-256 (v2.1 RC5):** `d011fef7524501bfcfe3fd518f4b371e11f57bfd00faf40da2074e9edff88bce`
- **Backup (v2.0.3):** `Backups/Final v2.0.3 - verified before RC5 passes.rbxlx` (`9fb1c6f84c33e14c9c07342f5e1b068053f17bce9ad13525311f41fb3ce8087d`, byte-verified)
- **Diff:** `Evidence/v2.0.3-to-v2.1-RC5 passes.diff` (1,646 lines)
- **Builder & tests:**
  - `Evidence/build_rc5_v21.py`
  - `Evidence/rc5_entitlements_test.luau`
  - Updated `Evidence/rc2b_state_stream_test.luau` (`Protocol.ClientEvents` 14 -> 16)

## Changes

1. **`ServerScriptService/Config/PassConfig` (new, server-only):**
   - Universe-keyed gamepass map (`game.GameId`).
   - Test universe `10791243107`: `skip=2132254734`, `vip=2129926683`, `radio=2130628928`, `tag=2130766771` (`requires="vip"`).
   - Unknown universes (including `GameId == 0`) return `nil` / no pass IDs and fail closed.
   - All passes have `onSale = false` (Shop shows `"Not available yet"`; when flipped to `true`, Shop calls `MarketplaceService:PromptGamePassPurchase` and the server re-checks ownership on `PromptGamePassPurchaseFinished`).

2. **`ServerScriptService/Services/EntitlementService`:**
   - Checks `MarketplaceService:UserOwnsGamePassAsync(userId, passId)` inside `pcall`, cached per session.
   - Lookup failure fails closed (`false`) and retries with bounded exponential backoff (`1s, 2s, 4s, 8s, 16s`, capped at 5 attempts).
   - Handles `PromptGamePassPurchaseFinished` by re-verifying ownership server-side (ignores `wasPurchased == false` and unknown pass IDs).
   - Pushes absolute `entitlements` state on `StateDelta` (`onChange` + initial snapshot + `RequestSnapshot`).
   - Custom Tag requires **both** `vip` AND `tag` (`hasCustomTag`).

3. **Studio-only QA hook (`[QA-HOOK — REMOVE IN RELEASE PASS]`):**
   - `ServerStorage` attribute **`CC_QA_PassOverrides`** (or per-user `CC_QA_PassOverrides_<userId>`).
   - Active **only** when `RunService:IsStudio() == true`; strictly a no-op on live servers.
   - Example in Studio Command Bar:
     - Grant all: `game:GetService("ServerStorage"):SetAttribute("CC_QA_PassOverrides", "all")`
     - Grant subset: `game:GetService("ServerStorage"):SetAttribute("CC_QA_PassOverrides", "vip,tag,skip,radio")`
     - Clear: `game:GetService("ServerStorage"):SetAttribute("CC_QA_PassOverrides", "")`
   - `Bootstrap` listens to `GetAttributeChangedSignal("CC_QA_PassOverrides")` in Studio and immediately pushes updated entitlements, settings, overhead badges, and player attributes.
   - Listed alongside existing Q3QA/QA hooks for removal in the release pass.

4. **Skip Animation (server-gated):**
   - Unblocked `skipAnimation` (and `radiosVolume`) in client `settings.set` while keeping `SettingsSchema` / `NetRouter` server gating (`GAMEPASS_REQUIRED` for non-owners).
   - `OpenCase` / `OpenAgain` accept optional `skip: boolean`; server rejects `skip = true` with `GAMEPASS_REQUIRED` for non-owners, and for owners returns the exact same single receipt with `skipApplied = true` (no double reward, no Skip-specific delays).
   - Instant cue pitch fix verified by `rc1_instantcue_test.luau`.

5. **VIP:**
   - Server replicates player attributes `CC_VIP`, `CC_CustomTagAllowed`, `CC_RadioOwned`, `CC_SkipOwned`.
   - Server-created `BillboardGui` (`CC_OverheadBadges`, offset `0, 3.05, 0` above client `TicketTag_` at `0, 2.08, 0`) shows a gold `VIP` pill; re-applied on respawn; hidden when VIP is lost.
   - Client `TextChatService.OnIncomingMessage` reads speaker's server-set `CC_VIP` attribute and prepends gold `[VIP]`.

6. **Custom Tag (requires VIP + Custom Tag):**
   - Server validates text (trimmed, non-empty, <= 20 chars, no control chars) and color (6 hex digits).
   - Enforces **60 s server cooldown** per Roblox `TextService` best practices.
   - Filters via `TextService:FilterStringAsync(text, userId, Enum.TextFilterContext.PublicChat)` + `GetNonChatStringForBroadcastAsync()` inside `pcall`.
   - **Fail closed:** on filter error, keeps previous tag and returns `FILTER_FAILED` without bumping `stateRev`.
   - Saved text is **refiltered on join** (author present); on failure, display text is cleared without deleting saved text.
   - Additive `customTag = { text, color }` field in `PlayerDataService` (v1 saves without `customTag` load cleanly with safe defaults; never resets data).
   - Client editor copy updated: `"Live tag"`, `"Filtered and shown above your character."`, `"Save Tag"`.

7. **Radio (Audio API — owner decision):**
   - Players enter their own numeric Roblox audio ID (no curated list, session-only, not persisted).
   - Server validates numeric ID, calls `MarketplaceService:GetProductInfo(id, Enum.InfoType.Asset)` inside `pcall`, checks `AssetTypeId == 3` (`Enum.AssetType.Audio.Value`), rate limits (`burst = 3, refillPerSec = 0.2`), and mounts `AudioPlayer` (`Asset = "rbxassetid://" .. id`, `CC_RadioOwnerUserId`) -> `Wire` -> `AudioEmitter` on the owner's `HumanoidRootPart`.
   - Sets `SoundService.DefaultListenerLocation = Enum.ListenerLocation.Character` on the server per Roblox Audio API guidance.
   - Why Audio API instead of legacy `Sound`: per `get_best_practices("Audio API")`, new audio should use `AudioPlayer`/`AudioEmitter`/`Wire` rather than `Sound`. Client applies `masterVolume * radiosVolume / 10000` and local `Mute Others` directly to every `AudioPlayer` with `CC_RadioOwnerUserId`, keeping the existing `radiosVolume` slider effective without modifying unrelated ambient `SoundGroup`s.
   - On invalid asset or `AssetLoadFailed`, stops/destroys the rig and pushes `"That audio can't be played here."`.

8. **Shop S2 presentation:**
   - Preserves existing visual layout/theme.
   - Updated VIP/Radio/Custom Tag/Skip descriptions and subtitles to real perk summaries (no `"concept"`, `"proposed"`, or `"sample"` text in player-facing copy).
   - Owned shows `"Owned"`; unowned off-sale shows `"Not available yet"`. Unobtainables, Double Case-Bux, Boosts, Case-Bux packs, and Redeem Codes stay off sale.

## Offline Verification

- **Lints (`python3 Evidence/build_rc5_v21.py --lint-only`):** PASS
- **`luau-lsp analyze`** (`PassConfig`, `PassPerksService`, `Protocol`, `EntitlementService`, `PlayerDataService`, `NetRouter`, `Bootstrap`, `TicketDeckV4`): **0** non-Roblox `Unknown global`s / syntax errors
- **`rbx-headless --project "Studio Test Build/Case Clicker - Final.rbxlx" --check`:** PASS (89/89 scripts compiled, 1,764 ms)
- **Evidence suites (`--empty --jobs 2`):** **10/10 PASS** (all 9 existing + `rc5_entitlements_test.luau`)

## Not Verified Offline (needs live Studio Play)

- Real Roblox `UserOwnsGamePassAsync`, `PromptGamePassPurchaseFinished`, `TextService:FilterStringAsync`, `MarketplaceService:GetProductInfo`, and `AudioPlayer` load/playback/attenuation behavior.
- Visual placement/readability of `CC_OverheadBadges` above `TicketTag_` and `TextChatService` `[VIP]` prefix in desktop/mobile Studio.
- No Studio edits, publishes, uploads, or sales were performed.

## v2.1.1

Offline RC5 fixes. The verified v2.1 rollback is `Backups/Final v2.1 - verified before RC5 fixes.rbxlx` (SHA-256 `d011fef7524501bfcfe3fd518f4b371e11f57bfd00faf40da2074e9edff88bce`). The new canonical SHA-256 is `1e2a230bf1479712743fefc28b7ce997a5fb58b9838c15cd5835705a32420d8d`. See [builder](Evidence/build_rc5_v211.py) and [diff](Evidence/v2.1-to-v2.1.1-RC5%20fixes.diff).

Settings → Audio exposes radio volume and session-local mute for all listeners. Radios start silent until the local gain is applied. Broadcasting still requires Radio. Lookup completion checks the request token, current player character and entitlement. Character removal, stop and departure invalidate pending work. SoundService stores [Character (2)](https://create.roblox.com/docs/reference/engine/enums/ListenerLocation) in XML. The editor previews the local username and accepts 1–20 trimmed UTF-8 characters excluding controls. Filtering consumes cooldown before yielding and preserves the old tag on failure.

Offline checks passed. Existing builder lints passed, luau-lsp found zero syntax errors or non-Roblox unknown globals across eight RC5 scripts, and rbx-headless 0.6.1 compiled 89 scripts. All 10 empty-place suites passed with seed 211 and two jobs, including listener gain, stale lookups, filter retry suppression and existing negative controls. Studio boot, UI and multiplayer audio remain unverified for this revision.

## v2.1.1 review decision (owner, 2026-12-20)
Second independent review of v2.1.1 skipped by owner decision (targeted fixes to already-reviewed findings; Studio retest PASS).

## v2.1.2

[Builder](Evidence/build_v212_landscape_shop.py) and [diff](Evidence/v2.1.1-to-v2.1.2-landscape%20shop.diff). The byte-verified [v2.1.1 backup](Backups/Final%20v2.1.1%20-%20verified%20before%20landscape%20shop%20fix.rbxlx) matches the v2.1.1 hash above. Canonical SHA-256 `abc4c7111bf821338cdadfe1852645dbaf7a4713b86d075ab2309e6f6a0ec8db`.

Only TicketDeckV4 changed. Shop strips with under 150 px for the description use a 27 px wrapped label capped at 11 px. End truncation bounds overflow at narrower widths. RC5 lints passed. luau-lsp found no syntax errors or non-Roblox unknown globals in the changed script. A detached copy compiled 89 scripts. All 10 empty-place suites passed with seed 212 and two jobs. [Studio evidence](Release/Studio%20Test%20v2.1.1%20Phone.md#v212).
