# Whiteout Express • W03 sleeper

Review the five 1600 × 900 Cycles views in renders. The packed Blender 5.2.3 file includes a presentation floor, camera, bounce lights and the pine offset beside the coach. The traveller belongs to the doorway illustration only. Both GLBs have independent origins and exclude staging.

## Geometry in studs

One Blender unit per stud, +X forward, +Z up. Interior shell spans x ±17.5 and y ±9. The two bays per side run from −17.5 to −3.5 and −3.5 to 10.5. Built-in trim locally projects from the walls. The six-stud through route at y ±3 clears the furniture and partitions. End openings narrow to 5 × 8.1 by design. Floor at 3.6, roof lining at least 13.7 across the occupied width, lower pendant fittings over the aisle. Traveller measures 5 high × 3.7 across. Nominal gauge 8.2, bogies at x ±11.5 with axles ±2.4 from each pivot. Door origins sit on the hinge edge. Roof includes ribs, snow and chimney. The hanging lights are separate.

| Export | Full bounds XYZ | Objects | Triangles | Largest mesh |
| --- | --- | ---: | ---: | ---: |
| BunkCar | 40.40 × 20.46 × 19.01 | 39 | 34,332 | 6,264 |
| Pine | 15.77 × 15.25 × 26 | 1 | 2,276 | 2,276 |

Blender imported both files. Typed GLB export with re-import verification matched the mesh, material and triangle totals. source/check.py compared each delivery with its Blender round trip for per-mesh triangle counts, decoded RGB pixels and world extents. Both matched. No Draco. The car uses Exterior and Interior 1024² PNG atlases plus Glass and Lantern, the pine one Pine 1024² PNG. All embedded. Windows are warm opaque emissive inserts. No transparent view through the car.

## Process and skills applied

- blender-3d and blender-director guided the staged exports and written comparison of the two lighting and silhouette references.
- vehicle-artist guided separate bogie, roof and hinged door origins. stylized-style informed broad brass piping and the oversized rolled bedding edges.
- materials separated lit panes and fittings from painted surfaces. uv-workflow used inset tile borders and oriented wood grain. texture-workflow used original procedural colour tiles and a Blender AO bake transferred to vertex colours.
- set-dressing grouped books and hot drinks by the beds. vegetation-artist varied the drooping tips, radii and rotation of nine snow layers.
- asset-optimization kept wood grain, vents and weathering in textures. export-pipeline drove GLB re-import checks. qa-review caught the open end arch, dim aisle, unsupported steps, blank locker sides and short flue across successive render passes.

Run source/build.py from this directory with 1, 2 or 3 for stage GLBs. Mode 5 generates the unique-UV AO proxy. Bake AO in Blender at 1536², margin 1, 16 samples, to source/AO.png. Mode 4 generates delivery meshes using this bake. Geometry, chamfers, normals and UVs are authored externally in NumPy. Pillow supplies the texture painting and locally installed Georgia Bold supplies the W03 lettering. No third-party textures or models. Blender scripting stayed off. Checkpoints in source predate final refinements. The doorway view includes the final flue fix. Other car views preceded that concealed adjustment.

## Limits

The pine has a pronounced angular zigzag silhouette and the bedding still shows facets. The three-dimensional spring stacks are simplified rings. Wood and quilt motifs repeat. AO is sampled per triangle and averaged onto vertices. The rendering lights are separate from the exported emissive materials. No claim of collision readiness, watertight solids, total absence of clipping, or Roblox appearance and performance. No Studio use or upload.
