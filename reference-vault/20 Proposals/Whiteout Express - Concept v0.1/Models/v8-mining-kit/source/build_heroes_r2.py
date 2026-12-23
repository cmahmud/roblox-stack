"""Round 2 hero rebuild: Smelter (stepped brick + furnace wing + corbelled stacks + ladle/pipes),
OreCrane (bigger cab + crisp lattice boom + ladder + counterweight), HighPassOutpostCamp (trestle beacon tower)."""
from math import cos, pi, sin
from kitlib import (
    B, S, Z, barrel, beam, begin, bench, blank_sign, corner_trim, crate_bin,
    face, finish, gable_fill, icicle_row, lantern, obj, part, plank_wall_x,
    plank_wall_y, post, rail, ridge_roof, rot_box, shelf_rack, snow_drift_blob,
    snow_roof, stair, table, tube, wall_bracket_lamp,
    C_BRASS, C_COAL, C_CORRUGATED, C_FADED_CREAM, C_FADED_TEAL, C_FADED_YELLOW,
    C_FLAME_G, C_FLAME_O, C_GLASS, C_GLASS_WARM, C_IRON, C_LANTERN, C_ORE_BLUE,
    C_RUST, C_SNOW, C_SOOT_BRICK, C_STONE, C_TAR, C_TIMBER_DARK, C_TIMBER_GREY,
    C_TIMBER_LIGHT,
)


def _furnace_arch(x, y, z, w=5.6, h=6.4):
    """Big arched glowing furnace mouth matching mining-town-mood.png!"""
    B(x, y, z + 0.35, w + 1.4, 1.35, 0.7, C_STONE)  # hearth sill
    for sx in S:
        B(x + sx * (w / 2 + 0.25), y, z + h * 0.42, 0.95, 1.15, h * 0.84, C_SOOT_BRICK)
    # Stepped brick arch header
    for dx, dz, bw, bh in [(-w * 0.34, h * 0.82, 1.35, 1.25), (w * 0.34, h * 0.82, 1.35, 1.25), (0.0, h * 0.94, w * 0.62, 1.35)]:
        B(x + dx, y - 0.12, z + dz, bw, 1.3, bh, C_SOOT_BRICK)
    part("Glow")
    B(x, y - 0.18, z + h * 0.42, w - 0.5, 0.26, h * 0.68, C_FLAME_O)
    B(x, y - 0.24, z + h * 0.28, w - 1.6, 0.24, h * 0.44, C_FLAME_G)
    obj("Smelter")
    for k in range(-2, 3):
        B(x + k * 0.82, y - 0.36, z + h * 0.38, 0.18, 0.18, h * 0.64, C_IRON)


def build_smelter():
    """Stepped brick landmark smelter matching mining-town-mood.png."""
    begin("Smelter", s=901)
    hw, hd = 23.0, 14.5
    wh = 22.0
    fz = 0.8
    cat_z = fz + 11.2

    # Stone foundation plinth & iron-plated casting floor
    B(0.0, 0.0, fz / 2, hw * 2 + 2.4, hd * 2 + 2.4, fz, C_STONE)
    B(0.0, 0.0, fz + 0.04, hw * 2 - 0.6, hd * 2 - 0.6, 0.14, C_IRON)

    # Lower FRONT FURNACE WING jutting out right-front (y from -14.5 to -20.5, x from -3.5 to +22.5)
    wing_w, wing_d, wing_h = 25.0, 6.2, 11.8
    wx = 9.5
    wy = -hd - wing_d / 2
    B(wx, wy, fz / 2, wing_w + 1.2, wing_d + 1.0, fz, C_STONE)
    B(wx, wy - wing_d / 2, fz + wing_h / 2, wing_w, 0.95, wing_h, C_SOOT_BRICK)
    B(wx + wing_w / 2, wy, fz + wing_h / 2, 0.95, wing_d, wing_h, C_SOOT_BRICK)
    B(wx - wing_w / 2, wy, fz + wing_h / 2, 0.95, wing_d, wing_h, C_SOOT_BRICK)
    # Three BIG glowing arched furnace mouths on the lower wing!
    for fx in [1.5, 9.5, 17.5]:
        _furnace_arch(fx, wy - wing_d / 2 - 0.45, fz, w=5.6, h=6.6)
    # Wing corrugated shed roof + snow + rusty steam vent pipes
    for i in range(4):
        t = i / 3.0
        yy = -hd - wing_d - 0.5 + t * (wing_d + 0.8)
        zz = fz + wing_h - 0.05 + t * 2.0
        B(wx, yy, zz, wing_w + 1.8, 2.4, 0.56, C_CORRUGATED)
        B(wx, yy, zz + 0.56, wing_w + 2.1, 2.5, 0.6, C_SNOW, 0.14)
    icicle_row(wx - wing_w / 2, -hd - wing_d - 1.1, wx + wing_w / 2, -hd - wing_d - 1.1, fz + wing_h - 0.05, count=10, min_len=0.65, max_len=1.7, r_base=0.14)

    # Main stepped brick factory mass: LOWER wide hall (46x29, h=14) + UPPER narrower clerestory hall (34x20, h=12)
    # Use clean non-gapped brick panels + flush lintels/sills so ZERO dark gaps appear around windows!
    plank_wall_y(0.0, -hd, fz, hw * 2, 13.5, c=C_SOOT_BRICK, thick=1.0,
                 door_w=9.4, door_h=10.8, door_x=-13.0, n_planks=6,
                 face_dir=-1, warm=True)
    plank_wall_y(0.0, hd, fz, hw * 2, 13.5, c=C_SOOT_BRICK, thick=1.0,
                 door_w=6.0, door_h=8.6, door_x=14.0, n_planks=6,
                 face_dir=1, warm=True)
    plank_wall_x(-hw, 0.0, fz, hd * 2, 13.5, c=C_SOOT_BRICK, thick=1.0, n_planks=6, face_dir=-1, warm=True)
    plank_wall_x(hw, 0.0, fz, hd * 2, 13.5, c=C_SOOT_BRICK, thick=1.0, n_planks=6, face_dir=1, warm=True)

    # Flat lower corrugated shoulder roofs & parapet caps (unmistakable FACTORY silhouette!)
    B(0.0, 0.0, fz + 13.8, hw * 2 + 1.8, hd * 2 + 1.8, 0.9, C_IRON)
    B(0.0, 0.0, fz + 14.5, hw * 2 + 2.0, hd * 2 + 2.0, 0.55, C_SNOW, 0.14)

    # UPPER stepped narrower brick storey (34x19, z=14..26.5) with sealed window surrounds!
    uw, ud, uz, uh = 17.0, 9.5, fz + 13.8, 12.2
    plank_wall_y(0.0, -ud, uz, uw * 2, uh, c=C_SOOT_BRICK, thick=0.95, n_planks=6,
                 windows=[(-10.0, uz + 6.2, 5.2, 4.2, False, True),
                          (0.0, uz + 6.2, 5.2, 4.2, False, True),
                          (10.0, uz + 6.2, 5.2, 4.2, False, True)],
                 face_dir=-1, warm=True)
    plank_wall_y(0.0, ud, uz, uw * 2, uh, c=C_SOOT_BRICK, thick=0.95, n_planks=6,
                 windows=[(-10.0, uz + 6.2, 5.2, 4.2, False, True),
                          (0.0, uz + 6.2, 5.2, 4.2, False, True),
                          (10.0, uz + 6.2, 5.2, 4.2, False, True)],
                 face_dir=1, warm=True)
    plank_wall_x(-uw, 0.0, uz, ud * 2, uh, c=C_SOOT_BRICK, thick=0.95, n_planks=6,
                 windows=[(0.0, uz + 6.2, 5.0, 4.2, False, True)], face_dir=-1, warm=True)
    plank_wall_x(uw, 0.0, uz, ud * 2, uh, c=C_SOOT_BRICK, thick=0.95, n_planks=6,
                 windows=[(0.0, uz + 6.2, 5.0, 4.2, False, True)], face_dir=1, warm=True)
    # Extra flush dark brick seal strips behind every upper window header/sill (zero gaps!)
    for sy in S:
        for wx_i in [-10.0, 0.0, 10.0]:
            B(wx_i, sy * ud, uz + 8.6, 6.8, 0.92, 1.4, C_SOOT_BRICK)
            B(wx_i, sy * ud, uz + 3.8, 6.8, 0.92, 1.4, C_SOOT_BRICK)
    for sx in S:
        B(sx * uw, 0.0, uz + 8.6, 0.92, 6.8, 1.4, C_SOOT_BRICK)
        B(sx * uw, 0.0, uz + 3.8, 0.92, 6.8, 1.4, C_SOOT_BRICK)

    # Flat industrial upper roof + steel parapet + snow + monitor vent!
    B(0.0, 0.0, uz + uh + 0.45, uw * 2 + 1.8, ud * 2 + 1.8, 0.9, C_CORRUGATED)
    B(0.0, 0.0, uz + uh + 1.15, uw * 2 + 2.0, ud * 2 + 2.0, 0.6, C_SNOW, 0.16)
    for sy in S:
        B(0.0, sy * (ud + 0.5), uz + uh + 1.45, uw * 2 + 1.6, 0.65, 1.4, C_IRON)

    # Brick PILASTERS with stone bases & caps framing lower hall corners & bays
    for px in [-23.0, -5.5, 8.5, 23.0]:
        for sy in S:
            B(px, sy * (hd + 0.35), fz + 7.0, 1.85, 1.45, 14.0, C_SOOT_BRICK)
            B(px, sy * (hd + 0.42), fz + 0.9, 2.2, 1.75, 1.8, C_STONE)
            B(px, sy * (hd + 0.42), fz + 13.5, 2.2, 1.75, 1.0, C_STONE)
    # Raider scrap-metal repair plates bolted over side brick
    rot_box(-hw - 0.58, -1.5, fz + 8.5, 0.22, 6.2, 4.2, C_RUST, rx=0.05)
    rot_box(hw + 0.58, 3.2, fz + 6.5, 0.22, 5.4, 3.6, C_CORRUGATED, rx=-0.06)

    # Loading ramp leading up to front-left loading door (-13.0, -14.5)
    rot_box(-13.0, -hd - 2.6, fz * 0.42, 9.4, 4.8, 0.42, C_IRON, rx=0.16)
    for sx in S:
        B(-13.0 + sx * 4.5, -hd - 2.6, fz + 0.15, 0.4, 4.8, 0.5, C_FADED_YELLOW)

    # Monitor vent & roof walkway on upper flat roof (NO gable house roof!)
    B(0.0, 0.0, uz + uh + 2.8, 22.0, 5.8, 3.0, C_IRON)
    B(0.0, 0.0, uz + uh + 4.5, 22.8, 6.6, 0.65, C_CORRUGATED)
    B(0.0, 0.0, uz + uh + 5.1, 23.0, 6.8, 0.55, C_SNOW, 0.16)
    B(0.0, 6.8, uz + uh + 1.5, 24.0, 2.4, 0.4, C_IRON)
    rail((-11.0, 5.8), (11.0, 5.8), uz + uh + 1.7, c_post=C_IRON, c_bar=C_FADED_YELLOW)

    # Rusty exterior exhaust pipes running up left wall to upper shoulder
    for py in [-3.5, 2.5]:
        Z(-hw - 1.2, py, fz, 13.5, 0.65, C_RUST, 8)
        beam((-hw - 1.2, py, fz + 13.5), (-hw + 2.0, py, fz + 14.5), 0.65, C_RUST)

    # TWIN CORBELLED BRICK SMOKESTACKS (taller 56 & 48 for dramatic 300-stud factory silhouette!)
    part("Stacks_Smelter")
    for sx, sy, sh, r0, r1 in [(-11.0, 9.5, 56.0, 4.0, 2.6), (10.5, 9.5, 48.0, 3.6, 2.4)]:
        B(sx, sy, 4.5, r0 * 2.35, r0 * 2.35, 9.0, C_STONE)
        Z(sx, sy, 8.8, sh - 8.8, r0, C_SOOT_BRICK, 12, r1)
        for f in [0.32, 0.56, 0.78, 0.92]:
            zz = 8.8 + (sh - 8.8) * f
            rr = r0 + (r1 - r0) * f + 0.24
            Z(sx, sy, zz, 0.72, rr, C_IRON, 12)
        # Stepped corbelled brick crown!
        Z(sx, sy, sh, 0.9, r1 + 0.35, C_SOOT_BRICK, 12)
        Z(sx, sy, sh + 0.9, 1.0, r1 + 0.72, C_SOOT_BRICK, 12)
        Z(sx, sy, sh + 1.9, 0.55, r1 + 0.85, C_IRON, 12)
        Z(sx, sy, sh + 2.45, 0.35, r1 + 0.72, C_COAL, 12, r1 * 0.55)
    obj("Smelter")

    # Rich INTERIOR: iron furnace hoods, overhead blast pipes, hanging molten ladle, braced catwalk & stairs!
    for kx in [1.5, 9.5, 17.5]:
        B(kx, -9.8, fz + 4.4, 5.2, 5.4, 8.6, C_SOOT_BRICK)
        B(kx, -9.8, fz + 9.0, 5.6, 5.8, 0.7, C_IRON)
        Z(kx, -9.8, fz + 9.3, 12.2, 1.15, C_RUST, 8)
    # Overhead blast pipe manifold
    tube((-1.0, -9.8, fz + 15.5), (19.5, -9.8, fz + 15.5), 0.75, C_RUST, 8)
    # Overhead gantry beam anchored into left & right brick walls + hanging molten iron LADLE!
    B(0.0, -2.5, fz + 18.2, hw * 2 - 0.4, 0.95, 1.1, C_FADED_YELLOW)
    Z(-4.5, -2.5, fz + 8.5, 9.7, 0.16, C_IRON, 6)
    Z(-4.5, -2.5, fz + 5.2, 3.4, 2.2, C_IRON, 10, 2.6)
    part("Glow")
    Z(-4.5, -2.5, fz + 8.1, 0.55, 2.2, C_FLAME_O, 10)
    obj("Smelter")
    # Walkable catwalk along rear wall + stairs
    B(0.0, hd - 3.8, cat_z - 0.35, hw * 2 - 1.2, 6.4, 0.7, C_CORRUGATED)
    for px in [-14.0, -2.0, 10.0]:
        post(px, hd - 6.8, fz, cat_z - fz - 0.35, c=C_IRON, w=0.8)
    rail((-hw + 1.0, hd - 6.8), (11.0, hd - 6.8), cat_z, c_post=C_IRON, c_bar=C_FADED_YELLOW)
    stair(-4.0, hd - 10.5, fz, 1, 16, (cat_z - fz) / 16.0, 1.0, w=4.8, rails=True)
    B(14.5, hd - 10.0, cat_z - 0.35, 5.2, 6.2, 0.7, C_CORRUGATED)
    post(16.5, hd - 12.8, fz, cat_z - fz - 0.35, c=C_IRON, w=0.75)

    for lx in [-12.0, 4.0, 14.0]:
        Z(lx, 0.0, fz + wh - 2.8, 12.2, 0.14, C_IRON, 6)
        lantern(lx, 0.0, fz + wh - 4.4, scale=0.9, lit=True)
    wall_bracket_lamp(-18.6, -hd - 0.5, fz + 9.4, face_dir=-1, scale=0.88, lit=True)
    wall_bracket_lamp(-7.4, -hd - 0.5, fz + 9.4, face_dir=-1, scale=0.88, lit=True)
    crate_bin(-18.5, 4.0, fz, w=3.4, d=2.8, h=2.0, c=C_TIMBER_LIGHT)
    barrel(-18.5, 0.2, fz, h=3.2, r=1.15, c=C_RUST)
    table(-12.5, 4.2, fz, w=6.8, d=3.8, h=3.0)
    snow_drift_blob(-hw + 1.0, -hd - 1.5, 0.0, rx=3.6, ry=2.6, h=0.95)
    return finish()


def build_ore_crane():
    """Upgraded faded-yellow yard crane: bigger windowed cab, clean lattice boom cross-braces, pulleys, counterweight, ladder."""
    begin("OreCrane", s=915)
    bx, tx, tz = 7.6, 4.6, 16.5
    # Heavy stone piers & timber trestle legs
    for sx in S:
        for sy in S:
            Z(sx * bx, sy * bx, 0.0, 2.4, 1.9, C_STONE, 6, 1.45)
            beam((sx * bx, sy * bx, 1.8), (sx * tx, sy * tx, tz), 0.78, C_TIMBER_DARK)
    for z in [5.5, 11.2, tz]:
        t = z / tz
        w = bx + (tx - bx) * t
        for s in S:
            beam((-w, s * w, z), (w, s * w, z), 0.4, C_TIMBER_GREY)
            beam((s * w, -w, z), (s * w, w, z), 0.4, C_TIMBER_GREY)
    for s in S:
        beam((-bx, s * bx, 2.0), (tx, s * tx, tz), 0.28, C_IRON)
        beam((bx, s * bx, 2.0), (-tx, s * tx, tz), 0.28, C_IRON)
        beam((s * bx, -bx, 2.0), (s * tx, tx, tz), 0.28, C_IRON)
        beam((s * bx, bx, 2.0), (s * tx, -tx, tz), 0.28, C_IRON)
    # Access ladder climbing front-left leg
    for dx in [-0.7, 0.7]:
        beam((-bx + 1.8 + dx, -bx - 0.1, 0.0), (-tx + 0.8 + dx, -tx - 0.1, tz + 1.2), 0.14, C_IRON)
    for i in range(12):
        t = (i + 0.5) / 12.0
        lx = (-bx + 1.8) + ((-tx + 0.8) - (-bx + 1.8)) * t
        ly = -bx + (-tx - (-bx)) * t - 0.1
        beam((lx - 0.7, ly, t * tz), (lx + 0.7, ly, t * tz), 0.1, C_TIMBER_LIGHT)

    # Big turntable deck + BIGGER FADED YELLOW OPERATOR CAB with warm framed windows & snow!
    B(0.0, 0.0, tz + 0.65, 12.8, 12.8, 1.3, C_IRON)
    B(0.0, 0.5, tz + 6.0, 11.2, 12.2, 9.4, C_FADED_YELLOW, 0.14)
    B(0.0, 0.5, tz + 11.0, 12.0, 13.0, 0.8, C_IRON)
    B(0.0, 0.5, tz + 11.65, 12.2, 13.2, 0.6, C_SNOW, 0.18)
    # Framed cab windows front & sides
    part("GlassWarm")
    B(0.0, -5.65, tz + 6.8, 6.2, 0.18, 4.0, C_GLASS_WARM)
    for sx in S:
        B(sx * 5.65, -1.2, tz + 6.8, 0.18, 4.6, 4.0, C_GLASS_WARM)
    obj("OreCrane")
    for wx in [-3.1, 0.0, 3.1]:
        B(wx, -5.75, tz + 6.8, 0.28, 0.34, 4.2, C_IRON)
    B(0.0, -5.75, tz + 6.8, 6.5, 0.34, 0.26, C_IRON)
    # Heavy stepped stone counterweight at rear (+Y)
    B(0.0, 7.6, tz + 3.8, 9.8, 3.8, 5.2, C_STONE)
    B(0.0, 7.6, tz + 6.8, 9.4, 3.4, 1.2, C_IRON)

    # Clean LATTICE BOOM with continuous parallel chords & connected diagonal struts (NO broken dashes!)
    p_bot = (-0.0, -5.2, tz + 2.8)
    p_top = (0.0, -30.5, tz + 23.0)
    # 4 corner chords (2 lower yellow, 2 upper yellow)
    for sx in S:
        beam((sx * 1.55, p_bot[1], p_bot[2]), (sx * 0.95, p_top[1], p_top[2]), 0.42, C_FADED_YELLOW, 6)
        beam((sx * 1.55, p_bot[1], p_bot[2] + 3.2), (sx * 0.95, p_top[1], p_top[2] + 1.8), 0.36, C_FADED_YELLOW, 6)
    # Clean connected cross-braces between lower & upper chords on both sides!
    n_bay = 6
    for i in range(n_bay):
        t0, t1 = i / n_bay, (i + 1) / n_bay
        for sx in S:
            x0, x1 = sx * (1.55 + (0.95 - 1.55) * t0), sx * (1.55 + (0.95 - 1.55) * t1)
            y0, y1 = p_bot[1] + (p_top[1] - p_bot[1]) * t0, p_bot[1] + (p_top[1] - p_bot[1]) * t1
            zl0, zl1 = p_bot[2] + (p_top[2] - p_bot[2]) * t0, p_bot[2] + (p_top[2] - p_bot[2]) * t1
            zu0, zu1 = (p_bot[2] + 3.2) + ((p_top[2] + 1.8) - (p_bot[2] + 3.2)) * t0, (p_bot[2] + 3.2) + ((p_top[2] + 1.8) - (p_bot[2] + 3.2)) * t1
            beam((x0, y0, zl0), (x0, y0, zu0), 0.22, C_IRON, 5)
            beam((x0, y0, zl0), (x1, y1, zu1), 0.20, C_IRON, 5)
        # Top tie bar across left/right
        beam((-x1, y1, zu1), (x1, y1, zu1), 0.18, C_IRON, 5)
    # Pulley head sheave wheels & tension back-cable from cab roof!
    tube((-1.15, p_top[1], p_top[2] + 0.9), (1.15, p_top[1], p_top[2] + 0.9), 0.85, C_IRON, 10)
    beam((0.0, -3.5, tz + 10.6), (0.0, p_top[1], p_top[2] + 1.5), 0.16, C_IRON, 6)
    # Vertical hoist cable + loaded iron ore bucket
    Z(0.0, p_top[1], tz + 1.8, (p_top[2] + 1.2) - (tz + 1.8), 0.16, C_IRON, 6)
    Z(0.0, p_top[1], tz - 2.4, 4.2, 2.2, C_IRON, 10, 3.0)
    Z(0.0, p_top[1], tz + 1.4, 1.6, 2.7, C_COAL, 8, 0.9)
    return finish()


def build_high_pass_outpost_camp():
    """Warm, safe reward camp at end of zone: stone lower walls, heavy timber, covered porch, windbreak,
    stacked wood, blank sign, layered roof line & real TIMBER BEACON TRESTLE TOWER."""
    begin("HighPassOutpostCamp", s=929)
    hw, hd = 16.0, 12.5
    wh = 11.4
    fz = 1.2
    B(0.0, -2.5, fz / 2, hw * 2 + 4.0, hd * 2 + 7.5, fz, C_STONE)

    # Stone LOWER walls (z=1.2..5.4) + warm heavy timber UPPER walls (z=5.4..12.6)!
    plank_wall_y(0.0, -hd, fz, hw * 2, wh, c=C_TIMBER_LIGHT, door_w=6.0, door_h=8.6,
                 windows=[(-9.8, fz + 5.6, 5.0, 4.0, False, True), (9.8, fz + 5.6, 5.0, 4.0, False, True)],
                 face_dir=-1, warm=True)
    plank_wall_y(0.0, hd, fz, hw * 2, wh, c=C_STONE,
                 windows=[(-8.0, fz + 5.6, 4.8, 3.8, False, True), (8.0, fz + 5.6, 4.8, 3.8, False, True)],
                 face_dir=1, warm=True)
    plank_wall_x(-hw, 0.0, fz, hd * 2, wh, c=C_TIMBER_LIGHT,
                 windows=[(0.0, fz + 5.6, 5.0, 3.8, False, True)], face_dir=-1, warm=True)
    plank_wall_x(hw, 0.0, fz, hd * 2, wh, c=C_STONE,
                 windows=[(0.0, fz + 5.6, 5.0, 3.8, False, True)], face_dir=1, warm=True)
    # Stone wainscot skirt around front & left exterior
    for sx in S:
        B(sx * (hw / 2 + 1.55), -hd - 0.42, fz + 1.6, hw - 3.1, 0.36, 3.2, C_STONE)
    B(-hw - 0.42, 0.0, fz + 1.6, 0.36, hd * 2 + 0.6, 3.2, C_STONE)
    for sx in S:
        for sy in S:
            corner_trim(sx * (hw + 0.08), sy * (hd + 0.08), fz, wh, c1=C_TIMBER_DARK)

    # Covered front entrance PORCH with heavy braced posts, shed roof & glowing lanterns!
    for px in [-14.5, -5.0, 5.0, 14.5]:
        post(px, -hd - 5.2, fz, wh - 2.0, c=C_TIMBER_DARK, w=0.92)
        beam((px, -hd - 5.2, fz + wh - 4.2), (px, -hd - 2.8, fz + wh - 2.0), 0.28, C_TIMBER_GREY)
    B(0.0, -hd - 3.0, fz + wh - 1.7, hw * 2 + 2.2, 6.2, 0.56, C_TIMBER_DARK)
    B(0.0, -hd - 3.1, fz + wh - 1.05, hw * 2 + 2.6, 6.5, 0.68, C_SNOW, 0.18)
    icicle_row(-hw, -hd - 6.0, hw, -hd - 6.0, fz + wh - 1.8, count=12, min_len=0.65, max_len=1.8, r_base=0.14)

    # Stout stone WINDBREAK wall + stacked firewood tucked against windward side
    for sx in S:
        B(sx * (hw + 1.6), 2.5, fz + 4.8, 2.4, 12.0, 9.6, C_STONE)
        B(sx * (hw + 1.6), 2.5, fz + 9.8, 2.7, 12.4, 0.7, C_SNOW, 0.18)
    # Stacked firewood rack resting solidly against stone side wall
    B(-hw - 1.35, -6.5, fz + 0.2, 2.2, 6.2, 0.45, C_TIMBER_DARK)
    for i in range(4):
        for j in range(3):
            tube((-hw - 2.1, -8.5 + i * 1.3, fz + 0.8 + j * 0.9), (-hw - 0.4, -8.5 + i * 1.3, fz + 0.8 + j * 0.9), 0.52, C_TIMBER_DARK, 7)

    # Front DORMER with warm glowing framed window + stone chimney
    ridge_roof(hw * 2 + 1.0, hd * 2 + 1.2, fz + wh + 0.15, 8.2, accent=C_FADED_TEAL, plank_c=C_TIMBER_DARK, gable_c=C_TIMBER_LIGHT, icicle_n=12)
    B(0.0, -6.5, fz + wh + 5.2, 9.2, 6.5, 4.4, C_TIMBER_LIGHT)
    B(0.0, -6.5, fz + wh + 7.6, 9.8, 7.2, 0.68, C_SNOW, 0.18)
    part("GlassWarm")
    B(0.0, -9.82, fz + wh + 5.2, 4.6, 0.18, 2.8, C_GLASS_WARM)
    obj("HighPassOutpostCamp")
    for dx in [-2.35, 0.0, 2.35]:
        B(dx, -9.9, fz + wh + 5.2, 0.24, 0.28, 3.0, C_TIMBER_DARK)
    B(0.0, -9.9, fz + wh + 5.2, 5.0, 0.28, 0.24, C_TIMBER_DARK)
    B(0.0, -9.95, fz + wh + 3.7, 5.2, 0.45, 0.34, C_TIMBER_DARK)
    B(10.5, 7.8, fz + 11.2, 5.2, 5.2, 22.4, C_STONE)
    B(10.5, 7.8, fz + 22.5, 5.6, 5.6, 0.75, C_SNOW, 0.18)

    # Proper TIMBER BEACON TRESTLE TOWER offset CLEAR of the porch roof (front-right corner platform!)
    tx0, ty0 = hw + 4.8, -hd - 3.2
    B(tx0, ty0, fz / 2, 6.2, 6.2, fz, C_STONE)
    # Connect beacon base to main porch deck with walkway plank
    B(hw + 2.2, ty0, fz - 0.1, 4.8, 4.4, 0.35, C_TIMBER_DARK)
    for sx in S:
        for sy in S:
            beam((tx0 + sx * 2.2, ty0 + sy * 2.2, fz), (tx0 + sx * 1.25, ty0 + sy * 1.25, fz + 20.0), 0.36, C_TIMBER_DARK, 6)
    for z in [6.5, 13.5, 20.0]:
        t = z / 20.0
        w = 2.2 + (1.25 - 2.2) * t
        for s in S:
            beam((tx0 - w, ty0 + s * w, fz + z), (tx0 + w, ty0 + s * w, fz + z), 0.2, C_TIMBER_GREY)
            beam((tx0 + s * w, ty0 - w, fz + z), (tx0 + s * w, ty0 + w, fz + z), 0.2, C_TIMBER_GREY)
    B(tx0, ty0, fz + 20.3, 4.6, 4.6, 0.7, C_TIMBER_DARK)
    Z(tx0, ty0, fz + 20.6, 1.8, 1.85, C_IRON, 8, 2.7)
    part("Glow")
    for i in range(7):
        a = i * 2 * pi / 7
        Z(tx0 + 1.0 * cos(a), ty0 + 1.0 * sin(a), fz + 22.2, 3.0 + 0.9 * (i % 2), 0.78, C_FLAME_O if i % 2 else C_FLAME_G, 6, 0)
    obj("HighPassOutpostCamp")

    # Warm lamps, blank sign & cozy interior
    wall_bracket_lamp(-5.0, -hd - 0.4, fz + 7.8, face_dir=-1, scale=0.84, lit=True)
    wall_bracket_lamp(5.0, -hd - 0.4, fz + 7.8, face_dir=-1, scale=0.84, lit=True)
    blank_sign(0.0, -hd - 5.5, fz + wh - 0.2, w=13.5, h=2.8, face_dir=-1)
    table(-5.0, 2.5, fz, w=6.8, d=3.8, h=3.0)
    bench(-5.0, -1.0, fz, w=5.8)
    shelf_rack(2.5, hd - 1.6, fz, w=6.0)
    crate_bin(-11.5, -6.5, fz, w=3.0, d=2.6, h=1.8, c=C_TIMBER_LIGHT)
    barrel(11.5, -6.5, fz, h=3.1, r=1.08, c=C_RUST)
    return finish()


if __name__ == "__main__":
    build_smelter()
    build_ore_crane()
    build_high_pass_outpost_camp()
