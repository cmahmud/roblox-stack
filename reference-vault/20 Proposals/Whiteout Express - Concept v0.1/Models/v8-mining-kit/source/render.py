"""Headless Blender Cycles renderer for v8-mining-kit.
Interiors are WELL LIT with neutral-warm fill lights so every wall, seam, stair & prop can be judged honestly.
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
V7_EXPORTS = BASE.parent / "v7-lake-kit" / "exports"
RENDERS.mkdir(parents=True, exist_ok=True)


def clear_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def setup_render(width=1024, height=640, samples=16, bg_color=(0.24, 0.28, 0.38, 1.0), bg_strength=0.90):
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


def add_ground(size=1200.0, z=0.0, color=(0.74, 0.80, 0.88, 1.0)):
    bpy.ops.mesh.primitive_plane_add(size=size, location=(0, 0, z))
    plane = bpy.context.active_object
    mat = bpy.data.materials.new("GroundMat")
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    if bsdf:
        bsdf.inputs["Base Color"].default_value = color
        bsdf.inputs["Roughness"].default_value = 0.86
    plane.data.materials.append(mat)


def add_sun_and_fill(energy=2.5):
    bpy.ops.object.light_add(type="SUN", location=(60, -80, 100))
    sun = bpy.context.active_object
    sun.data.energy = energy
    sun.data.color = (0.96, 0.94, 0.92)
    sun.data.angle = math.radians(3.5)
    sun.rotation_euler = (math.radians(52), math.radians(10), math.radians(-30))
    bpy.ops.object.light_add(type="SUN", location=(-60, 80, 50))
    fill = bpy.context.active_object
    fill.data.energy = 0.85
    fill.data.color = (0.76, 0.84, 0.98)
    fill.rotation_euler = (math.radians(65), 0, math.radians(145))


def add_point_light(loc, energy=550.0, color=(1.0, 0.78, 0.44), radius=1.0):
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
            add_point_light(center, energy=420.0, color=(1.0, 0.74, 0.34), radius=0.8)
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
    cam.data.clip_end = 2500.0


def render_to(out_path):
    bpy.context.scene.render.filepath = str(out_path)
    bpy.ops.render.render(write_still=True)
    print(f"RENDERED {out_path}")


INTERIOR_CAMS = {
    "Smelter": ((-14.0, -10.0, 7.2), (10.0, 8.0, 8.0), 19.0),
    "GeneralStore": ((-8.5, -7.5, 5.8), (6.0, 8.5, 5.2), 20.0),
    "Saloon": ((-9.0, -9.5, 6.2), (7.5, 8.0, 6.2), 19.0),
    "AssayOffice": ((-6.0, -5.5, 5.6), (5.5, 5.5, 5.0), 20.0),
    "MinersBunkhouse": ((-12.0, -5.5, 5.6), (12.0, 4.0, 4.8), 19.0),
    "Workshop": ((-8.5, -6.5, 5.6), (7.0, 6.5, 5.2), 20.0),
    "TownHall": ((-9.5, -8.5, 6.0), (8.0, 8.0, 5.6), 19.0),
    "HouseRow_A": ((-10.0, -5.5, 5.4), (8.0, 4.5, 4.8), 19.0),
    "HouseRow_B": ((-10.0, -5.5, 5.4), (8.0, 4.5, 4.8), 19.0),
    "CrawlerShed": ((-12.0, -14.0, 7.2), (10.0, 12.0, 6.5), 19.0),
    "MiningStation": ((-10.0, -5.5, 9.8), (8.0, 4.5, 8.8), 20.0),
    "HighPassOutpostCamp": ((-9.0, -6.5, 5.8), (8.0, 6.0, 5.2), 20.0),
    "MineEntrance": ((0.0, -10.5, 6.2), (0.0, 12.0, 6.0), 22.0),
    "MineTunnel_Straight": ((0.0, -18.5, 6.2), (0.0, 18.0, 6.0), 22.0),
    "MineTunnel_Chamber": ((-8.0, -9.5, 6.5), (8.0, 8.0, 6.2), 20.0),
}


def render_model_views(stem):
    glb_path = EXPORTS / f"{stem}.glb"
    clear_scene()
    setup_render(960, 600, samples=14, bg_color=(0.24, 0.29, 0.39, 1.0), bg_strength=0.92)
    add_ground(size=600.0, z=0.0)
    add_sun_and_fill(energy=2.5)
    objs = import_glb(glb_path)
    lo, hi = get_bounds(objs)
    center = (lo + hi) * 0.5
    size = hi - lo
    dist = max(size.x, size.y, size.z) * 1.48 + 5.0
    cam = ensure_cam()
    look_at(cam, (center.x + dist * 0.52, center.y - dist * 0.96, center.z + size.z * 0.42 + 3.0), center, lens=35.0)
    render_to(RENDERS / f"{stem}.png")
    look_at(cam, (center.x - dist * 0.52, center.y + dist * 0.96, center.z + size.z * 0.44 + 3.0), center, lens=35.0)
    render_to(RENDERS / f"{stem}-rear.png")
    if stem in INTERIOR_CAMS:
        loc, tgt, lens = INTERIOR_CAMS[stem]
        # Bright multi-point interior fill so walls, floors, stairs & seams are easy to review!
        add_point_light(loc, energy=1800.0, color=(1.0, 0.93, 0.82), radius=2.5)
        add_point_light(tgt, energy=1800.0, color=(0.94, 0.96, 1.0), radius=2.5)
        add_point_light((center.x, center.y, center.z + 2.0), energy=1500.0, color=(1.0, 0.90, 0.78), radius=2.2)
        look_at(cam, loc, tgt, lens=lens)
        render_to(RENDERS / f"{stem}-in.png")


def render_compare_first():
    clear_scene()
    setup_render(1400, 720, samples=16, bg_color=(0.20, 0.24, 0.34, 1.0), bg_strength=0.90)
    add_ground(size=800.0, z=0.0)
    add_sun_and_fill(energy=2.5)
    # Forest (v6), Lake (v7), Mining (v8)
    import_glb(V6_EXPORTS / "HuntersLodge.glb", offset=(-74, 0, 0))
    import_glb(V7_EXPORTS / "FishingHut_A.glb", offset=(-32, -4, 0))
    import_glb(EXPORTS / "GeneralStore.glb", offset=(4, 0, 0))
    import_glb(EXPORTS / "Smelter.glb", offset=(56, 0, 0))
    cam = ensure_cam()
    look_at(cam, (-8.0, -148.0, 34.0), (-4.0, 0.0, 14.0), lens=32.0)
    render_to(RENDERS / "Compare-first.png")


def render_tunnels():
    """Join MineEntrance -> Straight -> Corner -> Straight -> Junction -> Chamber in one connected test render."""
    clear_scene()
    setup_render(1280, 720, samples=16, bg_color=(0.18, 0.22, 0.30, 1.0), bg_strength=0.85)
    add_ground(size=600.0, z=0.0)
    add_sun_and_fill(energy=2.4)
    # Joined along Y using exact 40-stud straight & 20-stud half-span module origins!
    import_glb(EXPORTS / "MineEntrance.glb", offset=(0, 0, 0))
    import_glb(EXPORTS / "MineTunnel_Straight.glb", offset=(0, 28, 0))
    import_glb(EXPORTS / "MineTunnel_Corner.glb", offset=(0, 62, 0))
    import_glb(EXPORTS / "MineTunnel_Junction.glb", offset=(30, 62, 0))
    import_glb(EXPORTS / "MineTunnel_Chamber.glb", offset=(62, 62, 0))
    cam = ensure_cam()
    look_at(cam, (30.0, -56.0, 82.0), (26.0, 42.0, 6.0), lens=32.0)
    render_to(RENDERS / "Tunnels-joined.png")
    # Also render from INSIDE the joined tunnel looking straight through MineEntrance -> Straight -> Corner!
    add_point_light((0.0, 12.0, 9.5), energy=1400.0, color=(1.0, 0.86, 0.62), radius=1.8)
    add_point_light((0.0, 36.0, 9.5), energy=1400.0, color=(1.0, 0.84, 0.58), radius=1.8)
    add_point_light((0.0, 58.0, 9.5), energy=1400.0, color=(1.0, 0.86, 0.64), radius=1.8)
    look_at(cam, (0.0, 2.0, 5.8), (0.0, 62.0, 6.2), lens=22.0)
    render_to(RENDERS / "MineTunnel-inside.png")


def render_street():
    """Atmospheric dusk street mock-up reminiscent of mining-town-mood.png!"""
    clear_scene()
    setup_render(1440, 800, samples=18, bg_color=(0.14, 0.17, 0.28, 1.0), bg_strength=0.72)
    add_ground(size=1000.0, z=0.0, color=(0.68, 0.75, 0.86, 1.0))
    add_sun_and_fill(energy=1.65)
    # Platform & track along X at right side (y = -32)
    for px in [-60, -20, 20, 60]:
        import_glb(EXPORTS / "PlatformPiece.glb", offset=(px, -32, 0))
        import_glb(EXPORTS / "RailTrack_Mine.glb", offset=(px - 10, -45, 0))
        import_glb(EXPORTS / "RailTrack_Mine.glb", offset=(px + 10, -45, 0))
    import_glb(EXPORTS / "MiningStation.glb", offset=(0, -18, 0))
    # Main street north row
    import_glb(EXPORTS / "CrawlerShed.glb", offset=(-74, 24, 0))
    import_glb(EXPORTS / "GeneralStore.glb", offset=(-30, 24, 0))
    import_glb(EXPORTS / "Saloon.glb", offset=(8, 24, 0))
    import_glb(EXPORTS / "AssayOffice.glb", offset=(42, 24, 0))
    import_glb(EXPORTS / "TownHall.glb", offset=(80, 24, 0))
    # Hill/landmark row behind
    import_glb(EXPORTS / "MineEntrance.glb", offset=(-30, 74, 0))
    import_glb(EXPORTS / "OreCrane.glb", offset=(8, 68, 0))
    import_glb(EXPORTS / "Smelter.glb", offset=(56, 78, 0))
    import_glb(EXPORTS / "Headframe.glb", offset=(-70, 76, 0))
    # Street props
    for lx in [-52, -16, 24, 58]:
        import_glb(EXPORTS / "StreetLamp.glb", offset=(lx, -4, 0))
    import_glb(EXPORTS / "BarrelStack.glb", offset=(-54, 14, 0))
    import_glb(EXPORTS / "MineCart.glb", offset=(-28, 52, 0))
    import_glb(EXPORTS / "OrePile_A.glb", offset=(22, 54, 0))
    cam = ensure_cam()
    look_at(cam, (-104.0, -34.0, 20.0), (16.0, 26.0, 12.0), lens=28.0)
    render_to(RENDERS / "Street.png")


def render_overview():
    clear_scene()
    setup_render(1600, 920, samples=16, bg_color=(0.20, 0.25, 0.36, 1.0), bg_strength=0.90)
    add_ground(size=1200.0, z=0.0)
    add_sun_and_fill(energy=2.3)
    rows = [
        # Row 1: hero industrial & mine
        [("Smelter", -125, 76), ("Headframe", -62, 76), ("OreTipple", -18, 76), ("OreCrane", 24, 76), ("CrawlerShed", 76, 76), ("HighPassOutpostCamp", 136, 76)],
        # Row 2: town buildings
        [("TownHall", -128, 22), ("Saloon", -80, 22), ("GeneralStore", -38, 22), ("AssayOffice", -4, 22), ("MinersBunkhouse", 38, 22), ("Workshop", 84, 22), ("HouseRow_A", 128, 22)],
        # Row 3: station, tunnels, house row B
        [("HouseRow_B", -124, -30), ("MiningStation", -68, -30), ("PlatformPiece", -12, -30), ("MineEntrance", 36, -30), ("MineTunnel_Straight", 76, -30), ("MineTunnel_Corner", 112, -30), ("MineTunnel_Junction", 148, -30)],
        # Row 4: chamber + props
        [("MineTunnel_Chamber", -118, -76), ("WaterTower", -78, -76), ("MineCart", -52, -76), ("MineCart_Tipped", -36, -76), ("OrePile_A", -18, -76), ("OrePile_B", 0, -76), ("RailTrack_Mine", 24, -76), ("Boardwalk", 52, -76), ("BarrelStack", 76, -76), ("BrokenFence", 94, -76), ("StreetLamp", 112, -76), ("RockSlide", 132, -76), ("CoalSack", 150, -76)],
    ]
    for row in rows:
        for stem, x, y in row:
            p = EXPORTS / f"{stem}.glb"
            if p.exists():
                import_glb(p, offset=(x, y, 0))
    cam = ensure_cam()
    look_at(cam, (8.0, -258.0, 128.0), (8.0, 2.0, 10.0), lens=30.0)
    render_to(RENDERS / "Overview.png")


def main():
    argv = sys.argv
    args = argv[argv.index("--") + 1 :] if "--" in argv else []
    mode = args[0] if args else "views"
    if mode == "compare_first":
        render_compare_first()
    elif mode == "tunnels":
        render_tunnels()
    elif mode == "street":
        render_street()
    elif mode == "overview":
        render_overview()
    elif mode == "views":
        stems = args[1:] if len(args) > 1 else sorted(p.stem for p in EXPORTS.glob("*.glb"))
        for s in stems:
            render_model_views(s)


if __name__ == "__main__":
    main()
