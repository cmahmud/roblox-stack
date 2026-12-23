# Settings S1 · private historical evidence

Reference only, not publishable or reusable game UI. These crops are cut from gameplay evidence without rescaling/restoration; avoid treating archive filenames, chapter text, or Roblox Core settings as game UI proof.

| Evidence | Exact provenance | Crop (left, top, right, bottom) | Input SHA-256 | Crop SHA-256 |
| --- | --- | --- | --- | --- |
| [2019-03-02-options-archive-crop.png](2019-03-02-options-archive-crop.png) | Natalie Clabo in-game Options (vault archived gameplay still, 336×188); [4:43 chapter](https://www.youtube.com/watch?v=Zhwy7BFT_rk&t=283s) is a navigation anchor, not a reverified screenshot timestamp | (85, 55, 233, 145) | `86fcdb7527b465cc43042b6aed76b086d4932cb10360513a3e7c6fa7cb35b7e7` | `eb83f57fcf0dddaa87928bfe77d84116b0a9af3ef3a1afc3b7956e2a4c6fed08` |
| [08-00m35s000-options-dock.png](08-00m35s000-options-dock.png) | Local video 8, 00:35.000, zero-based frame 805 | (369, 298, 518, 345) | `db93d69b2513071e82078610dad910828bfea900670feaac3636e2b890ce373d` | `f96b2e50eb293aeb9a623d0145dae2b146c145320a0475bcb532d3d7421c8547` |
| [09-00m18s000-roblox-core-not-game.png](09-00m18s000-roblox-core-not-game.png) | Local video 9, 00:18.000, zero-based frame 414 | (155, 41, 485, 268) | `ecae15650ff99eebc02047f7231b74d79d4ab7f91e0f8fb29a0ff8bca72ed95c` | `3b7c3ef5c8f86ba0c24ae281e4bc137ffb512e7a50980459615d2cd5c0146b1b` |

## What the footage did and did not establish

- Archived in-game Options: one compact translucent charcoal card over the visible world, centered Options heading, four tight pale rows (3D Inventory, Radios, Skip Animation, Unwearable Items), and a small Redeem lane. Adopt brevity and familiarity, not charcoal, extremely short hit areas, or moving Shop's Redeem feature.
- Sampled 169 frames directly from local videos 6–9 at 16-second offsets plus video 9's 00:17–00:24 sequence. No open game Options panel identified in those samples. At 8 00:35.000, a distinct gray OPTIONS gear is at the right end of the full-color dock. At 9 00:18.000, the panel with Volume and Graphics is Roblox Core Settings (Players/Settings/Report/Help/Record), not Case Clicker Options. Brief visits between samples could have been missed. The separate public 2019 chapter could not be reopened through the available playback tool; the genuine screenshot is already in the project's archive.

## Design applied

- Keep one faceted white shell, compact color-coded categories and shared button depth. Pin the header, close, categories and restore controls; scroll only the interior. Interface preview should update the current HUD/world immediately without scaling the control being dragged, and the highest permitted scale/transparency must not hide Settings or reset. Core Settings ownership remains explicit.
- Pinned Virality v0.9.0 public JSON (supplement, not original history): adopt visible current percentages from Adopt Me! `settings` v2 and stable category controls / explicit Master versus sound roles from Crash Engine `audio-settings` v2; reject the 1091-pixel wide canvas and extra channels. Reject Anime Champions X `settings-effects` v2's 1470-pixel dashboard/search density. No gallery, code, SVG, or creator art imported.
- LihFolk V2 N0089/N0071: keep scroll/reflow separate from slider drag, update the thumb and value unramped while held; support tap/step and visible focus. N0086/N0087/N0667: observe safe insets, distinct layout from input, true 48 px hit regions, floor text at 12 px, and permit reset without using the scaled/transparent HUD.
- Impeccable review: distill each setting to a readable name and a single value; show a short explanation only for lock/monetization or destructive filters; avoid broad dashboards, repeated nested cards, and destructive action ownership confusion. Auto-Sell requires explicit enabled state AND the RAP limit (inclusive) AND selected rarity; locks override it; invalid/empty rules sell nothing; Rebirth remains mandatory confirmation.
