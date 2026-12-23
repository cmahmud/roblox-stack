# Rivetline Heritage R5

**Separate local UI review.** R4, earlier Cases prototypes, Ticket Deck v3/v4 and Build 11 are preserved. All case prices, outcomes, sale quotes and RAP are scripted fixtures. There are no purchases, item grants, economy changes, production remotes, asset uploads or publishing.

## What came from the footage

- Early [white dock and case-list example](../../30%20References/Historical%20Case%20Clicker%20-%20Local%20Video%20Atlas/01%20HUD%2C%20typography%20and%20case%20selection.md): thin lines, colored case names, visible price and real negative space around the game. R5 uses the Ticket Deck layout and its independent 3D art, not a pixel-art imitation.
- [Motion at a fixed index](../../30%20References/Historical%20Case%20Clicker%20-%20Local%20Video%20Atlas/02%20Case%20models%2C%20opening%20and%20motion.md): panels take the rarity colors instead of showing only a tiny underline; the exact landed accessory grows where it stopped. Historic motion clips support legible deceleration, not copying the stationary lead-in.
- [Reward and sold evidence](../../30%20References/Historical%20Case%20Clicker%20-%20Local%20Video%20Atlas/03%20Reward%2C%20value%20and%20next%20action.md): compact picture-led results and a visible acknowledgment when the player acts. Keep and Quicksell remain separate. The mock quote is 100% fixture RAP, no fee per the Visual Contract; disposition leaves the mock wallet unchanged.

## Implementation

- Cases retains all seven existing Rivetline Blender meshes and physical pivots, including the violet ribbed brass-cam crate. No model remodel was warranted in this pass; improved fit, light and a matching authored still remove the prior proxy swap. Three new original placeholder accessory silhouettes complement the prior four, not imported historical assets.
- Per-tier standard opening lengths remain 2.64 / 2.76 / 2.75 / 2.91 / 3.04 / 3.03 / 3.23 seconds from Common to Ultimate. Light and particles are deliberately local and short. Keep Skip and Reduced Motion distinct. Sound uses only Studio-bundled audio samples, with locally layered latch, reel, settle, and disposition cues. The historical audio could not identify a consistent tick or victory sting.
- One mock receipt per preview. The same accessory remains recognizable through the reel, result and a confirmed mock sale. The confirm target is on the opposite side from Quicksell and arms only after a short guard. Sold shows the payout as a mock receipt and returns to the register without changing the mock wallet.

## Preserved inputs

Pre-change backup: Backups → Ticket Deck - Before Rivetline Historical R5.rbxlx inside the prior Industrial Cases proposal. R4 and its backup were byte-identical before implementation: `8041255a27993fb0b2451b665db8282d13047c03a9996634f230b2ab12dbc694`. Assemble changes only the prototype controller's source inside the place, preserving all 14 embedded mesh/icon modules and everything outside that source. Revert by using the saved R4 place, not by restoring over the new revision.

Requested natives: GPT-6.3 Astra Persistent for register and reel/reward, Ultra for motion/audio and independent verification. No independent runtime model/effort/token attestation was available. No separate Work or Codex tasks or T3Code / Pstack.

## Live and offline verification

### Actual Roblox Studio Play

- Two complete desktop runs. Native-size take used **1094×619** (safe **1094×561**); the shorter editor viewport was **1094×474** (safe **1094×416**). Seven receipts per run and the authored mesh loaded for every tier. The native-size register shows all seven rows without obscuring the backdrop or replacing the Ticket Deck dock.
- Natural rewards: Harbor Cap, Bayside Shades, Coral Headphones, Solar Crown, Frostband Visor, Brasswing Mantle and Signal Lantern. Each has a distinct locally authored accessory. Confirmed Quicksell for Signal Lantern showed a red SOLD stamp and **+1,250 mock Case-Bux**, while the actual fixture wallet remained **10,000**. A repeat click at the initial Quicksell position did not sell. Skip and Reduced Motion both returned the same scripted Signal Lantern reward without changing the balance.
- iPhone 13 Studio Device Simulator: portrait viewport **389×762**, safe **389×704**, register **373×528** (seven complete rows). Landscape viewport **749×389**, safe **749×331**, register **537×248** (three complete visible rows with the selected case, scrollable for more). Open was **48 logical pixels** in both. No obscured close target or overlapping movement controls in the captured states. This is layout and rotation evidence, not physical touchscreen, GPU, or sale stress testing on a phone.
- One Studio instance, Play stopped after recording and Device Simulator reset. OBS recorded Roblox Studio video and app audio, no microphone, then original OBS preferences were restored byte-for-byte. The share video is the actual desktop run followed by accessibility and two Simulator layout excerpts. Only cropping, chapter captions, and playback level adjustments were applied. No generated or replacement video/audio.

### Independent and automated checks

- All 45 scripts compiled. Integrated dry-run: 66 viewport/scale/wallet combinations, 78 selector paths, 462 tier choices, 14,682 simulated frames, and 207 mock receipts. Additional selector fixture: 84 layouts, 588 selected-row checks, 4,116 mock affordability decisions, cold-load/rotation/listener checks. Additional reward sweep: 210 natural opens, 37,370 simulated frames, maximum 1 px center delta and all tested premature confirms withheld.
- No mandatory hold, content fetch or expensive effect was added. The real final latch/lid-to-ribbon sequences retain the original 2.64–3.23-second timing envelope, with R5 passing clicks clustering nearer the settle. Rarity tint escalates without a full-screen flash. The crop review found the purple Brasswing mantle’s tips and the lantern’s black cage legible on their fields. At some slate positions a repeated item can sit adjacent to the winning tile; distinct color/audio cues do not change the exact winner.
- Sound presence was validated by decoding stereo app output and matching transients to latch, reel, settle and sold in the recording; not a separate subjective listening certification. The pre-export peak in the clean desktop take was approximately 0.107 on a 0–1 signal scale; playback gain was raised with headroom, not substituted.

[Actual Studio receipt log](Studio%20Evidence/R5%20Live%20Studio%20receipts.txt) · [Independent visual preflight](Studio%20Evidence/R5%20-%20Independent%20visual%20preflight.md) · [Register QA](Authoring/R5%20Register%20QA.md) · [Local R5 place ZIP](Ticket%20Deck%20v4%20-%20Rivetline%20Heritage%20R5.zip)

[Studio gameplay MP4 · 56.77s, 1080p60, stereo](Studio%20Evidence/Rivetline%20Heritage%20R5%20-%20Studio%20Gameplay.mp4) · [Independent playback review](Studio%20Evidence/R5%20-%20Independent%20Studio%20playback%20spot%20checks.md). Chapters: 00:00 seven standard openings and the protected mock sale; 00:40.4 Skip and Reduced Motion; 00:48.65 portrait; 00:52.37 landscape.

![[Studio R5 - Full-color reel.jpg|720]]
![[Studio R5 - Sold and payout.jpg|720]]
