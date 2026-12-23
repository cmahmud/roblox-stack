# Whiteout Express • raised train v4

Local visual delivery, 22 December 2026. Import the five files under exports individually. Coordinates below are local Blender XYZ in studs, +X forward, −Y platform, Z up. Studio coordinates are (x,z,−y). Use the listed X centres with rail tops at zero. Source folders contain unchanged copies of the v3 inputs. Run python3 source/build.py here to rebuild from the five copied GLBs and the copied storage primitive library. The original two embedded 1024² atlases and vertex shading are retained per car. New hardware uses those same atlas tiles. The original AO has not been rebaked.

## Boarding and camera

All five finished floors are 5.50. One isolated 1.77-deep brass-edged tread per entrance gives 4.20 up from snow at −2, then 3.30 to the deck. The engine, storage and infirmary use their original side doors. The sleeper and garage had only end doors, so their platform-side steps lead to existing end vestibules. These are narrow landings. No new hole was cut through a room or garage. The old continuous vestibule stairs and engine running steps were removed. The end bridges meet at world X 262.10, 221.70, 170.30 and 129.90. Coupler tips coincide there too.

Hide Roof and NearWall or FarWall. Each wall includes its lining, window trim and static glass. FrontEnd and RearEnd are independent. Hide moving doors with their respective wall when cutting away, including SlideDoor or SideDoor and Glass_SideDoor, and Door±1 with Glass_Door±1 on ends. GrabStep objects contain handrails. Lamps, stove pipes, furniture and markers remain independent when originally separate. The sleeper render hides pendants and closed curtain variants to show the open room configuration. The 5.30-stud figure, ground and track are render props only.

## Running gear and ramp

Tread centres straddle ±4.10 on the v3 track section. New carriage wheels have radius 2.00 and flanges 2.22. Leading wheels are 1.95, drivers 3.76 with a narrow 3.79 flange to fit the 7.65 axle pitch. Flange outer faces at |Y| 3.59 clear the 0.90-wide rail heads by 0.06. Bogies include brake shoes, links, spring stacks and bolsters. Side reservoirs, retaining straps and piping sit under the deeper sills. The plow stays low. Rods are static.

Garage_Ramp pivots around local Y at (−20, 0, 5.50), world (89.70, 0, 5.50). The lowered 15-wide ramp runs 18 towards −X to (−38, 0, −2), a 7.50 drop at 22.62°. Width 1.18 channels clear each rail head below the bridge. The lower 5.88 studs have a 7.02-wide central lane between channels. Use an unloading bay with recessed or omitted cross ties underneath and a clear runout. The render omits two ties. Continuous raised ties obstruct vehicles and uninterrupted rails constrain wider vehicles at the toe. The full-length ramp cannot stow inside the 8.8-high opening as one panel. A future compact fold needs a secondary hinge or telescoping section. No animation or collision proxies are included.

## Verification and limits

Blender 5.2.3 headless, typed MCP import and export on each car. source/verify.py compares mesh names, bounds and triangle counts to the Round GLBs, checks deck, wall sides, joins, wheel contact, ramp channels, positive normal alignment and triangle limits. Flat-shaded faces use separate UV vertices. Glass is an intentional two-sided surface. No new solid below 0.02 thickness was specified. The garage floor stripes were thickened to 0.024. The highest point is 25.21 above rail, leaving 4.79 under a 30-stud ceiling. Six reviewed Cycles views are under renders. These are static geometry checks only. Studio import, character jumps, NPC pathing, moving doors, vehicle breakover, driving and collision behavior remain untested. A lowered ramp is itself a walkable entrance.

## Engine at X 282.3 | 58 meshes | 47,090 triangles vs 43,966 (+7.11%) | 57.862 × 22.194 × 25.440 | top 25.210

Step centres at tread height (-7.0, -10.63, 2.2).

| Object | XYZ size | Triangles |
|---|---|---:|
| Deck | 22.000 × 19.200 × 0.680 | 12 |
| NearWall | 22.000 × 1.545 × 10.360 | 2,424 |
| FarWall | 22.000 × 1.545 × 10.360 | 2,774 |
| RearEnd | 1.105 × 19.200 × 11.400 | 536 |
| FrontEnd | 1.165 × 19.200 × 11.370 | 624 |
| Floor | 20.993 × 17.982 × 0.120 | 648 |
| Door-1 | 1.000 × 4.970 × 8.070 | 224 |
| Glass_Door-1 | 0.000 × 3.300 × 3.310 | 2 |
| Roof | 23.140 × 21.283 × 3.742 | 3,844 |
| Vestibules | 1.655 × 16.940 × 3.415 | 404 |
| Marker-1-1 | 1.080 × 1.080 × 1.520 | 84 |
| Marker-11 | 1.080 × 1.080 × 1.520 | 84 |
| Chassis | 24.500 × 18.560 × 1.295 | 184 |
| Lamp(-13, 0) | 1.900 × 1.900 × 1.900 | 176 |
| Lamp(-6, 0) | 1.900 × 1.900 × 1.900 | 176 |
| Lamp(1, 0) | 1.900 × 1.900 × 1.900 | 176 |
| SideDoor | 4.950 × 1.010 × 8.060 | 96 |
| Glass_SideDoor | 3.200 × 0.000 × 3.800 | 2 |
| Frame | 40.850 × 14.700 × 7.604 | 1,400 |
| Barrel | 24.700 × 10.816 × 9.900 | 5,232 |
| Smokebox | 4.570 × 13.926 × 11.475 | 2,628 |
| Beacon | 3.510 × 3.760 × 3.950 | 744 |
| Stack | 6.240 × 6.240 × 8.310 | 736 |
| SteamDome8 | 4.040 × 4.040 × 3.540 | 300 |
| SteamDome14 | 4.040 × 4.040 × 3.540 | 300 |
| Bell | 2.320 × 3.020 × 3.850 | 320 |
| Horn | 3.660 × 3.040 × 2.600 | 384 |
| Drift | 18.510 × 7.994 × 3.081 | 1,404 |
| Axles | 16.440 × 9.200 × 1.140 | 132 |
| Drive_-1_8.1 | 7.520 × 1.820 × 7.520 | 800 |
| Drive_-1_15.75 | 7.520 × 1.820 × 7.520 | 800 |
| Drive_-1_23.4 | 7.520 × 1.820 × 7.520 | 800 |
| SideRod-1 | 16.640 × 1.080 × 1.340 | 404 |
| ConnectingRod-1 | 11.651 × 0.680 × 3.313 | 116 |
| Piston-1 | 2.120 × 0.880 × 1.040 | 104 |
| Cylinder-1 | 3.980 × 2.880 × 4.480 | 328 |
| Drive_1_8.1 | 7.520 × 1.820 × 7.520 | 800 |
| Drive_1_15.75 | 7.520 × 1.820 × 7.520 | 800 |
| Drive_1_23.4 | 7.520 × 1.820 × 7.520 | 800 |
| SideRod1 | 16.640 × 1.080 × 1.340 | 404 |
| ConnectingRod1 | 11.651 × 0.680 × 3.313 | 116 |
| Piston1 | 2.120 × 0.880 × 1.040 | 104 |
| Cylinder1 | 3.980 × 2.880 × 4.480 | 328 |
| LeadingTruck | 3.900 × 10.540 × 3.900 | 428 |
| Plow | 6.111 × 20.000 × 4.458 | 1,088 |
| Coal | 6.820 × 3.910 × 3.215 | 628 |
| Radio | 5.000 × 3.000 × 3.000 | 352 |
| Chart | 5.300 × 3.000 × 3.000 | 352 |
| Receiver | 3.420 × 1.960 × 3.686 | 140 |
| Route | 4.380 × 2.600 × 0.420 | 208 |
| Driver | 2.970 × 2.860 × 5.045 | 224 |
| Console | 2.970 × 4.060 × 4.490 | 1,416 |
| Tools | 4.660 × 3.000 × 3.000 | 352 |
| Toolbox | 3.400 × 1.785 × 1.660 | 228 |
| Backhead | 2.637 × 8.540 × 9.670 | 3,576 |
| Bogie-1 | 9.240 × 13.860 × 4.960 | 2,528 |
| SillAndAir | 54.887 × 18.245 × 8.985 | 2,480 |
| GrabStep_-7 | 5.980 × 2.553 × 7.968 | 336 |

## StorageCar at X 241.9 | 47 meshes | 31,498 triangles vs 29,754 (+5.86%) | 40.400 × 22.197 × 18.695 | top 18.475

Step centres at tread height (0.0, -10.63, 2.2).

| Object | XYZ size | Triangles |
|---|---|---:|
| Deck | 36.000 × 19.200 × 0.680 | 12 |
| NearWall | 36.000 × 2.345 × 10.480 | 4,430 |
| FarWall | 36.000 × 1.675 × 10.360 | 3,192 |
| RearEnd | 1.105 × 19.200 × 11.400 | 536 |
| FrontEnd | 1.105 × 19.200 × 11.400 | 536 |
| Floor | 34.993 × 17.982 × 0.120 | 996 |
| Door-1 | 1.000 × 4.970 × 8.070 | 224 |
| Glass_Door-1 | 0.000 × 3.300 × 3.310 | 2 |
| Door1 | 1.000 × 4.970 × 8.070 | 224 |
| Glass_Door1 | 0.000 × 3.300 × 3.310 | 2 |
| Roof | 37.140 × 21.276 × 3.742 | 5,764 |
| Vestibules | 39.290 × 16.940 × 3.415 | 808 |
| Marker-1-1 | 1.080 × 1.080 × 1.520 | 84 |
| Marker-11 | 1.080 × 1.080 × 1.520 | 84 |
| Chassis | 40.400 × 18.560 × 3.195 | 488 |
| Marker1-1 | 1.080 × 1.080 × 1.520 | 84 |
| Marker11 | 1.080 × 1.080 × 1.520 | 84 |
| SlideDoor | 5.500 × 0.782 × 8.080 | 352 |
| Pantry(2, 6.63) | 7.600 × 3.290 × 7.180 | 400 |
| Supplies(11.43, 6.63) | 17.281 × 3.290 × 7.180 | 1,480 |
| Flour(-0.44, 6) | 1.694 × 1.668 × 1.850 | 120 |
| Flour(1.36, 6) | 1.694 × 1.668 × 1.850 | 120 |
| Flour(3.16, 6) | 1.694 × 1.668 × 1.850 | 120 |
| Crate(8.45, 6.36) | 1.850 × 2.070 × 1.850 | 188 |
| Crate(11, 6.36) | 1.850 × 2.070 × 1.850 | 188 |
| Crate(13.55, 6.36) | 1.850 × 2.070 × 1.850 | 188 |
| Quilts(9, 6.4) | 3.000 × 2.340 × 1.520 | 384 |
| Quilts(12.67, 6.4) | 3.000 × 2.340 × 1.520 | 384 |
| Crate(5.9, -6.39) | 3.640 × 3.860 × 3.640 | 188 |
| Crate(10.1, -6.39) | 3.640 × 3.860 × 3.640 | 188 |
| Crate(6.1, -6.38) | 2.640 × 2.860 × 2.640 | 188 |
| Locker(-9.3, -6.76) | 2.460 × 3.935 × 7.060 | 168 |
| Locker(-6.78, -6.76) | 2.460 × 3.935 × 7.060 | 168 |
| Locker(-4.26, -6.76) | 2.460 × 3.935 × 7.060 | 168 |
| Coal(-14, -6.54) | 5.500 × 4.130 × 3.254 | 452 |
| Reservoir(-11, 6.07) | 10.940 × 4.629 × 5.050 | 784 |
| Drum(-3.93, 6.12) | 2.960 × 2.960 × 4.190 | 328 |
| Drum(14.65, -6.39) | 2.960 × 2.960 × 4.190 | 328 |
| Valve(-11, 6.07) | 1.176 × 2.957 × 2.748 | 184 |
| Pendant(-13, 0) | 2.000 × 2.000 × 2.110 | 220 |
| Pendant(-5, 0) | 2.000 × 2.000 × 2.110 | 220 |
| Pendant(3, 0) | 2.000 × 2.000 × 2.110 | 220 |
| Pendant(12, 0) | 2.000 × 2.000 × 2.110 | 220 |
| Bogie-1 | 9.240 × 13.860 × 4.960 | 2,528 |
| Bogie1 | 9.240 × 13.860 × 4.960 | 2,528 |
| SillAndAir | 40.400 × 18.245 × 3.531 | 608 |
| GrabStep_0 | 6.020 × 2.553 × 7.968 | 336 |

## BunkCar at X 196.0 | 51 meshes | 44,074 triangles vs 42,106 (+4.67%) | 51.400 × 21.278 × 20.920 | top 20.700

Step centres at tread height (-24.53, -9.61, 2.2), (24.53, -9.61, 2.2).

| Object | XYZ size | Triangles |
|---|---|---:|
| Deck | 47.000 × 19.200 × 0.680 | 12 |
| NearWall | 47.000 × 1.550 × 10.360 | 7,462 |
| FarWall | 47.000 × 1.900 × 10.360 | 5,488 |
| RearEnd | 1.105 × 19.200 × 11.400 | 536 |
| FrontEnd | 1.105 × 19.200 × 11.400 | 536 |
| Floor | 45.993 × 17.982 × 0.120 | 1,296 |
| Door-1 | 1.000 × 4.970 × 8.070 | 224 |
| Glass_Door-1 | 0.000 × 3.300 × 3.310 | 2 |
| Door1 | 1.000 × 4.970 × 8.070 | 224 |
| Glass_Door1 | 0.000 × 3.300 × 3.310 | 2 |
| Roof | 48.140 × 21.278 × 5.648 | 6,480 |
| Vestibules | 50.290 × 16.940 × 3.415 | 808 |
| Marker-1-1 | 1.080 × 1.080 × 1.520 | 84 |
| Marker-11 | 1.080 × 1.080 × 1.520 | 84 |
| Chassis | 51.400 × 18.560 × 3.195 | 488 |
| Marker1-1 | 1.080 × 1.080 × 1.520 | 84 |
| Marker11 | 1.080 × 1.080 × 1.520 | 84 |
| Dividers | 21.120 × 13.375 × 11.157 | 1,644 |
| Bed_1 | 6.560 × 3.740 × 3.050 | 884 |
| Locker_1 | 2.810 × 2.950 × 6.940 | 228 |
| Sconce_1 | 1.040 × 1.370 × 1.980 | 156 |
| Arch_1 | 12.530 × 6.780 × 2.835 | 696 |
| Curtain_1_Open | 12.440 × 6.980 × 7.884 | 296 |
| Curtain_1_Closed | 12.380 × 6.610 × 7.880 | 1,120 |
| Pendant_1 | 1.731 × 1.820 × 2.100 | 180 |
| Bed_2 | 6.560 × 3.740 × 3.050 | 884 |
| Locker_2 | 2.810 × 2.950 × 6.940 | 228 |
| Sconce_2 | 1.040 × 1.370 × 1.980 | 156 |
| Arch_2 | 10.354 × 0.360 × 2.835 | 232 |
| Curtain_2_Open | 10.320 × 0.560 × 7.884 | 296 |
| Curtain_2_Closed | 10.260 × 0.190 × 7.880 | 620 |
| Pendant_2 | 1.731 × 1.820 × 2.100 | 180 |
| Bed_3 | 6.560 × 3.740 × 3.050 | 884 |
| Locker_3 | 2.810 × 2.950 × 6.940 | 228 |
| Sconce_3 | 1.040 × 1.370 × 1.980 | 156 |
| Arch_3 | 10.354 × 0.360 × 2.835 | 232 |
| Curtain_3_Open | 10.320 × 0.560 × 7.884 | 296 |
| Curtain_3_Closed | 10.260 × 0.190 × 7.880 | 620 |
| Pendant_3 | 1.731 × 1.820 × 2.100 | 180 |
| Bed_4 | 6.560 × 3.740 × 3.050 | 884 |
| Locker_4 | 2.810 × 2.950 × 6.940 | 228 |
| Sconce_4 | 1.040 × 1.370 × 1.980 | 156 |
| Arch_4 | 12.530 × 6.780 × 2.835 | 696 |
| Curtain_4_Open | 12.440 × 6.980 × 7.884 | 296 |
| Curtain_4_Closed | 12.380 × 6.610 × 7.880 | 1,120 |
| Pendant_4 | 1.731 × 1.820 × 2.100 | 180 |
| Bogie-1 | 9.240 × 13.860 × 4.960 | 2,528 |
| Bogie1 | 9.240 × 13.860 × 4.960 | 2,528 |
| SillAndAir | 51.400 × 18.245 × 3.531 | 608 |
| GrabStep_-24.53 | 2.180 × 2.920 × 6.320 | 280 |
| GrabStep_24.53 | 2.180 × 2.920 × 6.320 | 280 |

## MedbayCar at X 150.1 | 38 meshes | 37,036 triangles vs 35,292 (+4.94%) | 40.400 × 22.197 × 20.920 | top 20.700

Step centres at tread height (0.0, -10.63, 2.2).

| Object | XYZ size | Triangles |
|---|---|---:|
| Deck | 36.000 × 19.200 × 0.680 | 12 |
| NearWall | 36.000 × 2.345 × 10.480 | 4,430 |
| FarWall | 36.000 × 1.900 × 10.360 | 4,378 |
| RearEnd | 1.105 × 19.200 × 11.400 | 536 |
| FrontEnd | 1.105 × 19.200 × 11.400 | 536 |
| Floor | 34.993 × 17.982 × 0.120 | 996 |
| Door-1 | 1.000 × 4.970 × 8.070 | 224 |
| Glass_Door-1 | 0.000 × 3.300 × 3.310 | 2 |
| Door1 | 1.000 × 4.970 × 8.070 | 224 |
| Glass_Door1 | 0.000 × 3.300 × 3.310 | 2 |
| Roof | 37.140 × 21.276 × 5.967 | 5,984 |
| Vestibules | 39.290 × 16.940 × 3.415 | 808 |
| Marker-1-1 | 1.080 × 1.080 × 1.520 | 84 |
| Marker-11 | 1.080 × 1.080 × 1.520 | 84 |
| Chassis | 40.400 × 18.560 × 3.195 | 488 |
| Marker1-1 | 1.080 × 1.080 × 1.520 | 84 |
| Marker11 | 1.080 × 1.080 × 1.520 | 84 |
| SlideDoor | 5.500 × 0.782 × 8.080 | 352 |
| Cot(-13, 6.19) | 6.520 × 3.840 × 3.330 | 988 |
| Privacy(-9.5, 6.19) | 0.736 × 5.530 × 9.330 | 728 |
| Cot(-4.85, 6.19) | 6.520 × 3.840 × 3.330 | 988 |
| Privacy(-1.3499999999999996, 6.19) | 0.736 × 5.530 × 9.330 | 728 |
| Cot(3.3, 6.19) | 6.520 × 3.840 × 3.330 | 988 |
| Privacy(6.8, 6.19) | 0.736 × 5.530 × 9.330 | 728 |
| Cot(-13, -6.19) | 6.520 × 3.840 × 3.330 | 988 |
| Privacy(-9.5, -6.19) | 0.736 × 5.530 × 9.330 | 728 |
| Apothecary(12.57, 6.63) | 7.660 × 3.290 × 7.180 | 2,128 |
| Washstand(6.52, -6.6) | 6.100 × 3.835 × 4.630 | 652 |
| PackRail(13.64, -8.85) | 9.100 × 3.885 × 5.720 | 524 |
| Pendant(-13, 0) | 2.000 × 2.000 × 2.110 | 220 |
| Pendant(-5, 0) | 2.000 × 2.000 × 2.110 | 220 |
| Pendant(3, 0) | 2.000 × 2.000 × 2.110 | 220 |
| Pendant(12, 0) | 2.000 × 2.000 × 2.110 | 220 |
| Fireside(-6, -6.94) | 2.530 × 3.430 × 10.860 | 680 |
| Bogie-1 | 9.240 × 13.860 × 4.960 | 2,528 |
| Bogie1 | 9.240 × 13.860 × 4.960 | 2,528 |
| SillAndAir | 40.400 × 18.245 × 3.531 | 608 |
| GrabStep_0 | 6.020 × 2.553 × 7.968 | 336 |

## GarageCar at X 109.7 | 32 meshes | 28,734 triangles vs 26,766 (+7.35%) | 58.200 × 21.276 × 20.795 | top 18.475

Step centres at tread height (19.03, -9.61, 2.2).

| Object | XYZ size | Triangles |
|---|---|---:|
| Deck | 38.180 × 19.200 × 0.920 | 164 |
| RearEnd | 0.820 × 19.200 × 11.370 | 416 |
| NearWall | 36.000 × 1.545 × 10.360 | 4,234 |
| FarWall | 36.000 × 1.545 × 10.360 | 4,234 |
| FrontEnd | 1.105 × 19.200 × 11.400 | 536 |
| Floor | 34.993 × 17.982 × 0.120 | 996 |
| Door1 | 1.000 × 4.970 × 8.070 | 224 |
| Glass_Door1 | 0.000 × 3.300 × 3.310 | 2 |
| Roof | 37.140 × 21.276 × 3.742 | 5,764 |
| Chassis | 38.500 × 18.560 × 3.195 | 344 |
| Vestibules | 1.655 × 16.940 × 3.415 | 404 |
| Marker1-1 | 1.080 × 1.080 × 1.520 | 84 |
| Marker11 | 1.080 × 1.080 × 1.520 | 84 |
| Lamp(-12, 0) | 1.900 × 1.900 × 1.900 | 176 |
| Lamp(-4, 0) | 1.900 × 1.900 × 1.900 | 176 |
| Lamp(4, 0) | 1.900 × 1.900 × 1.900 | 176 |
| Lamp(12, 0) | 1.900 × 1.900 × 1.900 | 176 |
| WallLamp(-17.4, -8.2) | 0.920 × 0.920 × 1.300 | 84 |
| WallLamp(-17.4, 8.2) | 0.920 × 0.920 × 1.300 | 84 |
| Workbench(5.6, 7) | 7.660 × 3.000 × 3.000 | 352 |
| Vice(7.86, 6.3) | 1.360 × 1.975 × 1.135 | 248 |
| Pegboard(5.6, 8.53) | 6.750 × 0.580 × 4.020 | 644 |
| Fuel(10.94, 7) | 1.780 × 2.203 × 3.230 | 244 |
| Fuel(12.87, 7) | 1.780 × 2.203 × 3.230 | 244 |
| Skis(6, -8.1) | 4.810 × 1.238 × 7.223 | 336 |
| Winch(13, -6.4) | 5.300 × 3.360 × 3.320 | 1,212 |
| Aisle | 23.050 × 3.820 × 0.024 | 288 |
| Bogie-1 | 9.240 × 13.860 × 4.960 | 2,528 |
| Bogie1 | 9.240 × 13.860 × 4.960 | 2,528 |
| SillAndAir | 37.700 × 18.245 × 3.531 | 560 |
| Garage_Ramp | 18.000 × 15.000 × 8.090 | 912 |
| GrabStep_19.03 | 2.180 × 2.920 × 6.320 | 280 |
