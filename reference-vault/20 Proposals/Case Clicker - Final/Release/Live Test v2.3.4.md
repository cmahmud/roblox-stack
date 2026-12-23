# Live Test v2.3.4

**NOT READY FOR LAUNCH. Canonical v2.2.1 unchanged.**

- Backup / base: `c80e280d1ba5b772fad233771a32dd7ee647f23ae3e4d68f3e2428b308b1f9b7` (byte-verified).
- Candidate: `e8fe9dcc56498a7645e9e5b8778028ec5309c0a32488977734f1551e954e5202`; lints PASS, luau-lsp 0 new unknown globals and 0 syntax errors, rbx-headless 92 scripts and 25/25 suites PASS including the deliberately reverted-order failing control. Independent review rounds 1–2 PASS. Round 2 noted a redundant footer text-size constraint; actual mobile fit checked separately.
- Published only to **Private Test v39** (universe 10791243107, existing root place 133744165255328). The optional public audience action was not taken. Open Cloud before and after: **PRIVATE**, same root. Skip 399, VIP 399, Radio 149, Custom Tag 99; all four off sale. Hosted Studio source checks matched 92/92.
- No promotion, public visibility, sales, store uploads, or rename. See [Creator Dashboard published history](https://create.roblox.com/dashboard/creations/experiences/10791243107/places/133744165255328/version-history). JSON readbacks when available: `Evidence/v2.3.4-open-cloud-before.json` and `Evidence/v2.3.4-open-cloud-after.json`.

## Studio layout

Isolated unpublished fixtures only: temporary Studio-only funds, Multi-Open level and Skip ownership allowed testing; no fixture was published. Desktop used actual clicks; mobile verified active-device reflow of the mounted quantity/result panels after opening on desktop, not touch input start-to-finish. Changed client code is identical to the candidate; server test fixture changes were never included in the candidate.

| View | Mode | Layout |
|---|---|---|
| desktop-1920 | skip | PASS; 1919, 1079 |
| desktop-1920 | normal | PASS; 1919, 1079 |
| desktop-2560 | skip | PASS; 2559, 1440 |
| desktop-2560 | normal | PASS; 2559, 1440 |
| phone-portrait | skip | PASS; 401, 778 |
| phone-landscape | skip | PASS; 750, 381 |
| phone-portrait | normal | PASS; 401, 778 |
| phone-landscape | normal | PASS; 750, 381 |

The batch parent is transparent, contains exactly one centered summary, and no picker child. Desktop 2560 also verified an affordable repeated Skip receipt. The quantity stage restores its own background when revisited. Capture and raw dimensions: `Evidence/Studio/v2.3.4-*.jpg` and `Evidence/v2.3.4-studio-layout-matrix.json`.

## Creator live checks

| Check | Status | Evidence |
|---|---|---|
| Hosted wide Multi-Open (Skip) | PASS | Published v39, actual creator save at level 1,111. Opened 2 Common Cases for 5,000 Case-Bux; centered panel only, two loaded reward thumbnails, total 13,833, revised footer and per-row actions. Kept the rewards; no sale. |
| Wallet, inventory, Tix and streak after rejoin | UNTESTED | Baseline HUD 543.82B Case-Bux and 2.5M Tix (abbreviated), Daily showed a 1-day streak before rejoin. No claim triggered. |
| Radio valid playback | UNTESTED | Awaiting coordinated listener check. |
| Get Plus prompt | UNTESTED | No purchase or prompt opened in this session. |
| Creator leaderboard entries | UNTESTED | No hosted board readback. |
| Inventory limited-selection sale | UNTESTED | No sale performed on creator inventory. |
| Hosted console | PARTIAL | F9 after the live opening showed 0 client errors and 0 warnings; only Log and Memory were available, no Server tab. No server log lines observed. |

## Remaining coordinated checks

1. Owner signs in a permitted non-pass-owner on a second device/client, then joins the creator in the same fresh Roblox server. Test each player's R6 look, VALUE and equips from the other client; confirm no Skip/VIP/Custom Tag/broadcast Radio perks for non-owner.
2. Test valid creator Radio playback, listener mute off/on, then turn Radio off. Use only permitted audio.
3. Leave/rejoin and compare exact wallet, inventory and quantities, Tix and streak. No seeding or prestige. For Inventory sale use a deliberately selected small group of disposable stacks with valuable items locked; do not invoke the unfiltered bulk-sell button.
4. Make an eligible rank change then start a roughly two-minute timer after durable save; verify updates from a genuinely different server. Record server/version evidence where visible. Test session-lock only if Roblox permits genuine simultaneous distinct-server overlap; ordinary rejoin or platform termination is not evidence.
5. Capture creator F9 → Server save/lock/rank lines when available; use Creator Dashboard logs only if exposed. Record log access gaps honestly.

| Two-account check | Status |
|---|---|
| Private join, same server | PASS; Creator Dashboard accepted play-only early tester clnup; game access and audience remained Private. Owner screenshot from clnup shows both accounts in the player list. |
| R6, VALUE and equips in both directions | PARTIAL; both clients show the other player’s blocky avatar and VALUE. clnup can see p1lr’s equipped green crown, VIP and custom tag. clnup’s equipped-item replication is pending. Owner screenshots 2026-12-21 00:24:49, 00:26:31 and 00:26:32 UTC. |
| Non-owner denial | PARTIAL; clnup has no VIP or custom overhead tag, and Shop displayed off-sale/unavailable rather than owned. Settings Skip and direct perk-use checks still pending. |
| Radio hearing and mute | PENDING OWNER |
| Cross-server rank within ~2 min | PENDING OWNER |
| Session-lock kick | PENDING OWNER; requires true overlap |
| Server logs | Pending unless separately captured above |

Public launch must use a **new, separate Roblox experience with a clean DataStore**. Never make this test universe public or migrate its admin-inflated profiles. Store asset rights/upload approval, Maturity, launch configuration and final SHA approval remain.
