# Inventory I3 · Independent regression review

**Client SHA-256:** `c3da9ffb060575b2bca428326e24b0eaa9947a3224418675451bbcbbb53a7eb1`

Against this client, all 28 detached fixtures passed in the pinned empty Luau simulator. I2 was used as a failing control: selecting an item did not create TileActions. This is not a substitute for live Studio. The harness exercises real controller source with fake GUI objects, pointer events, viewports, clocks and sound calls. It cannot measure text fidelity, touch hit routing, operating-system keyboards, GPU load, actual FPS or audible output. See [[Reference checks]] for archived visual evidence.

## Interaction and scale

- **1,008 selections**: every one of the 336 stack IDs (7 local shapes with color variants) on 720p, phone portrait and phone landscape. Every action group matched the selected ID and original palette, with an item viewport, the correct Equip/Lock state, and no footer repositioning. No more than one menu was present. Touch actions measured at least 48 × 48 layout pixels; on the smallest cells, the action group can overlap the edge of adjacent stock to preserve touch space. Mobile center deviation in this traversal was at most 8 px. In all three traversals, 63 locked-sale probes were protected, 84 quotes opened for the selected row and 66 full-quantity quotes matched expected totals.
- **Stale controls:** 192 old control activations rejected across four desktop / phone variants after movement offscreen, selecting another tile, dismissing, switching modes, searching, sorting, filtering, rotating or closing. Tested a second return to the same ID with new controls. App-level and system-level reduced-motion flags blocked tween creation in pointer, tile and action checks.
- **Gesture probes:** PASS 15 input profiles 150 drag/no-down attempts blocked 60 stale after 5px scroll. Tested feedback placement beside or opposite the menu, popup reachability and desktop batch shortcuts.
- **Viewport compositing:** native A/B found the shared rounded/stroked paper host hid accessories. The visual trim is a sibling rather than an ancestor; the detached regression prevents decorating the shared hierarchy across nine desktop and phone layouts. The previous clipped-paper build fails this guard; the current one passes. This test does not prove native pixels.
- **Geometry:** 13 safe rectangles × 90/100/115% × two wallet positions = 78 configurations. Each checked the panel against modeled mobile controls, the selected overlay, header, filter list, sale controls, bulk footer, and premature confirmation. Another 51 irregular rectangle / scale combinations passed. 39 of 39 top-wallet density measurements (column count, side length, opening pool, visible count and list height) matched I2 exactly. Standard desktop 9–10 columns.
- **Preview estimates:** 271 visible sample projections. The larger projected axis covered 88.7%–91.0% of the available accessory slot. Sampled boxes and tessellated curves stayed inside the slot, not a native text / pixel measurement.

## Performance guards and data integrity

- Six full collection sweeps, 188 scroll checkpoints, 50 peak pooled tiles. Verified recycled title, role, value, quantity, equipped/lock marks, eight rarity filters, all six sorts, multi-term search and empty/reset states. Gradient fallback movement on 1,925 samples, stationary in 648 reduced-motion and 435 offscreen checks. No leftover frame handler after closing or searching to zero results.
- Per desktop and phone orientation: 17 invalid quantity strings, blank/zero/oversize rejection, no commit on keyboard Done, explicit ± and All, stale confirmations, locked mixed sales, Settings re-enable and editable quantities despite confirmation opt-out. Stress case sold 987,654,321,097 of 987,654,321,098, retaining one copy, and 1.8QD direct sale. Mixed bulk retained 21 locked stacks before deliberate unlock. Mock balances unaffected.
- Preserved Cases quote protections, navigation order and currency formatting. Sound calls stayed absent through 26 muted and present through 52 enabled sequences. This does not establish audibility.
- Geometry set: 1279 × 662, 1918 × 1022, 2558 × 1382, 3837 × 2102, 3440 × 1381, 767 × 964, 1023 × 709, 389 × 704, 749 × 331, 319 × 428, 473 × 261, 1094 × 559 and 1094 × 416.

See [[I3 detached checks.json]] for fixture digests and logs. Run a reviewed fixture in a separate scratch folder using the pinned simulator `--empty --jobs 1 --timeout 45 --heap-mib 224 --json <fixture.luau>`. Detached timings are simulator-only.
