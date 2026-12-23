# Enchanted Escarpment · World Build 05

A separate local map development build. Build 04 is unchanged. The 2017 walkthrough is a historical reference, not the source of any imported map geometry.

## Brief and decisions
- Keep travel land-first. The original creek and meadow landmarks remain the center; Reedglass Lake, its eastern hillside circuit and the smaller Northwater plunge basin sit below the land routes. No boats or economy changes.
- Break out of the old rock curtain with a larger continuous native Terrain envelope. Layered peaks are now seen beyond two much lower walks, with old-style blocky timber and masonry rather than making buildings smooth.
- Bellflower Steps links lower court, smithy terrace and loft 49 studs above the foot; ramps, optional ladder cuts and the Springline bridge offer different routes. Fallen players encounter visible earth and ledges, not invisible barriers.
- Oversized foliage, spotted cap clusters and optional mushroom jumps give the valley a gently enchanted mood in daylight. The mills, falls, foliage, chimes, fireflies, ripples and small discoveries animate locally. No collider moves with a purely visual effect.
- Leave the secret off signs and checklist UI. Look for environmental cues; there is a dry way back.
- Far-bank roof colors define a destination silhouette across the lake. Homes are scenic props, not shops.

## Historical anchors
[Owner's full video](https://example.com/private-link-removed) · [June 2017 walkthrough](https://www.youtube.com/watch?v=71iXhtdRgAI)
- 04:11–04:42: cap by the approach, water fills the view, then tan passages and a torch crossing. Used as the rhythm for the original hidden gallery, not as exact geometry.
- 05:24, 06:48 and 06:54: bright oversized caps on shelves, open water with far-bank colored cottages, smaller bridge and wheel.
- 08:00–08:18: offset ladder landings and first-person discovery; 08:24, 08:31 and 08:54: steep rear silhouette, notched broad falls, covered masonry bridges and a high span.
- Reference reviewed as ordered local video frames, including half-second sequences around the waterfall. No third-party Roblox source files, uncertain assets or historical scripts were imported or executed.

## Safety and rollback
Before every owner-requested implementation pass, first check the active local Studio document for unsaved work without touching unrelated places. Save the exact authorized build when needed, then make a timestamped backup and compare SHA-256 before launching workers or editing. Do not overwrite backups. Only one Studio writer and one Studio process; stop playtests before edits. The first verified copy for this pass is under Backups, digest `ef7a4a34bc99ada4f66e29a8aa9ad57e31f6ac0430986778cd4331871c27d7bd`. Roll back by reopening the frozen previous build; do not replace it. Keep substantial ambiance and landmark animation a requirement of each world build, with gameplay proof and bounded performance cost.

No publishing, asset upload, T3Code, Pstack or paid external API. Six native workers requested GPT-6.3 Astra Ultra. Worker backend model and effort are not independently attested. Render evidence is from actual Studio, not generated concept imagery.


## Verification

Exact saved bytes: 20,775,691; SHA-256 `95d1debdaa7a7446014221ed565b99b8fd86d19cd7ba01c14ba2e572bf963363`. 5362 native BaseParts excluding Terrain; 0 invisible solid BaseParts; 0 MeshParts. Native Terrain water sampled in both basins.
- Bellflower climb: 10/10 attempted legs met arrival, height and grounded checks; 238.8 studs measured. Starts were placed for each test, not one uninterrupted spawn-to-everywhere run.
- Headwater walk: 5/5 attempted legs met arrival, height and grounded checks; 83.9 studs measured. Starts were placed for each test, not one uninterrupted spawn-to-everywhere run.
- Falls round trip: 12/12 attempted legs met arrival, height and grounded checks; 184.7 studs measured. Starts were placed for each test, not one uninterrupted spawn-to-everywhere run.
- East lake shore: 6/6 attempted legs met arrival, height and grounded checks; 227.2 studs measured. Starts were placed for each test, not one uninterrupted spawn-to-everywhere run.
- Springline bridge: 5/5 attempted legs met arrival, height and grounded checks; 78.5 studs measured. Starts were placed for each test, not one uninterrupted spawn-to-everywhere run.
- Runoff safe approach: 5/5 attempted legs met arrival, height and grounded checks; 84.4 studs measured. Starts were placed for each test, not one uninterrupted spawn-to-everywhere run.
- Across the far hillside: 4/4 attempted legs met arrival, height and grounded checks; 90.3 studs measured. Starts were placed for each test, not one uninterrupted spawn-to-everywhere run.
- Secret camera walk: 6/6 attempted legs met arrival, height and grounded checks; 65.1 studs measured. Starts were placed for each test, not one uninterrupted spawn-to-everywhere run.

See QA for measured animation data and test times. Optional mushroom jump chains, secret wading stones and all mountain-edge returns require dedicated gameplay testing. This is a review build, not final artistic approval.
