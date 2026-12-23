# Rivetline R7 · Measured screenshot targets

**What changed:** R6 was already close to the reference reward width. The extra **height** hid the world. Preserve the small card's visual center, the reel's open middle and the single line of controls. All quantities, values and actions remain local previews.

## Measurements, not guesses

Coordinates below are approximate edge positions in the owner’s **640 × 360** captures, measured against the complete frame, including top and bottom strips. Percentages refer to the whole viewport, not the area left after Roblox insets. The archive’s video numbers are not release dates. See [[00 Owner Screenshot Index]].

| Element | Reference measurement | R7 direction |
|---|---|---|
| Wallet | [[01_HUD/9 - 05-40 - Top-center Case-Bux and overhead RAP.png\|9 · 05:40]]: x270–370, y21–41. 15.6% W × 5.6% H; center (50%, 8.6%). [[02_Cases/7 - 04-39 - Common case selector.png\|7 · 04:39]] shows the same anchor slightly higher. | Keep Case-Bux centered when possible. Fit the smaller Tix counter directly to its right. Tix is an addition, not evidence from this frame. One thin translucent layer, amount and icon only. RAP stays in-world. |
| Reel | [[03_Opening/8 - 09-40 - Colored reel alternate.png\|8 · 09:40]] and [[03_Opening/9 - 00-00 - Colored reel and geometric frame.png\|9 · 00:00]]: full width. White y53–95 and 179–221; color y95–179. 84 px contiguous squares, ~7.6 visible. Center (50%, 38.1%). | Keep the colored band, not the empty white space. Reduce each 42 px edge to **4–6% of tile height**, about 3–5 px here. Give tall accessories ~80–94% of tile height; fit wide silhouettes by width without stretching. |
| Index | The split gold pins are ~4 px wide at x320. Each enters the color by ~10–12 px. [[03_Opening/6 - 00-40 - Earlier rarity reel.png\|6 · 00:40]] instead has a full-height rule, plain white paper and an earlier, higher lane. | Keep short, stationary tips, not a line through the item. Preserve the winning image under them through deceleration and handoff. |
| Reward | [[04_Reward/9 - 01-00 - Dominus Pullum reward.png\|9 · 01:00]], [[04_Reward/9 - 02-30 - Dominus Empirium reward.png\|02:30]] and [[04_Reward/9 - 05-00 - Raw Bacon Hair reward.png\|05:00]]: x200–440, y66–192. Outer **240 × 126, 1.90:1**, center (50%, 35.8%); paper 232 × 118. | Target **37.5% W × 35% H** on 16:9 desktop, with size caps. Heading, bold name × quantity, green value at y78/93/109; accessory around y120–170. Blue open, coral sell, green equip and close at y174–186. Keep a separate Keep action and an independent close affordance. |
| Sold | [[04_Reward/8 - 09-25 - SOLD feedback.png\|8 · 09:25]]: diagonal coral ribbon over the accessory; name and card stay in place. | Confirm first, stamp only the art, show the mock payout once, never mutate the wallet. |

## Why R6 felt tall

In the R6 Studio Mythical desktop captures (2184 × 1232), the white prize sheet was **870 × 832** (39.8% W × 67.5% H; 1.05:1). On the reel the colored band was y418–666 inside a y160–992 sheet. Color occupied just **29.8%** of that height, versus **50%** in videos 8–9. Thin edges can move this above **89%** without making the accessories smaller. Keep Skip separate from the paper.

## Sizing checks, not claims of live device testing

- **1094 × 617 desktop:** the raw reference scales to a ~171 × 34 Case-Bux capsule, 144 px reel squares and ~410 × 216 reward centered near (547, 221). Keep the prize near the fixed index rather than jumping to the lower safe-area center.
- **749 × 389 landscape:** a literal ~281 × 136 reward cannot hold four comfortable touch controls, a prominent item and labels. Prefer a ~360–400 × 190–210 sheet (about 1.9:1), ~88–96 px tiles, 48 px touch targets, and guard the movement and jump zones. Shift down only as needed to clear the top bar and wallet.
- **389 × 762 portrait:** use ~90–95% width, ~1.65–1.85:1 sheet with accessible controls, ~76–88 px tiles. Show fewer neighbors rather than miniaturizing them. Center the combined wallet if the centered primary amount would clip. Restore the dock after dismissing a compact modal.

These are layout targets, not new artwork, production economy decisions, or a request to change the other interface families.
