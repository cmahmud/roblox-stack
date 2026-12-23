"""Round 2 rebuild: chunky faceted rock MineEntrance, 4 modular tunnels (NO black posts/seams!),
RockSlide, OrePile_A, OrePile_B."""
import random
from math import cos, pi, radians, sin
from kitlib import (
    B, S, Z, barrel, beam, begin, crate_bin, face, finish, icicle_row, lantern,
    obj, part, post, rail_strip, rot_box, snow_drift_blob, tube, wall_bracket_lamp,
    C_BRASS, C_COAL, C_CORRUGATED, C_FADED_CREAM, C_FADED_TEAL, C_FADED_YELLOW,
    C_IRON, C_LANTERN, C_ORE_BLUE, C_RUST, C_SNOW, C_SOOT_BRICK, C_STONE,
    C_TIMBER_DARK, C_TIMBER_GREY, C_TIMBER_LIGHT,
)

TW = 14.0  # clear width
TH = 13.0  # clear height
WALL_T = 2.6


def _boulder(x, y, z, rx, ry, rz, c=C_STONE, rng_loc=None, snow_cap=False):
    """Chunky faceted low-poly boulder using multi-ring displaced prism."""
    r = rng_loc or random.Random(1)
    n = 7
    bot, mid, top = [], [], []
    for i in range(n):
        a = i * 2 * pi / n + r.uniform(-0.18, 0.18)
        s0 = r.uniform(0.82, 1.18)
        s1 = r.uniform(0.88, 1.24)
        s2 = r.uniform(0.45, 0.78)
        bot.append((x + rx * s0 * cos(a), y + ry * s0 * sin(a), z))
        mid.append((x + rx * s1 * cos(a), y + ry * s1 * sin(a), z + rz * r.uniform(0.42, 0.65)))
        top.append((x + rx * s2 * cos(a), y + ry * s2 * sin(a), z + rz * r.uniform(0.86, 1.08)))
    cx_b = sum(p[0] for p in bot) / n
    cy_b = sum(p[1] for p in bot) / n
    cz_b = sum(p[2] for p in bot) / n
    cx_t = sum(p[0] for p in top) / n
    cy_t = sum(p[1] for p in top) / n
    cz_t = sum(p[2] for p in top) / n
    for i in range(n):
        j = (i + 1) % n
        face([bot[i], bot[j], mid[j], mid[i]], c)
        face([mid[i], mid[j], top[j], top[i]], c if not snow_cap else (C_SNOW if r.random() < 0.35 else c))
        face([bot[j], bot[i], (cx_b, cy_b, cz_b)], c, [0, 0, -1])
        face([top[i], top[j], (cx_t, cy_t, cz_t)], C_SNOW if snow_cap else c, [0, 0, 1])


def _rock_rib_y(y, rng_loc, x_sign=1, ore_chance=0.28):
    """Faceted rock bulge OR cluster of angular blue ore crystals emerging from tunnel wall."""
    if rng_loc.random() < ore_chance:
        # Cluster of 4-5 small angular crystal spikes set directly into the rock wall!
        base_x = x_sign * (TW / 2 + 0.55)
        base_z = rng_loc.uniform(2.6, TH - 3.0)
        for _ in range(5):
            oy = rng_loc.uniform(-1.1, 1.1)
            oz = rng_loc.uniform(-0.85, 0.85)
            ln = rng_loc.uniform(0.65, 1.25)
            tip = (base_x - x_sign * ln, y + oy + rng_loc.uniform(-0.45, 0.45), base_z + oz + rng_loc.uniform(-0.35, 0.65))
            tube((base_x + x_sign * 0.25, y + oy, base_z + oz), tip, rng_loc.uniform(0.24, 0.38), C_ORE_BLUE, 5, 0.04)
    else:
        rx = rng_loc.uniform(0.55, 1.15)
        ry = rng_loc.uniform(2.2, 3.6)
        rz = rng_loc.uniform(2.4, 4.2)
        z = rng_loc.uniform(1.8, TH - 2.6)
        rot_box(x_sign * (TW / 2 + 0.92), y, z, rx * 1.4, ry, rz, C_STONE,
                rx=rng_loc.uniform(-0.18, 0.18), ry=rng_loc.uniform(-0.15, 0.15), rz=rng_loc.uniform(-0.12, 0.12))


def _timber_bent_y(y, sag=0.0):
    """Proud timber mine bent (inner face at x = ±6.90, proud of rock wall at ±7.45 -> ZERO z-fighting!)."""
    for sx in S:
        B(sx * (TW / 2 + 0.48), y, TH / 2, 1.15, 1.15, TH, C_TIMBER_DARK)
    rot_box(0.0, y, TH + 0.58, TW + 2.3, 1.25, 1.25, C_TIMBER_DARK, ry=sag)
    # Diagonal knee braces
    for sx in S:
        beam((sx * (TW / 2 - 0.05), y, TH - 2.3), (sx * (TW / 2 - 2.3), y, TH + 0.05), 0.34, C_TIMBER_GREY)
    # Lagging planks overhead
    for lx in [-5.0, -2.5, 0.0, 2.5, 5.0]:
        B(lx, y, TH + 1.28, 2.1, 1.6, 0.28, C_TIMBER_GREY)


def _timber_bent_x(x, sag=0.0):
    for sy in S:
        B(x, sy * (TW / 2 + 0.48), TH / 2, 1.15, 1.15, TH, C_TIMBER_DARK)
    rot_box(x, 0.0, TH + 0.58, 1.25, TW + 2.3, 1.25, C_TIMBER_DARK, rx=sag)
    for sy in S:
        beam((x, sy * (TW / 2 - 0.05), TH - 2.3), (x, sy * (TW / 2 - 2.3), TH + 0.05), 0.34, C_TIMBER_GREY)


def _tool_niche(x_side, y_pos, z_base=0.3):
    """Small wooden rack of mining tools (pickaxe handle + shovel + lantern) tucked against wall."""
    sx = -1 if x_side < 0 else 1
    wx = sx * (TW / 2 - 0.2)
    B(wx, y_pos, z_base + 2.1, 0.35, 3.6, 0.28, C_TIMBER_LIGHT)
    # Two slanted handles
    beam((wx - sx * 0.25, y_pos - 0.8, z_base), (wx - sx * 0.08, y_pos - 0.8, z_base + 4.4), 0.1, C_TIMBER_LIGHT)
    B(wx - sx * 0.08, y_pos - 0.8, z_base + 4.2, 0.22, 1.6, 0.28, C_IRON)
    beam((wx - sx * 0.25, y_pos + 0.8, z_base), (wx - sx * 0.08, y_pos + 0.8, z_base + 4.0), 0.1, C_TIMBER_LIGHT)
    B(wx - sx * 0.25, y_pos + 0.8, z_base + 0.55, 0.14, 0.85, 1.1, C_IRON)


def build_mine_entrance():
    """Chunky faceted granite CLIFF FACE with overhanging snow brow & timber/rust mine portal (14x13 clear)."""
    begin("MineEntrance", s=910)
    r = random.Random(910)
    # Sculpted rocky cliff flanks built from overlapping chunky faceted boulders (NO stacked flat boxes!)
    for sx in S:
        _boulder(sx * 12.2, 2.2, 0.0, 6.2, 6.8, 16.5, C_STONE, r, snow_cap=True)
        _boulder(sx * 17.5, 3.4, 0.0, 6.5, 6.2, 13.0, C_ORE_BLUE, r, snow_cap=True)
        _boulder(sx * 11.4, -1.8, 0.0, 4.2, 4.4, 8.8, C_STONE, r, snow_cap=True)
        _boulder(sx * 15.8, -1.4, 0.0, 4.8, 4.2, 6.2, C_STONE, r, snow_cap=True)
        _boulder(sx * 21.6, 2.8, 0.0, 5.2, 5.0, 8.4, C_STONE, r, snow_cap=True)
        # Upper sloped cliff shoulder masses framing portal
        _boulder(sx * 10.2, 3.0, 11.5, 5.8, 6.4, 10.5, C_STONE, r, snow_cap=True)
        _boulder(sx * 14.5, 5.2, 9.0, 5.5, 5.2, 9.2, C_STONE, r, snow_cap=True)

    # Thick cliff brow mass OVERHANGING the 14x13 portal opening + snow blanket spilling over the lip!
    _boulder(0.0, 2.5, 14.0, 10.6, 6.8, 10.2, C_STONE, r, snow_cap=True)
    _boulder(-4.8, 1.5, 14.2, 5.8, 5.6, 8.2, C_ORE_BLUE, r, snow_cap=True)
    _boulder(4.8, 1.8, 14.2, 5.6, 5.8, 8.5, C_STONE, r, snow_cap=True)
    # Chunky overhanging snow drifts crowning the cliff brow
    for sx, sy, sr, sh in [(-7.5, -1.8, 4.2, 1.8), (0.0, -2.5, 5.4, 2.1), (7.5, -1.8, 4.4, 1.9), (-12.5, -0.5, 3.8, 1.5), (12.5, -0.5, 3.8, 1.5)]:
        Z(sx, sy, 14.8 if abs(sx) < 9 else 11.2, sh * 0.65, sr, C_SNOW, 8, sr * 0.72)
        Z(sx, sy, (14.8 if abs(sx) < 9 else 11.2) + sh * 0.65, sh * 0.35, sr * 0.72, C_SNOW, 8, sr * 0.25)

    # Heavy rear tunnel throat box matching exact MineTunnel_Straight outer profile at y = +8.0
    B(0.0, 2.0, 0.15, TW + WALL_T * 2, 13.0, 0.3, C_COAL)
    for sx in S:
        B(sx * (TW / 2 + WALL_T / 2 + 0.45), 2.0, (TH + WALL_T) / 2, WALL_T, 12.6, TH + WALL_T, C_STONE)
    B(0.0, 2.0, TH + WALL_T / 2 + 0.9, TW + WALL_T * 2 + 0.9, 12.6, WALL_T + 1.0, C_STONE)

    # Heavy timber portal frame (proud of rock walls!)
    for y in [-3.8, 0.4, 4.4, 7.6]:
        _timber_bent_y(y, sag=0.0 if y < 0 else r.uniform(-0.025, 0.025))
    # Weathered rust-red timber portal fascia (matches mining-town-mood.png!)
    B(0.0, -4.4, TH + 1.55, TW + 4.4, 1.35, 2.3, C_RUST)
    B(0.0, -4.45, TH + 2.95, TW + 4.9, 1.65, 0.75, C_SNOW, 0.18)
    icicle_row(-TW / 2 - 1.6, -5.05, TW / 2 + 1.6, -5.05, TH + 0.45, count=9, min_len=0.75, max_len=2.1, r_base=0.14)

    # Rubble boulders at foot flanking rails (clear of 14-wide doorway!)
    _boulder(-9.8, -5.2, 0.0, 2.2, 1.8, 2.0, C_STONE, r, snow_cap=True)
    _boulder(9.6, -5.0, 0.0, 2.4, 2.0, 2.2, C_ORE_BLUE, r, snow_cap=True)
    rail_strip(0.0, -11.5, 0.0, 8.2, z=0.22, gauge=4.8)
    # Twin warm lanterns flanking portal
    for sx in S:
        wall_bracket_lamp(sx * (TW / 2 + 1.3), -3.8, 10.2, face_dir=-1, scale=0.88, lit=True)
    return finish()


def build_mine_tunnel_straight():
    """Modular 40-stud straight rock tunnel (y=-20..+20), exact 14x13 clear, proud timbers, faceted rock, tool niche."""
    begin("MineTunnel_Straight", s=911)
    r = random.Random(911)
    L = 40.0
    # Outer shell pushed slightly out to ±7.45 so timber posts at ±6.90 NEVER z-fight!
    B(0.0, 0.0, 0.15, TW + WALL_T * 2 + 0.9, L, 0.3, C_COAL)
    for sx in S:
        B(sx * (TW / 2 + WALL_T / 2 + 0.45), 0.0, (TH + WALL_T) / 2, WALL_T, L, TH + WALL_T, C_STONE)
    B(0.0, 0.0, TH + WALL_T / 2 + 0.9, TW + WALL_T * 2 + 0.9, L, WALL_T + 1.0, C_STONE)
    # Faceted interior rock ribs & ore veins
    for y in [-14.0, -6.0, 2.0, 10.0, 15.5]:
        for sx in S:
            _rock_rib_y(y, r, x_sign=sx, ore_chance=0.28)
    # Floor rubble tufts tucked tight along walls
    for y, sx in [(-12.5, 1), (-3.5, -1), (6.5, 1), (13.5, -1)]:
        _boulder(sx * (TW / 2 - 0.6), y, 0.28, 1.1, 1.4, 0.85, C_STONE if r.random() < 0.7 else C_ORE_BLUE, r)
    # Timber bents (one subtly sagging!)
    for idx, y in enumerate([-18.5, -9.5, 0.0, 9.5, 18.5]):
        _timber_bent_y(y, sag=0.045 if idx == 2 else 0.0)
    # Side tool niche & warm hanging/wall lamps
    _tool_niche(1, -4.5, 0.3)
    rail_strip(0.0, -20.0, 0.0, 20.0, z=0.22, gauge=4.8)
    for y in [-10.0, 10.0]:
        wall_bracket_lamp(-TW / 2 - 0.05, y, 9.6, face_dir=1, scale=0.76, lit=True)
    return finish()


def build_mine_tunnel_corner():
    """90-degree rock tunnel corner joining -Y (0,-16,0) to +X (16,0,0), exact 14x13 clear, zero seam strips."""
    begin("MineTunnel_Corner", s=912)
    r = random.Random(912)
    half = 16.0
    B(3.3, -3.3, 0.15, 25.4, 25.4, 0.3, C_COAL)
    B(3.3, -3.3, TH + WALL_T / 2 + 0.9, 25.4, 25.4, WALL_T + 1.0, C_STONE)
    B(-TW / 2 - WALL_T / 2 - 0.45, -3.3, (TH + WALL_T) / 2, WALL_T, 25.4, TH + WALL_T, C_STONE)
    B(3.3, TW / 2 + WALL_T / 2 + 0.45, (TH + WALL_T) / 2, 25.4, WALL_T, TH + WALL_T, C_STONE)
    B(11.6, -11.6, (TH + WALL_T) / 2, 8.8, 8.8, TH + WALL_T, C_STONE)
    # Chunky inner corner rock ribs & rubble
    _boulder(-6.6, 5.8, 0.28, 1.4, 1.5, 2.2, C_ORE_BLUE, r)
    _boulder(8.0, -8.2, 0.28, 1.2, 1.2, 1.6, C_STONE, r)
    _timber_bent_y(-14.6)
    _timber_bent_x(14.6)
    rail_strip(0.0, -half, 0.0, 0.0, z=0.22, gauge=4.8)
    rail_strip(0.0, 0.0, half, 0.0, z=0.22, gauge=4.8)
    wall_bracket_lamp(-TW / 2 - 0.05, 0.0, 9.6, face_dir=1, scale=0.76, lit=True)
    return finish()


def build_mine_tunnel_junction():
    """T-junction rock tunnel joining -Y (0,-16,0), -X (-16,0,0), +X (16,0,0), exact 14x13 clear."""
    begin("MineTunnel_Junction", s=913)
    r = random.Random(913)
    half = 16.0
    B(0.0, -3.3, 0.15, 32.0, 25.4, 0.3, C_COAL)
    B(0.0, -3.3, TH + WALL_T / 2 + 0.9, 32.0, 25.4, WALL_T + 1.0, C_STONE)
    B(0.0, TW / 2 + WALL_T / 2 + 0.45, (TH + WALL_T) / 2, 32.0, WALL_T, TH + WALL_T, C_STONE)
    for sx in S:
        B(sx * 11.6, -11.6, (TH + WALL_T) / 2, 8.8, 8.8, TH + WALL_T, C_STONE)
        _boulder(sx * 8.2, -8.2, 0.28, 1.2, 1.2, 1.5, C_STONE, r)
    _timber_bent_y(-14.6)
    _timber_bent_x(-14.6)
    _timber_bent_x(14.6)
    _tool_niche(1, 5.2, 0.3)
    rail_strip(-half, 0.0, half, 0.0, z=0.22, gauge=4.8)
    rail_strip(0.0, -half, 0.0, 0.0, z=0.22, gauge=4.8)
    wall_bracket_lamp(0.0, TW / 2 + 0.05, 9.6, face_dir=-1, scale=0.80, lit=True)
    return finish()


def build_mine_tunnel_chamber():
    """Excavated wide underground ore cavern (32x28 interior, 15 tall), 14x13 clear openings on -Y and +Y."""
    begin("MineTunnel_Chamber", s=914)
    r = random.Random(914)
    cw, cd, ch = 32.0, 28.0, 15.0
    B(0.0, 0.0, 0.15, cw + 5.2, cd + 5.2, 0.3, C_COAL)
    B(0.0, 0.0, ch + 1.8, cw + 5.2, cd + 5.2, 2.8, C_STONE)
    for sx in S:
        B(sx * (cw / 2 + 1.4), 0.0, ch / 2 + 0.6, 2.6, cd + 5.2, ch + 1.2, C_STONE)
    for sy in S:
        for sx in S:
            B(sx * 11.7, sy * (cd / 2 + 1.4), ch / 2 + 0.6, 8.8, 2.6, ch + 1.2, C_STONE)
        B(0.0, sy * (cd / 2 + 1.4), TH + 1.55, TW + 0.8, 2.6, 2.9, C_STONE)
        _timber_bent_y(sy * (cd / 2))
    # Chunky rock wall buttresses & ore vein boulders inside cavern
    for px, py, c in [(-14.2, -9.0, C_ORE_BLUE), (-14.2, 8.5, C_STONE), (14.2, -8.5, C_STONE), (14.2, 8.5, C_ORE_BLUE)]:
        _boulder(px, py, 0.28, 2.6, 3.0, 6.2, c, r)
    # Heavy support pillars & overhead cross beams
    for px in [-9.0, 9.0]:
        for py in [-7.0, 7.0]:
            post(px, py, 0.3, ch + 0.2, c=C_TIMBER_DARK, w=1.2)
    for py in [-7.0, 7.0]:
        beam((-16.0, py, ch - 0.5), (16.0, py, ch - 0.5), 0.55, C_TIMBER_DARK)
    # Ore pile, crates, barrels, tool niche, hanging warm lanterns
    _boulder(-11.8, 0.5, 0.28, 3.8, 4.2, 4.2, C_ORE_BLUE, r)
    _boulder(-10.5, -2.5, 0.28, 2.2, 2.4, 2.2, C_COAL, r)
    crate_bin(11.5, -2.5, 0.3, w=3.2, d=2.6, h=1.8, c=C_TIMBER_LIGHT)
    barrel(11.8, 2.2, 0.3, h=3.0, r=1.08, c=C_RUST)
    rail_strip(0.0, -cd / 2 - 2.4, 0.0, cd / 2 + 2.4, z=0.22, gauge=4.8)
    for lx in [-7.5, 7.5]:
        Z(lx, 0.0, ch - 2.4, 3.2, 0.12, C_IRON, 6)
        lantern(lx, 0.0, ch - 4.0, scale=0.84, lit=True)
    return finish()


def build_rock_slide():
    """Chunky faceted granite & blue-ore boulder rockslide dusted with snow."""
    begin("RockSlide", s=939)
    r = random.Random(939)
    _boulder(0.0, 0.0, 0.0, 5.2, 4.6, 6.2, C_STONE, r, snow_cap=True)
    _boulder(-5.0, 1.2, 0.0, 3.8, 3.6, 4.6, C_ORE_BLUE, r, snow_cap=True)
    _boulder(5.2, -1.0, 0.0, 4.2, 3.8, 5.0, C_STONE, r, snow_cap=True)
    _boulder(-2.4, -3.2, 0.0, 3.0, 2.8, 3.4, C_STONE, r, snow_cap=True)
    _boulder(2.8, 2.8, 0.0, 3.2, 3.0, 3.6, C_ORE_BLUE, r, snow_cap=True)
    return finish()


def build_ore_pile_a():
    begin("OrePile_A", s=932)
    r = random.Random(932)
    _boulder(0.0, 0.0, 0.0, 4.8, 4.4, 4.4, C_COAL, r, snow_cap=True)
    _boulder(-2.6, 1.5, 0.0, 2.8, 2.6, 2.8, C_ORE_BLUE, r, snow_cap=False)
    _boulder(2.4, -1.4, 0.0, 2.6, 2.5, 2.6, C_STONE, r, snow_cap=False)
    return finish()


def build_ore_pile_b():
    begin("OrePile_B", s=933)
    r = random.Random(933)
    _boulder(0.0, 0.0, 0.0, 5.8, 5.2, 5.6, C_ORE_BLUE, r, snow_cap=True)
    _boulder(3.2, 1.2, 0.0, 3.0, 2.8, 3.2, C_COAL, r, snow_cap=False)
    _boulder(-3.0, -1.8, 0.0, 3.2, 3.0, 3.4, C_STONE, r, snow_cap=False)
    return finish()


if __name__ == "__main__":
    build_mine_entrance()
    build_mine_tunnel_straight()
    build_mine_tunnel_corner()
    build_mine_tunnel_junction()
    build_mine_tunnel_chamber()
    build_rock_slide()
    build_ore_pile_a()
    build_ore_pile_b()
