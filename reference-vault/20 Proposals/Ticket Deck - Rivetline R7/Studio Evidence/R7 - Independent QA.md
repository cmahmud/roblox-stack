# Rivetline R7 · Independent QA

**Scope:** local mock UI, not release approval. No Inventory, economy, persistent item, server, purchase or avatar changes. The parent was the only Studio operator. This review used existing source, deterministic detached fixtures and cropped Play recordings, not another Studio session.

## Owner screenshot measurements

- [[9 - 05-40 - Top-center Case-Bux and overhead RAP.png|Video 9 · 05:40]] — a single pale capsule, x270–370, y21–41 on 640 × 360. Center **cash itself**, not the pair. Tix goes beside it, the gear near the dock and RAP over the avatar. [[6 - 00-00 - Earlier translucent text dock.png|Video 6]] shows an earlier low wallet; the later placement wins. In a compact controller the native inset takes priority.
- [[7 - 04-39 - Common case selector.png|Video 7 · 04:39]] — seven historical cues: compact sheet, colored names at left, green Open key, white angular folds, large active choice, strong vertical register divider, bright pictograms underneath. R7 retains its 3D hero and separate odds instead of reproducing the flat right-hand list.
- [[9 - 00-00 - Colored reel and geometric frame.png|Video 9 · 00:00]] — uninterrupted square fields, centered gold index, 84 px colored band, ~42 px of white each side vertically. [[6 - 00-40 - Earlier rarity reel.png|Video 6]] also splits the reading field with gold. R7 intentionally trims most of the white. An accessory is fit to its dominant axis: flat visors and the mantle retain their silhouette instead of being stretched to fill the height.
- [[9 - 01-00 - Dominus Pullum reward.png|Video 9 · 01:00]] — outer prize about 240 × 126 (1.90:1) at x200–440, y66–192, centered at 50% × 35.8%. Compare [[8 - 09-25 - SOLD feedback.png|Video 8 · 09:25]] for the coral diagonal overprint. R7 puts Open Again, Sell, Equip, Keep along the foot and Close in the upper right. Sell reuses exactly the Cancel area, not Confirm, on the next screen.

## Final local build and detached checks

- Place SHA-256: `11ba0bc61adfa7a1bc32cd91180f00e0b4f0c1a9b2419f2ca1b633018a162864`. Client source SHA-256: `6a1504ef861e55a320722110d95874e2172eca2286b05733423d6f84a1426a40`.
- 13 safe canvases × 90/100/115% × 2 wallet modes = 78 configurations. Six frame cadences (15/24/30/60/90/144 Hz) distributed across configurations, not a full cross-product. 468 mock receipts, 16,121 virtual frames. 78 timed reveals retained the exact winner viewport and monotonically advanced to the stop. 0.5 logical px maximum measured horizontal centering error. No pin crept past the sheet by >1 px across 7,749 samples; 1,326 full-band samples checked frame-to-belt and art fit. The separate packed-art check counted 168 nonwinner stamps sharing one texture for seven 3D hero runs.
- Open Again, protected sale, fitting preview, reduced motion, early exit, and delayed Keep callback suppression each passed 78 times. 234 Skips, 312 reflows, 78 premature and 156 stale sale confirmations rejected; activated-guard behavior, 48px action hit size, Sell→Cancel alignment, no mock wallet drift (10,000 / 36), no late sound after cancellation. No actual screen rendering, text shaping, hardware touch, mesh loading or audio volume can be established by these mocks.
- At 100% with top wallet, logical dimensions are below. Shell dimensions omit the 2px stroke. In the 1094 × 617 preview, the 430 × 224 reward is 39.3% × 36.3% of the full playfield and centered at 50% × 37.0%, versus 37.5% × 35% and 50% × 35.8% historically. R6 on the same preview was 435 × 416. The 1080p+ cap is intentional; the prize remains compact rather than occupying a fixed fraction of an ultrawide or 4K canvas.

| Safe canvas | Prize W×H | Reel W×H | White lip each side | Case-Bux + Tix |
|---|---:|---:|---:|---:|
| Studio 1094×559 | 430×224 | 900×90 | 5 | 130×33 + 72×30 |
| Emulated portrait 389×704 | 372×194 | 372×72 | 4 | 103×26 + 55×23 |
| Emulated landscape 749×331 | 430×224 | 536×70 | 4 | 103×26 + 55×23 |
| Compact portrait 319×428 | 302×183 | 302×64 | 4 | 103×26 + 55×23 |
| Compact landscape 473×261 | 260×183 | 260×60 | 3 | 103×26 + 55×23 |
| 720p 1279×662 | 492×256 | 1100×110 | 6 | 130×33 + 72×30 |
| 1080p–4K desktop | 534×278 | 1280×128 | 7 | 130×33 + 72×30 |

## Studio recording review

The first 06:13 desktop recording ended too close to SOLD. It was excluded as proof of payout and superseded by the final build.

- Desktop 06:16:02 take: 48 marker-based frames reviewed. The wallet, overhead RAP, register, physical cases, reel and reward for all seven were visible. The register suppresses the wallet on this desktop where the two would collide, while echoing the mock balance in the register. The X, four actions, accessory, quantity and rarity are distinct. At 24.17s Solar Crown retains the value in green; at 46.53s Signal Lantern shows SOLD, +1,250 CASE-BUX, and “Mock sale · Balance unchanged”. Timings in this note are **raw take offsets**, not the delivery edit.
- In a separate sequence of 24 sampled Epic frames at 20.79–23.87s the front lock released, the lid rose, the ribbon appeared over the still-open case, and neighbors cleared as the same winner enlarged in place. The vertical-edge sentinel across 286 settled belt samples found no full-tile blanks: maximum smooth run 52 capture pixels vs ~180 px pitch. This is a visibility heuristic, not proof about unsampled frames.
- Studio device emulator, portrait 06:17:00: 23 review frames. Mythical natural → Open Again → Skip → temporary fitting; Ultimate natural → quote → cancel → quote → SOLD +1,250; Common → Skip → Keep → close. 372 × 194 prizes. The Tix capsule clears the collapsed native player list by a slim ~4 capture pixels; this should be rechecked if Roblox changes its native UI. No clipping under the notch, stick or jump control in the reviewed frames.
- Studio device emulator, landscape 06:17:42: 26 review frames. Uncommon natural → Open Again → Skip → temporary fitting; Rare natural → quote → cancel → confirm → SOLD +80; Uncommon → Skip → Keep → close. The 430 × 224 reward occupies proportionally more of the short viewport to preserve hit areas and avoid native controls. The X, title and wallet cleared the player list in sampled frames. The register scrolls when only three full-height rows fit.
- Across the final three movies: 97 UI frame samples, plus 24 Epic transition samples. Receipts #1–16 include 11 natural and 5 skipped reveals; the additional return to Reward after cancelling a quote does **not** count as another reveal. Portrait covered three tiers (two natural); landscape covered two tiers (two natural). Mobile tests used repeat and skip behavior, not all tiers, and not physical devices. No blocking visual fault in these samples. The atlas gap check is desktop-only; narrower mobile fields show fewer neighbors. Sound-loaded receipts alone are not audible-mix proof. Retain the native playback recordings and independent audio checks for that.
