# Whiteout Express • four-room sleeper

One unit per stud, +X forward, Z up. The body is 47 × 19.2 with 46 × 18 inside. Floor Z 3.6. End openings are 5 × 8.1 at Y 0 with door and glazing pivots at (±23.25, −2.5, 3.6). Coupler tips X ±25.7, total pitch 51.4. Bogie centres (±15.1, 0, 1.4), axles ±2.4 from centres, nominal gauge 8.2. Snow, steps and chimney included in overall bounds 51.40 × 21.28 × 19.01.

## Room plan

Dividers at X −10.3, 0 and 10.3. The open side faces the window aisle at Y −4.1. End rooms gain width to compensate for the turns. Measurements below use the inside faces of base trim at X ±22.675, divider trim offset 0.2 and rear trim at Y 8.68. Floor areas are before removable furniture.

| Rooms from −X | Floor footprint | Area | Bed X | Locker X |
|---|---|---:|---:|---:|
| 1 red / 4 green | 12.175 × 12.78 less a 4.455 × 6.42 corner | 127.0 each | ±15.34 | ±20.25 |
| 2 mustard / 3 blue | 9.90 × 12.78 | 126.52 each | ±3.62 | ±8.40 |

Bed Y 6.65, locker Y 7.03. Use the room's sign for X. All loose items pivot at bottom centre. The loft platform underside is 5.6 above ground. Each bay has a 6 × 8 empty rectangle at absolute X 2–8 or 11–17, Y −3.6 to 4.4.

The end fronts wrap around turnouts instead of continuing across the doors. With either sign, the rail runs from |X| 10.41 to 18.22 at Y −4.1, turns to Y 2.32 and returns to |X| 22.79. The end opening is continuous around the bend (18.8 along the track, 7.81 straight facing the aisle). There is no corner post. The middle openings measure 9.14 between gathered curtains. This layout trades equal widths and a straight end frontage for access with privacy curtains drawn.

The nominal aisle is 4.9 wall to track, 4.58 to the baseboard. A 4-wide route fits at Y −8.48 to −4.48, turning up at |X| 18.38–22.38 and crossing the open threshold at Y ±2. Tested triangle bounding boxes to character height 5 with both curtain variants present, excluding moving doors and their glass. Keep doors out of the route when open. This is a geometric check only.

## Use

The packed blend opens with the car staged and curtains gathered. The portable GLB contains both variants as geometry. Hide Curtain_1_Closed through Curtain_4_Closed on import and swap visibility with each matching Open mesh for privacy. Both share a rail-start pivot. Hide Roof, Pendant_* and Arch_* to see the floor plan as in 05. The traveller and optional furnishings are render staging only. The decorative example uses the same exported desk, chair, rug, planter, poster frame, armchair, wall shelf and lamp.

Run python3 source/build.py 5 in this folder to regenerate the proxy. Bake Occlusion using Blender AO, 1792², 12 samples, margin 1 into source/AO.png. Closed curtains are offset in the bake to avoid shadowing open rooms. Run python3 source/build.py 4 to rebuild. Use python3 source/clearance.py for the clearance checks. For round trips import each export alone into Blender and export to source/round/<stem>.glb with active vertex colours enabled, then run python3 source/check.py. Temporary round trips are omitted. No Draco. The two 1024² atlases use the sample tile key. Glass and Lantern are separate materials. Furniture embeds only Interior.

## Review

The first view obscured the aisle with a close curtain. Moving along the aisle and widening the view revealed adjacent rooms. The first room view showed the lamp behind the locker. It moved to the bed side, and curved timber fascia replaced the shallow lintel. The clearance check caught protruding window ties, which were recessed. The broad timber surfaces still repeat grain, the closed drapes have angular folds, and overhead views hide some trim. AO is approximate per triangle. No Roblox Studio, live interaction, collision, animation, upload or publication.

Blender 5.2.3 round trips matched per-mesh triangle counts, decoded atlas pixels and bounds on all 16 GLBs. See source/verification.txt for XYZ dimensions, mesh and triangle totals. The car uses 49 meshes, 42,106 triangles including both privacy states, largest mesh 7,172. Furniture ranges from 200 to 904 triangles. Six Cycles PNGs at 1600 × 900.
