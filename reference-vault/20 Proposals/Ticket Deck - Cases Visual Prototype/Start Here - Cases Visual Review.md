# Ticket Deck · Cases visual review

**Proposal only. No artistic approval or production gameplay.** Layout, opening and case construction can be selected separately. The verified Ticket Deck v4 place, Build 11, Concept A, R1, v3 and prior case studies are not editing targets. [Backup checksum](Backups/SHA256SUMS) was verified before project changes.

## What to compare

| | Case Register | Collector Shelf |
|---|---|---|
| Intended strength | Fast, nostalgic recognition from the Cases key | Strongest showcase for the seven silhouettes |
| Desktop | Warm paper list with readable colored serif names and inline selected-row details | Charcoal rail with case forms, one selected specimen detail |
| Phone | Stays within one vertically scrollable decision surface | Scrollable shelf on narrow screens, not a shrunken seven-wide desktop row |
| Opening paired for review | Ticket Run: short hinge cue, continuous tiles under a fixed pointer, same centered item becomes reward | Hinge Reveal: actual rear-pivot motion, lined interior and a shorter item reveal |
| Best use | Recommended first candidate for ordinary play | Optional collector inspection, or a full alternative if the owner prefers it |

Keep the yard visible. Let the physical catch and artwork carry the detail; no nested cards, fake lights or confetti. Retain the Ticket Deck wallet and overhead RAP. Switch Cases and Inventory in the new preview only. Give UI scale and appearance their own gear; this is not a ninth gameplay destination. Active mock routes must not imply live inventory or spending.

## Evidence and deliberate deviations

- [Original Roblox experience](https://www.roblox.com/games/680750021/Case-Clicker). [March 2017 list](https://www.youtube.com/watch?v=dsYw2hLUANQ&t=112s), [opening](https://www.youtube.com/watch?v=dsYw2hLUANQ&t=122s), [reward](https://www.youtube.com/watch?v=dsYw2hLUANQ&t=128s). The historical paper list used colored serif labels; the reel used paired marker lines and stayed visually continuous at the result. The timing and audio here are authored, not a claim about historic playback.
- [February 2020 reel](https://www.youtube.com/watch?v=qOP2v7PzVfI&t=405s) supports trying a smaller dark opening surface; its reward sunburst is not adopted as the default. Later footage shows a separate gear. Use the owner’s dock-order correction as the present-day authority.
- [[Concept A Interactive and Keystone R2]] and [[Case Designs - Keystone]] are precedents, not approvals. Retain hardware quality, bold color fields and useful construction. Reject same-toolbox silhouettes, muted finishes and trophy-pedestal proportions. Track the casing model and tiny display silhouette as one design.
- [[Visual Contract v1.0/DESIGN]] remains the historical/Common slice reference. Showing seven selectable mock cases for visual review does not expand any economy, purchasing, real rewards or inventory scope.

## Asset path and release gate

Sculta strict-mode exported Common, Legendary and Ultimate shell/lid/seam blockouts; all validated as glTF 2 GLB and are stored under Authoring/Sculta. They are shape experiments, not the Blender detail source nor proof of Roblox material fidelity. Original temporary accessory art and synthetic sound examples are nonproduction. Do not reuse unverified catalog assets, upload, publish, or connect the case flow to currency, inventory or backend. Mock figures are explicitly not prices, odds or rewards for release.

## Production checklist (after visual selection)

- **LihFolk V2** N0075, “HUD Design,” pinned revision 43ba05dbad93e9ff4e4b06633d10260ca59f0602, lines 7–20 and 24–36: keep distinct HUD, panel and touch-control zones. Use actual rendered bounds and a single shared layout result; don't duplicate coordinates in QA.
- **Virality Skills** `skills/roblox-thumbnails/reference/what-works.md`, pinned revision 16a211a45b0d7e578614333dcab3f520a182f5b4, lines 1–21: inspired using intentional lit prop views and one clear subject per icon, not a marketing-performance claim for in-game art. No reference artwork or scripts were incorporated.
- **Impeccable criteria applied to this pass:** display serif only for case names; body/action text in the existing HUD sans, high-contrast separate ink per rarity, a single cost line, no nested card treatment, preserve one clear opening motion, and design touch targets for 48 design pixels instead of shrinking desktop labels. On candidate paper #F2E7CE, the proposed opaque rarity inks have nominal contrast ratios 5.63–13.03:1; translucent and real engine composites still require capture-based validation.
- **Opening behavior after approval:** stop on the preselected winner without an artificial near-miss. Preserve the displayed item for Skip and Reduced Motion. Keep primary, confirmed Quicksell secondary, and never imply a change in real balances or inventory in this prototype.
- **Mesh handoff:** remove tiny hardware from the icon render or bake it at reference scale; don't deploy the detailed artist meshes directly as seven live miniature viewports until geometry, mobile frame cost and material behavior are tested. A source-of-truth sculpt/render may need a separate lower-poly gameplay export.

## Historical detail to preserve · second frame pass

- [NoobJumbo715, 0:14–0:15](https://www.youtube.com/watch?v=J0zja9HJczQ&t=14s): the accessories remain in their original order while the white reward housing contracts.
- [ARaccoon, 0:14–0:20](https://www.youtube.com/watch?v=DhgAwIj3TYw&t=14s): measured position of a late adjacent tile slowed over equal seek-frame intervals. Use a monotonic settle without bounce across the winner. Exact subsecond timing and sounds are unverified.
- The actual Concept A desktop capture is at [[UI Captures/A-desktop.jpg]]. At 1920×1032 the warm sheet occupied roughly 455×527 px; cases read as rows rather than cards, with left art, color-coded serif names and inline price. Keep that relationship in Register rather than tracing pixel dimensions at every device size.

## Review files and verification

- [Seven Blender case renders](Review/Founders%20Run%20-%20Seven%20Blender%20Cases.png) · [40×32 and 64×52 icon proof](Review/Founders%20Run%20-%20Icon%20Scale%20Proof.png) · [Compare desktop/mobile openings with sound](Review/Ticket%20Deck%20-%20Cases%20A%20and%20B%20-%20motion%20study.mp4). The motion preview is an authored concept over a genuine Build 11 backdrop, **not** a Studio screen recording.
- [Playable local Studio preview](Ticket%20Deck%20v4%20-%20Cases%20Preview.zip): unzip, open the place, press Play, then choose Cases; Shelf/Register switches treatments. The separate gear holds scale, wallet placement, audio and reduced motion. HUD and world are retained, with Cases and Inventory swapped in this copy only. Studio uses original native proxy geometry; the Blender meshes have not been imported or uploaded. Edit-ready Blender and GLB source packages are in Authoring, including a compact alternate (37,000 triangles across seven cases versus 140,100 in the hero set; device performance not verified).
- [Actual Studio smoke checks](Review/Studio%20smoke.txt): verified gear, 115%→100% scale, swapped order, Case Register, reel Skip, Keep and cancelled Quicksell, Shelf natural completion and confirmed mock Quicksell. The observed wallet stayed at 10,000. Live device checks were simulator layout only, not physical touch. An initial input automation attempt started with a closed menu; the corrected smoke setup opened the menu before asserting the state.
- The separate offline UI controller harness checked 66 viewport/scale/wallet configurations, both views (132 paths) and 330 mock receipts. It is not a substitute for full live interaction tests or mobile profiling. All 31 scripts compiled using the installed headless tool.
- Independent visual review favored Register as the default. It found a wood-brace join issue (fixed in the Blender art), missing landscape Open action and reward/wallet proximity in one motion draft (revised). The native desktop first pass can still show only the first few rows without scrolling in a shorter Studio viewport. Improve visible rarity coverage at the next visual revision without shrinking tap targets. An optional offline-only patch improves the reward headphones' curved band; the attached place is the Studio-tested version.
- v4 was checked against its pre-Cases backup again. Its pre-existing unsaved Studio session was saved separately as **Case Clicker - v4 open-session recovery 20261216.rbxl** before closing it. The old place was not overwritten. Ended the mock playtest in Edit mode. No outside publishing, purchase or backend writes.
- Native worker requests used GPT-6.3 Astra Ultra or Persistent. The launch interface exposed requested settings, not independent runtime model/effort or token telemetry.
