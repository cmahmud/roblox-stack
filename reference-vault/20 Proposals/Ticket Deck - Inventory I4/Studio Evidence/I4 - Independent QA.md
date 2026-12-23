# Inventory I4 · Independent regression review

**Client SHA-256:** `e688c5fb7e652493264696ea3a7e5f4c11f39bd3b45982e3b478dedf863c4452`

All 47 detached fixtures passed on the candidate source. Three intentionally failing controls are separate: I3 cannot combine filter sets or keep the picker open while changing choices, and a temporary mutated I4 source with a rounded CutPaper ancestor correctly trips the viewport regression guard. No place is altered by these checks.

The pinned empty Luau simulator exercises controller source with fake GUI objects, pointer events, viewports, clocks and sound calls. This cannot verify native text rendering, touch routing, keyboard occlusion, optical fidelity, audio level, real FPS, GPU timing or memory use. See [[Reference checks]] for actual archived imagery from videos 6–9.

## What moved

- 720p at 100%: 10 columns / 98 px, 300 px of gallery → 10 columns / 98 px, 300 px of gallery.
- 1080p at 100%: 10 columns / 128 px, 524 px of gallery → 10 columns / 128 px, 524 px of gallery.
- tablet-L at 100%: 6 columns / 91 px, 279 px of gallery → 10 columns / 91 px, 320 px of gallery.
- phone-L at 100%: 5 columns / 96 px, 150 px of gallery → 6 columns / 82 px, 186 px of gallery.
- phone-P at 100%: 4 columns / 84 px, 423 px of gallery → 4 columns / 84 px, 423 px of gallery.
- 30/39 top-wallet samples matched I3 exactly on columns, side length, opening pool, visible count and list height. Full differences are in [[I4 detached checks.json]]. Standard desktop remains 9–10 columns. The initial integration missed the landscape art minimum at 90%; the final minimum sample slot height was 25 px.

## Interaction and geometry

- **Filters:** 3,072 complete rarity/status combinations, including 1,020 empty sets and 155,832 exact membership checks. Intersection across status and search, union across rarities, mutual exclusion for locked/unlocked. 120 live UI edits over desktop and both phone orientations at 90/100/115%. Filter-only clearing retains search; clearing from no results resets both. Empty inventory describes future case rewards without a meaningless reset.
- **Bulk:** selected amount and combined RAP include every selected copy. Proceeds exclude locked stacks and the mixed-sale sheet discloses exclusions. Ten additional invalid quote, lock, mutation and replay probes blocked. Tested visible-neighbor retention on equip, lock, filtered removal, partial and full sale; a full row removed above the viewport changed scroll by one row while keeping the visible reference fixed. Checked final-row clamping and partial sales under Quantity and RAP sorts in five device profiles, including 473×261 landscape.
- **Inspection:** 117 exact name/unit/quantity/total readouts, 90 long holds without selection or commit. Tested desktop hover plus touch in both orientations. Movement, out-and-back drags, scrolling, rotation, two simultaneous keys, modal entry, closing and retired handlers cannot act on stale stacks in the exercised sequences. Application and system reduced-motion flags avoid inspection tweens.
- **Geometry:** 13 safe rectangles × 90/100/115% × two wallet positions = 78 configurations. Another 51 irregular sizes/scale combinations passed. Verified modeled control exclusions, card-local actions, filter reachability, sale controls, bulk footer and early confirm suppression.
- **1,008 selections:** all 336 stacks per desktop/portrait/landscape pass (seven local shapes with pigment variants). 63 locked quotes blocked, 84 authorized mock previews, 66 max-quantity quotes matched. Minimum tested standard phone action side 48 px. 192 stale overlay activations rejected. PASS 15 input profiles 150 drag/no-down attempts blocked 60 stale after 5px scroll.
- **Sales:** per desktop and phone orientation, 17 invalid quantities, zero / oversize / malformed entry, keyboard Done, ±, All, opt-out, rotation, expired controls, mixed locks and restoring Settings. Sold 987,654,321,097 of 987,654,321,098, retained one, then tested 1.8QD. Mock balances unaffected. Cases preference and navigation controls rechecked. 26 muted and 52 enabled sequences verified using call counts, not audible output.

## Rendering guards, not a hardware benchmark

- 279 live-fallback estimates via part corners and tessellated curves; projected fill 82.2%–97.3% of the limiting slot axis. Shared and individual gallery viewport ancestor paths are free of clipping trim in the tested hierarchy. The injected corner control failed as intended.
- 2,432 cached-art placements: actual embedded compressed RGBA bytes decoded in Python, visible alpha bounds measured for each of seven shapes against computed image rectangles, then bound to simulated image objects. Tightest modeled gap 0.99 px, fill 83.0%–98.1%. One simulated texture write across 30 reopenings, live viewports on selection and inspection, retired on dismissal and on recycle. Native image support and pixels require Studio.
- Six full 336-stack sweeps, 158 scroll checkpoints, 50 peak pooled cards. Checked recycled name, amount, value, lock, equipment and shape, eight rarity filters and six sorts. Gradient movement sampled on 2,186 active cards; stationary on 768 reduced-motion and 482 offscreen observations. No retained gallery frame listener on close or zero results.

See [[I4 detached checks.json]] for digests and logs. Each reviewed positive fixture in the replay ZIP can run with the pinned simulator `--empty --jobs 1 --timeout 45 --heap-mib 224 --json <fixture.luau>`. Negative controls are expected to return failures. Detached timings cannot be used to infer device performance.
