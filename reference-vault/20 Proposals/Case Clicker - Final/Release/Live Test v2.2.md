# Case Clicker — Live Test v2.2

**Status: NOT READY FOR LAUNCH.** This is the private test plan and evidence ledger, not a report of completed live play.

- Date: 2026-12-20.
- Scope: Case Clicker (Private Test) only, universe `10791243107`, place `133744165255328`. Do not change visibility, sales, assets, or other experiences.
- Rehashed canonical: `Studio Test Build/Case Clicker - Final.rbxlx` (v2.2), `e4eeebccfe83dae23dfdd24dd8a4b5c9452910afd91a2b2c8e0627a6ca183163`.
- Rehashed rollback: `Backups/Final v2.1.6 - verified before release pass.rbxlx`, `72479c2b7e5fc7a09d6cd984b448b9774eb61f6b40723f31487889dbd8413b59`. No candidate edits or new backup required.

## Independent review and preflight

The independent reviewer had only the requirements and the release-pass diff and did not build v2.2. GPT-6.3 Astra launch was rejected; GPT-6.2 Astra was requested at Ultra and successfully completed the review. No separate reasoning telemetry was exposed. No T3.

- **Retired QA paths:** no confirmed remaining grant in the diff. The full saved XML was checked for retired entitlement, equip, RNG override and Q3 hooks; the legacy A6 script is disabled and inert.
- **PassConfig:** the diff has no config hunk, so it alone could not prove the map. The canonical XML directly matches the backup’s PassConfig, with exactly one mapped universe and four false sale flags. The entitlement suite verifies universe 0 and an unrelated universe fail closed. The on-platform settings are a separate check below.
- **Counters:** visible increments are on successful commits. Persistence regression confirms Multi-Open counts once, Open Again and normal request-ID duplicates do not count again, insufficient funds does not increment, and stored counters survive reload. Missing legacy counter fields default to zero. Click counter represents server-accepted click events, not deduplicated client sequence numbers.
- **DataStore:** negative-ID storage is routed through the Studio session-memory adapter; positive users keep the normal path. Persistence, entitlement and equip suites reran 3/3 offline. The original local Studio proof is in [Studio Test v2.2](Studio%20Test%20v2.2.md); it is not a hosted save result.

No confirmed blocking change from the single independent round; no code fixed and no SHA change.

## Before publishing — platform verification

2026-12-20 UTC: checked the authenticated Roblox Creator Dashboard for universe `10791243107`, read-only. [Manage audience](https://create.roblox.com/dashboard/creations/experiences/10791243107/manage-audience) showed “Only available to you and your collaborators” and offered public release as a separate action. [Passes](https://create.roblox.com/dashboard/creations/experiences/10791243107/monetization/passes) showed all four `Offsale`: Skip Animation `2132254734`, VIP `2129926683`, Radio `2130628928`, Custom Tag `2130766771`. Studio Open Cloud from the open local copy did not have `universe:read` or `game-pass:read`; the Dashboard shows platform state but is not a fresh API field response. No permissions or settings were changed. Post-publish status is pending.

## Owner publish and two-account setup

1. Open the canonical from disk, not an old Studio tab. In Studio select **File → Publish to Roblox As…** and select the **existing** Case Clicker (Private Test) place **133744165255328**. Do not use the Dashboard's public-release flow or create a new place. Do not save the Studio tab over the local canonical; choose **Don't Save** on closing if prompted. Record the publish confirmation/version. Recheck privacy and all four pass flags before play.
2. Use the creator account for Studio Play of the published private place. For live verification open two Roblox clients on separate devices, with the owner signing into both; do not share login credentials. Account B must own none of the four passes and have play access to this private experience. If it doesn't have access, the owner can give just that account **Play** access on this experience, not Edit access and not a public audience setting. [Roblox collaboration permissions](https://create.roblox.com/docs/projects/collaboration).
3. Use the [private play link](https://www.roblox.com/games/133744165255328) and join Account A from B if required. Keep both players in the same live game while checking replication and radio. If Roblox cannot put an identity in two distinct servers at once, do not interpret it as an application lock result. Capture game and F9 → Server evidence where visible; redact credentials and unrelated player information.

## Test ledger

| Check | Result before owner publish | Evidence / expected result |
|---|---|---|
| Exact published v2.2 | Pending | Owner publishes the SHA above to the existing private place; record the version and verify 90 script sources against the release manifest. |
| Studio boot and Equip | Pending on published version | No client or server errors; naturally earn a Common accessory, equip it from the reward or inventory, and confirm it appears on the character and persists through respawn. |
| Skip Animation | Pending | Creator: enable in Settings → General, open Common, and see the reward immediately with no physical unlock or reel. Turn it off and confirm the normal reel is restored. Second account: setting unavailable; ordinary reel works. |
| VIP | Pending | Creator has the gold overhead VIP tag and a `[VIP]` chat prefix. Custom Tag is available only with both VIP and Custom Tag. Account B has neither benefit. |
| Custom Tag | Pending | Save a short neutral tag and a color, verify what the other account sees, check 20/21 characters and second submission within 60 seconds, then verify the same filtered tag and color after rejoin. No sensitive or offensive test input. |
| Radio | Pending | Use previously verified Roblox audio `15930255433`; both accounts hear it while nearby. Account B toggles Settings → Audio → Mute other players' radios on/off. Then enter non-audio `19398258` and confirm it is rejected. Account B cannot broadcast. |
| Two real accounts in same live server | Pending | Account A enters the Roblox client using the private place link. Account B uses the same place and Join on A if necessary. Each sees the other on the player list, as R6, with the expected style and overhead VALUE. |
| Equip replication | Pending | Both earn/equip an item; both clients see the other player wearing the selected accessory. |
| Non-owner entitlements | Pending | Account B cannot use Skip, VIP, Custom Tag, or Radio broadcast. Neither account attempts a purchase. |
| Case-Bux, inventory and Tix persist | Pending | On each account record balance, exact Tix and an item/quantity. Leave and rejoin cleanly, then compare. Zero Tix can only verify preservation of zero; a changed nonzero balance is needed to prove a Tix write. No test grants or edits. |
| Cross-server session lock | Pending | If Roblox lets the same test identity reach a genuinely different server while the first profile is still active, expect the game's “Your data is currently open in another server” kick and `load_lock_conflict`. A platform duplicate-login disconnect, joining the same server, or a normal reconnect after the lock releases does not count. If there is no supported way to establish the overlap, mark BLOCKED. |
| Server logs | Pending | Owner reads F9 → Server where visible; capture timestamped relevant `load_*`, `save_ok … releaseLock=true`, `load_lock_conflict` and any visible `bind_to_close_*`. If logs become inaccessible after shutdown, mark unavailable. |
| Post-publish access & pass sale flag | Pending | Repeat both Open Cloud reads after publish and record exact values. |

No live gameplay screenshots or server logs collected yet. Place captures under `Evidence/Studio/v2.2-live-*.jpg` after the run, and retain prior local evidence separately. Public launch still requires store asset approval, the Maturity questionnaire, rights clearance, launch experience selection, and sign-off on the exact final SHA. No sales, asset uploads, public release or other-experience changes.

## Private publish: v2.2.1 / Roblox place version 23

2026-12-20 at 05:17 EST: published the freshly opened canonical v2.2.1 (SHA-256 `de4b555ac47b73382dbc75e7e923ba55ecee989d4337c7761d523eda6b4d6ecd`) through Studio Publish As → existing Case Clicker (Private Test) only. [Version History](https://create.roblox.com/dashboard/creations/experiences/10791243107/places/133744165255328/version-history) shows place 133744165255328 at version 23; version 22 is the prior rollback point. [Manage audience](https://create.roblox.com/dashboard/creations/experiences/10791243107/manage-audience) still showed collaborators only. [Passes](https://create.roblox.com/dashboard/creations/experiences/10791243107/monetization/passes) showed all four Offsale. No public release, separate asset uploads, pass sales, or unrelated experience changes. This is not proof of a live two-account test.

Open Cloud readback after the private publish: `visibility=PRIVATE`, exact root place, Skip Animation `defaultPriceInRobux=650` and `isForSale=false` (2026-12-20 10:18:39 UTC).

## Creator verification on private v2.2.1

- Fresh hosted Studio Edit reported exact universe/place, version 23 and real creator ownership for all four pass IDs. Readback: **90/90 script lengths and CRC32 equal** the v2.2.1 offline manifest, no extras/mismatches.
- **Skip PASS**: Settings/Cases showed ON; UI opened one Common immediately to the Saber Boss Egg reward with no reel (12,568 → 10,068 Case-Bux). Normal Skip-OFF counterpart not repeated in this hosted creator run.
- **VIP PASS**: gold overhead VIP badge in-game, and a real one-person Studio chat message came through with the `[VIP]` prefix.
- **Custom Tag PASS**: normal save uses the existing filtered public broadcast path; accepted the benign 20-character tag `ReleasePracticeCheck`, refused 21 characters with `INVALID_PAYLOAD`, and refused an immediate second update with `RATE_LIMITED`. The saved 20-character tag and its color reappeared after rejoin. Restored original `R6Test` and its original color, then verified it on the real Roblox client.
- **Radio creator path PASS**: allowed `15930255433`, ready and playing, stop acknowledged; rejected non-audio `19398258` with `RADIO_INVALID_AUDIO`. Hearing it on a second client and listener mute remain pending.
- **Equip PASS**: UI Equip toggled to Unequip, one accessory on server R6, asset `4773591735` held and equipped on rejoin and visually worn in the live Roblox client. [Studio screenshot](../Evidence/Studio/v2.2-live-creator-equip.jpg). Cross-client replication not checked yet.
- **Creator save/rejoin PASS** for changed wallet and earned/equipped inventory: 10,068 Case-Bux and one Saber Boss Egg survived Studio stop/rejoin and carried into the real Roblox player client. Tix remained zero, so this is not proof of a changed Tix write.
- Clean Studio rejoin: **0 client and 0 server errors**. The first Play showed one test-command assertion because Studio Play reports PlaceVersion 0 although hosted Edit reports 23. It was not a game-script error. Live F9 displayed **0 client errors / 0 warnings**; this session did not expose a Server tab, so there are no live-host log lines.
- The creator is in the real private Roblox client. Both accounts same server, second-account denial, mutual equip/style/VALUE, second-account persistence, audible radio/mute and genuine live overlap lock remain pending. Do not use synthetic local Studio accounts as evidence.

Studio logs (UTC), positive creator profile in the private environment:
```
10:20:22.400 load_ok saveSeq=27 schemaVersion=1
10:23:41.263 bind_to_close_done failed=0 saved=0 timedOut=false total=0
10:23:41.492 save_ok releaseLock=true saveSeq=29
10:24:16.291 load_ok saveSeq=29 schemaVersion=1
10:24:26.517 bind_to_close_done failed=0 saved=0 timedOut=false total=0
10:24:26.740 save_ok releaseLock=true saveSeq=30
```
These are Studio-hosted DataStore observations, not Roblox live-server shutdown evidence.
