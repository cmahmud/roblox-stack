# Frozen Lake · zone 2

Place the **20 individual GLBs in exports**. Blender XYZ, one unit per stud, +Z up and front −Y. Roblox position is `(x, z, −y)`. Use the common ground origin (`z = 0`), retaining every node offset. Bounds include snow caps, inclined skids, icicles, chimneys, and ice collars. All assets reuse the shared `Exterior.png` 1024² 4×4 atlas copied from `v6-forest-kit/textures/Exterior.png`, plus lightweight PBR materials for translucent warm window glazing (`Glass`, alpha 0.28, emissive, pane thickness ≥ 0.14 studs), glowing lantern cores (`Lantern`), stove/hearth embers (`FlameOrange`, `FlameGold`), translucent frozen lake ice (`Ice`, alpha 0.80), and dark cold water (`Water`, alpha 0.96). No external downloads, uploads, or runtime scripts.

## Measured full spans

Numbers below come from `source/check.py` and match Blender 5.2.3 LTS headless round-trip re-import (`source/roundtrip.py`).

| Asset | X × Y × Z in studs | Triangles | Max mesh | Contact groups |
|---|---|---:|---:|---:|
| Boathouse | 42.66 × 46.22 × 30.78 | 11,896 | 10,524 | 1 |
| Buoy | 6.01 × 5.92 × 10.58 | 328 | 236 | 1 |
| FishRack | 10.61 × 5.05 × 8.00 | 716 | 716 | 1 |
| FishingHut_A | 18.08 × 19.83 × 16.57 | 5,448 | 4,332 | 1 |
| FishingHut_B | 17.34 × 18.93 × 14.54 | 4,152 | 4,064 | 1 |
| FishingHut_C | 16.75 × 19.53 × 16.92 | 3,760 | 3,644 | 1 |
| IceHole | 10.05 × 8.92 × 4.57 | 684 | 684 | 1 |
| IceSlab_A | 14.82 × 14.45 × 2.60 | 108 | 108 | 1 |
| IceSlab_B | 20.76 × 19.60 × 2.89 | 136 | 136 | 1 |
| IceWarningSign | 4.80 × 3.60 × 9.80 | 266 | 266 | 1 |
| IslandCabin | 27.87 × 31.22 × 24.17 | 5,336 | 3,524 | 1 |
| LakeSignalTower | 15.14 × 15.50 × 43.33 | 2,716 | 2,688 | 1 |
| LakeStationCamp | 63.80 × 35.73 × 29.20 | 9,692 | 8,348 | 1 |
| Pier_End | 14.00 × 14.20 × 8.60 | 1,252 | 1,224 | 1 |
| Pier_Straight | 16.00 × 11.50 × 4.88 | 752 | 752 | 1 |
| PressureRidge | 20.44 × 11.25 × 11.94 | 304 | 304 | 1 |
| ReedClump | 4.70 × 4.70 × 6.08 | 352 | 352 | 1 |
| RowBoat | 5.16 × 13.41 × 2.70 | 792 | 792 | 1 |
| WreckedTrain_Car | 39.31 × 22.00 × 19.15 | 7,680 | 7,436 | 1 |
| WreckedTrain_Engine | 38.12 × 19.90 × 18.34 | 5,108 | 5,032 | 1 |

**Total budget:** **61,478 triangles** across 20 models (budget ≤ 80,000), largest single mesh **10,524 triangles** (`Boathouse`, budget ≤ 16,000).

## Placement, doors, stairs, and simple collision

Use simple anchored box colliders for walkable floors, wall panels split around openings, pier decks, and sturdy furniture. Keep icicles, fishing lines, snow drifts, reeds, and translucent ice fringes noncolliding where they would snag movement. Give stair flights continuous invisible inclined ramp colliders between endpoints below. Models contain no embedded colliders or scripts.

- **LakeStationCamp (E):** Low, wide lakeside station house (`54 × 21` body, `58 × 10.6` covered track-side platform on `−Y`). Floor top at **1.40**. Front door at `(0, −10.5, 1.40)` (**6.2 wide × 8.6 high**); left side door at `(−27.0, 0, 1.40)` (**5.4 wide × 8.4 high**). Blank signboard centered at `(0, −20.88, 14.55)`, facing `−Y` (add Roblox SurfaceGui text there). Interior clear ~53 × 20.
- **Boathouse (E):** Tall gabled boat shed (`38 × 34` body, front apron `−Y`). Floor top at **1.20**, loft top at **11.80**. Main open water-side double doorway centered at `(2.5, −17.0, 1.20)` (**12.4 wide × 12.4 high**); side door at `(−19.0, −4.0, 1.20)` (**5.4 wide × 8.4 high**). Recessed slipway water trench at `(4.5, −3.5, 1.28)` — cover with invisible flat glass/ice collider or treat as shallow water. Walkable stair flight runs from `(−16.0, 2.2, 1.20)` to `(0.0, 2.2, 11.80)` (16 steps, rise `0.6625`, tread `1.0`, width `5.2`).
- **FishingHut_A (E):** Dusty lake blue pitched-gable hut on skids. Floor top at **1.25**. Front door at `(0, −6.8, 1.25)` (**5.4 wide × 8.4 high**). Interior clear ~12.4 × 12.8.
- **FishingHut_B (E):** Muted rust red slanted shed-roof hut on skids. Floor top at **1.25**. Front door at `(0, −6.5, 1.25)` (**5.4 wide × 8.4 high**). Interior clear ~12.2 × 12.2.
- **FishingHut_C (E):** Deep teal gambrel/barn-roof hut on skids. Floor top at **1.25**. Front door at `(0, −6.8, 1.25)` (**5.4 wide × 8.2 high**). Interior clear ~12.4 × 12.8.
- **IslandCabin (E):** Crooked rare-loot cabin perched on a slate/ice rock outcrop. Cabin floor top at **4.60** (tilted ~3.4° roll, ~1.8° pitch, ~3.5° yaw). Front door frame **5.6 wide × 8.4 high** (tilted). 6-step entrance stair runs along `+Y` from `(0, −16.8, 0.0)` to `(0, −11.8, 4.2)`.
- **WreckedTrain_Car (E):** Vintage 1890s clerestory passenger/baggage car oriented along `X`, tilted and half-sunk in ice shards. Torn side breach on front `−Y` face (~10.5 wide × 8.2 high before tilt; clear passage > 8.0 × 6.0 after tilt). End vestibule doors **5.2 wide × 8.0 high**.
- **WreckedTrain_Engine:** Vintage 1880s balloon-stack steam locomotive oriented along `X`, half-sunk nose-first in jagged ice. Treat as exterior cover/landmark with simple box colliders around boiler and cab.
- **LakeSignalTower:** Tapered timber trestle beacon (`43.33` tall). Platform at `z = 26.80`. Side ladder on `−Y` (`x = ±1.15`). Simple box collider around base piers + top balcony.
- **Props:** `Pier_Straight` (`16 × 10`, deck top `2.99`), `Pier_End` (`14 × 14`, deck top `2.99`), `RowBoat`, `IceHole`, `FishRack`, `Buoy`, `IceWarningSign` (pure picture symbol — red/cream warning triangle with dark exclamation & blue crack lines, **zero text**), `ReedClump`, `IceSlab_A`, `IceSlab_B`, `PressureRidge`.

## Hinges

Static kit: no animated door leaves are closed across walkable doorways. `Boathouse` ships with double boat-bay doors pinned wide open (`±8.2` from doorway center `x = 2.5`) as static meshes.

## Loot anchors (local Blender XYZ bottom center)

| Site | Candidate anchors |
|---|---|
| LakeStationCamp | `(-12.5, 2.5, 5.82)`, `(8.5, 3.5, 4.69)`, `(-16.5, 9.0, 1.40)`, `(-2.0, 9.0, 1.40)`, `(-22.5, -5.2, 3.20)`, `(19.5, -12.9, 4.25)` |
| Boathouse | `(-14.5, -13.0, 1.20)`, `(14.5, -11.5, 4.40)`, `(-14.5, 12.2, 13.80)`, `(-4.5, 12.0, 14.99)`, `(4.5, 15.5, 11.80)`, `(11.5, 12.0, 13.20)` |
| IslandCabin | `(1.2, 2.0, 7.89)`, `(4.5, -4.5, 6.55)`, `(-1.5, 6.5, 4.70)`, `(-5.2, 4.0, 6.20)` |
| FishingHut_A | `(-1.6, 5.55, 1.25)`, `(3.6, -2.5, 2.80)`, `(-3.3, 1.2, 1.40)` |
| FishingHut_B | `(1.2, 5.25, 1.25)`, `(-4.2, -1.8, 3.95)`, `(3.2, 1.5, 1.40)` |
| FishingHut_C | `(-1.5, 5.55, 1.25)`, `(3.5, -2.6, 2.85)`, `(-3.2, 1.4, 1.40)` |
| WreckedTrain_Car | `(-10.5, 3.4, 5.0)`, `(10.5, 3.4, 5.0)`, `(11.8, -2.8, 3.8)`, `(-12.2, -3.2, 3.8)` |

## Lamp points (local Blender XYZ — attach warm PointLights in Roblox)

| Asset | Lamp node / positions |
|---|---|
| LakeStationCamp | `Glow_LakeStationCamp`: canopy lanterns `(-14, -20.65, 8.4)`, `(-4.5, -20.65, 8.4)`, `(4.5, -20.65, 8.4)`, `(14, -20.65, 8.4)`; interior `(-10.5, 0, 11.4)`, `(10.5, 0, 11.4)`; fireplace `(17.25, 4.8, 3.6)` |
| Boathouse | `Glow_Boathouse`: hoist `(2.5, -21.6, 17.5)`; door sconces `(-5.0, -18.85, 9.2)`, `(10.0, -18.85, 9.2)`; interior `(-10, -5, 17.5)`, `(10, 0, 17.5)` |
| IslandCabin | `Glow_IslandCabin`: hearth `(7.5, 2.2, 6.3)`, interior `(0, 0, 14.5)`, porch `(4.0, -9.8, 10.6)` |
| FishingHut_A | `Glow_FishingHut_A`: porch `(3.9, -8.65, 7.6)`, stove `(3.9, 2.5, 3.7)`, interior `(0, 0.4, 11.0)` |
| FishingHut_B | `Glow_FishingHut_B`: post `(-4.5, -8.3, 8.2)`, stove `(-3.8, 2.2, 3.7)` |
| FishingHut_C | `Glow_FishingHut_C`: porch `(3.9, -8.65, 7.5)`, stove `(3.8, 2.4, 3.7)`, interior `(0, 0.2, 11.2)` |
| WreckedTrain_Car | `Glow_WreckedTrain_Car`: hanging lantern `(-1.6, 0.6, 8.8)`, stove `(6.2, 2.4, 4.8)` |
| WreckedTrain_Engine | `Glow_WreckedTrain_Engine`: headlamp `(-13.8, 0, 10.6)`, cab lantern `(10.5, 0, 9.4)` |
| LakeSignalTower | `Lamp_Signal_LakeSignalTower`: beacon `(0, 0, 32.5)` |
| Pier_End | `Glow_Pier_End`: corner lantern `(4.2, -5.8, 7.1)` |
| Buoy | `Glow_Buoy`: beacon `(0, 0, 9.35)` |

## Verification

- Generated with Python (`source/kitlib.py`, `source/build_first.py`, `source/build_buildings.py`, `source/build_rest.py`) outside Blender.
- `source/check.py`: **0 issues**, 1 contact group per GLB across all 20 models, 0 bad normals, all meshes ≤ 10,524 triangles, total **61,478 / 80,000**.
- `source/roundtrip.py` (Blender 5.2.3 LTS headless): **20 / 20 GLBs re-imported OK** with embedded `Exterior` texture and matching triangle counts/spans.
- `renders/`: individual front, rear, and interior renders for enterable buildings, plus `Overview.png`, `Compare-first.png`, and `Compare-forest.png`.
- **Honest remaining flaws:**
  1. `RowBoat` shows a small triangular daylight sliver on the lower front bow edge where the curved strake meets the stepped keel plank.
  2. `LakeStationCamp` / `FishingHut` plank walls have crisp exterior stepping and no light leaks, but small corner shadow seams appear beside window headers inside unlit dark corners.
  3. No Roblox Studio import, live collision test, lighting tune, or mobile viewport test has been performed yet (Studio was in use by another worker).
