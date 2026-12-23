"""Headless Blender Cycles renderer for v7-lake-kit.
Usage: blender --background --python source/render.py -- <mode> [args...]
Modes:
  compare_first   Render FishingHut_A, WreckedTrain_Car, and forest-kit HuntersLodge side by side + individual views
  views           Render front, rear, and interior (for enterable) for named models (or all in exports/)
  overview        Render kit overview sheet
  compare_forest  Render v7 lake kit next to v6 forest kit
"""
import math
import sys
from pathlib import Path
import bpy
from mathutils import Vector

BASE = Path(__file__).resolve().parent.parent
EXPORTS = BASE / "exports"
RENDERS = BASE / "renders"
V6_EXPORTS = BASE.parent / "v6-forest-kit" / "exports"
RENDERS.mkdir(parents=True, exist_ok=True)


def clear_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def setup_render(width=1024, height=640, samples=16, bg_color=(0.30, 0.36, 0.48, 1.0), bg_strength=0.85):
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
    try:
        scene.view_settings.look = "AgX - Medium High Contrast"
    except Exception:
        pass
    world = bpy.data.worlds.new("World")
    scene.world = world
    world.use_nodes = True
    bg = world.node_tree.nodes.get("Background")
    if bg:
        bg.inputs[0].default_value = bg_color
        bg.inputs[1].default_value = bg_strength


def add_ground(size=600.0, z=0.0, color=(0.76, 0.84, 0.92, 1.0)):
    bpy.ops.mesh.primitive_plane_add(size=size, location=(0, 0, z))
    plane = bpy.context.active_object
    plane.name = "Ground"
    mat = bpy.data.materials.new("GroundMat")
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    if bsdf:
        bsdf.inputs["Base Color"].default_value = color
        bsdf.inputs["Roughness"].default_value = 0.82
    plane.data.materials.append(mat)
    return plane


def add_sun_and_fill(energy=2.6):
    # Cool winter key sun from front-left-high
    bpy.ops.object.light_add(type="SUN", location=(40, -60, 80))
    sun = bpy.context.active_object
    sun.data.energy = energy
    sun.data.color = (0.94, 0.96, 1.0)
    sun.data.angle = math.radians(3.5)
    sun.rotation_euler = (math.radians(52), math.radians(12), math.radians(-32))
    # Subtle warm sky bounce fill from opposite side
    bpy.ops.object.light_add(type="SUN", location=(-40, 60, 40))
    fill = bpy.context.active_object
    fill.data.energy = 0.75
    fill.data.color = (0.72, 0.82, 0.98)
    fill.rotation_euler = (math.radians(65), 0, math.radians(145))


def add_point_light(loc, energy=450.0, color=(1.0, 0.72, 0.34), radius=0.8):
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
    # Add illustrative warm point lights at Glow_/Lamp_ nodes
    for o in new_objs:
        if o.type == "MESH" and (o.name.startswith("Glow_") or o.name.startswith("Lamp_")):
            corners = [o.matrix_world @ Vector(c) for c in o.bound_box]
            center = sum(corners, Vector()) / 8.0
            add_point_light(center, energy=380.0, color=(1.0, 0.74, 0.34), radius=0.6)
    return new_objs


def get_bounds(objs):
    pts = []
    for o in objs:
        if o.type == "MESH":
            for c in o.bound_box:
                pts.append(o.matrix_world @ Vector(c))
    if not pts:
        return Vector((0, 0, 0)), Vector((1, 1, 1))
    lo = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
    hi = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
    return lo, hi


def look_at(cam, loc, target, lens=35.0):
    cam.location = Vector(loc)
    direction = Vector(target) - cam.location
    cam.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()
    cam.data.lens = lens
    cam.data.clip_end = 1500.0


def render_to(out_path):
    bpy.context.scene.render.filepath = str(out_path)
    bpy.ops.render.render(write_still=True)
    print(f"RENDERED {out_path}")


def ensure_cam():
    cam_data = bpy.data.cameras.new("Cam")
    cam = bpy.data.objects.new("Cam", cam_data)
    bpy.context.scene.collection.objects.link(cam)
    bpy.context.scene.camera = cam
    return cam


def render_model_views(stem, interior_cam=None, glb_path=None):
    if glb_path is None:
        glb_path = EXPORTS / f"{stem}.glb"
    clear_scene()
    setup_render(960, 600, samples=16, bg_color=(0.30, 0.37, 0.49, 1.0), bg_strength=0.9)
    add_ground(size=400.0, z=0.0, color=(0.74, 0.83, 0.92, 1.0))
    add_sun_and_fill(energy=2.5)
    objs = import_glb(glb_path)
    lo, hi = get_bounds(objs)
    center = (lo + hi) * 0.5
    size = hi - lo
    dist = max(size.x, size.y, size.z) * 1.48 + 4.5
    cam = ensure_cam()

    # Front-right 3/4 view (front is -Y in Blender)
    look_at(cam, (center.x + dist * 0.55, center.y - dist * 0.95, center.z + size.z * 0.45 + 2.5), center, lens=36.0)
    render_to(RENDERS / f"{stem}.png")

    # Rear-left 3/4 view
    look_at(cam, (center.x - dist * 0.55, center.y + dist * 0.95, center.z + size.z * 0.48 + 2.5), center, lens=36.0)
    render_to(RENDERS / f"{stem}-rear.png")

    # Interior view if requested
    if interior_cam is not None:
        loc, tgt, lens = interior_cam
        add_point_light((center.x, center.y, center.z + size.z * 0.25), energy=650.0, color=(1.0, 0.80, 0.50), radius=1.2)
        look_at(cam, loc, tgt, lens=lens)
        render_to(RENDERS / f"{stem}-in.png")


INTERIOR_CAMS = {
    "FishingHut_A": ((0.0, -5.5, 5.2), (0.0, 6.0, 3.8), 22.0),
    "FishingHut_B": ((0.0, -5.0, 5.0), (0.0, 5.5, 3.5), 22.0),
    "FishingHut_C": ((0.0, -5.5, 5.2), (0.0, 6.0, 4.0), 22.0),
    "WreckedTrain_Car": ((0.0, -10.5, 5.2), (0.0, 12.0, 4.8), 22.0),
    "LakeStationCamp": ((-16.0, -7.8, 5.8), (14.0, 5.0, 5.2), 20.0),
    "Boathouse": ((-8.0, -14.0, 6.8), (8.0, 14.0, 7.2), 20.0),
    "IslandCabin": ((-5.5, -7.2, 7.5), (4.5, 6.5, 6.5), 21.0),
}


def render_compare_first():
    clear_scene()
    setup_render(1280, 680, samples=18, bg_color=(0.24, 0.30, 0.44, 1.0), bg_strength=0.95)
    add_ground(size=500.0, z=0.0, color=(0.74, 0.83, 0.92, 1.0))
    add_sun_and_fill(energy=2.5)
    import_glb(V6_EXPORTS / "HuntersLodge.glb", offset=(-28, 0, 0))
    import_glb(EXPORTS / "FishingHut_A.glb", offset=(8, -2, 0))
    import_glb(EXPORTS / "WreckedTrain_Car.glb", offset=(32, 0, 0), rot_z=math.radians(-18))
    cam = ensure_cam()
    look_at(cam, (6.0, -104.0, 26.0), (4.0, 0.0, 8.0), lens=36.0)
    render_to(RENDERS / "Compare-first.png")


def render_overview():
    clear_scene()
    setup_render(1440, 820, samples=18, bg_color=(0.20, 0.27, 0.40, 1.0), bg_strength=0.90)
    add_ground(size=900.0, z=0.0, color=(0.72, 0.82, 0.91, 1.0))
    add_sun_and_fill(energy=2.4)
    layout = [
        # Back row: big buildings
        ("LakeStationCamp", -68, 34, 0),
        ("Boathouse", 4, 34, 0),
        ("IslandCabin", 68, 34, 0),
        # Middle row: huts, wrecked train, tower
        ("FishingHut_A", -72, -10, 0),
        ("FishingHut_B", -50, -10, 0),
        ("FishingHut_C", -28, -10, 0),
        ("WreckedTrain_Engine", 8, -10, 0),
        ("WreckedTrain_Car", 42, -10, 0),
        ("LakeSignalTower", 78, -10, 0),
        # Front row: props
        ("Pier_Straight", -62, -46, 0),
        ("Pier_End", -38, -46, 0),
        ("RowBoat", -16, -46, 0),
        ("IceHole", -2, -46, 0),
        ("FishRack", 12, -46, 0),
        ("Buoy", 26, -46, 0),
        ("IceWarningSign", 37, -46, 0),
        ("ReedClump", 48, -46, 0),
        ("IceSlab_A", -18, -62, 0),
        ("IceSlab_B", 6, -62, 0),
        ("PressureRidge", 36, -62, 0),
    ]
    for stem, x, y, rz in layout:
        p = EXPORTS / f"{stem}.glb"
        if p.exists():
            import_glb(p, offset=(x, y, 0), rot_z=math.radians(rz))
    cam = ensure_cam()
    look_at(cam, (6.0, -198.0, 76.0), (4.0, -4.0, 8.5), lens=32.0)
    render_to(RENDERS / "Overview.png")


def render_compare_forest():
    clear_scene()
    setup_render(1440, 720, samples=18, bg_color=(0.18, 0.24, 0.38, 1.0), bg_strength=0.82)
    add_ground(size=900.0, z=0.0, color=(0.72, 0.81, 0.90, 1.0))
    add_sun_and_fill(energy=2.2)
    # Left side: v6 forest kit landmarks
    import_glb(V6_EXPORTS / "ForestLodgeCamp.glb", offset=(-98, 0, 0))
    import_glb(V6_EXPORTS / "HuntersLodge.glb", offset=(-34, 0, 0))
    # Right side: v7 frozen lake kit landmarks
    import_glb(EXPORTS / "LakeStationCamp.glb", offset=(28, 0, 0))
    import_glb(EXPORTS / "Boathouse.glb", offset=(86, 0, 0))
    import_glb(EXPORTS / "FishingHut_A.glb", offset=(6, -34, 0))
    import_glb(EXPORTS / "LakeSignalTower.glb", offset=(56, -30, 0))
    import_glb(EXPORTS / "IslandCabin.glb", offset=(132, 0, 0))
    cam = ensure_cam()
    look_at(cam, (16.0, -242.0, 44.0), (16.0, 0.0, 14.0), lens=30.0)
    render_to(RENDERS / "Compare-forest.png")


def main():
    argv = sys.argv
    args = argv[argv.index("--") + 1 :] if "--" in argv else []
    mode = args[0] if args else "views"
    if mode == "compare_first":
        render_compare_first()
    elif mode == "overview":
        render_overview()
    elif mode == "compare_forest":
        render_compare_forest()
    elif mode == "views":
        stems = args[1:] if len(args) > 1 else sorted(p.stem for p in EXPORTS.glob("*.glb"))
        for stem in stems:
            render_model_views(stem, INTERIOR_CAMS.get(stem))


if __name__ == "__main__":
    main()
