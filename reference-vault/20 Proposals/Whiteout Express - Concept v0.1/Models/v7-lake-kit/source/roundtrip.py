"""Re-import every exported GLB in headless Blender and verify meshes, textures, bounds, and triangles."""
from pathlib import Path
import bpy
from mathutils import Vector

BASE = Path(__file__).resolve().parent.parent
EXPORTS = BASE / "exports"

results = []
bad = 0
for glb in sorted(EXPORTS.glob("*.glb")):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(glb))
    meshes = [o for o in bpy.data.objects if o.type == "MESH"]
    tris = sum(len(o.data.loop_triangles) for o in meshes if o.data.calc_loop_triangles() is None)
    mats = list(bpy.data.materials)
    imgs = [i.name for i in bpy.data.images if i.size[0] > 0]
    pts = [o.matrix_world @ Vector(c) for o in meshes for c in o.bound_box]
    lo = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
    hi = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
    span = hi - lo
    ok = len(meshes) > 0 and tris > 0 and "Exterior" in "".join(imgs)
    if not ok:
        bad += 1
    results.append(f"{glb.stem:22s} | meshes={len(meshes):2d} | tris={tris:5d} | mats={len(mats)} | imgs={imgs} | span={span.x:.2f}x{span.y:.2f}x{span.z:.2f} | {'OK' if ok else 'FAIL'}")

out = "\n".join(results) + f"\nTOTAL GLBs: {len(results)} | FAIL: {bad}\n"
print(out)
(BASE / "source" / "roundtrip.txt").write_text(out)
if bad:
    raise SystemExit(1)
