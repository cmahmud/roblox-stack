"""Headless Blender ray-cast gap check for every enterable v9 building (+ optional v8 Smelter).
Fires a dense grid of horizontal rays outward from inside the room across each wall zone above
and below window/door openings to detect any unintentional see-through slots/leaks."""
from pathlib import Path
import bpy
from mathutils import Vector

BASE = Path(__file__).resolve().parent.parent
EXPORTS = BASE / "exports"
V8_SMELTER = BASE.parent / "v8-mining-kit" / "exports" / "Smelter.glb"

# (name, glb_path, origin_inside, wall_tests: list of (dir_vec, u_axis, u_range, z_range, allowed_rects))
# allowed_rects are intentional window/door openings or exterior openings (e.g. door & windows)
TESTS = [
    ("SummitRefuge", EXPORTS / "SummitRefuge.glb", (0.0, 0.0, 12.0), [
        ((0, -1, 0), (1, 0, 0), (-18, 18), (6.5, 29.0), [(-4.2, 4.2, 5.5, 15.7), (-16.2, -10.2, 8.8, 15.2), (10.2, 16.2, 8.8, 15.2), (-15.8, -10.6, 20.1, 25.3), (10.6, 15.8, 20.1, 25.3)]),
        ((0, 1, 0), (1, 0, 0), (-18, 18), (6.5, 29.0), [(-15.8, -10.2, 8.8, 15.6), (10.2, 15.8, 8.8, 15.6), (-15.5, -10.5, 20.0, 25.4), (10.5, 15.5, 20.0, 25.4)]),
    ]),
    ("WeatherStation", EXPORTS / "WeatherStation.glb", (0.0, 0.0, 8.0), [
        ((0, -1, 0), (1, 0, 0), (-15, 15), (4.0, 14.5), [(-2.9, 2.9, 3.2, 11.8), (-12.6, -7.4, 6.7, 10.9), (7.4, 12.6, 6.7, 10.9)]),
        ((0, 1, 0), (1, 0, 0), (-15, 15), (4.0, 14.5), [(-10.9, -6.1, 6.8, 10.8), (6.1, 10.9, 6.8, 10.8)]),
        ((-1, 0, 0), (0, 1, 0), (-10, 10), (4.0, 14.5), [(-2.5, 2.5, 6.8, 10.8)]),
        ((1, 0, 0), (0, 1, 0), (-10, 10), (4.0, 14.5), [(-2.5, 2.5, 6.8, 10.8)]),
    ]),
    ("SignalHouse", EXPORTS / "SignalHouse.glb", (0.0, 0.0, 9.0), [
        ((0, -1, 0), (1, 0, 0), (-6.8, 6.8), (1.8, 19.0), [(-2.6, 2.6, 1.0, 9.2), (-4.4, 4.4, 12.3, 16.9)]),
        ((0, 1, 0), (1, 0, 0), (-6.8, 6.8), (1.8, 19.0), [(-4.4, 4.4, 12.3, 16.9)]),
        ((-1, 0, 0), (0, 1, 0), (-6.2, 6.2), (1.8, 19.0), [(-3.9, 3.9, 12.3, 16.9)]),
        ((1, 0, 0), (0, 1, 0), (-6.2, 6.2), (1.8, 19.0), [(-3.9, 3.9, 12.3, 16.9)]),
    ]),
    ("CableCarStation", EXPORTS / "CableCarStation.glb", (0.0, 0.0, 8.0), [
        ((0, -1, 0), (1, 0, 0), (-14.8, 14.8), (2.2, 15.2), [(-6.2, 6.2, 1.4, 13.0), (-13.6, -9.2, 5.8, 9.8), (9.2, 13.6, 5.8, 9.8)]),
        ((0, 1, 0), (1, 0, 0), (-14.8, 14.8), (2.2, 15.2), [(-10.4, -5.6, 5.8, 9.8), (5.6, 10.4, 5.8, 9.8)]),
        ((-1, 0, 0), (0, 1, 0), (-11.2, 11.2), (2.2, 15.2), [(-2.6, 2.6, 5.7, 9.9)]),
        ((1, 0, 0), (0, 1, 0), (-11.2, 11.2), (2.2, 15.2), [(-2.6, 2.6, 5.7, 9.9)]),
    ]),
    ("CliffHut", EXPORTS / "CliffHut.glb", (0.0, 0.0, 7.5), [
        ((0, -1, 0), (1, 0, 0), (-5.8, 5.8), (4.8, 12.5), [(-2.6, 2.6, 4.2, 12.2)]),
        ((0, 1, 0), (1, 0, 0), (-5.8, 5.8), (4.8, 12.5), [(-2.1, 2.1, 7.1, 10.5)]),
        ((-1, 0, 0), (0, 1, 0), (-5.2, 5.2), (4.8, 12.5), [(-2.0, 2.0, 7.1, 10.5)]),
        ((1, 0, 0), (0, 1, 0), (-5.2, 5.2), (4.8, 12.5), [(-2.0, 2.0, 7.1, 10.5)]),
    ]),
    ("RaiderLookout", EXPORTS / "RaiderLookout.glb", (0.0, 0.0, 5.0), [
        ((0, -1, 0), (1, 0, 0), (-7.2, 7.2), (1.5, 10.0), [(-2.6, 2.6, 0.8, 8.8)]),
        ((0, 1, 0), (1, 0, 0), (-7.2, 7.2), (1.5, 10.0), [(-2.2, 2.2, 3.9, 7.3)]),
        ((-1, 0, 0), (0, 1, 0), (-6.8, 6.8), (1.5, 10.0), [(-2.1, 2.1, 3.9, 7.3)]),
        ((1, 0, 0), (0, 1, 0), (-6.8, 6.8), (1.5, 10.0), [(-2.1, 2.1, 3.9, 7.3)]),
    ]),
]

if V8_SMELTER.exists():
    TESTS.append(("v8_Smelter", V8_SMELTER, (0.0, 0.0, 14.0), [
        ((0, -1, 0), (1, 0, 0), (-22.0, 22.0), (12.0, 32.0), [(-17.0, 17.0, 12.0, 26.0)]),
    ]))


def in_allowed(u, z, rects, pad=0.45):
    return any(u0 - pad <= u <= u1 + pad and z0 - pad <= z <= z1 + pad for u0, u1, z0, z1 in rects)


def run_test(name, glb_path, origin, wall_tests):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(glb_path))
    bpy.context.view_layer.update()
    deps = bpy.context.evaluated_depsgraph_get()
    leaks = []
    rays = 0
    for dvec, uvec, (u0, u1), (z0, z1), allowed in wall_tests:
        d = Vector(dvec).normalized()
        uv = Vector(uvec).normalized()
        nu = max(8, int((u1 - u0) / 0.85))
        nz = max(8, int((z1 - z0) / 0.55))
        for iu in range(nu + 1):
            u = u0 + (u1 - u0) * iu / nu
            for iz in range(nz + 1):
                z = z0 + (z1 - z0) * iz / nz
                if in_allowed(u, z, allowed):
                    continue
                p = Vector((0.0, 0.0, z)) + uv * u
                hit, loc, nrm, idx, obj, mat = bpy.context.scene.ray_cast(deps, p, d, distance=28.0)
                rays += 1
                if not hit:
                    leaks.append((tuple(round(c, 2) for c in dvec), round(u, 2), round(z, 2)))
    status = "PASS (0 leaks)" if not leaks else f"LEAKS ({len(leaks)}): {leaks[:5]}"
    print(f"GAP_CHECK {name:18s} | {rays:4d} rays | {status}")
    return len(leaks)


total_leaks = 0
for name, path, orig, wt in TESTS:
    total_leaks += run_test(name, path, orig, wt)
print(f"TOTAL LEAKS: {total_leaks}")
