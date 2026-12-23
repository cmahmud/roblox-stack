# Whiteout Express • Garage v5

Local model review • 22 December 2026. Import exports/GarageCar.glb alone. Both ramps are down. All coordinates are Blender XYZ in studs with deck 5.50 and snow −2.00. Studio uses (x,z,−y). The four moving meshes have individual world-space origins at their hinge pins and no parent or animation. Roof, NearWall, FarWall, RearEnd and FrontEnd remain separate. The projecting side sill travels with FarWall for cutaways. Hide the lamps separately. The rear extension closes the space over the v4 apron. The car body and coupler location are unchanged. Allow additional room outside the shell for folded doors.

## Parking markers

Use these vehicle origins, with no extra marker geometry. The actual v3-crawler-hauler SnowCrawler and v3-garage-vehicles Red and Mustard GLBs were used. Both snowmobiles face +Y after a −90° yaw about Z. The crawler faces −X with zero yaw.

|Vehicle|Blender XYZ|Studio XYZ|
|---|---|---|
|Crawler|−7.20, −3.20, 5.504|−7.20, 5.504, 3.20|
|Red|8.15, 2.25, 5.50|8.15, 5.50, −2.25|
|Mustard|11.90, 2.25, 5.50|11.90, 5.50, −2.25|

I moved the crawler aft 1.67 studs from the approximate brief so the cross aisle stays open. The plough reaches X −17.672 within the rear throat. Its tail ends at 2.870. The first sled begins at 6.985, leaving 4.115 across the bays. The second ends at 13.065, leaving 4.105 to front trim. Both tails are at Y −3.34, leaving 5.19 to the nearest lining. Behind the crawler the clear service lane is at least 4.92 from Y 0.17 to the vice at 5.09. Use that side to walk past the crawler. The platform-side strip beside it is only 1.96. Floor markings are 0.024 high. The 5.3 player clears both doors.

## Hinge setup

Each ramp consists of two nominal 9.00 long leaves with 8.95 of steel plate each, 0.28 thick. The middle pin sits 0.34 below the running plane. The dimensions below use the straight ramp's nominal walking surface. Run = √(18² − 7.5²) = 16.363. Pitch = −asin(7.5/18) = −24.6243°. The nominal toe is at Z −2. The last plate ends 0.025 short and its underside beds into the snow.

|Object|Width|Positive axis|Deployed pivot|Closed pivot|
|---|---:|---|---|---|
|SideRamp_Root|9|X|(9.25, 11, 5.5)|same|
|SideRamp_Toe|9|X|(9.25, 19.03987, 1.44092)|(9.25, 11.34, 14.50)|
|RearRamp_Root|15|Y|(−20, 0, 5.5)|same|
|RearRamp_Toe|15|Y|(−28.03987, 0, 1.44092)|(−20.34, 0, 14.50)|

For either ramp carry the toe with the root through +114.6243° from export, then rotate the toe −180° relative to the root about the moved pin. Final absolute pitches are +90° and −90°. These specify endpoints only. Do not swing the full straight assembly from ground level without checking overhead clearance and rail sweep. The middle hinge uses alternating knuckles. The root closes the aperture and the slotted toe folds against its outside. Closed plate separation = 2 × 0.34 − 2 × 0.28 = 0.12. Plates occupy Z 5.525–14.475 and the knuckle reaches 14.55. The raised roots stand outside the headers at Y 11 and X −20. The side header ends at 10.835 and rear header at −19.965. Raised shell bounding boxes tested against every other object at 0.0002 tolerance found no positive-volume ramp intersections. See renders/Raised.png and source/Raised.glb. Stowed extremities reach Y 11.882 and X −20.882.

## Exit checks and limits

The side passage X 4.65–13.85 is 9.20 × 8.70. The 2.331 × 4.326 sleds span X 6.985–9.315 and 10.735–13.065. Both drive straight between raised edge strips with 0.37 or more lateral margin. The crawler is 20.542 × 6.740 × 7.953 and fits the 15 × 8.80 rear passage with 0.846 overhead at parking height. To descend, align it to Y 0 first, a 3.20 lateral move from parking. There is space across the deck for this translation. A working steering manoeuvre or transfer mechanism is unresolved. Straight reversing from the parked line would hit the rails. The two 1.18 channels clear 0.90 rail heads at ±4.10 by 0.14 per side. The 7.02 centre lane also leaves 0.14 each side for the centered crawler. Recess cross ties and keep the runout clear. The rendered ramp poses are illustrative static placements with tread clearance. Vehicle breakover, suspension, physics, door motion, collision hulls and Studio import remain untested. No Studio access was used.

## Local checks

Run python3 source/build.py, python3 source/stage.py and python3 source/check.py from this folder. The copied v4 export is source/V4.glb. It supplies the original geometry and atlases. No new AO bake. Blender 5.2.3 headless typed MCP re-import and export to source/Round.glb followed by python3 source/verify.py matched all 34 mesh names, bounds and counts. 31,122 of 33,000 triangles, largest Roof 5,764. Lowered bounds (−36.340, −10.649, −2.244) through (20.200, 27.340, 18.475). All face normals aligned. Flat UV seams produce open-edge and coincident-vertex warnings in Blender. Original glazing remains a two-sided surface. The shell contact graph is connected in both poses using coordinate-welded islands and bounding boxes, a broad check that can miss gaps between angled surfaces. Added spring cores, tank brackets, reel spindle and ski supports. No external reference image for side-by-side scoring. Reviewed all five Cycles views after fixing duplicate wall infill, repositioning parking, trimming the ramp edges and adjusting the crawler's slope pose. Scene props and vehicle copies stay under source.
