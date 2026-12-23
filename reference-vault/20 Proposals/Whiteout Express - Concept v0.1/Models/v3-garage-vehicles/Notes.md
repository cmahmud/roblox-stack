# Whiteout Express • Garage and rescue crew
22 Dec 2026. Local visual models. Coordinates in studs, Z up, vehicles drive toward −X. Open garage-vehicles.blend for the packed parking preview. GarageCar.glb has no parked vehicles. The unladen tow sled is separate. Lighting, ground and the five-stud figure are presentation props.

| Export | Length × width × height | Triangles | Largest mesh |
|---|---|---:|---:|
| SnowCrawler | 20.649 × 7.800 × 8.160 | 13,900 | 6,736 |
| Snowmobile Red / Mustard / Teal / Blue, each | 10.838 × 2.331 × 4.326 | 4,454 | 1,600 |
| CargoSled with tow frame | 6.126 × 3.130 × 1.500 | 300 | 300 |
| GarageCar with deployed ramp | 48.750 × 21.276 × 16.784 | 26,766 | 6,264 |

## Boarding and cargo
Crawler seat markers 1–8 run front to rear, −Y then +Y per row. X = −7.42, −4.27, −1.12, 2.03. Y = ±1.86, Z = 2.97. Seat_2 is at the wheel. Pitch 3.15, lateral spacing 3.72, interior side skin at 3.73. A 3.70-wide rider reaches 3.71. Ceiling lining begins at 7.175, giving 4.205 above cushions. The lower ceiling lights are between seats. Each side has two approx. 6.5 × 5 sliding-panel openings serving adjacent rows. Slide a door and its matching glass outward then along X over its neighbour. Open one at a time per side. The deck is 2.32 above ground. Boarding needs a step up or jump. The timber bed provides about 5.4 × 6.0 inside the tie points for a 5 × 3.7 mat or six small 1.8-square crates. No cargo baked in.

Snowmobile Seat_1 (−0.38, 0, 2.47), Seat_2 (2.62, 0, 2.61). Two three-stud saddle sections, open overhead. Astride posture, arms outside the body and above the low passenger grips. The 3.7-wide rider envelope is wider than the machine. A full 3.6-wide physical seat cannot fit the specified 3.4-wide vehicle limit. Storage behind the passenger has a hollow box and separate lid.

## Parking and clearances
The original 35 × 18 floor stays at 3.6. Place the crawler at (−5.85, −3.18, 3.6), red at (−10.9, 5.64, 3.6), mustard at (0.85, 5.64, 3.6), all unrotated. Recessed the running gear, narrowed the ski stance and moved the workshop forward. No bed shortening. Leave sleds off the lanes. Front door width 5. Walk down Y 0 to X 7, turn toward Y 2.6 and continue to the ramp. Parked aisle spans Y 0.72 to 4.475, width 3.755, with doors closed and no riders. Board from the aisle. The aisle is narrower with arms out or panels extended.

Rear opening 15 × 8.8. Crawler side gap 0.42 minimum and level overhead gap 0.64. Ramp hinge (−20,0,3.6), run 8.55 and drop 3.6. Inner rail at 7.16 minus outer running gear at 6.74 gives 0.42. These are static cross-sections. Track contact with the floor and ribs is intentional. First snowmobile has a straight line out. A centred 3.70-wide rider reaches 7.49 against the 7.50 jamb, only 0.01 margin. Tuck arms for actual play. Second machine queues behind the first.

## Pivots and verification
Per-export source/*.json lists every pivot as [X,Y,Z,triangles]. Roll wheels on local Y, steer skis and bars about Z, rotate lid and tailgate about Y. Crawler doors and corresponding glass share leading lower origins. Garage Door1 and Glass_Door1 share (17.75,−2.5,3.6). Static glass follows its body. Tracks are separate rigid visual groups. The shell retains the sample's bogie groups.

Generated outside Blender from the copied v3-engine-garage generator in source/base.py. Run python3 source/build.py 5 SnowCrawler from here, substituting the other export stems as needed. Bake each Proxy alone via Blender AO on Occlusion at 1792², 12 samples, margin 1 to source/<stem>AO.png. Identical snowmobile geometry shares the red bake. Repeat in mode 4 for embedded GLBs. Run source/person.py and source/stage.py for staging inputs. Use the garage and Crew, Red and Gold staging copies together. Keep base.py line numbers stable.

Blender 5.2.3 headless via typed tools. Six draft views under source and six final Cycles renders at 1600 × 900. Added windshield wipers, rear markings, handles and revised framing after review. All seven uncompressed GLBs re-imported and exported with vertex colours. source/check.py matched mesh triangle counts, bounds and decoded atlas pixels and checked for Draco. See source/roundtrip.txt. source/measure.py checks vehicle bounds, static gaps, seat count and identical variant geometry.

Remaining weaknesses include a boxy cab, simple wheel and tread forms, tight rider and ceiling margins and bright glass reflections. No avatar rig fitting, animated door travel, steering, tow linkage, collisions, ramp breakover, Roblox Studio or upload tests. The visuals do not establish dynamic clearance.
