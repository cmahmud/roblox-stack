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
