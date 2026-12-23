# Whiteout Express blockout models (v2, to the approved floor plans)

Blockout, not final art. 1 Blender unit = 1 stud, Z up, train faces +X. v1 is kept in `v1/`.
Coupled order, front to rear: Engine, StorageCar, BunkCar, MedbayCar, GarageCar. Plan: `../Sketches/train-floor-plans.png`.

| Asset | Length x width x height (studs) | Triangles | Materials |
|---|---|---|---|
| Engine | 44.5 x 19.2 x 18.4 (plow, chimney) | 8,240 | 13 |
| StorageCar | 40.4 x 16.9 x 16.1 | 8,784 | 15 |
| BunkCar | 40.4 x 16.9 x 17.5 (stove chimney) | 7,710 | 18 |
| MedbayCar | 40.4 x 16.9 x 16.1 | 6,728 | 12 |
| GarageCar (two snowmobiles, ramp down) | 48.8 x 16.9 x 16.1 | 9,860 | 13 |
| Snowmobile (with cargo sled) | 15.7 x 3.2 x 4.3 | 2,132 | 9 |
| Backpack | 2.1 x 1.4 x 2.1 | 800 | 7 |

- Interior 35 x 15, floor top 3.6, 10.1 clear headroom. Roof top 15.35, snow about 15.8.
- Side doors (Engine, StorageCar, MedbayCar) and end doors: 5 x 8.1. Scale character: 5 tall, 3.7 wide.
- Plan to model: local X = x - 17.5 (plus half length), local Y = 7.5 - y (minus half width).
- Furniture is one object per item, origin at its base.

## Garage rear and ramp
- Opening 12 wide, 3.6 to 12.4 high. No rear door and no side door.
- `Garage_Ramp` is separate, pivot on the floor hinge, 2 studs behind the end wall (the floor extends out to it).
- About 9.3 studs along the slope, 8.5 horizontal, 22.8 degrees. The tip rests at rail-top height, 0.04 above the snow.
- Snowmobile lanes are centred on plan y 3.2 and 11.8. Side clearance is 0.125 in the opening and 0.075 on the ramp.

## Deviations
- No furniture item is more than 0.3 studs off the plan.
- Snowmobile skis were moved inward and narrowed to fit the lanes (also in `Snowmobile.glb`).

## Checks
- Walkway (plan y 5-10) clear, except the driver seat, controls and snowmobiles.
- Mesh check: 0 errors. Vehicle exports were re-imported and matched object, triangle and material counts.

## Known limits
- Not tested in Roblox Studio: import scale, collisions, camera, doors, driving on the ramp.
- Glass is a blended-alpha material. Set Transparency on those parts in Roblox.
- Multi-material meshes will split into several MeshParts. Merge to a palette texture before real use.
- Furniture is made of overlapping simple shapes, not one welded surface.
- Roof, snow and chimneys are above the earlier 14 stud target.
