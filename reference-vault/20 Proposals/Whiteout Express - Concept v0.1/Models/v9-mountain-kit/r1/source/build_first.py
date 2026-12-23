"""Build SummitRefuge (grand final destination mountain hotel) and AvalancheShed_Bay (40-stud repeatable, 28x26 clear)."""
from math import cos, pi, sin
from kitlib import (
    B, S, Z, beam, begin, bench, blank_sign, corner_trim, crate_bin, face,
    finish, gable_fill, icicle_row, lantern, obj, part, plank_wall_x,
    plank_wall_y, post, rail, ridge_roof, rot_box, shelf_rack, snow_drift_blob,
    snow_roof, stair, table, tube, wall_bracket_lamp,
    TRACK_H, TRACK_W,
    C_ASHLAR, C_BRASS, C_FLAME_G, C_FLAME_O, C_GLACIER_DARK, C_GLASS,
    C_GLASS_WARM, C_GRANITE, C_ICE, C_ICE_BLUE, C_IRON, C_LANTERN, C_OFFWHITE,
    C_RED_FLAG, C_SIGNAL_AMBER, C_SLATE_ROOF, C_SNOW, C_STEEL, C_TIMBER_DARK,
    C_TIMBER_LIGHT, C_TIMBER_MED,
)


def build_avalanche_shed_bay():
    """Exact 40-stud repeatable avalanche shed (y=-20..+20), 28 wide x 26 high clear envelope!"""
    begin("AvalancheShed_Bay", s=940)
    L = 40.0
    hw = TRACK_W / 2  # 14.0 clear -> ±14.0
    th = TRACK_H      # 26.0 clear -> z=0..26
    # Heavy stone ballast bed (top z=0.25 to avoid coplanar z-fighting with ground plane!)
    B(0.0, 0.0, -0.05, TRACK_W + 7.6, L, 0.6, C_GRANITE)
    # Mountain-side (+X) solid dark granite retaining wall (outer x = +14.5..+18.5)
    B(hw + 2.2, 0.0, th / 2 + 1.8, 4.4, L, th + 3.6, C_ASHLAR)
    # Heavy steel/stone buttress ribs on mountain side & open colonnade pillars on valley side (-X)
    for y in [-19.0, -9.5, 0.0, 9.5, 19.0]:
        B(-hw - 1.5, y, th / 2, 2.6, 2.2, th + 0.4, C_ASHLAR)
        B(-hw - 1.5, y, 1.2, 3.0, 2.6, 2.4, C_STEEL)
        B(-hw - 1.5, y, th - 0.6, 3.0, 2.6, 1.2, C_STEEL)
        # Overhead heavy riveted steel roof girder clearing z = 26.0
        B(0.0, y, th + 1.4, TRACK_W + 7.6, 1.6, 2.4, C_STEEL)
        beam((-hw - 0.2, y, th - 2.6), (-hw + 2.6, y, th + 0.4), 0.48, C_STEEL)
    # Solid continuous SLOPED snow-deflecting steel roof + thick snow blanket (ZERO stair-steps!)
    import math
    x0, z0 = -hw - 4.6, th + 1.8
    x1, z1 = hw + 5.2, th + 10.6
    cx, cz = (x0 + x1) / 2, (z0 + z1) / 2
    ln = math.hypot(x1 - x0, z1 - z0)
    ang = -math.atan2(z1 - z0, x1 - x0)
    rot_box(cx, 0.0, cz, ln, L, 1.35, C_STEEL, ry=ang)
    rot_box(cx, 0.0, cz + 1.25, ln + 0.4, L, 1.25, C_SNOW, ry=ang)
    # Solid steel/stone wedge spandrel filling the triangular gap between roof slope & girder/retaining wall!
    for y in [-19.0, 0.0, 19.0]:
        B(hw - 1.0, y, th + 5.0, 7.6, 1.4, 6.2, C_ASHLAR)
    B(hw + 2.2, 0.0, th + 5.4, 4.4, L, 5.6, C_ASHLAR)
    # Valley-side low safety parapet & dramatic icicles hanging over colonnade
    B(-hw - 1.5, 0.0, 2.8, 1.2, L, 1.4, C_STEEL)
    icicle_row(-hw - 4.2, -18.5, -hw - 4.2, 18.5, th + 1.9, count=14, min_len=1.2, max_len=3.4, r_base=0.22)
    # Warm orange maintenance lamps tucked along ceiling girder
    for y in [-10.0, 10.0]:
        Z(-hw + 1.2, y, th - 0.6, 2.2, 0.14, C_IRON, 6)
        lantern(-hw + 1.2, y, th - 2.2, scale=0.88, lit=True)
    return finish()


def build_summit_refuge():
    """The grand final destination mountain hotel! Stone & warm timber great hall, tall lit windows,
    massive fireplace, twin slate-spired gable towers, beacon, track-side platform (top z=5.5), gallery & stairs."""
    begin("SummitRefuge", s=941)
    fz = 5.5   # matches train floor & platform top EXACTLY!
    gal_z = fz + 12.2
    hw, hd = 32.0, 15.5  # grand 64 x 31 hall!
    wh = 23.0

    # Track-side timber PLATFORM extending forward (-Y) at EXACT z = 5.5 above rail base z=0!
    plat_w, plat_d = 74.0, 12.5
    plat_y = -hd - plat_d / 2
    B(0.0, plat_y, fz - 0.25, plat_w, plat_d, 0.5, C_TIMBER_DARK)
    n_p = 30
    pw = plat_w / n_p
    for i in range(n_p):
        px = -plat_w / 2 + (i + 0.5) * pw
        B(px, plat_y, fz - 0.08, pw - 0.06, plat_d, 0.24, C_TIMBER_LIGHT if i % 2 == 0 else C_TIMBER_MED)
    # Amber railway safety edge stripe on track edge (-Y)
    B(0.0, -hd - plat_d + 0.6, fz + 0.04, plat_w, 1.0, 0.12, C_SIGNAL_AMBER)
    # Heavy stone foundation piers beneath platform & main hotel hall
    B(0.0, 0.0, fz / 2, hw * 2 + 2.0, hd * 2 + 2.0, fz, C_ASHLAR)
    for px in [-34.0, -17.0, 0.0, 17.0, 34.0]:
        B(px, -hd - plat_d + 1.2, fz / 2, 2.6, 2.4, fz, C_ASHLAR)
    # Covered entrance porch posts & warm orange-glowing lanterns
    for px in [-24.0, -10.0, 10.0, 24.0]:
        post(px, -hd - 7.5, fz, 11.4, c=C_TIMBER_DARK, w=1.05)
        beam((px, -hd - 7.5, fz + 8.6), (px, -hd - 4.8, fz + 11.4), 0.34, C_TIMBER_MED)
        lantern(px, -hd - 8.5, fz + 7.2, scale=0.92, lit=True)
    B(0.0, -hd - 4.5, fz + 11.5, 52.0, 7.6, 0.75, C_TIMBER_DARK)
    B(0.0, -hd - 4.6, fz + 12.25, 53.0, 8.0, 0.85, C_SNOW, 0.22)
    icicle_row(-25.0, -hd - 8.2, 25.0, -hd - 8.2, fz + 11.2, count=16, min_len=0.8, max_len=2.4, r_base=0.16)

    # Grand main hall walls: coursed granite STONE lower level + warm alpine TIMBER upper level!
    front_wins = [
        (-22.0, fz + 6.2, 5.8, 6.2, True), (-11.0, fz + 6.2, 5.8, 6.2, True),
        (11.0, fz + 6.2, 5.8, 6.2, True), (22.0, fz + 6.2, 5.8, 6.2, True),
        (-22.0, gal_z + 5.2, 5.2, 5.0, True), (-11.0, gal_z + 5.2, 5.2, 5.0, True),
        (0.0, gal_z + 5.2, 7.0, 5.4, True),
        (11.0, gal_z + 5.2, 5.2, 5.0, True), (22.0, gal_z + 5.2, 5.2, 5.0, True),
    ]
    plank_wall_y(0.0, -hd, fz, hw * 2, wh, c=C_TIMBER_MED, door_w=8.4, door_h=10.2, windows=front_wins, face_dir=-1, warm=True)
    rear_wins = [
        (-20.0, fz + 6.2, 5.8, 6.0, True), (20.0, fz + 6.2, 5.8, 6.0, True),
        (-20.0, gal_z + 5.2, 5.2, 4.8, True), (20.0, gal_z + 5.2, 5.2, 4.8, True),
    ]
    plank_wall_y(0.0, hd, fz, hw * 2, wh, c=C_ASHLAR, windows=rear_wins, face_dir=1, warm=True)
    for sx in S:
        plank_wall_x(sx * hw, 0.0, fz, hd * 2, wh, c=C_TIMBER_MED,
                     windows=[(-6.0, fz + 6.2, 5.2, 5.8, True), (6.0, fz + 6.2, 5.2, 5.8, True),
                              (0.0, gal_z + 5.2, 5.6, 5.0, True)],
                     face_dir=sx, warm=True)
        for sy in S:
            corner_trim(sx * (hw + 0.05), sy * (hd + 0.05), fz, wh, c1=C_ASHLAR, c2=C_TIMBER_DARK)

    # Steep grand slate & snow roof
    ridge_roof(hw * 2 + 1.0, hd * 2 + 1.2, fz + wh + 0.15, 11.5, accent=C_BRASS, plank_c=C_SLATE_ROOF, gable_c=C_TIMBER_MED, icicle_n=14)
    # Blank grand hotel signboard centered above porch canopy
    blank_sign(0.0, -hd - 8.2, fz + 13.8, w=20.0, h=4.2, face_dir=-1)

    # TWIN CORNER GABLE TOWERS (separate mesh node -> dramatic summit hotel silhouette!)
    part("Towers_SummitRefuge")
    for sx in S:
        tx, ty = sx * (hw - 2.0), -hd + 3.5
        B(tx, ty, fz + 15.0, 11.0, 11.0, 30.0, C_ASHLAR)
        B(tx, ty, fz + 30.2, 11.8, 11.8, 1.2, C_TIMBER_DARK)
        B(tx, ty, fz + 34.5, 10.6, 10.6, 7.6, C_TIMBER_MED)
        # Warm glowing tower lookout windows
        part("GlassWarm")
        for sdir in S:
            B(tx, ty + sdir * 5.38, fz + 34.6, 4.4, 0.18, 4.0, C_GLASS_WARM)
        obj("Towers_SummitRefuge_SummitRefuge")
        # Steep pyramidal slate + snow spire + brass finial
        Z(tx, ty, fz + 38.2, 11.2, 8.2, C_SLATE_ROOF, 4, 0.4)
        Z(tx, ty, fz + 39.2, 10.6, 8.4, C_SNOW, 4, 0.48)
        Z(tx, ty, fz + 49.4, 3.8, 0.32, C_BRASS, 6, 0.08)
    # Central roof SUMMIT BEACON lantern
    obj("SummitRefuge")
    Z(0.0, 0.0, fz + wh + 10.6, 5.2, 2.8, C_IRON, 8, 2.4)
    part("Glow")
    Z(0.0, 0.0, fz + wh + 15.8, 4.8, 2.2, C_LANTERN, 8)
    obj("SummitRefuge")
    Z(0.0, 0.0, fz + wh + 20.6, 3.6, 3.2, C_BRASS, 8, 0.25)

    # Interior GREAT HALL: massive stone hearth/fireplace, upper gallery, grand staircase, tables, chandelier!
    B(0.0, hd - 3.6, fz + 17.5, 11.0, 5.8, 35.0, C_ASHLAR)
    B(0.0, hd - 6.6, fz + 4.8, 8.8, 1.4, 9.6, C_ASHLAR)
    part("Glow")
    B(0.0, hd - 7.1, fz + 3.4, 6.2, 0.35, 5.2, C_FLAME_O)
    B(0.0, hd - 7.2, fz + 2.4, 4.4, 0.32, 3.2, C_FLAME_G)
    obj("SummitRefuge")
    B(0.0, hd - 7.3, fz + 7.2, 9.6, 1.6, 0.9, C_TIMBER_DARK)

    # Upper walkable gallery wrapping rear & sides
    B(0.0, hd - 4.8, gal_z - 0.38, hw * 2 - 1.0, 9.0, 0.76, C_TIMBER_LIGHT)
    for sx in S:
        B(sx * (hw - 4.8), -2.0, gal_z - 0.38, 9.0, 17.5, 0.76, C_TIMBER_LIGHT)
        rail((sx * (hw - 9.2), -10.5), (sx * (hw - 9.2), hd - 9.2), gal_z, c_post=C_TIMBER_DARK, c_bar=C_BRASS)
    rail((-hw + 9.2, hd - 9.2), (-6.0, hd - 9.2), gal_z, c_post=C_TIMBER_DARK, c_bar=C_BRASS)
    rail((6.0, hd - 9.2), (hw - 9.2, hd - 9.2), gal_z, c_post=C_TIMBER_DARK, c_bar=C_BRASS)
    # Wide walkable grand staircase climbing to upper gallery
    stair(-22.0, -4.5, fz, 1, 18, (gal_z - fz) / 18.0, 1.0, w=5.6, rails=True)
    # Cozy great-hall furnishings & grand ring chandelier!
    table(-8.0, 0.5, fz, w=9.2, d=4.4, h=3.1)
    bench(-8.0, -3.2, fz, w=8.2)
    table(11.0, 0.5, fz, w=9.2, d=4.4, h=3.1)
    bench(11.0, -3.2, fz, w=8.2)
    shelf_rack(-24.0, hd - 1.8, fz, w=6.8)
    shelf_rack(24.0, hd - 1.8, fz, w=6.8)
    B(0.0, -1.5, fz + 0.12, 11.0, 16.0, 0.16, C_RED_FLAG)
    # Chandelier hanging from great hall peak
    Z(0.0, -1.5, fz + 19.5, 11.0, 0.16, C_IRON, 6)
    for k in range(8):
        a = k * pi / 4
        beam((0.0, -1.5, fz + 19.5), (4.8 * cos(a), -1.5 + 4.8 * sin(a), fz + 19.5), 0.18, C_BRASS)
        part("Glow")
        Z(4.8 * cos(a), -1.5 + 4.8 * sin(a), fz + 19.6, 1.4, 0.42, C_LANTERN, 6)
        obj("SummitRefuge")
    return finish()


if __name__ == "__main__":
    build_avalanche_shed_bay()
    build_summit_refuge()
