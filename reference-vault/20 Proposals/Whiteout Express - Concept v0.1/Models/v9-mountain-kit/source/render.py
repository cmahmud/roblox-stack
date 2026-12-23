"""Headless Blender Cycles renderer for v9-mountain-kit (Zone 4: Mountain Pass) — Round 2."""
import math
import sys
from pathlib import Path
import bpy
from mathutils import Vector

BASE = Path(__file__).resolve().parent.parent
EXPORTS = BASE / "exports"
RENDERS = BASE / "renders"
V6_EXPORTS = BASE.parent / "v6-forest-kit" / "exports"
V7_EXPORTS = BASE.parent / "v7-lake-kit" / "exports"
RENDERS.mkdir(parents=True, exist_ok=True)


def clear_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def setup_render(width=1024, height=640, samples=16, bg_color=(0.18, 0.24, 0.36, 1.0), bg_strength=0.90):
    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    scene.cycles.device = "CPU"
    scene.cycles.samples = samples
    scene.cycles.use_denoising = True
    try:
        scene.cycles.denoiser = "OPENIMAGEDENOISE"
    except Exception:
        scene.cycles.use_denoising = False
    scene.render.resolution_x = width
    scene.render.resolution_y = height
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = "PNG"
    scene.view_settings.view_transform = "AgX"
    world = bpy.data.worlds.new("World")
    scene.world = world
    world.use_nodes = True
    bg = world.node_tree.nodes.get("Background")
    if bg:
        bg.inputs[0].default_value = bg_color
        bg.inputs[1].default_value = bg_strength


def add_ground(size=1400.0, z=0.0, color=(0.76, 0.83, 0.92, 1.0)):
    bpy.ops.mesh.primitive_plane_add(size=size, location=(0, 0, z))
    plane = bpy.context.active_object
    mat = bpy.data.materials.new("GroundMat")
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    if bsdf:
        bsdf.inputs["Base Color"].default_value = color
        bsdf.inputs["Roughness"].default_value = 0.84
    plane.data.materials.append(mat)


def add_box_terrain(loc, scale, color=(0.40, 0.44, 0.52, 1.0)):
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=loc)
    ob = bpy.context.active_object
    ob.scale = scale
    mat = bpy.data.materials.new("TerrainMat")
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    if bsdf:
        bsdf.inputs["Base Color"].default_value = color
        bsdf.inputs["Roughness"].default_value = 0.90
    ob.data.materials.append(mat)
    return ob


def add_sun_and_fill(energy=2.4):
    bpy.ops.object.light_add(type="SUN", location=(80, -100, 120))
    sun = bpy.context.active_object
    sun.data.energy = energy
    sun.data.color = (0.96, 0.95, 1.0)
    sun.data.angle = math.radians(3.2)
    sun.rotation_euler = (math.radians(52), math.radians(10), math.radians(-30))
    bpy.ops.object.light_add(type="SUN", location=(-60, 80, 50))
    fill = bpy.context.active_object
    fill.data.energy = 0.95
    fill.data.color = (0.68, 0.80, 0.98)
    fill.rotation_euler = (math.radians(65), 0, math.radians(145))


def add_point_light(loc, energy=550.0, color=(1.0, 0.72, 0.32), radius=1.0):
    bpy.ops.object.light_add(type="POINT", location=loc)
    lt = bpy.context.active_object
    lt.data.energy = energy
    lt.data.color = color
    lt.data.shadow_soft_size = radius
    return lt


def import_glb(path, offset=(0, 0, 0), rot_z=0.0):
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=str(path))
    new_objs = [o for o in bpy.data.objects if o not in before]
    root_objs = [o for o in new_objs if o.parent not in new_objs]
    for o in root_objs:
        o.location = (o.location.x + offset[0], o.location.y + offset[1], o.location.z + offset[2])
        o.rotation_euler.z += rot_z
    bpy.context.view_layer.update()
    for o in new_objs:
        if o.type == "MESH" and (o.name.startswith("Glow_") or o.name.startswith("Lamp_")):
            corners = [o.matrix_world @ Vector(c) for c in o.bound_box]
            center = sum(corners, Vector()) / 8.0
            add_point_light(center, energy=560.0, color=(1.0, 0.68, 0.28), radius=0.9)
    return new_objs


def get_bounds(objs):
    pts = [o.matrix_world @ Vector(c) for o in objs if o.type == "MESH" for c in o.bound_box]
    if not pts:
        return Vector((0, 0, 0)), Vector((1, 1, 1))
    return (
        Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts))),
        Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts))),
    )


def ensure_cam():
    cam_data = bpy.data.cameras.new("Cam")
    cam = bpy.data.objects.new("Cam", cam_data)
    bpy.context.scene.collection.objects.link(cam)
    bpy.context.scene.camera = cam
    return cam


def look_at(cam, loc, target, lens=35.0):
    cam.location = Vector(loc)
    direction = Vector(target) - cam.location
    cam.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()
    cam.data.lens = lens
    cam.data.clip_end = 3000.0


def render_to(out_path):
    bpy.context.scene.render.filepath = str(out_path)
    bpy.ops.render.render(write_still=True)
    print(f"RENDERED {out_path}")


INTERIOR_CAMS = {
    "SummitRefuge": ((0.0, -10.5, 11.2), (0.0, 11.0, 11.5), 18.0),
    "WeatherStation": ((-8.5, -6.5, 7.6), (7.5, 6.0, 7.0), 20.0),
    "CliffHut": ((-4.5, -4.5, 7.2), (4.5, 4.0, 6.8), 20.0),
    "SignalHouse": ((-5.0, -5.0, 6.5), (5.0, 5.0, 5.8), 20.0),
    "IceCave": ((0.0, -14.0, 6.5), (0.0, 10.0, 6.0), 20.0),
    "RaiderLookout": ((-5.0, -4.5, 4.8), (4.5, 4.5, 4.6), 20.0),
    "CableCarStation": ((-8.0, -8.5, 6.8), (7.0, 7.0, 6.0), 19.0),
    "RailTunnel_Straight": ((0.0, -18.5, 9.0), (14.0, 2.0, 8.0), 22.0),
}


def render_model_views(stem):
    p = EXPORTS / f"{stem}.glb"
    if not p.exists():
        print(f"SKIP missing {p}")
        return
    clear_scene()
    setup_render(1024, 640, samples=14, bg_color=(0.18, 0.24, 0.36, 1.0), bg_strength=0.92)
    gz = -60.0 if stem in ("Viaduct_Span", "Viaduct_Pier") else 0.0
    add_ground(size=1400.0, z=gz)
    add_sun_and_fill(energy=2.4)
    objs = import_glb(p)
    bmin, bmax = get_bounds(objs)
    center = (bmin + bmax) / 2.0
    size = bmax - bmin
    dist = max(size.x, size.y, size.z) * 1.48 + 6.0
    cam = ensure_cam()
    if stem == "Viaduct_Span":
        look_at(cam, (center.x + 32.0, center.y - 108.0, center.z + 18.0), center, lens=34.0)
    else:
        look_at(cam, (center.x + dist * 0.52, center.y - dist * 0.96, center.z + size.z * 0.38 + 3.0), center, lens=35.0)
    render_to(RENDERS / f"{stem}.png")
    look_at(cam, (center.x - dist * 0.52, center.y + dist * 0.96, center.z + size.z * 0.42 + 3.0), center, lens=35.0)
    render_to(RENDERS / f"{stem}-rear.png")
    if stem in INTERIOR_CAMS:
        loc, tgt, lens = INTERIOR_CAMS[stem]
        add_point_light(loc, energy=2600.0, color=(1.0, 0.92, 0.80), radius=3.0)
        add_point_light(tgt, energy=2600.0, color=(0.94, 0.96, 1.0), radius=3.0)
        add_point_light((center.x, center.y, center.z * 0.5 + 6.0), energy=2200.0, color=(1.0, 0.88, 0.72), radius=2.8)
        look_at(cam, loc, tgt, lens=lens)
        render_to(RENDERS / f"{stem}-in.png")


def render_compare_summit():
    """Side-by-side comparison: v6 LumberMill vs v7 LakeStationCamp vs v9 SummitRefuge."""
    clear_scene()
    setup_render(1560, 760, samples=18, bg_color=(0.16, 0.22, 0.34, 1.0), bg_strength=0.90)
    add_ground(size=1000.0, z=0.0)
    add_sun_and_fill(energy=2.3)
    import_glb(V6_EXPORTS / "LumberMill.glb", offset=(-98, 0, 0))
    import_glb(V7_EXPORTS / "LakeStationCamp.glb", offset=(-14, 0, 0))
    import_glb(EXPORTS / "SummitRefuge.glb", offset=(82, 0, 0))
    cam = ensure_cam()
    look_at(cam, (4.0, -210.0, 46.0), (4.0, 0.0, 22.0), lens=32.0)
    render_to(RENDERS / "Compare-summit.png")


def render_pass():
    """Closer heroic Mountain Pass scene mock-up: tunnel portal, avalanche shed bays,
    steel truss bridge, curved stone viaduct over valley ground, and glowing SummitRefuge."""
    clear_scene()
    setup_render(1520, 820, samples=20, bg_color=(0.11, 0.16, 0.28, 1.0), bg_strength=0.72)
    add_ground(size=1800.0, z=-60.0, color=(0.66, 0.74, 0.86, 1.0))
    # Solid rock cliff ledges supporting the tunnel/sheds on left & SummitRefuge on right!
    add_box_terrain((-102, 22, -30.5), (140, 82, 60.0), color=(0.32, 0.36, 0.44, 1.0))
    add_box_terrain((152, 28, -30.5), (125, 110, 60.0), color=(0.36, 0.41, 0.49, 1.0))
    add_sun_and_fill(energy=1.85)
    # Warm golden spotlight highlighting SummitRefuge
    add_point_light((148, -34, 34), energy=9500.0, color=(1.0, 0.72, 0.38), radius=8.0)
    # Cliff backdrop
    import_glb(EXPORTS / "CliffRock_A.glb", offset=(-142, 48, -4))
    import_glb(EXPORTS / "CliffRock_B.glb", offset=(-56, 60, -4))
    import_glb(EXPORTS / "CliffRock_C.glb", offset=(112, 74, -4))
    # Track corridor along X at z=0
    import_glb(EXPORTS / "RailTunnel_Portal.glb", offset=(-138, 0, 0), rot_z=math.radians(90))
    import_glb(EXPORTS / "AvalancheShed_Bay.glb", offset=(-98, 0, 0), rot_z=math.radians(90))
    import_glb(EXPORTS / "AvalancheShed_Bay.glb", offset=(-58, 0, 0), rot_z=math.radians(90))
    import_glb(EXPORTS / "AvalancheShed_End.glb", offset=(-38, 0, 0), rot_z=math.radians(90))
    import_glb(EXPORTS / "SteelBridge_Span.glb", offset=(4, 0, 0))
    import_glb(EXPORTS / "Viaduct_Span.glb", offset=(84, 0, 0))
    import_glb(EXPORTS / "Viaduct_Pier.glb", offset=(44, 0, 0))
    import_glb(EXPORTS / "SummitRefuge.glb", offset=(154, 32, 0))
    import_glb(EXPORTS / "SignalLamp.glb", offset=(-28, -18, 0))
    import_glb(EXPORTS / "WindFlag.glb", offset=(120, -18, 0))
    cam = ensure_cam()
    look_at(cam, (16.0, -172.0, 32.0), (42.0, 12.0, 12.0), lens=26.0)
    render_to(RENDERS / "Pass.png")


def render_overview():
    clear_scene()
    setup_render(1600, 920, samples=16, bg_color=(0.18, 0.23, 0.34, 1.0), bg_strength=0.90)
    add_ground(size=1400.0, z=0.0)
    add_sun_and_fill(energy=2.2)
    rows = [
        [("SummitRefuge", -125, 92), ("WeatherStation", -34, 92), ("CableCarStation", 26, 92), ("CableCar", 68, 92), ("CliffHut", 104, 92), ("SignalHouse", 138, 92)],
        [("RailTunnel_Portal", -125, 22), ("RailTunnel_Straight", -62, 22), ("AvalancheShed_Bay", -8, 22), ("AvalancheShed_End", 38, 22), ("IceCave", 88, 22), ("RaiderLookout", 136, 22)],
        [("SteelBridge_Span", -95, -42), ("Viaduct_Span", 5, -42), ("Viaduct_Pier", 74, -42), ("CliffRock_A", 132, -42)],
        [("CliffRock_B", -125, -98), ("CliffRock_C", -62, -98), ("IcePillar", -12, -98), ("IcicleRow", 10, -98), ("SnowCornice", 34, -98), ("WindFlag", 56, -98), ("SignalLamp", 72, -98), ("SnowFence", 92, -98), ("Cairn", 112, -98), ("BuriedPole", 126, -98), ("AvalancheDebris", 146, -98), ("RopeRailing", 174, -98)],
    ]
    for row in rows:
        for stem, x, y in row:
            p = EXPORTS / f"{stem}.glb"
            if p.exists():
                import_glb(p, offset=(x, y, 0))
    cam = ensure_cam()
    look_at(cam, (16.0, -310.0, 148.0), (12.0, -4.0, 12.0), lens=28.0)
    render_to(RENDERS / "Overview.png")


def main():
    argv = sys.argv
    args = argv[argv.index("--") + 1 :] if "--" in argv else []
    mode = args[0] if args else "views"
    if mode == "compare_summit":
        render_compare_summit()
    elif mode == "pass":
        render_pass()
    elif mode == "overview":
        render_overview()
    elif mode == "views":
        stems = args[1:] if len(args) > 1 else sorted(p.stem for p in EXPORTS.glob("*.glb"))
        for s in stems:
            render_model_views(s)


if __name__ == "__main__":
    main()
