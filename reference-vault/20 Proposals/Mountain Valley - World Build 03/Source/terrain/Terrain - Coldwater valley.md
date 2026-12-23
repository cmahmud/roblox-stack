# Coldwater valley · Build 03 terrain

Authoring layer for [[01 Build 03]]. This is an original landform, not a historical-map extraction. The individual references are in [[Valley 03 - Historical geography]]. The relevant visual cues were stepped warm stone and grass ledges in front of colder, lightly snowed summits, and sparse firs tall enough to read behind a player. The north water and the east arm sit below their surrounding land; the old Signal Pier pierhead is a small part of the western shore.

The saved place contains Studio Terrain voxels and native Parts. These scripts are for rebuilding or inspecting a **separate local Edit copy**, not StarterPlayer, a server, a live place, or a playtest. No files here run when entering the game. To roll back, open the preserved Build 02, not these authors in reverse.

## Authoring order

1. From the local duplicate with `CCWorldBuild = 3` and the inherited Signal, Heritage and Parasol layers, run `terrain.luau` once. It uses the old waterfront's water recipe, keeping its −1 surface. It writes 28×40-column tiles over X −308…476, Z −340…300 with native 4-stud voxels. It preserves pre-existing solid voxels and leaves the separate original ocean horizon outside this pocket untouched. The peak **field** height was 125.84 studs, with 7,320 of 31,360 sample columns at or above 55. The authored height is not a rendered surface measurement.
2. Run `clear.luau` after sculpting. Native rays showed an approximately +2 stud shift on flat dry areas relative to the occupancy formula. Lower the solid support under old floors, inclines and bridge seats without changing the regular ferry's water. An early 6,389-ray check passed the original districts but identified the intended lodge site as too high.
3. Run `groves.luau`, then `tarn.luau`, then `tarn_trees.luau`. Fifty ray-grounded trees (44 firs and 6 alders, 448 parts) use native wedges and simple crowns. The crown probe was created only in Edit and removed. Two irregular spurs on the far shore reshape 93 columns, of which 76 are meadow. Seven trees moved into this sightline from outlying hills. The three scripts add no running loops.
4. Run `lodge_clear.luau` before finishing the Larch district. Match the lane that rises from y2.8 at x177 to y9 at x212, correcting the same measured +2 offset. This trimmed 585 cells. The soil surface is not the floor; the visible masonry and path surfaces remain separate.
5. `meadow.luau` is material only: 8,742 exposed dry cells recolored, including deeper green caps and less yellow lower stone. No occupancy changes. The subsequent 6,389-ray deck survey found zero protrusions and zero missing terrain rays; the highest ground below the lodge platform was 7.918, rather than 9.953 before trimming.
6. Inspect `check_paths.luau` and `deck_check.luau` in Edit. The former samples five lateral positions every stud on 21 named routes and checks each tree against terrain. After the clearance passes: 3,540 route samples, zero terrain intrusions over the 0.135 threshold, minimum clearance 0.238 at Chestnut; zero airborne tree roots. This is not a navigation simulation or proof of every edge. The parent’s separate walk and shipping checks are in QA.

## Rechecking the field

`height.luau` is the generation-only source excerpt used by `validate.py`. Run the Python script **from this source folder** using an environment which already has NumPy to print the approximate field and inspect region extrema. The script reads the authored excerpt only. Numeric samples are not post-meshing rays, do not include later clearance or meadow edits, and cannot prove playability. The place itself needs no Python, network assets, plugin, or custom runtime to display this terrain.

