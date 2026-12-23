# Whiteout Express • W03 • revision 2

The approved original is preserved in r1. The original scene, exports and renders were byte-compared before edits. The packed Blender file contains the sleeper, three pines, ground, camera and lighting. The GLBs omit the stage and scale traveller.

| Asset | XYZ bounds in studs | Meshes | Triangles | Largest mesh |
| --- | --- | ---: | ---: | ---: |
| BunkCar | 40.40 × 21.28 × 19.01 | 43 | 35,798 | 6,264 |
| Pine_A | 13.14 × 14.09 × 20 | 1 | 2,248 | 2,248 |
| Pine_B | 14.73 × 16.08 × 26 | 1 | 2,344 | 2,344 |
| Pine_C | 15.99 × 15.62 × 32 | 1 | 2,344 | 2,344 |

The snow lip accounts for the additional overall width. The 19.2 body and 18 interior remain unchanged. A triangle bounds check found the central six studs clear from x −17 to 17 up to z 11.7 above the 3.6 floor. The end openings narrow to five studs. The doorway traveller measures 5 × 3.7 in height and width.

The four bays pair red with a writing desk and mug, blue with a planter, green with a sofa and mustard with a bookshelf. The floor uses staggered honey boards. The roof has continuous drifts, attached icicles and closing strips. Glass_Side and Glass_Door objects use a warm, double-sided alpha blend at 0.105 opacity. Door panes share hinge coordinates and must move with their doors. Blender lights supply the interior illumination. The three pines share one original atlas and use individually swept boughs.

## Checks and workflow

Blender 5.2.3 headless re-import verification matched mesh, triangle and material counts for all four GLBs. The external checker compared per-mesh triangle totals, decoded embedded texture pixels and dimensions with the Blender round trips. All matched. No Draco. The car has two 1024² atlases, Glass and Lantern. Each pine has one 1024² atlas. No downloaded assets. All five final Cycles views were visually reviewed. The first snow pass covered too much foliage, so the caps were narrowed. A second pass closed the roof end seams and adjusted the scenery for the doorway view.

The blender-3d and blender-director skills guided reference comparison and staged review. vehicle-artist informed pivots and wheel spacing. stylized-style guided the silhouettes and four accent colours. materials separated glazing and emission. uv-workflow informed tile padding. texture-workflow guided the Blender AO bake transferred to vertex colours. set-dressing informed the four furniture groups. vegetation-artist guided bough variation. asset-optimization guided the mesh budgets. export-pipeline and qa-review informed the round trips and render corrections. Geometry, chamfers and custom normals were generated outside Blender. Only typed tools operated Blender.

## Remaining limitations

Pine crowns still have pointed caps and a visibly stylised branch rhythm. Some folds are simplified and the floor texture repeats. AO is approximate per triangle. Window tint, vertex colours and illumination need native verification. No Roblox Studio, collision simulation, uploads or publishing. See Standard.md for reuse.
