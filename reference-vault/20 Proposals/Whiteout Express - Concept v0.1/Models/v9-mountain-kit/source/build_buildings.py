"""Build WeatherStation, CliffHut, SignalHouse, IceCave, RaiderLookout, CableCarStation, CableCar."""
import random
from math import cos, pi, sin
from kitlib import (
    B, S, Z, beam, begin, bench, blank_sign, boulder, corner_trim, crate_bin,
    finish, flag_banner, gable_fill, icicle_row, lantern, obj, part,
    plank_wall_x, plank_wall_y, post, rail, ridge_roof, rot_box, shelf_rack,
    snow_drift_blob, snow_roof, stair, table, tube, wall_bracket_lamp,
    woodpile,
    C_ASHLAR, C_BRASS, C_FLAME_G, C_FLAME_O, C_GLACIER_DARK, C_GLASS,
    C_GLASS_WARM, C_GRANITE, C_GRANITE_DARK, C_ICE, C_ICE_BLUE, C_IRON,
    C_LANTERN, C_OFFWHITE, C_RED_FLAG, C_SIGNAL_AMBER, C_SLATE_ROOF, C_SNOW,
    C_STEEL, C_TIMBER_DARK, C_TIMBER_LIGHT, C_TIMBER_MED,
)


def build_weather_station():
    """Main loot building: stacked expedition modules on braced steel legs/stone base,
    ribbed faceted radar dome with opening slit, lattice mast with guy wires, instrument rack,
    wind turbine, outdoor stairs, cable runs, generator hut, ice build-up on windward side (+X).
    Rich interior: consoles, screens, map wall, bunks, stove."""
    begin("WeatherStation", s=960)
    fz = 3.2  # Raised on braced steel legs over granite footing pads!
    hw, hd, wh = 16.5, 11.5, 12.2

    # Stone base plinth + braced steel leg frame elevating main operations module!
    B(0.0, 0.0, 0.7, hw * 2 + 2.8, hd * 2 + 2.8, 1.4, C_GRANITE)
    for sx in (-15.0, -5.0, 5.0, 15.0):
        for sy in (-10.0, 10.0):
            B(sx, sy, fz / 2 + 0.5, 1.5, 1.5, fz, C_STEEL)
    for sx in (-10.0, 10.0):
        beam((sx - 4.8, -10.0, 1.0), (sx + 4.8, -10.0, fz), 0.28, C_IRON, 6)
        beam((sx + 4.8, -10.0, 1.0), (sx - 4.8, -10.0, fz), 0.28, C_IRON, 6)
    B(0.0, 0.0, fz - 0.35, hw * 2 + 1.8, hd * 2 + 1.8, 0.7, C_STEEL)
    # Outdoor steel access stairs climbing up to front door platform!
    B(0.0, -hd - 2.6, fz - 0.3, 9.2, 4.4, 0.6, C_IRON)
    rail((-4.4, -hd - 4.5), (-3.0, -hd - 4.5), fz, c_post=C_IRON, c_bar=C_SIGNAL_AMBER)
    rail((3.0, -hd - 4.5), (4.4, -hd - 4.5), fz, c_post=C_IRON, c_bar=C_SIGNAL_AMBER)
    for i in range(4):
        B(0.0, -hd - 5.2 - i * 1.15, fz - 0.5 - i * 0.75, 5.8, 1.1, 0.45, C_STEEL)
    for sx in S:
        beam((sx * 2.8, -hd - 4.8, fz - 0.2), (sx * 2.8, -hd - 9.2, 0.2), 0.24, C_IRON, 6)

    # Main Operations Module (off-white expedition cladding + steel side walls)
    plank_wall_y(0.0, -hd, fz, hw * 2, wh, c=C_OFFWHITE, door_w=5.8, door_h=8.6,
                 windows=[(-10.0, fz + 5.6, 5.2, 4.2, True), (10.0, fz + 5.6, 5.2, 4.2, True)],
                 face_dir=-1, warm=True)
    plank_wall_y(0.0, hd, fz, hw * 2, wh, c=C_OFFWHITE,
                 windows=[(-8.5, fz + 5.6, 4.8, 4.0, True), (8.5, fz + 5.6, 4.8, 4.0, True)],
                 face_dir=1, warm=True)
    plank_wall_x(-hw, 0.0, fz, hd * 2, wh, c=C_STEEL,
                 windows=[(0.0, fz + 5.6, 5.0, 4.0, True)], face_dir=-1, warm=True)
    plank_wall_x(hw, 0.0, fz, hd * 2, wh, c=C_STEEL,
                 windows=[(0.0, fz + 5.6, 5.0, 4.0, True)], face_dir=1, warm=True)
    for sx in S:
        for sy in S:
            corner_trim(sx * (hw + 0.05), sy * (hd + 0.05), fz, wh, c1=C_ASHLAR, c2=C_RED_FLAG)
    # Red expedition stripe, steel parapet roof deck & snow cap
    rz = fz + wh + 1.5
    B(0.0, 0.0, fz + wh + 0.45, hw * 2 + 1.6, hd * 2 + 1.6, 0.9, C_STEEL)
    B(0.0, 0.0, fz + wh + 0.25, hw * 2 + 1.9, hd * 2 + 1.9, 0.55, C_RED_FLAG)
    B(0.0, 0.0, fz + wh + 1.2, hw * 2 + 1.8, hd * 2 + 1.8, 0.65, C_SNOW, 0.16)
    # Roof perimeter safety railing
    rail((-hw, -hd), (hw, -hd), rz - 0.1, c_post=C_IRON, c_bar=C_SIGNAL_AMBER)
    rail((-hw, hd), (hw, hd), rz - 0.1, c_post=C_IRON, c_bar=C_SIGNAL_AMBER)

    # Stacked Upper Observation Module (right side of roof, adds dramatic asymmetric silhouette!)
    B(7.0, 1.5, rz + 3.4, 11.8, 12.6, 6.8, C_STEEL)
    B(7.0, 1.5, rz + 7.1, 12.4, 13.2, 0.85, C_SNOW, 0.16)
    part("GlassWarm")
    B(7.0, -4.85, rz + 3.8, 7.6, 0.18, 2.8, C_GLASS_WARM)
    obj("WeatherStation")
    B(7.0, -4.95, rz + 5.4, 8.2, 0.42, 0.45, C_IRON)
    B(7.0, -4.95, rz + 2.2, 8.2, 0.42, 0.45, C_IRON)

    # Iconic ribbed faceted RADAR DOME with dark opening slit!
    rx, ry = -7.2, 0.5
    Z(rx, ry, rz, 2.4, 6.0, C_STEEL, 12, 5.4)
    Z(rx, ry, rz + 2.4, 3.8, 5.4, C_OFFWHITE, 12, 6.6)
    Z(rx, ry, rz + 6.2, 3.6, 6.6, C_OFFWHITE, 12, 4.4)
    Z(rx, ry, rz + 9.8, 1.8, 4.4, C_OFFWHITE, 12, 1.0)
    # Dark observation slit & structural steel meridian ribs
    B(rx, ry - 5.2, rz + 6.6, 1.6, 2.4, 5.8, C_IRON)
    for k in range(6):
        a = k * pi / 3.0
        beam((rx + 5.4 * cos(a), ry + 5.4 * sin(a), rz + 2.4), (rx + 6.4 * cos(a), ry + 6.4 * sin(a), rz + 6.2), 0.18, C_STEEL, 5)
        beam((rx + 6.4 * cos(a), ry + 6.4 * sin(a), rz + 6.2), (rx + 4.3 * cos(a), ry + 4.3 * sin(a), rz + 9.8), 0.18, C_STEEL, 5)

    # Tall LATTICE ANTENNA MAST with cross-bracing & guy wires!
    mx, my, mh = 11.2, 4.5, 25.0
    m_base = rz + 7.2
    for sx in (-0.85, 0.85):
        for sy in (-0.85, 0.85):
            beam((mx + sx, my + sy, m_base), (mx + sx * 0.45, my + sy * 0.45, m_base + mh), 0.14, C_STEEL, 5)
    for z in range(0, int(mh), 5):
        t0, t1 = z / mh, min(1.0, (z + 5) / mh)
        s0, s1 = 0.85 * (1 - 0.55 * t0), 0.85 * (1 - 0.55 * t1)
        beam((mx - s0, my - s0, m_base + z), (mx + s1, my - s1, m_base + z + 5), 0.08, C_RED_FLAG, 4)
        beam((mx + s0, my + s0, m_base + z), (mx - s1, my + s1, m_base + z + 5), 0.08, C_RED_FLAG, 4)
    # Guy wires anchoring mast to roof corners
    for gx, gy in [(-14.0, 9.5), (15.5, -9.0), (15.5, 9.5)]:
        beam((mx, my, m_base + mh * 0.78), (gx, gy, rz), 0.06, C_IRON, 4)
    part("Glow")
    Z(mx, my, m_base + mh, 1.4, 0.62, C_LANTERN, 8)
    obj("WeatherStation")

    # Small WIND TURBINE on West-front roof edge!
    wx_t, wy_t = -14.2, -8.5
    Z(wx_t, wy_t, rz, 10.5, 0.34, C_STEEL, 6, 0.22)
    B(wx_t, wy_t - 0.6, rz + 10.5, 1.1, 1.8, 1.0, C_OFFWHITE)
    for k in range(3):
        a = k * 2 * pi / 3.0 + 0.3
        rot_box(wx_t + 2.2 * cos(a), wy_t - 1.5, rz + 10.5 + 2.2 * sin(a), 4.6, 0.16, 0.45, C_OFFWHITE, ry=-a)

    # Generator hut & cable run on West ground flank!
    B(-hw - 3.6, 2.5, 3.0, 5.6, 7.6, 4.6, C_STEEL)
    B(-hw - 3.6, 2.5, 5.6, 6.0, 8.0, 0.65, C_SNOW, 0.15)
    Z(-hw - 4.4, 4.8, 5.4, 3.4, 0.32, C_IRON, 6)
    beam((-hw - 1.2, 2.5, 3.8), (-hw + 0.4, 2.5, fz + 2.0), 0.22, C_IRON, 5)
    beam((-hw - 1.2, 1.4, 3.5), (-hw + 0.4, 1.4, fz + 1.8), 0.16, C_SIGNAL_AMBER, 5)

    # Ice build-up on windward side (+X wall & eaves)
    icicle_row(hw + 0.8, -10.5, hw + 0.8, 10.5, fz + wh + 0.6, count=12, min_len=1.2, max_len=3.4, r_base=0.22)
    boulder(hw + 1.6, 2.5, 0.0, 2.8, 6.8, 5.2, C_ICE_BLUE, random.Random(960), snow_cap=True)

    # Instrument rack, front lamp & blank sign
    B(4.5, -7.8, rz + 2.2, 4.0, 1.2, 4.4, C_IRON)
    Z(4.5, -7.8, rz + 4.4, 3.0, 0.18, C_STEEL, 6)
    B(4.5, -7.8, rz + 7.2, 3.4, 0.22, 0.22, C_SIGNAL_AMBER)
    wall_bracket_lamp(4.2, -hd - 0.4, fz + 8.0, face_dir=-1, scale=0.84, lit=True)
    blank_sign(0.0, -hd - 0.6, fz + 10.8, w=12.5, h=2.6, face_dir=-1)

    # Interior: telemetry consoles, glowing screens, map wall, bunks, cast-iron stove!
    table(-7.5, 6.5, fz, w=10.5, d=3.6, h=3.1, c_top=C_STEEL)
    for sx in (-10.0, -7.0, -4.0):
        B(sx, 7.6, fz + 4.2, 2.2, 0.45, 1.8, C_IRON)
        part("Glow")
        B(sx, 7.35, fz + 4.2, 1.8, 0.12, 1.35, C_ICE_BLUE)
        obj("WeatherStation")
    # Wall map on rear wall
    B(6.5, hd - 0.6, fz + 7.4, 9.2, 0.35, 5.0, C_TIMBER_DARK)
    B(6.5, hd - 0.8, fz + 7.4, 8.4, 0.16, 4.2, C_OFFWHITE)
    # Bunks & warm potbelly stove
    B(11.0, -2.0, fz + 1.5, 4.6, 7.2, 0.45, C_TIMBER_DARK)
    B(11.0, -2.0, fz + 1.9, 4.2, 6.8, 0.48, C_RED_FLAG)
    for bx in (-2.1, 2.1):
        for by in (-3.3, 3.3):
            B(11.0 + bx, -2.0 + by, fz + 0.85, 0.34, 0.34, 1.7, C_TIMBER_DARK)
    Z(-12.2, -4.8, fz, 3.6, 1.15, C_IRON, 8)
    Z(-12.2, -4.8, fz + 3.6, 8.8, 0.32, C_IRON, 6)
    crate_bin(-8.0, -6.5, fz, w=3.2, d=2.6, h=1.8, c=C_RED_FLAG)
    return finish()


def build_cliff_hut():
    """Cozy wooden alpine refuge bolted to a granite cliff ledge with trim, snow, icicles,
    stacked wood, porch railing, lantern & furnished interior."""
    begin("CliffHut", s=961)
    r = random.Random(961)
    fz = 4.2
    boulder(0.0, 1.0, 0.0, 11.4, 9.8, 4.4, C_GRANITE, r, snow_cap=True)
    boulder(-5.6, 2.5, 0.0, 5.8, 5.4, 3.8, C_GRANITE_DARK, r, snow_cap=True)
    boulder(5.8, 1.8, 0.0, 5.8, 5.6, 4.0, C_GRANITE, r, snow_cap=True)
    hw, hd, wh = 6.8, 6.2, 8.8
    for sx in S:
        beam((sx * 5.8, -8.2, 0.0), (sx * 5.8, -8.2, fz), 0.52, C_STEEL)
        beam((sx * 5.8, -8.2, 0.6), (sx * 5.8, -5.0, fz - 0.3), 0.28, C_IRON)
    B(0.0, -1.2, fz - 0.25, hw * 2 + 1.4, hd * 2 + 4.4, 0.52, C_TIMBER_DARK)
    # 5 entrance steps with timber stringers & handrail
    for i in range(5):
        B(0.0, -13.2 + (i + 0.5) * 0.95, (i + 1) * (fz / 5.0) - 0.3, 5.6, 1.0, 0.65, C_TIMBER_LIGHT)
    for sx in S:
        beam((sx * 2.5, -13.2, 0.1), (sx * 2.5, -8.4, fz - 0.25), 0.34, C_TIMBER_DARK)
        beam((sx * 2.5, -13.2, 2.9), (sx * 2.5, -8.4, fz + 2.7), 0.16, C_IRON)
        Z(sx * 2.5, -13.2, 0.0, 3.05, 0.14, C_IRON, 5)
        Z(sx * 2.5, -8.4, fz - 0.3, 3.15, 0.14, C_IRON, 5)
    # Porch corner posts & cozy woodpile
    for sx in S:
        post(sx * 5.8, -8.2, fz, 8.6, c=C_TIMBER_DARK, w=0.72)
    woodpile(-4.4, -7.2, fz, w=3.4, d=1.6, rows=3)
    plank_wall_y(0.0, -hd, fz, hw * 2, wh, c=C_TIMBER_MED, door_w=5.2, door_h=8.0, face_dir=-1, warm=True)
    plank_wall_y(0.0, hd, fz, hw * 2, wh, c=C_TIMBER_MED, windows=[(0.0, fz + 4.6, 4.2, 3.4, True)], face_dir=1, warm=True)
    plank_wall_x(-hw, 0.0, fz, hd * 2, wh, c=C_TIMBER_MED, windows=[(0.0, fz + 4.6, 4.0, 3.4, True)], face_dir=-1, warm=True)
    plank_wall_x(hw, 0.0, fz, hd * 2, wh, c=C_TIMBER_MED, windows=[(0.0, fz + 4.6, 4.0, 3.4, True)], face_dir=1, warm=True)
    for sx in S:
        for sy in S:
            corner_trim(sx * (hw + 0.05), sy * (hd + 0.05), fz, wh, c1=C_ASHLAR, c2=C_TIMBER_DARK)
    for sy in S:
        gable_fill(hw + 0.2, sy * hd, fz + wh - 0.1, 4.8, C_TIMBER_DARK, thickness=0.72)
    snow_roof(hw + 0.35, hd + 1.2, -0.8, fz + wh + 0.1, 5.2, accent=C_RED_FLAG, plank_c=C_SLATE_ROOF, icicle_n=10)
    # Stone chimney stove pipe
    Z(4.2, 2.8, fz + wh + 1.0, 5.4, 0.55, C_IRON, 8)
    Z(4.2, 2.8, fz + wh + 6.4, 0.32, 0.85, C_IRON, 8, 0.2)
    wall_bracket_lamp(3.8, -hd - 0.4, fz + 6.8, face_dir=-1, scale=0.78, lit=True)
    # Interior bunk, table, crates & small stove
    bench(-3.6, 3.8, fz, w=4.8)
    table(3.0, 2.8, fz, w=4.2, d=2.6, h=2.8)
    crate_bin(3.6, -2.5, fz, w=2.4, d=2.0, h=1.6, c=C_TIMBER_LIGHT)
    Z(4.2, 2.8, fz, 2.8, 0.9, C_IRON, 8)
    return finish()


def build_signal_house():
    """Narrow two-storey railway signal house with ZERO window holes, trim, snow overhang,
    semaphore signal mast, balcony ledge, lantern & furnished interior."""
    begin("SignalHouse", s=962)
    hw, hd, wh, fz = 7.8, 7.2, 18.8, 1.0
    B(0.0, 0.0, fz / 2, hw * 2 + 1.6, hd * 2 + 1.6, fz, C_ASHLAR)
    plank_wall_y(0.0, -hd, fz, hw * 2, wh, c=C_ASHLAR, door_w=5.2, door_h=8.2,
                 windows=[(0.0, fz + 13.6, 8.8, 4.6, True)], face_dir=-1, warm=True)
    plank_wall_y(0.0, hd, fz, hw * 2, wh, c=C_ASHLAR,
                 windows=[(0.0, fz + 13.6, 8.8, 4.6, True)], face_dir=1, warm=True)
    plank_wall_x(-hw, 0.0, fz, hd * 2, wh, c=C_TIMBER_DARK,
                 windows=[(0.0, fz + 13.6, 7.8, 4.6, True)], face_dir=-1, warm=True)
    plank_wall_x(hw, 0.0, fz, hd * 2, wh, c=C_TIMBER_DARK,
                 windows=[(0.0, fz + 13.6, 7.8, 4.6, True)], face_dir=1, warm=True)
    # Waist band timber trim separating lower stone interlocking room from upper control cabin
    B(0.0, 0.0, fz + 9.4, hw * 2 + 1.1, hd * 2 + 1.1, 0.95, C_TIMBER_DARK)
    # Small canopy hood over doorway
    rot_box(0.0, -hd - 1.5, fz + 9.0, 7.2, 2.6, 0.42, C_SLATE_ROOF, rx=0.28)
    rot_box(0.0, -hd - 1.6, fz + 9.45, 7.4, 2.8, 0.45, C_SNOW, rx=0.28)
    for sx in S:
        for sy in S:
            corner_trim(sx * (hw + 0.05), sy * (hd + 0.05), fz, wh, c1=C_ASHLAR, c2=C_STEEL)
    for sy in S:
        gable_fill(hw + 0.2, sy * hd, fz + wh - 0.1, 5.2, C_TIMBER_DARK, thickness=0.72)
    snow_roof(hw + 0.35, hd + 0.4, 0.0, fz + wh + 0.1, 5.4, accent=C_SIGNAL_AMBER, plank_c=C_SLATE_ROOF, icicle_n=10)
    # Tall semaphore signal mast with twin red/amber blades & glowing signal lenses!
    mx, my = hw + 2.4, -hd + 1.5
    B(hw + 1.2, my, fz + 0.8, 3.0, 2.2, 1.6, C_STEEL)
    Z(mx, my, fz, 26.0, 0.44, C_STEEL, 8)
    rot_box(mx + 3.4, my - 0.3, fz + 23.5, 6.8, 0.28, 1.35, C_RED_FLAG, ry=-0.18)
    rot_box(mx - 3.0, my - 0.3, fz + 19.5, 6.0, 0.28, 1.3, C_SIGNAL_AMBER, ry=0.22)
    part("Glow")
    Z(mx, my - 0.55, fz + 23.5, 0.5, 0.65, C_LANTERN, 8)
    Z(mx, my - 0.55, fz + 19.5, 0.5, 0.65, C_LANTERN, 8)
    obj("SignalHouse")
    wall_bracket_lamp(-4.0, -hd - 0.4, fz + 7.2, face_dir=-1, scale=0.78, lit=True)
    # Woodpile & interior control desk/levers
    woodpile(-hw - 1.6, 0.0, fz, w=3.0, d=1.8, rows=3)
    table(0.0, 2.5, fz, w=6.8, d=3.6, h=3.0)
    crate_bin(-4.2, 3.2, fz, w=2.4, d=2.0, h=1.6, c=C_RED_FLAG)
    return finish()


def build_ice_cave():
    """Dramatic blue-ice loot cave, 14 wide x 13 high clear opening, single cavernous main room."""
    begin("IceCave", s=963)
    r = random.Random(963)
    B(0.0, 6.0, 0.2, 32.0, 30.0, 0.4, C_GLACIER_DARK)
    for sx in S:
        boulder(sx * 14.2, -3.5, 0.0, 7.2, 6.5, 16.5, C_ICE_BLUE, r, snow_cap=True)
        boulder(sx * 15.8, 5.5, 0.0, 7.8, 8.2, 18.5, C_GLACIER_DARK, r, snow_cap=True)
        boulder(sx * 14.2, 14.5, 0.0, 7.5, 6.8, 16.5, C_ICE_BLUE, r, snow_cap=True)
    boulder(0.0, 19.2, 0.0, 16.0, 6.5, 18.5, C_GLACIER_DARK, r, snow_cap=True)
    boulder(0.0, 5.5, 13.8, 18.0, 15.5, 10.5, C_ICE_BLUE, r, snow_cap=True)
    for ix, iy, ln in [(-4.2, -4.5, 3.2), (3.8, -4.5, 2.8), (-6.5, 4.0, 3.8), (6.5, 6.0, 3.4), (0.0, 11.0, 4.0)]:
        Z(ix, iy, 15.2, -ln, 0.65, C_ICE, 5, 0.04)
    crate_bin(0.0, 10.5, 0.4, w=3.8, d=3.0, h=2.0, c=C_BRASS)
    return finish()


def build_raider_lookout():
    """Fortified stone & steel raider post with raised watch platform, brazier, sandbags/crates,
    warning flag, snow drifts & lantern."""
    begin("RaiderLookout", s=964)
    hw, hd, wh, fz = 8.2, 7.8, 9.8, 0.8
    B(0.0, 0.0, fz / 2, hw * 2 + 1.6, hd * 2 + 1.6, fz, C_GRANITE)
    plank_wall_y(0.0, -hd, fz, hw * 2, wh, c=C_ASHLAR, door_w=5.2, door_h=8.0, face_dir=-1, warm=True)
    plank_wall_y(0.0, hd, fz, hw * 2, wh, c=C_ASHLAR, windows=[(0.0, fz + 4.8, 4.4, 3.4, True)], face_dir=1, warm=True)
    for sx in S:
        plank_wall_x(sx * hw, 0.0, fz, hd * 2, wh, c=C_STEEL, windows=[(0.0, fz + 4.8, 4.2, 3.4, True)], face_dir=sx, warm=True)
    top_z = fz + wh
    B(0.0, 0.0, top_z + 0.4, hw * 2 + 2.4, hd * 2 + 2.4, 0.8, C_STEEL)
    # Corner battlement shields on watch deck
    for sx in S:
        for sy in S:
            B(sx * (hw + 0.4), sy * (hd + 0.4), top_z + 2.2, 3.4, 3.4, 2.8, C_IRON)
            B(sx * (hw + 0.4), sy * (hd + 0.4), top_z + 3.8, 3.6, 3.6, 0.45, C_SNOW, 0.12)
    rail((-hw - 0.5, -hd - 0.5), (hw + 0.5, -hd - 0.5), top_z + 0.8, c_post=C_IRON, c_bar=C_RED_FLAG)
    rail((-hw - 0.5, hd + 0.5), (hw + 0.5, hd + 0.5), top_z + 0.8, c_post=C_IRON, c_bar=C_RED_FLAG)
    rail((-hw - 0.5, -hd - 0.5), (-hw - 0.5, hd + 0.5), top_z + 0.8, c_post=C_IRON, c_bar=C_RED_FLAG)
    rail((hw + 0.5, -hd - 0.5), (hw + 0.5, hd + 0.5), top_z + 0.8, c_post=C_IRON, c_bar=C_RED_FLAG)
    for dx in [-0.7, 0.7]:
        beam((hw + 1.4, dx, 0.0), (hw + 1.4, dx, top_z + 1.4), 0.16, C_IRON)
        beam((hw + 0.4, dx, top_z), (hw + 1.4, dx, top_z), 0.18, C_IRON)
    for i in range(8):
        beam((hw + 1.4, -0.7, 1.0 + i * 1.3), (hw + 1.4, 0.7, 1.0 + i * 1.3), 0.1, C_TIMBER_LIGHT)
    Z(0.0, 0.0, top_z + 0.8, 1.8, 1.6, C_IRON, 8, 2.3)
    part("Glow")
    for i in range(6):
        a = i * 2 * pi / 6
        Z(0.75 * cos(a), 0.75 * sin(a), top_z + 2.5, 2.6 + 0.7 * (i % 2), 0.65, C_FLAME_O if i % 2 else C_FLAME_G, 6, 0)
    obj("RaiderLookout")
    flag_banner(-hw + 0.6, -hd + 0.6, top_z + 0.8, h=8.5, c_flag=C_RED_FLAG, dir_x=-1.0, w=3.4, fh=1.9)
    wall_bracket_lamp(4.0, -hd - 0.4, fz + 6.8, face_dir=-1, scale=0.78, lit=True)
    snow_drift_blob(-hw - 0.8, 3.0, 0.0, rx=2.6, ry=3.8, h=1.15)
    crate_bin(-3.5, 3.2, fz, w=2.8, d=2.4, h=1.8, c=C_TIMBER_LIGHT)
    table(3.0, 3.2, fz, w=4.4, d=2.4, h=2.8)
    return finish()


def build_cable_car_station():
    """Abandoned mountain lift station (rare big-loot site!).
    Red bull-wheel is raised ABOVE the doorway on a proper steel A-frame gantry with cables
    and boarding deck so the doorway view is completely unobstructed!"""
    begin("CableCarStation", s=965)
    hw, hd, wh, fz = 16.0, 12.5, 14.5, 1.4
    B(0.0, 0.0, fz / 2, hw * 2 + 2.2, hd * 2 + 2.2, fz, C_ASHLAR)
    # Forward timber boarding deck extending -Y
    B(0.0, -hd - 3.6, fz - 0.25, hw * 2 - 4.0, 7.2, 0.5, C_TIMBER_DARK)
    for px in (-13.0, 13.0):
        B(px, -hd - 6.2, fz / 2, 1.8, 1.8, fz, C_ASHLAR)
    plank_wall_y(0.0, -hd, fz, hw * 2, wh, c=C_STEEL, door_w=12.4, door_h=11.6,
                 windows=[(-11.4, fz + 6.4, 4.4, 4.0, False), (11.4, fz + 6.4, 4.4, 4.0, False)],
                 face_dir=-1, warm=False)
    plank_wall_y(0.0, hd, fz, hw * 2, wh, c=C_ASHLAR,
                 windows=[(-8.0, fz + 6.4, 4.8, 4.0, False), (8.0, fz + 6.4, 4.8, 4.0, False)],
                 face_dir=1, warm=False)
    for sx in S:
        plank_wall_x(sx * hw, 0.0, fz, hd * 2, wh, c=C_STEEL,
                     windows=[(0.0, fz + 6.4, 5.2, 4.2, False)], face_dir=sx, warm=False)
        for sy in S:
            corner_trim(sx * (hw + 0.06), sy * (hd + 0.06), fz, wh, c1=C_ASHLAR, c2=C_RED_FLAG)
    for sy in S:
        gable_fill(hw + 0.2, sy * hd, fz + wh - 0.1, 6.2, C_STEEL, thickness=0.78)
    snow_roof(hw + 0.35, hd + 0.4, 0.0, fz + wh + 0.1, 6.4, accent=C_RED_FLAG, plank_c=C_SLATE_ROOF, icicle_n=12)

    # Raised steel cable GANTRY frame lifting the red bull-wheel cleanly ABOVE the 11.6 doorway!
    gz = fz + wh + 0.2  # 16.1 -> clear above doorway header!
    for sx in S:
        # Steel support legs planted on boarding deck corners outside doorway
        beam((sx * 7.8, -hd - 6.0, fz), (sx * 6.8, -hd - 6.0, gz + 1.0), 0.52, C_STEEL, 6)
        beam((sx * 7.8, -hd - 0.6, fz + 11.8), (sx * 6.8, -hd - 6.0, gz + 0.8), 0.36, C_IRON, 6)
    B(0.0, -hd - 6.0, gz + 0.8, 15.6, 1.8, 1.4, C_STEEL)
    B(0.0, -hd - 3.6, gz + 0.8, 2.2, 8.8, 1.5, C_STEEL)
    # Red bull-wheel seated neatly atop the raised gantry frame (completely clears door!)
    Z(0.0, -hd - 6.2, gz + 1.5, 1.5, 4.6, C_RED_FLAG, 14)
    Z(0.0, -hd - 6.2, gz + 1.1, 0.5, 5.0, C_IRON, 14)
    # Twin tension haul cables running straight into gable bay
    for sx in (-4.4, 4.4):
        beam((sx, -hd - 6.2, gz + 2.1), (sx, -hd - 24.0, gz + 5.2), 0.12, C_IRON, 5)
    wall_bracket_lamp(7.8, -hd - 0.4, fz + 9.2, face_dir=-1, scale=0.86, lit=True)
    blank_sign(0.0, -hd - 0.6, fz + 13.4, w=11.0, h=2.4, face_dir=-1)
    crate_bin(-9.5, 6.0, fz, w=3.2, d=2.6, h=1.8, c=C_BRASS)
    table(8.5, 5.5, fz, w=6.8, d=3.6, h=3.0)
    return finish()


def build_cable_car():
    """Abandoned alpine red & steel gondola cabin with overhead hanger arm & trolley wheel."""
    begin("CableCar", s=966)
    B(0.0, 0.0, 0.45, 7.6, 10.2, 0.9, C_IRON)
    B(0.0, 0.0, 4.2, 7.4, 10.0, 6.6, C_RED_FLAG, 0.16)
    B(0.0, 0.0, 2.4, 7.6, 10.2, 1.2, C_STEEL)
    B(0.0, 0.0, 7.8, 8.0, 10.6, 0.85, C_STEEL, 0.18)
    B(0.0, 0.0, 8.5, 8.2, 10.8, 0.6, C_SNOW, 0.16)
    part("Glass")
    for sy in S:
        B(0.0, sy * 5.05, 5.2, 5.4, 0.16, 3.0, C_GLASS)
    for sx in S:
        B(sx * 3.76, 0.0, 5.2, 0.16, 7.2, 3.0, C_GLASS)
    obj("CableCar")
    beam((0.0, 0.0, 8.2), (0.0, 0.0, 14.5), 0.45, C_STEEL, 6)
    B(0.0, 0.0, 14.8, 1.4, 4.6, 1.4, C_IRON)
    for dy in [-1.4, 1.4]:
        tube((-0.9, dy, 15.2), (0.9, dy, 15.2), 0.85, C_SIGNAL_AMBER, 8)
    return finish()


if __name__ == "__main__":
    build_weather_station()
    build_cliff_hut()
    build_signal_house()
    build_ice_cave()
    build_raider_lookout()
    build_cable_car_station()
    build_cable_car()
