# Whiteout Express blockout models

First-pass blockout, not final art. 1 Blender unit = 1 stud, Z up, train faces +X.

| Asset | Length x width x height (studs) | Triangles | Materials |
|---|---|---|---|
| Engine | 44.5 x 19.2 x 18.2 (includes plow and roof props) | 11,624 | 10 |
| LivingCar | 40.4 x 16.9 x 17.8 (includes chimney) | 9,272 | 14 |
| MedbayCar | 40.4 x 16.9 x 16.8 | 8,888 | 11 |
| GarageCar (with parked snowmobile) | 40.4 x 25.6 x 19.5 (ramp down) | 10,528 | 11 |
| Snowmobile (with cargo sled) | 15.7 x 3.8 x 4.3 | 2,364 | 9 |
| Backpack | 2.1 x 1.4 x 2.1 | 920 | 7 |

- Car body: 36 long, 40.4 over couplers. Floor top 3.6, wall top 13.7 (10.1 clear), interior 15 wide.
- Doors: 5.1 x 8.0. Scale character: 5 tall.
- Largest single mesh: 1,452 triangles.

## Known limits
- Roof surfaces peak at about 14.4 to 15.6, and roof props reach about 18, above the 14 target.
- Windows are solid glowing panels, not see-through.
- Most meshes use several materials, so Roblox will split them into separate MeshParts. Merge to one palette texture before real use.
- Mesh check: 0 errors, 114 warnings (zero-length edges, zero-area faces, coincident vertices). The plow is an open shell and may need double-sided rendering.
- Not tested in Roblox Studio: import scale, collisions, camera fit and walking through doors.
- The ramp ends about 0.3 studs below the snow surface.
