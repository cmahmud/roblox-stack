# Whiteout Express • carriage standard

Use one Blender unit per stud, +X forward and +Z up. Keep the visual hierarchy of a dark running frame, bottle-teal carriage, thin gold lines and one pale continuous snowcap. Use the warm timber and cream inside. Reserve brighter accents for personal belongings.

## Shared dimensions

- Couplers end at ±20.2. The 36 × 19.2 shell encloses 35 × 18. The floor is at 3.6 and the walls end at 13.7 with a closing strip above. Inner and outer skins are each 0.3. Leave y ±3 open between vestibules. End openings measure 5 × 8.1.
- Side lights are 3.2 × 4.2 from z 7.2 to 11.4. Their centres are −14, −8.5, 1.3, 6.5 and 14 along X. Outer jambs are 0.25 wide and 0.36 deep. Headers are 0.24 high and 0.45 deep. Use 0.34 × 0.30 posts, 0.12–0.14 waist lines and 0.28 brass base trim. Keep the double-sided panes separately named Glass_* and align door panes with hinge pivots.
- Roof span 36.9 × 20, base profile 14.9 − 0.012y², metal thickness 1.04. Snow crown about 16.52. Keep the freeform lip and vary its drift peaks. Ribs are 0.28 wide. Group snow, ribs and flashing with the removable roof.
- Bogies pivot at x ±11.5, z 1.4. Wheelsets are ±2.4 from the pivot. Nominal gauge 8.2, tread radius 1.4, flange radius 1.65. Preserve the dark skirt, inset wheels and brass axle ends.

## Atlas key and colour

Each 1024² atlas has sixteen 256² tiles, numbered across from the top left. Keep the 1.5% UV inset. Exterior rows are 0 teal #28626A, 1 deep teal #163C45, 2 honey, 3 cream / 4 brass #DFA653, 5 steel, 6 iron, 7 snow / 8 cedar, 9 walnut, 10 red, 11 ivory / 12 slate, 13 plaid, 14 badge, 15 vents. Interior substitutes 1 green #386551, 5 mustard #BC8939, 12 blue #446991 and 14 floor #A96E48. Red is #A44B40. Pine uses 0 and 1 evergreen #234A37 and #18392C, 7 snow and 9 bark. Special indices 16 and 17 select glass and lamp materials.

## Build in a separate working copy

Run from the sample directory with Python, NumPy, Pillow and Georgia Bold installed. Create source, exports and textures directories. In source/build.py, retain the shell and running gear sections, replace the furniture loop with item(name,x,y,z) calls and keep the final closure strips. obj(name,pivot,atlas) starts or resumes a mesh. box(x,y,z,length,width,height,tile,chamfer) takes centre coordinates. tube(start,end,radius,tile,sides,endRadius) joins two points. cushion and snow smooth their own vertices.

Run python3 source/build.py 5. Import source/aoProxy.glb alone and bake AO at 1792², 12 samples and one-pixel margin to source/AO.png. Run python3 source/build.py 4 for the final outputs. Re-bake whenever geometry order changes. Modes 1–3 write intermediate GLBs. Change the output names for a new car. Re-import each delivery, export the Round copies in source with vertex colours enabled, then run source/check.py and source/clearance.py against the corresponding names.
