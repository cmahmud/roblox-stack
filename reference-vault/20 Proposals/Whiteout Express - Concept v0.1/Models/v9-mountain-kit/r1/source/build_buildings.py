"""Build WeatherStation, CliffHut, SignalHouse, IceCave, RaiderLookout, CableCarStation, CableCar."""
import random
from math import cos, pi, sin
from kitlib import (
    B, S, Z, beam, begin, bench, blank_sign, boulder, corner_trim, crate_bin,
    finish, gable_fill, icicle_row, lantern, obj, part, plank_wall_x,
    plank_wall_y, post, rail, ridge_roof, rot_box, shelf_rack, snow_drift_blob,
    snow_roof, stair, table, tube, wall_bracket_lamp,
    C_ASHLAR, C_BRASS, C_FLAME_G, C_FLAME_O, C_GLACIER_DARK, C_GLASS,
    C_GLASS_WARM, C_GRANITE, C_GRANITE_DARK, C_ICE, C_ICE_BLUE, C_IRON,
    C_LANTERN, C_OFFWHITE, C_RED_FLAG, C_SIGNAL_AMBER, C_SLATE_ROOF, C_SNOW,
    C_STEEL, C_TIMBER_DARK, C_TIMBER_LIGHT, C_TIMBER_MED,
)


def build_weather_station():
    """Main loot building: radar dome, antenna mast, instrument rack, steel & off-white alpine panels."""
    begin("WeatherStation", s=960)
    hw, hd, wh, fz = 16.5, 11.5, 12.2, 1.4
    B(0.0, 0.0, fz / 2, hw * 2 + 2.2, hd * 2 + 2.2, fz, C_ASHLAR)
    plank_wall_y(0.0, -hd, fz, hw * 2, wh, c=C_OFFWHITE, door_w=5.8, door_h=8.6,
                 windows=[(-9.8, fz + 5.6, 5.2, 4.2, True), (9.8, fz + 5.6, 5.2, 4.2, True)],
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
    # Red expedition accent band & flat-reinforced steel deck roof
    B(0.0, 0.0, fz + wh + 0.5, hw * 2 + 1.6, hd * 2 + 1.6, 1.0, C_STEEL)
    B(0.0, 0.0, fz + wh + 0.25, hw * 2 + 1.8, hd * 2 + 1.8, 0.65, C_RED_FLAG)
    B(0.0, 0.0, fz + wh + 1.3, hw * 2 + 1.8, hd * 2 + 1.8, 0.6, C_SNOW, 0.16)
    # Iconic faceted white RADAR DOME on steel pedestal!
    rx, ry, rz = -6.5, 0.0, fz + wh + 1.5
    Z(rx, ry, rz, 2.2, 5.8, C_STEEL, 10, 5.2)
    Z(rx, ry, rz + 2.2, 3.6, 5.2, C_OFFWHITE, 12, 6.4)
    Z(rx, ry, rz + 5.8, 3.4, 6.4, C_OFFWHITE, 12, 4.2)
    Z(rx, ry, rz + 9.2, 1.8, 4.2, C_OFFWHITE, 12, 0.9)
    # Tall guyed ANTENNA MAST with glowing amber aviation beacon!
    mx, my = 10.5, 4.5
    Z(mx, my, rz, 24.0, 0.55, C_STEEL, 6, 0.25)
    for z in [7.0, 14.0, 20.0]:
        B(mx, my, rz + z, 5.2, 0.22, 0.22, C_RED_FLAG)
        B(mx, my, rz + z, 0.22, 5.2, 0.22, C_RED_FLAG)
    part("Glow")
    Z(mx, my, rz + 24.0, 1.4, 0.58, C_LANTERN, 8)
    obj("WeatherStation")
    # Outdoor INSTRUMENT RACK on roof + warm doorway lamp
    B(4.5, -5.5, rz + 2.2, 4.2, 1.2, 4.4, C_IRON)
    Z(4.5, -5.5, rz + 4.4, 3.2, 0.18, C_STEEL, 6)
    B(4.5, -5.5, rz + 7.4, 3.6, 0.22, 0.22, C_SIGNAL_AMBER)
    wall_bracket_lamp(4.0, -hd - 0.4, fz + 7.8, face_dir=-1, scale=0.84, lit=True)
    blank_sign(0.0, -hd - 0.6, fz + 10.8, w=12.5, h=2.6, face_dir=-1)
    # Interior telemetry desk, server racks, table & crates
    table(-5.0, 5.5, fz, w=9.2, d=3.8, h=3.1)
    shelf_rack(9.5, hd - 1.8, fz, w=6.8)
    crate_bin(-11.0, -5.0, fz, w=3.2, d=2.6, h=1.8, c=C_RED_FLAG)
    return finish()


def build_cliff_hut():
    """Small warm wooden refuge hut bolted to a faceted granite cliff ledge with wooden steps."""
    begin("CliffHut", s=961)
    r = random.Random(961)
    fz = 4.2
    boulder(0.0, 1.0, 0.0, 10.8, 9.2, 4.4, C_GRANITE, r, snow_cap=True)
    boulder(-5.2, 2.5, 0.0, 5.5, 5.2, 3.8, C_GRANITE_DARK, r, snow_cap=True)
    boulder(5.6, 1.8, 0.0, 5.6, 5.4, 4.0, C_GRANITE, r, snow_cap=True)
    # Heavy bolted steel legs supporting front porch overhang
    hw, hd, wh = 6.8, 6.2, 8.8
    for sx in S:
        beam((sx * 5.8, -8.2, 0.0), (sx * 5.8, -8.2, fz), 0.52, C_STEEL)
    B(0.0, -1.2, fz - 0.25, hw * 2 + 1.2, hd * 2 + 4.2, 0.52, C_TIMBER_DARK)
    # 5 wooden access steps with timber stringer beams connecting ground to porch
    for i in range(5):
        B(0.0, -13.2 + (i + 0.5) * 0.95, (i + 1) * (fz / 5.0) - 0.3, 5.6, 1.0, 0.65, C_TIMBER_LIGHT)
    for sx in S:
        beam((sx * 2.5, -13.2, 0.1), (sx * 2.5, -8.4, fz - 0.25), 0.34, C_TIMBER_DARK)
    plank_wall_y(0.0, -hd, fz, hw * 2, wh, c=C_TIMBER_MED, door_w=5.2, door_h=8.0, face_dir=-1, warm=True)
    plank_wall_y(0.0, hd, fz, hw * 2, wh, c=C_TIMBER_MED, windows=[(0.0, fz + 4.6, 4.2, 3.4, True)], face_dir=1, warm=True)
    plank_wall_x(-hw, 0.0, fz, hd * 2, wh, c=C_TIMBER_MED, windows=[(0.0, fz + 4.6, 4.0, 3.4, True)], face_dir=-1, warm=True)
    plank_wall_x(hw, 0.0, fz, hd * 2, wh, c=C_TIMBER_MED, windows=[(0.0, fz + 4.6, 4.0, 3.4, True)], face_dir=1, warm=True)
    for sy in S:
        gable_fill(hw + 0.2, sy * hd, fz + wh - 0.1, 4.8, C_TIMBER_MED, thickness=0.72)
    snow_roof(hw + 0.2, hd + 0.2, 0.0, fz + wh + 0.1, 5.0, accent=C_RED_FLAG, plank_c=C_SLATE_ROOF, icicle_n=8)
    wall_bracket_lamp(3.8, -hd - 0.4, fz + 6.8, face_dir=-1, scale=0.78, lit=True)
    bench(-3.5, 3.8, fz, w=4.8)
    crate_bin(3.6, 3.5, fz, w=2.6, d=2.2, h=1.6, c=C_TIMBER_LIGHT)
    return finish()


def build_signal_house():
    """Narrow two-storey railway signal house with semaphore signal arms & orange lamps."""
    begin("SignalHouse", s=962)
    hw, hd, wh, fz = 7.8, 7.2, 18.8, 1.0
    B(0.0, 0.0, fz / 2, hw * 2 + 1.4, hd * 2 + 1.4, fz, C_ASHLAR)
    plank_wall_y(0.0, -hd, fz, hw * 2, wh, c=C_ASHLAR, door_w=5.2, door_h=8.2,
                 windows=[(0.0, fz + 13.6, 8.8, 4.6, True)], face_dir=-1, warm=True)
    plank_wall_y(0.0, hd, fz, hw * 2, wh, c=C_ASHLAR,
                 windows=[(0.0, fz + 13.6, 8.8, 4.6, True)], face_dir=1, warm=True)
    plank_wall_x(-hw, 0.0, fz, hd * 2, wh, c=C_TIMBER_DARK,
                 windows=[(0.0, fz + 13.6, 7.8, 4.6, True)], face_dir=-1, warm=True)
    plank_wall_x(hw, 0.0, fz, hd * 2, wh, c=C_TIMBER_DARK,
                 windows=[(0.0, fz + 13.6, 7.8, 4.6, True)], face_dir=1, warm=True)
    for sx in S:
        for sy in S:
            corner_trim(sx * (hw + 0.05), sy * (hd + 0.05), fz, wh, c1=C_ASHLAR, c2=C_STEEL)
    for sy in S:
        gable_fill(hw + 0.2, sy * hd, fz + wh - 0.1, 5.2, C_TIMBER_DARK, thickness=0.72)
    snow_roof(hw + 0.3, hd + 0.3, 0.0, fz + wh + 0.1, 5.4, accent=C_SIGNAL_AMBER, plank_c=C_SLATE_ROOF, icicle_n=8)
    # Iconic semaphore SIGNAL MAST with twin red/amber arms & glowing signal lenses!
    mx, my = hw + 2.4, -hd + 1.5
    B(hw + 1.2, my, fz + 0.8, 3.0, 2.2, 1.6, C_STEEL)
    Z(mx, my, fz, 26.0, 0.42, C_STEEL, 8)
    rot_box(mx + 3.4, my - 0.3, fz + 23.5, 6.8, 0.28, 1.35, C_RED_FLAG, ry=-0.18)
    rot_box(mx - 3.0, my - 0.3, fz + 19.5, 6.0, 0.28, 1.3, C_SIGNAL_AMBER, ry=0.22)
    part("Glow")
    Z(mx, my - 0.55, fz + 23.5, 0.5, 0.65, C_LANTERN, 8)
    Z(mx, my - 0.55, fz + 19.5, 0.5, 0.65, C_LANTERN, 8)
    obj("SignalHouse")
    table(0.0, 2.5, fz, w=6.8, d=3.6, h=3.0)
    return finish()


def build_ice_cave():
    """Dramatic blue-ice loot cave, 14 wide x 13 high clear opening, single cavernous main room."""
    begin("IceCave", s=963)
    r = random.Random(963)
    # Chunky outer blue-ice & granite mountain mound cradling a 14x13 opening into a 26x24 cavern!
    B(0.0, 6.0, 0.2, 32.0, 30.0, 0.4, C_GLACIER_DARK)
    # Outer arched walls forming hollow room (x in [-13..13], y in [-8..18])
    for sx in S:
        boulder(sx * 14.2, -3.5, 0.0, 7.2, 6.5, 16.5, C_ICE_BLUE, r, snow_cap=True)
        boulder(sx * 15.8, 5.5, 0.0, 7.8, 8.2, 18.5, C_GLACIER_DARK, r, snow_cap=True)
        boulder(sx * 14.2, 14.5, 0.0, 7.5, 6.8, 16.5, C_ICE_BLUE, r, snow_cap=True)
    # Rear cavern wall
    boulder(0.0, 19.2, 0.0, 16.0, 6.5, 18.5, C_GLACIER_DARK, r, snow_cap=True)
    # Vaulted ceiling slab above z=13.5
    boulder(0.0, 5.5, 13.8, 18.0, 15.5, 10.5, C_ICE_BLUE, r, snow_cap=True)
    # Translucent glacial ice stalactites & loot crate inside cavern!
    for ix, iy, ln in [(-4.2, -4.5, 3.2), (3.8, -4.5, 2.8), (-6.5, 4.0, 3.8), (6.5, 6.0, 3.4), (0.0, 11.0, 4.0)]:
        Z(ix, iy, 15.2, -ln, 0.65, C_ICE, 5, 0.04)
    crate_bin(0.0, 10.5, 0.4, w=3.8, d=3.0, h=2.0, c=C_BRASS)
    return finish()


def build_raider_lookout():
    """Small fortified stone & steel raider post with raised watch platform & glowing brazier."""
    begin("RaiderLookout", s=964)
    hw, hd, wh, fz = 8.2, 7.8, 9.8, 0.8
    B(0.0, 0.0, fz / 2, hw * 2 + 1.4, hd * 2 + 1.4, fz, C_GRANITE)
    plank_wall_y(0.0, -hd, fz, hw * 2, wh, c=C_ASHLAR, door_w=5.2, door_h=8.0, face_dir=-1, warm=True)
    plank_wall_y(0.0, hd, fz, hw * 2, wh, c=C_ASHLAR, windows=[(0.0, fz + 4.8, 4.4, 3.4, True)], face_dir=1, warm=True)
    for sx in S:
        plank_wall_x(sx * hw, 0.0, fz, hd * 2, wh, c=C_STEEL, windows=[(0.0, fz + 4.8, 4.2, 3.4, True)], face_dir=sx, warm=True)
    # Reinforced flat steel watch platform roof with parapet crenellations & brazier!
    top_z = fz + wh
    B(0.0, 0.0, top_z + 0.4, hw * 2 + 2.2, hd * 2 + 2.2, 0.8, C_STEEL)
    rail((-hw - 0.5, -hd - 0.5), (hw + 0.5, -hd - 0.5), top_z + 0.8, c_post=C_IRON, c_bar=C_RED_FLAG)
    rail((-hw - 0.5, hd + 0.5), (hw + 0.5, hd + 0.5), top_z + 0.8, c_post=C_IRON, c_bar=C_RED_FLAG)
    rail((-hw - 0.5, -hd - 0.5), (-hw - 0.5, hd + 0.5), top_z + 0.8, c_post=C_IRON, c_bar=C_RED_FLAG)
    rail((hw + 0.5, -hd - 0.5), (hw + 0.5, hd + 0.5), top_z + 0.8, c_post=C_IRON, c_bar=C_RED_FLAG)
    # Side ladder mounted to watch platform with steel brackets
    for dx in [-0.7, 0.7]:
        beam((hw + 1.4, dx, 0.0), (hw + 1.4, dx, top_z + 1.4), 0.16, C_IRON)
        beam((hw + 0.4, dx, top_z), (hw + 1.4, dx, top_z), 0.18, C_IRON)
    for i in range(8):
        beam((hw + 1.4, -0.7, 1.0 + i * 1.3), (hw + 1.4, 0.7, 1.0 + i * 1.3), 0.1, C_TIMBER_LIGHT)
    Z(0.0, 0.0, top_z + 0.8, 1.8, 1.6, C_IRON, 8, 2.3)
    part("Glow")
    for i in range(5):
        a = i * 2 * pi / 5
        Z(0.75 * cos(a), 0.75 * sin(a), top_z + 2.5, 2.6 + 0.6 * (i % 2), 0.68, C_FLAME_O if i % 2 else C_FLAME_G, 6, 0)
    obj("RaiderLookout")
    crate_bin(-3.5, 3.2, fz, w=2.8, d=2.4, h=1.8, c=C_TIMBER_LIGHT)
    return finish()


def build_cable_car_station():
    """Abandoned mountain lift station (rare big-loot site!) with cable bay & bullwheel."""
    begin("CableCarStation", s=965)
    hw, hd, wh, fz = 16.0, 12.5, 14.5, 1.4
    B(0.0, 0.0, fz / 2, hw * 2 + 2.0, hd * 2 + 2.0, fz, C_ASHLAR)
    plank_wall_y(0.0, -hd, fz, hw * 2, wh, c=C_STEEL, door_w=12.4, door_h=11.6,
                 windows=[(-11.0, fz + 6.4, 4.4, 4.0, False), (11.0, fz + 6.4, 4.4, 4.0, False)],
                 face_dir=-1, warm=False)
    plank_wall_y(0.0, hd, fz, hw * 2, wh, c=C_ASHLAR, windows=[(-8.0, fz + 6.4, 4.8, 4.0, False), (8.0, fz + 6.4, 4.8, 4.0, False)], face_dir=1, warm=False)
    for sx in S:
        plank_wall_x(sx * hw, 0.0, fz, hd * 2, wh, c=C_STEEL, windows=[(0.0, fz + 6.4, 5.2, 4.2, False)], face_dir=sx, warm=False)
        for sy in S:
            corner_trim(sx * (hw + 0.06), sy * (hd + 0.06), fz, wh, c1=C_ASHLAR, c2=C_RED_FLAG)
    for sy in S:
        gable_fill(hw + 0.2, sy * hd, fz + wh - 0.1, 6.2, C_STEEL, thickness=0.78)
    snow_roof(hw + 0.3, hd + 0.3, 0.0, fz + wh + 0.1, 6.4, accent=C_RED_FLAG, plank_c=C_SLATE_ROOF, icicle_n=10)
    # Overhead steel cable gantry & big spoked BULLWHEEL protruding front (-Y)!
    B(0.0, -hd - 3.6, fz + 12.2, 2.2, 8.6, 1.8, C_STEEL)
    Z(0.0, -hd - 6.0, fz + 10.6, 1.6, 4.4, C_RED_FLAG, 12)
    Z(0.0, -hd - 6.0, fz + 10.2, 0.6, 4.8, C_IRON, 12)
    wall_bracket_lamp(7.8, -hd - 0.4, fz + 9.2, face_dir=-1, scale=0.86, lit=True)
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
    # Overhead curved hanger arm & double pulley trolley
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
