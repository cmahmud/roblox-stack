# Studio Test v2.1.1 Phone

2026-12-20 · Private test universe 10791243107 · Studio Play. LandscapeSensor unchanged. Portrait is a forced simulator stress test. Sizes are camera viewports. PASS means visible layout, not physical touch or keyboard coverage.

| Check | iPhone 17 Pro portrait 401×778 | iPhone 17 Pro landscape 750×381 | iPad Air 5 landscape 1179×819 |
|---|---|---|---|
| HUD and wallet | [PASS](../Evidence/Studio/v2.1.1-phone-p-hud.jpg) | [PASS](../Evidence/Studio/v2.1.1-phone-l-hud.jpg) | [PASS](../Evidence/Studio/v2.1.1-phone-i-hud.jpg) |
| Shop non-owner | [PASS](../Evidence/Studio/v2.1.1-phone-p-shop.jpg) | [FAIL](../Evidence/Studio/v2.1.1-phone-l-shop.jpg) [unowned](../Evidence/Studio/v2.1.1-phone-l-unowned.jpg) | [PASS](../Evidence/Studio/v2.1.1-phone-i-shop.jpg) |
| Shop owner | [PASS](../Evidence/Studio/v2.1.1-phone-p-owner.jpg) | [FAIL](../Evidence/Studio/v2.1.1-phone-l-owner.jpg) [bottom](../Evidence/Studio/v2.1.1-phone-l-bottom.jpg) | [PASS](../Evidence/Studio/v2.1.1-phone-i-owner.jpg) |
| General locked | [PASS](../Evidence/Studio/v2.1.1-phone-p-general.jpg) | [PASS](../Evidence/Studio/v2.1.1-phone-l-general.jpg) | [PASS](../Evidence/Studio/v2.1.1-phone-i-general.jpg) |
| General Skip toggle | [PASS](../Evidence/Studio/v2.1.1-phone-p-skip.jpg) | [PASS](../Evidence/Studio/v2.1.1-phone-l-skip.jpg) | [PASS](../Evidence/Studio/v2.1.1-phone-i-skip.jpg) |
| Audio slider and mute | [PASS](../Evidence/Studio/v2.1.1-phone-p-audio.jpg) | [PASS](../Evidence/Studio/v2.1.1-phone-l-audio.jpg) [slider](../Evidence/Studio/v2.1.1-phone-l-slider.jpg) [mute](../Evidence/Studio/v2.1.1-phone-l-mute.jpg) | [PASS](../Evidence/Studio/v2.1.1-phone-i-audio.jpg) |
| Custom Tag field, color, Save Tag | [PASS](../Evidence/Studio/v2.1.1-phone-p-tag.jpg) | [PASS](../Evidence/Studio/v2.1.1-phone-l-tag.jpg) | [PASS](../Evidence/Studio/v2.1.1-phone-i-tag.jpg) |
| Radio ID, Play, Stop | [PASS](../Evidence/Studio/v2.1.1-phone-p-radio.jpg) | [PASS](../Evidence/Studio/v2.1.1-phone-l-radio.jpg) | [PASS](../Evidence/Studio/v2.1.1-phone-i-radio.jpg) |
| Custom tag, VIP, name and Value | [PASS](../Evidence/Studio/v2.1.1-phone-p-vip.jpg) | [PASS](../Evidence/Studio/v2.1.1-phone-l-vip.jpg) | [PASS](../Evidence/Studio/v2.1.1-phone-i-vip.jpg) |
| Cases | [PASS](../Evidence/Studio/v2.1.1-phone-p-cases.jpg) | [PASS](../Evidence/Studio/v2.1.1-phone-l-cases.jpg) | [PASS](../Evidence/Studio/v2.1.1-phone-i-cases.jpg) |
| Quantity picker | [PASS](../Evidence/Studio/v2.1.1-phone-p-picker.jpg) | [PASS](../Evidence/Studio/v2.1.1-phone-l-picker.jpg) | [PASS](../Evidence/Studio/v2.1.1-phone-i-picker.jpg) |
| Inventory tile actions | [PASS](../Evidence/Studio/v2.1.1-phone-p-inv.jpg) | [PASS](../Evidence/Studio/v2.1.1-phone-l-inv.jpg) | [PASS](../Evidence/Studio/v2.1.1-phone-i-inv.jpg) |
| Reel and reward actions | BLOCKED | BLOCKED | BLOCKED |
| Can't wear | BLOCKED | BLOCKED | BLOCKED |

## Failures

In iPhone landscape, open Shop → Gamepasses and scroll to the bottom. The Custom Tag line “Requires VIP · Custom tag” overlaps Details for non-owners and Customize for owners. On VIP, “Gold tag & chat prefix” runs directly into Details in both states. Reserve the action column and wrap the description. The owner Custom Tag card still opened on tap.

## Coverage limits

Used Studio mouse taps and set scroll offsets directly. Audio on landscape has a 105 px scrolling window. Slider and mute each fit at different offsets. Checked field layouts without a software keyboard. No tag save or audio playback. The inventory action popup partly covers the adjacent tile while open, but its own actions fit.

The loaded wallet had 39 of 2,500 Case-Bux, so no opening, reward, Equip, Sell or Open Again result was verified. Both inventory entries offered Equip ([second tile](../Evidence/Studio/v2.1.1-phone-i-second.jpg)). No unavailable item was present. No balance or inventory overrides.

Stopped Play, cleared CC_QA_PassOverrides, restored default desktop and original graphics levels. Edit left unsaved. No publication or purchase.

## v2.1.2

2026-12-20 · Private Studio Play. TicketDeckV4 synced by targeted edit. All 89 source lengths and CRC32s matched the canonical build. LandscapeSensor unchanged.

| Check | Result | Evidence |
|---|---|---|
| iPhone 17 Pro landscape Shop | PASS | [Non-owner](../Evidence/Studio/v2.1.2-phone-landscape-shop-nonowner.jpg) and [owner](../Evidence/Studio/v2.1.2-phone-landscape-shop-owner.jpg). VIP stays on one line. Custom Tag wraps to two lines clear of Details and Customize. |
| Shop spot checks | PASS | [Forced portrait](../Evidence/Studio/v2.1.2-phone-portrait-shop.jpg) and [iPad Air 5 landscape](../Evidence/Studio/v2.1.2-phone-ipad-shop.jpg) retain their previous layouts. |
| Common reward layout | PASS | [Reel](../Evidence/Studio/v2.1.2-phone-landscape-reel.jpg), [landscape](../Evidence/Studio/v2.1.2-phone-landscape-reward.jpg), [portrait](../Evidence/Studio/v2.1.2-phone-portrait-reward.jpg). Open Again, Sell, Equip and Keep fit. Only Keep was tapped. |
| Can't wear | BLOCKED | [New item](../Evidence/Studio/v2.1.2-phone-portrait-inventory.jpg) also offered Equip. No grant or forced failure. [v2.0.3 check 10](Studio%20Test%20v2.0.3.md) measured 40×10 text in a 43×16 caption on a 47×47 button with TextFits true. Historical evidence only. |

130 normal Click requests with distinct GUIDs at least 0.1 s apart raised 39 Case-Bux to 2,509. Opening one Common case left 9 and awarded one Duskeye Egg of the Crossroads. Stopped Play, verified QA override nil and restored default desktop and original quality levels. Edit unsaved.
