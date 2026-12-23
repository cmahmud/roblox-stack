# Items, Trackside Props & Train Wear · v10-items-kit

Place the **62 individual GLBs in `exports/`**. Blender XYZ, one unit per stud, `+Z` up and front `−Y`. Roblox position is `(x, z, −y)`. Loose items, trackside props, on-board props, and `RaiderSnowmobile` use a ground base-centre origin (`z = 0`). Train wear overlays use opening-centre or underside-centre origins documented below. All 62 assets share the single **1024×1024 4×4 texture atlas `textures/Items.png`** plus lightweight PBR materials (`Glass`, `GlassWarm`, `Lantern`, `FlameOrange`, `FlameGold`, `Ice`, `RedGlow`). No external downloads, uploads, or runtime scripts.

## Measured full spans

Numbers below come from `source/check.py` (0 issues) and match Blender 5.2.3 LTS headless round-trip re-import (`source/roundtrip.py`, 62/62 OK).

| Asset | X × Y × Z (studs) | Triangles | Groups | Nodes |
|---|---|---:|---:|---:|
| Backpack | 2.51 × 1.66 × 3.24 | 220 | 1 | 1 |
| Bandage | 2.28 × 1.70 × 1.76 | 288 | 1 | 1 |
| Battery | 2.22 × 1.58 × 2.40 | 96 | 1 | 1 |
| Blanket | 3.04 × 1.42 × 1.55 | 224 | 1 | 1 |
| BreadLoaf | 2.43 × 1.30 × 1.28 | 160 | 1 | 1 |
| BulbPack | 2.38 × 1.44 × 2.12 | 168 | 1 | 1 |
| CoalLump | 2.28 × 1.57 × 1.45 | 108 | 1 | 1 |
| CoalSackSmall | 1.84 × 1.78 × 2.54 | 250 | 1 | 1 |
| CrashedSupplyDrop | 11.55 × 8.36 × 5.03 | 164 | 1 | 1 |
| CrateChute | 6.05 × 9.04 × 11.36 | 248 | 1 | 1 |
| DistressFlare | 1.96 × 2.21 × 4.22 | 198 | 1 | 1 |
| Door_Reinforced | 5.00 × 0.79 × 8.08 | 216 | 1 | 1 |
| FallenTree_Track | 36.00 × 8.80 × 6.07 | 1362 | 1 | 3 |
| FirewoodBundle | 2.73 × 2.50 × 1.48 | 468 | 1 | 1 |
| FlareCase | 3.30 × 2.45 × 1.61 | 184 | 1 | 1 |
| FoodCan | 1.48 × 1.56 × 1.98 | 228 | 1 | 1 |
| FuelCan | 1.94 × 1.18 × 2.74 | 164 | 1 | 1 |
| GearPart | 2.60 × 0.78 × 2.60 | 172 | 1 | 1 |
| GlassPane | 2.25 × 1.10 × 2.27 | 96 | 1 | 1 |
| Gloves | 3.06 × 2.25 × 0.72 | 128 | 1 | 1 |
| Hammer | 3.35 × 2.57 × 0.76 | 72 | 1 | 1 |
| HotCocoa | 2.07 × 1.67 × 1.90 | 236 | 1 | 1 |
| IceCrust_Valve | 2.30 × 1.56 × 2.13 | 208 | 1 | 1 |
| IceCrust_Window | 3.62 × 0.56 × 4.51 | 144 | 2 | 1 |
| IceScraper | 1.85 × 1.20 × 5.44 | 72 | 1 | 1 |
| LampOil | 2.07 × 1.73 × 2.35 | 200 | 1 | 1 |
| Lamp_Broken | 1.22 × 1.12 × 1.52 | 132 | 1 | 1 |
| Lantern | 1.80 × 1.80 × 2.94 | 252 | 1 | 1 |
| Log | 4.38 × 1.80 × 1.52 | 184 | 1 | 1 |
| MailHookPost | 5.53 × 2.48 × 15.94 | 484 | 1 | 2 |
| MapTable | 6.00 × 3.90 × 3.64 | 264 | 1 | 1 |
| NailBox | 2.10 × 1.58 × 2.24 | 228 | 1 | 1 |
| PipeLeak_Joint | 4.40 × 2.15 × 2.02 | 210 | 1 | 1 |
| PipePart | 2.71 × 1.28 × 2.30 | 244 | 1 | 1 |
| Pipe_Patched | 4.40 × 1.86 × 1.64 | 156 | 1 | 1 |
| PocketWatch | 2.36 × 1.06 × 3.31 | 232 | 1 | 1 |
| RaiderSnowmobile | 14.25 × 4.10 × 7.81 | 5212 | 1 | 4 |
| RareToolkit | 2.84 × 1.66 × 2.28 | 184 | 1 | 1 |
| RepairBench | 6.00 × 3.19 × 6.30 | 168 | 1 | 1 |
| RoofPatch_A | 5.40 × 4.82 × 0.56 | 128 | 1 | 1 |
| RoofPatch_B | 7.60 × 7.02 × 0.63 | 72 | 1 | 1 |
| Rope | 2.36 × 2.13 × 1.52 | 324 | 1 | 1 |
| ScrapMetal | 2.51 × 2.05 × 1.26 | 116 | 1 | 1 |
| ScrapPlate | 2.50 × 1.95 × 0.43 | 116 | 1 | 1 |
| Signal_Stop | 7.40 × 2.80 × 17.23 | 192 | 1 | 1 |
| SlowSpot_Sign | 5.44 × 2.20 × 12.52 | 84 | 1 | 1 |
| SnowDrift_Track | 29.58 × 12.22 × 6.84 | 186 | 1 | 1 |
| SnowHopper | 5.56 × 3.45 × 4.95 | 192 | 1 | 1 |
| SoupPot | 2.70 × 2.16 × 1.64 | 376 | 1 | 1 |
| StormGauge | 3.96 × 1.36 × 3.96 | 276 | 1 | 2 |
| SupplySackLine | 20.20 × 2.20 × 14.57 | 672 | 1 | 4 |
| TrackSwitch_Lever | 4.70 × 2.80 × 6.82 | 272 | 1 | 2 |
| TrackSwitch_Sign | 7.90 × 2.40 × 11.45 | 120 | 1 | 1 |
| ValuableOre | 2.59 × 2.09 × 2.55 | 146 | 1 | 1 |
| WallPatch | 4.31 × 0.32 × 3.07 | 88 | 1 | 1 |
| WallPlating | 4.60 × 0.45 × 5.20 | 128 | 1 | 1 |
| Window_Boarded | 4.32 × 0.52 × 4.53 | 280 | 1 | 1 |
| Window_Broken | 3.24 × 0.18 × 4.24 | 112 | 1 | 1 |
| Window_Cracked | 3.24 × 0.21 × 4.24 | 204 | 1 | 1 |
| Window_Shutter | 4.06 × 0.53 × 4.88 | 216 | 1 | 3 |
| WoodPlank | 3.63 × 1.32 × 0.68 | 80 | 1 | 1 |
| Wrench | 4.27 × 1.32 × 0.42 | 156 | 1 | 1 |

**Budget summary:** **18,548 triangles** across **62 GLBs**; loose items **72–468 tris** (target 60–500); trackside/on-board/wear props **72–1,362 tris** (budget < 2,500); `RaiderSnowmobile` **5,212 tris** (budget < 6,000).

## Measured train openings (read-only from existing GLBs)

Measured directly from `v4-raised/exports/{Engine,StorageCar,BunkCar,MedbayCar}.glb` and `v5-garage/exports/GarageCar.glb`:

| Feature | Cars | Measured opening / plane (Blender XYZ) |
|---|---|---|
| Side window glass | Engine, StorageCar, BunkCar, MedbayCar, GarageCar | **3.20 × 4.20** at `Z = 11.20` (`|Y| = 9.34`) |
| Outer wall face (`NearWall`) | StorageCar (same wall profile across cars) | `|Y| = 9.99–10.05` (trim/sill out to `|Y| = 10.52`) |
| Engine front cab windows | Engine | **3.74 × 4.60** at `X = 3.74`, `Y = ±6.77`, `Z = 11.20` |
| End doors (`Door-1` / `Door1`) | Engine, StorageCar, BunkCar, MedbayCar, GarageCar | **4.97 × 8.07** (`Z = 5.51..13.58`), window `3.30 × 3.31` |
| Engine side door (`SideDoor`) | Engine | **4.95 × 8.06** (`X = −9.47..−4.53`, `Y = −9.80..−8.80`) |
| Sliding cargo door (`SlideDoor`) | StorageCar, MedbayCar | **5.50 × 8.08** (`X = −2.75..2.75`, `Y = −10.83..−10.05`) |
| Marker lamps (`Marker*`) | All cars | **1.08 × 1.08 × 1.52** (lens `0.78 × 0.78 × 1.00`) |
| Boiler barrel | Engine | `X = 4.00..28.70`, `Y = −5.41..5.41`, `Z = 8.23..18.13` |
| Roof crown arch | StorageCar (typical car) | `Z = 18.48` at `Y = 0`, `18.22` at `Y = ±4`, `17.73` at `Y = ±8` |

## Separate parts, hinges & attachment positions (Blender XYZ)

- **`MailHookPost`**: place post base at **17.7 studs from track centre** (front facing track along `−X`) so **`MailSack`** hangs at **`14.5` studs from track centre** and **`Z = 10.0..12.2`** above rail base. Pivot of `MailSack`: `(−3.20, 0.00, 12.85)`.
- **`SupplySackLine`**: 3 separate hanging sack nodes (`SupplySack_1` at `X = −4.8`, `SupplySack_2` at `X = 0.0`, `SupplySack_3` at `X = +4.8`), each pivoted at `Z = 13.05`, hanging at `Z = 9.9..12.1`.
- **`TrackSwitch_Lever`**: hinged **`Lever`** node pivoted at `(0.00, 0.00, 2.20)`.
- **`FallenTree_Track`**: spans 36.0 studs (clears a 28-wide track), split into 3 separate clearable nodes: `TreePiece_Left` (pivot `−10.8, 0, 0`), `TreePiece_Mid` (pivot `0, 0, 0`), `TreePiece_Right` (pivot `+10.8, 0, 0`). With gnarled broken root ball, jagged side branches, 5 tiered conical evergreen bough whorls, and snow pillows.
- **`StormGauge`**: wall-mount brass dial facing `−Y`, rotating **`Needle`** node pivoted at `(0.00, −0.78, 0.00)`.
- **`Window_Shutter`**: fits 3.20 × 4.20 opening (outer frame `4.04 × 4.86`); hinged leaves **`Shutter_L`** (pivot `−1.78, −0.24, 0.00`) and **`Shutter_R`** (pivot `+1.78, −0.24, 0.00`).
- **`Window_Cracked` / `Window_Broken`**: origin at window center `(0, 0, 0)` for placement at glass plane (`|Y| = 9.34..9.42`, `Z = 11.20`).
- **`Window_Boarded` / `IceCrust_Window`**: origin at wall face `(0, 0, 0)` for placement at `|Y| = 10.05..10.08`, `Z = 11.20`.
- **`Door_Reinforced`**: origin bottom-centre `(0, 0, 0)` for placement at `Z = 5.51` over `Door-1` / `Door1` / `SlideDoor`.
- **`RoofPatch_A` / `RoofPatch_B`**: origin underside-centre `(0, 0, 0)` curved to sit flush on roof crown (`Z = 18.42`).
- **`WallPatch` / `WallPlating`**: origin back-centre `(0, 0, 0)` for placement flush against outer wall (`|Y| = 10.06`).
- **`PipeLeak_Joint` / `Pipe_Patched` / `IceCrust_Valve`**: centred on pipe axis along `X`.
- **`Lamp_Broken`**: origin bottom-centre `(0, 0, 0)`, replaces/caps train `Marker*` housing.
- **`RaiderSnowmobile`**: heavy scrap-built enemy snowmobile (`−X` forward to match `v3-garage-vehicles/Snowmobile_Red.glb`, `14.25 × 4.10 × 7.81` vs player's `10.84 × 2.33 × 4.33`), dark iron/riveted steel shell with rust used as bolted panels/edges, V-plow spiked ram bumper, scrap-mesh windscreen, handlebars, two ribbed tandem seats with brass grab rails, curved exhaust stack with flap cap, curved tubular roll-cage bars, glowing amber lanterns, and twin naturally drooping red scarf flags. Separate nodes: **`Ski_L`** (pivot `−3.25, −1.62, 1.35`), **`Ski_R`** (pivot `−3.25, +1.62, 1.35`), **`Track`** (pivot `+1.15, 0.00, 0.86`) with 10 spoked wheels.

## Signs & zero-text compliance

- `TrackSwitch_Sign`: green left arrow (safe line) + red/amber right arrow (richer/riskier line), **zero text**.
- `SlowSpot_Sign`: amber diamond with dark border and 3D `!` symbol, **zero text**.
- `Signal_Stop`: horizontal red/cream semaphore paddle + glowing red lamp.

## Verification

- Generated purely in Python outside Blender: `source/make_atlas.py`, `source/kitlib.py`, `source/build_first.py`, `source/build_loose_rest.py`, `source/build_props.py`, `source/build_wear_raider.py`.
- `source/check.py`: **62 / 62 GLBs**, **13,352 total tris**, **0 issues**, 0 bad normals (`IceCrust_Window` intentionally has 2 separate top/bottom ice groups).
- `source/roundtrip.py` (Blender 5.2.3 LTS headless): **62 / 62 GLBs re-imported OK**, `FAIL: 0`, embedded `Items` atlas verified.
- Renders in `renders/`: `First10-10studs.png`, `First10-60studs.png`, `First-MailAndWindow.png`, `Overview-items.png`, `Overview-trackside.png`, `Overview-wear.png` (wear parts mounted on real `StorageCar.glb` and `Engine.glb` read-only), `RaiderSnowmobile-compare.png`, `RaiderSnowmobile.png`.

## Honest remaining flaws

1. `Wrench` is readable at 10 studs and recognisable at 60 studs, though resting flat (`0.42` tall) makes its low-angle silhouette thinner than upright items.
2. `RaiderSnowmobile`'s drooping red scarf flags are built from angled flat segments rather than a continuous subdivided ribbon mesh (still reads cleanly from chase distance).
3. No Roblox Studio import, live collision check, lighting/material tune, or mobile viewport test has been performed (Studio was untouched per instructions).
