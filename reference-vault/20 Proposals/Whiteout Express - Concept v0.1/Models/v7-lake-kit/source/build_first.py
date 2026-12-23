"""Build FishingHut_A and WreckedTrain_Car first for honest comparison with v6-forest-kit."""
from math import cos, pi, sin, radians
import kitlib
from kitlib import (
    A, B, S, Z, beam, bench, begin, barrel, corner_trim, cot, crate_bin,
    finish, fishing_rod, gable_fill, icicle_row, lantern, obj, part,
    plank_wall_x, plank_wall_y, post, ridge_roof, rope_coil, rot_box,
    rot_matrix, shelf_rack, slat, snow_drift_blob, snow_roof, stove,
    transform_all, tube, wall_bracket_lamp, window_frame,
    C_BRASS, C_CREAM, C_DEEP_TEAL, C_FLAME_G, C_FLAME_O, C_GLASS, C_ICE,
    C_IRON, C_LAKE_BLUE, C_LANTERN, C_PARCHMENT, C_PLAID, C_RUST, C_SLATE,
    C_SNOW, C_TEAL, C_WATER, C_WOOD_DARK, C_WOOD_LIGHT, C_WOOD_MED,
)


def build_fishing_hut_a():
    begin("FishingHut_A", s=101)
    fz = 1.25  # floor top elevation
    hw, hd = 6.6, 6.8  # interior clear ~12.4 x 12.8 (>11!)

    # Heavy timber skids underneath (running along Y)
    for sx in S:
        kx = sx * 4.8
        B(kx, 0.0, 0.42, 1.15, 16.4, 0.84, C_WOOD_DARK, 0.08)
        # Curved turned-up tips at both ends
        for sy in S:
            tube((kx, sy * 8.1, 0.42), (kx, sy * 9.5, 1.38), 0.56, C_WOOD_DARK, 6, 0.36)
            B(kx, sy * 8.2, 0.42, 1.25, 0.45, 0.92, C_IRON)
            # Tow ring bar on front
            if sy == -1:
                Z(kx, sy * 9.45, 1.15, 0.55, 0.14, C_BRASS, 6)
        # Cross sleepers
        for y in [-5.4, 0.0, 5.4]:
            B(0.0, y, 0.9, 12.2, 0.9, 0.55, C_WOOD_MED)

    # Front tow crossbar connecting both skids
    beam((-4.8, -8.5, 0.72), (4.8, -8.5, 0.72), 0.28, C_IRON)

    # Planked floor deck (individual boards with slight depth variation)
    n_boards = 12
    bw = (hw * 2 + 0.6) / n_boards
    for i in range(n_boards):
        bx = -(hw + 0.3) + (i + 0.5) * bw
        B(bx, 0.0, fz - 0.18, bw - 0.04, hd * 2 + 0.6, 0.36, C_WOOD_LIGHT if i % 2 == 0 else C_WOOD_MED)

    # Small front entry porch lip + step
    B(0.0, -hd - 1.35, fz - 0.22, 7.8, 2.2, 0.42, C_WOOD_MED)
    B(0.0, -hd - 2.65, 0.48, 7.2, 1.4, 0.68, C_WOOD_DARK)
    # Tow-rope coil on porch corner
    rope_coil(-2.6, -hd - 1.4, fz - 0.02, r=0.62, turns=2)

    # Exterior walls (dusty lake blue, real hollow openings)
    wh = 9.4
    # Front wall (-Y): centered door 5.4 wide x 8.4 high
    plank_wall_y(0.0, -hd, fz, hw * 2, wh, c=C_LAKE_BLUE, door_w=5.4, door_h=8.4, shutter_c=C_TEAL, face_dir=-1)
    # Rear wall (+Y): window
    plank_wall_y(0.0, hd, fz, hw * 2, wh, c=C_LAKE_BLUE, windows=[(0.0, fz + 5.1, 4.2, 3.6)], shutter_c=C_TEAL, face_dir=1)
    # Left wall (-X): window
    plank_wall_x(-hw, 0.0, fz, hd * 2, wh, c=C_LAKE_BLUE, windows=[(-0.2, fz + 5.1, 4.2, 3.6)], shutter_c=C_TEAL, face_dir=-1)
    # Right wall (+X): window
    plank_wall_x(hw, 0.0, fz, hd * 2, wh, c=C_LAKE_BLUE, windows=[(-0.2, fz + 5.1, 4.2, 3.6)], shutter_c=C_TEAL, face_dir=1)

    # Corner alternating trim quoins
    for sx in S:
        for sy in S:
            corner_trim(sx * (hw + 0.06), sy * (hd + 0.06), fz, wh, c1=C_WOOD_DARK, c2=C_WOOD_LIGHT)

    # Baseboard skirting around hut
    for sy in S:
        if sy == 1:
            B(0.0, sy * (hd + 0.42), fz + 0.35, hw * 2 + 0.8, 0.28, 0.7, C_WOOD_DARK)
        else:
            for sx in S:
                B(sx * (hw / 2 + 1.45), sy * (hd + 0.42), fz + 0.35, hw - 2.9, 0.28, 0.7, C_WOOD_DARK)

    # Gable fills front and back
    for sy in S:
        gable_fill(hw + 0.25, sy * hd, fz + wh - 0.15, 4.5, C_LAKE_BLUE, thickness=0.72)

    # Small pitched porch hood over front doorway
    B(0.0, -hd - 1.55, fz + wh - 0.3, 8.2, 2.9, 0.45, C_WOOD_DARK)
    B(0.0, -hd - 1.62, fz + wh + 0.18, 8.6, 3.2, 0.56, C_SNOW, 0.16)
    for sx in S:
        beam((sx * 3.6, -hd - 2.4, fz + wh - 0.5), (sx * 3.6, -hd - 0.2, fz + wh - 2.1), 0.24, C_WOOD_DARK)
    icicle_row(-3.6, -hd - 2.9, 3.6, -hd - 2.9, fz + wh - 0.4, count=5, min_len=0.6, max_len=1.5, r_base=0.14)

    # Roof with snow blanket and icicles
    snow_roof(hw + 0.2, hd + 0.3, 0.0, fz + wh + 0.15, 4.6, accent=C_TEAL, icicle_n=8)

    # Front wall-mounted warm lantern next to door
    wall_bracket_lamp(3.9, -hd - 0.35, fz + 6.9, face_dir=-1, scale=0.78)

    # Side mounted ice auger / wood bin exterior storytelling
    crate_bin(-hw - 1.45, 2.8, fz - 0.2, w=2.2, d=4.2, h=2.0, c=C_WOOD_MED)
    for i in range(4):
        tube((-hw - 1.45, 1.4 + i * 0.9, fz + 1.5), (-hw - 1.45, 1.9 + i * 0.9, fz + 2.5), 0.32, C_WOOD_DARK, 6)
    barrel(hw + 1.08, 3.8, 0.0, h=3.1, r=1.05, c=C_WOOD_MED)
    B(hw + 1.08, 3.8, 3.18, 1.75, 1.75, 0.3, C_SNOW, 0.12)

    # Interior: potbelly stove + flue piercing roof cleanly
    stove(3.9, 3.9, fz, h=14.6, pipe_r=0.52)

    # Interior: ice fishing hole framed in left floor corner (non-blocking path to center/stove)
    hx, hy = -3.3, 1.2
    B(hx, hy, fz + 0.06, 3.1, 3.1, 0.16, C_WOOD_DARK)
    B(hx, hy, fz + 0.12, 2.4, 2.4, 0.14, C_ICE)
    B(hx, hy, fz + 0.15, 1.85, 1.85, 0.1, C_WATER)
    # Small fishing stool & leaning rod
    Z(hx - 1.5, hy + 2.1, fz, 1.7, 0.16, C_WOOD_DARK, 6)
    Z(hx - 1.5, hy + 2.1, fz + 1.65, 0.26, 0.85, C_WOOD_LIGHT, 8)
    fishing_rod(hx + 1.0, hy - 0.8, fz + 0.28, angle=0.82, yaw=2.25, length=3.2)

    # Interior: shelf rack on back wall, bench on left wall, tackle crate
    shelf_rack(-1.6, hd - 1.25, fz, w=5.2)
    crate_bin(3.6, -2.5, fz, w=2.5, d=2.2, h=1.55, c=C_WOOD_LIGHT)

    # Interior hanging brass lantern
    Z(0.0, 0.4, fz + 11.2, 2.8, 0.1, C_IRON, 6)
    lantern(0.0, 0.4, fz + 9.2, scale=0.72)

    # Exterior snow drifts hugging skids
    snow_drift_blob(-hw + 0.5, -3.5, 0.0, rx=2.4, ry=2.6, h=0.85)
    snow_drift_blob(hw - 0.5, -2.0, 0.0, rx=2.2, ry=2.4, h=0.75)
    return finish()


def build_wrecked_train_car():
    """Old derailed vintage clerestory passenger/baggage car, half sunk in ice, torn open side."""
    begin("WreckedTrain_Car", s=202)
    L = 33.0  # along X
    W = 12.8  # along Y (interior clear ~11.4!)
    hl, hw = L / 2, W / 2
    fz = 2.8  # floor level before sink/tilt
    wh = 9.0

    # --- Build car body nodes first, then tilt & sink them into ice bank ---
    body_nodes = []

    def track(n):
        if n not in body_nodes:
            body_nodes.append(n)

    obj("WreckedTrain_Car")
    track(kitlib.key)

    # Heavy vintage iron underframe chassis & end coupler beams
    B(0.0, 0.0, fz - 0.55, L + 0.8, W + 0.3, 1.1, C_IRON)
    for sy in S:
        B(0.0, sy * (hw - 0.4), fz - 0.9, L + 0.4, 0.75, 0.7, C_WOOD_DARK)
    for sx in S:
        B(sx * (hl + 0.9), 0.0, fz - 0.55, 1.4, W - 1.2, 1.0, C_IRON)
        # Vintage link-and-pin buffer beam & coupler
        Z(sx * (hl + 1.6), 0.0, fz - 0.55, 0.35, 0.85, C_IRON, 8)
        for sy in S:
            tube((sx * (hl + 1.1), sy * 2.8, fz - 0.55), (sx * (hl + 2.2), sy * 2.8, fz - 0.55), 0.45, C_SLATE, 8, 0.58)

    # Two vintage spoked bogies underneath (front/left bogie more exposed, right partly sunk)
    for bx in [-10.2, 10.2]:
        for sy in S:
            B(bx, sy * (hw - 1.1), 1.4, 6.2, 0.55, 1.0, C_IRON)
        for dx in [-2.0, 2.0]:
            wx = bx + dx
            tube((wx, -hw + 0.4, 1.25), (wx, hw - 0.4, 1.25), 0.28, C_IRON, 8)
            for sy in S:
                wy = sy * (hw - 0.9)
                # Wheel rim
                for k in range(10):
                    a0, a1 = k * pi / 5, (k + 1) * pi / 5
                    tube(
                        (wx + 1.45 * cos(a0), wy, 1.25 + 1.45 * sin(a0)),
                        (wx + 1.45 * cos(a1), wy, 1.25 + 1.45 * sin(a1)),
                        0.2, C_IRON, 5,
                    )
                for k in range(5):
                    a = k * 2 * pi / 5
                    tube((wx, wy, 1.25), (wx + 1.35 * cos(a), wy, 1.25 + 1.35 * sin(a)), 0.12, C_SLATE, 4)

    # Planked interior floor
    for i in range(14):
        py = -hw + 0.5 + i * (W - 1.0) / 14 + (W - 1.0) / 28
        B(0.0, py, fz + 0.16, L - 0.6, (W - 1.0) / 14 - 0.04, 0.34, C_WOOD_MED if i % 2 == 0 else C_WOOD_DARK)

    # Rear solid-ish vintage wall (+Y) with 4 arched/framed coach windows
    rear_wins = [(-11.0, fz + 5.1, 3.6, 3.8), (-3.8, fz + 5.1, 3.6, 3.8), (3.8, fz + 5.1, 3.6, 3.8), (11.0, fz + 5.1, 3.6, 3.8)]
    plank_wall_y(0.0, hw, fz + 0.2, L, wh, c=C_SLATE, thick=0.68, windows=rear_wins, shutter_c=None, face_dir=1)
    # Lower wainscoting trim strip
    B(0.0, hw + 0.38, fz + 2.8, L + 0.2, 0.24, 0.45, C_BRASS)
    B(0.0, hw + 0.38, fz + 0.8, L + 0.2, 0.24, 0.5, C_DEEP_TEAL)

    # Front wall (-Y): BIG torn open side breach (~10.5 wide x 8.2 high) for players to enter!
    # Left section (x from -16.5 to -5.5)
    plank_wall_y(-11.0, -hw, fz + 0.2, 11.0, wh, c=C_SLATE, thick=0.68, windows=[(-11.2, fz + 5.1, 3.5, 3.8)], shutter_c=None, face_dir=-1)
    # Right section (x from +5.5 to +16.5)
    plank_wall_y(11.0, -hw, fz + 0.2, 11.0, wh, c=C_SLATE, thick=0.68, windows=[(11.2, fz + 5.1, 3.5, 3.8)], shutter_c=None, face_dir=-1)
    # Jagged splintered header & torn plank stubs framing the breach
    B(0.0, -hw, fz + wh - 0.35, 11.4, 0.82, 0.9, C_WOOD_DARK)
    for k, (px, pz, ang, ln) in enumerate([
        (-5.6, fz + 1.8, 0.35, 2.1), (-5.5, fz + 4.4, -0.22, 1.8), (-5.7, fz + 6.9, 0.42, 1.6),
        (5.6, fz + 2.2, -0.32, 2.2), (5.5, fz + 5.1, 0.28, 1.7), (5.6, fz + 7.4, -0.45, 1.4),
    ]):
        rot_box(px + (-0.3 if px > 0 else 0.3), -hw - 0.05, pz, ln, 0.52, 0.58, C_WOOD_LIGHT if k % 2 == 0 else C_WOOD_MED, ry=ang)
    # Torn dangling timber board from header
    rot_box(-2.4, -hw - 0.15, fz + wh - 1.25, 0.55, 0.26, 2.6, C_WOOD_MED, ry=0.38, rx=-0.18)
    # Lower wainscoting bands on intact front sections
    for sx in S:
        B(sx * 11.0, -hw - 0.38, fz + 2.8, 11.1, 0.24, 0.45, C_BRASS)
        B(sx * 11.0, -hw - 0.38, fz + 0.8, 11.1, 0.24, 0.5, C_DEEP_TEAL)

    # End walls (-X and +X) with real enterable end vestibule doors (5.2 wide x 8.0 high)
    for sx in S:
        plank_wall_x(sx * hl, 0.0, fz + 0.2, W, wh, c=C_DEEP_TEAL, thick=0.68, door_w=5.2, door_h=8.0, shutter_c=None, face_dir=sx)
        # Vintage end iron grab rails
        for sy in S:
            Z(sx * (hl + 0.65), sy * 5.6, fz + 1.4, 5.2, 0.12, C_BRASS, 6)
            beam((sx * hl, sy * 5.6, fz + 1.4), (sx * (hl + 0.65), sy * 5.6, fz + 1.4), 0.1, C_BRASS)
            beam((sx * hl, sy * 5.6, fz + 6.6), (sx * (hl + 0.65), sy * 5.6, fz + 6.6), 0.1, C_BRASS)
        # End platform deck + steps
        B(sx * (hl + 1.1), 0.0, fz - 0.02, 2.2, W - 0.6, 0.38, C_WOOD_DARK)

    # Corner iron straps / vertical pilasters
    for sx in S:
        for sy in S:
            B(sx * hl, sy * hw, fz + wh / 2 + 0.2, 0.85, 0.85, wh + 0.2, C_IRON)
            B(sx * hl, sy * hw, fz + 2.8, 0.96, 0.96, 0.42, C_BRASS)

    # Interior structural ribs along car ceiling (omit x=0 front post so torn breach is wide open!)
    for rx in [-10.0, -5.2, 0.0, 5.2, 10.0]:
        for sy in S:
            if rx == 0.0 and sy == -1:
                continue
            B(rx, sy * (hw - 0.55), fz + wh / 2, 0.45, 0.55, wh, C_WOOD_DARK)
        B(rx, 0.0, fz + wh - 0.1, 0.48, W - 0.8, 0.55, C_WOOD_DARK)

    # Vintage CLERESTORY roof (distinctive older silhouette vs modern train!)
    rh = fz + wh + 0.2
    # Lower curved-ish eaves decks
    B(0.0, 0.0, rh + 0.35, L + 2.0, W + 1.6, 0.72, C_WOOD_DARK, 0.12)
    # Raised narrow clerestory monitor along center
    cl_w = 5.4
    B(0.0, 0.0, rh + 1.65, L - 1.2, cl_w, 2.1, C_DEEP_TEAL, 0.1)
    # Small glowing clerestory transom windows along both sides
    for sy in S:
        for cx in [-11.5, -5.8, 0.0, 5.8, 11.5]:
            part("Glass")
            track(kitlib.key)
            B(cx, sy * (cl_w / 2 + 0.04), rh + 1.65, 3.8, 0.14, 0.95, C_GLASS)
            obj("WreckedTrain_Car")
            B(cx, sy * (cl_w / 2 + 0.06), rh + 1.65, 0.2, 0.22, 1.05, C_BRASS)
    # Clerestory arched cap + thick snow blanket
    B(0.0, 0.0, rh + 2.95, L + 0.6, cl_w + 1.4, 0.65, C_IRON, 0.14)
    B(0.0, 0.0, rh + 3.55, L + 0.8, cl_w + 1.7, 0.82, C_SNOW, 0.28)
    # Snow banks on lower eaves
    for sy in S:
        B(0.0, sy * (hw / 2 + 1.8), rh + 0.92, L + 1.8, 3.8, 0.68, C_SNOW, 0.22)
        icicle_row(-hl + 0.5, sy * (hw + 0.75), hl - 0.5, sy * (hw + 0.75), rh + 0.05, count=10, min_len=0.7, max_len=2.1, r_base=0.15)

    # Interior vintage storytelling props
    bench(-10.5, 3.4, fz + 0.3, w=6.4, c_top=C_WOOD_MED)
    bench(10.5, 3.4, fz + 0.3, w=6.4, c_top=C_WOOD_MED)
    crate_bin(11.8, -2.8, fz + 0.3, w=2.8, d=2.6, h=1.8, c=C_WOOD_LIGHT)
    barrel(-12.2, -3.2, fz + 0.3, h=3.0, r=1.05, c=C_WOOD_MED)
    stove(6.2, 3.8, fz + 0.3, h=11.0, pipe_r=0.46)
    # Broken hanging brass lantern inside near torn opening
    Z(-1.6, 0.6, rh - 1.6, 1.8, 0.09, C_IRON, 6)
    lantern(-1.6, 0.6, rh - 3.3, scale=0.76)
    # Loose splintered plank ramp tilted down from torn opening to ground
    rot_box(0.0, -hw - 1.4, fz - 0.9, 5.2, 3.6, 0.4, C_WOOD_MED, rx=0.38)
    # Snow drifted right into the breach
    snow_drift_blob(0.4, -hw + 1.2, fz + 0.25, rx=3.6, ry=2.6, h=0.85)

    # Track Glass_ and Glow_ nodes created during build so they tilt together!
    for nk in list(kitlib.D.keys()):
        if nk not in body_nodes:
            body_nodes.append(nk)

    # Apply subtle dramatic derailment tilt & sink into frozen lake
    R = rot_matrix(rx=radians(5.5), ry=radians(4.2), rz=radians(0.0))
    transform_all(R, offset=(0.0, 0.0, -1.05), nodes=body_nodes)

    # Grounded sculpted ICE & SNOW collar cradling the half-sunk car (untilt, flush on z=0)
    obj("WreckedTrain_Car")
    # Overlapping organic snow mounds instead of a rectangular tray
    for mx, my, mr, mh in [
        (-13.5, 0.5, 6.8, 1.35), (-5.5, 3.8, 6.2, 1.45), (3.5, 4.2, 6.8, 1.55),
        (12.5, 1.2, 7.2, 1.65), (9.5, -3.5, 5.6, 1.2), (-9.5, -3.8, 5.2, 1.15),
        (0.0, -6.2, 4.8, 0.78), (0.0, 1.5, 6.4, 1.0),
    ]:
        Z(mx, my, 0.0, mh * 0.65, mr, C_SNOW, 10, mr * 0.72)
        Z(mx, my, mh * 0.65, mh * 0.35, mr * 0.72, C_SNOW, 10, mr * 0.28)
    # Tapered translucent jagged ice shards jutting up naturally along the sunk flanks
    shard_specs = [
        ((13.0, -6.2, 0.0), (12.2, -5.0, 4.2), 2.1, 0.45),
        ((16.8, -2.8, 0.0), (15.4, -2.2, 5.2), 2.4, 0.4),
        ((14.6, 4.8, 0.0), (13.6, 3.8, 5.8), 2.6, 0.5),
        ((7.2, 7.6, 0.0), (6.6, 5.8, 4.6), 2.5, 0.45),
        ((1.8, 7.8, 0.0), (2.2, 6.0, 4.0), 2.2, 0.38),
        ((-5.2, 7.4, 0.0), (-4.6, 5.8, 3.8), 2.1, 0.42),
        ((-12.8, 6.6, 0.0), (-11.8, 5.0, 4.4), 2.3, 0.45),
        ((-16.6, -2.5, 0.0), (-15.0, -1.8, 3.5), 2.0, 0.38),
        ((8.2, -6.8, 0.0), (7.6, -5.6, 2.8), 1.8, 0.35),
        ((-8.6, -6.6, 0.0), (-7.8, -5.5, 2.6), 1.7, 0.35),
    ]
    for p0, p1, r0, r1 in shard_specs:
        tube(p0, p1, r0, C_ICE, 5, r1)
    return finish()


if __name__ == "__main__":
    build_fishing_hut_a()
    build_wrecked_train_car()
