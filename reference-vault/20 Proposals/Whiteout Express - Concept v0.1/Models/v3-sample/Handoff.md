# Bunk car v3 sample: handoff (nothing modelled yet)

## Status
Blocked before modelling. The stack guard (`~/.config/t3-pstack/hooks/opus_delegate_guard.py`) rejected every code file write with "Opus is planner/orchestrator only". The worker had been told it was Sonnet 5.6, so check which model the guard saw. No `.blend`, GLB, texture or render exists.

## Also limiting
The headless Blender instance reported `exec_policy: off` (rust-blender-mcp 0.6.0, Blender 5.2.3), so no Python runs inside Blender. It was left unchanged.

## Suggested route (needs a worker allowed to write code)
Generate geometry, UVs and painted textures with Python outside Blender (numpy 2.5.4 and Pillow 13.0.0 are installed), write GLB with node pivots and custom normals, then use the typed tools for import, AO bake, save, export with `verify_reimport`, and renders.
For the AO bake, merge each atlas's geometry into one mesh and offset duplicate or other-atlas UVs outside 0-1.

## Measured from the existing BunkCar.glb (studs, Z up)
- Wheels: axle height z 1.4, flange bottom -0.25, flange radius 1.65, wheel centres inside y ±4.5.
- Bogie centres x ±11.5, wheelsets at ±2.4 from each centre.
- Couplers reach x ±20.2 (total 40.4); centre height z 2.55.
- Floor top 3.6. Old wheel meshes carry a double parent offset, so check world bounds, not locations.

## Roblox limits (create.roblox.com, read 2026-12-22)
- Less than or equal to 20,000 triangles per mesh.
- Textures up to 4096; guidance is 1024 for a 20 x 20 stud object. A 40-stud car could justify 2048 per atlas (about 25 to 28 px per stud, estimated).

## Layout decisions (world coordinates)
- Interior x ±17.5, y ±9. Walls: interior skin y 9.0 to 9.3, exterior 9.3 to 9.6, trim to about 10.
- Ceiling arch 13.7 at the walls to 14.9 at the centre. Roof crown about 16.1, snow about 16.7.
- Windows both sides at x -14, -8.5, 1.3, 6.5, 14; 3.2 wide, z 7.2 to 11.4. They clear the lockers.
- Aisle y ±3. Bunks: x -17.5 to -3.5 and -3.5 to 10.5. Stove and table end x 10.5 to 17.5.
- Beds 6.3 x 3.4; lockers at x -5.1 and -1.9; partitions at x -3.5 and 10.5.
- Stove at about x 11.9, y 7.2, pipe out at x 11.4; counter x 13.3 to 17.4; table x 13.6, y -5.6.
- Atlases: exterior, interior, pine (1024); separate glass and warm-glow materials.
- Pine: 8-sided trunk, 10 drooping tiers of thick closed branch blades with snow clumps, under 2,500 triangles.
