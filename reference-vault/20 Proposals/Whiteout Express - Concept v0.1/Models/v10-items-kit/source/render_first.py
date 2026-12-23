"""Render first batch readability check: 10 loose items on snow at 10 and 60 studs + MailHookPost + Window_Cracked."""
import math
from pathlib import Path
import bpy
from mathutils import Vector

BASE = Path(__file__).resolve().parent.parent
EXPORTS = BASE / "exports"
RENDERS = BASE / "renders"
RENDERS.mkdir(parents=True, exist_ok=True)


def clear_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def setup_render(width=1280, height=720, samples=16, bg_color=(0.24, 0.34, 0.50, 1.0), bg_strength=0.95):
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


def add_ground(size=600.0, z=0.0, color=(0.86, 0.90, 0.96, 1.0)):
    bpy.ops.mesh.primitive_plane_add(size=size, location=(0, 0, z))
    plane = bpy.context.active_object
    mat = bpy.data.materials.new("SnowGround")
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    if bsdf:
        bsdf.inputs["Base Color"].default_value = color
        bsdf.inputs["Roughness"].default_value = 0.85
    plane.data.materials.append(mat)


def add_sun_and_fill(energy=2.6):
    bpy.ops.object.light_add(type="SUN", location=(60, -80, 100))
    sun = bpy.context.active_object
    sun.data.energy = energy
    sun.data.color = (1.0, 0.97, 0.93)
    sun.data.angle = math.radians(2.8)
    sun.rotation_euler = (math.radians(48), math.radians(10), math.radians(-28))
    bpy.ops.object.light_add(type="SUN", location=(-60, 70, 50))
    fill = bpy.context.active_object
    fill.data.energy = 0.85
    fill.data.color = (0.70, 0.82, 1.0)
    fill.rotation_euler = (math.radians(65), 0, math.radians(145))


def add_figure(loc=(0, 0, 0), height=5.0):
    """Simple 5-stud Roblox-ish scale block figure (neutral slate torso, warm head)."""
    m_body = bpy.data.materials.new("FigBody")
    m_body.use_nodes = True
    m_body.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.28, 0.34, 0.44, 1.0)
    m_head = bpy.data.materials.new("FigHead")
    m_head.use_nodes = True
    m_head.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.86, 0.72, 0.56, 1.0)
    # Legs (2.0 tall), Torso (2.0 tall), Head (1.0 tall) -> total 5.0
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=(loc[0], loc[1], loc[2] + 1.0))
    legs = bpy.context.active_object
    legs.scale = (1.6, 0.9, 2.0)
    legs.data.materials.append(m_body)
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=(loc[0], loc[1], loc[2] + 3.0))
    torso = bpy.context.active_object
    torso.scale = (2.2, 1.0, 2.0)
    torso.data.materials.append(m_body)
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=(loc[0], loc[1], loc[2] + 4.5))
    head = bpy.context.active_object
    head.scale = (1.05, 1.05, 1.0)
    head.data.materials.append(m_head)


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


FIRST_ITEMS = [
    "CoalLump", "FirewoodBundle", "Log", "CoalSackSmall", "FoodCan",
    "SoupPot", "BreadLoaf", "ScrapMetal", "Wrench", "Lantern",
]


def render_first_distance_tests():
    clear_scene()
    setup_render(1440, 720, samples=16)
    add_ground(size=600.0, z=0.0)
    add_sun_and_fill(2.4)
    # Two rows of 5 items on snow, with a 5-stud figure in the center-left
    add_figure((-13.0, 0.0, 0.0))
    for idx, stem in enumerate(FIRST_ITEMS):
        row = idx // 5
        col = idx % 5
        x = -8.0 + col * 4.6
        y = -2.6 + row * 5.2
        import_glb(EXPORTS / f"{stem}.glb", offset=(x, y, 0.0))
    cam = ensure_cam()
    # 10-stud distance close-up (camera ~10 studs in front of front row)
    look_at(cam, (0.0, -13.0, 6.2), (0.0, 0.0, 1.4), lens=24.0)
    render_to(RENDERS / "First10-10studs.png")
    # 60-stud distance test (camera 60 studs away at human eye+ elevation, standard 35mm lens)
    look_at(cam, (0.0, -60.0, 16.0), (0.0, 0.0, 1.4), lens=35.0)
    render_to(RENDERS / "First10-60studs.png")


def render_mail_and_window():
    clear_scene()
    setup_render(1280, 720, samples=16)
    add_ground(size=400.0, z=0.0)
    add_sun_and_fill(2.4)
    add_figure((-5.2, -1.5, 0.0))
    import_glb(EXPORTS / "MailHookPost.glb", offset=(0.0, 0.0, 0.0))
    # Window_Cracked mounted floating at realistic train window height (Z=11.2) next to a dark backdrop box
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=(7.5, 0.4, 11.2))
    bg = bpy.context.active_object
    bg.scale = (4.6, 0.4, 5.6)
    m = bpy.data.materials.new("DarkBack")
    m.use_nodes = True
    m.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.12, 0.16, 0.22, 1.0)
    bg.data.materials.append(m)
    import_glb(EXPORTS / "Window_Cracked.glb", offset=(7.5, 0.0, 11.2))
    cam = ensure_cam()
    look_at(cam, (2.2, -26.0, 10.5), (2.2, 0.0, 8.8), lens=35.0)
    render_to(RENDERS / "First-MailAndWindow.png")


if __name__ == "__main__":
    render_first_distance_tests()
    render_mail_and_window()
