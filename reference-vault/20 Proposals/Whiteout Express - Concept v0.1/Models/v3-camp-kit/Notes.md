# Whiteout Express winter camp

Use the 18 individual files in exports for placement. The packed Blender scene arranges the kit with the three v3-storage-medbay pines, camera, ground and lights for review. The pines use their own sample texture only in the presentation scene. The 18 deliveries use shared 1024² Exterior and Interior PNGs embedded as needed, plus separate glass and luminous materials. No Draco. AO is baked into COLOR_0, so preserve vertex colors on import.

## Placement

One Blender unit equals one stud. Z up, front toward −Y, origin at ground level at the centre of the nominal footprint. Standard glTF Y-up conversion maps (x,y,z) to (x,z,−y). Keep the mesh offsets together. Asymmetric fittings, steps, snow and branches extend beyond nominal footprints.

- Cabin_Large has a 30 × 24 base and Door_Cabin_Large hinge (−2.5, −9, 1).
- Cabin_Small has a 20 × 18 base and Door_Cabin_Small hinge (−2.5, −6, 1).
- FishingHut has a 10 × 10 base and Door_FishingHut hinge (−2.5, −3.35, 1).
- All three have floor Z 1, 5 × 8.1 framed openings and at least 10 studs of standing headroom in the centre. Rotate the separate door −90° around local Z for an outward opening. Glass_* panes are separate. The hut has a recessed ice hole at (0, 2), a stool, a wall rod, a bucket and a shelf lamp. The dark water is a shallow visual inset. See source/hut.png for the interior.
- StationShelter posts fit a 28 × 10 site. Put its origin at deck height. TraderStall fits a 12 × 8 site plus canopy.
- PlatformSection uses a 20 × 12 deck at Z 3.6. Repeat at X intervals of 20. The two edges at ±10 meet exactly with a shallow bevel like the other board joints. Back snow reaches 3.945. PlatformSteps climbs toward +Y in six 0.6 rises. Place at (0,−9,0) relative to a section. FenceSection repeats at X intervals of 10.
- Glow_LanternPost and Glow_Campfire are independent meshes. Lamp lighting in the interior render is illustrative. No runtime lights, effects, collision proxies or interaction scripts are supplied.

## Measured bounds

Full mesh sizes include below-ground footings, eaves and decorative snow. The last column counts mesh objects.

| Asset | X × Y × Z | Z range | Triangles | Meshes |
|---|---|---|---:|---:|
| Barrel | 3.06 × 3.14 × 4.22 | 0.00 to 4.22 | 392 | 1 |
| Cabin_Large | 34.03 × 28.32 × 20.72 | -1.50 to 19.22 | 10890 | 9 |
| Cabin_Small | 23.95 × 22.27 × 20.72 | -1.50 to 19.22 | 9706 | 9 |
| Campfire | 7.08 × 9.78 × 3.62 | -0.07 to 3.55 | 850 | 2 |
| Crate | 3.56 × 3.66 × 3.20 | 0.00 to 3.20 | 612 | 1 |
| FallenLog | 10.12 × 3.49 × 2.61 | -0.06 to 2.55 | 344 | 1 |
| FenceSection | 10.00 × 0.98 × 4.34 | 0.00 to 4.34 | 308 | 1 |
| FishingHut | 13.87 × 14.21 × 18.47 | -1.50 to 16.97 | 4978 | 4 |
| LanternPost | 3.46 × 1.68 × 10.44 | 0.00 to 10.44 | 428 | 2 |
| PlatformSection | 20.00 × 12.00 × 5.44 | -1.50 to 3.94 | 1300 | 1 |
| PlatformSteps | 7.00 × 6.00 × 3.60 | 0.00 to 3.60 | 408 | 1 |
| Signpost | 7.35 × 0.97 × 7.55 | 0.00 to 7.55 | 332 | 1 |
| Sled | 8.11 × 3.52 × 1.50 | 0.00 to 1.50 | 568 | 1 |
| SnowRock_A | 6.50 × 5.22 × 2.98 | -0.47 to 2.51 | 340 | 1 |
| SnowRock_B | 8.04 × 5.27 × 4.53 | -0.47 to 4.06 | 510 | 1 |
| StationShelter | 32.02 × 14.21 × 16.20 | -1.50 to 14.70 | 3530 | 3 |
| TraderStall | 12.76 × 9.90 × 11.36 | -1.50 to 9.86 | 3220 | 1 |
| WoodPile | 5.52 × 3.40 × 3.29 | 0.00 to 3.29 | 956 | 1 |

## Verification and limits

Generated outside Blender from the approved sample geometry helpers and palette. Run python3 source/build.py 5 from this folder for the isolated AO proxy. Bake Occlusion in Blender at 2048², 12 samples, 1 pixel margin to source/AO.png, then run python3 source/build.py 4. Mode 5 temporarily writes unshaded exports. The final mode samples the bake per triangle and stores vertex shading. Rebuild the bake whenever geometry changes.

Blender 5.2.3 imported each delivery into a cleared scene and exported source/*Round.glb with active vertex colors. Run python3 source/check.py against those files. All 18 passed mesh names, counts, triangle limits, per-mesh bounds and decoded atlas pixel checks. The script also checks deck height and join extents, and tests the reimported stationary triangles against a 3.7-wide, 5-high central passage with the door removed and 0.1 floor clearance. No Roblox Studio testing, animated door sweep or physics validation.

## Revision 2 review

The original 18 exports and five renders are in r1. Run shasum -a 256 -c original.sha256 inside r1 to verify them. The packed original scene and generator are also there.

Shortened station posts and lamp hangers, lowered the trader posts, and tucked the icicle bases under the cabin and station snow. Both rocks use smoothly shaded, uneven skirts that turn back into the stone. The fire uses orange and yellow emissive layers on Glow_Campfire. The new pines are presentation-only. Rebuilding the scene requires the sibling v3-storage-medbay exports and Pine texture.

Reviewed all pieces from above and below in Blender, plus the five 1600 × 900 Cycles views and the hut close-up. Ready for import review. The rock bodies are still faceted and the flame is static. The station partly obscures the smaller buildings in the camp view. The roofs and furnishings use overlapping component meshes, unsuitable as a single convex collision hull.
