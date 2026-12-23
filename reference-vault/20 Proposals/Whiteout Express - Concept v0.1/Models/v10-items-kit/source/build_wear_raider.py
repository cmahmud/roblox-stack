"""Build remaining 13 train wear parts + RaiderSnowmobile for v10-items-kit."""
import math
from math import cos, pi, sin
from kitlib import (
    A, B, Z, beam, begin, boulder, ellipsoid, finish, part, poly_prism,
    ring_torus, rot_box, shift_all_to_ground, tube,
    C_AMBER, C_BLUE, C_BRASS, C_CANVAS, C_COAL, C_CREAM, C_FLAME_G, C_FLAME_O,
    C_FOREST, C_GLASS, C_GLASS_WARM, C_ICE, C_IRON, C_LANTERN, C_ORE, C_RED,
    C_RED_GLOW, C_RUST, C_SNOW, C_STEEL, C_WOOD_DARK, C_WOOD_LIGHT, C_WOOD_MED,
)


# ---------------- D. TRAIN WEAR PARTS (13 remaining) ----------------
# Real measured train openings (from v4-raised/exports/*.glb & v5-garage/exports/GarageCar.glb):
#   Side window:   3.20 wide x 4.20 high  (glass plane |Y| = 9.34, center Z = 11.20)
#   Wall exterior: |Y| = 10.05 (trim/sill out to |Y| = 10.52)
#   End door:      4.97 wide x 8.07 high  (Door-1/Door1, Z = 5.51..13.58)
#   Side/Slide dr: 4.95 x 8.06 / 5.50 x 8.08
#   Marker lamp:   1.08 x 1.08 x 1.52 (lens 0.78 x 0.78 x 1.00)
#   Boiler barrel: radius ~5.41 along X (4.00..28.70)
#   Roof arch:     Z = 18.48 at Y=0, 18.22 at Y=4, 17.73 at Y=8

def build_window_broken():
    """Broken side window (3.20 x 4.20) — jagged glass shards clinging to frame rim."""
    begin("Window_Broken", 302)
    B(0.0, 0.0, 2.04, 3.24, 0.18, 0.16, C_IRON)
    B(0.0, 0.0, -2.04, 3.24, 0.18, 0.16, C_IRON)
    B(-1.54, 0.0, 0.0, 0.16, 0.18, 4.24, C_IRON)
    B(1.54, 0.0, 0.0, 0.16, 0.18, 4.24, C_IRON)
    # Jagged leftover translucent glass triangles around edges (big hollow hole in middle!)
    poly_prism([(-1.48, 1.96), (-0.30, 1.96), (-0.88, 0.85), (-1.48, 0.42)], -0.05, 0.05, C_GLASS, plane="xz")
    poly_prism([(1.48, 1.96), (0.45, 1.96), (1.05, 0.72), (1.48, 0.25)], -0.05, 0.05, C_GLASS, plane="xz")
    poly_prism([(-1.48, -1.96), (-0.18, -1.96), (-0.62, -0.78), (-1.48, -1.02)], -0.05, 0.05, C_GLASS, plane="xz")
    poly_prism([(1.48, -1.96), (0.35, -1.96), (0.95, -0.82), (1.48, -0.65)], -0.05, 0.05, C_GLASS, plane="xz")
    shift_all_to_ground() if False else None
    finish()


def build_window_boarded():
    """Boarded-up side window overlay covering the FULL 4.20 glass height (Z = -2.18 to +2.18)
    with 5 uneven planks, small realistic gaps, angled brace, and nail heads.
    """
    begin("Window_Boarded", 303)
    planks = [
        # (z, width, height, x_off, tilt_y, y_off, color)
        (1.82, 4.18, 0.78, -0.08, 0.04, -0.14, C_WOOD_LIGHT),
        (0.92, 3.92, 0.72, 0.14, -0.05, -0.17, C_WOOD_MED),
        (0.02, 4.28, 0.80, -0.05, 0.03, -0.15, C_WOOD_LIGHT),
        (-0.90, 4.02, 0.70, 0.10, -0.04, -0.17, C_WOOD_DARK),
        (-1.80, 4.22, 0.78, -0.06, 0.02, -0.14, C_WOOD_MED),
    ]
    for z, w, h, xo, ry, yo, c in planks:
        rot_box(xo, yo, z, w, 0.24, h, c, ry=ry)
        for sx in (-1.62, 1.62):
            Z(xo + sx, yo - 0.14, z, 0.14, 0.09, C_IRON, N=5)
    # Full-height diagonal brace board nailed across the front
    rot_box(0.0, -0.34, 0.0, 4.95, 0.20, 0.68, C_WOOD_DARK, ry=0.76)
    for px, pz in [(-1.35, 1.48), (0.0, 0.0), (1.35, -1.48)]:
        Z(px, -0.46, pz, 0.12, 0.10, C_BRASS, N=5)
    finish()


def build_window_shutter():
    """Reinforced storm shutter frame for 3.20 x 4.20 window with hinged `Shutter_L` & `Shutter_R` leaves."""
    begin("Window_Shutter", 304)
    # Heavy outer steel mounting frame flush with exterior wall face (Y = 0)
    B(0.0, -0.14, 2.26, 4.04, 0.28, 0.36, C_IRON)
    B(0.0, -0.14, -2.26, 4.04, 0.28, 0.36, C_IRON)
    B(-1.86, -0.14, 0.0, 0.34, 0.28, 4.86, C_IRON)
    B(1.86, -0.14, 0.0, 0.34, 0.28, 4.86, C_IRON)

    # Left hinged shutter leaf, pivot at (-1.78, -0.24, 0.0)
    part("Shutter_L", 0, p=(-1.78, -0.24, 0.0))
    B(-0.92, -0.28, 0.0, 1.72, 0.20, 4.24, C_STEEL)
    for sz in (-1.45, 0.0, 1.45):
        B(-0.92, -0.40, sz, 1.62, 0.10, 0.28, C_IRON)
    B(-1.78, -0.28, 1.35, 0.28, 0.32, 0.42, C_BRASS)
    B(-1.78, -0.28, -1.35, 0.28, 0.32, 0.42, C_BRASS)
    # Handle pull
    B(-0.26, -0.44, 0.0, 0.16, 0.18, 0.72, C_BRASS)

    # Right hinged shutter leaf, pivot at (+1.78, -0.24, 0.0)
    part("Shutter_R", 0, p=(1.78, -0.24, 0.0))
    B(0.92, -0.28, 0.0, 1.72, 0.20, 4.24, C_STEEL)
    for sz in (-1.45, 0.0, 1.45):
        B(0.92, -0.40, sz, 1.62, 0.10, 0.28, C_IRON)
    B(1.78, -0.28, 1.35, 0.28, 0.32, 0.42, C_BRASS)
    B(1.78, -0.28, -1.35, 0.28, 0.32, 0.42, C_BRASS)
    B(0.26, -0.44, 0.0, 0.16, 0.18, 0.72, C_BRASS)
    finish()


def build_door_reinforced():
    """Reinforced steel & oak replacement overlay for train doors (measured 4.97 x 8.07, origin bottom center)."""
    begin("Door_Reinforced", 305)
    # Heavy outer armored door slab (5.00 x 8.08)
    B(0.0, 0.0, 4.04, 5.00, 0.42, 8.08, C_WOOD_DARK)
    # Lower bolted steel armor plate
    B(0.0, -0.26, 2.05, 4.65, 0.16, 3.65, C_STEEL)
    # Crossed iron reinforcement bars
    for sz in (0.65, 3.72, 7.35):
        B(0.0, -0.32, sz, 4.86, 0.18, 0.38, C_IRON)
    # Upper armored viewport frame with translucent glass
    B(0.0, -0.24, 5.65, 2.95, 0.16, 2.35, C_IRON)
    B(0.0, -0.18, 5.65, 2.45, 0.12, 1.85, C_GLASS)
    # Two vertical steel window guard bars
    for sx in (-0.55, 0.55):
        B(sx, -0.34, 5.65, 0.14, 0.14, 2.05, C_IRON)
    # Brass rivets along armor plate + heavy locking bar handle
    for sx in (-2.0, 0.0, 2.0):
        Z(sx, -0.36, 0.65, 0.16, 0.10, C_BRASS, N=5)
        Z(sx, -0.36, 3.72, 0.16, 0.10, C_BRASS, N=5)
    B(1.75, -0.44, 3.85, 0.44, 0.28, 1.45, C_BRASS)
    finish()


def build_roof_patch_a():
    """Small riveted steel roof patch gently curved to sit flush on train roof crown (Z=0 underside)."""
    begin("RoofPatch_A", 306)
    # Arched plate across Y (-2.4 to +2.4), matching measured roof drop ~0.26 across 4 studs
    B(0.0, 0.0, 0.14, 5.4, 2.4, 0.28, C_STEEL)
    rot_box(0.0, -1.7, 0.04, 5.4, 1.4, 0.26, C_RUST, rx=0.10)
    rot_box(0.0, 1.7, 0.04, 5.4, 1.4, 0.26, C_RUST, rx=-0.10)
    # Raised seam rib + corner brass rivets
    B(0.0, 0.0, 0.30, 5.2, 0.32, 0.16, C_IRON)
    for sx in (-2.2, 2.2):
        for sy in (-0.95, 0.95):
            Z(sx, sy, 0.26, 0.14, 0.12, C_BRASS, N=6)
    finish()


def build_roof_patch_b():
    """Larger twin-plate emergency roof patch with wood battens and steel tar strap."""
    begin("RoofPatch_B", 307)
    B(0.0, 0.0, 0.14, 7.6, 3.4, 0.28, C_RUST)
    rot_box(0.0, -2.5, 0.02, 7.6, 2.0, 0.26, C_STEEL, rx=0.11)
    rot_box(0.0, 2.5, 0.02, 7.6, 2.0, 0.26, C_STEEL, rx=-0.11)
    # Overlapping timber & iron cross battens
    for sx in (-2.4, 0.0, 2.4):
        B(sx, 0.0, 0.32, 0.56, 5.2, 0.18, C_WOOD_MED)
    finish()


def build_wall_patch():
    """Quick scrap wall patch overlay for car exterior wall (back at Y = 0 facing -Y)."""
    begin("WallPatch", 308)
    rot_box(0.0, -0.14, 0.0, 4.2, 0.22, 2.9, C_RUST, ry=0.04)
    rot_box(0.4, -0.26, -0.35, 2.4, 0.16, 1.45, C_STEEL, ry=-0.14)
    for sx in (-1.75, 1.75):
        for sz in (-1.15, 1.15):
            Z(sx, -0.26, sz, 0.14, 0.11, C_BRASS, N=5)
    finish()


def build_wall_plating():
    """Heavy reinforced exterior armor plating panel (fits between car side windows ~4.8 x 5.2)."""
    begin("WallPlating", 309)
    B(0.0, -0.18, 0.0, 4.6, 0.32, 5.2, C_STEEL)
    # Horizontal stiffener ribs
    for sz in (-1.85, 0.0, 1.85):
        B(0.0, -0.38, sz, 4.4, 0.18, 0.42, C_IRON)
    # Brass corner armor bolts
    for sx in (-1.95, 1.95):
        for sz in (-2.15, 2.15):
            Z(sx, -0.34, sz, 0.16, 0.13, C_BRASS, N=6)
    finish()


def build_pipe_leak_joint():
    """Cracked steam pipe joint for boiler/underframe with glowing orange heat seam & ice drip."""
    begin("PipeLeak_Joint", 310)
    tube((-2.2, 0.0, 0.0), (2.2, 0.0, 0.0), 0.56, C_IRON, N=10)
    # Bulged split collar flanges showing glowing seam leak
    tube((-0.42, 0.0, 0.0), (-0.10, 0.0, 0.0), 0.82, C_RUST, N=10)
    tube((0.10, 0.0, 0.0), (0.42, 0.0, 0.0), 0.82, C_RUST, N=10)
    # Glowing crack ring visible between flanges
    tube((-0.12, 0.0, 0.0), (0.12, 0.0, 0.0), 0.66, C_FLAME_O, N=10)
    # Small puff markers (visual steam clue cones)
    ellipsoid(0.0, -0.82, 0.48, 0.42, 0.36, 0.36, C_CREAM, nu=7, nv=4)
    ellipsoid(0.28, -1.12, 0.96, 0.32, 0.28, 0.28, C_SNOW, nu=6, nv=3)
    finish()


def build_pipe_patched():
    """Repaired steam pipe joint clamped with brass band & twin steel bolts."""
    begin("Pipe_Patched", 311)
    tube((-2.2, 0.0, 0.0), (2.2, 0.0, 0.0), 0.56, C_STEEL, N=10)
    # Heavy bolted brass repair clamp sleeve
    tube((-0.78, 0.0, 0.0), (0.78, 0.0, 0.0), 0.78, C_BRASS, N=10)
    for sx in (-0.52, 0.52):
        tube((sx - 0.12, 0.0, 0.0), (sx + 0.12, 0.0, 0.0), 0.86, C_IRON, N=10)
    B(0.0, -0.82, 0.0, 1.48, 0.36, 0.48, C_IRON)
    finish()


def build_lamp_broken():
    """Broken marker/exterior lamp sized to measured train Marker* nodes (~1.08 x 1.08 x 1.52)."""
    begin("Lamp_Broken", 312)
    B(0.0, 0.0, 0.14, 1.12, 1.12, 0.28, C_IRON)
    B(0.0, 0.0, 1.38, 1.12, 1.12, 0.28, C_IRON)
    # Corner frame cage bars (one slightly bent!)
    for sx in (-0.46, 0.46):
        for sy in (-0.46, 0.46):
            tx = sx * (1.28 if (sx > 0 and sy < 0) else 1.0)
            tube((sx, sy, 0.26), (tx, sy, 1.28), 0.08, C_IRON, N=5)
    # Dim shattered glass shards inside instead of glowing core
    poly_prism([(-0.36, 0.28), (0.24, 0.28), (-0.12, 0.92)], -0.32, -0.22, C_GLASS, plane="xz")
    poly_prism([(0.36, 1.24), (-0.16, 1.24), (0.22, 0.72)], -0.32, -0.22, C_GLASS, plane="xz")
    # Dark unlit filament bulb stub
    Z(0.0, 0.0, 0.28, 0.46, 0.18, C_RUST, N=6)
    finish()


def build_ice_crust_window():
    """Translucent blue frost & icicle crust framing a 3.20 x 4.20 train side window."""
    begin("IceCrust_Window", 313)
    # Thick upper icicle curtain along top sill (Z = +2.10)
    B(0.0, -0.18, 2.08, 3.55, 0.42, 0.36, C_SNOW)
    for x, ln in [(-1.35, -1.25), (-0.75, -0.88), (-0.18, -1.45), (0.48, -0.95), (1.02, -1.32), (1.42, -0.78)]:
        Z(x, -0.24, 2.04, ln, 0.18, C_ICE, N=5, R=0.02)
    # Bottom snow drift lip across window sill (Z = -2.10)
    B(0.0, -0.22, -2.06, 3.62, 0.56, 0.38, C_SNOW)
    poly_prism([(-1.60, -1.96), (-0.42, -1.96), (-1.60, -0.62)], -0.26, -0.04, C_ICE, plane="xz")
    poly_prism([(1.60, -1.96), (0.58, -1.96), (1.60, -0.82)], -0.26, -0.04, C_ICE, plane="xz")
    finish()


def build_ice_crust_valve():
    """Frozen brass valve encased in chunky blue ice & snow collar."""
    begin("IceCrust_Valve", 314)
    # Short backing pipe + red/brass valve wheel
    tube((-1.15, 0.0, 0.0), (1.15, 0.0, 0.0), 0.38, C_STEEL, N=8)
    Z(0.0, 0.0, 0.30, 0.56, 0.16, C_BRASS, N=6)
    ring_torus(0.0, 0.0, 0.90, 0.58, 0.12, C_RED, n_maj=8, n_min=4, axis="z")
    # Translucent crystalline ice block encasing the valve & wheel
    boulder(0.0, 0.0, -0.35, 0.92, 0.88, 1.55, C_ICE, n=6)
    Z(0.45, -0.35, 0.42, -1.15, 0.18, C_ICE, N=5, R=0.02)
    Z(-0.42, -0.28, 0.50, -0.95, 0.16, C_ICE, N=5, R=0.02)
    ellipsoid(0.0, 0.0, 1.12, 0.56, 0.52, 0.28, C_SNOW, nu=7, nv=3)
    finish()


# ---------------- E. RAIDER SNOWMOBILE ----------------

def _curved_tube(pts, r, c, N=8):
    """Chain smooth tubular segments along a polyline (for curved roll cage, skis, exhaust)."""
    for a, b in zip(pts[:-1], pts[1:]):
        tube(a, b, r, c, N=N)


def build_raider_snowmobile():
    """Heavy scrap-built enemy Raider Snowmobile (~3,400-4,500 tris, < 6,000 budget).
    Bigger and meaner than player v3 Snowmobile_Red.glb, still crisp and kid-friendly.
    Uses dark forged iron/steel as the main shell with rust strictly as bolted scrap panels & edges.
    Separate nodes: Ski_L, Ski_R, Track.
    """
    begin("RaiderSnowmobile", 401)
    # ---- 1. Main Armored Chassis Tunnel & Footboards (X forward = -X) ----
    B(0.35, 0.0, 1.82, 9.6, 2.72, 0.86, C_IRON, r=0.05)
    # Beveled steel side armor skirts with bolted rust trim edges
    for sy in (-1, 1):
        B(0.85, sy * 1.48, 1.56, 7.6, 0.34, 0.42, C_STEEL)
        B(0.85, sy * 1.66, 1.56, 7.2, 0.08, 0.16, C_RUST)  # rusted edge strip
        # Footboard grip ribs
        for fx in (-1.2, -0.2, 0.8, 1.8, 2.8):
            B(fx, sy * 1.48, 1.80, 0.24, 0.28, 0.10, C_COAL)
        # Heavy bolted side gusset brackets
        for gx in (-2.0, 1.0, 3.6):
            Z(gx, sy * 1.58, 1.56, 0.12, 0.10, C_BRASS, N=6)

    # ---- 2. Sculpted Patched Hood (dark iron core + riveted steel/rust scrap patches) ----
    # Main sloped nose & hood cowling
    B(-2.75, 0.0, 2.48, 3.4, 2.68, 1.18, C_IRON, r=0.08)
    rot_box(-3.65, 0.0, 2.38, 2.4, 2.46, 1.12, C_IRON, ry=0.34)
    rot_box(-2.45, 0.0, 3.06, 2.6, 2.32, 0.56, C_STEEL, ry=0.14)
    # Asymmetric bolted scrap patch plates (rust used as panels, NOT wood-like whole hood!)
    rot_box(-3.15, -0.68, 2.98, 1.38, 1.02, 0.14, C_RUST, ry=0.22, rz=0.08)
    rot_box(-2.05, 0.72, 3.16, 1.24, 0.88, 0.14, C_RUST, ry=0.12, rz=-0.10)
    rot_box(-3.35, 1.28, 2.45, 1.55, 0.14, 0.72, C_RUST, ry=0.20)
    rot_box(-2.55, -1.36, 2.48, 1.42, 0.14, 0.68, C_STEEL, ry=0.10)
    # Visible brass rivets around hood patches
    for rx, ry, rz in [
        (-3.65, -1.05, 3.06), (-2.65, -1.05, 2.94), (-3.65, -0.32, 3.06), (-2.65, -0.32, 2.94),
        (-2.55, 0.36, 3.22), (-1.55, 0.36, 3.16), (-2.55, 1.05, 3.22), (-1.55, 1.05, 3.16),
    ]:
        Z(rx, ry, rz, 0.14, 0.08, C_BRASS, N=5)
    # Exposed engine radiator louvers on hood front
    for gz in (2.06, 2.28, 2.50):
        B(-4.58, 0.0, gz, 0.24, 1.72, 0.12, C_STEEL)
    # Air intake scoop on hood crown
    B(-2.85, 0.0, 3.40, 1.22, 0.84, 0.42, C_IRON, r=0.04)
    B(-3.48, 0.0, 3.40, 0.10, 0.68, 0.28, C_RED_GLOW)

    # ---- 3. Mean Ram Bumper / Snowplow Wedge with Bolted Steel Teeth ----
    rot_box(-4.95, 0.0, 1.62, 0.82, 3.55, 1.56, C_STEEL, ry=-0.46)
    # Diagonal welded V-plow cheeks
    for sy in (-1, 1):
        rot_box(-5.25, sy * 1.12, 1.48, 0.56, 1.55, 1.38, C_IRON, ry=-0.42, rz=sy * 0.28)
        rot_box(-5.32, sy * 1.12, 1.48, 0.58, 1.55, 0.18, C_RUST, ry=-0.42, rz=sy * 0.28)
    # 5 chunky bolted ram teeth along lower plow blade
    for ty in (-1.36, -0.68, 0.0, 0.68, 1.36):
        tube((-5.35, ty, 1.18), (-6.35, ty, 1.02), 0.22, C_STEEL, N=6, R=0.04)
        tube((-5.28, ty, 1.18), (-5.42, ty, 1.18), 0.28, C_IRON, N=6)
    # Heavy push-bar struts tying plow to chassis
    for sy in (-1.15, 1.15):
        beam((-4.1, sy, 1.85), (-5.1, sy, 1.35), 0.18, C_IRON, N=6)

    # ---- 4. Scrap-Mesh Windscreen (angled frame + translucent tint + wire mesh bars) ----
    # Side & top frame rails
    wpts_l = [(-2.35, -1.24, 3.25), (-1.72, -1.16, 4.65)]
    wpts_r = [(-2.35, 1.24, 3.25), (-1.72, 1.16, 4.65)]
    _curved_tube(wpts_l, 0.11, C_IRON, N=6)
    _curved_tube(wpts_r, 0.11, C_IRON, N=6)
    tube((-1.72, -1.16, 4.65), (-1.72, 1.16, 4.65), 0.11, C_IRON, N=6)
    tube((-2.35, -1.24, 3.25), (-2.35, 1.24, 3.25), 0.11, C_RUST, N=6)
    # Angled translucent armored tint panel
    rot_box(-2.04, 0.0, 3.95, 0.06, 2.30, 1.44, C_GLASS, ry=0.42)
    # Crisp scrap wire-mesh grid bars over glass
    for wy in (-0.75, -0.25, 0.25, 0.75):
        tube((-2.32, wy, 3.28), (-1.74, wy, 4.62), 0.04, C_STEEL, N=4)
    for t in (0.28, 0.56, 0.80):
        px = -2.35 + t * 0.63
        pz = 3.25 + t * 1.40
        tube((px, -1.20, pz), (px, 1.20, pz), 0.04, C_STEEL, N=4)

    # ---- 5. Handlebars, Steering Column & Controls ----
    tube((-1.82, 0.0, 2.95), (-1.38, 0.0, 3.92), 0.18, C_IRON, N=7)
    Z(-1.82, 0.0, 2.88, 0.34, 0.28, C_COAL, N=7)
    # Swept handlebar cross-tube
    _curved_tube([
        (-1.02, -1.38, 4.02),
        (-1.26, -0.78, 4.08),
        (-1.38, 0.0, 3.96),
        (-1.26, 0.78, 4.08),
        (-1.02, 1.38, 4.02),
    ], 0.11, C_STEEL, N=6)
    for sy in (-1, 1):
        tube((-1.22, sy * 0.88, 4.06), (-0.98, sy * 1.44, 4.00), 0.15, C_RED, N=6)
        # Hand guards (rusty scrap knuckle shields)
        rot_box(-1.24, sy * 1.24, 4.08, 0.12, 0.42, 0.34, C_RUST, rz=sy * 0.25)

    # ---- 6. Two Tandem Padded Seats, Grab Rails & Rear Rack ----
    # Driver seat (slightly lower, ribbed leather cushion)
    B(-0.08, 0.0, 2.52, 2.15, 1.98, 0.62, C_COAL, r=0.06)
    for sx in (-0.75, -0.25, 0.25):
        B(sx, 0.0, 2.84, 0.38, 1.84, 0.14, C_WOOD_DARK, r=0.03)
    # Passenger seat (elevated slightly higher for raider lookout)
    B(2.38, 0.0, 2.82, 2.10, 2.04, 0.78, C_COAL, r=0.06)
    for sx in (1.72, 2.22, 2.72):
        B(sx, 0.0, 3.22, 0.38, 1.88, 0.14, C_WOOD_DARK, r=0.03)
    # Bolted armored backrest with rust edge trim
    B(3.54, 0.0, 3.48, 0.36, 2.18, 1.28, C_IRON, r=0.04)
    B(3.40, 0.0, 3.55, 0.16, 1.88, 0.92, C_WOOD_DARK, r=0.04)
    B(3.54, 0.0, 4.14, 0.42, 2.26, 0.14, C_RUST)
    # Rear rack + strapped red scrap fuel drum
    B(4.45, 0.0, 2.22, 1.65, 2.48, 0.22, C_STEEL)
    tube((4.48, -0.96, 2.98), (4.48, 0.96, 2.98), 0.72, C_RED, N=10)
    for sy in (-0.52, 0.52):
        tube((4.48, sy - 0.08, 2.98), (4.48, sy + 0.08, 2.98), 0.76, C_IRON, N=10)
    # Glowing red rear brake bars
    for sy in (-0.88, 0.88):
        B(5.26, sy, 2.24, 0.18, 0.46, 0.28, C_RED_GLOW)

    # ---- 7. Curved Tubular Roll-Cage Bars (smooth multi-segment arcs!) ----
    for sy in (-1, 1):
        cage = [
            (-3.45, sy * 1.38, 2.02),
            (-2.85, sy * 1.42, 2.98),
            (-1.95, sy * 1.42, 3.68),
            (-0.75, sy * 1.42, 3.92),
            (0.95, sy * 1.42, 3.82),
            (2.55, sy * 1.40, 3.62),
            (3.68, sy * 1.36, 3.12),
            (4.35, sy * 1.32, 2.24),
        ]
        _curved_tube(cage, 0.14, C_STEEL, N=7)
        # Mid vertical stanchions down to footboards
        tube((-0.75, sy * 1.42, 3.92), (-0.75, sy * 1.46, 1.72), 0.11, C_IRON, N=6)
        tube((2.55, sy * 1.40, 3.62), (2.55, sy * 1.46, 1.72), 0.11, C_IRON, N=6)
        # Rear passenger side grab handles
        _curved_tube([
            (1.62, sy * 1.18, 2.98),
            (1.62, sy * 1.24, 3.42),
            (3.25, sy * 1.24, 3.42),
            (3.25, sy * 1.18, 2.98),
        ], 0.08, C_BRASS, N=5)

    # ---- 8. Curved Exhaust Stack with Heat Shield & Flap Cap ----
    ex_pts = [
        (-2.15, 1.15, 2.55),
        (-1.82, 1.42, 2.75),
        (-1.62, 1.56, 3.35),
        (-1.48, 1.58, 4.45),
        (-1.26, 1.58, 5.25),
        (-0.88, 1.58, 5.56),
    ]
    _curved_tube(ex_pts, 0.22, C_IRON, N=8)
    # Perforated heat shield sleeve
    tube((-1.58, 1.57, 3.45), (-1.42, 1.58, 4.65), 0.30, C_STEEL, N=8)
    # Rusted tip ring + angled rain cap
    tube((-1.02, 1.58, 5.45), (-0.82, 1.58, 5.62), 0.25, C_RUST, N=8)
    rot_box(-0.78, 1.58, 5.76, 0.56, 0.52, 0.08, C_IRON, ry=-0.42)

    # ---- 9. Mounted Expedition Lanterns (warm amber front + glowing red side accents) ----
    for sy in (-1, 1):
        # Bracket mounting lantern off nose cage
        beam((-3.68, sy * 1.18, 2.68), (-3.85, sy * 1.48, 2.92), 0.08, C_IRON, N=5)
        Z(-3.85, sy * 1.48, 2.52, 0.16, 0.30, C_IRON, N=8)
        Z(-3.85, sy * 1.48, 2.66, 0.68, 0.22, C_FLAME_O, N=8)
        Z(-3.85, sy * 1.48, 3.32, 0.20, 0.34, C_RUST, N=8, R=0.14)
        # Brass cage bars
        for ang in (0.0, 2.1, 4.2):
            px = -3.85 + 0.26 * cos(ang)
            py = sy * 1.48 + 0.26 * sin(ang)
            tube((px, py, 2.66), (px, py, 3.34), 0.035, C_BRASS, N=4)

    # ---- 10. Twin Tall Flag Masts with Naturally Hanging, Rippled Red Scarf Flags ----
    for sy, h_flag, wave_phase in [(-1.02, 7.6, 0.0), (1.02, 6.8, 1.2)]:
        mast = [
            (3.75, sy, 2.28),
            (3.92, sy, 3.85),
            (4.12, sy, 5.45),
            (4.32, sy, h_flag),
        ]
        _curved_tube(mast, 0.085, C_IRON, N=6)
        Z(4.32, sy, h_flag - 0.04, 0.24, 0.14, C_BRASS, N=6)
        # Hanging multi-segment scarf ribbon draping gracefully backward and downward!
        segs = 6
        prev_x, prev_y, prev_z = 4.30, sy, h_flag - 0.18
        for i in range(segs):
            t = (i + 1) / segs
            nx = prev_x + 0.56 - t * 0.12
            ny = sy + 0.18 * sin(t * 4.2 + wave_phase)
            nz = prev_z - 0.34 - 0.24 * t  # natural gravity droop!
            h_seg = 0.78 * (1.0 - 0.48 * t)  # tapers toward tattered tip
            rot_box(
                (prev_x + nx) / 2.0,
                (prev_y + ny) / 2.0,
                (prev_z + nz) / 2.0 - h_seg * 0.32,
                0.68,
                0.08,
                h_seg,
                C_RED if i < 4 else C_RUST,
                rx=0.14 * sin(t * 3.8 + wave_phase),
                ry=0.45 + 0.22 * t,
                rz=0.22 * cos(t * 3.2 + wave_phase),
            )
            prev_x, prev_y, prev_z = nx, ny, nz

    # ---- 11. Separate Ski_L & Ski_R Nodes (curled tips, coil springs, A-arms, steel runners) ----
    for sname, sy in [("Ski_L", -1.62), ("Ski_R", 1.62)]:
        part(sname, 0, p=(-3.25, sy, 1.35))
        # Suspension wishbone A-arms tying chassis to ski spindle
        beam((-2.55, sy * 0.62, 1.72), (-3.25, sy, 0.68), 0.14, C_STEEL, N=6)
        beam((-3.75, sy * 0.62, 1.72), (-3.25, sy, 0.68), 0.14, C_STEEL, N=6)
        # Main strut + coiled red shock spring rings
        tube((-3.25, sy, 1.95), (-3.25, sy, 0.26), 0.16, C_IRON, N=7)
        for sz in (0.72, 0.96, 1.20, 1.44):
            ring_torus(-3.25, sy, sz, 0.24, 0.06, C_RED, n_maj=8, n_min=4, axis="z")
        # Wide flat ski deck + underside steel wear runner
        B(-3.05, sy, 0.18, 4.45, 0.86, 0.24, C_IRON)
        B(-3.05, sy, 0.04, 4.25, 0.26, 0.10, C_STEEL)
        # Smooth multi-segment curled ski tip sweeping gracefully upward
        tip = [
            (-5.18, sy, 0.20),
            (-5.78, sy, 0.36),
            (-6.28, sy, 0.72),
            (-6.58, sy, 1.24),
            (-6.62, sy, 1.68),
        ]
        for a, b in zip(tip[:-1], tip[1:]):
            mx, my, mz = (a[0] + b[0]) / 2, sy, (a[2] + b[2]) / 2
            dx, dz = b[0] - a[0], b[2] - a[2]
            ln = math.hypot(dx, dz)
            # In right-handed coords, +X rotated by +ry goes to (cos(ry), 0, -sin(ry));
            # so vector (dx, 0, dz) has pitch ry = atan2(-dz, dx).
            ang = math.atan2(-dz, dx)
            rot_box(mx, my, mz, ln + 0.14, 0.86, 0.24, C_IRON, ry=ang)
        # Bolted rust bumper edge & red tip fin
        rot_box(-6.62, sy, 1.68, 0.32, 0.76, 0.30, C_RED, ry=-0.95)
        B(-2.95, sy, 0.34, 2.25, 0.44, 0.16, C_RUST)

    # ---- 12. Separate Track Node (continuous belt, grouser cleats, slide rails, 10 spoked wheels) ----
    part("Track", 0, p=(1.15, 0.0, 0.86))
    # Inner chassis slide rails
    for sy in (-0.82, 0.82):
        B(1.15, sy, 0.74, 5.8, 0.22, 0.86, C_STEEL)
    # Looped rubber track belt (top, bottom, front & rear curved drums)
    B(1.15, 0.0, 0.16, 6.25, 2.22, 0.22, C_COAL)
    B(1.15, 0.0, 1.38, 6.25, 2.22, 0.22, C_COAL)
    for rx in (-1.92, 4.22):
        tube((rx, -1.11, 0.77), (rx, 1.11, 0.77), 0.72, C_COAL, N=10)
    # Raised grouser cleats all around track loop
    for cx in (-1.6, -0.8, 0.0, 0.8, 1.6, 2.4, 3.2, 4.0):
        B(cx, 0.0, 0.05, 0.24, 2.28, 0.12, C_IRON)
        B(cx, 0.0, 1.49, 0.24, 2.28, 0.12, C_IRON)
    # 10 detailed spoked bogie wheels (5 per side) with steel rims, rust hubs & brass axle caps
    for sy in (-1.12, 1.12):
        out_s = 1 if sy > 0 else -1
        for wx in (-1.55, -0.20, 1.15, 2.50, 3.85):
            tube((wx, sy - 0.12, 0.74), (wx, sy + 0.12, 0.74), 0.54, C_IRON, N=10)
            tube((wx, sy - 0.14, 0.74), (wx, sy + 0.14, 0.74), 0.36, C_RUST, N=8)
            tube((wx, sy + out_s * 0.12, 0.74), (wx, sy + out_s * 0.20, 0.74), 0.16, C_BRASS, N=6)
    shift_all_to_ground()
    finish()


if __name__ == "__main__":
    build_window_broken()
    build_window_boarded()
    build_window_shutter()
    build_door_reinforced()
    build_roof_patch_a()
    build_roof_patch_b()
    build_wall_patch()
    build_wall_plating()
    build_pipe_leak_joint()
    build_pipe_patched()
    build_lamp_broken()
    build_ice_crust_window()
    build_ice_crust_valve()
    build_raider_snowmobile()
