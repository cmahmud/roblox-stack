"""Build all 13 Mountain Pass props: CliffRock_A/B/C (40-80 studs), IcePillar, IcicleRow, SnowCornice,
WindFlag, SignalLamp, SnowFence, Cairn, BuriedPole, AvalancheDebris, RopeRailing (20 long)."""
import random
from math import cos, pi, radians, sin
from kitlib import (
    B, S, Z, beam, begin, boulder, finish, icicle_row, lantern, obj, part,
    post, rot_box, snow_drift_blob, tube,
    C_ASHLAR, C_BRASS, C_GLACIER_DARK, C_GRANITE, C_GRANITE_DARK, C_ICE,
    C_ICE_BLUE, C_IRON, C_LANTERN, C_RED_FLAG, C_SIGNAL_AMBER, C_SNOW, C_STEEL,
    C_TIMBER_DARK, C_TIMBER_LIGHT,
)


def build_cliff_rock(nm, span, height, seed_val):
    begin(nm, s=seed_val)
    r = random.Random(seed_val)
    boulder(0.0, 0.0, 0.0, span * 0.42, span * 0.36, height, C_GRANITE, r, snow_cap=True, n=8)
    boulder(-span * 0.28, span * 0.12, 0.0, span * 0.28, span * 0.26, height * 0.72, C_GRANITE_DARK, r, snow_cap=True, n=7)
    boulder(span * 0.26, -span * 0.10, 0.0, span * 0.26, span * 0.24, height * 0.64, C_GRANITE, r, snow_cap=True, n=7)
    boulder(span * 0.08, span * 0.18, height * 0.45, span * 0.22, span * 0.20, height * 0.52, C_GRANITE_DARK, r, snow_cap=True, n=7)
    return finish()


def build_ice_pillar():
    begin("IcePillar", s=970)
    Z(0.0, 0.0, 0.0, 18.0, 3.2, C_GLACIER_DARK, 6, 1.4)
    Z(1.8, -0.8, 0.0, 12.5, 2.2, C_ICE_BLUE, 5, 0.6)
    Z(-1.6, 1.0, 0.0, 10.5, 2.0, C_ICE, 5, 0.5)
    return finish()


def build_icicle_row():
    begin("IcicleRow", s=971)
    B(0.0, 0.0, 0.3, 18.0, 1.6, 0.6, C_SNOW, 0.16)
    icicle_row(-8.4, 0.0, 8.4, 0.0, 0.1, count=12, min_len=2.2, max_len=5.8, r_base=0.35)
    return finish()


def build_snow_cornice():
    begin("SnowCornice", s=972)
    B(0.0, 0.0, 1.2, 22.0, 6.5, 2.4, C_GRANITE)
    B(0.0, -1.8, 3.2, 22.6, 8.2, 2.2, C_SNOW, 0.55)
    icicle_row(-10.0, -5.6, 10.0, -5.6, 2.6, count=10, min_len=1.2, max_len=3.2, r_base=0.22)
    return finish()


def build_wind_flag():
    begin("WindFlag", s=973)
    Z(0.0, 0.0, 0.0, 1.6, 1.2, C_GRANITE, 6, 0.9)
    Z(0.0, 0.0, 1.4, 15.0, 0.28, C_STEEL, 6)
    B(3.2, 0.0, 14.2, 6.2, 0.18, 2.6, C_RED_FLAG)
    B(3.2, 0.0, 14.2, 6.2, 0.22, 0.6, C_SIGNAL_AMBER)
    return finish()


def build_signal_lamp():
    begin("SignalLamp", s=974)
    Z(0.0, 0.0, 0.0, 1.8, 1.2, C_ASHLAR, 6, 0.9)
    post(0.0, 0.0, 1.8, 14.0, c=C_STEEL, w=0.68)
    B(0.0, -0.9, 14.5, 1.8, 1.6, 3.2, C_IRON)
    part("Glow")
    Z(0.0, -1.75, 14.5, 0.5, 0.65, C_LANTERN, 8)
    obj("SignalLamp")
    return finish()


def build_snow_fence():
    begin("SnowFence", s=975)
    for sx in [-8.0, 0.0, 8.0]:
        rot_box(sx, 0.0, 3.4, 0.6, 0.6, 6.8, C_TIMBER_DARK, rx=0.14)
        beam((sx, 0.0, 5.2), (sx, 3.2, 0.0), 0.22, C_TIMBER_DARK)
    for z in [1.6, 3.2, 4.8, 6.1]:
        B(0.0, -0.25, z, 18.0, 0.28, 0.68, C_TIMBER_LIGHT)
    snow_drift_blob(-2.0, 1.2, 0.0, rx=5.2, ry=2.6, h=1.2)
    return finish()


def build_cairn():
    begin("Cairn", s=976)
    r = random.Random(976)
    z = 0.0
    for rad, h in [(2.4, 1.5), (1.8, 1.3), (1.3, 1.2), (0.85, 1.0), (0.45, 0.8)]:
        boulder(0.0, 0.0, z, rad, rad * 0.92, h, C_GRANITE if int(z) % 2 == 0 else C_GRANITE_DARK, r, snow_cap=(rad < 1.0))
        z += h * 0.82
    return finish()


def build_buried_pole():
    begin("BuriedPole", s=977)
    snow_drift_blob(0.0, 0.0, 0.0, rx=3.6, ry=3.0, h=1.6)
    rot_box(0.0, 0.0, 5.5, 0.72, 0.72, 11.2, C_TIMBER_DARK, rx=0.18, ry=-0.12)
    rot_box(0.0, -0.6, 9.2, 4.8, 0.45, 0.55, C_TIMBER_LIGHT, rx=0.18, ry=-0.12)
    return finish()


def build_avalanche_debris():
    begin("AvalancheDebris", s=978)
    r = random.Random(978)
    boulder(0.0, 0.0, 0.0, 5.8, 4.6, 4.8, C_SNOW, r, snow_cap=True)
    boulder(-4.8, 1.8, 0.0, 3.6, 3.4, 3.4, C_GRANITE, r, snow_cap=True)
    boulder(4.6, -1.6, 0.0, 3.8, 3.2, 3.2, C_GRANITE_DARK, r, snow_cap=True)
    beam((-6.0, -2.5, 0.2), (3.5, 1.8, 4.2), 0.42, C_TIMBER_DARK, 6)
    return finish()


def build_rope_railing():
    """Exact 20-stud modular rope railing along X (x=-10..+10)."""
    begin("RopeRailing", s=979)
    for x in [-10.0, 0.0, 10.0]:
        Z(x, 0.0, 0.0, 4.6, 0.34, C_TIMBER_DARK, 6)
        Z(x, 0.0, 4.6, 0.25, 0.42, C_SNOW, 6)
    for x0, x1 in [(-10.0, 0.0), (0.0, 10.0)]:
        beam((x0, 0.0, 3.8), ((x0 + x1) / 2, 0.0, 3.1), 0.14, C_SIGNAL_AMBER, 5)
        beam(((x0 + x1) / 2, 0.0, 3.1), (x1, 0.0, 3.8), 0.14, C_SIGNAL_AMBER, 5)
        beam((x0, 0.0, 2.0), (x1, 0.0, 2.0), 0.12, C_TIMBER_LIGHT, 5)
    return finish()


if __name__ == "__main__":
    build_cliff_rock("CliffRock_A", 46.0, 34.0, 980)
    build_cliff_rock("CliffRock_B", 62.0, 48.0, 981)
    build_cliff_rock("CliffRock_C", 78.0, 62.0, 982)
    build_ice_pillar()
    build_icicle_row()
    build_snow_cornice()
    build_wind_flag()
    build_signal_lamp()
    build_snow_fence()
    build_cairn()
    build_buried_pole()
    build_avalanche_debris()
    build_rope_railing()
