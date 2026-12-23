# Mountain Pass · zone 4 (Round 2 detail pass)

Round 1 archive preserved in `r1/`. Place the **28 individual GLBs in `exports/`**. Blender XYZ, one unit per stud, +Z up and front −Y. Roblox position is `(x, z, −y)`. Use the common ground origin (`z = 0`), retaining every node offset. All assets share the custom **1024² 4×4 `Mountain.png` atlas** with proportional horizontal coursing for ashlar masonry and slate roof shingles. Additional PBR materials: `Glass`, `GlassWarm`, `Lantern`, `FlameOrange`, `FlameGold`, and translucent `Ice`.

## Measured full spans

Numbers match `source/check.py` and headless Blender 5.2.3 LTS round-trip re-import (`source/roundtrip.py`).

| Asset | X × Y × Z in studs | Triangles | Max mesh | Contact groups |
|---|---|---:|---:|---:|
| AvalancheDebris | 16.80 × 10.78 × 5.25 | 146 | 146 | 1 |
| AvalancheShed_Bay | 39.01 × 40.80 × 39.72 | 1,336 | 1,280 | 1 |
| AvalancheShed_End | 36.80 × 7.57 × 32.35 | 572 | 516 | 1 |
| BuriedPole | 6.85 × 7.20 × 11.15 | 96 | 96 | 1 |
| CableCar | 8.20 × 10.80 × 16.05 | 292 | 244 | 1 |
| CableCarStation | 37.06 × 51.59 × 23.60 | 3,448 | 2,428 | 1 |
| Cairn | 5.17 × 4.96 × 4.95 | 210 | 210 | 1 |
| CliffHut | 24.53 × 24.71 × 19.85 | 3,390 | 2,438 | 1 |
| CliffRock_A | 52.87 × 35.94 × 35.65 | 174 | 174 | 1 |
| CliffRock_B | 67.95 × 49.95 × 50.56 | 174 | 174 | 1 |
| CliffRock_C | 87.72 × 59.66 × 65.84 | 174 | 174 | 1 |
| IceCave | 47.66 × 38.87 × 25.00 | 512 | 512 | 1 |
| IcePillar | 7.39 × 6.40 × 18.00 | 52 | 52 | 1 |
| IcicleRow | 18.00 × 1.60 × 6.19 | 140 | 140 | 1 |
| RaiderLookout | 23.01 × 20.37 × 20.38 | 2,462 | 2,338 | 1 |
| RailTunnel_Portal | 114.69 × 29.89 × 51.72 | 1,574 | 1,518 | 1 |
| RailTunnel_Straight | 38.20 × 40.00 × 30.45 | 756 | 672 | 1 |
| RopeRailing | 20.73 × 0.84 × 4.85 | 216 | 216 | 1 |
| SignalHouse | 27.85 × 19.93 × 27.00 | 3,196 | 2,176 | 1 |
| SignalLamp | 2.08 × 3.60 × 16.10 | 96 | 68 | 1 |
| SnowCornice | 22.60 × 9.15 × 4.76 | 136 | 136 | 1 |
| SnowFence | 18.00 × 10.40 × 6.91 | 216 | 216 | 1 |
| SteelBridge_Span | 81.40 × 36.50 × 32.15 | 1,796 | 1,740 | 1 |
| SummitRefuge | 93.31 × 44.90 × 73.10 | 18,932 | 7,104 | 1 |
| Viaduct_Pier | 16.40 × 37.60 × 60.10 | 156 | 156 | 1 |
| Viaduct_Span | 80.40 × 36.00 × 66.15 | 1,536 | 1,536 | 1 |
| WeatherStation | 44.56 × 33.71 × 50.50 | 4,650 | 4,474 | 1 |
| WindFlag | 7.34 × 2.40 × 16.40 | 64 | 64 | 1 |

**Total budget:** **46,502 triangles** across 28 GLBs (budget ≤ 160,000), largest single mesh **7,104 triangles** (`SummitRefuge`, budget ≤ 16,000).

## Railway envelope & repeatable modules (28 wide × 26 high clear)

- `RailTunnel_Portal`: carved **16-segment stone arch** with raised keystone, flared retaining wing walls, snow cornice overhang, and wide `114.7 × 51.7` faceted granite cliff backdrop (no sky visible around arch). Clear `28 × 26` envelope (springing `z = 12.0`, radius `14.0`).
- `RailTunnel_Straight`: **40 studs long** (`y = −20..+20`), `28 × 26` clear, `10 × 9` maintenance shelter niche with timber bench on `+X`.
- `AvalancheShed_Bay`: **40 studs long** (`y = −20..+20`), `28 × 26` clear, open steel/stone colonnade on `−X`, single seamless retaining wall on `+X` (zero coplanar black strips), ribbed sloped roof with uphill snow bank & icicles. Pair ends with `AvalancheShed_End`.
- `Viaduct_Span`: **80 studs long** (`x = −40..+40`), `60` deep below track (`z = 0..−60`), curved **16-segment wedge-voussoir arch**, keystone, barrel soffit, projecting cornice, side maintenance walkways + railings. Pair with `Viaduct_Pier` (`60` tall, stepped battered footing & proud buttresses, inset slightly to prevent z-fighting).
- `SteelBridge_Span`: **80 studs long** (`x = −40..+40`), `28+ × 26+` clear riveted Pratt trusses, `+Y` walkway + railings.

## Enterable buildings & Round 2 upgrades

- **SummitRefuge (E):** 8 meshes (**18,932 tris**, max mesh **7,104**). Tall central great-hall gable with giant arched lit window & keystone voussoirs, carved timber trusses, 4 dormers, staggered West/East wings at different heights, buttressed stone base, track-side platform (**top `z = 5.50`**) with end stairs, string lamps, alpine flags, firewood piles, sled racks, 3 smoking stone chimneys, tall octagonal beacon tower with balcony & flag, secondary West turret. Interior: high hammer-beam trusses, grand stone fireplace with crossed logs & sculpted multi-layered flames, twin ring chandeliers, woven red-and-gold rug, long feast tables & benches, kitchen corner with brass kettle & shelves, upper walkable gallery with brass railing & bunks, journey trophies (route map, miniature train trophy on side pedestal, flanking pennants — no dead animals).
- **WeatherStation (E):** Raised on stone plinth & braced steel legs with outdoor steel stairs, stacked upper observation module, ribbed faceted radar dome with slit, lattice mast with guy wires, wind turbine, generator hut with cable runs, windward ice chunk & icicles. Interior: telemetry consoles with glowing screens, wall map, bunk bed with corner legs, potbelly stove.
- **CableCarStation (E) & CableCar:** Red bull-wheel lifted onto a raised steel A-frame gantry above the `12.4 × 11.6` doorway with twin haul cables & forward boarding deck (doorway view unobstructed).
- **SignalHouse (E):** Waist timber trim, snow-capped doorway awning, lantern, firewood pile, semaphore signal mast with twin glowing blades, zero window-header holes.
- **CliffHut (E):** Granite ledge base, entrance steps with stringers & posted handrails, porch posts, firewood pile, stove pipe & interior furniture.
- **RaiderLookout (E):** Battlement corner shields, warning flag, ladder with brackets, snow drift, lantern, blazing brazier.
- **IceCave (E):** Blue-ice loot cave (`14 × 13` clear opening), stalactites & brass loot crate.

## Window-header gap fix & ray-cast verification (`source/gap_check.py`)

Root cause: `plank_wall_y` / `plank_wall_x` previously skipped an entire plank row whenever it overlapped a window/door edge, leaving thin dark gaps above/below headers on tall-course walls (`C_ASHLAR`, `C_STEEL`, `C_SOOT_BRICK`). Replaced with exact 2D partitioning (`_split_wall_cells`) in both `v9-mountain-kit/source/kitlib.py` and `v8-mining-kit/source/kitlib.py` (and re-exported `v8-mining-kit/exports/Smelter.glb` at **8,568 tris**, max mesh **7,408**).

| Model | Rays cast | Result |
|---|---:|---|
| SummitRefuge | 2,630 | **PASS (0 leaks)** |
| WeatherStation | 1,938 | **PASS (0 leaks)** |
| SignalHouse | 1,543 | **PASS (0 leaks)** |
| CableCarStation | 2,316 | **PASS (0 leaks)** |
| CliffHut | 592 | **PASS (0 leaks)** |
| RaiderLookout | 838 | **PASS (0 leaks)** |

## Verification & renders

- `source/check.py`: **0 issues**, 1 contact group per GLB across all 28 models, total **46,502 / 160,000 tris**, max mesh **7,104 / 16,000**.
- `source/roundtrip.py` (Blender 5.2.3 LTS headless): **28 / 28 GLBs OK** with embedded `Mountain.png`.
- All **28 models** rendered (front + rear, plus bright interiors for all 8 enterable assets), including the 9 previously missing assets (`CliffRock_C`, `IcicleRow`, `SnowCornice`, `WindFlag`, `AvalancheDebris`, `BuriedPole`, `RopeRailing`, `AvalancheShed_End`, `Viaduct_Pier`).
- Comparison sheets: `renders/Compare-summit.png` (`LumberMill` vs `LakeStationCamp` vs `SummitRefuge`), `renders/Before-after.png` (`r1/` vs Round 2), `renders/Pass.png`, `renders/Overview.png`.

## Honest remaining flaws

- In `Overview.png`, `Viaduct_Span`'s deck sits at `z = 0` flush with the preview ground plane (appears dark due to coplanar preview plane; solo `Viaduct_Span.png` and `Pass.png` render it cleanly over `z = -60`). Also `CliffRock_B/C` sit close to `SteelBridge_Span` in the overview grid.
- On `AvalancheShed_Bay.png`, a tiny recessed triangle under the upper snow cornice casts a crisp hard shadow onto the dark stone apron; geometry itself is solid and free of z-fighting.
- `SummitRefuge`'s curling chimney smoke plumes are stylized low-poly white facets rather than translucent particles (intended to stay inside the static GLB atlas).
- `v8-mining-kit`'s `Smelter.glb` was re-exported cleanly with the `_split_wall_cells` wall fix, but its upper-wall bounding box in `gap_check.py` still needs a dedicated narrow upper-storey ray zone rather than the wide ground-storey bounds.
- Not tested in Roblox Studio (Studio was in use by another worker).
