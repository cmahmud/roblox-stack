# Rarity stock · I2

The reference's folded corner, not an extra badge or tier label, is the visual cue. The left return meets the main plane at 34% width and 53% height. The high point of the light sits above center and slightly to the right. All decorative layers sit beneath the accessory and text. Unobtainable is the eighth **item stock**; it does not introduce another case.

## Reuse

Use the standalone `RarityBackdrop.luau` source in this folder. There is one controller per visible surface. Mount one stock per pooled face, before foreground widgets. The face itself should be opaque. Keep the app's sibling z-order, visual stock at index 1, foreground preview and text at 3, and selection exterior at 4. Read the palette from `RarityBackdrop.Colors`. Use light ink on tier 8 only.

```luau
local clock = RarityBackdrop.new(reduced) -- getter includes Roblox and in-game preferences
local stock = clock:mount(face, row.rarity, row.id)
stock:setVisible(true)             -- once visible inside the scroll clip
stock:hover(true)                  -- optional; use false on pointer exit
stock:setVisible(false)            -- when parked, not merely when the tab closes
stock:bind(other.rarity, other.id) -- recycling; update text, artwork and badges separately
stock:setVisible(true)
stock:destroy()                    -- for a dropped slot; safe to repeat
clock:clear()                      -- before surface teardown or rebuilding all slots
```

## Paper and light

| Item | Stock | Catchlight | Seconds per cycle |
|---|---|---|---:|
| Common | 8EBEF0 | Cool satin | 9.35 |
| Uncommon | 93D6A6 | Mint satin | 8.75 |
| Rare | F2989D | Warm satin | 8.05 |
| Epic | F4D987 | Thin bevel | 7.50 |
| Legendary | D8BE7D | Ivory reflection on antique gold | 7.05 |
| Mythical | C4A2EB | Reverse violet sweep and pulse | 7.25 |
| Ultimate | F4AF78 | Two flowing gold bands and pulse | 6.20 |
| Unobtainable | 17181D | Fine silver edge across charcoal | 9.90 |

Two local 144 × 144 plates (162 KiB combined raw RGBA, excluding engine overhead) are generated lazily, once. If a plate cannot be allocated, three stationary gradient cuts preserve the faceted treatment. The fallback is a visual approximation rather than a pixel match. No image upload, texture fetch, remote call or per-frame pixel writes. Positions, masks and material recipes were authored for this prototype.

A single clock steps visible surfaces at most 24 times per second, integrating elapsed time. A stable stack seed staggers sweeps so scrolling does not produce synchronized flashes. The upper four grades have at most two drifting motes on the flanks. Reduced Motion preserves the folds and hides all animated layers; while there are visible cards the shared clock reads the setting, but no animation properties change in steady reduced mode. No visible cards means no connected clock.

## Detached checks

`run.py` constructs a temporary fixture from `stub.luau`, `RarityBackdrop.luau` and `spec.luau` using the pinned empty local Luau runner. See `Rarity QA.json` for the module digest, success logs and deliberate negative control. This is a code and state test, not a Studio FPS or rendered-pixel claim.

- Both generated-plate and no-image branches, 72 pooled tiles, 45 active and 27 inactive. A 60 Hz synthetic clock produced 440 animation steps in 22 seconds. Every grade completed at least two passes. No new display objects while animating or during 504 warm cross-tier rebinds.
- Detached reduced mode: no writes during a subsequent five seconds. With all slots hidden, zero writes across four seconds. No leftover listener after teardown. The deliberately inverted test rejects a disconnected clock, proving the check can fail.
- Estimated dark-ink contrast floor 5.46:1 on pastel stock and light-ink floor 4.82:1 on charcoal under conservative stacked hover, shade and highlight assumptions. These are sRGB model estimates, not measurements of antialiased Studio labels. Motes are confined to the artwork flanks and excluded from the text model.
