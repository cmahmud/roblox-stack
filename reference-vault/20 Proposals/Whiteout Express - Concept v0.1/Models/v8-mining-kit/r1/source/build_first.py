"""Build Smelter and GeneralStore first for honest comparison with v6, v7, and mining-town-mood.png."""
from math import cos, pi, sin
from kitlib import (
    B, S, Z, barrel, beam, begin, bench, blank_sign, corner_trim, crate_bin,
    finish, gable_fill, icicle_row, lantern, obj, part, plank_wall_x,
    plank_wall_y, post, rail, ridge_roof, rot_box, shelf_rack, snow_drift_blob,
    snow_roof, stair, table, wall_bracket_lamp, window_frame,
    C_BRASS, C_COAL, C_CORRUGATED, C_FADED_CREAM, C_FADED_TEAL, C_FADED_YELLOW,
    C_FLAME_G, C_FLAME_O, C_GLASS, C_GLASS_WARM, C_IRON, C_LANTERN, C_ORE_BLUE,
    C_RUST, C_SNOW, C_SOOT_BRICK, C_STONE, C_TAR, C_TIMBER_DARK, C_TIMBER_GREY,
    C_TIMBER_LIGHT,
)


def build_smelter():
    """Raider base & landmark smelter: twin tall brick smokestacks, glowing furnaces, loading door, upper walkway & stairs."""
    begin("Smelter", s=801)
    hw, hd = 23.0, 15.0  # 46 x 30 footprint, >44 x 28 clear inside
    wh = 21.0
    fz = 0.8
    cat_z = fz + 10.6

    # Stone foundation plinth & floor
    B(0.0, 0.0, fz / 2, hw * 2 + 2.0, hd * 2 + 2.0, fz, C_STONE)
    B(0.0, 0.0, fz + 0.04, hw * 2 - 0.8, hd * 2 - 0.8, 0.14, C_IRON)

    # Brick outer walls
    # Front (-Y): BIG loading door on left (x=-12.5, 9.2w x 10.8h), glowing warm industrial windows above & right
    plank_wall_y(0.0, -hd, fz, hw * 2, wh, c=C_SOOT_BRICK, thick=1.0,
                 door_w=9.2, door_h=10.8, door_x=-12.5,
                 windows=[(-12.5, fz + 15.8, 6.2, 4.4, False, True),
                          (2.0, fz + 15.8, 6.2, 4.4, False, True),
                          (14.5, fz + 15.8, 5.4, 4.4, False, True)],
                 face_dir=-1, warm=True)
    # Three signature glowing furnace arches on lower front right (matching mining-town-mood.png!)
    for fx in [1.5, 9.0, 16.5]:
        B(fx, -hd - 0.52, fz + 3.4, 5.8, 0.65, 6.2, C_IRON)
        B(fx, -hd - 0.68, fz + 6.45, 6.4, 0.85, 0.9, C_STONE)
        part("Glow")
        B(fx, -hd - 0.82, fz + 3.1, 4.2, 0.24, 4.6, C_FLAME_O)
        B(fx, -hd - 0.86, fz + 2.2, 3.0, 0.22, 2.8, C_FLAME_G)
        obj("Smelter")
        for k in range(-2, 3):
            B(fx + k * 0.82, -hd - 0.95, fz + 3.1, 0.22, 0.18, 4.8, C_IRON)

    # Rear (+Y): big brick rear wall with upper warm windows + secondary side exit door
    plank_wall_y(0.0, hd, fz, hw * 2, wh, c=C_SOOT_BRICK, thick=1.0,
                 door_w=6.0, door_h=8.6, door_x=14.0,
                 windows=[(-12.0, fz + 15.8, 6.0, 4.2, False, True),
                          (0.0, fz + 15.8, 6.0, 4.2, False, True),
                          (14.0, fz + 15.8, 6.0, 4.2, False, True)],
                 face_dir=1, warm=True)
    # Left (-X) & Right (+X) walls
    plank_wall_x(-hw, 0.0, fz, hd * 2, wh, c=C_SOOT_BRICK, thick=1.0,
                 windows=[(-6.0, fz + 15.8, 5.2, 4.2, False, True), (6.0, fz + 15.8, 5.2, 4.2, False, True)],
                 face_dir=-1, warm=True)
    plank_wall_x(hw, 0.0, fz, hd * 2, wh, c=C_SOOT_BRICK, thick=1.0,
                 windows=[(-6.0, fz + 15.8, 5.2, 4.2, False, True), (6.0, fz + 15.8, 5.2, 4.2, False, True)],
                 face_dir=1, warm=True)

    # Heavy corner iron-strapped brick pilasters
    for sx in S:
        for sy in S:
            B(sx * (hw + 0.1), sy * (hd + 0.1), fz + wh / 2, 1.85, 1.85, wh, C_SOOT_BRICK)
            for bz in [4.0, 10.5, 17.0]:
                B(sx * (hw + 0.1), sy * (hd + 0.1), fz + bz, 2.02, 2.02, 0.52, C_IRON)

    # Corrugated gabled roof + clerestory vent ridge + snow + icicles
    ridge_roof(hw * 2 + 0.6, hd * 2 + 0.8, fz + wh + 0.15, 7.6, accent=C_IRON, plank_c=C_CORRUGATED, gable_c=C_SOOT_BRICK, icicle_n=12)
    B(0.0, 0.0, fz + wh + 7.2, 24.0, 6.2, 3.2, C_IRON)
    B(0.0, 0.0, fz + wh + 9.1, 24.8, 7.0, 0.8, C_CORRUGATED)
    B(0.0, 0.0, fz + wh + 9.75, 25.0, 7.2, 0.65, C_SNOW, 0.18)

    # TWIN TALL BRICK SMOKESTACKS (separate mesh node to keep per-mesh tris well under 16k!)
    part("Stacks_Smelter")
    for idx, (sx, sy, sh, r0, r1) in enumerate([(-11.0, 9.5, 48.0, 3.8, 2.55), (10.5, 9.5, 42.0, 3.4, 2.35)]):
        B(sx, sy, 4.0, r0 * 2.4, r0 * 2.4, 8.0, C_STONE)
        Z(sx, sy, 7.8, sh - 7.8, r0, C_SOOT_BRICK, 10, r1)
        for f in [0.35, 0.58, 0.78, 0.94]:
            zz = 7.8 + (sh - 7.8) * f
            rr = r0 + (r1 - r0) * f + 0.22
            Z(sx, sy, zz, 0.75, rr, C_IRON, 10)
        # Flared soot-stained crown
        Z(sx, sy, sh, 1.8, r1, C_IRON, 10, r1 + 0.75)
        Z(sx, sy, sh + 1.8, 0.45, r1 + 0.65, C_COAL, 10, r1 * 0.6)
    obj("Smelter")

    # Interior: crucible furnace block behind the front arches + coal pile + work table
    B(9.0, -9.8, fz + 4.4, 19.5, 6.2, 8.8, C_IRON, 0.18)
    B(9.0, -9.8, fz + 9.1, 20.0, 6.6, 0.7, C_STONE)
    for k in range(3):
        Z(1.5 + k * 7.5, -9.8, fz + 9.4, 12.2, 1.35, C_IRON, 8)
    # Interior walkable upper walkway / catwalk along the rear (+Y) and left wall
    B(0.0, hd - 3.8, cat_z - 0.35, hw * 2 - 1.2, 6.4, 0.7, C_CORRUGATED)
    for px in [-14.0, -2.0, 10.0]:
        post(px, hd - 6.8, fz, cat_z - fz - 0.35, c=C_IRON, w=0.8)
    rail((-hw + 1.0, hd - 6.8), (11.0, hd - 6.8), cat_z, c_post=C_IRON, c_bar=C_FADED_YELLOW)
    # Walkable stair flight climbing to catwalk on right-rear interior
    stair(-4.0, hd - 10.5, fz, 1, 16, (cat_z - fz) / 16.0, 1.0, w=4.8, rails=True)
    B(14.5, hd - 10.0, cat_z - 0.35, 5.2, 6.2, 0.7, C_CORRUGATED)
    post(16.5, hd - 12.8, fz, cat_z - fz - 0.35, c=C_IRON, w=0.75)

    # Interior props & hanging warm lamps (rods reach cleanly into roof trusses)
    for lx in [-12.0, 4.0, 14.0]:
        Z(lx, 0.0, fz + wh - 2.8, 12.2, 0.14, C_IRON, 6)
        lantern(lx, 0.0, fz + wh - 4.4, scale=0.9, lit=True)
    wall_bracket_lamp(-18.2, -hd - 0.5, fz + 9.2, face_dir=-1, scale=0.88, lit=True)
    wall_bracket_lamp(-6.8, -hd - 0.5, fz + 9.2, face_dir=-1, scale=0.88, lit=True)
    crate_bin(-18.5, 4.0, fz, w=3.4, d=2.8, h=2.0, c=C_TIMBER_LIGHT)
    barrel(-18.5, 0.2, fz, h=3.2, r=1.15, c=C_RUST)
    table(-12.5, 4.2, fz, w=6.8, d=3.8, h=3.0)
    snow_drift_blob(-hw + 1.0, -hd - 1.5, 0.0, rx=3.6, ry=2.6, h=0.95)
    return finish()


def build_general_store():
    """Abandoned frontier false-front general store with weathered grey-brown timber, porch, blank sign & boarded window."""
    begin("GeneralStore", s=802)
    hw, hd = 13.5, 11.5  # 27 x 23 footprint (~25.5 x 21.5 clear inside)
    wh = 11.2
    fz = 1.1

    # Raised timber boardwalk porch extending forward (-Y)
    B(0.0, -2.6, fz / 2, hw * 2 + 1.6, hd * 2 + 6.4, fz, C_TIMBER_DARK)
    n_b = 14
    bw = (hw * 2 + 1.4) / n_b
    for i in range(n_b):
        px = -(hw + 0.7) + (i + 0.5) * bw
        B(px, -hd - 3.0, fz - 0.04, bw - 0.06, 5.8, 0.24, C_TIMBER_LIGHT if i % 2 == 0 else C_TIMBER_GREY)
    B(0.0, -hd - 6.2, 0.42, 8.2, 1.3, 0.65, C_TIMBER_DARK)

    # Walls: weathered grey-brown timber planks, dusty unlit windows (one boarded!)
    plank_wall_y(0.0, -hd, fz, hw * 2, wh, c=C_TIMBER_GREY, door_w=5.8, door_h=8.6,
                 windows=[(-7.8, fz + 5.2, 5.2, 4.4, False, False), (7.8, fz + 5.2, 5.2, 4.4, True, False)],
                 face_dir=-1, warm=False)
    plank_wall_y(0.0, hd, fz, hw * 2, wh, c=C_TIMBER_GREY,
                 windows=[(-6.5, fz + 5.2, 4.6, 4.0, True, False), (6.5, fz + 5.2, 4.6, 4.0, False, False)],
                 face_dir=1, warm=False)
    plank_wall_x(-hw, 0.0, fz, hd * 2, wh, c=C_TIMBER_GREY,
                 windows=[(0.0, fz + 5.2, 4.8, 4.0, False, False)], face_dir=-1, warm=False)
    plank_wall_x(hw, 0.0, fz, hd * 2, wh, c=C_TIMBER_GREY,
                 windows=[(0.0, fz + 5.2, 4.8, 4.0, False, False)], face_dir=1, warm=False)

    for sx in S:
        for sy in S:
            corner_trim(sx * (hw + 0.04), sy * (hd + 0.04), fz, wh)

    # Solid gable fills front & rear + back-sloping roof behind crisp unobstructed false-front parapet
    B(0.0, -hd, fz + wh + 4.0, hw * 2 + 1.0, 0.96, 8.0, C_TIMBER_GREY)
    B(0.0, -hd, fz + wh + 8.4, hw * 1.25, 1.05, 1.6, C_TIMBER_DARK)
    B(0.0, -hd, fz + wh + 9.45, hw * 1.32, 1.2, 0.58, C_SNOW, 0.14)
    # Faded teal decorative trim band across parapet + prominent UNOBSTRUCTED BLANK SIGNBOARD
    B(0.0, -hd - 0.52, fz + wh + 0.85, hw * 2 + 0.8, 0.30, 0.90, C_FADED_TEAL)
    blank_sign(0.0, -hd - 0.56, fz + wh + 4.6, w=16.0, h=3.8, face_dir=-1)

    # Porch canopy awning supported by weathered posts + heavy icicles
    for px in [-12.5, -4.5, 4.5, 12.5]:
        post(px, -hd - 5.2, fz, wh - 1.6, c=C_TIMBER_DARK, w=0.82)
        beam((px, -hd - 5.2, fz + wh - 3.6), (px, -hd - 3.0, fz + wh - 1.5), 0.24, C_TIMBER_GREY)
    B(0.0, -hd - 2.9, fz + wh - 1.3, hw * 2 + 1.8, 6.0, 0.52, C_CORRUGATED)
    B(0.0, -hd - 3.0, fz + wh - 0.65, hw * 2 + 2.2, 6.3, 0.68, C_SNOW, 0.18)
    icicle_row(-hw, -hd - 5.8, hw, -hd - 5.8, fz + wh - 1.4, count=11, min_len=0.75, max_len=2.0, r_base=0.14)
    # One unlit lantern hanging on porch
    wall_bracket_lamp(4.2, -hd - 0.4, fz + 7.6, face_dir=-1, scale=0.78, lit=False)

    # Back-sloping corrugated roof tucked cleanly behind the false front (closed front & back!)
    for sy in S:
        gable_fill(hw + 0.2, sy * hd, fz + wh - 0.1, 4.8, C_TIMBER_GREY, thickness=0.76)
    snow_roof(hw + 0.2, hd - 0.35, 0.45, fz + wh + 0.1, 4.6, accent=C_RUST, plank_c=C_CORRUGATED, icicle_n=9, overhang_y=0.95)

    # Exterior barrels & crates
    barrel(-10.5, -hd - 3.4, fz, h=3.1, r=1.08, c=C_TIMBER_GREY)
    crate_bin(-7.8, -hd - 3.4, fz, w=2.8, d=2.4, h=1.8, c=C_TIMBER_LIGHT)
    crate_bin(10.5, -hd - 3.4, fz, w=2.8, d=2.4, h=1.7, c=C_RUST)

    # Enterable interior: shop counter, dusty shelves, crates, table
    B(4.5, 2.5, fz + 2.0, 12.0, 2.8, 4.0, C_TIMBER_DARK)
    B(4.5, 2.5, fz + 4.1, 12.6, 3.3, 0.4, C_TIMBER_LIGHT)
    shelf_rack(-7.5, hd - 1.6, fz, w=7.0)
    shelf_rack(5.5, hd - 1.6, fz, w=7.0)
    table(-7.0, 0.5, fz, w=6.0, d=3.6, h=3.0)
    crate_bin(9.5, -5.0, fz, w=3.0, d=2.6, h=1.8, c=C_TIMBER_LIGHT)
    return finish()


if __name__ == "__main__":
    build_smelter()
    build_general_store()
