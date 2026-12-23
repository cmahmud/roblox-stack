---
status: owner design review
build: 11 (unchanged)
---
# Ticket Deck v2 and three new HUD directions

## Decision
RAP is not spendable currency and is not in the HUD wallet. It is presented below the username in a tightly cropped overhead tag. The block avatar and @Rook are illustrative; the world comes from authentic Build 11 captures (Ridge and Moonhollow). This is not a running billboard or client demo. For any future implementation: occlude behind walls, fade by distance, cull overlapping labels and prevent an eight-player crowd from obscuring the scene. The controls still expose all eight Case Clicker destinations. No production UI, economy, asset upload or Studio save.

| Concept | Visual treatment | Case-Bux and Tix | Motion |
|---|---|---|---|
| Ticket Deck v2 | Carbon spine made slightly more translucent. Base paint now 49% opaque (51% transparent) vs 57% before. Dense local copy backing, no blur. Cut ticket key with mint seam. | A two-piece receipt and Tix stub above the primary key. No RAP slot or dead middle space. | Springy ticket punch, confirmed incremental count-up, a small Cases tray. |
| Long Take | Cinematic sequence of colored chapter glyphs and large mixed-case titles on one flank, much more clear screen. Landscape splits the chapters. No camera overlay, crosshair or letterboxing. | Narrow caption pair follows the mint shutter button. | Opposing shutter cuts, selected title shift, quiet chapter reveal. |
| The Assay Book | Dark plum hinged folio with saturated die-stamped inset medallions, antique brass binding, and an active page corner. 2×4 desktop becomes 4×2 mobile. | Numbers live in the folio header as reference plates. | Jade seal presses into its plate; the Cases list opens by the page edge. |
| Switchback | Matte navy tapered fins on opposing flanks, shortened in reach on mobile. Punchy accent wedges and narrow italic single-line labels leave the center clear. | Separate asymmetric scoreboard, top right, fixed-width numbers. | A slight tooth inset and press return, fast non-dimming menu transition. |

## Sources, skill operations and evidence
- Actual Build 11 archived capture names: Release-Ridge.jpg and Release-Moonhollow.jpg (environment comparison, not simulated time-of-day). Full-size desktop 1440×810, phone portrait 390×844 and landscape 844×390 (24 total site mockups, plus the boards).
- Historical frame references: [2017 HUD](https://www.youtube.com/watch?v=dsYw2hLUANQ&t=100s), [2017 saturated square glyphs](https://www.youtube.com/watch?v=KLzD-mOMOC8&t=20s), [2020 inset dark control strip](https://www.youtube.com/watch?v=qOP2v7PzVfI&t=470s), Concept A, Visual Contract v1.0, and Carbon Rail R3. 
- Used the project’s critique, layout, typeset, distill, animate and audit criteria: clearer visual hierarchy, contained glyph footprints, localized contrast, fixed labels and individually meaningful motion. Avoided nested cards, full-scene dimming, glow and unnecessary styling effects. Native image generation explored four original mechanisms before clean vector-style redraw: green ticket press, dark teal compass/shutter, burgundy cabinet latch and asymmetric game-tool spring. Image backend version was not exposed. This was reference exploration, not a generated Roblox scene.
- Native GPT-6.3 Astra requested for three independent direction researchers: Persistent for cinematic, Ultra for collector and modern gaming. Actual backend model and effort were not independently attested.
- Final visual QA used glyph-core contrast on the composited archived backgrounds and a flat-white stress plate, with small-label corrections in Ticket Deck, Long Take and Switchback. Contrast QA.json has the measurements. This does not measure icon legibility or touch target collisions with real on-device controls. Switchback and Long Take should receive real mobile movement tests before either replaces a known bottom-dock layout.
- Animated GIFs use preset presses, count and reveal states. Both include phone and desktop detail. No production UI state, physics, input tests or sound implementation. In the next approved build preserve fixed hitboxes, group rapid confirmed credits, do not alter Tix on clicks, and offer reduced motion without the count-up or travel.

[[Case Clicker - Desktop.png]] · [[Case Clicker - Portrait.png]] · [[Case Clicker - Landscape.png]] · [[Case Clicker - Crystal Glare.png]]

[[Motion - Ticket and Cinematic.gif]] · [[Motion - Collector and Modern.gif]]

Keep the preceding Ticket Deck files unchanged. No changes to Build 11. No Starter workspace upgrade or Figma call-limit workaround. 

