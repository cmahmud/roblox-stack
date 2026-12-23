# Accessory Catalogue A1

**Scope:** a detached, mock-only Ticket Deck build and a private accessory register. Settings S1, Cases Quantity, Rebirth, Upgrades and older prototypes are preserved. No Roblox ownership transfer, asset upload, retention backend, live commerce, Marketplace or Trading was introduced.

## What is in A1

| Collection | Count | Where it is used |
|---|---:|---|
| Project-original playable entries | 22 | Shared name, rarity, value and representation across the prototype; catalogue accessed from Inventory via **List**, or via the Filter sheet on narrow layouts |
| Official ROBLOX reference records | 31 | Private SQLite/JSON provenance only, never a playable asset |
| Historical sourced Roblox RAP observations | 9 | Timestamped in Robux; not current quotes and never prototype values |

The 31 reference records combine 21 existing and 10 individually verified additions: 13 Limiteds, nine Limited U and nine without a classic Limited flag. Across categories they supply historic headwear and face accessories through gear, the Ban Hammer, three named winner tablets and the intern crown. Their names do not establish owner status, privileges, launch eligibility or release dates. See [[Official reference notes]] for IDs, individual citations, collection limits, classic-face migration, and follow-up leads for event Wings. Anonymous official reads stopped on the first throttle; a count of 31 is not catalogue-wide completion.

The playable side uses independent originals for retention of style without using uncleared Roblox media. **Marshlight Mask**, **Glacier Forkhorns** and **Quaykeeper Tablet** introduce distinct new local geometry; additional entries reuse or re-color existing original silhouettes, including the separate black Unobtainable **Blackglass Signal**. Existing stock art, pool weights and prices remain provisional. The seven normal case pools use the original playable registry and explicitly exclude Unobtainable. Cases Quantity still rolls one original accessory and awards the selected count. The current equipment and Auto-Sell paths are mock: the latter previews eligibility and never automatically removes or pays out stock. Actual Roblox catalogue assets are not in the place.

## Historical references and art direction

- **Video 6 at 04:26.400:** dark tall gear overlaps the reward footer. A1 varies framing by actual silhouette, not rarity or a single nominal fit.
- **Video 7 at 05:15 and video 8 at 08:29:** readable art, quantity and RAP remain the focus; actions overlay only the chosen tile. The current inventory still preserves the animated rarity pattern and black Unobtainable card rather than adding controls on every tile.
- **Video 8 at 09:09.500 / 09:21 and video 9 at 02:30:** show one clearly identifiable main accessory with stacked quantity and stable acknowledgment (including visible SOLD when applicable). They do not prove numerical odds, valuation, or authorization to re-create any accessory. Verified stills remain in the [[Historical Case Clicker - Local Video Atlas]].

## Scalability and data contract

SQLite is the private authoring/research copy, not an engine dependency. The playable Lua registry stays self-contained and does not fetch catalogue data, preload Marketplace art, or connect to Roblox price APIs. Existing Inventory row pooling and lazy original 2D atlas remain; new geometry uses live views on visible original-role tiles and selected detail. The catalogue limits mounted rows to one page, precomputes lowercase search keys, and reuses the current query across page changes. Native render time can still grow with live preview density, and SQLite timings are not Studio FPS.

Independent offline SQLite check: 12,000 synthetic records, 1,000 warmed 24-row indexed reads (median **0.0165 ms**, 95th percentile **0.0185 ms** on the attached Mac; 21,401,600-byte synthetic database). Builder rejected three intentional failures: introducing an external asset ID into the playable group, removing verified original permission, and duplicate IDs. See [catalogue guide](Catalogue/README.md) and the QA log in the Catalogue folder. This does not establish a 12,000-accessory runtime or permissions to collect that many records.

## Build integrity and model disclosure

- Verified distinct-inode Settings S1 backup, 84,695,530 bytes, SHA-256 `f608a6d58be5be4c41b01a9aa7441cbbd540ca52944d0de8dc52fb3fa3b759c5`.
- A1 release SHA-256 `ff4a7e04945552b9407c93ae0f944b1e4233fe2c1db1e100aa1ede7b0a09f04b`. ZIP verified by exact decompression; the place is byte-identical outside the Ticket Deck client source.
- Reused established Case Clicker workers for implementation, separate historical/visual review, headless QA and Studio operation. Requested GPT‑6.2 Astra Ultra for two new research workers, and both launches were admitted. Per-worker runtime model and effort telemetry unavailable; existing workers' current settings were not inferred from their previous deployments. The current agent selector lists Ultra but not Persistent for GPT‑6.2 Astra. No T3Code, Pstack or paid external APIs.

## Release gates still open

Treat unresolved Roblox item rights as held. Expand the verified reference set from approved sources first; then decide item by item whether specifically permitted display and equip can be tested. Do not attach a third-party model, thumbnail or launch value based on account identity alone. Physical mobile and production client profiles require their own test later. [[Catalogue A1 - Rights, Values and Release Gates]] covers asset use and paid random-item compliance.

Next in owner order: Marketplace UI, then Trading UI, then complete UI integration and polish. Keep balancing, item valuations, odds and supply central to the later economy milestone, followed by persistence, anti-duping/security/multiplayer tests and prelaunch. A1 does not start those milestones.

## Independent headless and archive verification

Pinned `rbx-headless 0.6.1` compiled all **45** place scripts on final SHA. In two deterministic seeds, **13,460 independent assertions** passed. Actual candidate closures were exercised for all seven cases and all seven case-pool originals at quantities 1, 100 and 1,000,000: per seed, 147 accepted and 147 one-short declined opens; one roll, canonical winner, quote, combined stack and one-time SOLD payout. The suite checked the dry-run Auto-Sell behavior, the separate locked Unobtainable, 337 stress Inventory rows, and a 4,000-row detached catalogue on nine simulated viewports. Deliberate failure controls caught forged reward rights, extra random draws, stale identity and missing role-specific fits. Settings predicate, Shop model and Rebirth commit source remain byte-identical. An additional 1,080 checks covered new mask, horn and tablet geometry across six preview-slot sizes. This is detached logic, not desktop/mobile pixels, acoustic output or live avatar fitting.

## Official Studio live evidence
Desktop used Roblox Studio **0.751.0.7511587** with the exact pinned SHA in Play mode. Verified 22 local lines and pagination, all displayed rarity groups, search into Blackglass and both local fit toggles on Marshlight. A normal 75 Case-Bux opening awarded one Brasswing Mantle at mock 750 RAP; mock Equip and Keep remained available. Auto-Sell displayed a Common match at a cap of 100, held the locked/over-cap/unlisted samples, and left the wallet at 9,925 instead of crediting the preview. A visible review item remains: the held Blackglass lantern can clip the left preview edge and its pose label has low contrast over the dark artwork. That visual issue is recorded, not claimed fixed.

Mobile was actual Studio Play using the **iPhone 17 Pro emulator** in portrait and landscape. Opened the list, inspected Blackglass on the local R6 fixture, queried Glacier by text, preserved the list selection and reachable controls on rotation, switched to the R15 fixture and checked the tablet silhouette. Opening then showed a Harbor Cap ×1 at 35 mock RAP, with “would sell” marked as an Auto-Sell preview, no payout and Keep still available. This was not a physical handset test.

Both exported MP4s are edited, viewport-only gameplay, not mockups. Desktop **41.2 s**, 2,472 decoded frames, peak −19.12 dBFS; mobile **43.6 s**, 2,616 frames, peak −16.45 dBFS. Both are 1920×1080 at exact exported 60 fps with original 48 kHz stereo Studio audio. Frame cadence is a delivery property, not native rendering performance. There is no independent 4,000-item live Studio performance claim. See [[Accessory Catalogue A1 - Desktop Gameplay.mp4]] and [[Accessory Catalogue A1 - Mobile Gameplay.mp4]].

The catalogue’s local R6/R15 mannequin previews rendered in Studio, and the named attachment alignments passed detached tests. A default rig’s engine-level Humanoid weld behavior and real avatar/body combinations have not yet been confirmed. The first-use Command Bar trust notice was canceled without changing preferences. A separate one-script local rig fixture is prepared; control paused when Studio reported user activity. No new Studio instance or trust/security exception was used.

### Owner-supervised native rig follow-up (18 December 2026 UTC)

Completed in official Studio at **02:08:38 UTC**. All **12/12** expected stock-rig attachment checks passed using default engine-generated R6 and R15 rigs and a synthetic 0.2-stud accessory handle. Mask, crown, horns and headphones attached to Head; wings to Torso or UpperTorso; the tablet grip attached to Right Arm or RightHand. The six R6 checks found an AccessoryWeld; the six R15 checks found an endpoint-matched RigidConstraint. The earlier weld-only probe missed the R15 constraint and was not evidence of failure.

This supersedes the prior pending rig-test note. The check proves the named attachment routes, not the final mesh fit on custom or layered avatars, nor the production equipment system. The A1 release and Settings S1 were not edited. No Studio security setting was changed.
