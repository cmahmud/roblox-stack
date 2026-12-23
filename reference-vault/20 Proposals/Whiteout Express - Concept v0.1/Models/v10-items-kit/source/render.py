"""Headless Blender Cycles renderer for v10-items-kit overviews and wear-on-train checks."""
import math
from pathlib import Path
import bpy
from mathutils import Vector

BASE = Path(__file__).resolve().parent.parent
EXPORTS = BASE / "exports"
RENDERS = BASE / "renders"
V4_EXPORTS = BASE.parent / "v4-raised" / "exports"
V3_VEHICLES = BASE.parent / "v3-garage-vehicles" / "exports"
RENDERS.mkdir(parents=True, exist_ok=True)


def clear_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def setup_render(width=1560, height=840, samples=16, bg_color=(0.24, 0.34, 0.50, 1.0), bg_strength=0.95):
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


def add_ground(size=800.0, z=0.0, color=(0.84, 0.89, 0.96, 1.0)):
    bpy.ops.mesh.primitive_plane_add(size=size, location=(0, 0, z))
    plane = bpy.context.active_object
    mat = bpy.data.materials.new("SnowGround")
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    if bsdf:
        bsdf.inputs["Base Color"].default_value = color
        bsdf.inputs["Roughness"].default_value = 0.86
    plane.data.materials.append(mat)


def add_sun_and_fill(energy=2.5):
    bpy.ops.object.light_add(type="SUN", location=(60, -90, 110))
    sun = bpy.context.active_object
    sun.data.energy = energy
    sun.data.color = (1.0, 0.97, 0.93)
    sun.data.angle = math.radians(3.0)
    sun.rotation_euler = (math.radians(48), math.radians(10), math.radians(-28))
    bpy.ops.object.light_add(type="SUN", location=(-60, 70, 50))
    fill = bpy.context.active_object
    fill.data.energy = 0.92
    fill.data.color = (0.70, 0.82, 1.0)
    fill.rotation_euler = (math.radians(65), 0, math.radians(145))


def add_figure(loc=(0, 0, 0)):
    """Simple 5-stud Roblox-proportion figure block for scale comparison."""
    m_body = bpy.data.materials.new("FigBody")
    m_body.use_nodes = True
    m_body.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.28, 0.34, 0.44, 1.0)
    m_head = bpy.data.materials.new("FigHead")
    m_head.use_nodes = True
    m_head.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.86, 0.72, 0.56, 1.0)
    for dz, sc, m in [
        (1.0, (1.6, 0.9, 2.0), m_body),
        (3.0, (2.2, 1.0, 2.0), m_body),
        (4.5, (1.05, 1.05, 1.0), m_head),
    ]:
        bpy.ops.mesh.primitive_cube_add(size=1.0, location=(loc[0], loc[1], loc[2] + dz))
        ob = bpy.context.active_object
        ob.scale = sc
        ob.data.materials.append(m)


def import_glb(path, offset=(0, 0, 0), rot_z=0.0):
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=str(path))
    new_objs = [o for o in bpy.data.objects if o not in before]
    root_objs = [o for o in new_objs if o.parent not in new_objs]
    for o in root_objs:
        o.location = (o.location.x + offset[0], o.location.y + offset[1], o.location.z + offset[2])
        o.rotation_euler.z += rot_z
    bpy.context.view_layer.update()
    return new_objs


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
    cam.data.clip_end = 2000.0


def render_to(out_path):
    bpy.context.scene.render.filepath = str(out_path)
    bpy.ops.render.render(write_still=True)
    print(f"RENDERED {out_path}")


LOOSE_ITEMS = [
    "CoalLump", "FirewoodBundle", "Log", "CoalSackSmall", "FoodCan", "SoupPot",
    "BreadLoaf", "ScrapMetal", "ScrapPlate", "GlassPane", "WoodPlank", "NailBox",
    "Wrench", "Hammer", "LampOil", "BulbPack", "Bandage", "HotCocoa", "Blanket",
    "Gloves", "FuelCan", "Battery", "Rope", "PipePart", "GearPart", "Lantern",
    "Backpack", "ValuableOre", "PocketWatch", "RareToolkit",
]


def render_overview_items():
    clear_scene()
    setup_render(1600, 860, samples=18)
    add_ground(size=600.0, z=0.0)
    add_sun_and_fill(2.5)
    add_figure((-18.5, -2.5, 0.0))
    # 5 rows x 6 cols
    for idx, stem in enumerate(LOOSE_ITEMS):
        row = idx // 6
        col = idx % 6
        x = -12.5 + col * 5.0
        y = -10.0 + row * 5.2
        import_glb(EXPORTS / f"{stem}.glb", offset=(x, y, 0.0))
    cam = ensure_cam()
    look_at(cam, (-1.0, -34.0, 22.0), (-1.0, 0.5, 1.2), lens=34.0)
    render_to(RENDERS / "Overview-items.png")


def render_overview_trackside():
    clear_scene()
    setup_render(1600, 860, samples=18)
    add_ground(size=600.0, z=0.0)
    add_sun_and_fill(2.5)
    # Back row: tall & wide trackside
    import_glb(EXPORTS / "FallenTree_Track.glb", offset=(-28.0, 14.0, 0.0))
    import_glb(EXPORTS / "SnowDrift_Track.glb", offset=(18.0, 14.0, 0.0))
    # Mid row: overhead/posts/chute/drop
    import_glb(EXPORTS / "SupplySackLine.glb", offset=(-30.0, 0.0, 0.0))
    import_glb(EXPORTS / "MailHookPost.glb", offset=(-13.0, 0.0, 0.0))
    import_glb(EXPORTS / "Signal_Stop.glb", offset=(-4.0, 0.0, 0.0))
    import_glb(EXPORTS / "TrackSwitch_Sign.glb", offset=(5.0, 0.0, 0.0))
    import_glb(EXPORTS / "SlowSpot_Sign.glb", offset=(14.0, 0.0, 0.0))
    import_glb(EXPORTS / "CrateChute.glb", offset=(25.0, 0.0, 0.0))
    # Front row: low trackside + on-board props + 5-stud figure
    add_figure((-34.0, -12.0, 0.0))
    import_glb(EXPORTS / "TrackSwitch_Lever.glb", offset=(-27.0, -12.0, 0.0))
    import_glb(EXPORTS / "DistressFlare.glb", offset=(-20.0, -12.0, 0.0))
    import_glb(EXPORTS / "FlareCase.glb", offset=(-14.5, -12.0, 0.0))
    import_glb(EXPORTS / "CrashedSupplyDrop.glb", offset=(-4.0, -12.0, 0.0))
    import_glb(EXPORTS / "SnowHopper.glb", offset=(9.0, -12.0, 0.0))
    import_glb(EXPORTS / "IceScraper.glb", offset=(15.5, -12.0, 0.0))
    import_glb(EXPORTS / "RepairBench.glb", offset=(22.0, -12.0, 0.0))
    import_glb(EXPORTS / "MapTable.glb", offset=(30.0, -12.0, 0.0))
    import_glb(EXPORTS / "StormGauge.glb", offset=(37.0, -12.0, 2.8))
    cam = ensure_cam()
    look_at(cam, (2.0, -86.0, 26.0), (2.0, 0.0, 5.5), lens=32.0)
    render_to(RENDERS / "Overview-trackside.png")


def render_overview_wear():
    """Load real train cars (Engine + StorageCar) read-only and place ALL 14 wear parts in their real positions!"""
    clear_scene()
    setup_render(1680, 860, samples=18)
    add_ground(size=600.0, z=0.0)
    add_sun_and_fill(2.5)
    # Place StorageCar on left (-21, 0, 0) and Engine on right (+21, 0, 0)
    import_glb(V4_EXPORTS / "StorageCar.glb", offset=(-21.0, 0.0, 0.0))
    import_glb(V4_EXPORTS / "Engine.glb", offset=(21.0, 0.0, 0.0))

    # --- Wear parts on StorageCar (local X offset -21.0) ---
    # Side windows on StorageCar NearWall: (-14, -9.34, 11.2), (6.5, -9.34, 11.2), (14, -9.34, 11.2)
    # 1) Window_Cracked at (-14)
    import_glb(EXPORTS / "Window_Cracked.glb", offset=(-21.0 - 14.0, -9.42, 11.2))
    # 2) IceCrust_Window framing same window proud of outer wall (-10.05)
    import_glb(EXPORTS / "IceCrust_Window.glb", offset=(-21.0 - 14.0, -10.08, 11.2))
    # 3) Window_Boarded at (+6.5) proud of outer wall
    import_glb(EXPORTS / "Window_Boarded.glb", offset=(-21.0 + 6.5, -10.06, 11.2))
    # 4) Window_Shutter at (+14.0) proud of outer wall
    import_glb(EXPORTS / "Window_Shutter.glb", offset=(-21.0 + 14.0, -10.06, 11.2))
    # 5) Door_Reinforced overlaid cleanly at StorageCar SlideDoor X=0
    import_glb(EXPORTS / "Door_Reinforced.glb", offset=(-21.0 + 0.0, -10.68, 5.51))
    # 6) WallPatch on blank lower wall between (-14) and (-3)
    import_glb(EXPORTS / "WallPatch.glb", offset=(-21.0 - 8.2, -10.06, 9.0))
    # 7) WallPlating on far-right lower wall panel
    import_glb(EXPORTS / "WallPlating.glb", offset=(-21.0 + 10.2, -10.06, 8.2))
    # 8) RoofPatch_A & 9) RoofPatch_B sitting flush on StorageCar roof crown (Z=18.42)
    import_glb(EXPORTS / "RoofPatch_A.glb", offset=(-21.0 - 8.0, 0.0, 18.42))
    import_glb(EXPORTS / "RoofPatch_B.glb", offset=(-21.0 + 7.5, 0.0, 18.42))
    # 10) Lamp_Broken replacing/capping StorageCar left marker lamp (-18.3, -4.0, 11.1)
    import_glb(EXPORTS / "Lamp_Broken.glb", offset=(-21.0 - 18.4, -4.0, 11.1))

    # --- Wear parts on Engine (local X offset +21.0) ---
    # 11) Window_Broken on Engine cab NearWall (-14)
    import_glb(EXPORTS / "Window_Broken.glb", offset=(21.0 - 14.0, -9.42, 11.2))
    # 12) PipeLeak_Joint & 13) Pipe_Patched along Engine boiler lower flank
    import_glb(EXPORTS / "PipeLeak_Joint.glb", offset=(21.0 + 11.5, -5.85, 8.6))
    import_glb(EXPORTS / "Pipe_Patched.glb", offset=(21.0 + 21.5, -5.85, 8.6))
    # 14) IceCrust_Valve mounted on Engine cab side pipe area
    import_glb(EXPORTS / "IceCrust_Valve.glb", offset=(21.0 + 5.8, -5.85, 11.8))

    add_figure((-45.0, -14.0, 0.0))
    cam = ensure_cam()
    look_at(cam, (2.0, -96.0, 24.0), (2.0, -2.0, 10.5), lens=33.0)
    render_to(RENDERS / "Overview-wear.png")


def render_raider_compare():
    clear_scene()
    setup_render(1440, 720, samples=18)
    add_ground(size=400.0, z=0.0)
    add_sun_and_fill(2.5)
    add_figure((0.0, -1.5, 0.0))
    import_glb(V3_VEHICLES / "Snowmobile_Red.glb", offset=(-10.5, 0.0, 0.0))
    import_glb(EXPORTS / "RaiderSnowmobile.glb", offset=(10.5, 0.0, 0.0))
    cam = ensure_cam()
    look_at(cam, (0.0, -40.0, 11.5), (0.0, 0.0, 2.8), lens=35.0)
    render_to(RENDERS / "RaiderSnowmobile-compare.png")


def render_raider_solo():
    clear_scene()
    setup_render(1280, 720, samples=18)
    add_ground(size=400.0, z=0.0)
    add_sun_and_fill(2.5)
    add_figure((7.8, 3.2, 0.0))
    import_glb(EXPORTS / "RaiderSnowmobile.glb", offset=(0.0, 0.0, 0.0))
    cam = ensure_cam()
    look_at(cam, (-11.5, -16.5, 7.6), (0.6, 0.0, 2.7), lens=35.0)
    render_to(RENDERS / "RaiderSnowmobile.png")


if __name__ == "__main__":
    render_overview_items()
    render_overview_trackside()
    render_overview_wear()
    render_raider_compare()
    render_raider_solo()
