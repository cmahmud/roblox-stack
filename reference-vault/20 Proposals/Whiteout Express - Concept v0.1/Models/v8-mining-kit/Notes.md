# Abandoned Mining Town · zone 3

Place the **33 individual GLBs in exports**. Blender XYZ, one unit per stud, +Z up and front −Y. Roblox position is `(x, z, −y)`. Use the common ground origin (`z = 0`), retaining every node offset. All assets share the custom **1024² 4×4 `Mining.png` atlas** (weathered silver-grey/brown mining timber, soot-stained brick, rusty corrugated steel, faded industrial yellow, faded teal accents, dark coal, granite rock, cool winter snow). Additional lightweight PBR materials: `Glass` (cold dusty unlit glazing, thickness ≥ 0.14 studs), `GlassWarm` (warm glowing glazing for `Smelter`, `HighPassOutpostCamp`, and select lamps), `Lantern`, `FlameOrange`, and `FlameGold`.

## Measured full spans

Numbers match `source/check.py` and headless Blender 5.2.3 LTS round-trip re-import (`source/roundtrip.py`).

| Asset | X × Y × Z in studs | Triangles | Max mesh | Contact groups |
|---|---|---:|---:|---:|
| AssayOffice | 26.40 × 25.46 × 18.84 | 3,172 | 2,256 | 1 |
| BarrelStack | 4.75 × 2.37 × 6.68 | 568 | 568 | 1 |
| Boardwalk | 20.00 × 10.20 × 1.07 | 336 | 336 | 1 |
| BrokenFence | 12.90 × 4.40 × 5.23 | 152 | 152 | 1 |
| CoalSack | 2.80 × 2.75 × 3.76 | 160 | 160 | 1 |
| CrawlerShed | 39.33 × 42.13 × 26.29 | 4,096 | 3,048 | 1 |
| GeneralStore | 31.45 × 31.58 × 22.04 | 4,736 | 3,764 | 1 |
| Headframe | 15.24 × 36.67 × 67.35 | 1,428 | 1,428 | 1 |
| HighPassOutpostCamp | 34.95 × 32.72 × 25.30 | 3,928 | 2,840 | 1 |
| HouseRow_A | 33.80 × 23.80 × 16.43 | 2,648 | 2,576 | 1 |
| HouseRow_B | 34.50 × 25.20 × 13.05 | 2,748 | 2,676 | 1 |
| MineCart | 5.60 × 7.70 × 5.71 | 876 | 876 | 1 |
| MineCart_Tipped | 7.87 × 8.62 × 6.49 | 900 | 900 | 1 |
| MineEntrance | 46.80 × 19.75 × 27.10 | 1,408 | 1,352 | 1 |
| MineTunnel_Chamber | 36.80 × 32.80 × 18.00 | 1,236 | 1,180 | 1 |
| MineTunnel_Corner | 25.40 × 25.40 × 16.70 | 640 | 612 | 1 |
| MineTunnel_Junction | 32.00 × 25.40 × 16.70 | 812 | 784 | 1 |
| MineTunnel_Straight | 18.80 × 40.00 × 16.70 | 1,044 | 988 | 1 |
| MinersBunkhouse | 44.65 × 26.30 × 21.15 | 4,548 | 3,540 | 1 |
| MiningStation | 36.97 × 24.18 × 22.74 | 3,272 | 2,272 | 1 |
| OreCrane | 17.52 × 39.80 × 38.66 | 1,144 | 1,144 | 1 |
| OrePile_A | 11.57 × 11.03 × 4.60 | 88 | 88 | 1 |
| OrePile_B | 13.90 × 13.60 × 5.90 | 96 | 96 | 1 |
| OreTipple | 20.77 × 24.00 × 39.44 | 1,652 | 828 | 1 |
| PlatformPiece | 40.00 × 12.00 × 14.70 | 940 | 912 | 1 |
| RailTrack_Mine | 20.00 × 7.00 × 0.65 | 148 | 148 | 1 |
| RockSlide | 19.57 × 13.44 × 6.50 | 144 | 144 | 1 |
| Saloon (cafe) | 36.50 × 34.44 × 29.68 | 6,652 | 5,580 | 1 |
| Smelter | 50.91 × 37.55 × 50.25 | 7,412 | 5,620 | 1 |
| StreetLamp | 1.82 × 3.96 × 14.00 | 204 | 176 | 1 |
| TownHall | 37.78 × 34.13 × 54.50 | 4,964 | 3,920 | 1 |
| WaterTower | 14.00 × 18.03 × 36.50 | 780 | 780 | 1 |
| Workshop | 30.80 × 28.70 × 18.60 | 2,956 | 2,896 | 1 |

**Total budget:** **65,888 triangles** across 33 GLBs (budget ≤ 160,000), largest single mesh **5,620 triangles** (`Smelter`, budget ≤ 16,000).

## Modular tunnel join points (14 wide × 13 high clear opening)

All tunnel modules share floor top `z = 0.30` (rail base `z = 0.22`, gauge `4.8`), clear width **14.0** (`±7.0`), clear height **13.0** (`z = 0.3` to `13.3`):

| Piece | Local open port centers (Blender XYZ) | Notes |
|---|---|---|
| `MineEntrance` | Front `(0, −4.2, 0)`, Rear exit `(0, +8.0, 0)` | Butt mountain rock face against terrain |
| `MineTunnel_Straight` | `(0, −20.0, 0)` and `(0, +20.0, 0)` | Exact **40 studs** long |
| `MineTunnel_Corner` | `(0, −16.0, 0)` and `(+16.0, 0, 0)` | 90° bend |
| `MineTunnel_Junction` | `(0, −16.0, 0)`, `(−16.0, 0, 0)`, `(+16.0, 0, 0)` | 3-way T-junction |
| `MineTunnel_Chamber` | `(0, −16.4, 0)` and `(0, +16.4, 0)` | Excavated `32 × 28 × 15` cavern |

## Placement, doors, stairs, and simple collision

- **Smelter (E):** Raider base & landmark (`46 × 30` body, twin brick stacks `48` and `42` tall). Floor top `0.80`, upper catwalk `11.40`. Loading door `(−12.5, −15.0, 0.80)` (**9.2 wide × 10.8 high**); rear door `(14.0, 15.0, 0.80)` (**6.0 × 8.6**). Walkable stair runs from `(−4.0, 4.5, 0.80)` to `(12.0, 4.5, 11.40)` (16 steps, width `4.8`).
- **CrawlerShed (E):** Open-front workshop (`31 × 34` clear inside!). Front doorway **24.0 wide × 15.8 high**. Floor top `0.50`. No crawler modeled.
- **MiningStation & PlatformPiece:** Five repeatable `PlatformPiece` GLBs (`40 × 12`) form the **200-stud** platform. **Platform top is exactly `z = 5.50` above the rail base (`z = 0`)** to match the train floor. `MiningStation` sits flush behind it with floor top `5.50`.
- **Town buildings (E, all unique silhouettes):**
  - `GeneralStore`: stepped false-front, front door **5.8 × 8.6**, floor `1.10`.
  - `Saloon` (**cafe** — no alcohol shown): two floors with upper balcony, front door **6.2 × 8.6**, walkable 15-step interior stair from `(−9.0, 1.5, 1.0)` to `(6.0, 1.5, 11.2)`.
  - `AssayOffice`: brick vault building, front door **5.4 × 8.4**, floor `0.80`.
  - `MinersBunkhouse`: long timber barracks, front door **5.6 × 8.4**, floor `0.80`.
  - `Workshop`: corrugated lean-to shop, front door **8.2 × 9.6**, floor `0.60`.
  - `TownHall`: two-story brick civic hall with **54.5-tall clock tower** (geometric dial, no text), front door **6.2 × 8.8**, floor `1.20`.
  - `HouseRow_A` (twin gables) & `HouseRow_B` (slanted shed roof): twin **5.2 × 8.2** cottage doorways, floor `0.80`.
- **HighPassOutpostCamp (E):** Warm wind-sheltered stone & timber refuge camp at the end of the zone, **5.8 × 8.6** door, floor `1.00`, tall blazing beacon at `(11.5, −15.6, 21.9)`.
- **Landmarks:** `Headframe` (**67.35 tall** with yellow spoked sheave wheel, readable at 600 studs), `OreCrane` (**38.66 tall**, faded yellow boom + ore bucket), `OreTipple` (**39.44 tall**, `14+ × 13+` rail clearance underneath), `WaterTower` (**36.50 tall**).
- **Props:** `RailTrack_Mine` (**20 long**), `Boardwalk` (**20 long**), `MineCart`, `MineCart_Tipped`, `OrePile_A`, `OrePile_B`, `BarrelStack`, `BrokenFence`, `StreetLamp`, `RockSlide`, `CoalSack`.

## Lamp points (local Blender XYZ — attach warm PointLights in Roblox)

- `Smelter`: furnaces `(1.5, −15.8, 3.9)`, `(9.0, −15.8, 3.9)`, `(16.5, −15.8, 3.9)`; door lamps `(−18.2, −16.5, 9.2)`, `(−6.8, −16.5, 9.2)`; interior `(−12, 0, 18.2)`, `(4, 0, 18.2)`, `(14, 0, 18.2)`
- `HighPassOutpostCamp`: beacon `(11.5, −15.6, 22.8)`; porch `(−4.5, −13.9, 8.0)`, `(4.5, −13.9, 8.0)`
- `MineEntrance`: flanking `(−8.5, −5.3, 10.2)`, `(8.5, −5.3, 10.2)`
- `MineTunnel_Straight`: `(−6.9, −10.0, 9.6)`, `(−6.9, 10.0, 9.6)`
- `MineTunnel_Corner`: `(−6.9, 0.0, 9.6)`
- `MineTunnel_Junction`: `(0.0, 6.9, 9.6)`
- `MineTunnel_Chamber`: `(−7.5, 0.0, 12.0)`, `(7.5, 0.0, 12.0)`
- `CrawlerShed`: `(−9.0, −15.0, 15.0)`, `(9.0, −15.0, 15.0)`
- `PlatformPiece`: `(0.0, 3.1, 13.5)`
- `MiningStation`: `(0.0, 0.0, 13.2)`
- `StreetLamp`: `(0.0, −2.2, 12.6)`

## Round 2 detail pass · 22 December 2026

Round 1 is archived unmodified in `r1/`. Total kit is now **70,402 / 160,000 triangles**, largest single mesh **5,668 / 16,000** (`Smelter`), **0 issues** in `source/check.py` (1 contact group per GLB, 0 bad normals), **33 / 33 GLBs OK** in headless Blender 5.2.3 LTS round-trip (`source/roundtrip.py`).

### Upgraded items
- **Atlas & brick courses (`Mining.png`, `kitlib.py`):** Replaced cloudy sine-wave stone with crisp Voronoi-faceted granite/slate/coal; upgraded brick to 8 sharp horizontal running-bond courses; added cylindrical horizontal UV mapping on `tube()` so smokestack courses wrap horizontally; changed brick walls to ~6×6.5-stud panels so courses stay square and readable across `Smelter`, `TownHall` tower, and `AssayOffice`.
- **Rock & tunnels (`build_rock_r2.py`):** Rebuilt `MineEntrance` as a chunky faceted granite cliff face with overhanging snow drifts and flanking boulders; rebuilt all 4 tunnels with proud timber bents (fixing the coplanar black-post rendering from Round 1!), faceted inner rock ribs, blue ore veins, floor rubble, lagging planks, and side tool niches; rebuilt `RockSlide`, `OrePile_A`, and `OrePile_B` as faceted boulder mounds.
- **Heroes (`build_heroes_r2.py`):**
  - `Smelter`: stepped brick mass with front lower furnace wing, 3 arched glowing furnace mouths, brick pilasters, corbelled twin smokestacks with horizontal courses, rusty exterior exhaust pipes, steel roof walkway, loading ramp, scrap-metal repair plates, and interior furnace hoods, blast pipe manifold, hanging molten ladle, and braced catwalk.
  - `OreCrane`: bigger windowed yellow operator cab with snow cap, continuous clean lattice boom cross-braces (no broken dashes), pulley sheave wheel, tension cable, counterweight, and side access ladder.
  - `HighPassOutpostCamp`: stone lower walls, heavy timber framing, covered porch with braced posts & glowing lamps, stone windbreak walls, stacked firewood rack, dormer layered roof, blank signboard, and an X-braced timber beacon trestle tower.
- **Town buildings & 3 small fixes (`build_town.py`, `build_industrial.py`):** Added snow drifts, rusted repair patches, exterior barrels/crates to `CrawlerShed`, `Workshop`, `AssayOffice`, `MinersBunkhouse`, `HouseRow_A/B`; raised `MiningStation` signboard clear of the eave; trimmed `Saloon` rear snow roof clear of its blank signboard.

### Verification renders
- `renders/Before-after.png`: side-by-side r1 vs r2 for `Smelter`, `MineEntrance`, `OreCrane`, and `HighPassOutpostCamp`.
- `renders/MineTunnel-inside.png`: interior view down the joined `MineEntrance -> Straight -> Corner` tunnels.
- Updated `renders/Overview.png`, `renders/Street.png`, `renders/Tunnels-joined.png`, and individual front/rear/bright-interior views.

### Honest remaining flaws
- `Tunnels-joined.png` exterior still shows dark overlap lines where tunnel outer granite boxes abut (hidden inside terrain in game; interior `MineTunnel-inside.png` is clean with zero black posts).
- `HighPassOutpostCamp` beacon tower front legs pass right down through the front edge of the porch roof eave (visually sturdy, though a slight forward offset of 1.5 studs would separate tower from eave).
- `Smelter` hanging molten ladle in `Smelter-in.png` reads slightly large from the low interior stair angle.
- No Roblox Studio import yet (Studio was in use by another worker).
