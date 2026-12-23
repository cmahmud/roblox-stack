# Case Clicker — Heritage Art Pass

**Status:** reviewable local prototype. Not approved or published. Concept A, R1, Keystone and all previous places remain unchanged. The saved Gallery file still matches its baseline SHA-256.

- [Native Studio place](../../UI%20Prototypes/Case%20Designs/Case%20Clicker%20-%20Heritage%20Art%20Pass.rbxl)
- [Historical frames, Gallery, generated references and actual Art Pass captures](../../UI%20Prototypes/Heritage%20Art%20Pass%20Review/Heritage%20Art%20Pass%20-%20Evidence%20and%20Comparisons.pdf)
- Prior design: [[Case Clicker - Heritage Gallery Pass]] and [[Case Clicker Gameplay Evidence 2017-2020]].
- Existing modeling methods and measurements: [[Sculta Blender Case Benchmarks]].

## Reusable image-led workflow

1. Start with observed gameplay, note the year and source, and specify the relationship to preserve. Don't recover rules from a still. Case opening uses the [March 2017 reel](https://www.youtube.com/watch?v=dsYw2hLUANQ&t=122s): continuous rarity strip, centered marker, visible world. The [March 2019 trade](https://www.youtube.com/watch?v=Zhwy7BFT_rk&t=136s) separates giving and receiving. The [February 2020 Market](https://www.youtube.com/watch?v=qOP2v7PzVfI&t=147s) prioritizes accessory art and green prices; the [Shop](https://www.youtube.com/watch?v=qOP2v7PzVfI&t=362s) shows an illustrated two-pane interior. See the evidence note for inventory and rebirth. This pass does not add independently verified 2021 observations.
2. Generate competing visual treatments before moving UI. Use generation for art and composition, not interface text, economics, item configurations or copied original assets. Compare density and how much world remains visible. This pass favors the dark 2020-style shelves for inventory, trade and market; the reel retains its pale strip and strong colored tiles.
3. Edit a chosen reference rather than redrawing from scratch. The cobalt icon kept its palette, twin clasps and front diamond; the edit strengthened the lid seam and recessed handle. Generate isolated original sprites for products/benefits, then judge each at its real pixel size, with clipping and alpha checks.
4. Block out shape in Sculta using the visual reference. Refine highlights, topology and materials in Blender when needed. In this Common study, the existing Sculta shell gained a darker split seam and contrasting enamel/ivory badge; Blender refined latch bevels and metallic material. New GLB and Blender source are in `Common 3D Study`. The new mesh was checked in Sculta/Blender, not inserted or verified in Studio, and does not replace Keystone. The illustrated reference is squarer; keeping the lower reinforced case silhouette is a deliberate departure. Legendary was a design handoff only.
5. Rebuild candidate UI as live components. Product name, prices, filters, actions, curves and reward logic stay live; do not embed them in generated backgrounds. Two local original 48×48 RGBA Shop sprites render via [EditableImage](https://create.roblox.com/docs/reference/engine/classes/EditableImage) with one cached bitmap each at runtime and a fallback mark if image creation fails. No external asset upload or settings change. Published-experience behavior was not tested.
6. Compare at matched viewport against the real artefacts. We kept the light reel and condensed its header, adopted dark inner accessory tiles but not the concept's heavy outer texture, kept the existing live inventory/trade/market data, and retained project rules instead of generated labels, currencies or capacities. Reviewed actual Studio capture pages plus native mock behavior.

## Native workers and QA

One worker requested Astra Persistent and independently executed ChatGPT native image generation, producing the opening board. Two other workers requested Persistent (UI and 3D handoffs); an independent art critic requested Ultra. Worker model/effort were accepted request settings, not attested observations. Native image generation and a reference-based edit returned images but no model ID. No T3Code model, paid external API, publication, or settings changes.

Desktop checks passed for the six art interfaces, two visible generated Shop rasters, natural opening retaining the winner, Skip/equip, trade one-shot, Market purchase, Tix purchase and lock/bulk sale. Rebirth was captured live; this pass did not separately test production data or real purchases. Final resource snapshots/logs are beside the review. Only the local art place was saved. Finish any later test before closing Studio; one active Studio instance was retained.
