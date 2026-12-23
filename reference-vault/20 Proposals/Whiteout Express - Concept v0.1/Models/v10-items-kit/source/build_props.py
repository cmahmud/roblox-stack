"""Build remaining 11 trackside props + 5 on-board props for v10-items-kit."""
import math
from math import cos, pi, sin
from kitlib import (
    A, B, Z, beam, begin, boulder, ellipsoid, finish, part, poly_prism,
    ring_torus, rot_box, shift_all_to_ground, tube,
    C_AMBER, C_BLUE, C_BRASS, C_CANVAS, C_COAL, C_CREAM, C_FLAME_G, C_FLAME_O,
    C_FOREST, C_GLASS, C_GLASS_WARM, C_ICE, C_IRON, C_LANTERN, C_ORE, C_RED,
    C_RED_GLOW, C_RUST, C_SNOW, C_STEEL, C_WOOD_DARK, C_WOOD_LIGHT, C_WOOD_MED,
)


# ---------------- B. TRACKSIDE (11 remaining) ----------------

def build_supply_sack_line():
    """Overhead trackside gantry cable holding 3 hanging supply sacks (separate named parts)."""
    begin("SupplySackLine", 202)
    # Two stout timber posts spanning X = -12 to +12 (straddling beside track or high cross-line)
    for sx in (-9.0, 9.0):
        B(sx, 0.0, 0.5, 2.2, 2.2, 1.0, C_STEEL)
        B(sx, 0.0, 7.2, 1.0, 1.0, 12.6, C_WOOD_MED)
        B(sx, 0.0, 13.0, 1.25, 1.25, 0.55, C_IRON)
        beam((sx, 0.0, 10.6), (sx * 0.72, 0.0, 13.1), 0.28, C_WOOD_DARK, N=6)
    # Crossbar cable & iron end pulleys
    beam((-9.2, 0.0, 13.2), (9.2, 0.0, 13.2), 0.22, C_IRON, N=6)
    # Amber top caution flags on posts
    for sx in (-9.0, 9.0):
        B(sx, 0.0, 14.0, 0.85, 0.16, 1.15, C_AMBER)

    # 3 hanging sacks at Z = 9.9 to 12.1 (reachable height!), each its own named node
    specs = [
        ("SupplySack_1", -4.8, C_RED),
        ("SupplySack_2", 0.0, C_BLUE),
        ("SupplySack_3", 4.8, C_AMBER),
    ]
    for sname, sx, stripe in specs:
        part(sname, 0, p=(sx, 0.0, 13.05))
        Z(sx, 0.0, 12.18, 0.90, 0.11, C_IRON, N=5)
        Z(sx, 0.0, 11.88, 0.28, 0.44, stripe, N=8)
        ellipsoid(sx, 0.0, 10.92, 0.94, 0.78, 1.02, C_CANVAS, nu=9, nv=5)
        Z(sx, 0.0, 10.70, 0.46, 0.96, stripe, N=9)
        Z(sx, 0.0, 12.10, 0.24, 0.44, C_CANVAS, N=7, R=0.56)
    shift_all_to_ground()
    finish()


def build_crate_chute():
    """Elevated timber supply chute angled toward the track with crates ready to drop."""
    begin("CrateChute", 203)
    # 4 support legs on steel shoes
    for sx in (-2.4, 2.4):
        B(sx, 3.2, 4.4, 0.72, 0.72, 8.8, C_WOOD_DARK)
        B(sx, 3.2, 0.35, 1.25, 1.25, 0.70, C_STEEL)
        B(sx, -2.6, 2.5, 0.72, 0.72, 5.0, C_WOOD_DARK)
        B(sx, -2.6, 0.35, 1.25, 1.25, 0.70, C_STEEL)
        beam((sx, 3.2, 2.6), (sx, -2.6, 4.8), 0.24, C_WOOD_MED, N=5)
    # Top loading hopper deck
    B(0.0, 3.2, 8.9, 5.6, 3.2, 0.45, C_WOOD_MED)
    for sx in (-2.6, 2.6):
        B(sx, 3.2, 10.1, 0.35, 3.2, 2.0, C_WOOD_DARK)
    # Angled wooden slide trough running down toward -Y
    rot_box(0.0, -0.2, 6.8, 4.4, 8.2, 0.42, C_WOOD_LIGHT, rx=-0.46)
    for sx in (-2.1, 2.1):
        rot_box(sx, -0.2, 7.6, 0.34, 8.4, 1.25, C_WOOD_MED, rx=-0.46)
    # Two cargo crates resting on chute / platform
    rot_box(0.0, 0.6, 8.4, 2.4, 2.4, 2.0, C_CANVAS, rx=-0.46)
    rot_box(0.0, 0.6, 8.4, 2.52, 0.32, 2.12, C_RED, rx=-0.46)
    B(0.0, 3.4, 10.2, 2.6, 2.2, 2.2, C_WOOD_LIGHT)
    B(0.0, 3.4, 10.2, 2.72, 0.32, 2.32, C_BLUE)
    shift_all_to_ground()
    finish()


def build_track_switch_lever():
    """Trackside railway switch stand with hinged lever as a separate named part (`Lever`)."""
    begin("TrackSwitch_Lever", 204)
    # Heavy bolted steel tie-base
    B(0.0, 0.0, 0.35, 3.8, 2.8, 0.70, C_IRON)
    for sx in (-1.5, 1.5):
        for sy in (-1.0, 1.0):
            Z(sx, sy, 0.68, 0.22, 0.16, C_BRASS, N=6)
    # Tapered cast-iron switch stand housing
    Z(0.0, 0.0, 0.68, 2.85, 1.15, C_STEEL, N=8, R=0.72)
    # Top brass quadrant plate with red/green direction notches
    B(0.0, 0.0, 3.55, 2.2, 1.1, 0.38, C_IRON)
    B(-0.78, 0.0, 3.82, 0.56, 0.56, 0.24, C_FOREST)
    B(0.78, 0.0, 3.82, 0.56, 0.56, 0.24, C_RED)
    # Linkage rod stubs protruding toward track
    beam((-1.2, 0.0, 0.88), (-2.8, 0.0, 0.88), 0.18, C_STEEL, N=6)
    # Separate hinged Lever node pivoted at (0, 0, 2.20)
    part("Lever", 0, p=(0.0, 0.0, 2.20))
    tube((0.0, 0.0, 2.20), (1.35, 0.0, 6.20), 0.22, C_IRON, N=7)
    # Weighted safety counterweight ball (red)
    ellipsoid(0.65, 0.0, 3.95, 0.62, 0.58, 0.58, C_RED, nu=8, nv=4)
    # Chunky amber/brass handle grip
    tube((1.22, 0.0, 5.80), (1.52, 0.0, 6.72), 0.32, C_AMBER, N=7)
    shift_all_to_ground()
    finish()


def build_track_switch_sign():
    """Trackside switch sign with pure left/right arrow picture symbols (zero text)."""
    begin("TrackSwitch_Sign", 205)
    B(0.0, 0.0, 0.42, 2.4, 2.4, 0.84, C_STEEL)
    B(0.0, 0.0, 6.0, 0.92, 0.92, 10.6, C_WOOD_DARK)
    # Twin arrow signboards: safe line (left, green) & risky rich line (right, amber/red)
    # Top sign: left-pointing green arrow board
    B(-1.15, -0.58, 10.4, 4.4, 0.34, 1.85, C_FOREST)
    poly_prism([(-3.95, 10.4), (-2.85, 11.45), (-2.85, 9.35)], -0.75, -0.41, C_FOREST, plane="xz")
    # Crisp white inner left arrow chevron
    B(-0.95, -0.80, 10.4, 2.2, 0.14, 0.52, C_CREAM)
    poly_prism([(-2.85, 10.4), (-1.95, 11.05), (-1.95, 9.75)], -0.87, -0.73, C_CREAM, plane="xz")
    # Lower sign: right-pointing amber/red arrow board
    B(1.15, -0.58, 8.0, 4.4, 0.34, 1.85, C_RED)
    poly_prism([(3.95, 8.0), (2.85, 9.05), (2.85, 6.95)], -0.75, -0.41, C_RED, plane="xz")
    # Crisp cream inner right arrow chevron
    B(0.95, -0.80, 8.0, 2.2, 0.14, 0.52, C_AMBER)
    poly_prism([(2.85, 8.0), (1.95, 8.65), (1.95, 7.35)], -0.87, -0.73, C_AMBER, plane="xz")
    shift_all_to_ground()
    finish()


def build_fallen_tree_track():
    """Fallen pine spanning a 28-stud wide track, split into 3 separate clearable nodes.
    Rich broken roots, jagged snapped branches, layered pine bough whorls, and snow pillows
    so it reads unmistakably as a fallen pine from the locomotive cab.
    """
    begin("FallenTree_Track", 206)
    # ---- Left root section (X = -17.5 to -5.1) ----
    part("TreePiece_Left", 0, p=(-10.8, 0.0, 0.0))
    tube((-15.4, 0.0, 1.72), (-5.1, 0.0, 1.44), 1.58, C_WOOD_DARK, N=9, R=1.32)
    tube((-5.16, 0.0, 1.44), (-5.02, 0.0, 1.44), 1.18, C_WOOD_LIGHT, N=9)
    # Chunky root-ball dirt/bark flare + snow cap
    boulder(-15.5, 0.0, 0.0, 2.35, 2.55, 3.15, C_WOOD_DARK, n=7)
    boulder(-15.8, -0.3, 1.85, 1.65, 1.75, 1.45, C_SNOW, n=6)
    # 7 gnarled broken roots splaying dramatically upward & outward
    root_specs = [
        ((-15.6, -0.8, 1.4), (-18.4, -2.6, 0.4), 0.46, 0.14),
        ((-15.6, 0.9, 1.5), (-18.2, 2.8, 0.5), 0.44, 0.14),
        ((-15.4, -0.2, 2.2), (-18.6, -0.6, 3.8), 0.42, 0.12),
        ((-15.2, 0.7, 2.0), (-17.8, 2.1, 3.6), 0.36, 0.10),
        ((-15.3, -1.0, 1.9), (-17.4, -2.4, 3.2), 0.34, 0.10),
        ((-14.8, 0.2, 2.6), (-16.8, 0.8, 4.4), 0.32, 0.08),
        ((-15.0, -0.3, 0.8), (-17.8, 0.4, 0.3), 0.38, 0.16),
    ]
    for a, b, r0, r1 in root_specs:
        tube(a, b, r0, C_WOOD_DARK, N=6, R=r1)
    # Jagged snapped side branches on left trunk
    for a, b, r0, r1 in [
        ((-12.2, -0.8, 1.9), (-13.0, -3.4, 2.9), 0.38, 0.12),
        ((-9.8, 0.9, 2.1), (-10.6, 3.2, 3.5), 0.34, 0.10),
        ((-7.6, -0.5, 2.4), (-8.2, -2.2, 4.1), 0.28, 0.09),
        ((-6.4, 0.8, 1.5), (-7.0, 2.6, 2.0), 0.26, 0.08),
    ]:
        tube(a, b, r0, C_WOOD_DARK, N=6, R=r1)
        tube(b, (b[0] - 0.12, b[1], b[2] + 0.06), r1 * 0.95, C_WOOD_LIGHT, N=5)
    # Snow pillows draped along left trunk & broken limbs
    boulder(-11.4, 0.1, 2.65, 2.25, 1.35, 0.92, C_SNOW, n=7)
    boulder(-7.4, -0.2, 2.55, 1.85, 1.20, 0.82, C_SNOW, n=6)

    # ---- Middle trunk section (X = -5.0 to +5.1) — clearable first! ----
    part("TreePiece_Mid", 0, p=(0.0, 0.0, 0.0))
    tube((-5.0, 0.0, 1.44), (5.1, 0.0, 1.28), 1.30, C_WOOD_DARK, N=9, R=1.10)
    tube((-5.06, 0.0, 1.44), (-4.92, 0.0, 1.44), 1.08, C_WOOD_LIGHT, N=9)
    tube((5.00, 0.0, 1.28), (5.14, 0.0, 1.28), 0.96, C_WOOD_LIGHT, N=9)
    # 5 snapped jagged pine branches jutting out to silhouette the trunk
    for a, b, r0, r1 in [
        ((-3.2, 0.7, 1.9), (-4.0, 3.6, 3.2), 0.34, 0.10),
        ((-1.4, -0.8, 1.8), (-2.2, -3.5, 2.8), 0.36, 0.11),
        ((0.4, 0.4, 2.2), (-0.4, 1.8, 4.4), 0.30, 0.09),
        ((2.2, -0.6, 2.0), (1.6, -3.2, 3.6), 0.30, 0.09),
        ((3.6, 0.8, 1.6), (3.0, 3.0, 2.4), 0.28, 0.08),
    ]:
        tube(a, b, r0, C_WOOD_DARK, N=6, R=r1)
        tube(b, (b[0] - 0.10, b[1], b[2] + 0.04), r1 * 0.95, C_WOOD_LIGHT, N=5)
    # Snow pillows hugging middle trunk
    boulder(-2.4, 0.1, 2.42, 2.15, 1.28, 0.88, C_SNOW, n=7)
    boulder(1.9, -0.1, 2.22, 2.05, 1.18, 0.82, C_SNOW, n=7)

    # ---- Right crown section (X = +5.15 to +17.4) with layered sweeping pine boughs ----
    part("TreePiece_Right", 0, p=(10.8, 0.0, 0.0))
    tube((5.15, 0.0, 1.28), (15.8, 0.0, 0.98), 1.08, C_WOOD_DARK, N=8, R=0.32)
    tube((5.10, 0.0, 1.28), (5.26, 0.0, 1.28), 0.94, C_WOOD_LIGHT, N=8)
    # 5 tiered conical evergreen bough whorls (reads unmistakably as a fallen pine!)
    tiers = [
        (6.8, 3.8, 3.4),
        (9.0, 3.4, 3.0),
        (11.4, 2.9, 2.6),
        (13.6, 2.3, 2.2),
        (15.6, 1.6, 1.7),
    ]
    for tx, r_base, length in tiers:
        tube((tx - 0.6, 0.0, 1.48), (tx + length, 0.0, 1.25), r_base * 0.82, C_FOREST, N=7, R=0.45)
        # Flared snow cap sweeping over top half of each pine whorl
        tube((tx - 0.4, 0.0, 2.05), (tx + length * 0.82, 0.0, 1.68), r_base * 0.62, C_SNOW, N=7, R=0.28)
        # Side jutting pine branch tips
        for sy in (-1, 1):
            tube((tx, sy * r_base * 0.35, 1.35), (tx - 0.9, sy * r_base * 1.15, 0.85), 0.32, C_FOREST, N=5, R=0.10)
    # Crown snow drift base anchor
    boulder(8.8, 0.0, 0.0, 3.2, 3.0, 0.95, C_SNOW, n=7)
    shift_all_to_ground()
    finish()


def build_snow_drift_track():
    """Large banked snow drift blocking a 28-stud track width."""
    begin("SnowDrift_Track", 207)
    # Overlapping faceted snow mounds spanning ~27 studs wide, sloping gently up to 6.8 tall
    boulder(-9.0, 0.0, 0.0, 5.8, 4.6, 4.4, C_SNOW, n=7)
    boulder(-2.4, 0.8, 0.0, 6.2, 5.2, 6.6, C_SNOW, n=7)
    boulder(4.6, -0.5, 0.0, 5.8, 4.8, 5.8, C_SNOW, n=7)
    boulder(10.2, 0.3, 0.0, 4.8, 4.0, 3.8, C_SNOW, n=6)
    # Exposed cool blue ice crest chunks for strong readability against white ground
    rot_box(-1.5, -1.6, 3.6, 2.4, 1.4, 2.2, C_ICE, rx=0.25, ry=-0.32, rz=0.2)
    rot_box(4.8, 1.2, 2.8, 2.0, 1.2, 1.8, C_ICE, rx=-0.22, ry=0.28, rz=-0.3)
    shift_all_to_ground()
    finish()


def build_distress_flare():
    """Road/trackside distress flare with bright glowing emissive red tip."""
    begin("DistressFlare", 208)
    # Simple tripod snow stand holding angled burning flare tube
    for ang in (0.0, 2.1, 4.2):
        beam((0.0, 0.0, 1.25), (1.15 * cos(ang), 1.15 * sin(ang), 0.0), 0.14, C_IRON, N=5)
    # Red cardboard flare cylinder
    tube((0.0, 0.0, 0.72), (0.0, 0.0, 2.95), 0.36, C_RED, N=8)
    Z(0.0, 0.0, 1.55, 0.42, 0.40, C_CREAM, N=8)
    Z(0.0, 0.0, 2.92, 0.22, 0.40, C_IRON, N=8)
    # Glowing red/gold spark tip
    ellipsoid(0.0, 0.0, 3.45, 0.48, 0.48, 0.68, C_RED_GLOW, nu=7, nv=4)
    ellipsoid(0.0, 0.0, 3.55, 0.28, 0.28, 0.44, C_FLAME_G, nu=6, nv=3)
    shift_all_to_ground()
    finish()


def build_flare_case():
    """Compact red/amber hard-shell flare supply case."""
    begin("FlareCase", 209)
    B(0.0, 0.0, 0.62, 3.2, 2.1, 1.24, C_RED, r=0.08)
    B(0.0, 0.0, 1.32, 3.3, 2.2, 0.36, C_AMBER, r=0.06)
    for sx in (-1.05, 1.05):
        B(sx, -1.12, 1.18, 0.34, 0.18, 0.42, C_IRON)
    # Bold twin angled flare stripes + spark diamond emblem on top (NO cross!)
    rot_box(-0.55, 0.0, 1.54, 0.34, 1.38, 0.12, C_CREAM, rz=0.55)
    rot_box(0.55, 0.0, 1.54, 0.34, 1.38, 0.12, C_CREAM, rz=0.55)
    rot_box(0.0, 0.0, 1.54, 0.52, 0.52, 0.14, C_RED_GLOW, rz=pi / 4)
    # Carry handle anchored into front wall with twin side posts
    for sx in (-0.52, 0.52):
        B(sx, -1.14, 0.66, 0.22, 0.26, 0.20, C_IRON)
    B(0.0, -1.24, 0.66, 1.24, 0.22, 0.20, C_IRON)
    shift_all_to_ground()
    finish()


def build_crashed_supply_drop():
    """Tilted air-dropped cargo crate with crumpled orange-white parachute & spilled box."""
    begin("CrashedSupplyDrop", 210)
    # Small snow impact crater mound (tapered faceted cylinder for guaranteed outward normals)
    Z(0.0, 0.0, 0.0, 0.72, 4.4, C_SNOW, N=7, R=3.2)
    # Main tilted heavy cargo crate half-buried in snow
    rot_box(0.0, 0.0, 2.15, 4.2, 3.8, 3.6, C_WOOD_LIGHT, rx=0.22, ry=-0.18, rz=0.32)
    rot_box(0.0, 0.0, 2.15, 4.35, 0.48, 3.75, C_RED, rx=0.22, ry=-0.18, rz=0.32)
    rot_box(0.0, 0.0, 2.15, 0.48, 3.95, 3.75, C_IRON, rx=0.22, ry=-0.18, rz=0.32)
    # Spilled smaller crate beside it
    rot_box(3.8, -1.4, 1.05, 2.1, 1.9, 1.8, C_CANVAS, rz=-0.42)
    rot_box(3.8, -1.4, 1.05, 2.22, 0.28, 1.92, C_AMBER, rz=-0.42)
    # Crumpled red/cream rescue parachute canopy draped over side + guide cords
    rot_box(-3.6, 2.0, 1.55, 4.6, 3.2, 0.42, C_RED, rx=-0.38, ry=0.35, rz=0.45)
    rot_box(-2.8, 2.8, 2.25, 3.2, 2.4, 0.36, C_CREAM, rx=-0.44, ry=0.25, rz=0.35)
    beam((-1.2, 0.8, 3.3), (-3.2, 2.0, 1.8), 0.08, C_CANVAS, N=5)
    beam((0.6, 1.2, 3.6), (-2.4, 2.6, 2.2), 0.08, C_CANVAS, N=5)
    # Blinking locator beacon on crate top
    Z(0.8, 0.4, 3.95, 0.72, 0.26, C_RED_GLOW, N=7)
    shift_all_to_ground()
    finish()


def build_signal_stop():
    """Tall railway semaphore STOP signal with red arm and glowing red lamp."""
    begin("Signal_Stop", 211)
    B(0.0, 0.0, 0.55, 2.8, 2.8, 1.1, C_STEEL)
    B(0.0, 0.0, 8.6, 1.0, 1.0, 15.2, C_IRON)
    # Red/cream hazard stripes on lower post
    for z in (2.8, 4.8):
        B(0.0, 0.0, z, 1.14, 1.14, 0.95, C_RED)
        B(0.0, 0.0, z + 0.95, 1.14, 1.14, 0.95, C_CREAM)
    # Top signal housing box
    B(0.0, -0.58, 14.8, 2.3, 1.25, 4.2, C_IRON)
    # Glowing bright red upper lamp + dimmed amber lower lamp
    tube((0.0, -1.24, 15.65), (0.0, -1.04, 15.65), 0.68, C_RED_GLOW, N=10)
    tube((0.0, -1.22, 13.85), (0.0, -1.06, 13.85), 0.54, C_IRON, N=10)
    # Wide horizontal STOP semaphore paddle extending left
    B(-3.4, -0.58, 15.4, 5.2, 0.28, 1.45, C_RED)
    B(-4.8, -0.76, 15.4, 0.72, 0.14, 1.45, C_CREAM)
    # Top weather hood
    B(0.0, -0.4, 17.05, 2.7, 2.0, 0.35, C_STEEL)
    shift_all_to_ground()
    finish()


def build_slow_spot_sign():
    """Trackside amber diamond warning sign with pure picture symbol (turtle/snail? No, classic speed bump / curve + '!'). Zero text."""
    begin("SlowSpot_Sign", 212)
    B(0.0, 0.0, 0.42, 2.2, 2.2, 0.84, C_STEEL)
    B(0.0, 0.0, 5.5, 0.85, 0.85, 9.6, C_WOOD_DARK)
    # Bold amber diamond board
    rot_box(0.0, -0.52, 9.8, 3.85, 0.32, 3.85, C_AMBER, ry=pi / 4)
    # Dark inner border ring (two stepped frames)
    rot_box(0.0, -0.68, 9.8, 3.18, 0.10, 3.18, C_IRON, ry=pi / 4)
    rot_box(0.0, -0.72, 9.8, 2.72, 0.10, 2.72, C_AMBER, ry=pi / 4)
    # Crisp 3D exclamation bar + dot (zero text!)
    B(0.0, -0.82, 10.22, 0.56, 0.16, 1.85, C_IRON)
    B(0.0, -0.82, 8.75, 0.56, 0.16, 0.56, C_IRON)
    shift_all_to_ground()
    finish()


# ---------------- C. ON-BOARD (5) ----------------

def build_snow_hopper():
    """On-board steel snow hopper filled with snow + separate leaned snow scoop shovel."""
    begin("SnowHopper", 213)
    # Heavy bolted floor frame
    B(0.0, 0.0, 0.25, 4.4, 3.2, 0.50, C_IRON)
    # Flared riveted steel bin walls
    for sy in (-1.42, 1.42):
        rot_box(0.0, sy, 1.85, 4.3, 0.26, 2.9, C_STEEL, rx=sy * 0.08)
    for sx in (-2.05, 2.05):
        rot_box(sx, 0.0, 1.85, 0.26, 3.0, 2.9, C_STEEL, ry=-sx * 0.06)
    # Bright brass top rim
    B(0.0, 0.0, 3.22, 4.68, 3.45, 0.24, C_BRASS)
    # Packed white snow mound inside hopper
    ellipsoid(-0.2, 0.0, 2.95, 1.85, 1.25, 0.72, C_SNOW, nu=8, nv=4)
    ellipsoid(0.8, 0.2, 3.05, 1.15, 0.98, 0.58, C_SNOW, nu=7, nv=3)
    # Leaning snow scoop shovel attached at right side
    tube((2.55, -0.85, 0.35), (2.25, -0.55, 4.65), 0.16, C_WOOD_LIGHT, N=6)
    rot_box(2.58, -0.92, 0.65, 1.25, 0.24, 1.35, C_RED, rx=0.22)
    B(2.22, -0.52, 4.78, 0.92, 0.20, 0.28, C_IRON)
    shift_all_to_ground()
    finish()


def build_ice_scraper():
    """Heavy long-handled train ice scraper tool resting on a small wall/floor boot."""
    begin("IceScraper", 214)
    # Grounded boot bracket
    B(0.0, 0.0, 0.18, 1.85, 1.20, 0.36, C_IRON)
    # Wide blue-steel chisel blade
    B(0.0, 0.0, 0.92, 1.65, 0.24, 1.18, C_STEEL)
    B(0.0, 0.0, 0.38, 1.72, 0.28, 0.22, C_ICE)
    # Long honey wood shaft + red D-grip handle
    Z(0.0, 0.0, 1.48, 3.75, 0.18, C_WOOD_LIGHT, N=7)
    B(0.0, 0.0, 5.32, 0.95, 0.26, 0.24, C_RED)
    shift_all_to_ground()
    finish()


def build_repair_bench():
    """Compact on-board train repair bench with red toolbox, vise, and hanging wrench."""
    begin("RepairBench", 215)
    # 4 heavy iron legs + lower shelf
    for sx in (-2.6, 2.6):
        for sy in (-1.15, 1.15):
            B(sx, sy, 1.55, 0.42, 0.42, 3.1, C_IRON)
    B(0.0, 0.0, 0.85, 5.4, 2.4, 0.28, C_WOOD_DARK)
    # Thick butcher-block worktop
    B(0.0, 0.0, 3.22, 6.0, 3.0, 0.44, C_WOOD_LIGHT)
    # Backboard tool wall with blue stripe
    B(0.0, 1.38, 4.65, 6.0, 0.26, 2.6, C_WOOD_MED)
    B(0.0, 1.22, 4.85, 5.2, 0.12, 0.45, C_STEEL)
    # Bench vise on front-left corner
    B(-2.15, -1.05, 3.72, 0.95, 0.92, 0.56, C_BLUE)
    B(-2.15, -1.55, 3.72, 1.05, 0.26, 0.56, C_STEEL)
    # Small red toolbox on right side
    B(1.75, 0.15, 3.92, 1.85, 1.12, 0.96, C_RED)
    B(1.75, 0.15, 4.52, 1.05, 0.22, 0.24, C_BRASS)
    # Brass lantern lamp on backboard
    Z(0.0, 1.05, 5.65, 0.65, 0.30, C_LANTERN, N=7)
    shift_all_to_ground()
    finish()


def build_map_table():
    """On-board route planning map table with folded route chart, track line, and compass."""
    begin("MapTable", 216)
    for sx in (-2.5, 2.5):
        for sy in (-1.45, 1.45):
            B(sx, sy, 1.5, 0.46, 0.46, 3.0, C_WOOD_DARK)
    B(0.0, 0.0, 3.12, 5.8, 3.7, 0.42, C_WOOD_MED)
    # Raised brass edge trim
    for sy in (-1.85, 1.85):
        B(0.0, sy, 3.36, 5.95, 0.20, 0.24, C_BRASS)
    for sx in (-2.9, 2.9):
        B(sx, 0.0, 3.36, 0.20, 3.85, 0.24, C_BRASS)
    # Cream route map sheet spread across top
    B(0.0, 0.0, 3.36, 5.1, 3.1, 0.10, C_CREAM)
    # Bold red railway route line across map + blue zone markers
    beam((-2.1, -0.6, 3.44), (-0.4, 0.2, 3.44), 0.10, C_RED, N=4)
    beam((-0.4, 0.2, 3.44), (1.1, -0.4, 3.44), 0.10, C_RED, N=4)
    beam((1.1, -0.4, 3.44), (2.1, 0.7, 3.44), 0.10, C_RED, N=4)
    for px, py in [(-2.0, -0.6), (-0.4, 0.2), (1.1, -0.4), (2.0, 0.7)]:
        Z(px, py, 3.42, 0.18, 0.22, C_BLUE, N=6)
    # Brass compass paperweight
    Z(1.95, -1.05, 3.40, 0.24, 0.46, C_BRASS, N=8)
    shift_all_to_ground()
    finish()


def build_storm_gauge():
    """Wall/console brass storm proximity dial with separate rotating `Needle` node."""
    begin("StormGauge", 217)
    # Heavy wall-mount brass housing cylinder (front faces -Y)
    tube((0.0, 0.0, 0.0), (0.0, -0.62, 0.0), 1.85, C_BRASS, N=12)
    tube((0.0, -0.62, 0.0), (0.0, -0.78, 0.0), 1.98, C_IRON, N=12)
    # Bright cream dial face
    tube((0.0, -0.66, 0.0), (0.0, -0.58, 0.0), 1.56, C_CREAM, N=12)
    # Color danger arc blocks: green (far), amber (close), red (inside storm!)
    for deg, col in [(-65, C_FOREST), (-32, C_FOREST), (0, C_AMBER), (32, C_AMBER), (65, C_RED), (95, C_RED)]:
        rad = math.radians(deg)
        x = 1.24 * sin(rad)
        z = 1.24 * cos(rad)
        rot_box(x, -0.72, z, 0.34, 0.12, 0.44, col, ry=rad)
    # Mounting flange plate at bottom/back
    B(0.0, 0.18, 0.0, 2.6, 0.36, 2.6, C_IRON)

    # Separate named rotating Needle node pivoted right at dial center (0, -0.78, 0)
    part("Needle", 0, p=(0.0, -0.78, 0.0))
    Z(0.0, -0.78, -0.05, 0.12, 0.24, C_IRON, N=7)
    rot_box(0.0, -0.82, 0.56, 0.20, 0.10, 1.32, C_RED, ry=0.0)
    tube((0.0, -0.84, 0.0), (0.0, -0.74, 0.0), 0.24, C_BRASS, N=7)
    finish()


if __name__ == "__main__":
    build_supply_sack_line()
    build_crate_chute()
    build_track_switch_lever()
    build_track_switch_sign()
    build_fallen_tree_track()
    build_snow_drift_track()
    build_distress_flare()
    build_flare_case()
    build_crashed_supply_drop()
    build_signal_stop()
    build_slow_spot_sign()
    build_snow_hopper()
    build_ice_scraper()
    build_repair_bench()
    build_map_table()
    build_storm_gauge()
