"""Build Mountain Pass railway engineering: RailTunnel_Portal, RailTunnel_Straight (40 long, 28x26 clear, shelter niche),
AvalancheShed_End, Viaduct_Span (80 long, 60 tall), Viaduct_Pier, SteelBridge_Span (80 long)."""
import math
import random
from math import cos, pi, sin
from kitlib import (
    B, S, Z, beam, begin, boulder, finish, icicle_row, lantern, rail, rot_box,
    tube, wall_bracket_lamp,
    TRACK_H, TRACK_W,
    C_ASHLAR, C_BRASS, C_GRANITE, C_GRANITE_DARK, C_ICE, C_IRON, C_LANTERN,
    C_SIGNAL_AMBER, C_SNOW, C_STEEL, C_TIMBER_DARK,
)


def build_rail_tunnel_portal():
    """Grand dark granite railway arch portal set in a faceted cliff face (28 wide x 26 high clear)."""
    begin("RailTunnel_Portal", s=950)
    r = random.Random(950)
    hw, th = TRACK_W / 2, TRACK_H
    # Faceted dark granite cliff shoulders flanking the 28x26 portal!
    for sx in S:
        boulder(sx * 24.0, 4.0, 0.0, 10.5, 11.0, 34.0, C_GRANITE, r, snow_cap=True)
        boulder(sx * 33.0, 5.5, 0.0, 9.5, 10.0, 24.0, C_GRANITE_DARK, r, snow_cap=True)
        boulder(sx * 21.0, -3.5, 0.0, 6.8, 7.2, 16.0, C_GRANITE, r, snow_cap=True)
        boulder(sx * 22.0, 4.0, 22.0, 9.5, 9.5, 18.0, C_GRANITE, r, snow_cap=True)
    boulder(0.0, 5.0, 30.0, 18.0, 10.5, 16.0, C_GRANITE, r, snow_cap=True)
    boulder(-11.0, 4.0, 30.0, 11.0, 9.0, 13.0, C_GRANITE_DARK, r, snow_cap=True)
    boulder(11.0, 4.0, 30.0, 11.0, 9.0, 13.0, C_GRANITE, r, snow_cap=True)

    # Heavy coursed stone arch face framing exact 28x26 clear opening
    for sx in S:
        B(sx * (hw + 2.8), -3.2, th / 2 + 1.5, 5.6, 5.6, th + 3.0, C_ASHLAR)
    B(0.0, -3.2, th + 3.2, TRACK_W + 11.2, 6.0, 6.4, C_ASHLAR)
    B(0.0, -3.4, th + 6.8, TRACK_W + 12.2, 6.8, 1.4, C_SNOW, 0.3)
    # Amber railway portal signal lamps flanking the stone arch
    for sx in S:
        wall_bracket_lamp(sx * (hw + 1.2), -5.6, 14.0, face_dir=-1, scale=0.95, lit=True)
    icicle_row(-hw, -6.2, hw, -6.2, th + 0.1, count=12, min_len=1.0, max_len=2.8, r_base=0.2)
    return finish()


def build_rail_tunnel_straight():
    """40-stud repeatable railway tunnel (y=-20..+20), 28x26 clear, orange lamps & shelter maintenance niche."""
    begin("RailTunnel_Straight", s=951)
    L, hw, th = 40.0, TRACK_W / 2, TRACK_H
    wt = 3.2
    B(0.0, 0.0, -0.1, TRACK_W + wt * 2 + 1.0, L, 0.5, C_GRANITE_DARK)
    # Left wall (-X): solid concrete/stone liner pushed out to -14.4
    B(-hw - wt / 2 - 0.4, 0.0, (th + wt) / 2, wt, L, th + wt, C_ASHLAR)
    # Right wall (+X): split around a 10-wide x 9-high shelter maintenance niche at y=0!
    B(hw + wt / 2 + 0.4, -12.5, (th + wt) / 2, wt, 15.0, th + wt, C_ASHLAR)
    B(hw + wt / 2 + 0.4, 12.5, (th + wt) / 2, wt, 15.0, th + wt, C_ASHLAR)
    B(hw + wt / 2 + 0.4, 0.0, (th + wt + 9.0) / 2, wt, 10.0, th + wt - 9.0, C_ASHLAR)
    # Niche back wall & shelter bench
    B(hw + wt + 2.4, 0.0, 4.6, 1.4, 11.4, 9.6, C_ASHLAR)
    B(hw + wt + 0.4, 0.0, 9.2, 4.6, 11.4, 0.8, C_STEEL)
    # Roof arch slab clearing z=26.0
    B(0.0, 0.0, th + wt / 2 + 0.4, TRACK_W + wt * 2 + 1.0, L, wt + 0.8, C_ASHLAR)
    # Proud structural ribs & warm orange maintenance lamps
    for y in [-18.5, 0.0, 18.5]:
        for sx in S:
            B(sx * (hw + 0.2), y, th / 2, 0.9, 1.1, th, C_STEEL)
        B(0.0, y, th + 0.4, TRACK_W + 1.2, 1.1, 1.0, C_STEEL)
    for y in [-10.0, 10.0]:
        wall_bracket_lamp(-hw - 0.1, y, 16.0, face_dir=1, scale=0.86, lit=True)
    wall_bracket_lamp(hw + 1.8, 0.0, 6.8, face_dir=-1, scale=0.72, lit=True)
    return finish()


def build_avalanche_shed_end():
    """End portal frame terminating AvalancheShed_Bay cleanly (28x26 clear)."""
    begin("AvalancheShed_End", s=952)
    hw, th = TRACK_W / 2, TRACK_H
    B(0.0, 0.0, -0.05, TRACK_W + 7.6, 5.2, 0.6, C_GRANITE)
    for sx in S:
        B(sx * (hw + 1.9), 0.0, th / 2 + 1.5, 3.8, 4.6, th + 3.0, C_ASHLAR)
    B(0.0, 0.0, th + 2.8, TRACK_W + 7.6, 4.8, 4.4, C_ASHLAR)
    B(0.0, 0.0, th + 5.4, TRACK_W + 8.6, 5.4, 1.1, C_SNOW, 0.24)
    for sx in S:
        wall_bracket_lamp(sx * (hw + 0.6), -2.4, 15.0, face_dir=-1, scale=0.9, lit=True)
    return finish()


def build_viaduct_pier():
    """60-stud tall tapered railway stone viaduct pier (top flush at z=0 rail base, bottom at z=-60!)."""
    begin("Viaduct_Pier", s=953)
    # Bottom at z=-60, top at z=0 so it plugs directly underneath Viaduct_Span / SteelBridge_Span!
    B(0.0, 0.0, -30.0, 12.0, 32.0, 60.0, C_ASHLAR)
    B(0.0, 0.0, -56.0, 16.0, 38.0, 8.0, C_GRANITE)
    B(0.0, 0.0, -1.6, 14.5, 36.0, 3.2, C_GRANITE)
    for z in [-42.0, -24.0, -10.0]:
        B(0.0, 0.0, z, 13.0, 33.4, 1.6, C_STEEL)
    return finish()


def build_viaduct_span():
    """80-stud long stone-arch viaduct span (along X, -40..+40), 60 tall below track, side walkway & railings."""
    begin("Viaduct_Span", s=954)
    L = 80.0
    W = TRACK_W + 6.0  # 34 wide (fits 28 track + side maintenance walkway!)
    # Roadbed deck at z=0 (top z=0.0, bottom z=-3.6)
    B(0.0, 0.0, -1.8, L, W, 3.6, C_ASHLAR)
    # Low parapet walls & side walkway railings along both sides
    for sy in S:
        B(0.0, sy * (W / 2 - 1.1), 1.4, L, 2.2, 2.8, C_ASHLAR)
        B(0.0, sy * (W / 2 - 1.1), 3.1, L, 2.6, 0.65, C_SNOW, 0.14)
        rail((-L / 2 + 1.0, sy * (W / 2 - 0.6)), (L / 2 - 1.0, sy * (W / 2 - 0.6)), 2.8, c_post=C_STEEL, c_bar=C_SIGNAL_AMBER)
    # Twin bold masonry spandrel piers & central segmented arch descending toward z=-60!
    for sx in S:
        B(sx * (L / 2 - 6.0), 0.0, -31.8, 12.0, W - 2.0, 56.4, C_ASHLAR)
    B(0.0, 0.0, -10.5, L - 24.0, W - 3.0, 14.0, C_ASHLAR)
    for k in range(-3, 4):
        x = k * 8.0
        drop = 18.0 * (k / 3.5) ** 2
        B(x, 0.0, -17.5 - drop / 2, 8.2, W - 2.6, 4.0 + drop, C_ASHLAR)
    return finish()


def build_steel_bridge_span():
    """80-stud riveted steel truss bridge along X (-40..+40), 28 wide x 26 high clear envelope, side walkway & rails."""
    begin("SteelBridge_Span", s=955)
    L = 80.0
    hw = TRACK_W / 2 + 1.2  # 15.2 -> >28 wide clear inside trusses!
    th = TRACK_H + 3.0      # 29.0 -> >26 high clear inside portal braces!
    # Heavy plate-girder deck & timber sleepers
    B(0.0, 0.0, -1.2, L, hw * 2 + 3.2, 2.4, C_STEEL)
    # Side maintenance walkway grating (+Y side outside rails)
    B(0.0, hw + 2.6, 0.25, L, 3.8, 0.5, C_IRON)
    rail((-L / 2 + 0.5, hw + 4.2), (L / 2 - 0.5, hw + 4.2), 0.5, c_post=C_STEEL, c_bar=C_SIGNAL_AMBER)
    # Pratt truss side frames (8 bays x 10 studs)
    xs = [-40.0 + i * 10.0 for i in range(9)]
    for sy in S:
        yy = sy * (hw + 0.8)
        # Bottom & top heavy riveted chords
        B(0.0, yy, 0.4, L, 1.4, 1.4, C_STEEL)
        B(0.0, yy, th, L, 1.5, 1.5, C_STEEL)
        for i, x in enumerate(xs):
            B(x, yy, th / 2, 1.2, 1.3, th, C_STEEL)
            if i < len(xs) - 1:
                x2 = xs[i + 1]
                beam((x, yy, 0.6), (x2, yy, th - 0.4), 0.48, C_STEEL, 6)
                beam((x2, yy, 0.6), (x, yy, th - 0.4), 0.32, C_IRON, 6)
    # Overhead portal & sway cross-braces clearing z = 26.0
    for x in xs:
        B(x, 0.0, th, 1.4, (hw + 1.0) * 2, 1.4, C_STEEL)
    for sx in S:
        beam((sx * L / 2, -hw, th), (sx * L / 2, hw, th), 0.65, C_STEEL, 6)
        wall_bracket_lamp(sx * (L / 2 - 0.1), -hw - 0.8, 16.0, face_dir=1, scale=0.82, lit=True)
    return finish()


if __name__ == "__main__":
    build_rail_tunnel_portal()
    build_rail_tunnel_straight()
    build_avalanche_shed_end()
    build_viaduct_pier()
    build_viaduct_span()
    build_steel_bridge_span()
