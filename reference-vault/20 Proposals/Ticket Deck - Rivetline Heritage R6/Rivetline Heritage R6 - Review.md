# Rivetline Heritage R6 — Studio review

Separate local prototype derived from a byte-verified R5 backup. No changes to Build 11, earlier Ticket Deck/Rivetline builds, R1, or the approved Visual Contract. No publishing, uploads to Roblox, Inventory, live economy, or backend changes.

## Reference priority

[Videos 6–9 are now the primary visual references](References/Videos%206%E2%80%939%20-%20Visual%20Priority.md). The owner's contact sheets support the choice of bright cut-paper surfaces, tight edge-to-edge color, large item thumbnails, a restrained dock, gold fixed index, and clear results. These are references, not rights to copy assets or dates for the exact historical builds.

- **6.mp4, 00:35.3 and 04:08:** a pale prize against the world and small illustrated cases. Borrow the shelf-to-prize hierarchy, not the older grid or tight captions.
- **7.mp4, 04:38.704–04:45.407:** discrete, saturated reel fields and a recognizable accessory at the stopped pointer. Keep the actual winning art alive through reveal, rather than cutting to a new result renderer.
- **8.mp4, 09:04.5, 09:09.5 and 09:21:** compact faceted panel, colored tier typography, action keys and diagonal SOLD. Use a distinct protected Sell confirm, add Keep, make Equip a temporary fitting preview, and retain a clear Close.
- **9.mp4, 00:12–00:18:** long color strip, visible world and gap between the two halves of the vertical marker. Keep the band clipped into the same expanding surface.

## What changed

- The Cases register uses an original folded-white geometry treatment generated locally, with dark colored tier lettering, an opaque active tier, and accent-bright previews of the exact same authored cases. Prices are subordinate to the action; the desktop rail and opening stage are aligned around the specimen. Touch stacks the case art over the seven choices when room permits, and preserves a working list/preview fallback on short views.
- One white surface surrounds the mechanical handoff from larger native 3D case to widening reel and back into the focused prize sheet. The same ViewportFrame scales at the pointer as the paper narrows and neighbors peel away. The lock, hinge and total durations are unchanged (2.64, 2.76, 2.75, 2.91, 3.04, 3.03, 3.23 seconds).
- More stage light on the hardware and a bounded set of particles form one opening beat. Legendary, Mythical and Ultimate have different mechanical chord weights and material rim accents; Ultimate adds a high overtone. No flashlight, camera shake, long extra beat or forced wait on Skip. Working SFX are layered from Roblox Studio's bundled local samples, not copied historical recordings or custom public uploads.
- The prize sheet gives the item and RAP distinct type roles. In addition to Keep and Close, Open Again starts a new locally scripted receipt. Equip shows the prize on a temporary classic Roblox-style block fitting in the same viewport, without altering the player. Sell opens protected Quicksell with amount, cancel and delayed confirm on the opposite side. On confirmation the same item receives the SOLD impression and green mock payout; repeated or stale inputs cannot grant twice. The balance and inventory are unchanged.
- Ticket Deck keeps the same rack and destinations. The wallet is a lightly translucent pearl ticket with dominant green and amber values. White icons sit over colored key faces on the charcoal rail. The non-touch desktop dock no longer jumps when the Cases panel opens. Gold overhead RAP and the settings gear are preserved.
- Seven authored case meshes are unchanged; they read larger under the new lens and surfaces. Blender was used to confirm provisional fittings for the seven original mock accessories. No additional generated bitmap or modeled crate was necessary to resolve the actual UI issues.

## Verification

Four independent implementation workstreams plus independent QA: Astra 6.3 Persistent requested for register, stage and receipts; Ultra requested for HUD and QA. The platform accepted these launch settings but did not expose per-worker runtime model/effort/usage receipts. No T3Code, Pstack, paid external APIs, separate Work or Codex tasks.

The final assembly changes one LocalScript source; all other place XML is byte-identical to the verified backup, including 14 embedded art modules. All 45 scripts compile. Detached independent fixture: 78 device/scale/wallet profiles, 468 mock receipts, 16,121 virtual frames, 8,239 pointer samples, 234 rejected premature/stale confirmations, and no dock jump across the tested layouts. Timing sweeps and visual projection estimates are separate from real Studio proof. See Authoring.


### Live Studio and playback

- Desktop at 1094×617 (1094×559 safe): seven natural opens, no reroll, the actual mesh for every tier, Keep, Equip previews, Close, Mythical Open Again and Skip, Ultimate cancel then confirmed Quicksell. Final balance **10,000 Case-Bux and 36 Tix**, one visibly acknowledged payout of **+1,250** for the sold receipt.
- iPhone 13 Device Simulator portrait 389×762 (389×704 safe): actual Studio GUI presses from Mythical opening through replay, Skip and Equip; Ultimate cancellation/reconfirmation and +1,250 SOLD; Common Keep and Close. Landscape 749×389 (749×331 safe): Uncommon opening, replay/Skip and fitting; Rare sale cancel, then confirmed +80 payout; Uncommon Keep and Close. Measured Keep button 77×48 portrait and 93×48 landscape. Player list no longer covers the landscape close corner; the short landscape wallet clears centered RAP. These are Studio device emulations, not a physical phone, production, or multiplayer test.
- A long desktop pre-final recording revealed intermittent missing non-winning ViewportFrames. The final reel keeps only its original winning live viewport and uses a shared local snapshot atlas, ray-baked from the exact same seven accessory solids, for passing items. No remote image or public upload. The final recording's 286 sampled full-width frames had zero flagged empty tile bands (163 flags before); live review also saw no empty neighbors in the final phone samples.
- The desktop export is a single 47.20s run. The mobile export is 57.43s with a cut at 27.33s from portrait to landscape. Both are 1920×1080 at 60 fps output with decoded, gain-adjusted stereo 48 kHz audio captured directly from Studio, no added sounds. Measured peaks 0.294 desktop and 0.283 mobile, both unclipped. This does not establish a constant in-game FPS.
- The exact place was reopened in Studio and played; one Studio remains stopped in Edit mode. Device Simulator reset. Temporary OBS selection restored byte-for-byte; no streaming or publishing.

Start with [Desktop gameplay](Studio%20Evidence/Rivetline%20Heritage%20R6%20-%20Desktop%20Gameplay.mp4) and [Mobile gameplay](Studio%20Evidence/Rivetline%20Heritage%20R6%20-%20Mobile%20Gameplay.mp4). [Independent QA](Studio%20Evidence/R6%20-%20Independent%20QA.md) uses raw take timestamps. [Checksums](Studio%20Evidence/Verified%20Build%20Checksums.txt) and [Studio receipts](Studio%20Evidence/R6%20Live%20Studio%20receipts.txt) identify the tested build. This is a review candidate, not visual approval.
