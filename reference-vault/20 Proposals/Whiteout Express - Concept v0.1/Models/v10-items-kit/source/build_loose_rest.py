"""Build remaining 20 loose items for v10-items-kit (each 60-500 tris, origin at base center)."""
import math
from math import cos, pi, sin
from kitlib import (
    A, B, Z, beam, begin, boulder, ellipsoid, finish, poly_prism,
    ring_torus, rot_box, shift_all_to_ground, tube,
    C_AMBER, C_BLUE, C_BRASS, C_CANVAS, C_COAL, C_CREAM, C_FLAME_G, C_FLAME_O,
    C_FOREST, C_GLASS, C_GLASS_WARM, C_ICE, C_IRON, C_LANTERN, C_ORE, C_RED,
    C_RED_GLOW, C_RUST, C_SNOW, C_STEEL, C_WOOD_DARK, C_WOOD_LIGHT, C_WOOD_MED,
)


def build_scrap_plate():
    begin("ScrapPlate", 111)
    # Thick riveted steel repair plate with angled bracing & warm brass corner rivets
    B(0.0, 0.0, 0.14, 2.50, 1.95, 0.28, C_STEEL)
    B(0.0, 0.0, 0.34, 2.20, 0.32, 0.18, C_RUST)
    B(0.0, 0.0, 0.34, 0.32, 1.65, 0.18, C_RUST)
    for sx in (-0.98, 0.98):
        for sy in (-0.72, 0.72):
            Z(sx, sy, 0.26, 0.16, 0.13, C_BRASS, N=6)
    shift_all_to_ground()
    finish()


def build_glass_pane():
    begin("GlassPane", 112)
    # Upright framed translucent glass pane in a wooden carry easel so it reads clearly on snow
    B(0.0, 0.0, 0.14, 2.25, 1.10, 0.28, C_WOOD_MED)
    # Wooden border holding the slanted pane
    rot_box(0.0, 0.0, 1.24, 2.15, 0.20, 0.20, C_WOOD_DARK, rx=0.0)
    rot_box(0.0, 0.0, 0.30, 2.15, 0.22, 0.22, C_WOOD_DARK)
    rot_box(-0.98, 0.0, 1.22, 0.22, 0.22, 1.98, C_WOOD_DARK)
    rot_box(0.98, 0.0, 1.22, 0.22, 0.22, 1.98, C_WOOD_DARK)
    rot_box(0.0, 0.0, 2.16, 2.18, 0.22, 0.22, C_WOOD_DARK)
    # Cool translucent glass center + diagonal shine strip
    B(0.0, 0.0, 1.22, 1.78, 0.10, 1.70, C_GLASS)
    rot_box(-0.28, -0.06, 1.32, 0.22, 0.06, 1.25, C_SNOW, ry=0.55)
    shift_all_to_ground()
    finish()


def build_wood_plank():
    begin("WoodPlank", 113)
    # 3 staggered honey/cedar boards bound by small brass nail strips
    B(0.0, 0.0, 0.15, 3.60, 0.92, 0.30, C_WOOD_LIGHT)
    rot_box(0.18, 0.12, 0.44, 3.20, 0.88, 0.28, C_WOOD_MED, rz=0.14)
    for x in (-1.15, 1.15):
        B(x, 0.0, 0.31, 0.18, 1.02, 0.62, C_IRON)
        Z(x, 0.0, 0.58, 0.10, 0.08, C_BRASS, N=5)
    shift_all_to_ground()
    finish()


def build_nail_box():
    begin("NailBox", 114)
    # Open cedar nail crate with red label band & chunky steel nails sticking out
    B(0.0, 0.0, 0.68, 2.05, 1.48, 1.36, C_WOOD_MED)
    B(0.0, -0.75, 0.68, 1.45, 0.08, 0.62, C_RED)
    B(0.0, 0.75, 0.68, 1.45, 0.08, 0.62, C_RED)
    # Brass corner reinforcement bands
    for sx in (-0.98, 0.98):
        B(sx, 0.0, 0.20, 0.14, 1.54, 0.18, C_IRON)
        B(sx, 0.0, 1.22, 0.14, 1.54, 0.18, C_IRON)
    # Cluster of oversized nails poking cleanly upward from top
    for nx, ny, h, tilt in [(-0.45, -0.22, 0.72, 0.2), (0.05, 0.18, 0.88, -0.15), (0.52, -0.15, 0.76, 0.18), (-0.12, -0.30, 0.64, -0.25)]:
        tube((nx, ny, 1.28), (nx + tilt * 0.4, ny, 1.28 + h), 0.08, C_STEEL, N=5)
        tube((nx + tilt * 0.4, ny, 1.24 + h), (nx + tilt * 0.4, ny, 1.36 + h), 0.18, C_IRON, N=6)
    shift_all_to_ground()
    finish()


def build_hammer():
    begin("Hammer", 115)
    # Oversized chunky carpenter hammer with warm wood handle, red grip, heavy forged steel head
    rot_box(0.0, 0.0, 0.28, 3.05, 0.36, 0.38, C_WOOD_LIGHT)
    B(-0.98, 0.0, 0.28, 1.15, 0.44, 0.44, C_RED)
    # Heavy steel hammer head
    B(1.38, 0.0, 0.38, 0.72, 1.62, 0.76, C_IRON)
    # Striking face
    tube((1.38, -0.78, 0.38), (1.38, -1.16, 0.38), 0.32, C_STEEL, N=7)
    # Curved claw
    rot_box(1.48, 1.02, 0.38, 0.42, 0.68, 0.56, C_STEEL, rz=-0.35)
    shift_all_to_ground()
    finish()


def build_lamp_oil():
    begin("LampOil", 116)
    # Squat amber glass oil jug with brass spout and red carry handle
    Z(0.0, 0.0, 0.0, 0.22, 0.86, C_IRON, N=8)
    Z(0.0, 0.0, 0.20, 1.12, 0.84, C_AMBER, N=8, R=0.72)
    # Cream label patch
    B(0.0, -0.78, 0.76, 0.96, 0.18, 0.54, C_CREAM)
    # Brass shoulder & tall neck
    Z(0.0, 0.0, 1.30, 0.34, 0.72, C_BRASS, N=8, R=0.34)
    Z(0.0, 0.0, 1.62, 0.52, 0.28, C_BRASS, N=7)
    # Angled pour spout + cap
    tube((0.18, 0.0, 1.72), (0.86, 0.0, 2.26), 0.14, C_STEEL, N=6)
    Z(0.0, 0.0, 2.12, 0.22, 0.32, C_RED, N=7)
    # Curved back handle
    B(-0.88, 0.0, 1.32, 0.36, 0.20, 0.18, C_RED)
    B(-0.88, 0.0, 0.58, 0.36, 0.20, 0.18, C_RED)
    B(-1.04, 0.0, 0.95, 0.18, 0.20, 0.90, C_RED)
    shift_all_to_ground()
    finish()


def build_bulb_pack():
    begin("BulbPack", 117)
    # Padded blue cardboard carrier tray holding 2 bright glowing warm light bulbs
    B(0.0, 0.0, 0.42, 2.30, 1.36, 0.84, C_BLUE)
    B(0.0, 0.0, 0.86, 2.38, 1.44, 0.14, C_AMBER)
    for sx in (-0.58, 0.58):
        Z(sx, 0.0, 0.82, 0.38, 0.30, C_BRASS, N=7)
        ellipsoid(sx, 0.0, 1.56, 0.48, 0.48, 0.56, C_LANTERN, nu=8, nv=4)
    shift_all_to_ground()
    finish()


def build_bandage():
    begin("Bandage", 118)
    # Chunky teal/blue first-aid box with crisp white 3D heart emblem (NO red cross!) + rolled bandage
    B(0.0, 0.0, 0.56, 2.20, 1.56, 1.12, C_BLUE, r=0.06)
    B(0.0, 0.0, 1.10, 2.28, 1.64, 0.22, C_ORE, r=0.04)
    # Crisp 3D white heart on front (-Y) using overlapping angled diamond + twin lobes
    rot_box(0.0, -0.82, 0.50, 0.48, 0.12, 0.48, C_SNOW, ry=pi / 4)
    ellipsoid(-0.20, -0.82, 0.72, 0.22, 0.08, 0.22, C_SNOW, nu=6, nv=3)
    ellipsoid(0.20, -0.82, 0.72, 0.22, 0.08, 0.22, C_SNOW, nu=6, nv=3)
    # Crisp 3D white heart on top lid
    rot_box(-0.36, 0.0, 1.24, 0.56, 0.56, 0.12, C_SNOW, rz=pi / 4)
    ellipsoid(-0.56, 0.22, 1.24, 0.24, 0.24, 0.08, C_SNOW, nu=6, nv=3)
    ellipsoid(-0.16, 0.22, 1.24, 0.24, 0.24, 0.08, C_SNOW, nu=6, nv=3)
    # Small rolled white cloth bandage strapped beside the heart on top
    tube((0.68, -0.58, 1.46), (0.68, 0.58, 1.46), 0.30, C_SNOW, N=8)
    tube((0.68, -0.60, 1.46), (0.68, -0.52, 1.46), 0.14, C_CANVAS, N=6)
    tube((0.68, 0.52, 1.46), (0.68, 0.60, 1.46), 0.14, C_CANVAS, N=6)
    B(0.68, 0.0, 1.32, 0.66, 0.20, 0.36, C_AMBER)
    shift_all_to_ground()
    finish()


def build_hot_cocoa():
    begin("HotCocoa", 119)
    # Oversized chunky red enamel camp mug with creamy marshmallow top and brass rim
    Z(0.0, 0.0, 0.0, 0.16, 0.78, C_RED, N=9)
    Z(0.0, 0.0, 0.14, 1.48, 0.78, C_RED, N=9, R=0.84)
    Z(0.0, 0.0, 1.58, 0.18, 0.86, C_BRASS, N=9)
    # Rich cocoa liquid + fluffy cream marshmallow puffs
    Z(0.0, 0.0, 1.54, 0.14, 0.74, C_WOOD_DARK, N=9)
    for mx, my in [(-0.26, 0.16), (0.24, 0.22), (0.04, -0.26)]:
        ellipsoid(mx, my, 1.72, 0.26, 0.24, 0.18, C_CREAM, nu=6, nv=3)
    # Thick C-handle
    B(0.92, 0.0, 1.28, 0.42, 0.22, 0.20, C_CREAM)
    B(0.92, 0.0, 0.48, 0.42, 0.22, 0.20, C_CREAM)
    B(1.12, 0.0, 0.88, 0.20, 0.22, 0.98, C_CREAM)
    shift_all_to_ground()
    finish()


def build_blanket():
    begin("Blanket", 120)
    # Rolled cobalt-blue winter wool blanket strapped with warm leather/canvas belts
    tube((-1.45, 0.0, 0.68), (1.45, 0.0, 0.68), 0.68, C_BLUE, N=9)
    # Cream plaid end spirals
    tube((-1.50, 0.0, 0.68), (-1.42, 0.0, 0.68), 0.56, C_CREAM, N=8)
    tube((1.42, 0.0, 0.68), (1.50, 0.0, 0.68), 0.56, C_CREAM, N=8)
    tube((-1.52, 0.0, 0.68), (-1.44, 0.0, 0.68), 0.30, C_RED, N=7)
    tube((1.44, 0.0, 0.68), (1.52, 0.0, 0.68), 0.30, C_RED, N=7)
    # Two tan leather carry straps + brass buckles
    for x in (-0.72, 0.72):
        tube((x - 0.14, 0.0, 0.68), (x + 0.14, 0.0, 0.68), 0.73, C_WOOD_MED, N=9)
        B(x, 0.0, 1.44, 0.30, 0.34, 0.14, C_BRASS)
    shift_all_to_ground()
    finish()


def build_gloves():
    begin("Gloves", 121)
    # Pair of chunky red winter mittens with cream fur cuffs, resting side-by-side
    for s in (-1, 1):
        ox = s * 0.78
        rz = s * 0.18
        # Mitt palm
        rot_box(ox, 0.25, 0.32, 1.02, 1.42, 0.58, C_RED, rz=rz)
        # Rounded fingertip dome
        ellipsoid(ox - s * 0.12, 0.92, 0.32, 0.50, 0.44, 0.29, C_RED, nu=7, nv=3)
        # Chunky thumb
        rot_box(ox - s * 0.58, 0.15, 0.30, 0.48, 0.76, 0.44, C_RED, rz=-s * 0.45)
        # Fluffy cream fur cuff
        rot_box(ox + s * 0.12, -0.58, 0.36, 1.18, 0.56, 0.72, C_CREAM, rz=rz)
    shift_all_to_ground()
    finish()


def build_fuel_can():
    begin("FuelCan", 122)
    # Iconic bright red expedition jerrycan with recessed X-ribs, brass cap, top carry bar
    B(0.0, 0.0, 1.10, 1.88, 1.06, 2.20, C_RED, r=0.06)
    # Side X-rib embossing
    for sy in (-0.55, 0.55):
        rot_box(0.0, sy, 1.10, 1.38, 0.08, 0.20, C_RUST, ry=0.68)
        rot_box(0.0, sy, 1.10, 1.38, 0.08, 0.20, C_RUST, ry=-0.68)
    # Top recessed yellow/amber stripe + brass pour spout
    B(0.0, 0.0, 1.98, 1.94, 1.12, 0.18, C_AMBER)
    tube((0.52, 0.0, 2.18), (0.72, 0.0, 2.66), 0.22, C_BRASS, N=7)
    # Top carry handle arch
    B(-0.46, 0.0, 2.38, 0.22, 0.58, 0.42, C_IRON)
    B(0.14, 0.0, 2.38, 0.22, 0.58, 0.42, C_IRON)
    B(-0.16, 0.0, 2.54, 0.82, 0.58, 0.20, C_IRON)
    shift_all_to_ground()
    finish()


def build_battery():
    begin("Battery", 123)
    # Heavy industrial winter battery: forest green body, amber top, red/blue terminal posts
    B(0.0, 0.0, 0.90, 2.15, 1.48, 1.80, C_IRON)
    B(0.0, 0.0, 1.10, 2.22, 1.54, 0.84, C_FOREST)
    B(0.0, 0.0, 1.84, 2.22, 1.54, 0.22, C_AMBER)
    # Positive (red) and Negative (blue) terminal towers
    Z(-0.62, 0.0, 1.94, 0.46, 0.26, C_RED, N=7)
    Z(0.62, 0.0, 1.94, 0.46, 0.26, C_BLUE, N=7)
    # Small brass charge indicator bar
    B(0.0, -0.76, 1.10, 0.72, 0.10, 0.28, C_BRASS)
    shift_all_to_ground()
    finish()


def build_rope():
    begin("Rope", 124)
    # Thick coiled tan expedition rope (3 stacked rings + red tie knot)
    for z in (0.28, 0.76, 1.24):
        ring_torus(0.0, 0.0, z, 0.86, 0.26, C_CANVAS, n_maj=10, n_min=5, axis="z")
    # Vertical red binding wraps
    for x in (-0.86, 0.86):
        B(x, 0.0, 0.76, 0.64, 0.24, 1.52, C_RED)
    shift_all_to_ground()
    finish()


def build_pipe_part():
    begin("PipePart", 125)
    # Flanged L-elbow steel steam pipe with red valve wheel for instant silhouette
    tube((-1.45, 0.0, 0.56), (0.55, 0.0, 0.56), 0.42, C_STEEL, N=8)
    tube((0.55, 0.0, 0.56), (0.55, 0.0, 2.15), 0.42, C_STEEL, N=8)
    # Elbow collar
    ellipsoid(0.55, 0.0, 0.56, 0.52, 0.52, 0.52, C_RUST, nu=8, nv=4)
    # Bolted end flanges
    tube((-1.52, 0.0, 0.56), (-1.34, 0.0, 0.56), 0.64, C_IRON, N=8)
    tube((0.55, 0.0, 2.02), (0.55, 0.0, 2.22), 0.64, C_IRON, N=8)
    # Bright red valve handwheel on top
    Z(-0.42, 0.0, 0.88, 0.56, 0.14, C_BRASS, N=6)
    ring_torus(-0.42, 0.0, 1.48, 0.46, 0.11, C_RED, n_maj=8, n_min=4, axis="z")
    shift_all_to_ground()
    finish()


def build_gear_part():
    begin("GearPart", 126)
    # Chunky upright brass cogwheel seated in a dark base wedge so silhouette reads from 60 studs
    Z(0.0, -0.34, 1.24, 0.68, 0.96, C_BRASS, N=10)
    # Reorient? Even simpler: make gear horizontal + tilted using tube along Y!
    begin("GearPart", 126)
    tube((0.0, -0.30, 1.18), (0.0, 0.30, 1.18), 0.94, C_BRASS, N=10)
    tube((0.0, -0.38, 1.18), (0.0, 0.38, 1.18), 0.42, C_IRON, N=8)
    # 8 chunky brass gear teeth around rim
    for i in range(8):
        ang = i * 2 * pi / 8
        tx = 1.06 * cos(ang)
        tz = 1.18 + 1.06 * sin(ang)
        rot_box(tx, 0.0, tz, 0.48, 0.56, 0.42, C_BRASS, ry=-ang)
    # Flat resting foot base (keeps it upright & grounded cleanly)
    B(0.0, 0.0, 0.16, 1.56, 0.78, 0.32, C_IRON)
    shift_all_to_ground()
    finish()


def build_backpack():
    begin("Backpack", 127)
    # Chunky expedition pack: forest green body, amber front pocket, rolled tan bedroll on top
    B(0.0, 0.0, 1.25, 2.02, 1.24, 2.50, C_FOREST, r=0.10)
    # Top flap
    B(0.0, -0.08, 2.38, 2.10, 1.32, 0.46, C_FOREST, r=0.06)
    # Warm amber front pouch + brass buckle
    B(0.0, -0.74, 0.92, 1.48, 0.44, 1.10, C_AMBER, r=0.06)
    B(0.0, -0.98, 1.18, 0.34, 0.12, 0.28, C_BRASS)
    # Rolled canvas bedroll strapped on top
    tube((-1.08, 0.0, 2.86), (1.08, 0.0, 2.86), 0.38, C_CANVAS, N=8)
    for sx in (-0.58, 0.58):
        B(sx, -0.66, 1.92, 0.22, 0.16, 1.42, C_WOOD_DARK)
    # Side red bottle pocket
    Z(1.16, 0.0, 0.58, 0.96, 0.28, C_RED, N=7)
    shift_all_to_ground()
    finish()


def build_valuable_ore():
    begin("ValuableOre", 128)
    # Dark rock matrix studded with glowing cyan-gold crystal spikes (super readable on snow!)
    boulder(0.0, 0.0, 0.0, 1.15, 1.05, 1.18, C_IRON, n=6)
    # 5 bold faceted crystal clusters erupting upward
    for (x, y, z), (tx, ty, tz), r in [
        ((0.0, 0.0, 0.72), (0.12, -0.08, 2.55), 0.46),
        ((-0.58, 0.22, 0.52), (-1.05, 0.48, 1.92), 0.34),
        ((0.56, -0.24, 0.55), (1.02, -0.52, 1.88), 0.36),
        ((0.28, 0.52, 0.48), (0.58, 0.98, 1.62), 0.28),
        ((-0.34, -0.48, 0.42), (-0.64, -0.82, 1.46), 0.26),
    ]:
        tube((x, y, z), (tx, ty, tz), r, C_ORE, N=5, R=0.04)
    # Bright gold nugget accent
    boulder(-0.32, -0.56, 0.18, 0.38, 0.32, 0.38, C_BRASS, n=5)
    shift_all_to_ground()
    finish()


def build_pocket_watch():
    begin("PocketWatch", 129)
    # Oversized heirloom brass pocket watch standing slightly propped on an angled easel clip
    tube((0.0, -0.28, 1.24), (0.0, 0.28, 1.24), 1.18, C_BRASS, N=12)
    # Bright cream clock dial on front (-Y)
    tube((0.0, -0.34, 1.24), (0.0, -0.24, 1.24), 0.96, C_CREAM, N=12)
    # Crisp dark clock hands
    B(0.0, -0.38, 1.56, 0.12, 0.08, 0.72, C_IRON)
    rot_box(0.28, -0.38, 1.24, 0.58, 0.08, 0.12, C_RED, ry=0.0)
    Z(0.0, -0.36, 1.24, 0.08, 0.12, C_BRASS, N=6)
    # Crown knob + top suspension ring
    Z(0.0, 0.0, 2.38, 0.38, 0.26, C_BRASS, N=7)
    ring_torus(0.0, 0.0, 2.88, 0.34, 0.09, C_BRASS, n_maj=8, n_min=4, axis="y")
    # Small resting stand base
    B(0.0, 0.14, 0.16, 1.24, 0.88, 0.32, C_WOOD_DARK)
    shift_all_to_ground()
    finish()


def build_rare_toolkit():
    begin("RareToolkit", 130)
    # Gleaming reinforced red-and-brass rare expedition toolbox with peaked lid & handle
    B(0.0, 0.0, 0.76, 2.75, 1.48, 1.52, C_RED, r=0.06)
    # Slanted hinged lid cap in deeper forest/brass trim
    B(0.0, 0.0, 1.56, 2.84, 1.56, 0.38, C_FOREST, r=0.05)
    # Brass corner reinforcement & twin front latches
    for sx in (-1.34, 1.34):
        B(sx, 0.0, 0.86, 0.16, 1.58, 1.66, C_BRASS)
    for sx in (-0.72, 0.72):
        B(sx, -0.80, 1.36, 0.32, 0.14, 0.44, C_BRASS)
    # Gold emblem stripe on front
    B(0.0, -0.78, 0.72, 1.24, 0.10, 0.34, C_AMBER)
    # Sturdy iron top handle arch
    for sx in (-0.58, 0.58):
        B(sx, 0.0, 1.98, 0.20, 0.24, 0.52, C_IRON)
    B(0.0, 0.0, 2.18, 1.36, 0.24, 0.20, C_BRASS)
    shift_all_to_ground()
    finish()


if __name__ == "__main__":
    build_scrap_plate()
    build_glass_pane()
    build_wood_plank()
    build_nail_box()
    build_hammer()
    build_lamp_oil()
    build_bulb_pack()
    build_bandage()
    build_hot_cocoa()
    build_blanket()
    build_gloves()
    build_fuel_can()
    build_battery()
    build_rope()
    build_pipe_part()
    build_gear_part()
    build_backpack()
    build_valuable_ore()
    build_pocket_watch()
    build_rare_toolkit()
