# Frozen Forest · zone 1

Place the **27 individual GLBs in exports**. Blender XYZ, one unit per stud, +Z up and front −Y. Roblox position is (x,z,−y). Use the common ground origin, retaining every node offset. Bounds include snow, inclined timbers and eaves. A few inclined poles and stringers sink up to half a stud into the terrain. The whiteout palette comes from the existing Exterior and Pine 1024² atlases. No new atlas or external content. Glass_* uses translucent warm glazing (alpha 0.23) with mild emission. Retain the transparency on import. Glow_* and Lamp_* contain the luminous portions. Add local lighting separately.

## Measured full spans

| Asset | X × Y × Z in studs | Triangles |
|---|---|---:|
| Cupboard | 6.21 × 3.54 × 7.00 | 256 |
| DeadPine | 14.48 × 12.74 × 24.19 | 556 |
| FootBridge | 24.00 × 8.02 × 4.33 | 872 |
| ForestLodgeCamp | 74.69 × 43.19 × 37.07 | 17758 |
| HuntersLodge | 48.48 × 34.03 × 21.88 | 10778 |
| LogStack_Large | 18.14 × 11.04 × 8.10 | 1032 |
| LootChest | 6.22 × 4.24 × 3.63 | 304 |
| LootSack | 2.72 × 2.75 × 3.82 | 172 |
| LumberMill | 64.61 × 40.08 × 49.55 | 11956 |
| PineCluster_Far | 31.41 × 27.00 × 35.40 | 348 |
| RaiderBanner | 6.00 × 1.64 × 14.00 | 228 |
| RaiderBarricade | 13.00 × 4.74 × 6.49 | 296 |
| RaiderBeacon | 12.00 × 7.00 × 25.00 | 744 |
| RaiderCage | 15.00 × 13.38 × 11.00 | 1080 |
| RaiderGate | 19.40 × 1.78 × 16.00 | 568 |
| RaiderTent_Large | 30.58 × 24.00 × 14.65 | 3244 |
| RaiderTent_Small | 22.58 × 18.00 × 14.62 | 2936 |
| RaiderWatchPlatform | 24.24 × 12.32 × 13.66 | 600 |
| RangerTower | 24.72 × 33.72 × 52.73 | 9170 |
| RepairShed | 74.69 × 39.64 × 34.07 | 10188 |
| SnowDrift_A | 18.13 × 13.37 × 2.53 | 288 |
| SnowDrift_B | 21.13 × 13.37 × 3.52 | 360 |
| Stump | 6.23 × 6.39 × 3.32 | 572 |
| SupplyCrate_Open | 5.22 × 5.99 × 8.35 | 304 |
| ToolLocker | 4.21 × 3.54 × 8.00 | 256 |
| TrailMarker | 6.20 × 1.86 × 11.55 | 332 |
| WreckedWagon | 18.14 × 8.00 × 6.04 | 800 |

## Placement and collision

Use simple anchored boxes for walkable decks, wall panels, rails and furniture. Split walls around each opening. Keep ornamental meshes, icicles, ropes, maps and flames noncolliding. Give each stair flight a continuous invisible inclined collider between the endpoints below with a flat transition at each landing. Model coordinates below refer to walking surfaces. The models contain no runtime colliders or scripts.

- **RangerTower** has a 16 × 13.3 post grid centred at (0,−2). Reserve 25 × 34 above for the balcony and 22 × 14 for the landings. Approach from −X at Y 1. Four 6-wide flights alternate between X −5 and +5 at Y 1, −5, 1, −5. Landing elevations are 6.5, 13, 20 and 30. Ten steps per flight. Keep the rectangular stair opening X ±5 and Y −8 to −2 clear. The lookout entrance is at (0,3,30). Use a thin rail around the exposed well except the −X exit.
- **LumberMill** has a 60 × 36 floor at 0.5. The south and west faces are open. Use boxes around the carriage and saw, no moving teeth or damage. Office entry (19,−3,0.5), loft at 12 above the office. Stairs run from (−8,10,0.5) to (8,10,12).
- **Raider tents** have floor tops at 0.3, centres of entries Y −11 and −8. Keep the rope stakes clear. Use only lower side panels for collision. The watch platform climbs from (−13,0,0) to (−1,0,10). Gate passes down the Y axis. Use one box per cage wall and split the front at X ±3. Model the lock state separately.
- **HuntersLodge** has a 44 × 30 deck at 0.5. Enter through the porch at (0,−9). Cross at (6,2) to the second room, then (14,6) to storage. Exclude the hearth and benches from navigation.
- **ForestLodgeCamp** has a 70 × 40 floor at 0.6. Centre the blank sign text on (0,−19.9,14.8), facing −Y. Counter centre (17,2), top 5.05. Gallery floor at 12.6, side wings X ±21 to ±35 and back strip Y 10 to 20. The west stair runs from (−4,−6,0.6) to (−21,−6,12.6). Leave the middle of the hall open.
- **RepairShed** has no floor or rails. Provide level ground, a siding and the rail height appropriate for the bogies. End faces remain open along X. The unobstructed centre measures at least 70 × 30 × 24. Place the v5 GarageCar origin at **(8.07,0,2.25)** without rotation. Actual deployed dimensions 56.54 × 37.99 × 20.72. Its side ramp exits through the +Y bay between X 7 and 25 and reaches Y 27.34. Reserve that apron. This is a static fit with the ramp tips just above ground. The undercarriage requires track support.
- **FootBridge** spans X ±12 with deck top 0.85. Use one deck box and two rails. Background pine clumps, snow, marker and banner can be noncolliding. Use a low block or two for the wagon, logs and barricade, and a narrow vertical box for the dead pine.

## Hinges

Local rotations in degrees about the given Blender axis. Pivots are separate nodes. SupplyCrate_Open ships open, with the angle baked into its local mesh.

| Mesh | Pivot | Travel from delivered pose |
|---|---|---|
| Lid_LootChest | (0,1.8,3) | −100° X to open |
| Lid_SupplyCrate_Open | (0,2,4) | +106.57° X to close |
| Door_ToolLocker | (−2,−1.5,0) | −95° Z to open |
| Door_Cupboard | (−3,−1.5,0) | −95° Z to open |
| Door_RaiderCage | (−3,−6,0) | −90° Z after unlock |

## Loot anchors

Each triple is a local XYZ bottom centre for a small pickup. Choose a subset per visit. Shelf and desk slots suit small objects. Avoid blocking travel with large containers.

| Site | Candidate anchors |
|---|---|
| RangerTower | (−3,10.8,30.68), (0,10.8,30.68), (3,10.8,30.68), (−4,5,30), (4,5,30), (−10,17,30), (10,17,30), (0,−12,30) |
| LumberMill | (15.4,14,3.52), (19,14,1.18), (26,4,0.5), (11,5,0.5), (21.4,15,15.02), (25,15,12.68), (13,0,12), (−24.6,14,3.52), (−26,9,0.5), (27,−12,0.5) |
| RaiderTent_Large | (−4,9,0.98), (4,9,0.98), (2,9,3.32), (−10,6,0.3), (10,6,0.3), (−9,−7,0.3), (9,−7,0.3) |
| RaiderTent_Small | (−4,6,0.98), (4,6,0.98), (2,6,3.32), (−6,2,0.3), (6,2,0.3), (−6,−5,0.3), (6,−5,0.3) |
| RaiderWatchPlatform | (1,−4,10), (5,−4,10), (9,−4,10), (1,4,10), (5,4,10), (9,4,10) |
| RaiderCage | (−2.7,4,3.02), (0,4,3.02), (2.7,4,3.02), (0,4,0.68), (−5,−3,0), (5,−3,0) |
| HuntersLodge | (−19,−6,3.52), (−15,−6,1.18), (−19,10,0.5), (−2,12,0.5), (11,−6,3.52), (15,−6,1.18), (19,3,0.5), (10,13.05,3.52), (14,13.05,1.18), (19,10,0.5) |
| ForestLodgeCamp | (−31,6,3.62), (−27,6,1.28), (23,−8,3.62), (27,−8,1.28), (12.5,2,5.05), (21.5,2,5.05), (−32,16,15.62), (−28,16,13.28), (23,16,15.62), (27,16,13.28), (−30,−8,12.6), (30,−8,12.6) |
| RepairShed | (−27.5,18.65,3.2), (−12,18.65,3.2), (2.5,18.65,3.2), (32.5,18.65,3.2), (−32,−19,0), (−17,−19,0), (12,−19,0), (32,−19,0) |

## Second pass · 22 December 2026

The unmodified first pass is in r1, including exports, renders, notes and source. The original 26 files retain their node names, translations, pivots, ground footprints and measured extrema except LumberMill maximum Z, now 49.55 instead of 44. The extra 5.55 studs are chimney. RaiderBeacon is new, a separate 12 × 7 × 25 mast with twin patched pennants and a brazier. In the review camp its ground origin is (−4,−7,0). Give the flame a warm point light in the target scene. Keep all lights local to the scene, as the delivery GLBs contain no light objects.

The camp cabin references informed the dark teal shutters, sill depth, brass edges, alternating timber joints and warm lanterns. The tower and mill remain open structures. The hunter has a bunk, coat pegs, shelves and a carved antler plaque. The mill adds rollers, a belt drive, planks, shavings, an office stove and loft bunks. The Forest Lodge adds a ring chandelier, extended hearth surround, porch seating, gallery accents and stocked counter. Floor slots in the furnished rooms now have open bins. Keep the original pickup coordinates and use small pickups. The distant pine cluster uses faceted tiers with angular white patches to approximate the detailed A/B/C branches within 348 triangles.

## Verification

Run python3 source/build.py here for geometry. It uses source/detail.py and the existing Exterior and Pine atlases. The source-only scenes are illustrations. The Round files are material-free Blender re-exports for checks only. Recreate those after changing geometry. Use source/delta.py for original node and extent comparison, source/check.py for geometry and source/routes.py for clearances.

All 27 GLBs re-imported and re-exported through a dedicated Blender 5.2.3 headless instance with typed MCP tools and Blender exec off. The instance was closed. 75,998 triangles total, largest mesh 15,948. Bounds agree within 0.005 stud and triangle counts match. Winding agrees with normals. The 4,081 welded shells returned one contact group per file under bounds and 220 projection axes. This conservative screen can miss gaps in concave geometry or overlapping joinery. See source/checks.txt, source/counts.txt and source/passages.txt.

All 217 route samples cleared, plus the 70 × 30 × 24 shed volume and placed v5 car primitive bounds. Door leaves are excluded for open passage. No Studio work, native collision, hinge sweeps, live character or pickup-size tests. Test transparency, lanterns and collision in the target environment separately.

## Pictures

See renders/Compare for 22 before/after pairs, including the mill office and loft. The latter two original views were rendered from the archived GLB. The other originals use the supplied pictures, so camera angles and light levels vary. Current finals use 16-sample denoised Cycles with warm illustrative point lights. CarEnd and CarFit are carried over from round one. The 29 mm dusk views are 300 and 600 studs from lineup centre at elevation 10. Window groups and the brazier remain visible at 600, while individual pennant details merge with the tents. No measured three-view reference match, baked AO, runtime lighting or uploads.
