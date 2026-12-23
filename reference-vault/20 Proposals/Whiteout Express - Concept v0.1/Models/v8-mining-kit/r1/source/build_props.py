"""Build all 12 Zone 3 props: MineCart, MineCart_Tipped, OrePile_A/B, RailTrack_Mine (20), BarrelStack,
BrokenFence, StreetLamp, WaterTower, RockSlide, Boardwalk (20), CoalSack."""
from math import cos, pi, radians, sin
import kitlib
from kitlib import (
    B, S, Z, barrel, beam, begin, finish, lantern, obj, part, post, rail_strip,
    rot_box, rot_matrix, snow_drift_blob, tube,
    C_BRASS, C_COAL, C_CORRUGATED, C_FADED_CREAM, C_FADED_TEAL, C_FADED_YELLOW,
    C_IRON, C_LANTERN, C_ORE_BLUE, C_RUST, C_SNOW, C_SOOT_BRICK, C_STONE,
    C_TIMBER_DARK, C_TIMBER_GREY, C_TIMBER_LIGHT,
)


def _mine_cart_geo(tipped=False):
    # Chassis & 4 spoked iron wheels
    B(0.0, 0.0, 1.35, 5.2, 7.6, 0.48, C_IRON)
    for wy in [-2.2, 2.2]:
        tube((-2.8, wy, 1.0), (2.8, wy, 1.0), 0.22, C_IRON, 8)
        for sx in S:
            Z_x = sx * 2.4
            for k in range(8):
                a0, a1 = k * pi / 4, (k + 1) * pi / 4
                tube((Z_x, wy + 0.95 * cos(a0), 1.0 + 0.95 * sin(a0)),
                     (Z_x, wy + 0.95 * cos(a1), 1.0 + 0.95 * sin(a1)),
                     0.18, C_IRON, 5)
            for k in range(4):
                a = k * pi / 2
                tube((Z_x, wy, 1.0), (Z_x, wy + 0.85 * cos(a), 1.0 + 0.85 * sin(a)), 0.1, C_RUST, 4)
    # Tapered iron hopper tub
    B(0.0, 0.0, 2.95, 5.0, 7.4, 2.75, C_RUST)
    B(0.0, 0.0, 4.42, 5.3, 7.7, 0.34, C_IRON)
    for wy in [-1.8, 0.0, 1.8]:
        B(0.0, wy, 2.95, 5.25, 0.28, 2.65, C_IRON)
    if not tipped:
        Z(0.0, 0.0, 4.35, 1.25, 2.35, C_COAL, 7, 1.15)
        Z(0.8, 0.6, 4.45, 0.95, 1.1, C_ORE_BLUE, 6, 0.45)


def build_mine_cart():
    begin("MineCart", s=830)
    _mine_cart_geo(tipped=False)
    return finish()


def build_mine_cart_tipped():
    begin("MineCart_Tipped", s=831)
    _mine_cart_geo(tipped=True)
    # Tilt cart onto its side with spilled coal mound
    R = rot_matrix(rx=0.0, ry=radians(72.0), rz=radians(14.0))
    for nk, bs in kitlib.D.items():
        p0 = kitlib.P[nk]
        for v, w, u, f in bs.values():
            for i in range(len(v)):
                nw = R @ (v[i] + p0) + [0.0, 0.0, 2.55]
                v[i] = nw - p0
                w[i] = R @ w[i]
    # Spilled ore/coal mound touching tipped cart
    Z(3.4, 0.0, 0.0, 1.9, 3.2, C_COAL, 7, 1.25)
    Z(4.2, 0.8, 0.0, 1.2, 1.6, C_ORE_BLUE, 6, 0.55)
    Z(2.8, -1.2, 0.0, 0.55, 2.1, C_SNOW, 7, 1.1)
    return finish()


def build_ore_pile_a():
    begin("OrePile_A", s=832)
    Z(0.0, 0.0, 0.0, 4.4, 5.8, C_COAL, 7, 1.8)
    Z(-2.8, 1.6, 0.0, 2.8, 3.6, C_ORE_BLUE, 6, 1.2)
    Z(2.6, -1.4, 0.0, 2.6, 3.4, C_STONE, 6, 1.1)
    Z(0.4, 0.8, 3.6, 1.0, 2.2, C_SNOW, 7, 0.65)
    return finish()


def build_ore_pile_b():
    begin("OrePile_B", s=833)
    Z(0.0, 0.0, 0.0, 5.8, 6.8, C_ORE_BLUE, 8, 2.4)
    Z(3.4, 1.2, 0.0, 3.2, 3.8, C_COAL, 6, 1.3)
    Z(-3.2, -1.8, 0.0, 3.4, 4.0, C_STONE, 7, 1.4)
    Z(-0.5, -0.5, 4.8, 1.1, 2.5, C_SNOW, 7, 0.72)
    return finish()


def build_rail_track_mine():
    """Exact 20-stud modular mine rail track along X (x = -10 to +10)."""
    begin("RailTrack_Mine", s=834)
    rail_strip(-10.0, 0.0, 10.0, 0.0, z=0.0, gauge=4.8, n_ties=9)
    return finish()


def build_barrel_stack():
    begin("BarrelStack", s=835)
    for x in [-1.25, 1.25]:
        barrel(x, 0.0, 0.0, h=3.2, r=1.15, c=C_TIMBER_GREY)
    barrel(0.0, 0.0, 3.2, h=3.2, r=1.15, c=C_RUST)
    Z(0.0, 0.0, 6.4, 0.28, 1.0, C_SNOW, 8, 0.65)
    return finish()


def build_broken_fence():
    begin("BrokenFence", s=836)
    for px, h, tilt in [(-6.0, 5.2, 0.04), (0.0, 4.8, -0.18), (6.0, 5.0, 0.06)]:
        rot_box(px, 0.0, h / 2, 0.65, 0.65, h, C_TIMBER_DARK, ry=tilt)
    rot_box(-3.0, 0.0, 3.6, 6.4, 0.32, 0.55, C_TIMBER_GREY, ry=0.05)
    rot_box(-3.0, 0.0, 1.9, 6.4, 0.32, 0.55, C_TIMBER_GREY, ry=-0.03)
    # Broken sagging right rail
    beam((0.0, 0.0, 3.5), (6.0, 0.0, 1.6), 0.24, C_TIMBER_GREY)
    snow_drift_blob(-0.4, 0.0, 0.0, rx=2.2, ry=1.4, h=0.65)
    return finish()


def build_street_lamp():
    begin("StreetLamp", s=837)
    Z(0.0, 0.0, 0.0, 1.8, 1.05, C_STONE, 6, 0.78)
    post(0.0, 0.0, 1.8, 12.2, c=C_TIMBER_DARK, w=0.62)
    B(0.0, -1.2, 13.6, 0.34, 2.8, 0.34, C_IRON)
    lantern(0.0, -2.2, 11.7, scale=0.84, lit=True)
    return finish()


def build_water_tower():
    """Tall wooden railroad water tower with conical snow-capped roof & spout (~36 studs tall)."""
    begin("WaterTower", s=838)
    tz = 15.0
    for sx in S:
        for sy in S:
            Z(sx * 5.6, sy * 5.6, 0.0, 2.0, 1.45, C_STONE, 6, 1.15)
            beam((sx * 5.6, sy * 5.6, 1.6), (sx * 4.4, sy * 4.4, tz), 0.58, C_TIMBER_DARK)
    for z in [5.5, 10.5, tz]:
        t = z / tz
        w = 5.6 + (4.4 - 5.6) * t
        for s in S:
            beam((-w, s * w, z), (w, s * w, z), 0.3, C_TIMBER_GREY)
            beam((s * w, -w, z), (s * w, w, z), 0.3, C_TIMBER_GREY)
    Z(0.0, 0.0, tz, 1.2, 6.2, C_TIMBER_DARK, 12)
    Z(0.0, 0.0, tz + 1.2, 13.0, 5.8, C_TIMBER_GREY, 12)
    for rz in [3.0, 6.5, 10.0, 12.6]:
        Z(0.0, 0.0, tz + rz, 0.38, 6.02, C_IRON, 12)
    Z(0.0, 0.0, tz + 14.2, 6.8, 6.8, C_CORRUGATED, 12, 0.4)
    Z(0.0, 0.0, tz + 15.0, 6.5, 7.0, C_SNOW, 12, 0.48)
    # Hinged railroad fill spout
    tube((0.0, -5.6, tz + 4.5), (0.0, -10.8, tz + 2.0), 0.58, C_RUST, 8, 0.42)
    return finish()


def build_rock_slide():
    begin("RockSlide", s=839)
    specs = [
        (0.0, 0.0, 0.0, 5.8, 6.2, C_STONE),
        (-5.2, 1.2, 0.0, 4.4, 4.6, C_ORE_BLUE),
        (5.4, -1.0, 0.0, 4.8, 5.0, C_STONE),
        (-2.2, -3.4, 0.0, 3.6, 3.4, C_STONE),
        (2.8, 3.0, 0.0, 3.8, 3.8, C_ORE_BLUE),
        (0.0, 0.0, 5.6, 3.6, 0.9, C_SNOW),
    ]
    for x, y, z, r, h, c in specs:
        Z(x, y, z, h, r, c, 7, r * 0.55)
    return finish()


def build_boardwalk():
    """Exact 20-stud modular weathered town boardwalk section along X (x = -10 to +10)."""
    begin("Boardwalk", s=840)
    L, W = 20.0, 8.0
    for sy in S:
        B(0.0, sy * 3.4, 0.25, L, 0.65, 0.5, C_TIMBER_DARK)
    n = 14
    pw = L / n
    for i in range(n):
        B(-L / 2 + (i + 0.5) * pw, 0.0, 0.58, pw - 0.08, W, 0.3, C_TIMBER_LIGHT if i % 2 == 0 else C_TIMBER_GREY)
    snow_drift_blob(-5.5, 3.0, 0.68, rx=2.2, ry=1.4, h=0.38)
    snow_drift_blob(6.0, -3.0, 0.68, rx=2.0, ry=1.3, h=0.35)
    return finish()


def build_coal_sack():
    begin("CoalSack", s=841)
    for z, h, r, R, c in [(0.0, 0.7, 1.05, 1.42, C_COAL), (0.7, 1.5, 1.42, 1.15, C_TIMBER_GREY), (2.2, 0.7, 1.15, 0.4, C_TIMBER_GREY), (2.86, 0.3, 0.52, 0.52, C_IRON), (3.16, 0.6, 0.36, 0.85, C_TIMBER_LIGHT)]:
        Z(0.0, 0.0, z, h, r, c, 9, R)
    return finish()


if __name__ == "__main__":
    build_mine_cart()
    build_mine_cart_tipped()
    build_ore_pile_a()
    build_ore_pile_b()
    build_rail_track_mine()
    build_barrel_stack()
    build_broken_fence()
    build_street_lamp()
    build_water_tower()
    build_rock_slide()
    build_boardwalk()
    build_coal_sack()
