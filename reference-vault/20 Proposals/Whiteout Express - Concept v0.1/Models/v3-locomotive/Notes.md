# Whiteout Express • W01 locomotive

Local visual review • 22 December 2026. One unit per stud, Z up, +X forward. The packed Blender file includes the camera, lighting and curved track for sightline review. The GLB contains the locomotive alone.

## Fit

Overall 57.862 × 21.799 × 23.519 studs including the plow, steps, snow, stack and rear flanges. X runs from the retained −20.2 rear coupler to +37.662. The cab shell spans X −18 to +4. The clear wall dimensions are 21 × 18, with floor at Z 3.6 and wall height 10.1. The round barrel including smokebox runs from X 4 to 28.7 with a 9.48 diameter main section. The rear bogie and coupler keep the approved sleeper alignment.

Both doorways are 5 × 8.1. Rear door centre X −17.75, Y 0. Side door centre X −7, Y −9.3. Move each Glass_Door or Glass_SideDoor with the hinge object sharing its origin. The centre route was checked by triangle bounds for a five-stud span from X −17 through +0.5 at Z 3.601–11.7. Turn toward −Y for the driver's seat. The cab has room for companions in the shared aisle. No four-avatar collision test was run.

## Running gear

Nominal gauge 8.2. Six individual 3.6-radius drivers spin about local Y at X 8.1, 15.75 and 23.4 on Y ±4.1. Side rods and connecting rods have their own origins at the centre crank pin with 1.49 throw. Leading truck centre X 30, wheel radius 1.56. Rear truck centre X −11.5 with two 1.4-radius wheelsets and 1.65 flanges. The leading truck is one assembly. Static pose only. Piston travel, rod motion and wheel clearances through a full rotation have not been simulated.

## Checks and limitations

Blender 5.2.3 headless, typed operations. First review caught a frame intrusion through the floor and a poor forward view. The second review led to a narrower console beside the valve and extra front detailing. All five final 1600 × 900 images were opened for review. The driver's eye is at (−1.69, −7.05, 9.4). The rails bend toward the driver's side starting at X 43. The forward view shows the distant bend, with the near track obscured by running gear. In source/sightline.py, the centreline at stations 96 through 126 in six-stud steps cleared opaque geometry from both mirrored viewpoints on corresponding bends. Samples at 59, 74 and 89 were blocked. The opposite eye is a geometric check only. The model does not provide an unobstructed straight-down-track view. The bell and counterweights are simplified, the stack mouth uses a dark cap, and the snow edge remains stylized.

The Blender round trip matched all 60 mesh triangle counts, bounds and decoded pixels of both embedded 1024² atlases. Total 43,966 triangles, largest mesh 5,232. Separate glass and emission materials. No Draco. No Roblox Studio, uploads, live rendering or physics verification.

## Reproduction

In this folder run python3 source/assemble.py to combine the copied base with source/loco.py. Run python3 source/build.py 5 Engine, import source/EngineProxy.glb alone and bake Occlusion AO at 1792² with 12 samples and margin 1 to source/EngineAO.png. Run python3 source/build.py 4 Engine. Re-bake after geometry edits. Import exports/Engine.glb alone and export source/EngineRound.glb with vertex colours and no Draco. Run python3 source/check.py and python3 source/clearance.py Engine. The staging rails come from source/track.py. The following table uses GLB local coordinates in Blender axes.

## Engine

Object | Local pivot XYZ | Triangles
---|---|---:
Body | 0, 0, 0 | 816
Floor | 0, 0, 3.6 | 648
Lining | 0, 0, 3.6 | 180
Glass_Side-1 | 0, -9.34, 9.3 | 4
Door-1 | -17.75, -2.5, 3.6 | 224
Glass_Door-1 | -17.75, -2.5, 3.6 | 2
Glass_Side1 | 0, 9.34, 9.3 | 6
Roof | 0, 0, 13.7 | 3844
Coachwork | 0, 0, 0 | 3724
Vestibules | 0, 0, 0 | 760
Marker-1-1 | -18, -4, 10 | 84
Marker-11 | -18, 4, 10 | 84
Chassis | 0, 0, 0 | 184
Bogie-1 | -11.5, 0, 1.4 | 1944
Joinery | 0, 0, 3.6 | 1320
Lamp(-13, 0) | -13, 0, 13.9 | 176
Lamp(-6, 0) | -6, 0, 13.9 | 176
Lamp(1, 0) | 1, 0, 13.9 | 176
SideJamb | -8.5, 0, 0 | 24
SideDoor | -9.5, -9.3, 3.6 | 96
Glass_SideDoor | -9.5, -9.3, 3.6 | 2
RunningBoards | -8.5, 0, 0 | 92
Glass_Cab | 3.75, 0, 7 | 4
Frame | 0, 0, 0 | 1520
Barrel | 4, 0, 11.28 | 5232
Smokebox | 28.6, 0, 11.28 | 2628
Beacon | 28.9, 0, 14.42 | 744
Stack | 24.6, 0, 15 | 736
SteamDome8 | 8, 0, 15.3 | 300
SteamDome14 | 14, 0, 15.3 | 300
Bell | 19, 0, 15.8 | 320
Horn | 1, -4, 15 | 384
Drift | 4, 0, 15.6 | 1404
Axles | 0, 0, 0 | 132
Drive_-1_8.1 | 8.1, -4.1, 3.6 | 800
Drive_-1_15.75 | 15.75, -4.1, 3.6 | 800
Drive_-1_23.4 | 23.4, -4.1, 3.6 | 800
SideRod-1 | 15.75, -5.71, 2.11 | 404
ConnectingRod-1 | 15.75, -6.61, 2.11 | 116
Piston-1 | 26.84, -6.61, 4.66 | 104
Cylinder-1 | 28.14, -6.61, 4.66 | 328
Drive_1_8.1 | 8.1, 4.1, 3.6 | 800
Drive_1_15.75 | 15.75, 4.1, 3.6 | 800
Drive_1_23.4 | 23.4, 4.1, 3.6 | 800
SideRod1 | 15.75, 5.71, 2.11 | 404
ConnectingRod1 | 15.75, 6.61, 2.11 | 116
Piston1 | 26.84, 6.61, 4.66 | 104
Cylinder1 | 28.14, 6.61, 4.66 | 328
LeadingTruck | 30, 0, 1.56 | 428
Plow | 32.7, 0, 3.3 | 1088
Coal | -13.38, -6.72, 3.6 | 628
Radio | -13, 7, 3.6 | 352
Chart | -7, 7, 3.6 | 352
Receiver | -13, 7, 6.6 | 140
Route | -7, 7, 6.6 | 208
Driver | -1.69, -7.05, 3.6 | 224
Console | 1.77, -6.46, 3.6 | 1416
Tools | -1, 7, 3.6 | 352
Toolbox | -1, 7, 6.6 | 228
Backhead | 2.7, 0, 3.6 | 3576
