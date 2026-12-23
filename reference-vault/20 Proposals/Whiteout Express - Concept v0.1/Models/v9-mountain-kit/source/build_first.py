"""Build SummitRefuge (grand final destination mountain hotel, multi-mesh <= 25k tris)
and AvalancheShed_Bay (40-stud repeatable, 28x26 clear, ribbed steel/stone with uphill snow)."""
import math
from math import cos, pi, sin
from kitlib import (
    B, S, Z, arch_voussoirs, beam, begin, bench, blank_sign, corner_trim,
    crate_bin, face, finish, flag_banner, gable_fill, icicle_row, lantern,
    obj, part, plank_wall_x, plank_wall_y, post, rail, ridge_roof, rot_box,
    shelf_rack, snow_drift_blob, snow_roof, stair, table, tube,
    wall_bracket_lamp, woodpile,
    TRACK_H, TRACK_W,
    C_ASHLAR, C_BRASS, C_FLAME_G, C_FLAME_O, C_GLACIER_DARK, C_GLASS,
    C_GLASS_WARM, C_GRANITE, C_GRANITE_DARK, C_ICE, C_ICE_BLUE, C_IRON,
    C_LANTERN, C_OFFWHITE, C_RED_FLAG, C_SIGNAL_AMBER, C_SLATE_ROOF, C_SNOW,
    C_STEEL, C_TIMBER_DARK, C_TIMBER_LIGHT, C_TIMBER_MED,
)


def _string_lamps(a, b, sag=1.2, count=5, scale=0.38):
    """Catenary string of warm hanging bulbs between two 3D points."""
    prev, old = None, None
    for i in range(count + 1):
        t = i / count
        p = (
            a[0] + (b[0] - a[0]) * t,
            a[1] + (b[1] - a[1]) * t,
            a[2] + (b[2] - a[2]) * t - sag * 4.0 * t * (1.0 - t),
        )
        if prev is not None:
            beam(prev, p, 0.045, C_IRON, 4)
        if 0 < i < count:
            cur_k, cur_m = key_ref()
            part("Glow")
            Z(p[0], p[1], p[2] - 0.34, 0.36 * scale * 2.2, 0.16, C_LANTERN, 6)
            obj(cur_k, (0, 0, 0), cur_m)
        prev = p


def key_ref():
    import kitlib
    return kitlib.key, kitlib.mat


def _dormer(cx, cy, cz, w=5.6, h=4.4, d=6.2, face_dir=-1, roof_c=C_SLATE_ROOF):
    """Crisp pitched alpine dormer window protruding through a steep roof."""
    prev, old = key_ref()
    # Side cheeks & front face with warm window
    for sx in S:
        B(cx + sx * (w / 2 - 0.25), cy, cz + h / 2, 0.55, d, h + 0.6, C_TIMBER_MED)
    front_y = cy + face_dir * (d / 2 - 0.25)
    plank_wall_y(cx, front_y, cz, w, h, c=C_TIMBER_MED, thick=0.55,
                 windows=[(cx, cz + h * 0.50, w * 0.56, h * 0.52, True)],
                 n_planks=4, face_dir=face_dir, warm=True)
    for sgn in S:
        yy = front_y + sgn * 0.30
        face([(cx - w / 2 - 0.15, yy, cz + h - 0.25), (cx + w / 2 + 0.15, yy, cz + h - 0.25), (cx, yy, cz + h + 2.45)], C_TIMBER_DARK, [0, sgn, 0])
    # Steep pitched dormer roof + snow cap
    for sx in S:
        ang = sx * 0.72
        rot_box(cx + sx * (w * 0.34), cy + face_dir * 0.25, cz + h + 1.15,
                w * 0.78, d + 1.2, 0.42, roof_c, ry=ang)
        rot_box(cx + sx * (w * 0.36), cy + face_dir * 0.32, cz + h + 1.50,
                w * 0.80, d + 1.35, 0.44, C_SNOW, ry=ang)
    B(cx, cy + face_dir * 0.25, cz + h + 2.48, 0.52, d + 1.35, 0.42, C_BRASS)
    icicle_row(cx - w * 0.52, cy + face_dir * (d / 2 + 0.1), cx + w * 0.52, cy + face_dir * (d / 2 + 0.1),
               cz + h + 0.15, count=5, min_len=0.5, max_len=1.35, r_base=0.11)
    obj(prev, (0, 0, 0), old)


def _chimney(x, y, z0, h, w=3.2, d=3.2, smoke=True):
    """Tall coursed stone chimney with corbelled crown, twin iron pots, and snow rim."""
    prev, old = key_ref()
    B(x, y, z0 + h / 2, w, d, h, C_ASHLAR)
    B(x, y, z0 + 1.2, w + 0.75, d + 0.75, 2.4, C_GRANITE)
    B(x, y, z0 + h - 0.9, w + 0.75, d + 0.75, 0.9, C_GRANITE)
    B(x, y, z0 + h, w + 1.2, d + 1.2, 0.95, C_ASHLAR)
    B(x, y, z0 + h + 0.62, w + 1.35, d + 1.35, 0.38, C_SNOW, 0.1)
    for sx in (-0.65, 0.65):
        Z(x + sx, y, z0 + h + 0.5, 1.35, 0.48, C_IRON, 8, 0.42)
        Z(x + sx, y, z0 + h + 1.95, 0.24, 0.72, C_IRON, 8, 0.18)
    if smoke:
        # Continuous curling smoke plume attached cleanly to twin iron chimney pots
        for k, (ox, oy, oz, rr) in enumerate([(0.0, 0.0, 1.35, 1.02), (0.45, 0.18, 2.35, 1.25), (1.0, 0.4, 3.5, 1.52), (1.65, 0.62, 4.75, 1.72)]):
            Z(x + ox, y + oy, z0 + h + oz, rr * 1.28, rr, C_OFFWHITE, 7, rr * 0.68)
    obj(prev, (0, 0, 0), old)


def build_avalanche_shed_bay():
    """Exact 40-stud repeatable avalanche shed (y=-20..+20), 28 wide x 26 high clear envelope!
    Zero coplanar z-fighting strips, ribbed steel/timber trusses, uphill snow bank, icicles."""
    begin("AvalancheShed_Bay", s=940)
    L = 40.0
    hw = TRACK_W / 2  # 14.0 clear -> ±14.0
    th = TRACK_H      # 26.0 clear -> z=0..26

    # Ballast bed (top z=0.25)
    B(0.0, 0.0, -0.05, TRACK_W + 7.8, L, 0.6, C_GRANITE)

    # Solid mountain-side (+X) dark granite retaining wall as ONE seamless full-height mass
    # (outer x=+14.8..+19.2, height z=-0.35..th+10.8 -> ZERO horizontal z-fighting seam!)
    B(hw + 3.0, 0.0, (th + 10.45) / 2.0, 4.4, L, th + 11.15, C_ASHLAR)
    # Recessed lower stone plinth & proud buttress pilasters on mountain side (staggered depth!)
    for y in [-19.0, -9.5, 0.0, 9.5, 19.0]:
        # Valley-side (-X) heavy riveted steel & granite colonnade pier
        B(-hw - 1.6, y, th / 2 + 0.1, 2.8, 2.3, th + 0.2, C_ASHLAR)
        B(-hw - 1.6, y, 1.3, 3.2, 2.7, 2.6, C_STEEL)
        B(-hw - 1.6, y, th - 0.7, 3.2, 2.7, 1.4, C_STEEL)
        # Mountain-side proud buttress pilaster (clearly proud of wall face x=hw+0.8)
        B(hw + 0.55, y, th / 2 + 0.4, 1.1, 1.8, th + 0.8, C_GRANITE)
        # Overhead heavy riveted steel roof girder clearing z=26.0
        B(0.0, y, th + 1.35, TRACK_W + 6.4, 1.55, 2.3, C_STEEL)
        # Diagonal knee braces both sides
        beam((-hw - 0.3, y, th - 3.0), (-hw + 2.8, y, th + 0.5), 0.46, C_STEEL, 6)
        beam((hw + 0.3, y, th - 3.0), (hw - 2.6, y, th + 0.5), 0.46, C_STEEL, 6)
        # Timber purlin web strut linking girder top up to sloped roof underside
        beam((hw - 3.5, y, th + 2.2), (hw - 3.5, y, th + 7.2), 0.38, C_TIMBER_DARK, 6)
        beam((0.0, y, th + 2.2), (0.0, y, th + 5.2), 0.38, C_TIMBER_DARK, 6)

    # Continuous SLOPED snow-deflecting steel roof + thick uneven snow blanket + uphill snow bank
    x0, z0 = -hw - 4.8, th + 1.9
    x1, z1 = hw + 5.4, th + 11.2
    cx, cz = (x0 + x1) / 2.0, (z0 + z1) / 2.0
    ln = math.hypot(x1 - x0, z1 - z0)
    ang = -math.atan2(z1 - z0, x1 - x0)
    rot_box(cx, 0.0, cz, ln, L, 1.45, C_STEEL, ry=ang)
    # Raised standing-seam steel ribs along slope
    for yr in [-16.0, -8.0, 0.0, 8.0, 16.0]:
        rot_box(cx, yr, cz + 0.85, ln + 0.1, 0.42, 0.45, C_IRON, ry=ang)
    # Thick snow blanket flush onto roof deck + heaped uphill drift on +X side
    rot_box(cx, 0.0, cz + 1.45, ln + 0.5, L, 1.35, C_SNOW, ry=ang)
    rot_box(hw + 1.4, 0.0, th + 11.15, 8.6, L - 0.18, 1.9, C_SNOW, ry=ang * 0.55)
    # Solid steel/stone closure apron bridging retaining wall top right up into the roof underside (NO daylight gap!)
    for y in [-19.8, 0.0, 19.8]:
        B(hw - 0.8, y, th + 4.9, 5.2, 1.2, 6.2, C_GRANITE_DARK)
    # Valley-side continuous steel safety curb + dramatic icicle curtain hanging off eaves
    B(-hw - 1.6, 0.0, 2.9, 1.2, L, 1.5, C_STEEL)
    B(-hw - 1.6, 0.0, 1.0, 1.4, L, 0.8, C_IRON)
    icicle_row(-hw - 4.4, -19.0, -hw - 4.4, 19.0, th + 1.4, count=18, min_len=1.3, max_len=3.8, r_base=0.22)
    # Warm orange maintenance lamps tucked along valley-side girder
    for y in [-10.0, 10.0]:
        Z(-hw + 1.0, y, th - 0.6, 2.2, 0.14, C_IRON, 6)
        lantern(-hw + 1.0, y, th - 2.2, scale=0.88, lit=True)
    return finish()


def build_summit_refuge():
    """The grand final destination mountain hotel! Multi-mesh architecture (< 25k tris total, each mesh < 16k):
    - Tall central great-hall gable with giant arched lit window & carved timber trusses
    - Staggered left (west) and right (east) wings at different heights & roof pitches
    - Buttressed stone foundation + track-side platform (top EXACTLY z=5.5) + welcoming stairs
    - Dormers, thick uneven snow overhangs, icicles, 3 smoking stone chimneys, real beacon tower
    - String lamps, alpine flags, stacked firewood, sled racks
    - Rich warm interior: fireplace with logs & shaped layered flames, chandeliers, long tables, rugs,
      upper gallery with railing, kitchen corner, bunks, journey trophies (map wall, toy train model, flags)."""
    begin("SummitRefuge", s=941)
    fz = 5.5       # matches train floor & platform top EXACTLY!
    gal_z = fz + 12.2
    hw, hd = 20.0, 14.5  # Tall central great hall 40 x 29
    wh = 24.5

    # Track-side timber PLATFORM extending forward (-Y) at EXACT z = 5.5 above rail base z=0!
    plat_w, plat_d = 84.0, 13.0
    plat_y = -hd - plat_d / 2.0
    B(0.0, plat_y, fz - 0.28, plat_w, plat_d, 0.56, C_TIMBER_DARK)
    n_p = 34
    pw = plat_w / n_p
    for i in range(n_p):
        px = -plat_w / 2.0 + (i + 0.5) * pw
        B(px, plat_y, fz - 0.08, pw - 0.05, plat_d, 0.22, C_TIMBER_LIGHT if i % 2 == 0 else C_TIMBER_MED)
    # Amber railway safety edge stripe on track edge (-Y)
    B(0.0, -hd - plat_d + 0.65, fz + 0.04, plat_w, 1.0, 0.12, C_SIGNAL_AMBER)
    # Heavy buttressed stone foundation beneath platform & entire hotel footprint
    B(0.0, 0.0, fz / 2.0, hw * 2 + 3.0, hd * 2 + 2.6, fz, C_ASHLAR)
    for px in [-38.0, -26.0, -13.0, 0.0, 13.0, 26.0, 38.0]:
        B(px, -hd - plat_d + 1.3, fz / 2.0, 2.8, 2.6, fz, C_ASHLAR)
        B(px, -hd - plat_d + 0.4, 0.9, 3.4, 1.6, 1.8, C_GRANITE)
    # Welcoming front access stairs at both ends of platform & grand center steps from platform lip
    for sx in S:
        for i in range(5):
            B(sx * (plat_w / 2.0 + 0.4 + i * 0.92), plat_y + 1.0, fz - 0.4 - i * 1.02, 1.15, 6.2, 0.95, C_TIMBER_LIGHT)
            B(sx * (plat_w / 2.0 + 0.4 + i * 0.92), plat_y + 1.0, (fz - 0.85 - i * 1.02) / 2.0, 1.15, 6.2, max(0.3, fz - 0.85 - i * 1.02), C_ASHLAR)
    # Covered welcoming entrance porch with stone-base timber posts & string lamps
    for px in [-14.0, -6.2, 6.2, 14.0]:
        B(px, -hd - 8.2, fz + 1.1, 1.65, 1.65, 2.2, C_ASHLAR)
        post(px, -hd - 8.2, fz + 2.2, 9.6, c=C_TIMBER_DARK, w=1.05)
        beam((px, -hd - 8.2, fz + 9.0), (px, -hd - 4.8, fz + 11.8), 0.34, C_TIMBER_MED)
        lantern(px, -hd - 9.2, fz + 7.4, scale=0.92, lit=True)
    # Warm catenary string lamps between porch posts!
    _string_lamps((-14.0, -hd - 8.2, fz + 10.6), (-6.2, -hd - 8.2, fz + 10.6), sag=0.9, count=5)
    _string_lamps((-6.2, -hd - 8.2, fz + 10.6), (6.2, -hd - 8.2, fz + 10.6), sag=1.2, count=7)
    _string_lamps((6.2, -hd - 8.2, fz + 10.6), (14.0, -hd - 8.2, fz + 10.6), sag=0.9, count=5)
    # Sloped porch roof with thick snow overhang & icicles
    rot_box(0.0, -hd - 4.7, fz + 12.1, 32.0, 8.8, 0.72, C_SLATE_ROOF, rx=0.22)
    rot_box(0.0, -hd - 4.8, fz + 12.75, 32.8, 9.2, 0.78, C_SNOW, rx=0.22)
    icicle_row(-15.6, -hd - 8.9, 15.6, -hd - 8.9, fz + 11.1, count=14, min_len=0.7, max_len=2.1, r_base=0.14)
    blank_sign(0.0, -hd - 8.6, fz + 13.8, w=17.0, h=3.4, face_dir=-1)

    # Stacked firewood & sled rack flanking entrance on platform
    woodpile(-21.5, -hd - 3.6, fz, w=5.6, d=2.0, rows=4)
    woodpile(21.5, -hd - 3.6, fz, w=5.6, d=2.0, rows=4)
    # Sled rack with two wooden alpine sleds leaning on timber rails
    for sx in S:
        rx = sx * 30.5
        B(rx, -hd - 6.0, fz + 1.8, 6.2, 0.45, 3.6, C_TIMBER_DARK)
        for dx in (-1.5, 1.5):
            rot_box(rx + dx, -hd - 6.65, fz + 1.75, 1.8, 0.25, 3.6, C_RED_FLAG, rx=0.24)
            B(rx + dx, -hd - 6.8, fz + 1.75, 0.22, 0.45, 3.5, C_BRASS)

    # CENTRAL GREAT HALL walls (stone lower plinth + warm cedar upper + buttresses)
    B(0.0, -hd - 0.15, fz + 2.8, hw * 2 + 0.6, 1.1, 5.6, C_ASHLAR)
    front_wins = [
        (-13.2, fz + 6.4, 5.4, 6.2, True), (13.2, fz + 6.4, 5.4, 6.2, True),
        (-13.2, gal_z + 5.0, 4.8, 4.8, True), (13.2, gal_z + 5.0, 4.8, 4.8, True),
    ]
    plank_wall_y(0.0, -hd, fz, hw * 2, wh, c=C_TIMBER_MED, door_w=8.4, door_h=10.2,
                 windows=front_wins, face_dir=-1, warm=True)
    # Rear wall: flanking tall warm windows framing the grand fireplace chimney mass
    rear_wins = [
        (-13.0, fz + 6.6, 5.6, 6.6, True), (13.0, fz + 6.6, 5.6, 6.6, True),
        (-13.0, gal_z + 5.0, 5.0, 5.0, True), (13.0, gal_z + 5.0, 5.0, 5.0, True),
    ]
    plank_wall_y(0.0, hd, fz, hw * 2, wh, c=C_ASHLAR, windows=rear_wins, face_dir=1, warm=True)
    for sx in S:
        plank_wall_x(sx * hw, 0.0, fz, hd * 2, wh, c=C_TIMBER_MED,
                     windows=[(-6.0, fz + 6.4, 4.8, 5.6, True), (6.0, fz + 6.4, 4.8, 5.6, True)],
                     face_dir=sx, warm=True)
        for sy in S:
            corner_trim(sx * (hw + 0.05), sy * (hd + 0.05), fz, wh, c1=C_ASHLAR, c2=C_TIMBER_DARK)
            # Stone corner buttresses bracing the tall great hall!
            B(sx * (hw + 1.0), sy * (hd + 0.9), fz + 5.5, 2.2, 2.0, 11.0, C_GRANITE)
            B(sx * (hw + 0.65), sy * (hd + 0.65), fz + 11.2, 1.5, 1.4, 1.2, C_SNOW, 0.14)

    # Tall FRONT GABLE facade with giant ARCHED glowing great-hall window & carved timber trusses!
    part("GableHall")
    g_base = fz + wh
    g_rise = 15.0
    # Solid front & rear tall gables
    for sy in S:
        gable_fill(hw + 0.2, sy * hd, g_base - 0.1, g_rise, C_TIMBER_MED, thickness=0.88)
        # Carved outer heavy timber truss rafters & king post framing the grand gable
        for sx in S:
            beam((sx * (hw + 0.6), sy * (hd + 0.5), g_base - 0.3), (0.0, sy * (hd + 0.5), g_base + g_rise + 0.1), 0.58, C_TIMBER_DARK, 6)
            beam((sx * (hw * 0.52), sy * (hd + 0.55), g_base + g_rise * 0.45), (0.0, sy * (hd + 0.55), g_base + 1.0), 0.36, C_TIMBER_DARK, 6)
        B(0.0, sy * (hd + 0.52), g_base + 0.2, hw * 2 + 1.2, 0.65, 1.1, C_TIMBER_DARK)
        Z(0.0, sy * (hd + 0.52), g_base + 0.2, g_rise - 0.4, 0.42, C_TIMBER_DARK, 6)
    # GIANT ARCHED LIT GREAT-HALL WINDOW centered on the front gable!
    part("GlassWarm")
    Z(0.0, -hd - 0.48, g_base + 4.8, 0.24, 5.2, C_GLASS_WARM, 14)
    B(0.0, -hd - 0.48, g_base + 3.0, 10.4, 0.24, 5.0, C_GLASS_WARM)
    obj("GableHall_SummitRefuge")
    # Heavy stone arch voussoirs + dark timber mullions around the grand arched window
    arch_voussoirs(0.0, -hd - 0.52, g_base + 4.8, 5.0, 6.2, 1.15, axis="y", segs=12, c_stone=C_ASHLAR, c_key=C_BRASS)
    for mx in (-2.6, 0.0, 2.6):
        B(mx, -hd - 0.58, g_base + 5.0, 0.36, 0.5, 9.8, C_TIMBER_DARK)
    B(0.0, -hd - 0.58, g_base + 4.8, 10.6, 0.5, 0.36, C_TIMBER_DARK)
    # Second-floor overhanging timber balcony with carved railing beneath the great window
    B(0.0, -hd - 2.6, gal_z + 0.2, 14.4, 4.4, 0.65, C_TIMBER_DARK)
    rail((-6.8, -hd - 4.4), (6.8, -hd - 4.4), gal_z + 0.5, c_post=C_TIMBER_DARK, c_bar=C_BRASS)
    for sx in S:
        beam((sx * 5.8, -hd - 4.2, gal_z + 0.1), (sx * 5.8, -hd - 0.4, gal_z - 3.2), 0.38, C_TIMBER_DARK, 6)

    # STAGGERED SIDE WINGS (West Wing taller with stone chimney; East Wing lower with balcony & dormer!)
    part("Wings")
    # West Wing (-X): 2 storeys, footprint x=-39..-20, y=-11..12, height 19.5
    ww_cx, ww_cy, ww_w, ww_d, ww_h = -29.5, 0.5, 19.0, 23.0, 19.5
    B(ww_cx, ww_cy, fz / 2.0, ww_w + 1.6, ww_d + 1.6, fz, C_ASHLAR)
    plank_wall_y(ww_cx, ww_cy - ww_d / 2.0, fz, ww_w, ww_h, c=C_ASHLAR,
                 windows=[(ww_cx - 4.4, fz + 6.0, 4.6, 5.2, True), (ww_cx + 4.4, fz + 6.0, 4.6, 5.2, True),
                          (ww_cx, fz + 14.2, 5.2, 4.4, True)],
                 face_dir=-1, warm=True)
    plank_wall_y(ww_cx, ww_cy + ww_d / 2.0, fz, ww_w, ww_h, c=C_ASHLAR,
                 windows=[(ww_cx, fz + 6.0, 5.2, 5.2, True), (ww_cx, fz + 14.2, 5.0, 4.4, True)],
                 face_dir=1, warm=True)
    plank_wall_x(ww_cx - ww_w / 2.0, ww_cy, fz, ww_d, ww_h, c=C_TIMBER_MED,
                 windows=[(ww_cy - 4.5, fz + 6.0, 4.6, 5.0, True), (ww_cy + 4.5, fz + 6.0, 4.6, 5.0, True),
                          (ww_cy, fz + 14.2, 5.4, 4.4, True)],
                 face_dir=-1, warm=True)
    for sy in S:
        corner_trim(ww_cx - ww_w / 2.0, ww_cy + sy * (ww_d / 2.0), fz, ww_h, c1=C_ASHLAR, c2=C_TIMBER_DARK)
    # West wing roof ridge runs East-West directly into great hall
    # Actually place West Wing roof rotated so ridge runs East-West cleanly into great hall!
    for sx in S:
        rot_box(ww_cx, ww_cy + sx * 5.8, fz + ww_h + 4.2, ww_w + 1.8, 13.8, 0.72, C_SLATE_ROOF, rx=-sx * 0.62)
        rot_box(ww_cx, ww_cy + sx * 5.9, fz + ww_h + 4.9, ww_w + 2.2, 14.2, 0.85, C_SNOW, rx=-sx * 0.62)
    gx = ww_cx - ww_w / 2.0
    for sgn in S:
        xx = gx + sgn * 0.36
        face([(xx, ww_cy - ww_d / 2.0, fz + ww_h - 0.2), (xx, ww_cy + ww_d / 2.0, fz + ww_h - 0.2), (xx, ww_cy, fz + ww_h + 8.4)], C_TIMBER_MED, [sgn, 0, 0])

    # East Wing (+X): lower cozy annex with upper balcony deck, x=20..38, y=-10..11, height 15.8
    ew_cx, ew_cy, ew_w, ew_d, ew_h = 29.0, 0.5, 18.0, 21.0, 15.8
    B(ew_cx, ew_cy, fz / 2.0, ew_w + 1.6, ew_d + 1.6, fz, C_ASHLAR)
    plank_wall_y(ew_cx, ew_cy - ew_d / 2.0, fz, ew_w, ew_h, c=C_TIMBER_MED,
                 windows=[(ew_cx - 4.0, fz + 6.2, 4.6, 5.2, True), (ew_cx + 4.0, fz + 6.2, 4.6, 5.2, True)],
                 face_dir=-1, warm=True)
    plank_wall_y(ew_cx, ew_cy + ew_d / 2.0, fz, ew_w, ew_h, c=C_ASHLAR,
                 windows=[(ew_cx, fz + 6.2, 5.2, 5.2, True)], face_dir=1, warm=True)
    plank_wall_x(ew_cx + ew_w / 2.0, ew_cy, fz, ew_d, ew_h, c=C_TIMBER_MED,
                 windows=[(ew_cy, fz + 6.2, 5.2, 5.2, True)], face_dir=1, warm=True)
    for sy in S:
        corner_trim(ew_cx + ew_w / 2.0, ew_cy + sy * (ew_d / 2.0), fz, ew_h, c1=C_ASHLAR, c2=C_TIMBER_DARK)
    # East Wing pitched slate/snow roof
    for sy in S:
        rot_box(ew_cx, ew_cy + sy * 5.4, fz + ew_h + 3.6, ew_w + 1.8, 12.8, 0.72, C_SLATE_ROOF, rx=-sy * 0.58)
        rot_box(ew_cx, ew_cy + sy * 5.5, fz + ew_h + 4.3, ew_w + 2.2, 13.2, 0.84, C_SNOW, rx=-sy * 0.58)
    icicle_row(ew_cx - 8.5, ew_cy - ew_d / 2.0 - 0.3, ew_cx + 8.5, ew_cy - ew_d / 2.0 - 0.3, fz + ew_h + 0.45, count=9, min_len=0.6, max_len=1.8, r_base=0.14)
    # Flag banners flanking the main gable entrance!
    flag_banner(-18.5, -hd - 11.2, fz, h=11.0, c_flag=C_RED_FLAG, dir_x=-1.0, w=4.0, fh=2.2)
    flag_banner(18.5, -hd - 11.2, fz, h=11.0, c_flag=C_SIGNAL_AMBER, dir_x=1.0, w=4.0, fh=2.2)

    # LAYERED STEEP MAIN ROOF + 4 DORMERS + 3 SMOKING CHIMNEYS + REAL BEACON TOWER
    part("RoofMain")
    for sx in S:
        rot_box(sx * 11.2, 0.0, g_base + 7.2, 26.8, hd * 2 + 4.2, 0.88, C_SLATE_ROOF, ry=sx * 0.64)
        rot_box(sx * 11.5, 0.0, g_base + 8.05, 27.6, hd * 2 + 4.8, 1.05, C_SNOW, ry=sx * 0.64)
        icicle_row(sx * 21.8, -hd - 1.6, sx * 21.8, hd + 1.6, g_base - 0.2, count=14, min_len=0.9, max_len=2.6, r_base=0.17)
    B(0.0, 0.0, g_base + g_rise + 0.4, 1.35, hd * 2 + 4.8, 0.95, C_BRASS, 0.1)
    # Two front dormers + two rear dormers perched on the steep main roof
    for dx in (-10.5, 10.5):
        _dormer(dx, -7.2, g_base + 4.8, w=5.8, h=4.6, d=5.6, face_dir=-1)
        _dormer(dx, 7.2, g_base + 4.8, w=5.8, h=4.6, d=5.6, face_dir=1)
    # Three stone smoking chimneys!
    _chimney(0.0, hd - 3.6, g_base + 2.0, 19.5, w=5.6, d=4.2, smoke=True)
    _chimney(-34.0, ww_cy + 5.0, fz + ww_h + 1.0, 15.0, w=3.2, d=3.2, smoke=True)
    _chimney(33.0, ew_cy + 4.5, fz + ew_h + 1.0, 13.5, w=3.0, d=3.0, smoke=True)

    # REAL OCTAGONAL BEACON TOWER (East-Front corner, tall proud landmark!)
    part("Towers")
    tx, ty = 21.5, -11.5
    Z(tx, ty, fz, 34.0, 6.2, C_ASHLAR, 8, 5.6)
    Z(tx, ty, fz + 34.0, 1.8, 6.6, C_GRANITE, 8, 6.6)
    Z(tx, ty, fz + 35.8, 8.8, 5.8, C_TIMBER_MED, 8, 5.8)
    # 4 arched warm beacon lookout windows + iron observation balcony
    rail((tx - 6.0, ty - 6.0), (tx + 6.0, ty - 6.0), fz + 35.8, c_post=C_IRON, c_bar=C_BRASS)
    for k in range(8):
        a = k * pi / 4.0
        part("GlassWarm")
        rot_box(tx + 5.75 * cos(a), ty + 5.75 * sin(a), fz + 40.0, 0.25, 2.2, 4.2, C_GLASS_WARM, rz=a)
        obj("Towers_SummitRefuge")
    # Open lantern cage + blazing beacon core + copper/slate spire + wind flag
    Z(tx, ty, fz + 44.6, 1.4, 6.4, C_IRON, 8, 6.0)
    part("Glow")
    Z(tx, ty, fz + 46.0, 5.2, 2.6, C_LANTERN, 10)
    obj("Towers_SummitRefuge")
    for k in range(6):
        a = k * pi / 3.0
        beam((tx + 3.8 * cos(a), ty + 3.8 * sin(a), fz + 45.8), (tx + 3.8 * cos(a), ty + 3.8 * sin(a), fz + 51.4), 0.24, C_IRON, 6)
    Z(tx, ty, fz + 51.2, 11.5, 5.2, C_SLATE_ROOF, 8, 0.35)
    Z(tx, ty, fz + 52.0, 10.8, 5.4, C_SNOW, 8, 0.42)
    Z(tx, ty, fz + 62.6, 5.0, 0.28, C_BRASS, 6, 0.06)
    flag_banner(tx, ty, fz + 58.0, h=8.8, c_flag=C_SIGNAL_AMBER, dir_x=1.0, w=4.2, fh=1.9)

    # Secondary smaller West Turret balancing the silhouette asymmetrically!
    wtx, wty = -21.5, 11.0
    Z(wtx, wty, fz, 28.0, 5.2, C_ASHLAR, 8, 4.8)
    Z(wtx, wty, fz + 28.0, 7.2, 5.0, C_TIMBER_MED, 8, 5.0)
    Z(wtx, wty, fz + 35.2, 9.8, 5.8, C_SLATE_ROOF, 8, 0.32)
    Z(wtx, wty, fz + 36.2, 9.0, 6.0, C_SNOW, 8, 0.4)
    Z(wtx, wty, fz + 45.0, 3.6, 0.24, C_BRASS, 6, 0.06)

    # RICH WARM INTERIOR (separate mesh node for crisp vertex budget!)
    part("Interior")
    # High interior hammer-beam timber trusses visible inside great hall
    for ty_tr in (-8.5, 0.0, 8.5):
        for sx in S:
            beam((sx * (hw - 0.8), ty_tr, g_base - 0.8), (0.0, ty_tr, g_base + 12.2), 0.52, C_TIMBER_DARK, 6)
            beam((sx * (hw - 0.8), ty_tr, g_base - 4.0), (sx * (hw - 5.5), ty_tr, g_base + 0.5), 0.38, C_TIMBER_DARK, 6)
        beam((-hw + 4.5, ty_tr, g_base + 3.5), (hw - 4.5, ty_tr, g_base + 3.5), 0.44, C_TIMBER_DARK, 6)

    # GRAND STONE FIREPLACE with carved mantle, stacked firewood logs & multi-layered SHAPED FLAMES!
    fp_y = hd - 3.6
    B(0.0, fp_y, fz + 18.0, 11.4, 5.8, 36.0, C_ASHLAR)
    B(0.0, fp_y - 3.0, fz + 4.8, 9.2, 1.8, 9.6, C_GRANITE)
    # Recessed dark firebox hearth
    B(0.0, fp_y - 2.9, fz + 2.6, 6.4, 1.4, 5.0, C_IRON)
    B(0.0, fp_y - 3.4, fz + 0.45, 9.8, 3.2, 0.9, C_GRANITE_DARK)
    # Heavy carved timber mantlepiece + brass sconces
    B(0.0, fp_y - 3.6, fz + 7.4, 10.6, 2.0, 1.0, C_TIMBER_DARK)
    for sx in (-3.6, 3.6):
        lantern(sx, fp_y - 3.5, fz + 7.9, scale=0.45, lit=True)
    # Crossed glowing hearth logs in front of firebox back
    for lx, ang in [(-1.2, 0.25), (1.0, -0.22), (0.0, 0.08)]:
        rot_box(lx, fp_y - 3.85, fz + 1.3, 3.6, 0.72, 0.68, C_TIMBER_DARK, rz=ang)
    # Multi-layered sculpted flame tongues (clearly visible!)
    part("Glow")
    for fx, fz_h, rr, c_fl in [
        (-1.4, 3.6, 0.95, C_FLAME_O), (-0.5, 4.7, 1.05, C_FLAME_G),
        (0.3, 5.2, 1.15, C_FLAME_O), (1.2, 4.0, 0.92, C_FLAME_G),
        (0.0, 3.4, 1.25, C_FLAME_G), (-0.9, 2.9, 0.85, C_FLAME_O), (0.9, 3.0, 0.85, C_FLAME_O),
    ]:
        Z(fx, fp_y - 3.85, fz + 1.35, fz_h, rr, c_fl, 7, 0.08)
    obj("Interior_SummitRefuge")

    # Upper walkable gallery wrapping rear & sides + grand 18-step staircase
    B(0.0, hd - 4.6, gal_z - 0.38, hw * 2 - 1.0, 8.8, 0.76, C_TIMBER_LIGHT)
    for sx in S:
        B(sx * (hw - 4.6), -2.2, gal_z - 0.38, 8.8, 17.5, 0.76, C_TIMBER_LIGHT)
        rail((sx * (hw - 8.9), -10.5), (sx * (hw - 8.9), hd - 8.9), gal_z, c_post=C_TIMBER_DARK, c_bar=C_BRASS)
    rail((-hw + 8.9, hd - 8.9), (-5.8, hd - 8.9), gal_z, c_post=C_TIMBER_DARK, c_bar=C_BRASS)
    rail((5.8, hd - 8.9), (hw - 8.9, hd - 8.9), gal_z, c_post=C_TIMBER_DARK, c_bar=C_BRASS)
    stair(-16.5, -5.0, fz, 1, 18, (gal_z - fz) / 18.0, 0.92, w=5.2, rails=True)

    # Woven red & gold hearth rug + long feast tables & benches
    B(0.0, -1.8, fz + 0.12, 10.6, 15.8, 0.16, C_RED_FLAG)
    B(0.0, -1.8, fz + 0.16, 8.4, 13.4, 0.12, C_BRASS)
    B(0.0, -1.8, fz + 0.20, 7.6, 12.6, 0.10, C_RED_FLAG)
    for tx_tb in (-9.6, 9.6):
        table(tx_tb, 0.6, fz, w=8.8, d=4.2, h=3.1)
        bench(tx_tb, -3.0, fz, w=8.0)
        bench(tx_tb, 4.2, fz, w=8.0)

    # Kitchen corner (counter, brass kettle, shelves) on West gallery-under wall
    B(-15.5, hd - 2.6, fz + 1.8, 7.2, 3.0, 3.6, C_TIMBER_DARK)
    B(-15.5, hd - 2.6, fz + 3.7, 7.6, 3.3, 0.36, C_TIMBER_LIGHT)
    Z(-15.0, hd - 2.6, fz + 3.9, 1.35, 0.62, C_BRASS, 8, 0.42)
    shelf_rack(-15.5, hd - 1.1, fz + 3.9, w=6.4)

    # Cozy wooden bunks along upper gallery East & West sides
    for bx in (-15.0, 15.0):
        B(bx, 10.2, gal_z + 1.5, 4.8, 2.8, 0.42, C_TIMBER_DARK)
        B(bx, 10.2, gal_z + 1.9, 4.4, 2.4, 0.45, C_RED_FLAG)
        B(bx, 10.2, gal_z + 4.4, 4.8, 2.8, 0.42, C_TIMBER_DARK)
        B(bx, 10.2, gal_z + 4.8, 4.4, 2.4, 0.45, C_SIGNAL_AMBER)
        for sx in (-2.2, 2.2):
            for sy in (-1.2, 1.2):
                B(bx + sx, 10.2 + sy, gal_z + 2.7, 0.32, 0.32, 5.4, C_TIMBER_DARK)

    # JOURNEY TROPHIES (map wall, miniature Whiteout Express train model, banners — NO dead animals!)
    # 1. Framed route map on East wall
    B(hw - 0.55, 0.0, fz + 8.6, 0.38, 7.6, 4.8, C_TIMBER_DARK)
    B(hw - 0.72, 0.0, fz + 8.6, 0.18, 6.8, 4.0, C_OFFWHITE)
    beam((hw - 0.85, -2.6, fz + 7.2), (hw - 0.85, 2.4, fz + 9.8), 0.16, C_RED_FLAG, 4)
    # 2. Miniature wooden train trophy on side trophy pedestal (clear of fireplace view!)
    B(10.8, 7.6, fz + 1.7, 6.8, 2.8, 3.4, C_TIMBER_DARK)
    B(10.8, 7.6, fz + 3.5, 7.2, 3.1, 0.3, C_BRASS)
    B(9.0, 7.6, fz + 4.2, 2.2, 1.0, 1.1, C_STEEL)
    Z(8.3, 7.6, fz + 4.7, 0.9, 0.24, C_IRON, 6)
    B(11.2, 7.6, fz + 4.15, 1.6, 0.95, 0.95, C_RED_FLAG)
    B(13.0, 7.6, fz + 4.15, 1.5, 0.95, 0.95, C_SIGNAL_AMBER)
    # 3. Vertical journey pennants flanking fireplace chimney
    for sx in (-4.8, 4.8):
        B(sx, fp_y - 3.0, fz + 14.2, 1.6, 0.18, 5.2, C_RED_FLAG if sx < 0 else C_SIGNAL_AMBER)
        B(sx, fp_y - 3.05, fz + 16.9, 2.1, 0.28, 0.28, C_BRASS)

    # Grand iron-and-brass ring chandeliers (2 hung down the great hall!)
    for cy_ch in (-6.5, 4.5):
        Z(0.0, cy_ch, fz + 18.8, 22.5, 0.18, C_IRON, 6)
        for k in range(8):
            a = k * pi / 4.0
            beam((0.0, cy_ch, fz + 18.8), (4.6 * cos(a), cy_ch + 4.6 * sin(a), fz + 18.8), 0.16, C_BRASS, 6)
            part("Glow")
            Z(4.6 * cos(a), cy_ch + 4.6 * sin(a), fz + 18.9, 1.3, 0.38, C_LANTERN, 6)
            obj("Interior_SummitRefuge")

    return finish()


if __name__ == "__main__":
    build_avalanche_shed_bay()
    build_summit_refuge()
