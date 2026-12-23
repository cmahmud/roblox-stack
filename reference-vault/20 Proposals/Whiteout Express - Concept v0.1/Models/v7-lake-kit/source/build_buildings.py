"""Build major enterable Frozen Lake buildings: LakeStationCamp, Boathouse, IslandCabin."""
from math import cos, pi, radians, sin
import kitlib
from kitlib import (
    A, B, S, Z, barrel, beam, bench, begin, corner_trim, cot, crate_bin,
    finish, fishing_rod, gable_fill, icicle_row, lantern, obj, part,
    plank_wall_x, plank_wall_y, post, rail, ridge_roof, rope_coil, rot_box,
    rot_matrix, shelf_rack, slat, snow_drift_blob, snow_roof, stair, stove,
    table, transform_all, tube, wall_bracket_lamp, window_frame,
    C_BRASS, C_CREAM, C_DEEP_TEAL, C_FLAME_G, C_FLAME_O, C_GLASS, C_ICE,
    C_IRON, C_LAKE_BLUE, C_LANTERN, C_PARCHMENT, C_PLAID, C_RUST, C_SLATE,
    C_SNOW, C_TEAL, C_WATER, C_WOOD_DARK, C_WOOD_LIGHT, C_WOOD_MED,
)


def _upturned_boat(x, y, z, length=13.5, width=4.8, hull_c=C_RUST, trim_c=C_CREAM):
    """Compact upturned wooden rowboat resting solidly on two timber sawhorses."""
    # Two sawhorses grounded at z
    for sy in [-length * 0.28, length * 0.28]:
        B(x, y + sy, z + 1.55, width * 0.78, 0.45, 0.45, C_WOOD_DARK)
        for sx in S:
            tube((x + sx * (width * 0.3), y + sy, z + 1.5), (x + sx * (width * 0.42), y + sy, z), 0.2, C_WOOD_DARK, 6)
    # Inverted hull ribs & planks
    n_seg = 7
    for i in range(n_seg):
        t0 = (i / n_seg) * 2 - 1
        t1 = ((i + 1) / n_seg) * 2 - 1
        tm = (t0 + t1) / 2
        w0 = width * 0.5 * max(0.18, cos(t0 * pi * 0.46))
        w1 = width * 0.5 * max(0.18, cos(t1 * pi * 0.46))
        y0 = y + t0 * length / 2
        y1 = y + t1 * length / 2
        h_top = z + 1.7 + 1.65 * max(0.22, cos(tm * pi * 0.42))
        h_rim = z + 1.7
        for s in S:
            # Lower hull strake
            face(
                [(x + s * w0, y0, h_rim), (x + s * w1, y1, h_rim),
                 (x + s * w1 * 0.58, y1, h_top), (x + s * w0 * 0.58, y0, h_top)],
                hull_c if i % 2 == 0 else C_WOOD_MED,
                [s * 0.85, 0.0, 0.52],
            )
            # Bottom flat keel plank
            face(
                [(x + s * w0 * 0.58, y0, h_top), (x + s * w1 * 0.58, y1, h_top),
                 (x, y1, h_top + 0.18), (x, y0, h_top + 0.18)],
                trim_c if i % 2 == 0 else hull_c,
                [0.0, 0.0, 1.0],
            )
    # Gunwale trim & ridge keel
    B(x, y, z + 3.48, 0.34, length * 0.9, 0.28, C_WOOD_DARK)
    for s in S:
        beam((x + s * width * 0.46, y - length * 0.3, z + 1.72), (x + s * width * 0.46, y + length * 0.3, z + 1.72), 0.16, C_WOOD_DARK)
    # Snow dusted along keel top
    B(x, y, z + 3.72, 1.65, length * 0.68, 0.34, C_SNOW, 0.12)


from kitlib import face  # noqa: E402


def build_lake_station_camp():
    """Low, wide warm lakeside camp station with track-side platform, big stove chimney & blank sign board."""
    begin("LakeStationCamp", s=301)
    fz = 1.4  # raised platform & interior floor top
    hw, hd = 27.0, 10.5  # interior 53 x 20 clear! Distinct low, wide silhouette vs ForestLodgeCamp!
    wh = 10.8

    # Ground foundation + heavy timber platform extending forward toward track (-Y)
    plat_front = -hd - 10.5  # -21.0
    B(0.0, -5.25, fz / 2, hw * 2 + 4.0, (hd - plat_front) + 1.0, fz, C_WOOD_DARK)
    # Individual cross-planks across the long track-side platform
    n_plat = 26
    pw = (hw * 2 + 4.0) / n_plat
    for i in range(n_plat):
        px = -(hw + 2.0) + (i + 0.5) * pw
        B(px, -hd - 5.25, fz - 0.08, pw - 0.06, 10.6, 0.28, C_WOOD_LIGHT if i % 2 == 0 else C_WOOD_MED)
    # Track-side platform edge safety stripe (cream/brass) & steps at both ends
    B(0.0, plat_front + 0.55, fz + 0.08, hw * 2 + 4.0, 0.9, 0.16, C_CREAM)
    for sx in S:
        B(sx * (hw + 2.8), plat_front + 4.8, 0.7, 1.8, 6.2, 0.7, C_WOOD_DARK)
        B(sx * (hw + 4.2), plat_front + 4.8, 0.35, 1.4, 6.2, 0.7, C_WOOD_MED)
    # Center front ramp/step down from platform toward track
    B(0.0, plat_front - 0.85, 0.65, 10.0, 1.9, 0.72, C_WOOD_DARK)

    # Interior floor planks
    B(0.0, 0.0, fz + 0.04, hw * 2 - 0.6, hd * 2 - 0.6, 0.16, C_WOOD_MED)

    # Walls: low, wide, cool dusty lake blue + slate wainscoting
    front_wins = [(-18.0, fz + 5.6, 6.2, 4.4), (-9.0, fz + 5.6, 4.4, 4.4), (9.0, fz + 5.6, 4.4, 4.4), (18.0, fz + 5.6, 6.2, 4.4)]
    plank_wall_y(0.0, -hd, fz, hw * 2, wh, c=C_LAKE_BLUE, door_w=6.2, door_h=8.6, windows=front_wins, shutter_c=C_TEAL, face_dir=-1)
    rear_wins = [(-17.0, fz + 5.6, 5.8, 4.2), (-6.0, fz + 5.6, 5.0, 4.2), (6.0, fz + 5.6, 5.0, 4.2), (17.0, fz + 5.6, 5.8, 4.2)]
    plank_wall_y(0.0, hd, fz, hw * 2, wh, c=C_LAKE_BLUE, windows=rear_wins, shutter_c=C_TEAL, face_dir=1)
    # Left end wall (-X): side door 5.4x8.4 for easy wrap-around access!
    plank_wall_x(-hw, 0.0, fz, hd * 2, wh, c=C_LAKE_BLUE, door_w=5.4, door_h=8.4, shutter_c=C_TEAL, face_dir=-1)
    # Right end wall (+X): framed side window
    plank_wall_x(hw, 0.0, fz, hd * 2, wh, c=C_LAKE_BLUE, windows=[(0.0, fz + 5.6, 5.6, 4.2)], shutter_c=C_TEAL, face_dir=1)

    # Slate stone lower wainscoting outside
    for sy in S:
        if sy == 1:
            B(0.0, sy * (hd + 0.44), fz + 0.9, hw * 2 + 0.8, 0.36, 1.8, C_SLATE)
        else:
            for sx in S:
                B(sx * (hw / 2 + 1.55), sy * (hd + 0.44), fz + 0.9, hw - 3.1, 0.36, 1.8, C_SLATE)

    # Corner timber quoins
    for sx in S:
        for sy in S:
            corner_trim(sx * (hw + 0.05), sy * (hd + 0.05), fz, wh, c1=C_WOOD_DARK, c2=C_WOOD_LIGHT)

    # Low wide main gable roof (ridge along X) with thick snow cap
    ridge_roof(hw * 2 + 0.6, hd * 2 + 0.8, fz + wh + 0.15, 7.2, accent=C_RUST, gable_c=C_LAKE_BLUE, icicle_n=10)

    # Track-side covered platform canopy awning with timber posts & diagonal braces
    canopy_y0 = plat_front + 1.0
    canopy_y1 = -hd
    for px in [-26.0, -14.0, -4.5, 4.5, 14.0, 26.0]:
        post(px, canopy_y0 + 0.4, fz, wh - 0.8, c=C_WOOD_DARK, w=0.98)
        for sx in S:
            if abs(px + sx * 3.2) < 27.5:
                beam((px, canopy_y0 + 0.4, fz + wh - 3.4), (px + sx * 3.2, canopy_y0 + 0.4, fz + wh - 0.8), 0.28, C_WOOD_MED)
        beam((px, canopy_y0 + 0.4, fz + wh - 3.2), (px, canopy_y0 + 3.0, fz + wh - 0.8), 0.26, C_WOOD_MED)
        # Hanging lantern on select platform posts
        if px in (-14.0, -4.5, 4.5, 14.0):
            lantern(px, canopy_y0 - 0.65, fz + 6.4, scale=0.78)
    # Canopy beam & sloped snow-topped roof
    B(0.0, canopy_y0 + 0.4, fz + wh - 0.8, hw * 2 + 3.0, 1.1, 0.9, C_WOOD_DARK)
    n_tier = 7
    for i in range(n_tier):
        t = i / (n_tier - 1)
        yy = canopy_y0 + 0.1 + t * (canopy_y1 - canopy_y0)
        zz = fz + wh - 0.5 + t * 2.1
        B(0.0, yy, zz, hw * 2 + 3.4, 1.65, 0.56, C_WOOD_DARK)
        B(0.0, yy, zz + 0.55, hw * 2 + 3.8, 1.72, 0.64, C_SNOW, 0.16)
    icicle_row(-hw - 1.2, canopy_y0 - 0.55, hw + 1.2, canopy_y0 - 0.55, fz + wh - 0.7, count=14, min_len=0.7, max_len=2.0, r_base=0.16)

    # Prominent BLANK SIGNBOARD on front canopy edge (text added in Roblox)
    B(0.0, canopy_y0 - 0.3, fz + wh + 2.35, 19.5, 0.85, 4.4, C_WOOD_DARK, 0.14)
    B(0.0, canopy_y0 - 0.72, fz + wh + 2.35, 18.4, 0.28, 3.6, C_BRASS, 0.08)
    B(0.0, canopy_y0 - 0.88, fz + wh + 2.35, 17.6, 0.22, 3.05, C_DEEP_TEAL, 0.06)
    for sx in S:
        B(sx * 7.8, canopy_y0 + 1.4, fz + wh + 1.8, 0.55, 3.4, 0.55, C_WOOD_DARK)

    # BIG stone & iron stove chimney on the right side (strong landmark silhouette!)
    cx, cy = 20.5, 4.8
    B(cx, cy, fz + 11.5, 5.4, 5.4, 23.0, C_SLATE, 0.18)
    for rz in [6.0, 12.0, 18.0, 22.8]:
        B(cx, cy, fz + rz, 5.85, 5.85, 0.85, C_IRON, 0.1)
    # Tapered flue hood & iron rain cap
    Z(cx, cy, fz + 23.0, 3.2, 2.3, C_IRON, 8, 1.5)
    Z(cx, cy, fz + 26.2, 1.6, 2.5, C_RUST, 8, 0.4)
    B(cx, cy, fz + 23.6, 5.9, 5.9, 0.6, C_SNOW, 0.18)
    # Fireplace/stove face inside at base of chimney
    B(cx - 2.9, cy, fz + 2.6, 0.6, 4.0, 4.4, C_IRON)
    part("Glow")
    B(cx - 3.25, cy, fz + 2.2, 0.22, 2.8, 2.4, C_FLAME_O)
    B(cx - 3.3, cy, fz + 1.85, 0.2, 2.0, 1.4, C_FLAME_G)
    obj("LakeStationCamp")
    for k in range(-2, 3):
        B(cx - 3.36, cy + k * 0.52, fz + 2.2, 0.12, 0.14, 2.6, C_IRON)

    # Platform exterior props (benches, luggage crates, barrels, rope coil)
    for bx in [-19.5, 19.5]:
        bench(bx, -hd - 2.4, fz, w=7.2, c_top=C_WOOD_LIGHT)
    crate_bin(-10.5, -hd - 2.8, fz, w=3.2, d=2.6, h=2.0, c=C_WOOD_MED)
    barrel(-13.8, -hd - 2.6, fz, h=3.2, r=1.08, c=C_WOOD_MED)
    rope_coil(10.8, -hd - 2.6, fz, r=0.85, turns=3)

    # Interior: ticket/supply counter, shelves, waiting room benches, tables, rug, hanging lanterns
    B(-12.5, 2.5, fz + 2.1, 11.0, 3.0, 4.0, C_DEEP_TEAL)
    B(-12.5, 2.5, fz + 4.2, 11.8, 3.6, 0.45, C_WOOD_LIGHT, 0.08)
    B(-12.5, 0.9, fz + 2.1, 10.6, 0.22, 0.35, C_BRASS)
    shelf_rack(-16.5, hd - 1.5, fz, w=7.2)
    shelf_rack(-2.0, hd - 1.5, fz, w=7.2)
    table(8.5, 3.5, fz, w=8.2, d=4.4, h=3.1)
    bench(8.5, -1.2, fz, w=6.8)
    bench(8.5, 7.6, fz, w=6.8)
    # Warm rug inside doorway
    B(0.0, -3.2, fz + 0.14, 8.6, 11.0, 0.14, C_PLAID)
    # Two interior hanging brass lanterns
    for lx in [-10.5, 10.5]:
        Z(lx, 0.0, fz + 11.6, 3.6, 0.12, C_IRON, 6)
        lantern(lx, 0.0, fz + 9.4, scale=0.85)
    # Small loot crate near left side door
    crate_bin(-22.5, -5.2, fz, w=3.0, d=2.6, h=1.8, c=C_WOOD_LIGHT)

    return finish()


def build_boathouse():
    """Larger enterable loot building: huge open water-side double doors, upturned boat, loft with stairs."""
    begin("Boathouse", s=302)
    fz = 1.2
    hw, hd = 19.0, 17.0  # interior 37 x 33 clear!
    wh = 19.5  # tall enough for loft gallery + headroom!
    loft_z = fz + 10.6

    # Heavy piling foundation underneath (reads like lakeside boathouse over ice/water!)
    for px in [-17.5, -6.0, 6.0, 17.5]:
        for py in [-16.0, -5.0, 6.0, 16.0]:
            Z(px, py, 0.0, fz, 1.05, C_WOOD_DARK, 8)
            Z(px, py, 0.0, 0.45, 1.28, C_ICE, 8)
    # Floor deck + framed water slipway trench on the right-center side (-X is stair/work, +X center is slipway!)
    B(0.0, 0.0, fz - 0.2, hw * 2 + 1.4, hd * 2 + 1.4, 0.42, C_WOOD_DARK)
    # Dark cold water strip visible inside the boat slipway (flat, recessed feel, flush on deck)
    B(4.5, -3.5, fz + 0.04, 10.5, 22.0, 0.14, C_WOOD_DARK)
    B(4.5, -3.5, fz + 0.08, 9.2, 20.8, 0.12, C_WATER)
    for sx in S:
        B(4.5 + sx * 4.8, -3.5, fz + 0.12, 0.55, 21.4, 0.22, C_ICE)
    # Short entry dock apron extending forward (-Y)
    B(0.0, -hd - 3.6, fz - 0.2, hw * 2 + 1.4, 6.8, 0.42, C_WOOD_MED)
    for px in [-16.5, -6.0, 6.0, 16.5]:
        Z(px, -hd - 6.2, 0.0, fz + 3.2, 0.85, C_WOOD_DARK, 8)
        Z(px, -hd - 6.2, fz + 3.2, 0.28, 0.96, C_SNOW, 8)
    rope_coil(-14.0, -hd - 4.2, fz - 0.05, r=0.88, turns=3)

    # Front wall (-Y): HUGE open double water-side doors (12.0 wide x 12.2 high) framed by swung-open wooden door leaves!
    plank_wall_y(0.0, -hd, fz, hw * 2, wh, c=C_TEAL, door_w=12.4, door_h=12.4, door_x=2.5,
                 windows=[(-11.5, fz + 5.8, 4.8, 4.2), (-11.5, loft_z + 4.4, 4.4, 3.6), (13.8, loft_z + 4.4, 4.2, 3.6)],
                 shutter_c=C_LAKE_BLUE, face_dir=-1)
    # Open folded double barn/boathouse door leaves pinned beside the big opening
    for s in S:
        dx = 2.5 + s * 8.2
        B(dx, -hd - 0.72, fz + 6.1, 3.8, 0.36, 12.0, C_RUST)
        beam((dx - s * 1.6, -hd - 0.95, fz + 0.6), (dx + s * 1.6, -hd - 0.95, fz + 11.4), 0.16, C_WOOD_DARK)
        beam((dx + s * 1.6, -hd - 0.95, fz + 0.6), (dx - s * 1.6, -hd - 0.95, fz + 11.4), 0.16, C_WOOD_DARK)
        for hz in [2.5, 9.5]:
            B(dx - s * 1.4, -hd - 1.0, fz + hz, 1.3, 0.16, 0.38, C_IRON)
    # Big hoist beam sticking out front gable peak!
    B(2.5, -hd - 2.6, fz + wh + 2.2, 1.1, 6.4, 1.1, C_WOOD_DARK)
    Z(2.5, -hd - 4.6, fz + wh - 2.8, 5.0, 0.12, C_IRON, 6)
    Z(2.5, -hd - 4.6, fz + wh - 2.1, 0.75, 0.65, C_BRASS, 8)
    lantern(2.5, -hd - 4.6, fz + wh - 4.2, scale=0.92)

    # Rear wall (+Y) with framed windows
    plank_wall_y(0.0, hd, fz, hw * 2, wh, c=C_TEAL,
                 windows=[(-10.0, fz + 5.8, 5.2, 4.2), (10.0, fz + 5.8, 5.2, 4.2),
                          (-10.0, loft_z + 4.4, 4.6, 3.6), (10.0, loft_z + 4.4, 4.6, 3.6)],
                 shutter_c=C_LAKE_BLUE, face_dir=1)
    # Left wall (-X): side door + windows
    plank_wall_x(-hw, 0.0, fz, hd * 2, wh, c=C_TEAL, door_w=5.4, door_h=8.4, door_y=-4.0,
                 windows=[(8.0, fz + 5.8, 5.0, 4.2), (0.0, loft_z + 4.4, 5.0, 3.6)],
                 shutter_c=C_LAKE_BLUE, face_dir=-1)
    # Right wall (+X): windows
    plank_wall_x(hw, 0.0, fz, hd * 2, wh, c=C_TEAL,
                 windows=[(-7.0, fz + 5.8, 5.0, 4.2), (7.0, fz + 5.8, 5.0, 4.2),
                          (0.0, loft_z + 4.4, 5.4, 3.6)],
                 shutter_c=C_LAKE_BLUE, face_dir=1)

    for sx in S:
        for sy in S:
            corner_trim(sx * (hw + 0.06), sy * (hd + 0.06), fz, wh, c1=C_WOOD_DARK, c2=C_WOOD_LIGHT)

    # Gable fills & snow-blanketed tall roof
    for sy in S:
        gable_fill(hw + 0.25, sy * hd, fz + wh - 0.15, 8.6, C_TEAL, thickness=0.72)
    snow_roof(hw + 0.2, hd + 0.3, 0.0, fz + wh + 0.15, 8.8, accent=C_RUST, icicle_n=12)

    # Interior L-shaped loft gallery along the back (+Y) and left (-X) walls
    B(0.0, hd - 5.5, loft_z - 0.38, hw * 2 - 0.6, 10.6, 0.76, C_WOOD_LIGHT)
    B(-hw + 5.5, -2.5, loft_z - 0.38, 10.6, 16.0, 0.76, C_WOOD_LIGHT)
    # Loft support posts grounded to deck
    for px, py in [(-8.6, hd - 10.4), (0.0, hd - 10.4), (10.0, hd - 10.4), (-8.6, -10.0)]:
        post(px, py, fz, loft_z - fz - 0.4, c=C_WOOD_DARK, w=0.92)
    # Safety railings along loft edge (leaving stair opening clear!)
    rail((-8.6, hd - 10.4), (hw - 0.6, hd - 10.4), loft_z, snow_caps=False)
    rail((-8.6, -10.0), (-8.6, -1.0), loft_z, snow_caps=False)

    # Walkable interior stair flight climbing up to the loft!
    # Runs from (x=10.0, y=-1.5, z=fz) along -X to (x=-8.0, y=-1.5, z=loft_z)? Wait: along -X from (x=8.5) would cross slipway!
    # Place stair along the back-left / left-center dry floor: from (-2.5, -10.5) toward Y? Better: along X from (x=-1.5, y=2.5) to (x=-16.5, y=2.5)? Wait:
    # stair() runs along X. Back loft front edge is y = hd - 10.8 = 6.2.
    # Let's run stair from (x=11.0, y=3.2, z=fz) in direction -1 (16 steps, t=1.0 -> ends at x=-5.0, right beside loft landing!) Wait let's land on back loft edge:
    # Run stair along X at y = 3.2 from (x=16.5, y=3.2, z=fz) going -1 for 16 steps -> top at x=0.5, y=3.2, z=loft_z, stepping onto back loft? Leave back loft opening open!
    # Even cleaner: run stair inside right side from (x=-2.5, y=3.5, z=fz) going +1? No, right side is slipway.
    # Put stair along left side: x from -15.5 to -2.5 at y = 3.5 -> no wait, left loft ends at x=-8.4.
    # So run stair from (x=6.8, y=3.4, z=fz) going -1? No, simply put the stair right in front of the BACK loft (y=4.0), from (x=-16.0, y=3.2, z=fz) going +1 (16 steps, rise 10.6/16=0.66) -> lands flush at (x=0.0, y=3.2, z=loft_z) beside back loft edge at y=6.2! Wait we add a small top landing slab connecting (0..4, 0.5..6.4) at loft_z!
    stair(-16.0, 2.2, fz, 1, 16, (loft_z - fz) / 16.0, 1.0, w=5.2, rails=True)
    B(2.2, 3.6, loft_z - 0.38, 5.0, 6.2, 0.76, C_WOOD_LIGHT)
    post(4.2, 0.8, fz, loft_z - fz - 0.4, c=C_WOOD_DARK, w=0.88)

    # UPTURNED BOAT resting prominently on the front-left apron outside the boathouse!
    _upturned_boat(-10.5, -hd - 3.6, fz, length=12.4, width=4.6, hull_c=C_RUST, trim_c=C_CREAM)

    # Interior props (ground floor & loft)
    stove(14.5, 11.5, fz, h=24.0, pipe_r=0.58)
    shelf_rack(-14.5, -13.0, fz, w=6.4)
    barrel(14.5, -11.5, fz, h=3.2, r=1.1, c=C_WOOD_MED)
    barrel(16.6, -10.8, fz, h=2.8, r=0.95, c=C_WOOD_DARK)
    crate_bin(-14.5, 12.2, loft_z, w=3.4, d=2.8, h=2.0, c=C_WOOD_LIGHT)
    cot(11.5, 12.0, loft_z, bunk=False)
    table(-4.5, 12.0, loft_z, w=6.8, d=3.8, h=3.0)
    shelf_rack(4.5, hd - 1.5, loft_z, w=6.2)

    # Interior hanging lanterns (rod reaches up into roof & down into lantern cap)
    for lx, ly in [(-10.0, -5.0), (10.0, 0.0)]:
        Z(lx, ly, fz + wh - 2.6, 8.2, 0.12, C_IRON, 6)
        lantern(lx, ly, fz + wh - 3.9, scale=0.88)

    # Exterior side lanterns by the big doors
    wall_bracket_lamp(-5.0, -hd - 0.35, fz + 8.5, face_dir=-1, scale=0.82)
    wall_bracket_lamp(10.0, -hd - 0.35, fz + 8.5, face_dir=-1, scale=0.82)

    return finish()


def build_island_cabin():
    """Crooked rare big-loot cabin perched on a chunky rocky slate/snow base with stairs."""
    begin("IslandCabin", s=303)
    fz = 4.2  # elevated cabin floor atop the rocky island outcrop

    # Chunky rocky base (slate/iron/lake-blue boulders dusted with snow)
    rock_specs = [
        (0.0, 0.0, 0.0, 12.5, 4.0, 11.2, C_SLATE),
        (-6.2, -3.5, 0.0, 6.8, 3.6, 5.4, C_IRON),
        (6.4, -2.8, 0.0, 7.2, 3.8, 5.8, C_SLATE),
        (-5.5, 4.8, 0.0, 7.5, 3.9, 6.0, C_SLATE),
        (5.8, 4.2, 0.0, 7.0, 3.7, 5.6, C_IRON),
        (0.0, 6.2, 0.0, 7.8, 3.8, 5.8, C_SLATE),
        (0.0, -5.8, 0.0, 6.6, 2.8, 5.4, C_SLATE),
        (-9.5, 1.5, 0.0, 4.4, 2.4, 3.0, C_ICE),
        (9.6, -1.0, 0.0, 4.6, 2.6, 3.2, C_ICE),
    ]
    for rx, ry, rz, r0, h, r1, cc in rock_specs:
        Z(rx, ry, rz, h, r0, cc, 7, r1)
        if cc != C_ICE:
            Z(rx, ry, rz + h, 0.42, r1 * 0.96, C_SNOW, 7, r1 * 0.62)

    # Wooden entrance deck & stairs climbing up from ground (-Y) to cabin front porch
    B(0.0, -9.8, fz - 0.25, 11.0, 5.2, 0.52, C_WOOD_DARK)
    for sx in S:
        Z(sx * 4.6, -11.6, 0.0, fz, 0.58, C_WOOD_DARK, 6)
    # 6 wide front stairs along +Y toward door (using boxes)
    for i in range(6):
        t = (i + 0.5) / 6.0
        sy = -16.8 + t * 5.0
        sz = (i + 1) * (fz / 6.0)
        B(0.0, sy, sz - 0.35, 6.6, 0.92, 0.7, C_WOOD_LIGHT if i % 2 == 0 else C_WOOD_MED)
    for sx in S:
        beam((sx * 3.4, -17.0, 0.0), (sx * 3.4, -11.6, fz - 0.2), 0.36, C_WOOD_DARK)
        beam((sx * 3.4, -17.0, 2.6), (sx * 3.4, -11.6, fz + 2.8), 0.18, C_WOOD_MED)
        Z(sx * 3.4, -17.0, 0.0, 2.9, 0.22, C_WOOD_DARK, 6)
        Z(sx * 3.4, -11.6, fz, 3.0, 0.22, C_WOOD_DARK, 6)

    # --- Build upper cabin body, then apply a subtle charming crooked tilt! ---
    body_nodes = []
    def track(nk):
        if nk not in body_nodes:
            body_nodes.append(nk)

    obj("IslandCabin_Body")
    track(kitlib.key)

    hw, hd = 8.4, 8.0  # interior ~16 x 15 clear!
    wh = 10.2

    # Floor slab
    B(0.0, 0.0, fz + 0.1, hw * 2 + 0.8, hd * 2 + 0.8, 0.55, C_WOOD_DARK)
    for i in range(10):
        px = -hw + 0.8 + i * (hw * 2 - 1.6) / 10 + 0.75
        B(px, 0.0, fz + 0.42, (hw * 2 - 1.6) / 10 - 0.04, hd * 2 - 0.4, 0.18, C_WOOD_LIGHT if i % 2 == 0 else C_WOOD_MED)

    # Walls in rich muted rust red + dark walnut quoins + dusty blue shutters (rare-loot landmark!)
    plank_wall_y(0.0, -hd, fz + 0.4, hw * 2, wh, c=C_RUST, door_w=5.6, door_h=8.4,
                 windows=[(-5.5, fz + 5.8, 3.4, 3.4)], shutter_c=C_LAKE_BLUE, face_dir=-1)
    plank_wall_y(0.0, hd, fz + 0.4, hw * 2, wh, c=C_RUST,
                 windows=[(0.0, fz + 5.8, 5.2, 4.0)], shutter_c=C_LAKE_BLUE, face_dir=1)
    plank_wall_x(-hw, 0.0, fz + 0.4, hd * 2, wh, c=C_RUST,
                 windows=[(0.0, fz + 5.8, 4.8, 3.8)], shutter_c=C_LAKE_BLUE, face_dir=-1)
    plank_wall_x(hw, 0.0, fz + 0.4, hd * 2, wh, c=C_RUST,
                 windows=[(0.0, fz + 5.8, 4.8, 3.8)], shutter_c=C_LAKE_BLUE, face_dir=1)

    for sx in S:
        for sy in S:
            corner_trim(sx * (hw + 0.05), sy * (hd + 0.05), fz + 0.4, wh, c1=C_WOOD_DARK, c2=C_WOOD_LIGHT)

    # Tall crooked stone chimney rising up the right side
    cx, cy = hw + 1.5, 2.2
    B(cx, cy, fz + 7.0, 3.8, 4.0, 14.2, C_SLATE, 0.14)
    B(cx, cy, fz + 15.2, 3.1, 3.3, 4.8, C_SLATE, 0.12)
    B(cx, cy, fz + 18.0, 3.8, 4.0, 0.85, C_IRON)
    B(cx, cy, fz + 18.6, 4.0, 4.2, 0.55, C_SNOW, 0.15)
    # Interior hearth opening
    B(hw - 0.5, cy, fz + 2.6, 0.65, 3.8, 4.2, C_IRON)
    part("Glow")
    track(kitlib.key)
    B(hw - 0.85, cy, fz + 2.1, 0.2, 2.6, 2.2, C_FLAME_O)
    B(hw - 0.9, cy, fz + 1.75, 0.18, 1.8, 1.3, C_FLAME_G)
    obj("IslandCabin_Body")

    # Gable fills & dramatic STEEP crooked chalet snow roof!
    for sy in S:
        gable_fill(hw + 0.25, sy * hd, fz + wh + 0.2, 8.2, C_RUST, thickness=0.72)
    snow_roof(hw + 0.3, hd + 0.35, 0.0, fz + wh + 0.35, 8.4, accent=C_DEEP_TEAL, icicle_n=9, overhang_x=1.8, overhang_y=1.8)

    # Small side balcony/porch overhang above front door
    B(0.0, -hd - 2.2, fz + wh + 0.1, 9.6, 4.2, 0.5, C_WOOD_DARK)
    B(0.0, -hd - 2.3, fz + wh + 0.62, 10.0, 4.5, 0.6, C_SNOW, 0.18)
    for sx in S:
        post(sx * 4.2, -hd - 3.6, fz, wh + 0.1, c=C_WOOD_DARK, w=0.78)
    wall_bracket_lamp(4.0, -hd - 0.4, fz + 7.2, face_dir=-1, scale=0.8)

    # Rich interior loot storytelling (rare big-loot spot!)
    cot(-5.2, 4.0, fz + 0.5, bunk=False)
    table(1.2, 2.0, fz + 0.5, w=5.6, d=3.6, h=3.0)
    shelf_rack(-1.5, hd - 1.5, fz + 0.5, w=5.6)
    crate_bin(4.5, -4.5, fz + 0.5, w=3.2, d=2.6, h=1.85, c=C_BRASS)
    barrel(-5.5, -4.5, fz + 0.5, h=3.0, r=1.05, c=C_WOOD_MED)
    Z(0.0, 0.0, fz + wh + 1.8, 3.2, 0.11, C_IRON, 6)
    lantern(0.0, 0.0, fz + wh - 0.3, scale=0.82)

    for nk in list(kitlib.D.keys()):
        if nk not in ("IslandCabin",) and nk not in body_nodes:
            body_nodes.append(nk)

    # Apply playful crooked tilt (about 3.5 deg roll, 2.2 deg pitch, 4 deg yaw!)
    R = rot_matrix(rx=radians(1.8), ry=radians(-3.4), rz=radians(3.5))
    transform_all(R, offset=(0.0, 0.0, -0.35), nodes=body_nodes)

    return finish()


if __name__ == "__main__":
    build_lake_station_camp()
    build_boathouse()
    build_island_cabin()
