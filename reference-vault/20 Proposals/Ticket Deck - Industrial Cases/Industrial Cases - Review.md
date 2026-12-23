# Ticket Deck · Industrial Cases

**Visual prototype, mock data only. No production UI approval or changes to gameplay.** This branch starts from the previous playable Ticket Deck Cases preview; the verified byte-identical backup is under Backups. Prior Founders models, GPT Image study, v4/v3 and Build 11 are not edited.

## Visual intent and comparison

The chosen art reference is the purple crate in the first GPT Image board, not the purse-shaped purple Founders study. Carry its straight recessed ribs, thick captured corner shoes, dark lid seam, and the quiet contrast of thin brass rods against a large purple field. Retain one functional focal point per tier instead of adding emblems to communicate value. Change proportions, lid construction, grips, and locking hardware before adding ornament. Everyday tiers should show coated steel and durable enamel; luxury tiers should have better-finished mechanisms, not just more gold.

The hybrid is one Cases surface: a narrow selectable paper list beside a larger darker selected specimen on wide screens. The bright backdrop isn't an excuse for haze around type. Keep stable contrast on the list, allow the darker outer framing to show more of Build 11, and pin the action to the browsing surface. On compact devices use the safe area and restructure the panes instead of shrinking the desktop typography. The eight-button Ticket Deck dock and separate HUD gear are still the navigation baseline.

The focal motion is the cause-and-effect from latch to lid to reel and fixed index. Each tier has a different physical gesture and locally bounded accents, but none should stretch the reveal unnecessarily. Skip and Reduced Motion resolve the same mock receipt, Keep is primary, Quicksell remains secondary and asks for explicit confirmation. Prices, outcomes, probabilities, balances and RAP are isolated visual fixtures. No real transfers or re-rolls occur.

## References and technical boundaries

- [2017 selection](https://www.youtube.com/watch?v=dsYw2hLUANQ&t=112s), [reel](https://www.youtube.com/watch?v=dsYw2hLUANQ&t=122s), and [retained-winner reward](https://www.youtube.com/watch?v=J0zja9HJczQ&t=14s): compact paper list, colored serif case names, fixed split pointer and adjacent tiles that keep their order through the result. Timings and audio here are authored, not reconstructed from low-resolution seek stills.
- [[Visual Contract v1.0/DESIGN]] and [[Ticket Deck - Cases Visual Prototype/Start Here - Cases Visual Review]] are reference records; scope hasn't changed beyond this prototype.
- [Roblox EditableMesh](https://create.roblox.com/docs/reference/engine/classes/EditableMesh) describes client-side memory budget and security settings. [Roblox's local Content explanation](https://devforum.roblox.com/t/full-release-introducing-createdatamodelcontent-convert-editable-mesh-and-image-data-into-static-content/4541898/1) distinguishes data rebuilt during a local session from uploaded assets. No uploads, permissions changes, production monetization, or publication are authorized.

## Opening timing targets

| Tier | Mechanical emphasis | Total |
|---|---|---:|
| Common | Direct latch, quick hinge and dry click | 2.64 s |
| Uncommon | Offset catch, slightly staggered pull | 2.76 s |
| Rare | Paired clamps fire 60 ms apart | 2.75 s |
| Epic | Tall housing with heavier cam action | 2.91 s |
| Legendary | Weighted two-bolt release and slower hinge | 3.04 s |
| Mythical | Sliding lock and gentler recoil | 3.03 s |
| Ultimate | Bilateral bolts, late-start reel, heavy end stop | 3.23 s |

Motion module verification (offline, not screenshot or live proof): 7,007 sampled poses, 42 natural completions across 15/24/30/60/90/144 simulated Hz, and Skip/Cancel/Reduced Motion lifecycle checks. The normalized reel reaches exactly its settled position without overshoot and cues are rate limited to nine ticks per second. Reduced Motion uses a 200 ms dissolve to the same result, without a scrolling strip, lighting transient or dust. In-ear sound quality and on-device frame budgets must be checked separately.

## R4 live verification and handoff

[Seven-case Blender board](Rivetline%20-%20Seven%20Industrial%20Cases.png) · [Mythical close-up](Rivetline%20-%20Mythical%20Detail.png) · [True-size icons](Rivetline%20-%20True%20Size%20Icons.png) · [R4 playable local place](Ticket%20Deck%20v4%20-%20Industrial%20Cases%20-%20R4.zip) · [live Studio receipts](Studio%20Evidence/R4%20-%20Live%20Studio%20receipts.txt). Press Play in the unpacked R4 place, then open Cases. The settings gear retains the v4 controls.

- **Art transfer verified live:** all seven Desktop cases reported Authoring mesh; the register reported the authored 64 × 52 icons. Real Blender triangles, palette and the lid/latch pivots rebuild locally in Studio from embedded data; they were not replaced by primitive proxies in the seven final clips. The independent shape check covers 24,352 triangles, 2,320–4,324 per tier. No texture or mesh was uploaded. Roblox viewport lighting is not Blender Cycles; materials have different contrast and reflections between applications. Published-experience permissions and target-device budgets are untested.
- **Playback:** all seven authored tiers ran latch → lid → continuous decelerating reel → natural reward, exactly one receipt each. Keep and confirmed Quicksell returned to the register and did not change the mock wallet (10,000 Case-Bux before and after). Skip finished one receipt and did not change its result. The Reduced Motion setting reached the same result without a scrolling animation. The repeatable demo deliberately uses the same Coral Headphones fixture for visual comparisons; it is not a loot draw.
- **Camera:** first real take revealed cropped corners and clipped raised lids. R4 projects the authored geometry bounds (including moving lid and latch groups), then dissolves the lid scene briefly into the expanding reel without moving the pointer. An independent review decoded the near-full-open frame for every tier in final footage and found all seven fully in frame on desktop. Numerical QA modeled 1,260 pose/aspect combinations; this is not a substitute for hardware tests.
- **Adaptive layout:** desktop at 1094×617 (HUD area 1094×559) was side-by-side. iPhone 13 Simulator portrait at 389×762 (safe 389×704) stacked the hero over the scrolling list; landscape 749×389 (safe 749×331) used a separate Preview tab. Actual Studio Open button height was 48 UI pixels in both. Native movement controls remained visible, but the optional player list can sit above part of the header. These are simulator layout samples, not physical-device touch/thermal tests.
- **Verification:** all 45 scripts compiled. The final offline controller tested 66 layouts, 84 select paths, 462 tier selections, 3,596 clock updates and 206 mock receipts. Full native recording is separately labeled and uses real Play footage and original app audio, not the simulated clock, synthetic sound replacement or a motion mockup.
- **Preservation:** verified Build 11, v3, v4 and the prior Cases prototype checksums again. The earlier open session was saved to a separate recovery before closing; no originals overwritten. Only one Studio playtest was active and it ended in R4 Edit mode. Requested native workers used GPT-6.3 Astra Ultra or Persistent for coding, art, motion and independent QA. Actual runtime model/effort or token telemetry were not exposed. Nothing finalized, joined to the real economy, or published.

[Actual Studio gameplay with sound · 53.15s, 1080p60](Studio%20Evidence/Ticket%20Deck%20-%20Industrial%20Cases%20-%20Studio%20Gameplay.mp4). The first seven chapters cover Common through Ultimate; Skip and Reduced Motion start at 0:40, then portrait at 0:47 and landscape at 0:50. The sound track contains Studio's captured game audio; no microphone or synthetic audio was added. The phone shots document layouts, not physical touchscreen input.
