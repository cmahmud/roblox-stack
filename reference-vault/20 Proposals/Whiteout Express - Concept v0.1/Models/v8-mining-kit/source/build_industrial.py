"""Build MineEntrance, 4 modular tunnels (14x13 clear opening), OreCrane, OreTipple, Headframe, CrawlerShed."""
from math import atan2, cos, pi, radians, sin
from kitlib import (
    B, S, Z, barrel, beam, begin, bench, corner_trim, crate_bin, finish, gable_fill,
    icicle_row, lantern, obj, part, plank_wall_x, plank_wall_y, post, rail,
    rail_strip, rot_box, shelf_rack, snow_drift_blob, snow_roof, stair,
    table, tube, wall_bracket_lamp,
    C_BRASS, C_COAL, C_CORRUGATED, C_FADED_CREAM, C_FADED_TEAL, C_FADED_YELLOW,
    C_FLAME_G, C_FLAME_O, C_GLASS, C_GLASS_WARM, C_IRON, C_LANTERN, C_ORE_BLUE,
    C_RUST, C_SNOW, C_SOOT_BRICK, C_STONE, C_TAR, C_TIMBER_DARK, C_TIMBER_GREY,
    C_TIMBER_LIGHT,
)

# Shared tunnel interior clear profile: 14 wide x 13 high!
TW = 14.0  # clear width X (or Y)
TH = 13.0  # clear height Z
WALL_T = 2.4


def _timber_bent_y(y):
    """Heavy mine timber arch bent across Y plane, preserving 14x13 clear opening."""
    for sx in S:
        B(sx * (TW / 2 + 0.65), y, TH / 2, 1.3, 1.15, TH, C_TIMBER_DARK)
    B(0.0, y, TH + 0.65, TW + 2.6, 1.25, 1.3, C_TIMBER_DARK)
    for sx in S:
        beam((sx * (TW / 2), y, TH - 2.2), (sx * (TW / 2 - 2.2), y, TH), 0.36, C_TIMBER_GREY)


def _timber_bent_x(x):
    """Heavy mine timber arch bent across X plane, preserving 14x13 clear opening."""
    for sy in S:
        B(x, sy * (TW / 2 + 0.65), TH / 2, 1.15, 1.3, TH, C_TIMBER_DARK)
    B(x, 0.0, TH + 0.65, 1.25, TW + 2.6, 1.3, C_TIMBER_DARK)
    for sy in S:
        beam((x, sy * (TW / 2), TH - 2.2), (x, sy * (TW / 2 - 2.2), TH), 0.36, C_TIMBER_GREY)


def build_mine_entrance():
    """Timber & stone mine portal set into a mountainside cliff face, 14x13 clear, rails going in."""
    begin("MineEntrance", s=810)
    # Chunky granite mountain face surrounding the 14x13 clear opening
    for sx in S:
        B(sx * 13.5, 2.0, 11.5, 12.6, 12.0, 23.0, C_STONE)
        B(sx * 19.5, 3.0, 8.0, 7.5, 10.0, 16.0, C_ORE_BLUE)
        B(sx * 13.5, 2.0, 23.4, 12.8, 12.2, 1.1, C_SNOW, 0.3)
        B(sx * 19.5, 3.0, 16.3, 7.8, 10.2, 0.9, C_SNOW, 0.25)
    # Top lintel cliff mass above z = 13.5
    B(0.0, 2.5, 19.8, 18.0, 11.5, 12.6, C_STONE)
    B(0.0, 2.5, 26.5, 18.6, 12.0, 1.2, C_SNOW, 0.35)
    # Rock boulders hugging edges
    for bx, by, r, h in [(-18.0, -3.5, 4.8, 5.2), (17.5, -3.2, 5.2, 6.0), (-11.5, -4.2, 3.6, 3.8), (11.5, -4.2, 3.6, 3.8)]:
        Z(bx, by, 0.0, h, r, C_STONE, 7, r * 0.65)
        Z(bx, by, h, 0.6, r * 0.65, C_SNOW, 7, r * 0.25)

    # Heavy timber portal frame (front face at y = -4.2, extends back to y = +8.0!)
    B(0.0, 2.0, 0.15, TW + 2.6, 13.5, 0.3, C_COAL)
    for y in [-3.8, 0.5, 4.8, 8.0]:
        _timber_bent_y(y)
    # Rust-red painted timber header fascia (matches mining-town-mood.png!)
    B(0.0, -4.4, TH + 1.5, TW + 4.4, 1.2, 2.2, C_RUST)
    B(0.0, -4.4, TH + 2.8, TW + 4.8, 1.4, 0.65, C_SNOW, 0.16)
    icicle_row(-TW / 2 - 1.5, -4.9, TW / 2 + 1.5, -4.9, TH + 0.45, count=7, min_len=0.7, max_len=1.8, r_base=0.14)
    # Narrow-gauge rails leading into the mine
    rail_strip(0.0, -11.0, 0.0, 8.5, z=0.22, gauge=4.8)
    # Twin warm lanterns flanking the portal
    for sx in S:
        wall_bracket_lamp(sx * (TW / 2 + 1.5), -3.8, 10.2, face_dir=-1, scale=0.88, lit=True)
    return finish()


def build_mine_tunnel_straight():
    """Modular 40-stud straight rock tunnel (y = -20 to +20), 14x13 clear, timber bents, rails, warm lamps."""
    begin("MineTunnel_Straight", s=811)
    L = 40.0
    B(0.0, 0.0, 0.15, TW + WALL_T * 2, L, 0.3, C_COAL)
    for sx in S:
        B(sx * (TW / 2 + WALL_T / 2), 0.0, (TH + WALL_T) / 2, WALL_T, L, TH + WALL_T, C_STONE)
    B(0.0, 0.0, TH + WALL_T / 2 + 0.8, TW + WALL_T * 2, L, WALL_T + 1.0, C_STONE)
    for y in [-18.0, -9.0, 0.0, 9.0, 18.0]:
        _timber_bent_y(y)
    rail_strip(0.0, -20.0, 0.0, 20.0, z=0.22, gauge=4.8)
    for y in [-10.0, 10.0]:
        wall_bracket_lamp(-TW / 2 + 0.1, y, 9.6, face_dir=1, scale=0.74, lit=True)
    return finish()


def build_mine_tunnel_corner():
    """90-degree corner rock tunnel joining -Y (0,-16,0) to +X (16,0,0), exact 14x13 clear openings."""
    begin("MineTunnel_Corner", s=812)
    half = 16.0
    # Floor & roof slab covering L-shape (x in [-9.4, 16], y in [-16, 9.4])
    B(3.3, -3.3, 0.15, 25.4, 25.4, 0.3, C_COAL)
    B(3.3, -3.3, TH + WALL_T / 2 + 0.8, 25.4, 25.4, WALL_T + 1.0, C_STONE)
    # Outer -X wall & +Y wall sealing the corner
    B(-TW / 2 - WALL_T / 2, -3.3, (TH + WALL_T) / 2, WALL_T, 25.4, TH + WALL_T, C_STONE)
    B(3.3, TW / 2 + WALL_T / 2, (TH + WALL_T) / 2, 25.4, WALL_T, TH + WALL_T, C_STONE)
    # Inner corner pillar (x in [7, 16], y in [-16, -7])
    B(11.5, -11.5, (TH + WALL_T) / 2, 9.0, 9.0, TH + WALL_T, C_STONE)
    _timber_bent_y(-14.5)
    _timber_bent_x(14.5)
    rail_strip(0.0, -half, 0.0, 0.0, z=0.22, gauge=4.8)
    rail_strip(0.0, 0.0, half, 0.0, z=0.22, gauge=4.8)
    wall_bracket_lamp(-TW / 2 + 0.1, 0.0, 9.6, face_dir=1, scale=0.74, lit=True)
    return finish()


def build_mine_tunnel_junction():
    """T-junction rock tunnel joining -Y (0,-16,0), -X (-16,0,0), and +X (16,0,0), exact 14x13 clear."""
    begin("MineTunnel_Junction", s=813)
    half = 16.0
    B(0.0, -3.3, 0.15, 32.0, 25.4, 0.3, C_COAL)
    B(0.0, -3.3, TH + WALL_T / 2 + 0.8, 32.0, 25.4, WALL_T + 1.0, C_STONE)
    # Solid +Y back wall
    B(0.0, TW / 2 + WALL_T / 2, (TH + WALL_T) / 2, 32.0, WALL_T, TH + WALL_T, C_STONE)
    # Two front-side corner pillars framing the -Y branch
    for sx in S:
        B(sx * 11.5, -11.5, (TH + WALL_T) / 2, 9.0, 9.0, TH + WALL_T, C_STONE)
    _timber_bent_y(-14.5)
    _timber_bent_x(-14.5)
    _timber_bent_x(14.5)
    rail_strip(-half, 0.0, half, 0.0, z=0.22, gauge=4.8)
    rail_strip(0.0, -half, 0.0, 0.0, z=0.22, gauge=4.8)
    wall_bracket_lamp(0.0, TW / 2 - 0.1, 9.6, face_dir=-1, scale=0.78, lit=True)
    return finish()


def build_mine_tunnel_chamber():
    """Wide excavated underground chamber (32x28 interior, 15 tall), 14x13 clear openings on -Y and +Y."""
    begin("MineTunnel_Chamber", s=814)
    cw, cd, ch = 32.0, 28.0, 15.0
    B(0.0, 0.0, 0.15, cw + 4.8, cd + 4.8, 0.3, C_COAL)
    B(0.0, 0.0, ch + 1.6, cw + 4.8, cd + 4.8, 2.8, C_STONE)
    for sx in S:
        B(sx * (cw / 2 + 1.2), 0.0, ch / 2 + 0.5, 2.4, cd + 4.8, ch + 1.0, C_STONE)
    # End walls with 14x13 clear openings centered at x=0
    for sy in S:
        for sx in S:
            B(sx * 11.5, sy * (cd / 2 + 1.2), ch / 2 + 0.5, 9.0, 2.4, ch + 1.0, C_STONE)
        B(0.0, sy * (cd / 2 + 1.2), TH + 1.4, TW + 0.4, 2.4, 2.8, C_STONE)
        _timber_bent_y(sy * (cd / 2))
    # Interior timber support pillars
    for px in [-9.0, 9.0]:
        for py in [-7.0, 7.0]:
            post(px, py, 0.3, ch - 0.1, c=C_TIMBER_DARK, w=1.2)
    rail_strip(0.0, -cd / 2 - 2.2, 0.0, cd / 2 + 2.2, z=0.22, gauge=4.8)
    # Storytelling ore mound, crates, hanging warm lamps
    Z(-11.5, 0.0, 0.3, 4.2, 4.6, C_ORE_BLUE, 7, 1.8)
    crate_bin(11.5, -2.5, 0.3, w=3.2, d=2.6, h=1.8, c=C_TIMBER_LIGHT)
    barrel(11.8, 2.2, 0.3, h=3.0, r=1.08, c=C_TIMBER_GREY)
    for lx in [-7.5, 7.5]:
        Z(lx, 0.0, ch - 2.2, 2.8, 0.12, C_IRON, 6)
        lantern(lx, 0.0, ch - 4.0, scale=0.82, lit=True)
    return finish()


def build_ore_crane():
    """Large faded-yellow yard crane on heavy trestle base with hanging ore bucket (matches mining-town-mood.png!)."""
    begin("OreCrane", s=815)
    # Stone footing & heavy timber trestle legs
    bx, tx, tz = 7.2, 4.2, 16.0
    for sx in S:
        for sy in S:
            Z(sx * bx, sy * bx, 0.0, 2.2, 1.8, C_STONE, 6, 1.35)
            beam((sx * bx, sy * bx, 1.8), (sx * tx, sy * tx, tz), 0.72, C_TIMBER_DARK)
    for z in [5.5, 11.0, tz]:
        t = z / tz
        w = bx + (tx - bx) * t
        for s in S:
            beam((-w, s * w, z), (w, s * w, z), 0.38, C_TIMBER_GREY)
            beam((s * w, -w, z), (s * w, w, z), 0.38, C_TIMBER_GREY)
    # X-bracing
    for s in S:
        beam((-bx, s * bx, 2.0), (tx, s * tx, tz), 0.28, C_IRON)
        beam((bx, s * bx, 2.0), (-tx, s * tx, tz), 0.28, C_IRON)
        beam((s * bx, -bx, 2.0), (s * tx, tx, tz), 0.28, C_IRON)
        beam((s * bx, bx, 2.0), (s * tx, -tx, tz), 0.28, C_IRON)

    # Turntable platform & faded YELLOW operator cab!
    B(0.0, 0.0, tz + 0.6, 11.2, 11.2, 1.2, C_IRON)
    B(0.0, 0.0, tz + 5.2, 8.6, 9.8, 8.0, C_FADED_YELLOW, 0.14)
    B(0.0, 0.0, tz + 9.5, 9.2, 10.4, 0.8, C_IRON)
    B(0.0, 0.0, tz + 9.95, 9.4, 10.6, 0.55, C_SNOW, 0.16)
    window_frame_box_y = (-4.92, tz + 6.0, 4.4, 3.2)
    B(0.0, -4.92, tz + 6.0, 4.6, 0.18, 3.4, C_GLASS_WARM)
    B(0.0, -5.0, tz + 6.0, 0.22, 0.28, 3.5, C_IRON)
    B(0.0, -5.0, tz + 6.0, 4.8, 0.28, 0.22, C_IRON)
    # Rear counterweight box
    B(0.0, 6.2, tz + 3.4, 8.0, 3.4, 4.2, C_STONE)

    # Long angled FADED YELLOW lattice boom extending forward (-Y)
    boom_end = (0.0, -28.0, tz + 21.0)
    for sx in S:
        beam((sx * 1.4, -3.5, tz + 3.2), (sx * 0.75, boom_end[1], boom_end[2]), 0.58, C_FADED_YELLOW)
        beam((sx * 1.4, -3.5, tz + 6.4), (sx * 0.75, boom_end[1], boom_end[2] + 1.4), 0.36, C_IRON)
    for i in range(6):
        t0, t1 = i / 6.0, (i + 1) / 6.0
        y0, z0 = -3.5 + (boom_end[1] + 3.5) * t0, tz + 3.2 + (boom_end[2] - tz - 3.2) * t0
        y1, z1 = -3.5 + (boom_end[1] + 3.5) * t1, tz + 3.2 + (boom_end[2] - tz - 3.2) * t1
        beam((-1.0, y0, z0), (1.0, y1, z1), 0.18, C_IRON)
        beam((1.0, y0, z0), (-1.0, y1, z1), 0.18, C_IRON)
    # Pulley sheaf wheel connecting boom tip to cable dropping into loaded ore bucket!
    tube((-0.95, boom_end[1], boom_end[2] + 0.55), (0.95, boom_end[1], boom_end[2] + 0.55), 0.65, C_IRON, 8)
    Z(0.0, boom_end[1], tz + 1.5, boom_end[2] + 0.8 - (tz + 1.5), 0.14, C_IRON, 6)
    Z(0.0, boom_end[1], tz - 2.4, 3.8, 2.0, C_IRON, 8, 2.8)
    Z(0.0, boom_end[1], tz + 1.2, 1.3, 2.4, C_COAL, 8, 0.8)
    return finish()


def build_ore_tipple():
    """Tall ore tipple chute structure straddling mine rails (14x13 clear under legs)."""
    begin("OreTipple", s=816)
    # Heavy legs flanking the rail corridor (x = ±8.5 -> >14 clear!)
    for sx in S:
        for sy in S:
            Z(sx * 9.0, sy * 6.5, 0.0, 2.0, 1.6, C_STONE, 6, 1.3)
            B(sx * 9.0, sy * 6.5, 16.0, 1.5, 1.5, 29.0, C_TIMBER_DARK)
        beam((sx * 9.0, -6.5, 2.0), (sx * 9.0, 6.5, 18.0), 0.34, C_TIMBER_GREY)
        beam((sx * 9.0, 6.5, 2.0), (sx * 9.0, -6.5, 18.0), 0.34, C_TIMBER_GREY)
    # Elevated corrugated ore bin & dump shed
    B(0.0, 0.0, 21.5, 20.5, 15.0, 10.5, C_CORRUGATED)
    B(0.0, 0.0, 29.5, 16.0, 12.0, 8.2, C_TIMBER_GREY)
    snow_roof(8.4, 6.4, 0.0, 33.8, 4.5, accent=C_RUST, plank_c=C_CORRUGATED, icicle_n=6)
    # Angled iron discharge chute hanging down over center rails (bottom at z = 14.0 -> >13 clear!)
    rot_box(0.0, -2.5, 15.2, 5.4, 8.2, 1.4, C_RUST, rx=0.45)
    # Access ladder on right leg
    for dy in [-0.9, 0.9]:
        beam((9.9, dy, 0.0), (9.9, dy, 26.5), 0.14, C_IRON)
    for i in range(18):
        beam((9.9, -0.9, 1.0 + i * 1.4), (9.9, 0.9, 1.0 + i * 1.4), 0.09, C_TIMBER_LIGHT)
    B(0.0, 0.0, 0.16, 19.6, 20.0, 0.32, C_STONE)
    rail_strip(0.0, -12.0, 0.0, 12.0, z=0.22, gauge=4.8)
    return finish()


def build_headframe():
    """Tall mine headframe tower (~62 studs!) with big spoked sheave wheel, visible from 600 studs."""
    begin("Headframe", s=817)
    H = 54.0
    # 4 vertical steel/timber shaft columns
    for sx in S:
        for sy in S:
            Z(sx * 4.8, sy * 4.8, 0.0, 2.2, 1.6, C_STONE, 6, 1.35)
            beam((sx * 4.8, sy * 4.8, 1.8), (sx * 3.8, sy * 3.8, H), 0.68, C_TIMBER_DARK)
    # Heavy diagonal backstay A-frame legs sloping down to +Y rear hoist anchor!
    for sx in S:
        Z(sx * 5.8, 28.0, 0.0, 2.6, 2.1, C_STONE, 6, 1.6)
        beam((sx * 3.8, 3.8, H - 4.0), (sx * 5.8, 28.0, 2.0), 0.85, C_TIMBER_DARK)
        beam((sx * 3.8, -3.8, H - 10.0), (sx * 5.8, 28.0, 2.0), 0.42, C_IRON)
    # Cross tiers
    for z in [12.0, 24.0, 36.0, 46.0]:
        t = z / H
        w = 4.8 + (3.8 - 4.8) * t
        for s in S:
            beam((-w, s * w, z), (w, s * w, z), 0.34, C_TIMBER_GREY)
            beam((s * w, -w, z), (s * w, w, z), 0.34, C_TIMBER_GREY)
            beam((-w, s * w, z - 10.0), (w, s * w, z), 0.22, C_IRON)
            beam((w, s * w, z - 10.0), (-w, s * w, z), 0.22, C_IRON)
    # Crown platform & BIG spoked sheave wheel (radius 6.2 -> top ~62 studs!)
    B(0.0, 0.0, H + 0.5, 11.2, 11.2, 1.0, C_IRON)
    wc = (0.0, 0.0, H + 6.8)
    for sx in S:
        beam((sx * 3.8, 0.0, H + 0.5), (sx * 1.4, 0.0, wc[2]), 0.42, C_IRON)
    tube((-1.8, 0.0, wc[2]), (1.8, 0.0, wc[2]), 0.45, C_IRON, 8)
    for k in range(16):
        a0, a1 = k * pi / 8, (k + 1) * pi / 8
        tube((0.0, 6.2 * cos(a0), wc[2] + 6.2 * sin(a0)),
             (0.0, 6.2 * cos(a1), wc[2] + 6.2 * sin(a1)),
             0.38, C_FADED_YELLOW, 5)
    for k in range(8):
        a = k * pi / 4
        tube((0.0, 0.0, wc[2]), (0.0, 6.0 * cos(a), wc[2] + 6.0 * sin(a)), 0.16, C_IRON, 4)
    # Cable sloping down to rear hoist house foundation
    beam((0.0, 5.2, wc[2] + 3.2), (0.0, 28.0, 2.0), 0.16, C_IRON)
    # Small corrugated hoist collar shed at base
    B(0.0, 0.0, 4.5, 11.5, 10.5, 9.0, C_CORRUGATED)
    B(0.0, 0.0, 9.3, 12.2, 11.2, 0.65, C_SNOW, 0.18)
    return finish()


def build_crawler_shed():
    """Wide open-front workshop (30x34 clear inside, front opening 24 wide x 16 high) — NO crawler modeled!"""
    begin("CrawlerShed", s=818)
    hw, hd = 16.5, 18.0  # 33 x 36 outer -> 31 x 34 clear inside!
    wh = 17.5
    fz = 0.5
    B(0.0, 0.0, fz / 2, hw * 2 + 1.2, hd * 2 + 1.2, fz, C_STONE)
    B(0.0, 0.0, fz + 0.04, hw * 2 - 0.6, hd * 2 - 0.6, 0.12, C_IRON)

    # Front (-Y): HUGE open doorway (24 wide x 16 high) with faded teal timber fascia (matches mining-town-mood.png!)
    plank_wall_y(0.0, -hd, fz, hw * 2, wh, c=C_TIMBER_GREY, thick=0.9, door_w=24.0, door_h=15.8, face_dir=-1)
    B(0.0, -hd - 0.55, fz + wh - 0.8, hw * 2 + 1.2, 0.55, 2.0, C_FADED_TEAL)
    # Side & rear walls with high industrial dusty windows
    plank_wall_y(0.0, hd, fz, hw * 2, wh, c=C_TIMBER_GREY, thick=0.9,
                 windows=[(-9.0, fz + 10.2, 6.2, 4.4, False, False), (9.0, fz + 10.2, 6.2, 4.4, True, False)],
                 face_dir=1, warm=False)
    plank_wall_x(-hw, 0.0, fz, hd * 2, wh, c=C_TIMBER_GREY, thick=0.9,
                 windows=[(-8.0, fz + 10.2, 5.8, 4.4, False, False), (8.0, fz + 10.2, 5.8, 4.4, False, False)],
                 face_dir=-1, warm=False)
    plank_wall_x(hw, 0.0, fz, hd * 2, wh, c=C_TIMBER_GREY, thick=0.9,
                 windows=[(-8.0, fz + 10.2, 5.8, 4.4, True, False), (8.0, fz + 10.2, 5.8, 4.4, False, False)],
                 face_dir=1, warm=False)
    for sx in S:
        for sy in S:
            corner_trim(sx * (hw + 0.08), sy * (hd + 0.08), fz, wh, c1=C_FADED_TEAL)
    for sy in S:
        gable_fill(hw + 0.25, sy * hd, fz + wh - 0.1, 6.8, C_TIMBER_GREY, thickness=0.84)
    snow_roof(hw + 0.3, hd + 0.3, 0.0, fz + wh + 0.15, 7.0, accent=C_FADED_TEAL, plank_c=C_CORRUGATED, icicle_n=12, overhang_x=2.2, overhang_y=2.0)

    # Interior workshop props tucked around edges (keeping 30x34 floor bay wide open for crawler!)
    bench(-13.8, 8.0, fz, w=3.2)
    shelf_rack(13.8, 12.0, fz, w=4.6)
    crate_bin(-14.0, -13.5, fz, w=3.2, d=2.6, h=1.8, c=C_TIMBER_LIGHT)
    barrel(14.0, -13.5, fz, h=3.2, r=1.15, c=C_RUST)
    # Exterior age & story details (rust patch, wall snow drifts, barrels & crates)
    rot_box(-hw - 0.55, 2.0, fz + 6.5, 0.22, 6.4, 4.2, C_RUST, rx=0.05)
    snow_drift_blob(-hw + 1.4, -hd - 1.4, 0.0, rx=3.2, ry=2.2, h=0.95)
    barrel(-hw - 1.4, -hd + 3.0, 0.0, h=3.2, r=1.1, c=C_RUST)
    crate_bin(hw + 1.4, -hd + 3.0, 0.0, w=2.8, d=2.4, h=1.8, c=C_TIMBER_LIGHT)
    # Warm hanging lanterns inside doorway (rods grounded to roof deck)
    for lx in [-9.0, 9.0]:
        Z(lx, -hd + 3.0, fz + wh - 2.6, 8.8, 0.14, C_IRON, 6)
        lantern(lx, -hd + 3.0, fz + wh - 4.0, scale=0.88, lit=True)
    return finish()


if __name__ == "__main__":
    build_mine_entrance()
    build_mine_tunnel_straight()
    build_mine_tunnel_corner()
    build_mine_tunnel_junction()
    build_mine_tunnel_chamber()
    build_ore_crane()
    build_ore_tipple()
    build_headframe()
    build_crawler_shed()
