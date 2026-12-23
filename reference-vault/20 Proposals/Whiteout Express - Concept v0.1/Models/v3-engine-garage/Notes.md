# Whiteout Express • W01 and W05

Local visual review, 22 December 2026. One unit per stud, Z up and +X forward. The packed Blender scene places the garage at the origin and the engine 40.4 studs ahead to demonstrate the coupler alignment. Object names in that scene carry car prefixes. Each GLB uses its own local coordinates as listed below.

| Asset | XYZ extent including snow, flanges and steps | Meshes | Triangles | Largest |
| --- | --- | ---: | ---: | ---: |
| Engine | 44.481 × 21.802 × 21.349 | 38 | 33,340 | 6,508 |
| GarageCar | 48.750 × 21.276 × 16.784 | 39 | 35,082 | 6,264 |

Both use the sample's 35 × 18 interior, 19.2 exterior body width, 3.6 floor, 13.7 wall top, 8.2 nominal gauge and bogies at X ±11.5. Only the train-facing ends carry couplers, to X −20.2 on the engine and +20.2 on the garage. End doors are 5 × 8.1, centred at Y 0 on X −17.75 and +17.75 respectively. The engine side door centres on X 1.5, Y −9.3 with the same opening size. Move Glass_Door and Glass_SideDoor with their respective doors, and Glass_Cowl with its snowmobile.

The cab controls are offset to −Y to preserve the aisle. Triangle bounds checks between X ±17 and Z 3.601–11.7 verified six clear studs on the engine and 4.9 between the floor guides on the garage. The end doors narrow to five. Garage opening 15 × 8.8. Ramp hinge (−20, 0, 3.6), 15 wide with 8.55 run and 3.6 drop, 22.83° down to Z 0. Snowmobiles point −X in lanes Y ±4.63. Each rig with sled is about 15.7 long and 3.32 wide, leaving about 1.2 studs to either outer edge before rail trim. Hitches belong to the snowmobiles.

## Evidence and limits

Blender 5.2.3 headless imported both embedded GLBs. Round-trip exports matched mesh and triangle counts, decoded texture pixels and bounds using source/check.py. Two 1024² PNG atlases per car, vertex AO, no Draco. The Blender lights and ground are for presentation. Two draft comparisons per car led to corrections to the engine wall overlap, cab detailing, nose, snowmobile bumpers, lane guides and ramp taper. See source/passes and renders.

Static art only. The broad cab still shares a carriage silhouette. The vent faces, spare tyres and small instruments are simplified. The glow uses emissive surfaces and the windows need a native material check. No collision, animated linkage, ramp traversal, Roblox Studio or upload tests. No claim of gameplay readiness.

## Rebuild

Run from this directory. source/template.py is the copied sample. source/assemble.py combines it with source/details.py into source/build.py. Run python3 source/build.py 5 Engine and repeat for GarageCar. Import each Proxy GLB alone, bake Occlusion AO at 1792 square with 12 samples and margin 1 to source/EngineAO.png or source/GarageCarAO.png. Use mode 4 with each car name for delivery. Re-bake after geometry changes. source/manifest.py creates the pivot listing and prefixed staging copies. source/clearance.py takes a car name.


## Engine

Object | Local pivot XYZ | Triangles
---|---|---:
Body | 0, 0, 0 | 632
Floor | 0, 0, 3.6 | 996
Lining | 0, 0, 3.6 | 228
Glass_Side-1 | 0, -9.34, 9.3 | 8
Door-1 | -17.75, -2.5, 3.6 | 224
Glass_Door-1 | -17.75, -2.5, 3.6 | 2
Glass_Side1 | 0, 9.34, 9.3 | 10
Roof | 0, 0, 13.7 | 6508
Coachwork | 0, 0, 0 | 5916
Vestibules | 0, 0, 0 | 760
Marker-1-1 | -18, -4, 10 | 84
Marker-11 | -18, 4, 10 | 84
Chassis | 0, 0, 0 | 344
Bogie-1 | -11.5, 0, 1.4 | 1944
Bogie1 | 11.5, 0, 1.4 | 1944
Joinery | 0, 0, 3.6 | 1956
Lamp(-12, 0) | -12, 0, 13.9 | 176
Lamp(-4, 0) | -4, 0, 13.9 | 176
Lamp(4, 0) | 4, 0, 13.9 | 176
Lamp(12, 0) | 12, 0, 13.9 | 176
CabTrim | 17.5, 0, 3.6 | 300
Glass_Windscreen | 17.75, 0, 7 | 2
SideJamb | 0, 0, 0 | 24
SideDoor | -1, -9.3, 3.6 | 96
Glass_SideDoor | -1, -9.3, 3.6 | 2
RunningBoards | 0, 0, 0 | 2060
Pilot | 0, 0, 0 | 2504
Boiler(-10, 6) | -10, 6, 3.6 | 720
Firebox(-4, 6) | -4, 6, 3.6 | 1388
Coal(-10, -6.72) | -10, -6.72, 3.6 | 628
Tools(-4, -7) | -4, -7, 3.6 | 352
Radio(2, 7) | 2, 7, 3.6 | 352
Chart(8, 7) | 8, 7, 3.6 | 352
Receiver(2, 7) | 2, 7, 6.6 | 140
Route(8, 7) | 8, 7, 6.6 | 208
Driver(11.91, -4.79) | 11.91, -4.79, 3.6 | 224
Console(15.82, -5.74) | 15.82, -5.74, 3.6 | 1416
Toolbox(-4, -7) | -4, -7, 6.6 | 228

## GarageCar

Object | Local pivot XYZ | Triangles
---|---|---:
Body | 0, 0, 0 | 896
Floor | 0, 0, 3.6 | 996
Lining | 0, 0, 3.6 | 192
Glass_Side-1 | 0, -9.34, 9.3 | 10
Glass_Side1 | 0, 9.34, 9.3 | 10
Door1 | 17.75, -2.5, 3.6 | 224
Glass_Door1 | 17.75, -2.5, 3.6 | 2
Roof | 0, 0, 13.7 | 5764
Coachwork | 0, 0, 0 | 6264
Chassis | 0, 0, 0 | 344
Bogie-1 | -11.5, 0, 1.4 | 1944
Vestibules | 0, 0, 0 | 760
Marker1-1 | 18, -4, 10 | 84
Marker11 | 18, 4, 10 | 84
Bogie1 | 11.5, 0, 1.4 | 1944
Joinery | 0, 0, 3.6 | 2040
Lamp(-12, 0) | -12, 0, 13.9 | 176
Lamp(-4, 0) | -4, 0, 13.9 | 176
Lamp(4, 0) | 4, 0, 13.9 | 176
Lamp(12, 0) | 12, 0, 13.9 | 176
Garage_Ramp | -20, 0, 3.6 | 768
Snowmobile_-1 | -10.7, -4.63, 3.6 | 3700
Glass_Cowl-1 | -10.7, -4.63, 3.6 | 2
CargoSled_-1 | -2.82, -4.63, 3.6 | 312
Snowmobile_1 | -10.7, 4.63, 3.6 | 3700
Glass_Cowl1 | -10.7, 4.63, 3.6 | 2
CargoSled_1 | -2.82, 4.63, 3.6 | 312
WallLamp(-17.4, -8.2) | -17.4, -8.2, 9 | 84
BayGuide(-8, -2.52) | -8, -2.52, 3.6 | 108
WallLamp(-17.4, 8.2) | -17.4, 8.2, 9 | 84
BayGuide(-8, 2.52) | -8, 2.52, 3.6 | 108
Workbench(5.6, 7) | 5.6, 7, 3.6 | 352
Vice(7.86, 6.3) | 7.86, 6.3, 6.6 | 248
Pegboard(5.6, 8.53) | 5.6, 8.53, 6.6 | 644
Fuel(10.94, 7) | 10.94, 7, 3.6 | 244
Fuel(12.87, 7) | 12.87, 7, 3.6 | 244
Spares(15.53, 6.4) | 15.53, 6.4, 3.6 | 360
Skis(6, -8.1) | 6, -8.1, 3.6 | 336
Winch(13, -6.4) | 13, -6.4, 3.6 | 1212
