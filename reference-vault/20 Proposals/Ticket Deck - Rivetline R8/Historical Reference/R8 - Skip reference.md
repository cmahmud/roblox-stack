# Rivetline R8 · How the original Skip worked

With Skip on, change the prize, not the window. The historical clip shows one stationary, shallow reward with a predictable Open button under the cursor. No second reveal, reel, or lid animation separates two outcomes.

![[R8 - Skip reference sequence.png]]

## What the footage establishes

- **00:06.700–00:06.767 · F201–203.** The first reward replaces the case selection directly. The white panel, title, green amount and actions appear on F202, while the register is already sliding down behind it. The Bluesteel Fedora becomes visible on F203. The clip shows no requirement to wait for a case or spin to finish.
- **00:07.967 · F239.** In the unzoomed view the white panel occupies approximately x200–440 and y60–190 of a 640×360 frame. The center is well above the screen midpoint. The accessory dominates the open white space. Open remains in the lower left of the panel. [[R8 - Historical reward footprint - 07.967.png|Unzoomed crop]].
- **00:37.233–00:48.900 · F1117–1467.** During a steady editorial zoom, 57 distinct name changes are visible over 56 intervals, each 5–8 frames. Median spacing is 200 ms; mean spacing is 208 ms. This is recorded throughput, not a prescribed cooldown or proof of event latency. The blue button and surrounding title stay in place. [[R8 - Historical reward - 38.900.png|Zoomed reward]].
- **00:49.100–00:52.400.** An editorial cut shows the original pass listing, *Skip Case Animation*. The listing reports an update on March 26, 2017; this does not date the footage. [[R8 - Pass description - 50.500.png|Listing at 00:50.500]].
- **00:55–01:04.367.** Back in the full viewport, the footer and reward window stay fixed again. These shots place the wallet at bottom left. Use videos 7–9 instead for the newer top-center wallet and the owner's requested Tix addition.

## What to keep and what to improve

1. **Stable target.** Keep the entire reward container, Open Again position and focus intact. In Skip mode, the first Open enters Reward directly. Each deliberate Open Again activation changes the artwork, name, mock quantity and value immediately. No blank interval, re-entry animation, artificial lock or automatic opening.
2. **Color and hierarchy.** The 39.000 s zoomed sample measures approximately #FDFDFD white, #383838 name ink, #A9D4FB Open, #F2707F Sell, #84C982 Equip, #F27084 Close. Sampled colors vary slightly due to recording compression. Use readable darker ink on light faces rather than copying low-contrast white text. No additional rarity word is needed.
3. **Different from the source by design.** Some historical thumbnails trail the text by one frame. Avoid that flicker. A variable ×N beside the name, an in-session switch, protected Sell, and the established geometric paper are intentional R8 requirements, not inferred historical controls. This clip shows no reliable evidence of a separate quantity value, ownership count or in-game switch. No purchase, inventory grant, account entitlement or automation.
4. **Audio.** The source is dominated by narration in the sampled reward passages (00:05–14, 00:36–42, 00:46–01:05). An isolated game cue cannot be confidently identified. Use one short original or permitted confirmation per tap, without stacking the physical opening or reel audio.

## Source and measurement

Owner-supplied `videoplayback (1)(1).mp4`, 14,050,703 bytes; SHA-256 `5c624bc23bd7edc310a41d6c5b226fc816de5b5885ed2e4e170d898294e72377`. 640×360, 30 fps, 7,904 frames, approximately 04:23.47, 44.1 kHz stereo AAC. Private reference only. No historical game assets, sounds or footage are embedded in the build.

Frame numbers are zero-based. The fixed zoom from F1116 through F1472 was decoded consecutively. The name crop x129:535, y58:92 changed by more than 7 of 255 mean absolute channel levels on 57 frames; all coincided with a price-region and art-region change. Header and footer changes stayed below 1.21 and 3.74 respectively. F1473 is a cut to the pass listing, not another reward. See [[R8 - Skip cadence.json|frame indices and measurement windows]]. The remaining non-game material is not a visual reference.
