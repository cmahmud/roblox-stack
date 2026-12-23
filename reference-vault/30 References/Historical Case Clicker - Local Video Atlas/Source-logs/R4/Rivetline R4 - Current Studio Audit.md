# Rivetline R4 · What to keep, what the opening is missing

**Read-only review · 16 December 2026 · Ticket Deck v4 · UI-only, all numbers and items are fixtures.** This is evidence for a design decision, not approval or a build change.

The **case** gets an excellent introduction. The **prize** gets a small caption. The most useful change would be to hand visual priority from the physical lock to the accessory, preserving the fixed winning position. In the older footage it is the accessory, not the reel housing or the name of the case, that players remember seeing when the motion stops.

Source: [[Ticket Deck - Industrial Cases - Studio Gameplay.mp4|R4 Studio recording]], under 20 Proposals → Ticket Deck - Industrial Cases → Studio Evidence. All R4 times are **mm:ss.sss** from the beginning of that edited recording, not elapsed times in the engine. The stills preserve its framing and chapter labels. The mobile segments are Studio Device Simulator, not physical devices.

## 1 · Register and hardware

![[R4-28.500-mythical.jpg|880]]

At **00:28.500** the violet ribbed shell is already legible before reading the label: large uninterrupted fields, useful rib shadows, brass rails, one obvious lock. The warm paper carries seven restrained colored serif rows and right-aligned prices. The dark preview gives saturated cases somewhere to stand out. Retain that contrast and a single strong green Open action.

- [[R4-00.500-hud.jpg|00:00.500 · HUD]] shows 10,000 Case-Bux and 36 Tix. The wallet disappears on selection. In **3.mp4 02:14.8** the lower-left balance remains visible through the reel, and in **9.mp4 00:09.9** the top wallet does too. Show the available mock balance next to the cost, not a second large floating wallet.
- The selector takes roughly **66% of the playable width × 73% of its height** in the Mythical desktop frame. This is a bounding box, not a measure of opacity. The list and model are worth that space; the extra caption repeating the tier and describing the mechanism competes with both. Replace explanatory text with a useful close view of the actual release.
- **Typography:** R4 source uses Antique for case names, SourceSans-family prices and buttons. Keep the personality in the colored names, keep numerals sans, and let one receipt line carry the item name at least as prominently as the Open label. Do not treat these font names as evidence of the exact historical fonts.
- **Transient model swap:** [[R4-06.500-uncommon-proxy.jpg|00:06.500 · green placeholder]] → [[R4-07.000-uncommon.jpg|00:07.000 · final shell]], and [[R4-17.000-epic-proxy.jpg|00:17.000 · yellow placeholder]] → [[R4-17.500-epic.jpg|00:17.500 · final shell]]. A different case silhouette flashes for about 0.15–0.17 s. Prefer a prewarmed same-model still, or hold the last stable view until its replacement is ready. Never let a late preview overwrite a newer selection.

### Seven openings, with navigable stills

First visible change in the recording, approximately one frame precision, **not** internal event times. “Receipt” means the first visible Keep/Quicksell state. The final column is the first return to selection. Other than Ultimate, the sample returns through Keep.

| Tier · preview | Visible construction | Unlock starts | Reel appears | Receipt | Back |
|---|---|---:|---:|---:|---:|
| [[R4-02.000-common.jpg\|Common]] | Blue slatted crate, center catch | 00:02.567 | 00:03.183 | 00:05.183 | 00:06.117 |
| [[R4-07.000-uncommon.jpg\|Uncommon]] | Green enamel trunk and offset catch | 00:07.650 | 00:08.333 | 00:10.400 | 00:11.333 |
| [[R4-12.000-rare.jpg\|Rare]] | Low red courier body, twin clamps | 00:12.883 | 00:13.483 | 00:15.633 | 00:16.600 |
| [[R4-17.500-epic.jpg\|Epic]] | Yellow upright shell, cam and inset handle | 00:18.117 | 00:18.867 | 00:21.017 | 00:21.950 |
| [[R4-23.000-legendary.jpg\|Legendary]] | Black/gold barrel lid | 00:23.483 | 00:24.333 | 00:26.517 | 00:27.450 |
| [[R4-28.500-mythical.jpg\|Mythical]] | Violet ribs, brass quarter-turn | 00:28.967 | 00:29.717 | 00:31.967 | 00:32.933 |
| [[R4-34.000-ultimate.jpg\|Ultimate]] | Sloped orange/gold strongbox, twin clasps | 00:34.450 | 00:35.383 | 00:37.683 | 00:39.533 |

[[R4-03.000-common-lid.jpg|Common 00:03.000]] · [[R4-29.500-mythical-lid.jpg|Mythical 00:29.500]] · [[R4-35.300-ultimate-lid.jpg|Ultimate 00:35.300]]. Distinct mechanical signatures are valuable new craftsmanship, **not** proof that historical openings used hinges. Keep those signatures short. Mythical's brass rotates clearly, but the opening case changes scale and position as the selector disappears. A shared pivot through the transition would keep it easy to follow.

## 2 · What happens between release and reward

![[R4-30.000-mythical-run.jpg|880]]
![[R4-32.000-mythical-reward.jpg|880]]

**Watch the middle, not the caption:** [[R4-03.500-common-run.jpg|00:03.500 · run]] → [[R4-04.300-common-approach.jpg|00:04.300 · approach]] → [[R4-05.500-common-reward.jpg|00:05.500 · receipt]]. The cream strip contracts from about 82% to 45% of the game width on this desktop capture. The winning ticket stays at the same index, neighbors survive, and the accessory is not swapped mid-reveal. Preserve that continuity and the clean slowdown. The lock-to-receipt span is about 2.62–3.23 s across the seven examples. The exposed reel accounts for 2.00–2.30 s.

**What loses the historical feeling:**

1. **Rarity is hard to see in motion.** In **3.mp4 02:14–02:17** accessories cross long uninterrupted blue fields with contrasting rare interruptions; **5.mp4 05:23–05:27** shows a darker, gold-heavy run; **9.mp4 00:08.4–00:12.4** shows violet giving way to cyan. R4 mostly presents neutral tickets with narrow bottom stripes and small brass diamonds. Try a continuous colored field behind each cutout and a short split gold line above and below center. Keep the middle of the item unobscured. Match rarity with a readable label at rest.
2. **The outcome lacks variety.** Cap, headphones, glasses and crown recur across all seven, and the central prize is always Coral Headphones. That is intentional fixture behavior, not an odds defect. Compare silhouette variety in the contact sheet below. Test additional permitted placeholder silhouettes and a few scripted prize compositions, including a low-contrast item and a long name. Keep deterministic outcomes, no inventory changes or random backend.
3. **The win is physically split.** The tiny heading “Reward”, centered ticket and dark footer have large gaps through which the avatar can compete visually. In **3.mp4 02:18** the gray panel names the win above the art, with green value beneath. In **9.mp4 00:21.87** a light faceted panel says “YOU UNBOXED..”, names the item and count, gives a green value, then shows the cutout and actions. These are different versions, not a universal receipt. Let the same winning item enlarge in place, dim neighbors, and close the gap to one coherent name, value and action group. Remove the detached generic heading. Keep a visible route back to another opening.
4. **Timing deserves a comparison, not a blanket slowdown.** Older examples run longer, but static holds, repeated opens and edits complicate comparisons. R4's last tick can precede the seating cue by roughly 0.7 s. Test one variation in which the remaining approach has perceivable travel and the final cue lands exactly at center. Do not append a second wait or force players through the entire animation.

## 3 · Actions, safety and small screens

![[R4-39.000-sale.jpg|740]]

- **00:38.617–00:39.533** changes from the neutral Quicksell… entry to a red confirmation with Cancel. The destructive target occupies the same position as the entry. A rapid second tap could confirm unintentionally; this is a risk to test, not an observed loss. Require a new deliberate action and separate target, with one inline “Sold” acknowledgement. **8.mp4 09:21** shows a historical sale status on the receipt itself. Make **Keep** the default. Distinguish mock RAP from the mock sale quote, ideally with obviously different sample values.
- **Skip:** [[R4-42.667-skip-button.jpg|00:42.667 · available]] → [[R4-42.783-skip.jpg|00:42.783 · receipt]] → [[R4-43.000-skip-result.jpg|00:43.000 · stable]]. **Reduced motion:** [[R4-44.500-options.jpg|00:44.500 · settings]] → [[R4-46.000-reduced-reward.jpg|00:46.000 · receipt]]. A short fade replaces the run in the reduced segment. Keep a one-time Skip separate from the persistent setting; **3.mp4 02:14.8** and **9.mp4 00:09.9** display an invitation about future animations.
- [[R4-48.000-portrait.jpg|00:48.000 · portrait]] stacks the small preview above the scroll list with the action anchored. [[R4-51.000-landscape.jpg|00:51.000 · landscape]] switches to a list plus Preview control. The Roblox player overlay sits close to the close target. Check it with a larger server list and localized text, then test all seven rows, the last row under the footer, and the reward/confirmation at touch size. The accompanying Play log records 389 × 704 and 749 × 331 safe canvases with a 48-pixel Open button in both. These final frames show the layouts, **not** a full touch playthrough.

## 4 · Sound: heard versus measured

**Direct listening, R4 capture:** a pitched pair of short taps, a more subdued hinge/impact gesture, a series of discrete high taps, a gap, then a lower seating accent. Common: pair near 00:02.71/02.81, ticks around 00:03.33–04.25, lower impact near 00:04.97. Mythical: pair near 00:29.12/29.31, run 00:29.87–30.87, seat/accent near 00:31.66/31.76. Ultimate: pair near 00:34.64/34.88, run 00:35.55–36.53, seat/accent near 00:37.35/37.42. Times are approximate in the recorded mix. Source inspection separately shows repeated pitch variations of bundled volume_slider.ogg and action_jump_land.mp3 with tick throttling. This is not original historical foley.

**Direct listening, historical excerpts:** **3.mp4 02:12–02:19** has intermittent hollow pattering around 02:14.1, 02:14.78–17.46 and airy short scuffs around 02:17.85, 18.32 and 18.81. **9.mp4 00:08–00:15** has similar clustered knocks around 00:08.73, 09.05, 10.72, 12.41 and 12.73, and short swishes near 00:09.85, 11.60 and 13.14. These overlap both moving and stationary visuals. **8.mp4 09:03–09:10** is silent in this copy: the seven seconds decoded to 308,700 zero-valued PCM16 samples per channel at 44.1 kHz. This does not prove the game had no sound.

![[R4-cross-source-audio-evidence.jpg|940]]

**Independent waveform check.** Frame order, left to right: top row **3.mp4** 02:03.84, 02:14.78, 02:18.32; bottom row **9.mp4** 00:08.73, 00:21.87, 00:09.85. Each is the nearest decoded visual to the audio landmark. A 100 ms mono 16 kHz excerpt starting 35 ms before each landmark was compared by normalized, mean-centered correlation at the matching lag.

- The knock in **3.mp4 02:14.780** on the moving strip matches **9.mp4 00:21.871** over static Bombastic Headphones (≈0.997); it also occurs in **3.mp4 02:03.840** over Clown School Dropout (≈0.999).
- The swish in **3.mp4 02:18.320** on the Phoenix result matches **9.mp4 00:09.853** over the reel (≈0.994).

**Additional spot checks across the remaining six recordings.** The knock from 3.mp4 also matches **1.mp4 04:41.693** during a red/black reel (≈0.999), **4.mp4 00:18.560** in the backpack (≈0.983) and **videoplayback.mp4 11:17.882** in the trade composer (≈0.994). The swish from 3.mp4 matches **4.mp4 00:15.141** in the backpack (≈0.993). In the decoded 16 kHz mono excerpts of **5.mp4 05:21–05:30**, **6.mp4 00:29–00:37**, **7.mp4 04:39–04:46**, all samples were zero. These are window-specific observations only.

The shared waveforms support recurrence but **do not establish their source**. These clips cannot establish a mandatory sound per ticket or a historical jackpot fanfare. Do not sample them. Use an original restrained family of latch, passing and seating sounds; ensure all three states remain clear muted.

## 5 · Acceptance checks for a later UI-only pass

1. Cold-switch green to yellow to purple: no unrelated silhouette, no late preview, readable price and remaining mock balance.
2. Pause a muted capture mid-strip and at settlement. A reviewer can identify the pointer and rarity changes, then name the exact winning accessory and quote without hunting around the screen.
3. Compare standard, Skip, and reduced motion on the same fixture. All three show the same item, value and disposition options; no delayed extra sound or second receipt.
4. Repeated tap on Quicksell cannot commit an unintended second step. Cancel restores the identical receipt. Any mock Sold state is visible without adding real transactions.
5. Check short landscape and portrait with native overlays, a long two-line item name, large mock numbers, and accessible tap targets. No inference about physical-device performance from a simulator image.

**Review provenance:** 53.150 s, 3,189 frames at 60 fps, 1920×1080 share export, not a native 1080p render. Full video decoded, chronologically inspected at half-second intervals with finer transitions, full mix reviewed in decoded mono segments. Supporting files: Studio Evidence → R4 - Live Studio receipts.txt; Authoring → Native R4 → Industrial.Cases.client.luau (fixtures ~534–546, preview loading ~845–993, motion ~1030–1097, sound ~1160–1247, layout/reward ~1305–1657). Current movie SHA-256: `fc455125c213db6a6618c9c4f396131d52e8ee80b5ad2fe3f871962a19127a30`. Historical clips are identified by local filename in ROBLOX → Video Examples; publication dates cannot be inferred from filenames. No previous build, recording, or source was changed.
