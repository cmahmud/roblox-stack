"""Build first batch for v10-items-kit: 10 loose items, MailHookPost, Window_Cracked."""
import math
from math import cos, pi, sin
from kitlib import (
    A, B, Z, beam, begin, boulder, box, ellipsoid, finish, part, poly_prism,
    ring_torus, rot_box, shift_all_to_ground, tube,
    C_AMBER, C_BLUE, C_BRASS, C_CANVAS, C_COAL, C_CREAM, C_FLAME_G, C_FLAME_O,
    C_FOREST, C_GLASS, C_GLASS_WARM, C_ICE, C_IRON, C_LANTERN, C_ORE, C_RED,
    C_RED_GLOW, C_RUST, C_SNOW, C_STEEL, C_WOOD_DARK, C_WOOD_LIGHT, C_WOOD_MED,
)


def build_coal_lump():
    begin("CoalLump", 101)
    # Chunky high-contrast black faceted coal cluster (reads vividly against snow)
    boulder(0.0, 0.0, 0.0, 0.95, 0.85, 1.35, C_COAL, n=6)
    boulder(0.62, 0.35, 0.0, 0.58, 0.52, 0.92, C_COAL, n=5)
    boulder(-0.55, -0.32, 0.0, 0.55, 0.48, 0.85, C_IRON, n=5)
    # Small glossy dark-steel highlight chips embedded to catch sun
    rot_box(0.18, -0.35, 0.98, 0.42, 0.28, 0.22, C_IRON, rx=0.4, ry=0.3, rz=0.5)
    shift_all_to_ground()
    finish()


def build_firewood_bundle():
    begin("FirewoodBundle", 102)
    # 5 chunky logs stacked 3 on bottom + 2 on top, snugly lashed by 2 bright red rope bands
    r = 0.38
    L = 2.65
    # Bottom row
    for y in (-0.76, 0.0, 0.76):
        tube((-L / 2, y, r), (L / 2, y, r), r, C_WOOD_DARK, N=6)
        tube((-L / 2 - 0.04, y, r), (-L / 2 + 0.02, y, r), r * 0.80, C_WOOD_LIGHT, N=6)
        tube((L / 2 - 0.02, y, r), (L / 2 + 0.04, y, r), r * 0.80, C_WOOD_LIGHT, N=6)
    # Top row
    for y in (-0.38, 0.38):
        tube((-L / 2 + 0.06, y, r * 2.58), (L / 2 - 0.06, y, r * 2.58), r * 0.94, C_WOOD_MED, N=6)
        tube((-L / 2 + 0.02, y, r * 2.58), (-L / 2 + 0.08, y, r * 2.58), r * 0.76, C_WOOD_LIGHT, N=6)
        tube((L / 2 - 0.08, y, r * 2.58), (L / 2 - 0.02, y, r * 2.58), r * 0.76, C_WOOD_LIGHT, N=6)
    # Snug red rope straps hugging the bundle (flat top/sides, no protruding runner feet)
    for x in (-0.64, 0.64):
        B(x, 0.0, r * 1.48, 0.22, 2.34, 0.20, C_RED)
        B(x, 0.0, r * 3.46, 0.22, 1.56, 0.20, C_RED)
        B(x, -1.16, r * 1.0, 0.22, 0.18, 0.82, C_RED)
        B(x, 1.16, r * 1.0, 0.22, 0.18, 0.82, C_RED)
        beam((x, -1.14, r * 1.40), (x, -0.78, r * 3.46), 0.10, C_RED, N=4)
        beam((x, 1.14, r * 1.40), (x, 0.78, r * 3.46), 0.10, C_RED, N=4)
        B(x, 0.0, r * 3.58, 0.30, 0.42, 0.18, C_CANVAS)
    shift_all_to_ground()
    finish()


def build_log():
    begin("Log", 103)
    # Thick single felled log with bright cut ends and stubby trimmed branches
    r = 0.62
    tube((-2.1, 0.0, r), (2.1, 0.0, r), r, C_WOOD_DARK, N=9)
    # Pale cut ends
    tube((-2.16, 0.0, r), (-2.08, 0.0, r), r * 0.86, C_WOOD_LIGHT, N=9)
    tube((2.08, 0.0, r), (2.16, 0.0, r), r * 0.86, C_WOOD_LIGHT, N=9)
    # Inner heartwood ring
    tube((-2.19, 0.0, r), (-2.14, 0.0, r), r * 0.42, C_WOOD_MED, N=7)
    tube((2.14, 0.0, r), (2.19, 0.0, r), r * 0.42, C_WOOD_MED, N=7)
    # Two trimmed branch stubs for strong silhouette
    tube((-0.65, 0.28, r + 0.22), (-0.42, 0.92, r + 0.82), 0.22, C_WOOD_DARK, N=6, R=0.14)
    tube((0.88, -0.22, r + 0.28), (1.12, -0.68, r + 0.78), 0.19, C_WOOD_DARK, N=6, R=0.13)
    shift_all_to_ground()
    finish()


def build_coal_sack_small():
    begin("CoalSackSmall", 104)
    # Plump burlap sack body
    ellipsoid(0.0, 0.0, 1.02, 0.98, 0.86, 1.02, C_CANVAS, nu=9, nv=5)
    # Flat grounded base
    Z(0.0, 0.0, 0.0, 0.32, 0.82, C_CANVAS, N=9, R=0.92)
    # Red tie rope collar near neck
    Z(0.0, 0.0, 1.72, 0.26, 0.50, C_RED, N=8, R=0.50)
    # Open flared burlap lip
    Z(0.0, 0.0, 1.94, 0.42, 0.46, C_CANVAS, N=8, R=0.68)
    # Chunky black coal lumps peeking over top (instant silhouette!)
    boulder(-0.18, 0.12, 2.08, 0.36, 0.32, 0.44, C_COAL, n=5)
    boulder(0.24, -0.10, 2.12, 0.32, 0.30, 0.38, C_COAL, n=5)
    boulder(0.0, -0.18, 2.05, 0.28, 0.26, 0.34, C_IRON, n=5)
    shift_all_to_ground()
    finish()


def build_food_can():
    begin("FoodCan", 105)
    # Chunky blue tin can with cream/red label band and shiny brass rims
    Z(0.0, 0.0, 0.0, 0.16, 0.78, C_STEEL, N=10)
    Z(0.0, 0.0, 0.14, 1.56, 0.72, C_BLUE, N=10)
    # Bright red & cream center label band
    Z(0.0, 0.0, 0.52, 0.68, 0.75, C_RED, N=10)
    Z(0.0, 0.0, 0.70, 0.32, 0.77, C_CREAM, N=10)
    # Top rim and pull-tab
    Z(0.0, 0.0, 1.68, 0.18, 0.78, C_STEEL, N=10)
    Z(0.0, 0.0, 1.84, 0.08, 0.64, C_CREAM, N=10)
    B(0.18, 0.0, 1.94, 0.44, 0.26, 0.07, C_BRASS)
    shift_all_to_ground()
    finish()


def build_soup_pot():
    begin("SoupPot", 106)
    # Wide forged iron stew pot with hollow-looking brass rim ring, glowing warm soup, chunky stew bits
    Z(0.0, 0.0, 0.0, 0.20, 0.96, C_IRON, N=10, R=1.08)
    Z(0.0, 0.0, 0.18, 1.24, 1.08, C_IRON, N=10, R=1.04)
    # Brass rim collar ring around outer lip
    ring_torus(0.0, 0.0, 1.42, 1.00, 0.12, C_BRASS, n_maj=10, n_min=5, axis="z")
    # Warm amber soup surface clearly visible
    Z(0.0, 0.0, 1.38, 0.12, 0.94, C_AMBER, N=10)
    # Chunky stew pieces peeking above broth
    for px, py, c in [(-0.34, 0.22, C_RED), (0.34, -0.22, C_CREAM), (0.10, 0.40, C_FOREST), (-0.18, -0.34, C_RED)]:
        ellipsoid(px, py, 1.52, 0.20, 0.16, 0.12, c, nu=6, nv=3)
    # Two prominent side loop handles
    for s in (-1, 1):
        B(s * 1.14, 0.0, 1.08, 0.28, 0.18, 0.14, C_BRASS)
        B(s * 1.14, 0.0, 0.66, 0.28, 0.18, 0.14, C_BRASS)
        B(s * 1.28, 0.0, 0.87, 0.14, 0.22, 0.56, C_RED)
    shift_all_to_ground()
    finish()


def build_bread_loaf():
    begin("BreadLoaf", 107)
    # Chunky golden-brown crusted domed loaf with tucked pale score ridges
    B(0.0, 0.0, 0.30, 2.35, 1.28, 0.60, C_WOOD_LIGHT, r=0.14)
    ellipsoid(0.0, 0.0, 0.66, 1.28, 0.72, 0.62, C_AMBER, nu=10, nv=5)
    # 3 flush diagonal pale score marks tucked gently into the top dome
    for x in (-0.48, 0.0, 0.48):
        rot_box(x, 0.0, 1.19, 0.18, 0.72, 0.11, C_CREAM, rz=0.40)
    shift_all_to_ground()
    finish()


def build_scrap_metal():
    begin("ScrapMetal", 108)
    # Chunky pile of salvaged steel & rust metal plates + bent bar
    rot_box(0.0, 0.0, 0.14, 2.20, 1.65, 0.28, C_STEEL, rz=0.18)
    rot_box(0.28, -0.15, 0.42, 1.65, 1.20, 0.24, C_RUST, rx=0.14, ry=-0.12, rz=-0.42)
    rot_box(-0.38, 0.28, 0.56, 1.35, 0.78, 0.20, C_IRON, rx=-0.18, ry=0.22, rz=0.55)
    # Corner rivets/bolts for crisp close-up detail
    for px, py in [(-0.8, -0.5), (0.8, 0.45), (-0.7, 0.55)]:
        Z(px, py, 0.24, 0.18, 0.12, C_BRASS, N=6)
    # Curved/angled steel strut sticking up for silhouette
    beam((-0.65, -0.45, 0.22), (0.88, 0.62, 1.12), 0.18, C_STEEL, N=6)
    shift_all_to_ground()
    finish()


def build_wrench():
    begin("Wrench", 109)
    # Chunky oversized open-end + box wrench (readable from 60 studs!)
    # Thick handle bar resting slightly lifted at jaw end
    rot_box(0.0, 0.0, 0.24, 2.65, 0.52, 0.34, C_STEEL, ry=0.0)
    # Red grip sleeve on middle of handle so it pops on snow
    B(0.0, 0.0, 0.26, 1.15, 0.60, 0.38, C_RED)
    # Right end: oversized U-shaped open jaw
    Z(1.45, 0.0, 0.05, 0.42, 0.66, C_STEEL, N=8)
    B(1.68, 0.44, 0.26, 0.78, 0.32, 0.42, C_STEEL)
    B(1.68, -0.44, 0.26, 0.78, 0.32, 0.42, C_STEEL)
    # Left end: chunky ring head
    ring_torus(-1.52, 0.0, 0.26, 0.44, 0.20, C_IRON, n_maj=8, n_min=5, axis="z")
    shift_all_to_ground()
    finish()


def build_lantern():
    begin("Lantern", 110)
    # Warm glowing expedition lantern with brass base, red cap, iron guard, bail handle
    Z(0.0, 0.0, 0.0, 0.38, 0.84, C_IRON, N=8, R=0.76)
    Z(0.0, 0.0, 0.36, 0.18, 0.78, C_BRASS, N=8)
    # Glowing core
    Z(0.0, 0.0, 0.52, 1.24, 0.56, C_LANTERN, N=8)
    # 4 vertical brass guard bars
    for ang in (0.78, 2.35, 3.92, 5.50):
        px, py = 0.66 * cos(ang), 0.66 * sin(ang)
        tube((px, py, 0.44), (px, py, 1.82), 0.08, C_BRASS, N=5)
    # Flared red hood + brass chimney
    Z(0.0, 0.0, 1.74, 0.44, 0.90, C_RED, N=8, R=0.40)
    Z(0.0, 0.0, 2.16, 0.30, 0.34, C_BRASS, N=8, R=0.22)
    # Arch handle
    tube((-0.62, 0.0, 2.02), (-0.52, 0.0, 2.86), 0.08, C_IRON, N=5)
    tube((0.62, 0.0, 2.02), (0.52, 0.0, 2.86), 0.08, C_IRON, N=5)
    tube((-0.52, 0.0, 2.86), (0.52, 0.0, 2.86), 0.08, C_IRON, N=5)
    shift_all_to_ground()
    finish()


def build_mail_hook_post():
    """Trackside mail crane post.
    Place post base at 17.7 studs from track centre so MailSack hangs at
    X = -3.2 (14.5 studs from track centre) and Z = 10.0 to 12.2 above rail base.
    """
    begin("MailHookPost", 201)
    # Grounded concrete/granite base block + snow collar
    B(0.0, 0.0, 0.45, 2.4, 2.4, 0.9, C_STEEL)
    B(0.0, 0.0, 0.96, 1.8, 1.8, 0.24, C_IRON)
    # Tall timber mast
    B(0.0, 0.0, 7.6, 1.05, 1.05, 13.4, C_WOOD_MED)
    # Iron strap collars along mast
    for z in (2.0, 5.5, 9.0, 12.8):
        B(0.0, 0.0, z, 1.24, 1.24, 0.42, C_IRON)
    # Track-facing horizontal crane arm (-X toward track)
    B(-1.85, 0.0, 13.6, 4.4, 0.68, 0.68, C_WOOD_DARK)
    # Diagonal knee brace from mast to arm (clear of MailSack)
    beam((-0.2, 0.0, 10.6), (-2.05, 0.0, 13.45), 0.28, C_WOOD_MED, N=6)
    # Brass hook fixture & downward catch pin at X = -3.2
    B(-3.2, 0.0, 13.48, 0.62, 0.62, 0.44, C_BRASS)
    tube((-3.2, 0.0, 13.30), (-3.2, 0.0, 12.75), 0.12, C_IRON, N=6)
    # Cross-bar amber warning band on mast so players spot it rolling fast
    B(0.0, 0.0, 10.8, 1.32, 1.32, 1.15, C_AMBER)
    B(0.0, 0.0, 11.45, 1.38, 1.38, 0.22, C_RED)
    # Top brass finial + warm marker lantern on top of post
    Z(0.0, 0.0, 14.28, 0.35, 0.62, C_IRON, N=8)
    Z(0.0, 0.0, 14.62, 0.92, 0.44, C_LANTERN, N=8)
    Z(0.0, 0.0, 15.52, 0.42, 0.72, C_RED, N=8, R=0.20)
    # Small lower counterweight / snow mound on base
    boulder(0.65, 0.55, 0.0, 0.85, 0.78, 0.58, C_SNOW, n=6)

    # Separate named hanging sack part, pivot at hook (-3.2, 0, 12.85)
    part("MailSack", m=0, p=(-3.2, 0.0, 12.85))
    # Rope loop from hook down into sack tie
    Z(-3.2, 0.0, 12.22, 0.66, 0.10, C_RED, N=6)
    # Tight red tie collar
    Z(-3.2, 0.0, 11.92, 0.30, 0.44, C_RED, N=8, R=0.44)
    # Plump tan canvas mail pouch spanning Z = 10.0 to 12.05 (exact reach height!)
    ellipsoid(-3.2, 0.0, 10.95, 0.92, 0.78, 1.02, C_CANVAS, nu=10, nv=5)
    # Bold red mail stripe band across center of sack
    Z(-3.2, 0.0, 10.72, 0.46, 0.94, C_RED, N=10, R=0.94)
    # Flared top lip
    Z(-3.2, 0.0, 12.14, 0.24, 0.42, C_CANVAS, N=8, R=0.56)
    finish()


def build_window_cracked():
    """Overlay for train side window opening (3.20 wide x 4.20 high).
    Local origin at window center (0, 0, 0); glass lies at Y = 0 facing -Y.
    """
    begin("Window_Cracked", 301)
    # Slender dark iron inner gasket border (3.24 x 4.24 outer, fits exact 3.20 x 4.20 opening)
    B(0.0, 0.0, 2.04, 3.24, 0.18, 0.16, C_IRON)
    B(0.0, 0.0, -2.04, 3.24, 0.18, 0.16, C_IRON)
    B(-1.54, 0.0, 0.0, 0.16, 0.18, 4.24, C_IRON)
    B(1.54, 0.0, 0.0, 0.16, 0.18, 4.24, C_IRON)
    # Translucent cool glass pane
    B(0.0, 0.0, 0.0, 3.04, 0.08, 4.04, C_GLASS)
    # Crisp 3D crack lines radiating from upper-right impact point (0.55, -0.06, 0.65)
    imp = (0.55, -0.06, 0.65)
    rays = [
        (-1.45, -0.06, 1.85),
        (-1.48, -0.06, -0.15),
        (-0.35, -0.06, -1.92),
        (1.48, -0.06, -0.95),
        (1.46, -0.06, 1.92),
        (0.12, -0.06, 1.98),
    ]
    for r in rays:
        beam(imp, r, 0.055, C_SNOW, N=4)
    # Secondary jagged ring cracks near impact
    beam((-0.18, -0.06, 1.10), (-0.30, -0.06, 0.35), 0.045, C_SNOW, N=4)
    beam((0.20, -0.06, -0.22), (1.02, -0.06, -0.10), 0.045, C_SNOW, N=4)
    beam((0.95, -0.06, 1.25), (0.30, -0.06, 1.42), 0.045, C_SNOW, N=4)
    # Frost triangles clinging to lower corners
    poly_prism([(-1.48, -1.96), (-0.52, -1.96), (-1.48, -0.95)], -0.07, 0.07, C_ICE, plane="xz")
    poly_prism([(1.48, -1.96), (0.72, -1.96), (1.48, -1.18)], -0.07, 0.07, C_ICE, plane="xz")
    poly_prism([(-1.48, 1.96), (-0.82, 1.96), (-1.48, 1.32)], -0.07, 0.07, C_ICE, plane="xz")
    finish()


if __name__ == "__main__":
    build_coal_lump()
    build_firewood_bundle()
    build_log()
    build_coal_sack_small()
    build_food_can()
    build_soup_pot()
    build_bread_loaf()
    build_scrap_metal()
    build_wrench()
    build_lantern()
    build_mail_hook_post()
    build_window_cracked()
