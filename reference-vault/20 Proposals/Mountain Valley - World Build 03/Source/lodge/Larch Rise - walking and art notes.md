# Larch Rise • eastern shore

Marten Lodge is an original upland village. The [red lodge study](https://devforum-uploads.s3.dualstack.us-east-2.amazonaws.com/uploads/original/4X/5/2/5/525bd65a5892366b20d647cbeed2b6db7ec8fadf.jpeg) shows a steep red gable, deep warm windows, smaller roofs, supply casks, amber paving and pines against distant snow. Those relationships are useful even though the portrait is **not** a surveyed map. In the owner's 2017 footage at 01:42–02:18 a lit arcade frames the creek and a grassy bank. At 03:24–03:48 a high grass shelf is itself a route. The lane, hearth, reading room, Chart House, raised lookout and compass wheel here are new. No original mesh, game code, logo, map, texture or screen capture was imported.

### Find the village

1. Go through Parasol Court's stone colonnade. Its original east curb and invisible safety wall were retired only in this branch, with two short returns around a 12.4-stud opening. Take the dry lane from (177, 2.8, 70.5) to (212, 9, 70.5). It gains 6.2 studs over 35 without a jump.
2. Cross the warm stone square into the lodge. The hearth is straight ahead. Turn right into the cross-gabled alcove with a bookcase, window, single seat and almanac. The fire is scenery.
3. Come back to the fork (220.5, 9, 70.5) and follow the shorter side toward the green roof. The Chart House has an open door, survey table and carved lake map. The sketch is a prop, not a navigation feature.
4. On the side veranda head west at Z 56. The timber incline gains 8 studs over 21. Turn around at (184, 17, 56) for the village view. This is a scenic lookout, not a travel terminal.

### Verification scope

- Studio Play: lower lake road 9 walking legs; arcade-to-lodge 7 more (82.54 horizontal studs); lodge → Chart House → lookout 7 (91.54). A single avatar reached the two buildings and overlook. The reading alcove was included in the static tests, not in these movement totals. Functional seating, simultaneous visitors, jumping and devices were not tested separately.
- Studio Edit on the new district: 1,047 ray samples across eight route segments; four shelter rays hit pitched roofs. No failed route sample; tightest headroom 7.84 studs. The district comprises 1,111 anchored parts, including 299 colliders and one seat. Its 13 faceted firs and 8 birches supplement the terrain group's trees.
- Independent saved-place check: 4,725 samples spread over seven lateral offsets across 2.7 studs at intervals no greater than 0.25 studs. Conservative oriented bounding boxes for this district only, not Terrain. No missed support or obstruction at 6.75 studs, worst walkable top deviation about 0.016 studs. This is a cross-check on Studio, not a simulation of humanoid movement.
- First captures showed an obstructive duplicate lodge marker, braces cutting across loft windows and beam tips grazing the Chart House roof. The applied polish moves the trail sign downhill, opens the sightline to the lighted panes, trims ties, seats exposed foundations and reduces close-up fir texture noise. Of 39 checked bases two needed deeper footings (worst measured gap 0.633 studs); five bloom components moved down 1.04 studs. The Studio geometry audit and saved XML audit were repeated after these changes with matching pass counts. The walking totals describe the earlier playtest before the minor visual changes. No economy or weather script is included in the district.

### Source notes

The saved place is ready to open. Do not run installation scripts on it. For source review, larch.luau adds the district to a clean Build 03 branch after the terrain shelf; larch_polish.luau is the subsequent one-time edit. larch_audit.luau is the read-only Studio Edit check. verify_saved.py inspects the saved XML with Python and NumPy; it never starts Studio. It accepts an optional local place path and writes its results to standard output.
