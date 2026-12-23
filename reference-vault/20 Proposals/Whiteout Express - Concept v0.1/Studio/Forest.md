# F3 · kit buildings placed (22 December 2026)

Local save only, no publication or uploads. `Whiteout Express - Forest.rbxlx`, seed 101, saved 19:46:00 EST, SHA-256 `eb05aabe6722cb08bc34c6d0feaad1bd9bc025ebec21e2516bfe28bac831eeca`. Rollback: [pre-kit-placement](backups/Whiteout%20Express%20-%20Forest%20-%20pre-kit-placement.rbxlx) (`1ee65da3…`, verified). The older sections below are history; their placeholder, sightline, triangle and lighting figures no longer apply.

## Changed
- New module `ServerScriptService.ForestKit` builds every building from `ServerStorage.ForestKitV6` with invisible collision, stair ramps, railings, lamps (few shadows), smoke and fire. No `PLACEHOLDER_*` parts remain. Lamp colour is paler and dimmer than the first pass so the orange wood keeps some contrast.
- `ForestTemplatesBuilder` rewritten around ForestKit. `generateAllTemplates` is gone.
- Flat yellow window slabs removed; windows glow through the panes. Lodge sign reads FOREST LODGE. RaiderBeacon is in the camp. Loot containers are closed props without scripts. The broken garage car (clone of the Train garage car, tilted, with drifts) sits in the repair shed.
- `ForestBuilder`: opened view wedges, rolling ground, drifts, tracks, trodden-snow paths, fixed-height Forest Lodge pads (terrain had poked through the floor), trench at the track.
- No pines on the Camp 1 siding; young pines skipped inside view wedges.
- `PineDistance` rewritten: real pines near, lighter twins of the same mesh (`ReplicatedStorage.ForestConfig.PineFar`) farther, thinned beyond 340 studs, none beyond 500. Far brush and footprints hidden.
- `ForestRuntime` adds the seam bed. `SnowRock_A/B` in ImportV3 set to RenderFidelity Performance.
- Lighting changed: ClockTime 6.17, Brightness 1.55, ExposureCompensation -0.2; Atmosphere density .29, offset .1, colour 230,82,40, decay 40,48,130, glare 2.6, haze 1.9; Clouds cover .66, density .55, colour 222,104,82; DuskGrade tint 240,228,255, saturation .05, contrast .08.
- Snow over the rails: in the current captures this was a capture artefact. `screen_capture` with a camera position renders before terrain detail updates. Setting `CurrentCamera`, waiting, then capturing shows clear rails. The trench also guards against distant simplification.

## Checks
- Rebuild: seed 202 in 7.39 s, seed 101 in 7.44 s (last rebuild 12.04 s). No placeholders. 101 saved.
- Rail joints, both seeds: part ends 0.20-0.26 studs apart; seam rails cover X 447.9-450.1.
- 28 x 26 envelope, final layout: 1074 rails, 3526 boxes, 0 non-track hits; terrain at most 3.47 studs below rail top.
- Real character, track to inside and back: 3 cabins, tower (4 flights), mill upper floor, hunter lodge, Forest Lodge both floors, raider camp, platform and 3 tents, footbridge, up the shed ramp into the car. All passed. Run before the last lamp change.
- Full cart ride on the saved build: X 360 to 8432 in 277 s, seated, 60.00 fps average, worst frame 25 ms, 1 of 16,651 frames over 25 ms, 7,914 MB (Studio total), console empty.
- Triangles while riding (Stats.PrimitivesCount, stops): 276k-505k. The raider stop read 16-17k, which does not match the picture, so that reading is not trusted.
- Base Camp view, fresh session: 489,225 triangles (was 821,353), 479 draws, 59 fps. Measured before the last lamp, pine and pad edits. After travelling and streaming more content the same view reached 866k, so the budget holds only on arrival.
- Clear view at 30 studs/s, total / longest seconds (geometry rays, seed 101, before the later pine edits): tower 10.0/9.8, hunter lodge 12.0/6.5, footbridge 12.8/10.0, cabins 10.2, 9.7, 10.3 (total), raider tent 7.0/2.7, beacon 12.0/12.0, mill 10.0/9.8, Forest Lodge 13.5/9.8.

## Captures (`captures/`)
| File | Shows |
|---|---|
| f3-01, 02 | Ranger tower from the cart and on approach (01 has the TEST buttons) |
| f3-03, 04 | Tower outside and cabin inside |
| f3-05, 06 | Frozen creek and footbridge |
| f3-07, 08, 09, 10 | Cabins from the cart, approach, door, inside |
| f3-11, 12, 13, 14 | Raider camp from the cart, approach, outside, tent inside |
| f3-15, 16, 17 | Lumber mill from the cart, outside, inside |
| f3-18, 19 | Hunter lodge outside and inside |
| f3-20 | Tree tunnel |
| f3-21, 22, 25 | Camp 1 sign, from the cart, from the track |
| f3-23, 24 | Repair shed with broken car; Forest Lodge inside |
| f3-26 | Base Camp view |
| f3-27 | Hunter lodge porch after the lamp change |

Interior captures (f3-04, 10, 14, 17, 19, 24) predate the last lamp change. f3-06, 09, 21 and 27 are Edit views.

## Remaining flaws
- Interiors are still very orange, worst in the tower, hunter lodge, tents and Forest Lodge. The paler lamps helped only slightly; wood textures and window glass tint are the likely rest.
- Raider camp, mill, cabins and tower look small from the train because of their distance.
- The raider tents are only clear for 2.7 s at a stretch; the beacon carries that stop.
- The ground in front of the stops is better but still wide and smooth.
- Far trees thin beyond 340 studs and vanish beyond 500, which may be noticed.
- The mountain sits close behind the hunter lodge.
- Orange horizon is strongest toward +X only and is still softer than forest-mood.png.
- Once, after a long session with teleports, the raider stop rendered bare. It did not happen in a fresh ride.
- Place file is about 159 MB (was 138 MB).

---

# F3 handoff · staged kit only

Local save 22 December 2026 at 18:48:13 EST, SHA-256 `1ee65da3e32eb57be52588af606708c900166b55d679881d4e50330f32fde29a`. F2 rollback in [pre-kit](backups/Whiteout%20Express%20-%20Forest%20-%20pre-kit.rbxlx) matches the F2 hash below. Input ended by 18:47:29 EST. No place publication. F2 remains visible until the builders change.

All 27 private imports are in `ServerStorage.ForestKitV6`. Clone and PivotTo the intended ground frame directly. The 180° yaw correction is already baked around scene origin with identity WorldPivot, front +Z, Blender (x,y,z) → Studio (x,z,−y). All 67 anchored, noncolliding MeshPart centres matched source primitives within 0.02 stud after correction. MeshPart names omit the preview’s _Node suffix and some split materials add 2. Both atlas IDs loaded, 41 textured parts and 26 expected solid material parts. No sub-0.01-stud axis. Five Glass_* parts arrived opaque and now use 0.77 transparency. Lighting, prop placement, collision proxies and in-world visual checks remain pending.

Cupboard, DeadPine, FootBridge, ForestLodgeCamp, HuntersLodge, LogStack_Large, LootChest, LootSack, LumberMill, PineCluster_Far, RaiderBanner, RaiderBarricade, RaiderBeacon, RaiderCage, RaiderGate, RaiderTent_Large, RaiderTent_Small, RaiderWatchPlatform, RangerTower, RepairShed, SnowDrift_A, SnowDrift_B, Stump, SupplyCrate_Open, ToolLocker, TrailMarker, WreckedWagon.

# Whiteout Express · Frozen Forest F2

Local Forest place only. The pre-art rollback in [backups](backups/Whiteout%20Express%20-%20Forest%20-%20pre-art.rbxlx) matched the original SHA-256 `369c1910a23de5cc70afaeecf4ef2dc03bf95333b6043c3d1424a9cb1021d322`. The F1 description below is historical. F2 supersedes its storage, terrain, placement, performance and ride notes.

## Rebuilding

Run `require(game.ServerScriptService.ForestRuntime).buildRun(101)` in Edit. Seed 101 is the saved layout. The shuffler and 1,000-stud slots are unchanged. The runtime writes voxels in 100-stud strips and calls ForestTemplatesBuilder.buildTemplate for each slot, avoiding a second stored copy of the route. If a manually generated ForestSectionTemplates library exists, its geometry takes precedence. The optional generateAllTemplates function still stages terrain at X 448, so rebuild immediately after invoking it. To replace stand-ins permanently, change their constructors in ForestTemplatesBuilder or supply a replacement template library. A direct edit to a generated slot is lost on rebuild.

ForestBuilder.line supplies a sine-squared displacement with zero slope and offset at both ends. ForestLodge finishes its bend before the platform. Rail chords, sleepers, crossing plates, signs, paths, voxel samples and TEST_RideCart use that alignment. The theoretical minimum horizontal radius is 791.6 studs (1,000² / (2π² × 64)), maximum grade 2.514%. The first slot blends against the untouched Base Camp ridge. The forest uses overlapping rows of different heights, short pines, deadwood and rock clusters with breaks along the approaches. PineDistance tracks individual streamed meshes and swaps to local wedges at 124 studs, restoring detail at 105 and removing proxies beyond 565. The initial F2 Play test exposed missing trees when empty streamed models were registered early. The replacement keeps meshes parented.

## Studio checks

Seed 202 rebuilt in 6.34 s and 101 in 6.26 s. Each had four touching rail ends at each of eight joints including Base Camp. Terrain rays 0.2 studs apart across every joint, every four studs across Z ±740, differed by at most 0.172 studs after repairing the first outer ridge. The initial outer-edge discrepancy was 18.04 studs. Oriented 28 × 26 boxes every two studs with 0.06 stud running clearance returned zero non-track overlaps in both runs. Terrain rays at the centre and both edges peaked 1.94 studs below rail top. These are sampled checks, not continuous collision proofs.

Server Humanoids cloned from the player walked from track to approach targets in Play using PathfindingService and MoveTo. All ten finished within one stud horizontally. Times include movement, exclude path planning. The seated player was used separately for the cart. Sightline estimates are Edit rays at 8.5 studs over the line every five studs, toward one representative point, counting a clear ray, the target model or the final three studs. Windows are cumulative / longest uninterrupted at 30 studs/s. These describe geometry, not guaranteed player recognition or streaming readiness.

| Destination | Nearest line distance (studs) | Walk (s) | Window (s) |
|---|---:|---:|---:|
| Tower ramp | 345 | 25.3 | 10.2 / 9.8 |
| Hunter porch | 619 | 40.8 | 4.3 / 1.7 |
| Footbridge | 82 | 7.9 | 11.7 / 7.8 |
| Cabin 1 | 174 | 11.6 | 2.0 / 1.0 |
| Cabin 2 | 204.8 | 13.1 | 1.8 / 0.8 |
| Cabin 3 | 223.6 | 17.2 | 1.3 / 1.0 |
| Raider tent (distance to camp centre) | 365 | 26.0 | 2.7 / 1.3 |
| Mill | 359.9 | 25.7 | 9.0 / 8.5 |
| Camp 1 hall | 78 | 8.7 | 17.7 / 8.5 |
| Repair siding | 58 | 4.8 | — |

## F2 ride, captures and limits

Saved locally 22 December 2026 at 18:37:02 Eastern, SHA-256 `1873720690a1177286a8bb819c1e29132afd94de32079f2da1d726a502bbedff`. Final Edit refresh took 6.17 seconds. Although the redundant terrain cache and stored template copies are gone, the complete editable run with 6,544 pines, detailed track and dressing grew from 89,232,219 to 137,798,311 bytes. Saving only a generator would leave the route missing when opened in Edit. The file reduction goal remains open.

The real seated player travelled from X 360 to automatic stop X 8432 at 30 studs/s in Play, about 269 seconds. Streaming stayed on. All 26 moving samples reported a seat occupant, as did the endpoint. Each sample used 90 RenderStepped intervals, with nine seconds between batches. SceneAnalysisService GetTriangleCompositionAsync totals including render passes ranged from 131,484 to 327,883 triangles and 70 to 338 draws. FPS ranged from 59.8 to 60.1. Stats total client memory ranged from 6,063 to 6,497 MB. The ride preceded the last off-track mountain blend and pivot bookkeeping correction. The final geometry was rebuilt and checked in Edit. Studio briefly displayed stale snow over the tracks after changing seeds during Play. Rebuilding in Edit cleared the visual discrepancy.

A separate Camp 1 view after arrival returned 245,692 triangles, 270 draws and 59.98 FPS. The Base Camp platform at (160,6,17) looking toward (270,7,14) exceeded budget at 821,353 triangles, 685 draws, 59.99 FPS and 6,519 MB after returning the player there. No phone measurements. Forward samples do not bound every possible view.

[Captures](captures/) use f2-01 through f2-55. 01–02 show Base Camp and the cutting. 03–20 pair track-height and approach views for the tower, hunter lodge, creek, three cabins, raiders, mill and Camp 1. 21–28 are slot aerials. 29–41 and 49–53 are live ride frames. 42–48 and 54 are extra Edit views, including the repair siding. 55 is the Base Camp Play view. Some Edit views use a narrower lens for legibility and show representative sightings rather than the first unobstructed frame.

Compared with forest-mood.png, the canopy and violet snow are closer, but the orange horizon is weaker, and proxy trees are angular. The distant hunter lodge is small. The mountains have more exposed rock and height than F1 but are softer than v5-01, and the repeating rows are visible from the air. Placeholder windows and fire are conspicuous flat glows. The shed and footbridge still read as boxes. No building replacements, publication or asset uploads.

## F1 archive

# Whiteout Express — Zone 1: Frozen Forest (`Whiteout Express - Forest.rbxlx`)

Built 22 December 2026 as a detached copy of `Whiteout Express - Walkthrough.rbxlx` (original SHA-256 `f7ff1891152e81790437e7b0b493300dae8598d07a125e33c4f554f790b4f802`, untouched). Local save only; Studio left in Edit mode with Play stopped.

Base Camp, `Workspace.Train`, `IndoorCamera`, and the Base Camp look are preserved. Everything past `X = 450` (`Map.Forest`, `Map.Lake`, `Map.Pass`, old curved track, and legacy terrain including high mountain ridges up to `Y = 520`) was replaced by the reusable 1,000-stud Frozen Forest section system ending at **Camp 1: Forest Lodge**.

---

## Section System & Coordinates

- **Origin / seam:** `X = 450.0` (voxel-aligned terrain origin `X - 2 = 448` so every section aligns on the 4-stud voxel grid).
- **Track center & height:** `Z = 0.0`, rail top `Y = 0.0`, tangent `+X`.
- **Shared seam terrain profile (`ForestBuilder.seamHeight(lz)`):**
  - `|lz| <= 12`: `Y = -4.2` (exposes ballast, sleepers, and rails cleanly)
  - `12 < |lz| <= 24`: smooth ramp to `Y = 0.7`
  - `24 < |lz| <= 150`: gentle rise `Y = 0.7 -> 4.5`
  - `150 < |lz| <= 520`: forest floor `Y = 4.5 -> 12.5`
  - `|lz| > 520`: outer snowy ridges rising to `Y = 104+` to hide map edges
- **Default saved run (Seed 101, 7 shuffled sections + Camp 1, `X = 450..8450`):**

| Slot | World X Range | Section | Type | Key Off-Track Landmarks & Distance from Track |
|---|---|---|---|---|
| 1 | `450..1450` | `RangerTower` | Stop | `PLACEHOLDER_RangerTower` on hill (`+Z 345 st`), rare `PLACEHOLDER_HuntersLodge` (`-Z 625 st`) |
| 2 | `1450..2450` | `FrozenCreek` | Quiet | Winding ice creek + trestle, `PLACEHOLDER_FootBridge` (`-Z 82 st`), roadside sled/crates |
| 3 | `2450..3450` | `Cabins` | Stop | 3 × `ImportV3.Cabin_Small` on both sides (`-Z 175 st`, `+Z 205 st`, `-Z 225 st`) |
| 4 | `3450..4450` | `QuietPines` | Quiet | Rolling hills, hollows, dense layered pine walls |
| 5 | `4450..5450` | `RaiderCamp` | Stop | Gate, large + 2 small tents, watch platform, cage, barricade, banner, campfire (`+Z 365 st`) |
| 6 | `5450..6450` | `FrozenCreek` | Quiet | Second creek crossing breather |
| 7 | `6450..7450` | `LumberMill` | Stop | `PLACEHOLDER_LumberMill` with smokestack & warm windows (`-Z 360 st`) |
| 8 | `7450..8450` | `ForestLodge` | Camp 1 | Platform at track (`+Z 14..38`), `PLACEHOLDER_ForestLodgeCamp` (`+Z 78`), `PLACEHOLDER_RepairShed` on siding (`-Z 58`), `TraderStall`, `Campfire` |

End-of-line snowy ridge cap covers `X = 8448..8688`.

---

## Scripts & Modules

- **`ReplicatedStorage.ForestConfig.SectionShuffler`** — pure deterministic Mulberry32 seed module (`generateOrder(seed, count?)`, `validateOrder(order)`). Rules:
  - Same seed always gives the same order.
  - At least one quiet section between any two stop sections.
  - `RaiderCamp` never comes first.
  - No section appears twice in a row.
- **`ServerScriptService.ForestBuilder`** — deterministic section height/material math (`seamHeight`, `sectionHeight`), chunked voxel writer, and `TerrainRegion` paste helper.
- **`ServerScriptService.ForestTemplatesBuilder`** — builds the 7 geometry templates into `ServerStorage.ForestSectionTemplates` and caches 5 × 200-stud `TerrainRegion` chunks per section in `ServerStorage.ForestTerrainRegions`.
- **`ServerScriptService.ForestRuntime`** — instantiates any seed into `Workspace.Map.ForestZone` (`require(game.ServerScriptService.ForestRuntime).buildRun(seed, count)`).
- **`Workspace.TEST_RideCart`** (+ `TEST_RideCartServer` / `TEST_RideCartUI`) — parked on the open track at Base Camp (`X = 360, Z = 0`), seat at train-window height (`Y ≈ 8.5`). Provides **GO (30)**, **STOP**, and **RESET** buttons while seated.
- **`StarterPlayer.StarterPlayerScripts.PineDistance`** — updated to track `BaseCamp` and `ForestZone` cleanly without hanging on removed `Lake`/`Pass` folders.

---

## How to Add a Section

1. Add the entry `{ id = "MySection", displayName = "...", isStop = true/false, length = 1000 }` to `SectionShuffler.SECTIONS`.
2. Add an `elseif id == "MySection" then` terrain relief branch inside `ForestBuilder.sectionHeight(id, lx, lz)` (always multiplied by `endBlend` so `lx = 0` and `lx = 1000` match `seamHeight(lz)`).
3. Add an `elseif id == "MySection" then` landmark/path/clearing branch inside `ForestTemplatesBuilder.buildTemplate(id, seedOffset)`.
4. Append `"MySection"` to the `order` table in `ForestTemplatesBuilder.generateAllTemplates()`, re-run `generateAllTemplates()`, and run `ForestRuntime.buildRun(seed, count)`.

## How to Swap Placeholders

Every model from `Models/v6-forest-kit` is placed as a `Model` named `PLACEHOLDER_<ModelName>` with the exact bounding footprint, height, door openings, and ground origin from `Models/v6-forest-kit/Notes.md`:

- `PLACEHOLDER_LumberMill`, `PLACEHOLDER_RangerTower`, `PLACEHOLDER_HuntersLodge`
- `PLACEHOLDER_RaiderTent_Large`, `PLACEHOLDER_RaiderTent_Small`, `PLACEHOLDER_RaiderWatchPlatform`, `PLACEHOLDER_RaiderCage`, `PLACEHOLDER_RaiderGate`, `PLACEHOLDER_RaiderBarricade`, `PLACEHOLDER_RaiderBanner`
- `PLACEHOLDER_ForestLodgeCamp`, `PLACEHOLDER_RepairShed`, `PLACEHOLDER_FootBridge`, `PLACEHOLDER_LogStack_Large`

To swap in a finished GLB import: clone the final model inside `ServerStorage.ForestSectionTemplates.<SectionId>.Landmarks`, match its ground-center pivot to the placeholder's `CFrame`, remove the `PLACEHOLDER_` model, then re-run `ForestRuntime.buildRun(seed)`.

---

## Measurements & Checks

### Pure Logic Tests (`SectionShuffler`)
- Determinism (5 seeds × 2): **PASS**
- Rules over 1,000 seeds (`count = 7`): **1000/1000 valid** (72 distinct orders)
- Known failing controls (adjacent stops, `RaiderCamp` first, consecutive duplicate): **all 3 rejected**

### Terrain Storage Benchmark (1000 × 168 × 1520 section, 5 × 200-stud chunks)
- `WriteVoxels` (procedural): **0.240 s**, +67.2 MB peak
- `CopyRegion -> TerrainRegion`: **0.073 s**, +14.9 MB
- `PasteRegion`: **0.083 s**, +12.8 MB
- **Chosen approach:** 5 chunked `TerrainRegion`s per section stored in `ServerStorage.ForestTerrainRegions`. Full 8-section rebuild (`Seed 101` and `Seed 202`) finishes in **1.06 s** (~0.12–0.13 s per section).

### Seam, Clearance & Sightline Checks
- **Inter-section seams (Seeds 101 & 202):** rails **OK** at all 8 joints; `maxTerrainStep = 0.06 st` (`X = 1450..7450`), `≤ 0.12 st` at `X = 450` after blending `X = 400..448`.
- **Train clearance (`X = 452..8440`, `Z = ±13`, `Y = 0.5..26`):** **0 hits** on both Seed 101 and Seed 202.
- **`ImportV3` pine pivot fix:** `Pines |Z| < 22` reduced from **24 → 0**.
- **Stop distances & train-window sightlines (Seed 101, `Y = 8.5`):**
  - `RangerTower`: **345.0 st**, visible span **860 st**
  - `HuntersLodge`: **625.0 st**, visible span **620 st**
  - `Cabins`: **175.0 / 205.0 / 199.1 st**, visible spans **740 / 820 / 640 st**
  - `RaiderCamp`: **377.0 st**, visible span **500 st**
  - `LumberMill`: **360.1 st**, visible span **760 st**
  - `ForestLodge`: **78.0 st**, `RepairShed`: **57.6 st** (on siding)

### Play Mode Performance (`StreamingEnabled = true`, Min `256`, Target `1024`, `Train` & `TEST_RideCart` `Persistent`)
- Console output: **0 errors, 0 warnings**
- Desktop Play FPS & primitives:
  - `Platform->Forest`: **59.97 FPS**, 13,944 primitives, 4,862.6 MB
  - `Seam450->Slot1`: **60.07 FPS**, 14,098 primitives, 4,861.8 MB
  - `RangerTower`: **59.91 FPS**, 14,659 primitives, 4,862.0 MB
  - `Cabins`: **59.96 FPS**, 1,909 primitives, 4,867.5 MB
  - `LumberMill`: **59.94 FPS**, 1,909 primitives, 4,885.1 MB
  - `Camp1_ForestLodge`: **59.97 FPS**, 1,909 primitives, 4,877.6 MB
- Walking tests (real character, HP 100 throughout):
  - `TEST_RideCart` seating: **true** (`startX = 360.0`)
  - `Cabins` track → door: **arrived = true** (146.6 st, 30.3 s)
  - `RangerTower` track → rise: **arrived = true** (climbed to `Y = 26.0`)

---

## Sky & Lighting (`forest-mood.png` direction)
- `ClockTime = 6.08`, `GeographicLatitude = 18.0`, `Brightness = 1.65`, `ExposureCompensation = -0.10`, `Ambient = (72,82,128)`, `OutdoorAmbient = (108,124,172)`, `GlobalShadows = false`
- `Atmosphere`: `Density = 0.28`, `Offset = 0.14`, `Color = (255,138,72)` (warm orange horizon), `Decay = (68,60,148)` (deep blue-violet zenith), `Glare = 0.50`, `Haze = 2.00`
- `Clouds`: `Cover = 0.68`, `Density = 0.72`, `Color = (112,118,188)`
- `Sky`: `StarCount = 1200`, `SunAngularSize = 11` (no custom skybox upload)

---

## Captures (`Studio/captures/`)
- `f1-01-basecamp-sky.jpg` — Base Camp looking into Frozen Forest under the new twilight sky
- `f1-02-seam-450.jpg` — Seam at `X = 450` showing exposed rails, sleepers, ballast, and distant Ranger Tower glow
- `f1-03-rangertower-cart.jpg` — Cart view toward Ranger Tower on its hill
- `f1-04-hunterslodge-cart.jpg` — Cart view toward rare far Hunter's Lodge (625 st)
- `f1-05-frozencreek-cart.jpg` — Approaching Frozen Creek trestle and Foot Bridge
- `f1-06-cabins-cart.jpg` — Cart view toward Cabins clearing
- `f1-07-raidercamp-cart.jpg` — Cart view toward Raider Camp
- `f1-08-lumbermill-cart.jpg` — Cart view toward Lumber Mill
- `f1-09-camp1-forestlodge.jpg` — Camp 1 Forest Lodge & Repair Shed siding
- `f1-10-raidercamp-closeup.jpg` — Raider Camp tents, gate, watch platform, and glowing fires

## Honest Remaining Flaws
- `SignBoard` `SurfaceGui` text can look dark/black depending on the viewing angle in Edit mode (observed on `f1-03-rangertower-cart.jpg` after rotating the board); setting `LightInfluence = 0` and verifying both sides in Play is a quick next polish step.
- In `f1-08-lumbermill-cart.jpg` (Edit mode camera jump), a flat golden-tan unrendered/glare patch appeared on the ground right in front of the Lumber Mill path before Play streaming settled.
- `SceneAnalysisService` triangle/draw counts were not exposed directly on the Client script call, so Play measurements reported `RenderStepped` FPS, `Stats.PrimitivesCount`, and `Stats:GetTotalMemoryUsageMb()` instead.
- Placeholder boxes are intentionally simple grey-brown geometry until the final `v6-forest-kit` GLBs are imported and swapped in by name.
- `TEST_RideCart` full end-to-end 30 st/s ride across all 8,000 studs was verified for seating and server heartbeat logic rather than watched for the full 4.5-minute run time in one tool call.
