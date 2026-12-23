# Sources, versions and method

[Back to index](00%20Start%20Here.md) · [Source inventory](Source%20inventory.csv)

Primary inputs are the nine user-supplied MP4s named below. Timestamps throughout are **offsets into the named local recording**. See the native-size uncropped images (usually 640×360) and the frame ledger requested/decoder offsets; source-resolution text can still be blurry. Exported atlases and video sequences are private design references, not licensed assets. The same source file may cover several screens. Platform chrome, player chats and effects are not game-interface specifications.

## UI families, not claimed release dates

| Visual family | Recording | Diagnostic differences and useful offsets |
|---|---|---|
| A · White text dock, charcoal prize | 1, 3, 4, videoplayback | Five tab labels with little color rules, separate lower-left Case-Bux, bright abutting reel tiles. `1` 02:05 selector and 04:44 reward; `3` 02:17.5–02:18 same item crosses from reel to result; `4` 07:35 trade; `videoplayback` 01:04 inventory and 11:18–11:41 trade. |
| B · Expanded white text dock, bright reward | 5 | Market makes six tabs; 02:49 selector still opens along Cases; 05:47 bright centered reward, not A's plain charcoal. Backpack details visible ~04:50. |
| C · Narrow charcoal text dock | 6 | Text and color rules persist, now on charcoal with Jackpot and a gear, separate small wallet. Illustrated selection and bright result. 00:35 shows the changed prize treatment; 01:55 has the centered translucent inventory. |
| D · Icon dock, top wallet, faceted panels | 7, 8, 9 | Eight saturated illustrated buttons and a narrow ticker, top-center wallet, stronger framed panels. `7` 00:48–01:28 offers and 05:15 backpack; `8` 09:03–09:22 purchase prompt, reel, reward and sold state; `9` 00:06–00:13 two opens and ~06:27 case sheet. White faceted rewards explicitly visible in `8` and `9`, not proof that every panel is the same. |

These are likely relative design generations, but overlapping details are visible: `5` already pairs a white result with the white rail. No upload time, download order, file number, map change or Figma-era intuition proves the public release year. File attributes contained GoogleVideo delivery URLs, not usable watch IDs. A comparison against the prior public still atlas found no confirmed exact match (a one-frame candidate for `3` did not survive sequence checking). No uploader attribution was guessed.

## Context from separately dated material

- [Original Roblox place, Skilled Studio LLC](https://www.roblox.com/games/680750021/Case-Clicker) identifies the game, not what any one historical video contains.
- Previously archived public contextual references: [March 2017 white dock, register and retained neighbors](https://www.youtube.com/watch?v=dsYw2hLUANQ&t=115s), [May 2017 separate charcoal result and stacked trade](https://www.youtube.com/watch?v=-EhHBWCaWuY&t=600s), [June 2018 compact dark selector/reel and added Market](https://www.youtube.com/watch?v=85DNjNpyQHY&t=36s), [March 2019 stacked trade and options](https://www.youtube.com/watch?v=Zhwy7BFT_rk&t=136s), and [February 2020 compact reel/reward](https://www.youtube.com/watch?v=qOP2v7PzVfI&t=405s). These links are publication context only; they are not claimed to be the local downloads or an exact build chronology. See [[Case Clicker Gameplay Evidence 2017-2020]] and [[Case Clicker - Historical Visual Atlas 2017-2021]].
- The old static place candidate in the earlier vault notes is not rights or version evidence. No legacy scripts were executed, and no game changes were made.

## Motion and audio

Parallel reviewers decoded the actual local videos and inspected chronological sheets and denser interaction windows, not podcast transcripts or YouTube title/thumbnail evidence. Source clocks are local; frame spacing and recording edits limit animation timing. Longer holds may be menu choice, loading, or uploader behavior rather than intentional animation. No physical latch or lid sequence was observed in the historical examples studied here.

The [full-track audio coverage table](Sequences/Audio%20coverage.csv) distinguishes supported audio streams from useful audio. All nine contain stereo audio streams, but much of the content is very quiet. `5` decodes to digital silence throughout; `6` has one short faint transient rather than a usable opening sample. `7` 04:38–04:49 and `8` 09:03–09:10 are digitally silent during useful case sequences. In audible clips, quiet dry taps, scuffs and little swishes occur during both moving reels and stationary prizes. The same ~100 ms waveform occurs at `3` 02:14.780 and `9` 00:21.871 with roughly **0.997** normalized similarity despite different UI states. Likewise `3` 02:18.320 and `9` 00:09.853 (~**0.994**). Listened samples and sound overlap do not authenticate a historical “tick per tile” or winner chime. R4 sound is original to the prototype; it need not imitate those mixed recordings.

**Tooling boundaries:** requested native GPT-6.3 Astra Persistent for longer video reviews, Astra Ultra for additional clip and independent visual/R4 reviewers. No independent runtime model/effort/token attestation. No T3Code or paid API. No live Studio session needed for this research. No physical-device play, audio asset extraction for reuse, gameplay balancing or publication.

All nine files had targeted audio excerpts spot-checked by at least one reviewer. A [second waveform/state comparison](Sequences/Audio%20-%20shared%20hits%20across%20modes.jpg) verifies the same knock near 1.mp4 04:41.693 (reel), 4.mp4 00:18.560 (Backpack), and videoplayback.mp4 11:17.882 (trade composer). A separate swish matches in 4.mp4 00:15.141 (Backpack). Evidence argues against using these recordings to turn “reel click” or “win sound” impressions into asset specifications.

For scale, 1.mp4 has a slower recorded family: its lane appears near 02:05.963, starts sustained travel at 02:08.333 and reaches the prize at 02:16.741. Other families show ~2 seconds of visible movement inside a ~4.5–5 second complete strip state; stationary bounds and long manual receipt holds matter. See the timing CSVs in the [clip-by-clip logs](Source-logs/Clip%20Index.md). Do not conflate long historical VOD clocks with a single beat to copy.

## Coverage denominator

| Set | Decoded video frames | Chronological inspection |
|---|---:|---|
| 1 / 3 / 4 | 52,807 | 1,928 one-second samples, with finer opening, equipment and trade windows |
| 5 / 6 / 7 | 32,317 | 400 approximately four-second timeline samples plus targeted scene/interaction sequences |
| 8 / 9 / videoplayback | 52,562 | 2,220 one-second samples, with high-frequency reel checks and frame-timed captures |
| R4 comparison | 3,189 | Full chronological half-second sample review plus denser transition samples |

The work covered every source from start to finish via decoded sampling, not human-style playback of every frame at 1×. Audio was decoded across all sources and heard in targeted excerpts where available, not listened to continuously.
