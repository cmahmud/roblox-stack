"""Build town buildings (all unique silhouettes), MiningStation, PlatformPiece (40-stud @ z=5.5), HighPassOutpostCamp."""
from math import cos, pi, sin
from kitlib import (
    B, S, Z, barrel, beam, begin, bench, blank_sign, corner_trim, crate_bin,
    finish, gable_fill, icicle_row, lantern, obj, part, plank_wall_x,
    plank_wall_y, post, rail, ridge_roof, rot_box, shelf_rack, snow_drift_blob,
    snow_roof, stair, table, tube, wall_bracket_lamp,
    C_BRASS, C_COAL, C_CORRUGATED, C_FADED_CREAM, C_FADED_TEAL, C_FADED_YELLOW,
    C_FLAME_G, C_FLAME_O, C_GLASS, C_GLASS_WARM, C_IRON, C_LANTERN, C_ORE_BLUE,
    C_RUST, C_SNOW, C_SOOT_BRICK, C_STONE, C_TAR, C_TIMBER_DARK, C_TIMBER_GREY,
    C_TIMBER_LIGHT,
)


def _bunk(x, y, z):
    for lv in [0, 1]:
        a = z + 1.0 + lv * 3.3
        B(x, y, a, 3.2, 6.4, 0.4, C_TIMBER_DARK)
        B(x, y, a + 0.42, 3.0, 6.2, 0.46, C_FADED_CREAM, 0.1)
        B(x, y - 0.6, a + 0.7, 3.1, 4.4, 0.28, C_FADED_TEAL if lv else C_RUST)
    for sx in S:
        for sy in S:
            B(x + sx * 1.5, y + sy * 3.0, z + 2.8, 0.3, 0.3, 5.6, C_TIMBER_DARK)


def build_saloon():
    """Two-floor frontier cafe (referred to as 'cafe' in Notes.md; no alcohol shown!).
    Tall ornate false front, upper balcony, walkable interior stair, blank sign board."""
    begin("Saloon", s=820)
    hw, hd = 16.0, 13.0  # 32 x 26
    wh = 20.4  # two stories
    fz = 1.0
    f2 = fz + 10.2

    B(0.0, -2.5, fz / 2, hw * 2 + 1.4, hd * 2 + 6.4, fz, C_TIMBER_DARK)
    B(0.0, -hd - 6.0, 0.4, 8.6, 1.3, 0.6, C_TIMBER_DARK)

    # Lower & upper walls in faded cream / grey timber contrast
    plank_wall_y(0.0, -hd, fz, hw * 2, wh, c=C_FADED_CREAM, door_w=6.2, door_h=8.6,
                 windows=[(-10.0, fz + 5.0, 5.0, 4.0, False, False), (10.0, fz + 5.0, 5.0, 4.0, False, False),
                          (-10.0, f2 + 5.0, 4.4, 4.0, False, False), (0.0, f2 + 5.0, 4.6, 4.0, True, False), (10.0, f2 + 5.0, 4.4, 4.0, False, False)],
                 face_dir=-1, warm=False)
    plank_wall_y(0.0, hd, fz, hw * 2, wh, c=C_TIMBER_GREY,
                 windows=[(-9.0, fz + 5.0, 4.8, 4.0, True, False), (9.0, fz + 5.0, 4.8, 4.0, False, False),
                          (-9.0, f2 + 5.0, 4.4, 3.8, False, False), (9.0, f2 + 5.0, 4.4, 3.8, True, False)],
                 face_dir=1, warm=False)
    plank_wall_x(-hw, 0.0, fz, hd * 2, wh, c=C_TIMBER_GREY,
                 windows=[(-5.0, fz + 5.0, 4.6, 4.0, False, False), (5.0, f2 + 5.0, 4.6, 3.8, False, False)],
                 face_dir=-1, warm=False)
    plank_wall_x(hw, 0.0, fz, hd * 2, wh, c=C_TIMBER_GREY,
                 windows=[(5.0, fz + 5.0, 4.6, 4.0, False, False), (-5.0, f2 + 5.0, 4.6, 3.8, False, False)],
                 face_dir=1, warm=False)
    for sx in S:
        for sy in S:
            corner_trim(sx * (hw + 0.05), sy * (hd + 0.05), fz, wh, c1=C_TIMBER_DARK)

    # Second-floor exterior porch balcony with posts & rail
    B(0.0, -hd - 2.8, f2 - 0.35, hw * 2 + 1.2, 5.6, 0.7, C_TIMBER_DARK)
    for px in [-14.8, -5.0, 5.0, 14.8]:
        post(px, -hd - 5.2, fz, wh - 0.4, c=C_TIMBER_DARK, w=0.8)
    rail((-15.0, -hd - 5.2), (15.0, -hd - 5.2), f2, c_post=C_TIMBER_DARK, c_bar=C_TIMBER_LIGHT)
    B(0.0, -hd - 2.8, fz + wh - 0.2, hw * 2 + 1.8, 6.2, 0.56, C_CORRUGATED)
    B(0.0, -hd - 2.9, fz + wh + 0.42, hw * 2 + 2.2, 6.6, 0.65, C_SNOW, 0.18)
    icicle_row(-hw, -hd - 5.8, hw, -hd - 5.8, fz + wh - 0.3, count=12, min_len=0.7, max_len=1.9, r_base=0.14)

    # Ornate stepped false-front parapet & blank signboard (raised clear of rear roof peak!)
    B(0.0, -hd, fz + wh + 3.8, hw * 2 + 1.0, 0.96, 7.6, C_RUST)
    B(0.0, -hd, fz + wh + 8.0, hw * 1.15, 1.05, 1.6, C_TIMBER_DARK)
    B(0.0, -hd, fz + wh + 9.05, hw * 1.22, 1.18, 0.56, C_SNOW, 0.14)
    blank_sign(0.0, -hd - 0.58, fz + wh + 5.0, w=17.0, h=3.8, face_dir=-1)

    for sy in S:
        gable_fill(hw + 0.2, sy * hd, fz + wh - 0.1, 4.6, C_TIMBER_GREY, thickness=0.76)
    snow_roof(hw + 0.2, hd - 0.75, 0.85, fz + wh + 0.1, 4.4, accent=C_RUST, plank_c=C_CORRUGATED, icicle_n=10, overhang_y=0.75)

    # Interior: cafe counter, tables & benches, upper floor gallery + walkable stair!
    B(0.0, hd - 5.2, f2 - 0.35, hw * 2 - 0.8, 9.8, 0.7, C_TIMBER_LIGHT)
    rail((-hw + 1.0, hd - 10.0), (5.0, hd - 10.0), f2, c_post=C_TIMBER_DARK, c_bar=C_TIMBER_LIGHT)
    stair(-9.0, 1.5, fz, 1, 15, (f2 - fz) / 15.0, 1.0, w=4.6, rails=True)
    # Cafe service counter (tea/coffee/soup — NO alcohol bottles/barrels!)
    B(-9.0, -3.5, fz + 2.0, 10.0, 2.8, 4.0, C_TIMBER_DARK)
    B(-9.0, -3.5, fz + 4.1, 10.6, 3.2, 0.4, C_TIMBER_LIGHT)
    table(8.0, -3.0, fz, w=6.4, d=3.8, h=3.0)
    bench(8.0, -6.2, fz, w=5.6)
    table(-8.0, hd - 4.5, f2, w=6.2, d=3.6, h=3.0)
    shelf_rack(9.0, hd - 1.6, fz, w=6.2)
    wall_bracket_lamp(-5.0, -hd - 0.4, fz + 7.4, face_dir=-1, scale=0.78, lit=True)
    return finish()


def build_assay_office():
    """Compact soot-stained brick assay office with stone quoins, pitched roof & interior safe."""
    begin("AssayOffice", s=821)
    hw, hd = 11.0, 10.5  # 22 x 21
    wh = 11.8
    fz = 0.8
    B(0.0, 0.0, fz / 2, hw * 2 + 1.2, hd * 2 + 1.2, fz, C_STONE)
    plank_wall_y(0.0, -hd, fz, hw * 2, wh, c=C_SOOT_BRICK, door_w=5.4, door_h=8.4,
                 windows=[(-6.5, fz + 5.4, 3.8, 3.8, False, False), (6.5, fz + 5.4, 3.8, 3.8, True, False)],
                 face_dir=-1, warm=False)
    plank_wall_y(0.0, hd, fz, hw * 2, wh, c=C_SOOT_BRICK,
                 windows=[(0.0, fz + 5.4, 4.6, 3.8, False, False)], face_dir=1, warm=False)
    plank_wall_x(-hw, 0.0, fz, hd * 2, wh, c=C_SOOT_BRICK,
                 windows=[(0.0, fz + 5.4, 4.4, 3.8, False, False)], face_dir=-1, warm=False)
    plank_wall_x(hw, 0.0, fz, hd * 2, wh, c=C_SOOT_BRICK,
                 windows=[(0.0, fz + 5.4, 4.4, 3.8, True, False)], face_dir=1, warm=False)
    for sx in S:
        for sy in S:
            corner_trim(sx * (hw + 0.05), sy * (hd + 0.05), fz, wh, c1=C_STONE)
    for sy in S:
        gable_fill(hw + 0.2, sy * hd, fz + wh - 0.1, 4.8, C_SOOT_BRICK, thickness=0.76)
    snow_roof(hw + 0.2, hd + 0.2, 0.0, fz + wh + 0.1, 5.0, accent=C_IRON, plank_c=C_CORRUGATED, icicle_n=8)
    blank_sign(0.0, -hd - 0.6, fz + 10.2, w=11.0, h=2.6, face_dir=-1)
    snow_drift_blob(-hw + 1.0, -hd - 1.2, 0.0, rx=2.6, ry=2.2, h=0.85)
    crate_bin(hw - 2.2, -hd - 1.35, fz, w=2.8, d=2.2, h=1.6, c=C_TIMBER_LIGHT)
    # Interior iron safe + scale table + shelf
    B(6.8, 6.2, fz + 3.2, 4.8, 4.6, 6.4, C_IRON, 0.14)
    Z(6.8, 3.8, fz + 3.2, 0.35, 0.9, C_BRASS, 8)
    table(-4.0, 2.5, fz, w=6.2, d=3.6, h=3.0)
    shelf_rack(-4.2, hd - 1.5, fz, w=5.6)
    return finish()


def build_miners_bunkhouse():
    """Long low weathered timber miners bunkhouse with twin chimneys & interior bunks."""
    begin("MinersBunkhouse", s=822)
    hw, hd = 20.0, 10.5  # 40 x 21
    wh = 10.2
    fz = 0.8
    B(0.0, -1.2, fz / 2, hw * 2 + 1.4, hd * 2 + 3.6, fz, C_TIMBER_DARK)
    plank_wall_y(0.0, -hd, fz, hw * 2, wh, c=C_TIMBER_GREY, door_w=5.6, door_h=8.4,
                 windows=[(-13.5, fz + 5.0, 4.4, 3.6, False, False), (-6.8, fz + 5.0, 4.4, 3.6, True, False),
                          (6.8, fz + 5.0, 4.4, 3.6, False, False), (13.5, fz + 5.0, 4.4, 3.6, False, False)],
                 face_dir=-1, warm=False)
    plank_wall_y(0.0, hd, fz, hw * 2, wh, c=C_TIMBER_GREY,
                 windows=[(-12.0, fz + 5.0, 4.4, 3.6, False, False), (0.0, fz + 5.0, 4.4, 3.6, True, False), (12.0, fz + 5.0, 4.4, 3.6, False, False)],
                 face_dir=1, warm=False)
    plank_wall_x(-hw, 0.0, fz, hd * 2, wh, c=C_TIMBER_GREY, windows=[(0.0, fz + 5.0, 4.2, 3.6, False, False)], face_dir=-1)
    plank_wall_x(hw, 0.0, fz, hd * 2, wh, c=C_TIMBER_GREY, windows=[(0.0, fz + 5.0, 4.2, 3.6, False, False)], face_dir=1)
    for sx in S:
        for sy in S:
            corner_trim(sx * (hw + 0.05), sy * (hd + 0.05), fz, wh)
    ridge_roof(hw * 2 + 0.4, hd * 2 + 0.6, fz + wh + 0.1, 5.4, accent=C_RUST, plank_c=C_CORRUGATED, gable_c=C_TIMBER_GREY, icicle_n=10)
    # Twin small stove flue pipes
    for cx in [-13.0, 13.0]:
        Z(cx, 5.5, fz + wh + 2.0, 7.5, 0.72, C_IRON, 8)
        Z(cx, 5.5, fz + wh + 9.5, 0.65, 1.05, C_RUST, 8, 0.35)
    blank_sign(0.0, -hd - 0.6, fz + 9.8, w=12.0, h=2.6, face_dir=-1)
    snow_drift_blob(-hw + 1.8, -hd - 1.4, 0.0, rx=3.2, ry=2.2, h=0.9)
    barrel(hw - 3.2, -hd - 2.2, fz, h=3.0, r=1.05, c=C_RUST)
    # Interior bunks & benches
    for bx in [-15.5, -10.5, 10.5, 15.5]:
        _bunk(bx, 6.2, fz)
    table(0.0, 3.8, fz, w=8.4, d=3.8, h=3.0)
    bench(0.0, 0.2, fz, w=6.8)
    return finish()


def build_workshop():
    """Corrugated & timber lean-to workshop with wide front door (8.2 x 9.6), chimney, bench & crates."""
    begin("Workshop", s=823)
    hw, hd = 14.0, 11.5  # 28 x 23
    wh_f, wh_b = 12.6, 9.2
    fz = 0.6
    B(0.0, 0.0, fz / 2, hw * 2 + 1.0, hd * 2 + 1.0, fz, C_STONE)
    plank_wall_y(0.0, -hd, fz, hw * 2, wh_f, c=C_CORRUGATED, door_w=8.2, door_h=9.6, door_x=-3.0,
                 windows=[(8.2, fz + 5.6, 4.8, 4.0, False, False)], face_dir=-1)
    plank_wall_y(0.0, hd, fz, hw * 2, wh_b, c=C_CORRUGATED,
                 windows=[(-5.5, fz + 4.8, 4.6, 3.6, True, False), (6.5, fz + 4.8, 4.6, 3.6, False, False)], face_dir=1)
    plank_wall_x(-hw, 0.0, fz, hd * 2, wh_b, c=C_CORRUGATED, windows=[(0.0, fz + 4.8, 4.6, 3.6, False, False)], face_dir=-1)
    plank_wall_x(hw, 0.0, fz, hd * 2, wh_b, c=C_CORRUGATED, windows=[(0.0, fz + 4.8, 4.6, 3.6, False, False)], face_dir=1)
    for sx in S:
        corner_trim(sx * (hw + 0.05), -hd - 0.05, fz, wh_f)
        corner_trim(sx * (hw + 0.05), hd + 0.05, fz, wh_b)
        from kitlib import face
        for side in S:
            xx = sx * (hw + side * 0.36)
            face([(xx, -hd, fz + wh_b), (xx, hd, fz + wh_b), (xx, -hd, fz + wh_f)], C_CORRUGATED, [sx * side, 0, 0])
    # Slanted corrugated roof
    for i in range(10):
        t = i / 9.0
        yy = -hd - 1.4 + t * (hd * 2 + 2.8)
        zz = fz + wh_f + 0.05 - t * (wh_f - wh_b + 0.45)
        B(0.0, yy, zz, hw * 2 + 2.4, 2.8, 0.5, C_RUST)
        B(0.0, yy, zz + 0.55, hw * 2 + 2.8, 2.9, 0.62, C_SNOW, 0.14)
    Z(9.5, 6.0, fz + wh_b, 8.8, 0.85, C_IRON, 8)
    blank_sign(-3.0, -hd - 0.6, fz + 11.4, w=11.0, h=2.4, face_dir=-1)
    # Rusted sheet repair patch & exterior barrels/crates
    rot_box(hw + 0.48, 2.5, fz + 5.2, 0.2, 4.8, 3.2, C_RUST, rx=-0.06)
    snow_drift_blob(-hw + 1.2, -hd - 1.2, 0.0, rx=2.8, ry=2.0, h=0.85)
    barrel(-hw + 3.2, -hd - 1.5, fz, h=3.0, r=1.05, c=C_TIMBER_GREY)
    table(7.5, 6.5, fz, w=8.2, d=3.6, h=3.1)
    shelf_rack(-8.5, hd - 1.6, fz, w=6.8)
    barrel(-10.5, -6.5, fz, h=3.2, r=1.1, c=C_RUST)
    crate_bin(10.5, -6.5, fz, w=3.2, d=2.6, h=1.8, c=C_TIMBER_LIGHT)
    return finish()


def build_town_hall():
    """Two-story brick & cream civic Town Hall with tall square CLOCK TOWER (geometric dial, no text!)."""
    begin("TownHall", s=824)
    hw, hd = 16.5, 13.5  # 33 x 27
    wh = 16.5
    fz = 1.2
    B(0.0, -1.5, fz / 2, hw * 2 + 1.6, hd * 2 + 4.4, fz, C_STONE)
    # Front portico steps
    B(0.0, -hd - 3.6, 0.6, 12.0, 2.2, 0.7, C_STONE)
    plank_wall_y(0.0, -hd, fz, hw * 2, wh, c=C_SOOT_BRICK, door_w=6.2, door_h=8.8,
                 windows=[(-10.2, fz + 5.2, 4.6, 4.0, False, False), (10.2, fz + 5.2, 4.6, 4.0, False, False),
                          (-10.2, fz + 11.8, 4.4, 3.8, False, False), (10.2, fz + 11.8, 4.4, 3.8, False, False)],
                 face_dir=-1, warm=False)
    plank_wall_y(0.0, hd, fz, hw * 2, wh, c=C_SOOT_BRICK,
                 windows=[(-9.5, fz + 5.2, 4.6, 4.0, False, False), (9.5, fz + 5.2, 4.6, 4.0, True, False),
                          (-9.5, fz + 11.8, 4.4, 3.8, False, False), (9.5, fz + 11.8, 4.4, 3.8, False, False)],
                 face_dir=1, warm=False)
    plank_wall_x(-hw, 0.0, fz, hd * 2, wh, c=C_SOOT_BRICK,
                 windows=[(-5.0, fz + 5.2, 4.4, 4.0, False, False), (5.0, fz + 11.8, 4.4, 3.8, False, False)], face_dir=-1)
    plank_wall_x(hw, 0.0, fz, hd * 2, wh, c=C_SOOT_BRICK,
                 windows=[(5.0, fz + 5.2, 4.4, 4.0, False, False), (-5.0, fz + 11.8, 4.4, 3.8, False, False)], face_dir=1)
    for sx in S:
        for sy in S:
            corner_trim(sx * (hw + 0.05), sy * (hd + 0.05), fz, wh, c1=C_STONE)
    ridge_roof(hw * 2 + 0.6, hd * 2 + 0.8, fz + wh + 0.1, 6.2, accent=C_IRON, plank_c=C_TAR, gable_c=C_SOOT_BRICK, icicle_n=10)

    # Tall square CLOCK TOWER rising at front center (~48 studs tall!)
    tw = 9.4
    tz0 = fz + wh + 2.0
    B(0.0, -hd + 3.8, tz0 + 11.0, tw, tw, 22.0, C_SOOT_BRICK)
    B(0.0, -hd + 3.8, tz0 + 14.2, tw + 0.8, tw + 0.8, 0.7, C_STONE)
    # Geometric cream clock dials on all 4 sides (no text, just iron hands!)
    cy = -hd + 3.8
    cz = tz0 + 18.0
    for sx, sy, w, d in [(0, -1, 5.4, 0.3), (0, 1, 5.4, 0.3), (-1, 0, 0.3, 5.4), (1, 0, 0.3, 5.4)]:
        B(sx * (tw / 2 + 0.15), cy + sy * (tw / 2 + 0.15), cz, w, d, 5.4, C_FADED_CREAM)
        if sy != 0:
            B(0.0, cy + sy * (tw / 2 + 0.32), cz + 0.6, 0.28, 0.18, 1.8, C_IRON)
            B(0.55, cy + sy * (tw / 2 + 0.32), cz, 1.4, 0.18, 0.28, C_IRON)
    # Steep peaked clock tower spire + brass finial
    Z(0.0, cy, tz0 + 22.0, 9.5, 6.8, C_FADED_TEAL, 4, 0.35)
    Z(0.0, cy, tz0 + 23.0, 8.8, 6.95, C_SNOW, 4, 0.42)
    Z(0.0, cy, tz0 + 31.2, 3.6, 0.28, C_BRASS, 6, 0.08)

    blank_sign(0.0, -hd - 0.55, fz + 10.6, w=13.5, h=2.8, face_dir=-1)
    # Interior desk, benches, shelves
    table(0.0, 6.0, fz, w=9.6, d=4.2, h=3.2)
    for bx in [-8.0, 8.0]:
        bench(bx, -2.5, fz, w=6.2)
    shelf_rack(-11.0, hd - 1.6, fz, w=5.6)
    return finish()


def build_house_row_a():
    """Twin attached miner cottages with pitched side-by-side gables (grey-brown & faded teal)."""
    begin("HouseRow_A", s=825)
    fz = 0.8
    hw, hd = 16.0, 10.0  # 32 x 20
    wh = 9.8
    B(0.0, -1.0, fz / 2, hw * 2 + 1.0, hd * 2 + 3.0, fz, C_TIMBER_DARK)
    # Left & right cottages share center wall with interior archway
    plank_wall_y(-8.0, -hd, fz, 16.0, wh, c=C_TIMBER_GREY, door_w=5.2, door_h=8.2,
                 windows=[(-12.8, fz + 4.8, 3.4, 3.2, False, False)], face_dir=-1)
    plank_wall_y(8.0, -hd, fz, 16.0, wh, c=C_FADED_TEAL, door_w=5.2, door_h=8.2,
                 windows=[(12.8, fz + 4.8, 3.4, 3.2, True, False)], face_dir=-1)
    plank_wall_y(0.0, hd, fz, hw * 2, wh, c=C_TIMBER_GREY,
                 windows=[(-8.0, fz + 4.8, 4.0, 3.4, False, False), (8.0, fz + 4.8, 4.0, 3.4, False, False)], face_dir=1)
    plank_wall_x(-hw, 0.0, fz, hd * 2, wh, c=C_TIMBER_GREY, windows=[(0.0, fz + 4.8, 3.8, 3.2, False, False)], face_dir=-1)
    plank_wall_x(hw, 0.0, fz, hd * 2, wh, c=C_FADED_TEAL, windows=[(0.0, fz + 4.8, 3.8, 3.2, False, False)], face_dir=1)
    # Twin side-by-side gable roofs along Y
    for cx, cc in [(-8.0, C_TIMBER_GREY), (8.0, C_FADED_TEAL)]:
        for sy in S:
            from kitlib import face
            for side in S:
                face([(cx - 8.2, sy * (hd + side * 0.36), fz + wh),
                      (cx + 8.2, sy * (hd + side * 0.36), fz + wh),
                      (cx, sy * (hd + side * 0.36), fz + wh + 5.0)], cc, [0, sy, 0])
        for s in S:
            rot_box(cx + s * 4.4, 0.0, fz + wh + 2.5, 9.6, hd * 2 + 2.4, 0.5, C_CORRUGATED, ry=s * 0.55)
            rot_box(cx + s * 4.4, 0.0, fz + wh + 3.02, 9.8, hd * 2 + 2.6, 0.58, C_SNOW, ry=s * 0.55)
    blank_sign(-8.0, -hd - 0.55, fz + 9.4, w=7.2, h=1.8, face_dir=-1)
    blank_sign(8.0, -hd - 0.55, fz + 9.4, w=7.2, h=1.8, face_dir=-1)
    snow_drift_blob(-hw + 1.2, -hd - 1.2, 0.0, rx=2.6, ry=2.0, h=0.8)
    crate_bin(hw - 2.6, -hd - 1.6, fz, w=2.6, d=2.0, h=1.5, c=C_TIMBER_LIGHT)
    _bunk(-12.2, 5.5, fz)
    table(8.0, 4.5, fz, w=5.6, d=3.2, h=2.9)
    return finish()


def build_house_row_b():
    """Twin attached miner cottages with slanted shed roof & rusted red accents (different silhouette!)."""
    begin("HouseRow_B", s=826)
    fz = 0.8
    hw, hd = 16.0, 10.0
    wh_f, wh_b = 11.4, 8.6
    B(0.0, -1.0, fz / 2, hw * 2 + 1.0, hd * 2 + 3.0, fz, C_TIMBER_DARK)
    plank_wall_y(-8.0, -hd, fz, 16.0, wh_f, c=C_TIMBER_LIGHT, door_w=5.2, door_h=8.2,
                 windows=[(-12.8, fz + 5.0, 3.4, 3.2, True, False)], face_dir=-1)
    plank_wall_y(8.0, -hd, fz, 16.0, wh_f, c=C_RUST, door_w=5.2, door_h=8.2,
                 windows=[(12.8, fz + 5.0, 3.4, 3.2, False, False)], face_dir=-1)
    plank_wall_y(0.0, hd, fz, hw * 2, wh_b, c=C_TIMBER_GREY,
                 windows=[(-8.0, fz + 4.4, 4.0, 3.2, False, False), (8.0, fz + 4.4, 4.0, 3.2, True, False)], face_dir=1)
    plank_wall_x(-hw, 0.0, fz, hd * 2, wh_b, c=C_TIMBER_LIGHT, windows=[(0.0, fz + 4.4, 3.8, 3.2, False, False)], face_dir=-1)
    plank_wall_x(hw, 0.0, fz, hd * 2, wh_b, c=C_RUST, windows=[(0.0, fz + 4.4, 3.8, 3.2, False, False)], face_dir=1)
    for sx in S:
        from kitlib import face
        for side in S:
            xx = sx * (hw + side * 0.36)
            face([(xx, -hd, fz + wh_b), (xx, hd, fz + wh_b), (xx, -hd, fz + wh_f)],
                 C_TIMBER_LIGHT if sx < 0 else C_RUST, [sx * side, 0, 0])
    for i in range(9):
        t = i / 8.0
        yy = -hd - 1.2 + t * (hd * 2 + 2.4)
        zz = fz + wh_f + 0.05 - t * (wh_f - wh_b + 0.45)
        B(0.0, yy, zz, hw * 2 + 2.2, 2.7, 0.48, C_CORRUGATED)
        B(0.0, yy, zz + 0.52, hw * 2 + 2.5, 2.8, 0.56, C_SNOW, 0.14)
    blank_sign(0.0, -hd - 0.55, fz + 10.2, w=12.0, h=2.0, face_dir=-1)
    snow_drift_blob(hw - 1.4, -hd - 1.2, 0.0, rx=2.8, ry=2.0, h=0.82)
    barrel(-hw + 2.8, -hd - 1.5, fz, h=2.9, r=1.0, c=C_RUST)
    crate_bin(-12.5, 6.0, fz, w=2.8, d=2.4, h=1.8, c=C_TIMBER_GREY)
    table(8.0, 4.5, fz, w=5.6, d=3.2, h=2.9)
    return finish()


def build_platform_piece():
    """Exact 40-stud repeatable train platform segment! Top surface at Z = 5.5 above rail base (z = 0)."""
    begin("PlatformPiece", s=827)
    L, W, top_z = 40.0, 12.0, 5.5
    # Heavy pilings grounded at z=0 with X-bracing
    for px in [-17.0, -5.6, 5.6, 17.0]:
        for sy in S:
            Z(px, sy * 4.8, 0.0, top_z - 0.5, 0.65, C_TIMBER_DARK, 8)
            B(px, sy * 4.8, 0.45, 1.8, 1.8, 0.9, C_STONE)
        beam((px, -4.8, 0.8), (px, 4.8, top_z - 1.0), 0.22, C_TIMBER_GREY)
        beam((px, 4.8, 0.8), (px, -4.8, top_z - 1.0), 0.22, C_TIMBER_GREY)
    # Stringers
    for sy in S:
        B(0.0, sy * 4.5, top_z - 0.72, L, 0.85, 0.75, C_TIMBER_DARK)
    # Individual planks, top flush at Z = 5.50!
    n_p = 20
    pw = L / n_p
    for i in range(n_p):
        px = -L / 2 + (i + 0.5) * pw
        B(px, 0.0, top_z - 0.18, pw - 0.06, W, 0.36, C_TIMBER_LIGHT if i % 2 == 0 else C_TIMBER_GREY)
    # Faded yellow track-side safety stripe along -Y edge
    B(0.0, -W / 2 + 0.55, top_z + 0.02, L, 0.95, 0.08, C_FADED_YELLOW)
    # Single warm lamp post centered on rear (+Y) edge (matching mining-town-mood.png!)
    post(0.0, W / 2 - 1.2, top_z, 9.2, c=C_TIMBER_DARK, w=0.68)
    B(0.0, W / 2 - 2.1, top_z + 8.8, 0.38, 2.2, 0.38, C_IRON)
    lantern(0.0, W / 2 - 2.9, top_z + 6.9, scale=0.82, lit=True)
    return finish()


def build_mining_station():
    """Small weathered stone & timber train station aligned to Z = 5.5 platform top."""
    begin("MiningStation", s=828)
    fz = 5.5  # matches PlatformPiece top exactly!
    hw, hd = 16.0, 9.5  # 32 x 19
    wh = 10.6
    # Heavy stone foundation base down to z=0
    B(0.0, 0.0, fz / 2, hw * 2 + 1.2, hd * 2 + 1.2, fz, C_STONE)
    plank_wall_y(0.0, -hd, fz, hw * 2, wh, c=C_TIMBER_GREY, door_w=5.8, door_h=8.4,
                 windows=[(-10.0, fz + 4.8, 4.8, 3.8, False, True), (10.0, fz + 4.8, 4.8, 3.8, False, False)],
                 face_dir=-1, warm=False)
    plank_wall_y(0.0, hd, fz, hw * 2, wh, c=C_TIMBER_GREY, door_w=5.4, door_h=8.4,
                 windows=[(-10.0, fz + 4.8, 4.8, 3.8, False, False), (10.0, fz + 4.8, 4.8, 3.8, False, False)],
                 face_dir=1, warm=False)
    plank_wall_x(-hw, 0.0, fz, hd * 2, wh, c=C_TIMBER_GREY, windows=[(0.0, fz + 4.8, 4.4, 3.8, False, False)], face_dir=-1)
    plank_wall_x(hw, 0.0, fz, hd * 2, wh, c=C_TIMBER_GREY, windows=[(0.0, fz + 4.8, 4.4, 3.8, False, False)], face_dir=1)
    for sx in S:
        for sy in S:
            corner_trim(sx * (hw + 0.05), sy * (hd + 0.05), fz, wh)
    ridge_roof(hw * 2 + 0.8, hd * 2 + 1.2, fz + wh + 0.1, 5.4, accent=C_FADED_TEAL, plank_c=C_CORRUGATED, gable_c=C_TIMBER_GREY, icicle_n=10)
    blank_sign(0.0, -hd - 1.15, fz + 11.4, w=13.8, h=3.0, face_dir=-1)
    # Interior ticket desk & benches
    B(-8.0, 2.5, fz + 2.0, 9.0, 2.6, 4.0, C_TIMBER_DARK)
    B(-8.0, 2.5, fz + 4.1, 9.6, 3.0, 0.4, C_TIMBER_LIGHT)
    bench(8.5, 4.2, fz, w=6.8)
    Z(0.0, 0.0, fz + wh - 2.6, 7.6, 0.12, C_IRON, 6)
    lantern(0.0, 0.0, fz + wh - 3.9, scale=0.82, lit=True)
    return finish()


def build_high_pass_outpost_camp():
    """Warm friendly wind-sheltered camp at end of zone: stone & timber, thick chimney, warm windows & blazing beacon!"""
    begin("HighPassOutpostCamp", s=829)
    hw, hd = 15.0, 12.0  # 30 x 24
    wh = 10.8
    fz = 1.0
    B(0.0, -2.0, fz / 2, hw * 2 + 3.0, hd * 2 + 6.0, fz, C_STONE)
    plank_wall_y(0.0, -hd, fz, hw * 2, wh, c=C_TIMBER_LIGHT, door_w=5.8, door_h=8.6,
                 windows=[(-9.2, fz + 5.2, 4.8, 4.0, False, True), (9.2, fz + 5.2, 4.8, 4.0, False, True)],
                 face_dir=-1, warm=True)
    plank_wall_y(0.0, hd, fz, hw * 2, wh, c=C_STONE,
                 windows=[(-7.5, fz + 5.2, 4.6, 3.8, False, True), (7.5, fz + 5.2, 4.6, 3.8, False, True)],
                 face_dir=1, warm=True)
    plank_wall_x(-hw, 0.0, fz, hd * 2, wh, c=C_TIMBER_LIGHT,
                 windows=[(0.0, fz + 5.2, 4.8, 3.8, False, True)], face_dir=-1, warm=True)
    plank_wall_x(hw, 0.0, fz, hd * 2, wh, c=C_STONE,
                 windows=[(0.0, fz + 5.2, 4.8, 3.8, False, True)], face_dir=1, warm=True)
    # Stone windbreak buttress walls flanking rear/side
    for sx in S:
        B(sx * (hw + 1.2), 2.5, fz + 4.5, 2.2, 11.0, 9.0, C_STONE)
        B(sx * (hw + 1.2), 2.5, fz + 9.3, 2.4, 11.4, 0.65, C_SNOW, 0.16)
    ridge_roof(hw * 2 + 0.8, hd * 2 + 1.0, fz + wh + 0.15, 7.2, accent=C_FADED_TEAL, plank_c=C_TIMBER_DARK, gable_c=C_TIMBER_LIGHT, icicle_n=10)
    # Big cozy stone hearth & chimney
    B(10.5, 7.5, fz + 10.5, 4.8, 4.8, 21.0, C_STONE)
    B(10.5, 7.5, fz + 21.15, 5.2, 5.2, 0.7, C_SNOW, 0.16)
    # Friendly tall SIGNAL BEACON mast standing on front-right deck!
    bx, by = 11.5, -hd - 3.6
    Z(bx, by, fz, 19.5, 0.55, C_TIMBER_DARK, 8)
    Z(bx, by, fz + 19.5, 1.4, 1.85, C_IRON, 8, 2.6)
    part("Glow")
    for i in range(6):
        a = i * pi / 3
        Z(bx + 0.95 * cos(a), by + 0.95 * sin(a), fz + 20.9, 2.6 + 0.8 * (i % 2), 0.72, C_FLAME_O if i % 2 else C_FLAME_G, 6, 0)
    obj("HighPassOutpostCamp")
    # Warm porch lanterns & interior furnishings
    wall_bracket_lamp(-4.5, -hd - 0.4, fz + 7.8, face_dir=-1, scale=0.84, lit=True)
    wall_bracket_lamp(4.5, -hd - 0.4, fz + 7.8, face_dir=-1, scale=0.84, lit=True)
    blank_sign(0.0, -hd - 0.6, fz + 10.6, w=12.0, h=2.6, face_dir=-1)
    table(-5.0, 2.5, fz, w=6.8, d=3.8, h=3.0)
    bench(-5.0, -1.0, fz, w=5.8)
    _bunk(-10.5, 7.2, fz)
    shelf_rack(2.5, hd - 1.6, fz, w=6.0)
    return finish()


if __name__ == "__main__":
    build_saloon()
    build_assay_office()
    build_miners_bunkhouse()
    build_workshop()
    build_town_hall()
    build_house_row_a()
    build_house_row_b()
    build_platform_piece()
    build_mining_station()
    build_high_pass_outpost_camp()
