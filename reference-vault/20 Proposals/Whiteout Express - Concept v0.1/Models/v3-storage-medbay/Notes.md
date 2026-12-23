# Whiteout Express • stores and infirmary

Original local visual models based on the approved v3 bunk shell and train floor plan. One unit per stud, +X forward, +Z up. Both 35 × 18 interiors have floor top 3.6, nominal wall height 10.1, gauge 8.2 and coupler ends at ±20.2. The combined Blender scene places the car centres at X −20.2 and +20.2. The following pivots are local to the individual exports.

| Asset | Overall XYZ including hardware and snow | Meshes | Triangles | Largest mesh |
|---|---|---:|---:|---:|
| StorageCar | 40.40 × 21.46 × 16.78 | 47 | 29,754 | 5,764 |
| MedbayCar | 40.40 × 21.46 × 19.01 | 38 | 35,292 | 5,984 |
| Pine_A | 12.93 × 13.84 × 20 | 1 | 2,290 | 2,290 |
| Pine_B | 15.54 × 14.70 × 26 | 1 | 2,416 | 2,416 |
| Pine_C | 16.56 × 17.44 × 32 | 1 | 2,476 | 2,476 |

The 5 × 8.1 end openings are centred at Y 0, X ±17.75. Move Glass_Door with the matching hinged leaf. The side opening spans X −2.5 to +2.5 in the −Y wall at Z 3.6–11.7. SlideDoor sits outside the wall with overlapping edges. Translate it +5.3 along X to open. SlideTrack stays fixed. No animation or collision setup. The segmented tank, drums and crates represent fuel and stock. The rear food and supply racks deliberately have open bays. The infirmary has four beds, gathered screens, a jar cabinet, washstand, pack hooks and stove. The heart shield is original artwork.

## Production and checks

Run python3 source/build.py 5 store and repeat with med from this directory to generate per-car proxies. In an empty Blender scene import one proxy and bake ambient occlusion on Occlusion at 1792² with 12 samples, one pixel margin to source/StorageCarAO.png or source/MedbayCarAO.png. Repeat for the other car. Run mode 4 for each. The store run also produces all three trees. Stage 0 skips AO. Python requires Pillow, NumPy and macOS Georgia Bold. source/layout.py prepares translated copies for scene assembly.

Two review rounds covered the door-side exteriors, aisle, bed and trees. Changes included removing duplicate badges, relocating the chimney, adjusting privacy screens, adding gauge marks and replacing painted snow bands with separate uneven snow volumes. Final images use Cycles and local lights. The GLBs contain the materials and emissive surfaces, without the stage lights.

Blender 5.2.3 headless imported each delivery separately and exported source/*Round.glb with active vertex colors and Draco off. source/check.py compares triangle counts per mesh as a sorted list, decoded embedded RGB pixels and dimensions. All five matched. Both cars passed source/clearance.py with their respective asset names, checking triangle bounds through the middle six studs from X −17 to 17 up to Z 11.7. End trim narrows to the planned openings. Each car uses two embedded 1024² atlases and all trees use the same 1024² pine artwork.

## Limits

Blender reports split vertices and open surfaces on the deliberately face-split UV meshes. These are display models, not watertight solids. Cloth folds, cabinet contents and coal are simplified. Some pine boughs still have a regular faceted rhythm. AO is approximate per triangle. The clearance check covers the fixed aisle, not dynamic character or door collisions. Glass blending, scale, lighting and interaction have not been tested in Roblox. No uploads.

### MedbayCar 

| Object | Pivot XYZ | Triangles |
|---|---|---:|
| Body | 0, 0, 0 | 428 |
| Floor | 0, 0, 3.6 | 996 |
| Lining | 0, 0, 3.6 | 192 |
| Glass_Side-1 | 0, -9.34, 9.3 | 6 |
| Door-1 | -17.75, -2.5, 3.6 | 224 |
| Glass_Door-1 | -17.75, -2.5, 3.6 | 2 |
| Glass_Side1 | 0, 9.34, 9.3 | 6 |
| Door1 | 17.75, -2.5, 3.6 | 224 |
| Glass_Door1 | 17.75, -2.5, 3.6 | 2 |
| Roof | 0, 0, 13.7 | 5984 |
| Coachwork | 0, 0, 0 | 5048 |
| Vestibules | 0, 0, 0 | 1520 |
| Marker-1-1 | -18, -4, 10 | 84 |
| Marker-11 | -18, 4, 10 | 84 |
| Chassis | 0, 0, 0 | 488 |
| Bogie-1 | -11.5, 0, 1.4 | 1944 |
| Marker1-1 | 18, -4, 10 | 84 |
| Marker11 | 18, 4, 10 | 84 |
| Bogie1 | 11.5, 0, 1.4 | 1944 |
| Joinery | 0, 0, 3.6 | 3744 |
| SlideDoor | 0, -10.32, 3.6 | 352 |
| SlideTrack | 0, 0, 0 | 124 |
| Cot(-13, 6.19) | -13, 6.19, 3.6 | 988 |
| Privacy(-9.5, 6.19) | -9.5, 6.19, 12 | 728 |
| Cot(-4.85, 6.19) | -4.85, 6.19, 3.6 | 988 |
| Privacy(-1.3499999999999996, 6.19) | -1.35, 6.19, 12 | 728 |
| Cot(3.3, 6.19) | 3.3, 6.19, 3.6 | 988 |
| Privacy(6.8, 6.19) | 6.8, 6.19, 12 | 728 |
| Cot(-13, -6.19) | -13, -6.19, 3.6 | 988 |
| Privacy(-9.5, -6.19) | -9.5, -6.19, 12 | 728 |
| Apothecary(12.57, 6.63) | 12.57, 6.63, 3.6 | 2128 |
| Washstand(6.52, -6.6) | 6.52, -6.6, 3.6 | 652 |
| PackRail(13.64, -8.85) | 13.64, -8.85, 9.15 | 524 |
| Pendant(-13, 0) | -13, 0, 14.7 | 220 |
| Pendant(-5, 0) | -5, 0, 14.7 | 220 |
| Pendant(3, 0) | 3, 0, 14.7 | 220 |
| Pendant(12, 0) | 12, 0, 14.7 | 220 |
| Fireside(-6, -6.94) | -6, -6.94, 3.6 | 680 |

### Pine_A 

| Object | Pivot XYZ | Triangles |
|---|---|---:|
| Pine_A | 0, 0, 0 | 2290 |

### Pine_B 

| Object | Pivot XYZ | Triangles |
|---|---|---:|
| Pine_B | 0, 0, 0 | 2416 |

### Pine_C 

| Object | Pivot XYZ | Triangles |
|---|---|---:|
| Pine_C | 0, 0, 0 | 2476 |

### StorageCar 

| Object | Pivot XYZ | Triangles |
|---|---|---:|
| Body | 0, 0, 0 | 416 |
| Floor | 0, 0, 3.6 | 996 |
| Lining | 0, 0, 3.6 | 180 |
| Glass_Side-1 | 0, -9.34, 9.3 | 6 |
| Door-1 | -17.75, -2.5, 3.6 | 224 |
| Glass_Door-1 | -17.75, -2.5, 3.6 | 2 |
| Glass_Side1 | 0, 9.34, 9.3 | 4 |
| Door1 | 17.75, -2.5, 3.6 | 224 |
| Glass_Door1 | 17.75, -2.5, 3.6 | 2 |
| Roof | 0, 0, 13.7 | 5764 |
| Coachwork | 0, 0, 0 | 4780 |
| Vestibules | 0, 0, 0 | 1520 |
| Marker-1-1 | -18, -4, 10 | 84 |
| Marker-11 | -18, 4, 10 | 84 |
| Chassis | 0, 0, 0 | 488 |
| Bogie-1 | -11.5, 0, 1.4 | 1944 |
| Marker1-1 | 18, -4, 10 | 84 |
| Marker11 | 18, 4, 10 | 84 |
| Bogie1 | 11.5, 0, 1.4 | 1944 |
| Joinery | 0, 0, 3.6 | 2852 |
| SlideDoor | 0, -10.32, 3.6 | 352 |
| SlideTrack | 0, 0, 0 | 124 |
| Pantry(2, 6.63) | 2, 6.63, 3.6 | 400 |
| Supplies(11.43, 6.63) | 11.43, 6.63, 3.6 | 1480 |
| Flour(-0.44, 6) | -0.44, 6, 4.02 | 120 |
| Flour(1.36, 6) | 1.36, 6, 4.02 | 120 |
| Flour(3.16, 6) | 3.16, 6, 4.02 | 120 |
| Crate(8.45, 6.36) | 8.45, 6.36, 4.02 | 188 |
| Crate(11, 6.36) | 11, 6.36, 4.02 | 188 |
| Crate(13.55, 6.36) | 13.55, 6.36, 4.02 | 188 |
| Quilts(9, 6.4) | 9, 6.4, 6.25 | 384 |
| Quilts(12.67, 6.4) | 12.67, 6.4, 6.25 | 384 |
| Crate(5.9, -6.39) | 5.9, -6.39, 3.6 | 188 |
| Crate(10.1, -6.39) | 10.1, -6.39, 3.6 | 188 |
| Crate(6.1, -6.38) | 6.1, -6.38, 7.24 | 188 |
| Locker(-9.3, -6.76) | -9.3, -6.76, 3.6 | 168 |
| Locker(-6.78, -6.76) | -6.78, -6.76, 3.6 | 168 |
| Locker(-4.26, -6.76) | -4.26, -6.76, 3.6 | 168 |
| Coal(-14, -6.54) | -14, -6.54, 3.6 | 452 |
| Reservoir(-11, 6.07) | -11, 6.07, 3.6 | 784 |
| Drum(-3.93, 6.12) | -3.93, 6.12, 3.6 | 328 |
| Drum(14.65, -6.39) | 14.65, -6.39, 3.6 | 328 |
| Valve(-11, 6.07) | -11, 6.07, 8.55 | 184 |
| Pendant(-13, 0) | -13, 0, 14.7 | 220 |
| Pendant(-5, 0) | -5, 0, 14.7 | 220 |
| Pendant(3, 0) | 3, 0, 14.7 | 220 |
| Pendant(12, 0) | 12, 0, 14.7 | 220 |
