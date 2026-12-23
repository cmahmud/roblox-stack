# World 04 · the mill crossing and north falls

**Status:** original implementation staged for the local World 04 build. Not approved for publication. No upload, network dependency, imported mesh ID, or session-only geometry.

## Why this layout
The owner-supplied 2017 footage at 01:40–01:47.5 shows a wide wooden drum, stepped axle, angular stepping stones and low covered arcade together. At 08:31 the high waterfall is upstream behind the two-opening amber crossing. The new rendition uses those relationships, not a matching architectural plan or recovered map. Opposite the main run of dry routes, the axle becomes a side crossing, not a gate. The camera can pass underneath the visible curtain of water. There are no forcefields, hidden colliders or new navigation bounds.

## Source and delivery
* **Undershot.blend** / **mill.py**: original low-poly drum, ten floats, twenty oak staves, split felloes, end pegs, paired braced posts. Its local Blender keys rotate around X at 20°/second so a paddle at the bottom travels in the same direction as the water. **Mill.png** is the authored Blender render, not a Studio capture. **Mill-motion.mp4** is a 4 s Blender detail preview, not a gameplay test.
* **Bearing.sculta** / **Bearing.glb** / **Bearing.png**: original nine-piece stepped shaft and support. Sculta's WASM build checked every piece closed/manifold. The Blender preview shows the wheel only, not the full crossing.
* **bake.py** combines Blender's exported shape palette (**mill.inc**) and Sculta bearing dimensions into **install.luau**. The edit template and client script are **edit.tpl** and **animate.client.luau**. Native cylinders and blocks match dimensions, profiles and palette; source-only bevels and shading differ. The client only animates non-solid details. The stationary spindle, drum core, bosses and support are visible colliders, so clients do not disagree about the usable path. Keeping the hub stationary also avoids imparting velocities to avatars.
* Central hub (−4.5, 2.75, 39), upstream cascade (0, 38, −79) to (0, 0, −72). The client animates only cosmetic ribbons, spray, ripples and rotation. The controller uses shared server time with 30/15/9 Hz target caps and distance culling; workspace attribute CCReducedMotion=true freezes the loop without hiding the model.
* Original test place guards: local PlaceId and GameId zero, CCWorldBuild=4, no play session. Installer refuses duplicate rig or client script. Rollback by removing only Workspace.CCWorld04Mill and StarterPlayer.StarterPlayerScripts.CCWorld04Mill from that local build.

## Verification
A separate Blender 5.2.3 process reopened the saved scene, checked 110 source members, sampled frames 1/109/217/325/433 at 0°, −90°, −180°, −270° and −360°, and found at least 3.54 studs of longitudinal clearance to the arcade deck edge at Z32. The Sculta export has a glTF binary header. StyLua 2.6.0 parsed the Edit installer, client animation source and Play probe. Expected 86 rotating components, 36 visible fixed solids and 136 non-solid cascade/foam pieces. Read-only **probe.client.luau** should be run in Studio's Play client within 85 studs of the wheel: expect nonzero angular and streak motion, stable hub and shaft, and bad=0. Blender verification and static parsing are not substitutes for the parent's actual Studio playtest.

