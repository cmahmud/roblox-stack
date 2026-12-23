# Whiteout Express • Snow crawler

Local visual review, 22 December 2026. Open crawler.blend for the empty hauler or use exports/SnowCrawler.glb. The character, crates, parked machines and garage are render props only.

## Fit and controls

Z up, −X forward, one unit per stud. Bounds −10.472 to 10.070 X, ±3.370 Y and −0.0032 to 7.950 Z. Overall 20.542 × 6.740 × 7.953. The outermost angled cleat corners settle 0.0032 into the floor.

| Object | Origin XYZ | Intended motion |
|---|---|---|
| Seat_1 | −4.32, 0, 3.01 | Driver facing −X |
| Plough | −7.20, 0, 1.55 | Lift arms rotate about Y |
| Tailgate | 9.79, 0, 2.71 | Fold outward about Y |
| FuelTank | −7.01, −3.17, 4.13 | Cap centre, Z axis |
| Stretcher_1 | 4, 0, 2.64 | Alternate load centred along X |

Seat to ceiling 4.235. Open sides have about 3.8 studs between nose and handrail and 4.7 to the roof above the floor. Board sideways with a step or jump and a seated transition. A five-stud character cannot stand upright inside. The gauge is a fixed illustration.

Bed between rails 11.40 × 6.03, with 6.00 of timber decking. Tarp overhang near the headboard starts above the lower crate layer. Cargo_1–8 mark bottom centres at X 0.26, 2.16, 4.06 and 5.96 on Y −1.07 then +1.07, Z 2.64. Cargo_9–16 repeat at Z 4.44. Sixteen 1.8 crates leave the tail free. For a stretcher use a separate arrangement, for example a 5 × 3.7 mat centred at the marker with crates at X 8. Marker mesh origins are authoritative. Tiny marker geometry sits inside the floor or cushion. See source/SnowCrawler.json for all pivots and triangle counts.

## Garage

Park without rotation at (−5.85, −3.18, 3.60), red at (−10.90, 5.64, 3.60), mustard at (0.85, 5.64, 3.60). The crawler spans Y −6.55 to +0.19. Both snowmobiles begin at Y 4.475. Clear aisle 4.285. Straight out the 15 × 8.8 opening leaves 0.95 at the near jamb, 0.85 overhead and 0.61 to the inner ramp rail at 7.16. Static, unloaded and level only. The low blade may need lifting at the ramp transition.

## Build and QA

Ordinary Python with NumPy, Pillow and macOS fonts. From this folder run `python3 source/build.py 5 SnowCrawler`. Import source/SnowCrawlerProxy.glb alone and bake Occlusion AO to source/SnowCrawlerAO.png at 1792 square, 12 samples, one-pixel margin. Run `python3 source/build.py 4 SnowCrawler` to shade vertices and embed two 1024 square atlases. Glass and Lantern stay separate. Interior tile 14 carries the fuel label. Regenerate staging with person.py, load.py and stage.py under source. The display figure was moved to (7.8, −6.3, 0).

Blender 5.2.3 headless via typed bridge. First draft had a bare nose and flat hubs. Added the blade, winch, tanks and bolt recess colours. Second draft hid the exhaust in the roof and left the gauge ambiguous. Moved the stack outside, labelled the dial and narrowed running gear and fittings to clear the rails. Final seating headroom 4.235. The side view still shows fairly repetitive wheels and a straight roof snow lip. Staged cargo uses the same simple timber finish as the sides.

41 mesh objects, 13,342 triangles total, largest 6,258. Uncompressed GLB. Re-import and Blender GLB export with active vertex colours to source/SnowCrawlerRound.glb, then run source/check.py and source/measure.py. The visual mesh uses independent flat faces with UV seams. Blender flags coincident vertices and open boundaries. Do not use as watertight collision geometry. No rig, animated tracks, physical boarding, fuel logic, moving hinge sweep, ramp driving or Roblox testing.
