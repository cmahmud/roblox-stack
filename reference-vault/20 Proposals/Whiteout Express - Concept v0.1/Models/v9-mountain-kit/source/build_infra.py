"""Build Mountain Pass railway engineering:
- RailTunnel_Portal (carved stone arch + keystone + retaining walls + wide cliff face, 28x26 clear)
- RailTunnel_Straight (40 long, 28x26 clear, lamps, shelter maintenance niche)
- AvalancheShed_End (matching end frame, 28x26 clear)
- Viaduct_Pier (60 tall buttressed stone pier, zero coplanar strips)
- Viaduct_Span (80 long, curved 14-segment wedge voussoir arch + cornice + walkway)
- SteelBridge_Span (80 long riveted Pratt truss bridge, 28x26 clear, walkway)."""
import math
import random
from math import cos, pi, sin
from kitlib import (
    B, S, Z, arch_voussoirs, beam, begin, boulder, face, finish, icicle_row,
    lantern, rail, rot_box, tube, wall_bracket_lamp,
    TRACK_H, TRACK_W,
    C_ASHLAR, C_BRASS, C_GRANITE, C_GRANITE_DARK, C_ICE, C_IRON, C_LANTERN,
    C_SIGNAL_AMBER, C_SNOW, C_STEEL, C_TIMBER_DARK,
)


def build_rail_tunnel_portal():
    """Carved granite railway arch portal with keystone, flared retaining walls, snow overhang,
    and wide faceted cliff backdrop (28 wide x 26 high clear envelope)."""
    begin("RailTunnel_Portal", s=950)
    r = random.Random(950)
    hw, th = TRACK_W / 2, TRACK_H  # 14.0, 26.0
    # Wide faceted dark granite cliff face wrapping tightly around portal so NO sky shows around it!
    for sx in S:
        boulder(sx * 24.5, 4.5, 0.0, 12.0, 11.8, 38.0, C_GRANITE, r, snow_cap=True)
        boulder(sx * 36.0, 5.5, 0.0, 12.0, 11.0, 32.0, C_GRANITE_DARK, r, snow_cap=True)
        boulder(sx * 46.0, 6.2, 0.0, 10.5, 10.0, 22.0, C_GRANITE, r, snow_cap=True)
        boulder(sx * 21.8, -2.8, 0.0, 7.6, 7.6, 19.0, C_GRANITE, r, snow_cap=True)
        boulder(sx * 25.0, 4.2, 24.0, 12.5, 10.5, 22.0, C_GRANITE, r, snow_cap=True)
        boulder(sx * 34.0, 5.0, 18.0, 10.0, 9.5, 18.0, C_GRANITE_DARK, r, snow_cap=True)
    # Continuous high cliff ridge cresting behind the arch
    boulder(0.0, 7.5, 28.0, 22.0, 11.5, 22.0, C_GRANITE, r, snow_cap=True)
    boulder(-14.0, 6.2, 27.0, 14.5, 10.0, 19.0, C_GRANITE_DARK, r, snow_cap=True)
    boulder(14.0, 6.2, 27.0, 14.5, 10.0, 19.0, C_GRANITE, r, snow_cap=True)
    # Solid rock backing cheek behind arch spandrels so no sky leaks above the curved ring
    for sx in S:
        B(sx * (hw + 4.8), 1.2, th / 2 + 4.0, 8.8, 6.2, th + 8.0, C_GRANITE_DARK)
    B(0.0, 1.4, th + 6.4, TRACK_W + 16.0, 6.2, 11.6, C_GRANITE_DARK)

    # Flared ashlar retaining wing walls flanking portal entrance
    for sx in S:
        B(sx * (hw + 3.0), -2.6, th / 2 + 0.5, 6.0, 5.6, th + 1.0, C_ASHLAR)
        rot_box(sx * (hw + 7.2), -5.6, 8.0, 2.8, 8.2, 16.0, C_ASHLAR, rz=sx * 0.36)
        rot_box(sx * (hw + 7.2), -5.6, 16.3, 3.2, 8.6, 1.1, C_GRANITE, rz=sx * 0.36)
        rot_box(sx * (hw + 7.2), -5.6, 17.2, 3.4, 8.8, 0.85, C_SNOW, rz=sx * 0.36)
        # Buttressed stone pilasters & capstones
        B(sx * (hw + 5.8), -5.0, th / 2, 2.4, 2.4, th, C_GRANITE)

    # Carved curved STONE ARCH framing the 28 x 26 opening (springing at z=12.0 -> crown at z=26.0!)
    # Springing line z=12.0 + r_inner=14.0 -> exact clear crown z=26.0!
    arch_voussoirs(0.0, -3.4, 12.0, 14.0, 16.8, 5.8, axis="y", segs=16, c_stone=C_ASHLAR, c_key=C_GRANITE)
    # Stone spandrel blocks filling neatly behind arch shoulders up to cornice
    for sx in S:
        B(sx * (hw + 1.8), -2.8, th + 0.6, 7.6, 5.4, 4.6, C_ASHLAR)
    # Bold projecting cornice + thick overhanging snow cap
    B(0.0, -3.6, th + 3.4, TRACK_W + 13.6, 6.8, 2.1, C_GRANITE)
    B(0.0, -3.8, th + 4.9, TRACK_W + 14.6, 7.6, 1.35, C_SNOW, 0.28)
    # Overhanging snow cornice lip slightly jutting forward
    B(0.0, -6.9, th + 4.4, TRACK_W + 8.0, 2.4, 1.0, C_SNOW, 0.22)
    icicle_row(-hw + 1.0, -7.2, hw - 1.0, -7.2, th + 4.0, count=14, min_len=0.9, max_len=2.6, r_base=0.19)
    # Warm amber railway portal lamps
    for sx in S:
        wall_bracket_lamp(sx * (hw + 1.4), -5.8, 13.5, face_dir=-1, scale=0.95, lit=True)
    return finish()


def build_rail_tunnel_straight():
    """40-stud repeatable railway tunnel (y=-20..+20), 28x26 clear, orange lamps & shelter maintenance niche."""
    begin("RailTunnel_Straight", s=951)
    L, hw, th = 40.0, TRACK_W / 2, TRACK_H
    wt = 3.2
    B(0.0, 0.0, -0.1, TRACK_W + wt * 2 + 1.2, L, 0.5, C_GRANITE_DARK)
    # Left wall (-X): pushed clear past -14.0
    B(-hw - wt / 2 - 0.5, 0.0, (th + wt) / 2, wt, L, th + wt, C_ASHLAR)
    # Right wall (+X): split around a 10-wide x 9-high shelter maintenance niche at y=0
    B(hw + wt / 2 + 0.5, -12.5, (th + wt) / 2, wt, 15.0, th + wt, C_ASHLAR)
    B(hw + wt / 2 + 0.5, 12.5, (th + wt) / 2, wt, 15.0, th + wt, C_ASHLAR)
    B(hw + wt / 2 + 0.5, 0.0, (th + wt + 9.0) / 2, wt, 10.0, th + wt - 9.0, C_ASHLAR)
    # Niche back wall & shelter bench
    B(hw + wt + 2.5, 0.0, 4.6, 1.4, 11.4, 9.6, C_ASHLAR)
    B(hw + wt + 0.5, 0.0, 9.2, 4.6, 11.4, 0.8, C_STEEL)
    B(hw + 2.6, 0.0, 1.6, 2.2, 7.6, 0.45, C_TIMBER_DARK)
    # Roof arch slab clearing z=26.0
    B(0.0, 0.0, th + wt / 2 + 0.5, TRACK_W + wt * 2 + 1.2, L, wt + 0.8, C_ASHLAR)
    # Proud structural ribs & warm orange maintenance lamps
    for y in [-18.5, 0.0, 18.5]:
        for sx in S:
            B(sx * (hw + 0.25), y, th / 2, 0.9, 1.15, th, C_STEEL)
        B(0.0, y, th + 0.45, TRACK_W + 1.2, 1.15, 1.0, C_STEEL)
    for y in [-10.0, 10.0]:
        wall_bracket_lamp(-hw - 0.1, y, 16.0, face_dir=1, scale=0.86, lit=True)
    wall_bracket_lamp(hw + 1.9, 0.0, 6.8, face_dir=-1, scale=0.72, lit=True)
    return finish()


def build_avalanche_shed_end():
    """End portal frame terminating AvalancheShed_Bay cleanly (28x26 clear)."""
    begin("AvalancheShed_End", s=952)
    hw, th = TRACK_W / 2, TRACK_H
    B(0.0, 0.0, -0.05, TRACK_W + 7.8, 5.2, 0.6, C_GRANITE)
    for sx in S:
        B(sx * (hw + 1.95), 0.0, th / 2 + 1.5, 3.9, 4.6, th + 3.0, C_ASHLAR)
        B(sx * (hw + 1.95), -2.4, th / 2, 1.6, 0.9, th, C_GRANITE)
    B(0.0, 0.0, th + 2.8, TRACK_W + 7.8, 4.8, 4.4, C_ASHLAR)
    B(0.0, 0.0, th + 5.4, TRACK_W + 8.8, 5.6, 1.2, C_SNOW, 0.24)
    icicle_row(-hw - 3.6, -2.5, hw + 3.6, -2.5, th + 5.0, count=12, min_len=0.7, max_len=2.1, r_base=0.16)
    for sx in S:
        wall_bracket_lamp(sx * (hw + 0.6), -2.5, 15.0, face_dir=-1, scale=0.9, lit=True)
    return finish()


def build_viaduct_pier():
    """60-stud tall tapered buttressed railway stone pier (top z=-0.25, bottom z=-60).
    Distinct inset width prevents coplanar black z-fighting with Viaduct_Span."""
    begin("Viaduct_Pier", s=953)
    # Tapered stone shaft: 3 tiers stepping wider toward ground
    B(0.0, 0.0, -10.5, 11.4, 30.8, 20.5, C_ASHLAR)
    B(0.0, 0.0, -30.0, 12.6, 32.0, 19.0, C_ASHLAR)
    B(0.0, 0.0, -47.5, 14.0, 33.4, 17.0, C_ASHLAR)
    # Stepped battered granite footing at z=-60
    B(0.0, 0.0, -57.5, 16.4, 37.6, 5.0, C_GRANITE)
    # Prominent proud buttresses on ±Y sides so pier reads heroically from far away!
    for sy in S:
        B(0.0, sy * 16.6, -28.0, 5.8, 3.2, 54.0, C_GRANITE)
        B(0.0, sy * 17.6, -42.0, 6.4, 2.2, 26.0, C_ASHLAR)
        B(0.0, sy * 16.6, -0.8, 6.6, 3.8, 1.8, C_GRANITE)
    # Steel tie-band rings & projecting stone cornice cap just below rail base
    B(0.0, 0.0, -1.6, 13.6, 33.8, 2.7, C_GRANITE)
    for z in [-40.0, -21.0]:
        B(0.0, 0.0, z, 13.4, 32.8, 1.2, C_STEEL)
    return finish()


def build_viaduct_span():
    """80-stud long stone-arch viaduct span (along X, -40..+40), 60 tall below track.
    Features a true curved 16-segment wedge voussoir arch, proud keystone, cornice,
    buttressed spandrel piers, side maintenance walkways & railings."""
    begin("Viaduct_Span", s=954)
    L = 80.0
    W = TRACK_W + 6.0  # 34 wide (fits 28 track + side walkways)
    # Roadbed deck at z=0 (top z=0.0, bottom z=-3.6)
    B(0.0, 0.0, -1.8, L, W, 3.6, C_ASHLAR)
    # Projecting moulded granite cornice belt beneath parapets
    B(0.0, 0.0, -3.9, L + 0.4, W + 2.0, 1.25, C_GRANITE)
    # Low parapet walls, side walkway ledges, snow & railings
    for sy in S:
        B(0.0, sy * (W / 2 - 1.1), 1.4, L, 2.2, 2.8, C_ASHLAR)
        B(0.0, sy * (W / 2 - 1.1), 3.1, L, 2.6, 0.65, C_SNOW, 0.14)
        rail((-L / 2 + 1.0, sy * (W / 2 - 0.6)), (L / 2 - 1.0, sy * (W / 2 - 0.6)), 2.8, c_post=C_STEEL, c_bar=C_SIGNAL_AMBER)

    # Twin bold buttressed spandrel end piers (set back slightly from ±40 edges to prevent pier z-fighting!)
    for sx in S:
        px = sx * (L / 2 - 6.5)
        B(px, 0.0, -32.2, 11.4, W - 2.4, 55.6, C_ASHLAR)
        B(px, 0.0, -57.2, 13.4, W + 0.6, 5.6, C_GRANITE)
        for sy in S:
            B(px, sy * (W / 2 - 0.4), -31.0, 5.2, 2.8, 52.0, C_GRANITE)

    # True curved 16-segment MASONRY ARCH (radius 27.5 centered at z=-38.0 -> crown at z=-10.5!)
    # Both front & rear stone arch faces feature sculpted wedge voussoirs + raised keystone!
    r_in, r_out = 26.8, 30.8
    arch_cz = -38.0
    arch_voussoirs(0.0, -(W / 2 - 1.6), arch_cz, r_in, r_out, 3.8, axis="x", segs=16, c_stone=C_ASHLAR, c_key=C_GRANITE) if False else None
    # Note: arch spans along X so axis="y" rotates arch into X-Z plane!
    arch_voussoirs(0.0, -(W / 2 - 2.6), arch_cz, r_in, r_out, 3.8, axis="y", segs=16, c_stone=C_ASHLAR, c_key=C_GRANITE)
    arch_voussoirs(0.0, (W / 2 - 2.6), arch_cz, r_in, r_out, 3.8, axis="y", segs=16, c_stone=C_ASHLAR, c_key=C_GRANITE)
    # Continuous curved stone barrel vault soffit between the two arch rings!
    segs = 16
    for i in range(segs):
        a0 = pi * i / segs
        a1 = pi * (i + 1) / segs
        x0, z0 = r_in * cos(a0), arch_cz + r_in * sin(a0)
        x1, z1 = r_in * cos(a1), arch_cz + r_in * sin(a1)
        y0, y1 = -(W / 2 - 4.0), (W / 2 - 4.0)
        face([(x0, y0, z0), (x0, y1, z0), (x1, y1, z1), (x1, y0, z1)], C_GRANITE_DARK)
    # Spandrel masonry neatly filling between arch outer ring and deck cornice!
    sp_cols = 14
    for i in range(sp_cols):
        xa = -28.0 + i * (56.0 / sp_cols)
        xb = xa + (56.0 / sp_cols)
        xm = 0.5 * (xa + xb)
        if abs(xm) >= r_out - 0.5:
            z_bot = arch_cz
        else:
            z_bot = arch_cz + math.sqrt(max(0.0, (r_out - 0.6) ** 2 - xm * xm))
        z_top = -3.6
        if z_top - z_bot > 0.4:
            B(xm, 0.0, 0.5 * (z_top + z_bot), (xb - xa) + 0.12, W - 3.6, z_top - z_bot + 0.2, C_ASHLAR)
    return finish()


def build_steel_bridge_span():
    """80-stud riveted steel truss bridge along X (-40..+40), 28 wide x 26 high clear envelope, side walkway & rails."""
    begin("SteelBridge_Span", s=955)
    L = 80.0
    hw = TRACK_W / 2 + 1.2  # 15.2 -> >28 wide clear inside trusses!
    th = TRACK_H + 3.0      # 29.0 -> >26 high clear inside portal braces!
    B(0.0, 0.0, -1.2, L, hw * 2 + 3.2, 2.4, C_STEEL)
    B(0.0, hw + 2.6, 0.25, L, 3.8, 0.5, C_IRON)
    rail((-L / 2 + 0.5, hw + 4.2), (L / 2 - 0.5, hw + 4.2), 0.5, c_post=C_STEEL, c_bar=C_SIGNAL_AMBER)
    xs = [-40.0 + i * 10.0 for i in range(9)]
    for sy in S:
        yy = sy * (hw + 0.8)
        B(0.0, yy, 0.4, L, 1.4, 1.4, C_STEEL)
        B(0.0, yy, th, L, 1.5, 1.5, C_STEEL)
        for i, x in enumerate(xs):
            B(x, yy, th / 2, 1.2, 1.3, th, C_STEEL)
            if i < len(xs) - 1:
                x2 = xs[i + 1]
                beam((x, yy, 0.6), (x2, yy, th - 0.4), 0.48, C_STEEL, 6)
                beam((x2, yy, 0.6), (x, yy, th - 0.4), 0.32, C_IRON, 6)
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
