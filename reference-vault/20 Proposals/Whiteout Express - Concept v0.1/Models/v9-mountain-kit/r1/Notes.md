# Mountain Pass · zone 4

Place the **28 individual GLBs in exports**. Blender XYZ, one unit per stud, +Z up and front −Y. Roblox position is `(x, z, −y)`. Use the common ground origin (`z = 0`), retaining every node offset. All assets share the custom **1024² 4×4 `Mountain.png` atlas** (dark faceted granite, basalt shadow rock, coursed railway ashlar masonry, heavy riveted steel, deep glacial sapphire ice, bright blue ice, slate roof shingles, warm alpine cedar/honey timber for interiors, crisp snow, expedition rust-red, signal orange-amber). Additional PBR materials: `Glass` (cold glazing), `GlassWarm` (warm orange-gold glazing), `Lantern`, `FlameOrange`, `FlameGold`, and translucent `Ice`.

## Measured full spans

Numbers match `source/check.py` and headless Blender 5.2.3 LTS round-trip re-import (`source/roundtrip.py`).

| Asset | X × Y × Z in studs | Triangles | Max mesh | Contact groups |
|---|---|---:|---:|---:|
| AvalancheDebris | 16.80 × 10.78 × 5.25 | 146 | 146 | 1 |
| AvalancheShed_Bay | 38.47 × 40.60 × 38.85 | 872 | 816 | 1 |
| AvalancheShed_End | 36.60 × 7.37 × 32.30 | 452 | 396 | 1 |
| BuriedPole | 6.85 × 7.20 × 11.15 | 96 | 96 | 1 |
| CableCar | 8.20 × 10.80 × 16.05 | 292 | 244 | 1 |
| CableCarStation | 36.96 × 38.27 × 23.60 | 3,120 | 2,132 | 1 |
| Cairn | 5.17 × 4.96 × 4.95 | 210 | 210 | 1 |
| CliffHut | 23.47 × 24.08 × 19.43 | 2,546 | 1,626 | 1 |
| CliffRock_A | 52.87 × 35.94 × 35.65 | 174 | 174 | 1 |
| CliffRock_B | 67.95 × 49.95 × 50.56 | 174 | 174 | 1 |
| CliffRock_C | 87.72 × 59.66 × 65.84 | 174 | 174 | 1 |
| IceCave | 47.66 × 38.87 × 25.00 | 512 | 512 | 1 |
| IcePillar | 7.39 × 6.40 × 18.00 | 52 | 52 | 1 |
| IcicleRow | 18.00 × 1.60 × 6.19 | 140 | 140 | 1 |
| RaiderLookout | 19.04 × 17.80 × 16.30 | 1,790 | 1,704 | 1 |
| RailTunnel_Portal | 88.09 × 26.55 × 46.59 | 998 | 942 | 1 |
| RailTunnel_Straight | 38.00 × 40.00 × 30.35 | 744 | 660 | 1 |
| RopeRailing | 20.73 × 0.84 × 4.85 | 216 | 216 | 1 |
| SignalHouse | 27.27 × 19.25 × 27.00 | 2,636 | 1,676 | 1 |
| SignalLamp | 2.08 × 3.60 × 16.10 | 96 | 68 | 1 |
| SnowCornice | 22.60 × 9.15 × 4.76 | 136 | 136 | 1 |
| SnowFence | 18.00 × 10.40 × 6.91 | 216 | 216 | 1 |
| SteelBridge_Span | 81.40 × 36.50 × 32.15 | 1,796 | 1,740 | 1 |
| SummitRefuge | 76.80 × 46.28 × 58.70 | 10,176 | 8,452 | 1 |
| Viaduct_Pier | 16.00 × 38.00 × 60.00 | 72 | 72 | 1 |
| Viaduct_Span | 80.00 × 34.40 × 66.15 | 964 | 964 | 1 |
| WeatherStation | 35.20 × 26.72 × 40.50 | 3,048 | 2,920 | 1 |
| WindFlag | 7.34 × 2.40 × 16.40 | 64 | 64 | 1 |

**Total budget:** **31,912 triangles** across 28 GLBs (budget ≤ 160,000), largest single mesh **8,452 triangles** (`SummitRefuge`, budget ≤ 16,000).

## Railway envelope & repeatable modules (28 wide × 26 high clear)

All rail structures clear the exact **28.0 wide × 26.0 high** train envelope centered on the track above rail base `z = 0`:
- `RailTunnel_Portal`: stone arch opening `28 × 26` clear, cliff backdrop `88 × 46.6`.
- `RailTunnel_Straight`: **40 studs long** (`y = −20..+20`), `28 × 26` clear, includes a `10 × 9` maintenance shelter niche on the `+X` wall.
- `AvalancheShed_Bay`: **40 studs long** (`y = −20..+20`), `28 × 26` clear, open steel/stone colonnade on `−X`, solid retaining wall on `+X`, continuous sloped snow roof. Pair ends with `AvalancheShed_End`.
- `Viaduct_Span`: **80 studs long** (`x = −40..+40`), `60` deep below track (`z = 0..-60`), side maintenance walkways + railings. Pair with `Viaduct_Pier` (`60` tall).
- `SteelBridge_Span`: **80 studs long** (`x = −40..+40`), `28+ × 26+` clear truss portal, riveted Pratt trusses, `+Y` walkway + railings.

## Enterable buildings & loot sites

- **SummitRefuge (E):** Grand stone & timber mountain hotel (final destination!). Track-side platform top at **`z = 5.50`** above rail base (`74 × 12.5`). Great hall (`64 × 31`) with double-height stone fireplace, tall glowing windows, ring chandelier, wide 18-step interior staircase climbing from `(−22.0, −4.5, 5.5)` to `(−4.0, −4.5, 17.7)`, walkable upper gallery wrapping 3 sides, twin slate-spired corner towers, central beacon lantern.
- **WeatherStation (E):** Main loot building (`33 × 23`) with faceted white radar dome, 24-stud antenna mast with amber beacon, roof instrument rack, front door `5.8 × 8.6`.
- **CliffHut (E):** Alpine refuge bolted to a granite cliff ledge (`z = 4.2`), 5 wooden entrance steps with stringers, door `5.2 × 8.0`.
- **SignalHouse (E):** Narrow two-storey railway interlocking house with twin semaphore arms & glowing orange lenses, door `5.2 × 8.2`.
- **IceCave (E):** Blue-ice loot cave (`14 × 13` clear opening), single cavernous room with translucent glacial ice stalactites & brass loot crate.
- **RaiderLookout (E):** Fortified stone/steel post with roof watch platform, ladder, and blazing brazier, door `5.2 × 8.0`.
- **CableCarStation (E) & CableCar:** Abandoned lift station with `12.4 × 11.6` bay & bullwheel, paired with red/steel alpine gondola cabin.

## Verification

- `source/check.py`: **0 issues**, 1 contact group per GLB across all 28 models, 0 bad normals, total **31,912 / 160,000 tris**, max mesh **8,452 / 16,000**.
- `source/roundtrip.py` (Blender 5.2.3 LTS headless): **28 / 28 GLBs OK** with embedded `Mountain.png`.
- Renders: `Pass.png`, `Overview.png`, `Compare-first.png`, plus front/rear/bright-interior views for enterable buildings and infrastructure.
- Not tested in Roblox Studio (Studio was in use by another worker).
