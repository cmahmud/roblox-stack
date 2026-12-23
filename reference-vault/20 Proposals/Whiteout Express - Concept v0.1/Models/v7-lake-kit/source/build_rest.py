"""Build FishingHut_B, FishingHut_C, WreckedTrain_Engine, LakeSignalTower, and all 11 lake props."""
from math import cos, pi, radians, sin
import kitlib
from kitlib import (
    A, B, S, Z, barrel, beam, bench, begin, corner_trim, cot, crate_bin,
    face, finish, fishing_rod, gable_fill, icicle_row, lantern, obj, part,
    plank_wall_x, plank_wall_y, post, rail, rope_coil, rot_box, rot_matrix,
    shelf_rack, slat, smooth, snow_drift_blob, stove, transform_all, tube,
    wall_bracket_lamp, window_frame,
    C_BRASS, C_CREAM, C_DEEP_TEAL, C_FLAME_G, C_FLAME_O, C_GLASS, C_ICE,
    C_IRON, C_LAKE_BLUE, C_LANTERN, C_PARCHMENT, C_PLAID, C_RUST, C_SLATE,
    C_SNOW, C_TEAL, C_WATER, C_WOOD_DARK, C_WOOD_LIGHT, C_WOOD_MED,
)


def _skid_base(hw, hd, fz):
    for sx in S:
        kx = sx * (hw - 1.6)
        B(kx, 0.0, 0.42, 1.15, hd * 2 + 2.6, 0.84, C_WOOD_DARK, 0.08)
        for sy in S:
            tube((kx, sy * (hd + 1.25), 0.42), (kx, sy * (hd + 2.65), 1.38), 0.56, C_WOOD_DARK, 6, 0.36)
            B(kx, sy * (hd + 1.3), 0.42, 1.25, 0.45, 0.92, C_IRON)
        for y in [-hd + 1.4, 0.0, hd - 1.4]:
            B(0.0, y, 0.9, hw * 2 - 0.8, 0.9, 0.55, C_WOOD_MED)
    beam((-(hw - 1.6), -(hd + 1.7), 0.72), ((hw - 1.6), -(hd + 1.7), 0.72), 0.26, C_IRON)
    # Planked floor deck
    n_boards = 12
    bw = (hw * 2 + 0.6) / n_boards
    for i in range(n_boards):
        bx = -(hw + 0.3) + (i + 0.5) * bw
        B(bx, 0.0, fz - 0.18, bw - 0.04, hd * 2 + 0.6, 0.36, C_WOOD_LIGHT if i % 2 == 0 else C_WOOD_MED)
    # Front stoop + step
    B(0.0, -hd - 1.25, fz - 0.22, 7.6, 2.0, 0.42, C_WOOD_MED)
    B(0.0, -hd - 2.45, 0.48, 7.0, 1.3, 0.68, C_WOOD_DARK)


def build_fishing_hut_b():
    """Rust-red ice hut on skids with SLANTED SHED (lean-to) roof — distinct silhouette!"""
    begin("FishingHut_B", s=401)
    fz = 1.25
    hw, hd = 6.5, 6.5  # interior ~12.2 x 12.2 clear (>11!)
    _skid_base(hw, hd, fz)

    # Slanted roof: taller front (-Y, 12.2), lower rear (+Y, 8.8) -> crisp lean-to silhouette!
    wh_front = 11.4
    wh_back = 8.4
    plank_wall_y(0.0, -hd, fz, hw * 2, wh_front, c=C_RUST, door_w=5.4, door_h=8.4, shutter_c=C_PARCHMENT, face_dir=-1)
    plank_wall_y(0.0, hd, fz, hw * 2, wh_back, c=C_RUST, windows=[(0.0, fz + 4.4, 4.2, 3.4)], shutter_c=C_PARCHMENT, face_dir=1)
    # Side walls built up to wh_back + tapered triangular top fill up to wh_front!
    plank_wall_x(-hw, 0.0, fz, hd * 2, wh_back, c=C_RUST, windows=[(0.0, fz + 4.4, 4.0, 3.4)], shutter_c=C_PARCHMENT, face_dir=-1)
    plank_wall_x(hw, 0.0, fz, hd * 2, wh_back, c=C_RUST, windows=[(0.0, fz + 4.4, 4.0, 3.4)], shutter_c=C_PARCHMENT, face_dir=1)
    for sx in S:
        for side in S:
            xx = sx * (hw + side * 0.36)
            face([(xx, -hd, fz + wh_back), (xx, hd, fz + wh_back), (xx, -hd, fz + wh_front)], C_RUST, [sx * side, 0, 0])
        corner_trim(sx * (hw + 0.05), -hd - 0.05, fz, wh_front, c1=C_WOOD_DARK, c2=C_PARCHMENT)
        corner_trim(sx * (hw + 0.05), hd + 0.05, fz, wh_back, c1=C_WOOD_DARK, c2=C_PARCHMENT)

    # Slanted shed roof deck + thick snow cap + icicles on front high eave & rear low eave
    n_slat = 10
    for i in range(n_slat):
        t = i / (n_slat - 1)
        yy = -hd - 1.65 + t * (hd * 2 + 3.1)
        zz = fz + wh_front + 0.4 - t * (wh_front - wh_back + 0.7)
        B(0.0, yy, zz, hw * 2 + 2.8, 1.9, 0.56, C_WOOD_DARK)
        B(0.0, yy, zz + 0.58, hw * 2 + 3.1, 2.0, 0.68, C_SNOW, 0.16)
    B(0.0, -hd - 2.2, fz + wh_front + 0.35, hw * 2 + 2.9, 0.35, 0.75, C_IRON)
    icicle_row(-hw - 0.8, -hd - 2.2, hw + 0.8, -hd - 2.2, fz + wh_front - 0.05, count=8, min_len=0.7, max_len=1.9, r_base=0.15)
    icicle_row(-hw - 0.8, hd + 1.8, hw + 0.8, hd + 1.8, fz + wh_back - 0.35, count=7, min_len=0.6, max_len=1.6, r_base=0.14)

    # Front tall wood lantern post hugging the stoop corner
    post(-hw + 1.0, -hd - 1.8, 0.0, fz + 8.6, c=C_WOOD_DARK, w=0.68)
    B(-hw + 1.5, -hd - 1.8, fz + 8.2, 1.4, 0.42, 0.42, C_IRON)
    lantern(-hw + 2.0, -hd - 1.8, fz + 6.4, scale=0.75)

    # Side firewood rack hugging right wall
    crate_bin(hw + 1.35, -1.5, fz - 0.2, w=2.2, d=4.8, h=1.8, c=C_WOOD_MED)
    for i in range(4):
        tube((hw + 1.35, -3.2 + i * 1.1, fz + 1.4), (hw + 1.35, -2.7 + i * 1.1, fz + 2.6), 0.34, C_WOOD_DARK, 6)

    # Interior
    stove(-3.8, 3.6, fz, h=12.8, pipe_r=0.5)
    hx, hy = 3.2, 1.5
    B(hx, hy, fz + 0.06, 3.0, 3.0, 0.16, C_WOOD_DARK)
    B(hx, hy, fz + 0.12, 2.3, 2.3, 0.14, C_ICE)
    B(hx, hy, fz + 0.15, 1.75, 1.75, 0.1, C_WATER)
    fishing_rod(hx - 1.0, hy - 0.7, fz + 0.28, angle=0.82, yaw=0.95, length=3.2)
    shelf_rack(1.2, hd - 1.25, fz, w=5.0)
    bench(-4.2, -1.8, fz, w=4.4)
    snow_drift_blob(-hw + 0.5, 2.5, 0.0, rx=2.2, ry=2.4, h=0.82)
    return finish()


def build_fishing_hut_c():
    """Deep-teal ice hut on skids with GAMBREL (barn-style) roof — third distinct silhouette!"""
    begin("FishingHut_C", s=402)
    fz = 1.25
    hw, hd = 6.6, 6.8  # interior ~12.4 x 12.8 clear (>11!)
    _skid_base(hw, hd, fz)

    wh = 8.4
    plank_wall_y(0.0, -hd, fz, hw * 2, wh, c=C_DEEP_TEAL, door_w=5.4, door_h=8.2, shutter_c=C_WOOD_LIGHT, face_dir=-1)
    plank_wall_y(0.0, hd, fz, hw * 2, wh, c=C_DEEP_TEAL, windows=[(0.0, fz + 4.8, 4.2, 3.4)], shutter_c=C_WOOD_LIGHT, face_dir=1)
    plank_wall_x(-hw, 0.0, fz, hd * 2, wh, c=C_DEEP_TEAL, windows=[(0.0, fz + 4.8, 4.2, 3.4)], shutter_c=C_WOOD_LIGHT, face_dir=-1)
    plank_wall_x(hw, 0.0, fz, hd * 2, wh, c=C_DEEP_TEAL, windows=[(0.0, fz + 4.8, 4.2, 3.4)], shutter_c=C_WOOD_LIGHT, face_dir=1)

    for sx in S:
        for sy in S:
            corner_trim(sx * (hw + 0.05), sy * (hd + 0.05), fz, wh, c1=C_WOOD_LIGHT, c2=C_WOOD_DARK)

    # Gambrel / barn roof profile points (x, z)
    rh = fz + wh
    prof = [
        (0.0, rh + 6.2),
        (4.1, rh + 4.5),
        (hw + 1.15, rh - 0.15),
    ]
    # Gable fills front & back
    for sy in S:
        yy = sy * hd
        for s in S:
            face([(0, yy, rh), (s * 4.1, yy, rh + 4.5), (0, yy, rh + 6.2)], C_DEEP_TEAL, [0, sy, 0])
            face([(0, yy, rh), (s * hw, yy, rh), (s * 4.1, yy, rh + 4.5)], C_DEEP_TEAL, [0, sy, 0])
    # Sloped gambrel roof panels with Y-stagger at knee joint -> zero coplanar z-fighting!
    for seg_i, ((x0, z0), (x1, z1)) in enumerate([(prof[0], prof[1]), (prof[1], prof[2])]):
        for s in S:
            ax, az = s * x0, z0
            bx, bz = s * x1, z1
            cx, cz = (ax + bx) / 2, (az + bz) / 2
            ln = ((bx - ax) ** 2 + (bz - az) ** 2) ** 0.5 + 0.38
            ang = -math.atan2(bz - az, bx - ax)
            wy_wood = hd * 2 + (2.50 if seg_i == 0 else 2.38)
            wy_snow = hd * 2 + (2.94 if seg_i == 0 else 2.82)
            rot_box(cx, 0.0, cz, ln, wy_wood, 0.52, C_WOOD_DARK, ry=ang)
            rot_box(cx, 0.0, cz + (0.58 if seg_i == 0 else 0.52), ln + 0.32, wy_snow, 0.64, C_SNOW, ry=ang)
    # Clean snow cap collar beams hiding the knee seam
    for s in S:
        B(s * 4.1, 0.0, rh + 5.02, 0.85, hd * 2 + 3.04, 0.64, C_SNOW, 0.14)
    B(0.0, 0.0, rh + 6.45, 1.1, hd * 2 + 2.9, 0.68, C_BRASS, 0.1)
    for s in S:
        icicle_row(s * (hw + 0.9), -hd - 1.0, s * (hw + 0.9), hd + 1.0, rh - 0.1, count=8, min_len=0.65, max_len=1.8, r_base=0.14)

    # Small front awning with brass struts & warm lantern
    B(0.0, -hd - 1.35, fz + wh - 0.1, 7.8, 2.5, 0.42, C_WOOD_LIGHT)
    B(0.0, -hd - 1.45, fz + wh + 0.35, 8.2, 2.8, 0.52, C_SNOW, 0.14)
    for sx in S:
        beam((sx * 3.5, -hd - 2.1, fz + wh - 0.3), (sx * 3.5, -hd - 0.2, fz + wh - 1.9), 0.18, C_BRASS)
    wall_bracket_lamp(3.9, -hd - 0.35, fz + 6.8, face_dir=-1, scale=0.76)

    # Interior
    stove(3.8, 3.8, fz, h=15.0, pipe_r=0.52)
    hx, hy = -3.2, 1.4
    B(hx, hy, fz + 0.06, 3.0, 3.0, 0.16, C_WOOD_DARK)
    B(hx, hy, fz + 0.12, 2.3, 2.3, 0.14, C_ICE)
    B(hx, hy, fz + 0.15, 1.75, 1.75, 0.1, C_WATER)
    fishing_rod(hx + 1.0, hy - 0.7, fz + 0.28, angle=0.82, yaw=2.25, length=3.2)
    shelf_rack(-1.5, hd - 1.25, fz, w=5.0)
    crate_bin(3.5, -2.6, fz, w=2.5, d=2.2, h=1.6, c=C_WOOD_LIGHT)
    Z(0.0, 0.2, rh + 2.1, 4.3, 0.12, C_IRON, 6)
    lantern(0.0, 0.2, rh + 0.9, scale=0.74)
    snow_drift_blob(hw - 0.4, -2.4, 0.0, rx=2.2, ry=2.4, h=0.82)
    return finish()


import math  # noqa: E402


def build_wrecked_train_engine():
    """Older derailed 1890s vintage steam locomotive, half sunk in ice — distinct from player train!"""
    begin("WreckedTrain_Engine", s=403)
    body_nodes = []

    def track(nk):
        if nk not in body_nodes:
            body_nodes.append(nk)

    obj("WreckedTrain_Engine")
    track(kitlib.key)

    # Heavy chassis frame along X (front = -X, cab = +X)
    B(0.0, 0.0, 2.8, 28.0, 9.6, 1.5, C_IRON, 0.12)
    for sy in S:
        B(-2.0, sy * 4.5, 2.8, 24.0, 0.85, 1.1, C_RUST)

    # Big vintage spoked driving wheels (3 pairs) + front pilot wheels
    for wx, wr in [(-10.5, 1.5), (-4.0, 2.55), (1.8, 2.55), (7.6, 2.55)]:
        tube((wx, -5.2, wr + 0.2), (wx, 5.2, wr + 0.2), 0.34, C_IRON, 8)
        for sy in S:
            wy = sy * 4.85
            for k in range(12):
                a0, a1 = k * pi / 6, (k + 1) * pi / 6
                tube(
                    (wx + wr * cos(a0), wy, wr + 0.2 + wr * sin(a0)),
                    (wx + wr * cos(a1), wy, wr + 0.2 + wr * sin(a1)),
                    0.26, C_IRON, 5,
                )
            for k in range(6):
                a = k * pi / 3
                tube((wx, wy, wr + 0.2), (wx + (wr - 0.1) * cos(a), wy, wr + 0.2 + (wr - 0.1) * sin(a)), 0.14, C_RUST, 4)
        # Side connecting rod
    for sy in S:
        tube((-4.0, sy * 5.25, 2.1), (7.6, sy * 5.25, 2.1), 0.24, C_BRASS, 6)

    # Angled vintage timber/iron cowcatcher at front (-X)
    for i in range(-4, 5):
        by = i * 1.05
        beam((-13.8, by, 3.0), (-18.2, by * 0.32, 0.85), 0.22, C_RUST)
    B(-16.0, 0.0, 1.1, 4.6, 4.4, 0.48, C_IRON)

    # Vintage horizontal round BOILER barrel + brass bands
    tube((-12.5, 0.0, 6.8), (6.5, 0.0, 6.8), 3.35, C_IRON, 14)
    # Smokebox front door + brass hinge & headlamp
    tube((-13.2, 0.0, 6.8), (-12.5, 0.0, 6.8), 3.42, C_SLATE, 14)
    tube((-13.6, 0.0, 6.8), (-13.2, 0.0, 6.8), 2.15, C_IRON, 12)
    B(-13.65, 0.0, 6.8, 0.3, 1.2, 0.3, C_BRASS)
    for bx in [-10.0, -5.5, -1.0, 3.5]:
        tube((bx - 0.22, 0.0, 6.8), (bx + 0.22, 0.0, 6.8), 3.48, C_BRASS, 14)
    # Classic big box headlamp mounted on bracket
    B(-12.6, 0.0, 10.6, 2.2, 2.0, 2.0, C_IRON, 0.1)
    part("Glow")
    track(kitlib.key)
    B(-13.8, 0.0, 10.6, 0.28, 1.45, 1.45, C_LANTERN)
    obj("WreckedTrain_Engine")

    # Iconic tall flared BALLOON / DIAMOND SMOKESTACK (older 1880s silhouette!)
    Z(-10.2, 0.0, 9.6, 3.4, 1.05, C_IRON, 10, 1.35)
    Z(-10.2, 0.0, 13.0, 2.1, 1.35, C_IRON, 10, 2.25)
    Z(-10.2, 0.0, 15.1, 1.2, 2.25, C_RUST, 10, 1.55)
    Z(-10.2, 0.0, 16.3, 0.4, 1.6, C_SNOW, 10, 1.1)

    # Round brass-trimmed sand & steam domes
    for dx, dh, dc in [(-4.2, 2.4, C_DEEP_TEAL), (1.4, 2.8, C_RUST)]:
        Z(dx, 0.0, 9.6, dh, 1.35, dc, 10, 1.25)
        Z(dx, 0.0, 9.6 + dh, 0.8, 1.25, C_BRASS, 10, 0.45)

    # Snow blanket along boiler top
    B(-2.8, 0.0, 10.25, 11.0, 3.6, 0.72, C_SNOW, 0.28)

    # Wooden vintage ENGINEER CAB at rear (+X)
    cab_x = 10.5
    B(cab_x, 0.0, 3.6, 8.6, 10.4, 0.65, C_WOOD_DARK)
    # Cab walls with tall warm glowing windows
    plank_wall_y(cab_x, -5.0, 3.9, 8.2, 8.8, c=C_DEEP_TEAL, thick=0.58,
                 windows=[(cab_x - 1.4, 9.2, 3.4, 3.6)], shutter_c=None, face_dir=-1)
    plank_wall_y(cab_x, 5.0, 3.9, 8.2, 8.8, c=C_DEEP_TEAL, thick=0.58,
                 windows=[(cab_x - 1.4, 9.2, 3.4, 3.6)], shutter_c=None, face_dir=1)
    plank_wall_x(cab_x - 4.0, 0.0, 3.9, 10.2, 8.8, c=C_DEEP_TEAL, thick=0.58,
                 windows=[(0.0, 9.6, 5.2, 3.4)], shutter_c=None, face_dir=-1)
    # Cab roof with overhang + thick snow + icicles
    B(cab_x + 0.4, 0.0, 13.0, 10.8, 11.8, 0.68, C_WOOD_DARK, 0.14)
    B(cab_x + 0.4, 0.0, 13.68, 11.2, 12.2, 0.85, C_SNOW, 0.28)
    icicle_row(cab_x - 4.8, -5.8, cab_x + 5.6, -5.8, 12.7, count=6, min_len=0.7, max_len=1.8, r_base=0.14)
    # Hanging brass lantern inside cab (rod grounded to cab roof)
    Z(cab_x, 0.0, 10.6, 2.5, 0.11, C_IRON, 6)
    lantern(cab_x, 0.0, 9.4, scale=0.72)

    for nk in list(kitlib.D.keys()):
        if nk not in body_nodes:
            body_nodes.append(nk)

    # Subtle dramatic derailment tilt (nose tipped down slightly into ice!)
    R = rot_matrix(rx=radians(-4.5), ry=radians(-7.5), rz=0.0)
    transform_all(R, offset=(0.0, 0.0, -1.2), nodes=body_nodes)

    # Grounded organic snow mounds & jagged ice shards cradling the nose & flank
    obj("WreckedTrain_Engine")
    for mx, my, mr, mh in [
        (-13.5, 0.0, 7.6, 1.85), (-5.5, 3.5, 6.4, 1.4), (3.5, 3.2, 6.6, 1.25),
        (11.5, 0.5, 6.2, 1.15), (-8.5, -4.2, 5.8, 1.3), (2.5, -4.5, 5.5, 1.1),
    ]:
        Z(mx, my, 0.0, mh * 0.65, mr, C_SNOW, 10, mr * 0.72)
        Z(mx, my, mh * 0.65, mh * 0.35, mr * 0.72, C_SNOW, 10, mr * 0.28)
    for p0, p1, r0, r1 in [
        ((-15.5, -4.8, 0.0), (-13.8, -3.5, 5.2), 2.3, 0.45),
        ((-16.2, 4.2, 0.0), (-14.2, 3.0, 5.6), 2.5, 0.5),
        ((-9.2, 6.2, 0.0), (-8.0, 4.5, 4.6), 2.2, 0.4),
        ((-2.0, 6.4, 0.0), (-1.5, 4.8, 4.0), 2.0, 0.38),
        ((-11.8, -6.2, 0.0), (-10.8, -4.5, 3.6), 2.0, 0.38),
        ((6.5, 5.8, 0.0), (5.8, 4.6, 3.2), 1.9, 0.35),
    ]:
        tube(p0, p1, r0, C_ICE, 5, r1)
    return finish()


def build_lake_signal_tower():
    """Tall landmark signal lamp tower readable from 150-300 studs!"""
    begin("LakeSignalTower", s=404)
    # Four tapered heavy timber trestle legs from base ±6.4 up to platform ±3.6 at z=26
    bx, tx, top_z = 6.4, 3.6, 26.0
    for sx in S:
        for sy in S:
            beam((sx * bx, sy * bx, 0.0), (sx * tx, sy * tx, top_z), 0.58, C_WOOD_DARK, 6)
            # Stone/slate pier footing at base
            Z(sx * bx, sy * bx, 0.0, 1.8, 1.35, C_SLATE, 6, 1.05)
            Z(sx * bx, sy * bx, 1.8, 0.35, 1.08, C_SNOW, 6)
    # Three tiers of horizontal girts & crisp X-bracing
    levels = [0.5, 8.8, 17.2, top_z]
    for z0, z1 in zip(levels[:-1], levels[1:]):
        t0, t1 = z0 / top_z, z1 / top_z
        w0 = bx + (tx - bx) * t0
        w1 = bx + (tx - bx) * t1
        for s in S:
            beam((-w1, s * w1, z1), (w1, s * w1, z1), 0.34, C_WOOD_MED)
            beam((s * w1, -w1, z1), (s * w1, w1, z1), 0.34, C_WOOD_MED)
            # X braces
            beam((-w0, s * w0, z0), (w1, s * w1, z1), 0.24, C_WOOD_DARK)
            beam((w0, s * w0, z0), (-w1, s * w1, z1), 0.24, C_WOOD_DARK)
            beam((s * w0, -w0, z0), (s * w1, w1, z1), 0.24, C_WOOD_DARK)
            beam((s * w0, w0, z0), (s * w1, -w1, z1), 0.24, C_WOOD_DARK)

    # Vertical wooden access ladder on front-left (-Y)
    for sx in S:
        beam((sx * 1.15, -bx - 0.1, 0.0), (sx * 1.15, -tx - 0.3, top_z), 0.18, C_IRON)
    for i in range(18):
        t = (i + 0.5) / 18.0
        yy = -bx - 0.1 + (-tx - 0.3 - (-bx - 0.1)) * t
        zz = t * top_z
        beam((-1.15, yy, zz), (1.15, yy, zz), 0.11, C_WOOD_LIGHT)

    # Elevated balcony deck with snow-capped railings
    B(0.0, 0.0, top_z + 0.4, 12.2, 12.2, 0.8, C_WOOD_DARK)
    for s in S:
        rail((-5.7, s * 5.7), (5.7, s * 5.7), top_z + 0.8)
        rail((s * 5.7, -5.7), (s * 5.7, 5.7), top_z + 0.8)
    icicle_row(-5.8, -6.1, 5.8, -6.1, top_z + 0.1, count=7, min_len=0.8, max_len=2.1, r_base=0.14)

    # Big luminous octagonal signal lamp house!
    lz = top_z + 0.8
    Z(0.0, 0.0, lz, 2.2, 3.8, C_RUST, 8, 3.5)
    Z(0.0, 0.0, lz + 2.2, 0.45, 3.85, C_BRASS, 8)
    part("Lamp_Signal")
    Z(0.0, 0.0, lz + 2.65, 6.2, 2.85, C_LANTERN, 8)
    obj("LakeSignalTower")
    # Brass corner mullions protecting the glowing lens
    for a in range(8):
        ang = a * pi / 4
        Z(3.05 * cos(ang), 3.05 * sin(ang), lz + 2.6, 6.3, 0.19, C_IRON, 5)
    Z(0.0, 0.0, lz + 5.7, 0.28, 3.2, C_BRASS, 8)
    # Steep peaked roof with snow cap & finial spire
    Z(0.0, 0.0, lz + 8.85, 4.6, 4.4, C_DEEP_TEAL, 8, 0.35)
    Z(0.0, 0.0, lz + 9.45, 4.2, 4.55, C_SNOW, 8, 0.42)
    Z(0.0, 0.0, lz + 13.4, 2.6, 0.24, C_BRASS, 6, 0.08)
    Z(0.0, 0.0, lz + 15.6, 0.85, 0.52, C_BRASS, 8, 0.1)

    # Snow drift anchored around base footing
    snow_drift_blob(-3.2, 2.8, 0.0, rx=4.2, ry=3.6, h=1.05)
    snow_drift_blob(3.4, -2.5, 0.0, rx=3.8, ry=3.4, h=0.95)
    return finish()


# --- PROPS ---

def build_row_boat():
    begin("RowBoat", s=501)
    L, W = 12.8, 4.8
    # Solid full-length keel stem beam closing bottom bow/stern seams
    B(0.0, 0.0, 0.24, 0.58, L + 0.2, 0.48, C_WOOD_DARK)
    # Curved planked hull (bottom sits at z=0)
    n_seg = 8
    for i in range(n_seg):
        t0 = (i / n_seg) * 2 - 1
        t1 = ((i + 1) / n_seg) * 2 - 1
        w0 = W * 0.5 * max(0.18, cos(t0 * pi * 0.46))
        w1 = W * 0.5 * max(0.18, cos(t1 * pi * 0.46))
        y0, y1 = t0 * L / 2, t1 * L / 2
        h0 = 2.0 + 0.55 * t0 * t0
        h1 = 2.0 + 0.55 * t1 * t1
        # Solid lower keel floor plank
        B(0.0, (y0 + y1) / 2, 0.22, max(w0, w1) * 1.48, (y1 - y0) + 0.16, 0.44, C_WOOD_DARK)
        for s in S:
            # Angled hull side strakes meeting keel cleanly at bow/stern (no daylight sliver!)
            b0 = s * w0 * 0.32 * max(0.1, 1.0 - abs(t0) * 0.8)
            b1 = s * w1 * 0.32 * max(0.1, 1.0 - abs(t1) * 0.8)
            face([(b0, y0, 0.08), (b1, y1, 0.08),
                  (s * w1, y1, h1), (s * w0, y0, h0)],
                 C_LAKE_BLUE if i % 2 == 0 else C_WOOD_MED, [s * 0.9, 0, -0.35])
            face([(b0, y0, 0.08), (s * w0, y0, h0),
                  (s * w1, y1, h1), (b1, y1, 0.08)],
                 C_WOOD_LIGHT, [-s * 0.9, 0, 0.35])
            beam((s * w0, y0, h0), (s * w1, y1, h1), 0.18, C_WOOD_DARK)
    # Bow and stern transoms
    for sy in S:
        B(0.0, sy * (L / 2 - 0.12), 1.45, 1.15, 0.36, 2.2, C_WOOD_DARK)
    # Brass bow mooring ring
    Z(0.0, -L / 2 - 0.25, 1.9, 0.45, 0.28, C_BRASS, 6)
    # 3 wooden thwart benches
    for by, bw in [(-2.6, 3.6), (0.0, 4.1), (2.8, 3.5)]:
        B(0.0, by, 1.38, bw, 1.15, 0.26, C_WOOD_LIGHT, 0.04)
    # Two wooden oars resting diagonally inside
    for sx in S:
        tube((sx * 0.9, -3.8, 1.55), (sx * 1.1, 3.6, 1.55), 0.11, C_CREAM, 6)
        B(sx * 1.1, 4.1, 1.58, 0.62, 1.65, 0.14, C_RUST)
    # Light snow patch in bow seat
    snow_drift_blob(0.0, -3.8, 0.25, rx=1.4, ry=1.4, h=0.55)
    return finish()


def build_ice_hole():
    begin("IceHole", s=502)
    # Dark cold water center disc
    Z(0.0, 0.0, 0.0, 0.18, 2.75, C_WATER, 12)
    # Ring of chunky carved ice blocks surrounding hole
    n = 12
    for i in range(n):
        a = i * 2 * pi / n
        r = 3.25
        rr = 0.85 + 0.18 * sin(i * 2.3)
        Z(r * cos(a), r * sin(a), 0.0, 0.55 + 0.22 * cos(i * 1.7), rr, C_ICE, 6, rr * 0.78)
        if i % 2 == 0:
            Z((r + 0.75) * cos(a), (r + 0.75) * sin(a), 0.0, 0.72, 1.05, C_SNOW, 7, 0.55)
    # Wooden A-frame fishing rod stand beside hole
    sx, sy = -3.4, 2.1
    beam((sx - 0.8, sy, 0.0), (sx, sy, 2.4), 0.16, C_WOOD_DARK)
    beam((sx + 0.8, sy, 0.0), (sx, sy, 2.4), 0.16, C_WOOD_DARK)
    beam((sx, sy - 0.7, 0.0), (sx, sy, 2.4), 0.16, C_WOOD_DARK)
    fishing_rod(sx - 0.5, sy + 0.3, 1.9, angle=0.55, yaw=-0.52, length=5.4)
    # Small wooden stool + bait bucket
    Z(2.8, 2.5, 0.0, 1.65, 0.18, C_WOOD_DARK, 6)
    Z(2.8, 2.5, 1.62, 0.26, 0.88, C_WOOD_LIGHT, 8)
    Z(-2.6, -2.5, 0.0, 1.35, 0.65, C_RUST, 8, 0.78)
    Z(-2.6, -2.5, 1.32, 0.16, 0.76, C_IRON, 8)
    return finish()


def build_fish_rack():
    begin("FishRack", s=503)
    # Two timber A-frames linked by horizontal drying bars
    for sx in S:
        x = sx * 4.4
        beam((x, -2.2, 0.0), (x, 0.0, 7.6), 0.34, C_WOOD_DARK)
        beam((x, 2.2, 0.0), (x, 0.0, 7.6), 0.34, C_WOOD_DARK)
        beam((x, -1.35, 3.0), (x, 1.35, 3.0), 0.24, C_WOOD_MED)
    # Top ridge bar & lower hanging bars
    beam((-5.2, 0.0, 7.35), (5.2, 0.0, 7.35), 0.26, C_WOOD_MED)
    beam((-4.8, -0.7, 4.9), (4.8, -0.7, 4.9), 0.18, C_WOOD_LIGHT)
    beam((-4.8, 0.7, 4.9), (4.8, 0.7, 4.9), 0.18, C_WOOD_LIGHT)
    # Snow cap strip along ridge bar
    B(0.0, 0.0, 7.72, 10.6, 0.85, 0.38, C_SNOW, 0.12)
    # Hanging stylized wooden/silver-blue fish silhouettes!
    for i in range(6):
        fx = -3.4 + i * 1.35
        fy = -0.7 if i % 2 == 0 else 0.7
        Z(fx, fy, 4.05, 0.92, 0.06, C_CREAM, 4)
        B(fx, fy, 3.35, 0.34, 0.52, 1.55, C_LAKE_BLUE if i % 2 == 0 else C_SLATE, 0.08)
        # Tail fin
        rot_box(fx, fy, 2.4, 0.24, 0.68, 0.52, C_TEAL, rx=0.25)
    # Crate tucked flush against left A-frame leg
    crate_bin(-3.9, 0.0, 0.0, w=2.6, d=2.8, h=1.4, c=C_WOOD_MED)
    return finish()


def build_pier_straight():
    begin("Pier_Straight", s=504)
    L, W, h = 16.0, 10.0, 2.8
    # 4 heavy pilings with ice collars & X-bracing
    for sx in S:
        for sy in S:
            px, py = sx * 6.4, sy * 4.2
            Z(px, py, 0.0, h + 1.8, 0.68, C_WOOD_DARK, 8)
            Z(px, py, 0.0, 0.55, 0.92, C_ICE, 8)
            Z(px, py, h + 1.8, 0.28, 0.76, C_SNOW, 8)
    for sx in S:
        beam((sx * 6.4, -4.2, 0.6), (sx * 6.4, 4.2, h - 0.3), 0.24, C_WOOD_MED)
        beam((sx * 6.4, 4.2, 0.6), (sx * 6.4, -4.2, h - 0.3), 0.24, C_WOOD_MED)
    # Stringers & uneven deck planks
    for sy in S:
        B(0.0, sy * 4.0, h - 0.4, L, 0.75, 0.72, C_WOOD_DARK)
    n_planks = 12
    pw = L / n_planks
    for i in range(n_planks):
        px = -L / 2 + (i + 0.5) * pw
        jy = 0.08 * sin(i * 2.1)
        B(px, jy, h, pw - 0.08, W + 0.3, 0.38, C_WOOD_LIGHT if i % 2 == 0 else C_WOOD_MED)
    # Low side curb rails
    for sy in S:
        B(0.0, sy * 4.65, h + 0.35, L, 0.55, 0.42, C_WOOD_DARK)
    # Snow patches
    snow_drift_blob(-4.5, -3.5, h + 0.12, rx=2.2, ry=1.6, h=0.42)
    snow_drift_blob(4.2, 3.4, h + 0.12, rx=2.4, ry=1.5, h=0.38)
    return finish()


def build_pier_end():
    begin("Pier_End", s=505)
    L, W, h = 14.0, 14.0, 2.8
    for sx in S:
        for sy in S:
            px, py = sx * 5.8, sy * 5.8
            ph = h + (5.8 if sx == 1 and sy == -1 else 2.2)
            Z(px, py, 0.0, ph, 0.75, C_WOOD_DARK, 8)
            Z(px, py, 0.0, 0.6, 1.0, C_ICE, 8)
            if sx == 1 and sy == -1:
                # Tall corner lantern post!
                B(px - 0.9, py, ph - 0.3, 2.0, 0.34, 0.34, C_IRON)
                lantern(px - 1.6, py, ph - 2.2, scale=0.82)
            else:
                Z(px, py, ph, 0.3, 0.84, C_SNOW, 8)
    for sy in S:
        B(0.0, sy * 5.4, h - 0.4, L, 0.8, 0.72, C_WOOD_DARK)
    n_planks = 10
    pw = L / n_planks
    for i in range(n_planks):
        px = -L / 2 + (i + 0.5) * pw
        B(px, 0.0, h, pw - 0.08, W + 0.2, 0.38, C_WOOD_LIGHT if i % 2 == 0 else C_WOOD_MED)
    # Mooring bollards & coiled rope
    for sx in S:
        Z(sx * 4.2, -5.8, h + 0.15, 1.45, 0.45, C_IRON, 8)
        Z(sx * 4.2, -5.8, h + 1.55, 0.24, 0.62, C_BRASS, 8)
    rope_coil(-3.5, 3.6, h + 0.18, r=0.95, turns=3)
    crate_bin(-4.2, -2.5, h + 0.18, w=2.6, d=2.2, h=1.6, c=C_WOOD_MED)
    snow_drift_blob(2.8, 4.2, h + 0.12, rx=2.6, ry=2.0, h=0.5)
    return finish()


def build_ice_slab_a():
    begin("IceSlab_A", s=506)
    Z(0.0, 0.0, 0.0, 1.8, 7.6, C_ICE, 7, 6.2)
    Z(2.8, 1.8, 0.0, 1.15, 4.8, C_ICE, 6, 3.8)
    Z(-3.2, -1.6, 0.0, 2.35, 4.6, C_ICE, 6, 3.5)
    Z(0.0, 0.0, 1.78, 0.32, 5.8, C_SNOW, 7, 4.2)
    Z(-3.2, -1.6, 2.32, 0.28, 3.3, C_SNOW, 6, 2.1)
    return finish()


def build_ice_slab_b():
    begin("IceSlab_B", s=507)
    Z(0.0, 0.0, 0.0, 1.4, 9.8, C_ICE, 8, 8.2)
    Z(5.5, -1.8, 0.0, 2.2, 5.6, C_ICE, 7, 4.2)
    Z(-5.2, 2.2, 0.0, 1.9, 5.2, C_ICE, 6, 3.8)
    rot_box(2.4, 1.5, 1.6, 6.2, 4.8, 1.2, C_ICE, rx=0.14, ry=-0.12, rz=0.3)
    Z(0.0, 0.0, 1.38, 0.32, 7.6, C_SNOW, 8, 5.4)
    Z(5.5, -1.8, 2.18, 0.28, 3.9, C_SNOW, 7, 2.4)
    return finish()


def build_pressure_ridge():
    begin("PressureRidge", s=508)
    # Dramatic jagged vertical shoved ice shards for strong frozen-lake silhouettes!
    shards = [
        ((0.0, 0.0, 0.0), (0.6, -0.8, 11.4), 3.6, 0.65),
        ((-4.2, -0.6, 0.0), (-5.2, -1.2, 8.6), 3.1, 0.55),
        ((4.5, 0.5, 0.0), (5.8, 1.0, 9.2), 3.2, 0.5),
        ((-2.2, 2.2, 0.0), (-2.6, 3.0, 6.8), 2.8, 0.45),
        ((2.6, -2.0, 0.0), (3.4, -2.8, 6.4), 2.6, 0.48),
        ((-7.6, 0.4, 0.0), (-8.8, 0.2, 5.2), 2.4, 0.42),
        ((8.2, -0.6, 0.0), (9.5, -0.9, 5.6), 2.5, 0.42),
    ]
    for p0, p1, r0, r1 in shards:
        tube(p0, p1, r0, C_ICE, 5, r1)
    for mx, my, mr, mh in [(-4.8, 0.0, 5.2, 1.8), (0.0, 0.0, 5.8, 2.2), (5.2, 0.2, 5.0, 1.7)]:
        Z(mx, my, 0.0, mh * 0.65, mr, C_SNOW, 9, mr * 0.68)
        Z(mx, my, mh * 0.65, mh * 0.35, mr * 0.68, C_SNOW, 9, mr * 0.22)
    return finish()


def build_reed_clump():
    begin("ReedClump", s=509)
    Z(0.0, 0.0, 0.0, 0.65, 2.1, C_SNOW, 8, 1.45)
    Z(0.0, 0.0, 0.0, 0.32, 2.35, C_ICE, 8, 1.9)
    for i in range(11):
        a = i * 2.39
        r = 0.25 + (i % 4) * 0.34
        bx, by = r * cos(a), r * sin(a)
        h = 3.2 + (i % 5) * 0.72
        tx, ty = bx * 1.45, by * 1.45
        tube((bx, by, 0.2), (tx, ty, h), 0.1, C_CREAM if i % 2 == 0 else C_WOOD_LIGHT, 5, 0.06)
        if i % 2 == 0:
            # Cattail head
            tube((bx + (tx - bx) * 0.72, by + (ty - by) * 0.72, h * 0.72),
                 (bx + (tx - bx) * 0.94, by + (ty - by) * 0.94, h * 0.94),
                 0.22, C_WOOD_DARK, 6, 0.18)
    return finish()


def build_buoy():
    begin("Buoy", s=510)
    # Tilted vintage red/cream channel buoy with ice collar & top amber beacon
    body_nodes = []
    def track(nk):
        if nk not in body_nodes:
            body_nodes.append(nk)
    obj("Buoy_Body")
    track(kitlib.key)
    Z(0.0, 0.0, 0.4, 2.6, 2.4, C_RUST, 10, 2.0)
    Z(0.0, 0.0, 2.8, 0.45, 2.15, C_CREAM, 10)
    # Tapered iron cage
    for a in range(4):
        ang = a * pi / 2
        beam((1.65 * cos(ang), 1.65 * sin(ang), 3.1), (0.65 * cos(ang), 0.65 * sin(ang), 8.2), 0.16, C_IRON)
    Z(0.0, 0.0, 5.6, 0.3, 1.35, C_RUST, 8)
    Z(0.0, 0.0, 8.2, 0.42, 0.98, C_IRON, 8)
    part("Glow")
    track(kitlib.key)
    Z(0.0, 0.0, 8.62, 1.45, 0.68, C_LANTERN, 8)
    obj("Buoy_Body")
    Z(0.0, 0.0, 10.05, 0.65, 0.95, C_RUST, 8, 0.18)
    transform_all(rot_matrix(rx=radians(6.5), ry=radians(-8.0)), offset=(0.0, 0.0, 0.0), nodes=body_nodes)
    # Ice collar grounded flush on z=0
    obj("Buoy")
    Z(0.0, 0.0, 0.0, 0.85, 3.05, C_ICE, 9, 2.55)
    Z(0.0, 0.0, 0.82, 0.28, 2.7, C_SNOW, 9, 2.2)
    return finish()


def build_ice_warning_sign():
    """Post sign with PICTURE SYMBOL ONLY (no text!): bold warning triangle with jagged cracked-ice emblem."""
    begin("IceWarningSign", s=511)
    # Timber post anchored in snow mound
    snow_drift_blob(0.0, 0.0, 0.0, rx=1.8, ry=1.6, h=0.68)
    post(0.0, 0.0, 0.0, 9.2, c=C_WOOD_DARK, w=0.68)
    # Little snow-capped crossbeam hood
    B(0.0, 0.0, 9.25, 4.6, 1.1, 0.5, C_WOOD_DARK)
    B(0.0, 0.0, 9.62, 4.8, 1.25, 0.36, C_SNOW, 0.1)
    # Diamond/triangle warning signboard facing -Y
    # Back wooden board
    B(0.0, -0.45, 6.75, 4.4, 0.38, 4.2, C_WOOD_DARK)
    # Bold triangular hazard border flush on front of board (NO TEXT!)
    face([(-1.95, -0.63, 4.95), (1.95, -0.63, 4.95), (0.0, -0.63, 8.65)], C_RUST, [0, -1, 0])
    face([(-1.42, -0.69, 5.25), (1.42, -0.69, 5.25), (0.0, -0.69, 8.15)], C_CREAM, [0, -1, 0])
    # Pure picture symbol: blue cracked-ice zigzag line + bold dark iron exclamation icon (NO TEXT!)
    B(0.0, -0.74, 6.85, 0.36, 0.16, 1.25, C_IRON)
    B(0.0, -0.74, 5.82, 0.38, 0.16, 0.38, C_IRON)
    beam((-0.95, -0.72, 5.42), (-0.42, -0.72, 5.68), 0.11, C_LAKE_BLUE)
    beam((0.42, -0.72, 5.68), (0.95, -0.72, 5.42), 0.11, C_LAKE_BLUE)
    return finish()


if __name__ == "__main__":
    build_fishing_hut_b()
    build_fishing_hut_c()
    build_wrecked_train_engine()
    build_lake_signal_tower()
    build_row_boat()
    build_ice_hole()
    build_fish_rack()
    build_pier_straight()
    build_pier_end()
    build_ice_slab_a()
    build_ice_slab_b()
    build_pressure_ridge()
    build_reed_clump()
    build_buoy()
    build_ice_warning_sign()
