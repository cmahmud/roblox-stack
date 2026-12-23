# Inventory · what to keep from videos 7 and 8

**Primary evidence:** local 7.mp4 and 8.mp4, 640 × 360 gameplay. The collection and the controls occupy different planes: the artwork scrolls, the action strip stays put. Accessory position matters more than extra menu chrome. These are video identifiers, not dated releases. The screen captures are private design references, not shipping art or reusable assets.

## One square carries an item

![[Inventory 8 scrolling and context.png|1104]]

**8 · 06:25.000 → 06:30.000.** First row at the top; by 06:27.783 the thumb has moved and three partial rows can be seen, but the footer and surrounding frame have not moved. At 06:29 the pointer sits on Dragon Ninja Mask, at 06:30 on Red Cola Hat. The action layer visibly belongs to each square. A hover here is not proof that touch input or that every old action worked.

- The dark-edged, angular white sheet occupies about x48–592 and y86–288 in the captured frame (85% wide, 56% high). It sits above the dock (~y301) and beneath the small wallet. The world remains visible.
- At the top of the scroll, cards begin around x78 and y101. Six columns, two complete rows. Approximately 77 px squares on an 81 px pitch; gutters around 3–4 px. The roughly 60 px dark action area is inset within a square. Height and touch target need to take precedence over preserving six columns on phones.
- Names use a close-set, bold, upright top line. No rarity subtitle. The cutout floats on its color, with an italic value, quantity and a very small gold padlock beneath or alongside. Avoid copying the low contrast, collision between tall artwork and price, or missing images. Use the same footprint for a known fallback.
- The short footer (~22 px) places name, quantity and both price directions on the blue side; the charcoal middle separates them from coral selling controls. Retain that separation, not the tiny targets. Market and jackpot are historical context only.

## Quantity, sale and recovery

![[Inventory 7 context and sale.png|1104]]

**7 · 05:15–05:18.259.** The last row contains one face. At 05:16 item-local actions replace the picture, then the direct-sale prompt shows amount 1 and 5,025 over the still-visible grid. At 05:18.259 the face is gone. The retained position makes the change legible without a page transition.

![[Inventory 8 direct sale.png|1104]]

**8 · 08:35.478 → 08:35.522.** Consecutive decoded frames show the switch from local actions to an explicit sale sheet. Amount is at the top; total CASE-BUX takes the largest line; green Sell and red Cancel split the bottom. At 08:36.783 the menu is back, and by 08:37.870 Rainbow Domino Crown reads ×72 rather than ×73. This is evidence of on-screen count change, not of persistence or a trustworthy account transaction.

**7 · 10:10 and 10:30.** The first is a scrolled collection with exposed artwork. The second has a very different “Sell For / Amount / Submit” form. Do not use the latter as a direct-sale template: it lacks the former dialogue’s total and cancel affordance. No listing or trade flow belongs in I1.

## What is new and why

Search, filtered selection, aggregate RAP, visible lock states and opt-out confirmations serve current owner requirements, not claims about the old UI. Keep the selection tied to an item, not its tile index. Preserve scroll and neighboring items when clearing an action; do not let text-entry focus, touch scrolling or an old confirmation target move a sale to the next item. A locked item is excluded even when confirmations are off. The mock sale should identify which stack changed and by how much without claiming a real payment.

**Secondary comparisons.** 6 at 01:44 uses a darker, eight-column collection and a small white thumb. Its 02:00 five-column view has a different hierarchy, so do not infer the later Inventory column count from it. 9 at 00:33.957 shows related white cut-paper framing and contiguous colored prize fields on the reel, not an Inventory reference. Keep that material language across screens.

## Method

The adjacent [frame ledger](Frames.csv) lists 17 raw 640 × 360 PNGs with decoded video times and SHA-256. The three comparison sheets crop x44–595, y80–293 without scaling and add a separate caption band. Video sections around each change were checked in sequence, not inferred from filenames. No public dates, source-asset permissions or audio attribution inferred. All measurements describe the source captures, not fixed implementation sizes.
