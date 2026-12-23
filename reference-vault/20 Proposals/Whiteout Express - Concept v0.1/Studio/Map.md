# Whiteout Express — Walkthrough Map

## V7 solid train and indoor camera · 22 December 2026

Saved locally at 17:53:22 Eastern, SHA-256 `f7ff1891152e81790437e7b0b493300dae8598d07a125e33c4f554f790b4f802`. [Pre-camera rollback](backups/Whiteout%20Express%20-%20Walkthrough%20-%20pre-camera.rbxlx) matched V6 byte for byte before editing. Saved XML matched Train and Map hierarchy, transforms, sizes, transparency, collision, anchoring, colour and mesh/texture ID fields. Edit mode restored.

IndoorCamera replaces TrainCutaway. The stock camera supplies input, rotation and zoom. The local script uses the ceiling frames for cabin bounds, a half-stud sphere sweep and a centre ray against train collision proxies, with a raised shoulder offset and local character fade. Original glazing and inactive closed curtains retain their authored transparency. Previous cutaway notes are historical.

Studio Play with a spawned character, Humanoid movement and scripted camera turns. Desktop 1506 × 617, 3,713 indoor frames of 5,237 total, 0 outside, 0 obstructed, 60.00 FPS. Maximum frame displacement 1.900 studs through the cab-to-garage run, 4.251 over the complete route including seats, ramp and side-door transitions. Full yaw with varying pitch in cab, driver seat, storage, corridor, bunk room, medbay and garage. Entered via cab step, walked both ways on the garage ramp, exited medbay to platform. A jump can land on a tread and need a second jump. First-person focus distance 0.50 stud. No client warnings or errors in log history.

iPhone 17 Pro simulation 750 × 381, medbay boarding, turn, walk and garage turn. 679 indoor frames of 1,824 total, 0 outside, 0 obstructed, 4.124 studs maximum step at 60.00 FPS. Simulator returned to default. Checks used the continuous cabin envelope including vestibules and a ray from root + 1.4 studs to camera. These measurements do not cover every decorative mesh, input hardware, moving cars or every zoom. Seat snaps and sudden obstruction can still move the view abruptly. An earlier sled dismount run had two out-of-bounds frames before the ceiling clamp correction.

[Cab](captures/v7-01-cab.jpg) · [Storage](captures/v7-02-storage.jpg) · [Bunk](captures/v7-03-bunk.jpg) · [Medbay](captures/v7-04-medbay.jpg) · [Garage](captures/v7-05-garage-final.jpg) · [Boarding](captures/v7-06-boarding.jpg). Garage shows the revised close fade. Other views were captured before the close fade and ceiling adjustment.

## V6 raised walkthrough · 22 December 2026

Local save 16:25:44 Eastern. [Import, measurements and nine new Play views](import-raised/Report.md) · [Verified V5 rollback](backups/Whiteout%20Express%20-%20Walkthrough%20-%20pre-raised.rbxlx). Previous train and its boarding strips live in ServerStorage.OldTrainV3. Earlier layout and cutaway descriptions below are historical.

Workspace.Train now has the raised v4 engine, storage, sleeper and medbay plus the v5 garage. Rail tops Y0, floor Y5.5. From the Y1.5 platform approach the brass step, then jump toward −Z. Cab X275.3, Storage 241.9, Medbay 150.1, sleeper ends 220.53 and 171.47, garage 128.73. Snow-side jump approaches are at joins 262.1, 221.7, 170.3 and 129.9. Walk-in access is the side ramp at X118.95, Z−27.36 to −11. Rear ramp folded. Cross the garage near X115 and pass behind the sleds at Z5.

TrainCutaway fades each occupied roof and the camera-side wall locally. The ends remain visible. Solid invisible deck and tread boxes prevent walking up thin edges. V5 environment and storage lights retained. No driving or moving doors. Play stopped.

## V5 local polish · 22 December 2026

Local save 16:12:08 Eastern, SHA-256 `32774945c4cdb59d2bfca9cdb879e1c1f3f150e6942cc34391a20fbfc17fdf2a`. [Pre-polish rollback](backups/Whiteout%20Express%20-%20Walkthrough%20-%20pre-polish.rbxlx) verified byte-identical to V4 before editing. Local PlaceId 0. Play stopped. Saved XML comparison before the final map-only tint adjustment matched names, classes, transforms, sizes, pivot offsets and sources under Train (880 instances), ImportV3 (430), OldTrain (875) and TrainCutaway.

Rebuilt the valley sides and western skyline with staggered ridges, slope-dependent snow and slate/rock exposures. Added shore islands, pressure ice, fishing and salvage props, snow-capped portal frames, lamps, braced beacon, platform piers and outpost shelter. Some cliffs remain steep, the portal crown is irregular from above and the +X glow varies from peach to dusty pink with angle and cloud cover. No skybox upload. The main platform and cabin neutral mesh tint is RGB (133,142,156), previously (163,162,165). Textures unchanged.

### Reapply after replacement

- Only the two existing StorageCar PointLights changed in Train. Pendant(12, 0)2 and Pendant(-5, 0)2 now use Brightness 0.76, Range 22, RGB (255,221,185), Shadows false. All train materials and other lights retain V4 values below.
- ClockTime 6.17, GeographicLatitude 23.5, Brightness 1.55, ExposureCompensation −0.19, Ambient (100,100,126), OutdoorAmbient (135,142,178), GlobalShadows false, environment diffuse/specular 0.35/0.25. Softer contact shading is a tradeoff. DuskGrade saturation −0.21, contrast 0.04, brightness 0, tint (255,239,254). WarmGlow 0.14/1.55/19.
- Atmosphere density 0.33, offset 0.05, color (255,122,125), decay (199,121,180), haze 2.45, glare 0.36. Clouds cover 0.82, density 0.88, color (84,91,152). Stars 0, sun size 9.

### Play and performance

PineDistance LocalScript swaps detailed noncolliding trees for local wedge silhouettes beyond 295 studs, restores detail within 265 and drops silhouettes beyond 960. Visible transitions are possible. Streaming remains off to keep TrainCutaway, the route and staged models available. Desktop client, one-second settle, 90 RenderStepped intervals, SceneAnalysisService totals including passes. The final tint of 34 map meshes followed profiling.

| View | V4 recorded Play triangles | V5 before distance swap | V5 final triangles | Draws | FPS |
|---|---:|---:|---:|---:|---:|
| Platform | 1,303,388 | 621,515 | 374,525 | 321 | 60.02 |
| Forest | 1,143,034 | 502,772 | 268,357 | 221 | 59.96 |
| Lake | unavailable | 413,702 | 275,978 | 300 | 60.00 |
| Pass | 86,053 | 190,364 | 183,474 | 197 | 59.99 |

V4 historical framing may differ. Preliminary V4 Edit samples in order were 1,509,964 / 1,042,959 / 336,850 / 150,246. Camera focus could lag in Edit, so these are indicative only. Both V5 Play runs used position → focus (160,6,17) → (270,7,14), (540,7,16) → (640,8,29), (1110,19,23) → (1440,10,0), (2060,23,−11) → (2180,24,22). Pass detail costs more than V4.

Track.Crossing has 320 rail-height center plates and 506 sloped shoulders, omitting shoulders over the trestle. All 640 rails have a center plate within 4.15 studs. Zero terrain hits in 4,800 upward 26-stud probes at 2-stud lateral spacing across ±14. Actual minimum overhead hit 28.93. No vehicle driving, phone or raised-car test.

Real character with Humanoid movement and repositioning between independent visits. Spawn (205,4.50,22), jumped aboard Storage (241.89,6.60,4.84), crossed at X392 from Z−19 to 18.08 without jumping, walked on ice to (1474.29,4.56,−141.63), outpost (2136.14,24.09,21.99), recovery jump from track to (84,4.50,19.21). Health 100 throughout. Console showed only the camera reset notice.

[Captures](captures/) v5-01.jpg through v5-11.jpg follow V4 subjects in order with approximate framing. 12–15 are zone aerials, 16–18 hut, wreck and outpost, 19 Play platform. Some aerials precede final prop and tint corrections.

## V4 local restyle · 22 December 2026

Saved locally at 15:43:28 Eastern. SHA-256 `d2f2b618fa7503386bea49c222d45289ab9a32202441828b1efda948c75c2649`. [Pre-restyle rollback](backups/Whiteout%20Express%20-%20Walkthrough%20-%20pre-restyle.rbxlx) matched the original before editing, SHA-256 `52274a4b3180131b7013197d0e6dc5079f6c852934e78aa4cf549ef92fc5ae53`. Saved XML comparison found identical names, transforms and sizes on Train (535), ImportV3 (198), OldTrain (641) and Track (1,917), plus identical TrainCutaway source.

### Current layout

812 terrain-seated A/B/C pines with shadows off. Imported camp buildings, shelters, platform modules, steps, lamps, fires, wood, barrels, crates, sled, rocks, fences and stall use adjusted clone pivots. Open doors and simple floor/wall proxies allow cabin visits. Decorative meshes are noncolliding. The raider towers, tents, wreck, trestle, tunnel and beacon retain earlier geometry. Ridges above Y40 use a continuous snowline. Some faces remain steep and the distant ridge reads as a wall. The +X glow reads gold through the violet clouds. The original client snow effect runs in Play.

The 240 × 24 platform spans X80–320, Z14–38 with walking Y1.5. Spawn is centred at (205,1.4,22), top 1.5. Approach X241.9 near Z16 and jump toward −Z through Storage. Current rise 2.1. The protected Train.Boarding strips still reach Y3.5 along the inner edge outside the doorways. The future Y5.5 floor would require a 4-stud jump and a new clearance test. RecoveryWalk runs under the gap at Z12.88. Existing collision surfaces cover sections of it.

### Reapply after car replacement

- Existing train PointLights RGB (255,221,185), Brightness 0.44, Range 19, Shadows false. Existing headlight Spotlight unchanged. Engine Backhead2 mesh Neon RGB (255,123,42) with one added PointLight of the same color, Brightness 1.4, Range 8, Shadows false. All train Glass-prefixed MeshParts SmoothPlastic RGB (205,218,227), Transparency 0.86, Reflectance 0.03. No texture edits.
- Lighting ClockTime 6.19, latitude 7, Brightness 1.55, exposure −0.26, Ambient (86,87,104), OutdoorAmbient (129,135,158), environment diffuse/specular 0.35/0.25. DuskGrade saturation −0.14, contrast 0.04, brightness 0, tint (255,251,249). WarmGlow intensity 0.14, threshold 1.55, size 19.
- Atmosphere density 0.326, offset 0.08, color (255,151,131), decay (205,157,215), haze 2.1, glare 1.1. Clouds cover 0.83, density 0.82, color (126,120,158). Sky stars 0, sun size 9.

### Studio checks

4,075 anchored Workspace BaseParts including staging, 3,340 under Map. Client count 4,094 with character and effects. Each fixed view sampled 90 RenderStepped intervals after a one-second settle. SceneAnalysisService totals include rendering passes. These are Mac samples only.

| View | FPS | Triangles | Draw calls |
|---|---:|---:|---:|
| Platform | 60.01 | 1,303,388 | 303 |
| Forest | 60.00 | 1,143,034 | 257 |
| Pass | 59.96 | 86,053 | 88 |

Real character spawned at (205,4.5,22), walked to Storage, jumped aboard, crossed via the bunk corridor to Medbay, exited, walked down the steps and entered the large cabin at (210,4.51,92.15). Health 100. Separate recovery test started at X84 on the track and jumped across the gap to Z20.26. No script errors observed. Console reported the camera reset after profiling. Play stopped. Edit raycasts hit Trail_6, off-line cabin floor, lake terrain and tunnel ballast. No collidable Pass parts overlapped the central tunnel probe. No phone, raised-floor, full train end-to-end or cold-cache test.

[Captures](captures/) v4-01.jpg through v4-11.jpg in order show camp/train, platform eye height, forest, trestle, pass, aerial, Storage, bunks, campfire, firebox and outpost. All are fresh Edit viewport captures.

## Historical baseline

Local place: `Whiteout Express - Walkthrough.rbxlx`
Track gauge: **8.20 studs** center-to-center (measured from `Models/exports/Engine.glb`: tread spans `|Z|=3.790..4.410`, flange at `±3.60`, rail head centered at `±4.10` with `0.62` width clearing flange by `0.165` studs).
Train origin marker: `Workspace.TrainOrigin` at `(300, 0, 0)` (rail-top centerline, facing `+X`).
Original map BaseParts: **4,443** anchored (`0` unanchored, well under 12,000 budget).
Terrain: Real Roblox `Terrain` (custom twilight colors for `Snow`, `Ice`, `Glacier`, `Rock`, `Slate`, `Ground`), smooth rolling slopes, lake ice basin, closing pass cliffs, tunnel ridge, and full outer mountain ring. `0` terrain clearance hits inside `±14` studs / `26` above rail top (`x = -20..2500`).

## Historical zones & coordinates before v4

| Zone | Folder | X range (studs) | Notes |
|---|---|---|---|
| Base Camp | `Workspace.Map.BaseCamp` | `0 – 450` | Straight, level (`y=0` rail top). Raised boarding platform (`y=3.6` top, clearing `±14` from centerline), steps + base fill, 3 cabins (fixed pitched roofs), campfire, flags, lanterns, supply crates. `SpawnLocation` at `(205, 4.1, 26.5)`. |
| Frozen Forest | `Workspace.Map.Forest` | `450 – 1,100` | Gentle S-curve (min R `713.5` studs), gentle grade (max `2.75%`). 250 snowy pines snapped to Terrain, branching trail near `x=700` to off-line cabin (`z ≈ +250`), raider camp clearing opposite side (`z ≈ -300`). |
| Frozen Lake | `Workspace.Map.Lake` | `1,100 – 1,650` | Wide open `Ice` Terrain basin, timber trestle bridge (`y=8.0` rail top, walkable `TrestleDeck` at `y=7.17`), ice cracks, tilted broken train car, fishing hut with ice hole. |
| Mountain Pass | `Workspace.Map.Pass` | `1,650 – 2,400` | Closing alpine cliffs, straight tunnel (`x=1860..2020`, `36 × 30` interior clearance, carved portal mouths, brightened wall lanterns), High Pass Outpost (`x=2070..2310`) with station, trader stall, beacon tower, track continuing to `x=2520` toward distant summit. |

## Historical verification & captures

- **Play mode (verified):** Spawned safely at `(203.26, 7.60, 24.87)` (`Health = 100`), `0` console errors, `SnowEffect` live (`SnowEmitterAnchor` + `FallingSnow`), walkable raycast hits confirmed on Base Camp platform, Trail to cabin, Off-line cabin porch, Frozen Lake ice, TrestleDeck (`y=7.17`), Tunnel west/middle/east, and High Pass Outpost platform. `640` continuous `Rail` segments.
- **Captures (`captures/`):** `01-base-camp.png`, `02-forest-track.png`, `03-lake-trestle.png`, `04-pass-tunnel.png`, `05-aerial-overview.png` were saved **before** the improvement pass (roof wedge fix, tunnel portal re-carve, dusk sky `ClockTime = 6.18`, brighter tunnel lanterns). Re-capturing after the improvement pass and sampling live FPS (`framesSampled = 0`) timed out because Studio's viewport paused rendering when the Mac window/display was inactive.

## Train (`Workspace.Train`)

V3 local walkthrough saved 22 December 2026 at 04:01:11 Eastern. Five anchored cars face +X at Y=Z=0. Deck top 3.6, gauge 8.2. The old six children are in `ServerStorage.OldTrain`. The five cars moved out of ImportV3, leaving 42 models including the three vehicle masters. The parked clones use corrected snowmobile pivot offsets.

| Car | Origin X | Boarding X (+Z) |
|---|---:|---:|
| Engine | 282.3 | 275.3 |
| StorageCar | 241.9 | 241.9 |
| BunkCar | 196.0 | — |
| MedbayCar | 150.1 | 150.1 |
| GarageCar | 109.7 | rear ramp to X 81.15 |

The measured car bounds meet at 262.1, 221.7, 170.3 and 129.9. The occupied volume above rail height cleared map props except the origin marker. Sampled terrain peaked at −2.0. Wheel fit uses the model gauge and rail datum. No rolling simulation.

Fixed-open doors, gathered curtains, warm lamps, local cutaway, invisible collision boxes, flush gangways, smooth ramp and a snow-capped timber platform extension. The engine and both snowmobiles have anchored Seats. No driving. The shell mesh combines both walls and ends, so the local camera can fade the whole shell. Furniture collision is approximate.

### Studio Play checks

Real spawned character, scripted Humanoid movement with repositioning between independent cases. No manual keyboard or mouse test.

| Check | Observation |
|---|---|
| Spawn | (202.9, 7.6, 29.4) |
| Three side entries | Walked from Z 19 to the aisle at each opening |
| Cab through garage | Crossed all four bridges, followed the window aisle and walked past parked vehicles |
| Four rooms | Entered each to Z below −1 and returned to the aisle |
| Ramp | Descended to X 78.8, root Y 2.4 and climbed to X 94.1, Y 6.6 |
| Former platform gap | Drop at X 201, Z 11.6 landed on new edge and walked out. Climbed rear stairs from X 78 |
| Seats | Each reported StationarySeat on contact |

90 client render frames per view. Platform 60.00 FPS (16.67 ms), 214,021 triangles and 293 draws. Storage 60.01 FPS (16.66 ms), separate same-view sample 442,064 triangles and 461 draws. SceneAnalysisService totals depend on view and render passes. No script errors observed. Content representation warnings for 77605886114770, 80406784978667 and 112408208364044. All three later reported AssetFetchStatus.Success. Cold-cache behavior remains unverified.

Eight reviewed PNGs in `captures/v3-01-train-on-platform.png` through `v3-08-player-view.png`. The last shows the Play client. First seven show Edit mode.

## ImportV3 (historical staging pass)

On 22 December 2026, the local Walkthrough received 47 separate models in `Workspace.ImportV3`. Pivots are spaced 70 studs along X at Y 30, Z −1500. All 473 MeshParts are anchored with CanCollide off. The staging pass corrected Studio’s 180° yaw and raised sub-0.01 dimensions to 0.011 studs. StorageCar’s slide door faces +Z. No map placement or gameplay integration yet.

See [per-model measurements](import-v3/Report.md) and [pre-import rollback](backups/Whiteout%20Express%20-%20Walkthrough%20-%20pre-v3.rbxlx). All 14 texture references fetched successfully. Final local save was 03:55:23 Eastern.
