"""Shared geometry & glTF exporter library for v8-mining-kit (Zone 3: Abandoned Mining Town)."""
import json
import math
import random
import struct
from math import cos, pi, sin
from pathlib import Path
import numpy as np

A = np.array
S = (-1, 1)

BASE_DIR = Path(__file__).resolve().parent.parent
TEX_DIR = BASE_DIR / "textures"
EXPORT_DIR = BASE_DIR / "exports"
SOURCE_DIR = BASE_DIR / "source"
RENDER_DIR = BASE_DIR / "renders"

# Material mapping:
# c in 0..15 -> Mining.png 4x4 atlas (mat 0)
# c == 16 -> Glass (cold dusty broken-looking unlit glazing, mat 1)
# c == 17 -> GlassWarm (warm glowing glazing for Smelter/Outpost/few lamps, mat 2)
# c == 18 -> Lantern (warm glowing lamp glass, mat 3)
# c == 19 -> FlameOrange (mat 4)
# c == 20 -> FlameGold (mat 5)
MAT_NAMES = ["Mining", "Glass", "GlassWarm", "Lantern", "FlameOrange", "FlameGold"]

# Atlas palette (Mining.png)
C_FADED_TEAL = 0
C_SOOT_BRICK = 1
C_TIMBER_LIGHT = 2
C_FADED_YELLOW = 3
C_BRASS = 4
C_CORRUGATED = 5
C_IRON = 6
C_SNOW = 7
C_TIMBER_GREY = 8
C_TIMBER_DARK = 9
C_RUST = 10
C_STONE = 11
C_COAL = 12
C_FADED_CREAM = 13
C_ORE_BLUE = 14
C_TAR = 15

C_GLASS = 16
C_GLASS_WARM = 17
C_LANTERN = 18
C_FLAME_O = 19
C_FLAME_G = 20

rng = random.Random(3030)

name = ""
key = ""
mat = 0
D = {}
P = {}


def seed(s):
    rng.seed(s)


def begin(n, s=None):
    global name, D, P, key, mat
    if s is not None:
        rng.seed(s)
    name = n
    D = {}
    P = {}
    obj(n)


def obj(n, p=(0, 0, 0), m=0):
    global key, mat
    key = n
    P[n] = A(p, float)
    mat = m


def part(n, m=0, p=(0, 0, 0)):
    obj(f"{n}_{name}", p, m)


def _mat_id(c):
    return c - 15 if c >= 16 else mat


def face(v, c, normal=None, uv=None):
    a = A(v, float)
    if len(a) < 3:
        return
    n = np.cross(a[1] - a[0], a[2] - a[0])
    l = np.linalg.norm(n)
    if l < 1e-7:
        return
    n /= l
    if normal is not None and n @ A(normal, float) < 0:
        a = a[::-1]
        n = -n
    if uv is None:
        q = np.delete(a, np.argmax(abs(n)), axis=1)
        if (abs(n[0]) > 0.9 and n[0] < 0) or n[1] > 0.9:
            q[:, 0] *= -1
        if np.ptp(q[:, 1]) > np.ptp(q[:, 0]) * 1.3 and c in (2, 8, 9, 15):
            q = q[:, ::-1]
        uv = (q - q.min(0)) / np.maximum(0.0001, np.ptp(q, axis=0))
    if c < 16:
        u = (A([c % 4, c // 4]) + 0.018 + 0.964 * A(uv) * [1, -1] + [0, 0.964]) / 4.0
    else:
        u = A(uv, float)
    mid = _mat_id(c)
    b = D.setdefault(key, {}).setdefault(mid, [[], [], [], []])
    j = len(b[0])
    b[0].extend(a - P[key])
    b[1].extend([n] * len(a))
    b[2].extend(u)
    for i in range(1, len(a) - 1):
        b[3].extend([j, j + i, j + i + 1])


def box(x, y, z, a, b, h, c, r=0.0):
    p = A([x, y, z], float)
    d = A([a, b, h], float) / 2.0
    r = min(r, min(d) * 0.85)
    for i in range(3):
        j = (i + 1) % 3
        k = (i + 2) % 3
        for s in S:
            v = []
            for t, u in [(-1, -1), (1, -1), (1, 1), (-1, 1)]:
                q = d - r
                q[i] = d[i] * s
                q[j] *= t
                q[k] *= u
                v.append(p + q)
            face(v, c, A(v).mean(0) - p)
            if r > 0:
                for t in S:
                    v = []
                    for u, f in [(-1, j), (1, j), (1, k), (-1, k)]:
                        q = d - r
                        q[f] += r
                        q[i] *= u
                        q[j] *= s
                        q[k] *= t
                        v.append(p + q)
                    face(v, c, A(v).mean(0) - p)
    if r > 0:
        for s in S:
            for t in S:
                for u in S:
                    face([p + (d - r + e * r) * [s, t, u] for e in np.eye(3)], c, A([s, t, u]))


B = box


def rot_matrix(rx=0.0, ry=0.0, rz=0.0):
    cx, sx = cos(rx), sin(rx)
    cy, sy = cos(ry), sin(ry)
    cz, sz = cos(rz), sin(rz)
    Rx = A([[1, 0, 0], [0, cx, -sx], [0, sx, cx]])
    Ry = A([[cy, 0, sy], [0, 1, 0], [-sy, 0, cy]])
    Rz = A([[cz, -sz, 0], [sz, cz, 0], [0, 0, 1]])
    return Rz @ Ry @ Rx


def rot_box(x, y, z, a, b, h, c, rx=0.0, ry=0.0, rz=0.0):
    cx, sx = cos(rx), sin(rx)
    cy, sy = cos(ry), sin(ry)
    cz, sz = cos(rz), sin(rz)
    Rx = A([[1, 0, 0], [0, cx, -sx], [0, sx, cx]])
    Ry = A([[cy, 0, sy], [0, 1, 0], [-sy, 0, cy]])
    Rz = A([[cz, -sz, 0], [sz, cz, 0], [0, 0, 1]])
    R = Rz @ Ry @ Rx
    p = A([x, y, z], float)
    d = A([a, b, h], float) / 2.0
    for i in range(3):
        j = (i + 1) % 3
        k = (i + 2) % 3
        for s in S:
            v = []
            for t, u in [(-1, -1), (1, -1), (1, 1), (-1, 1)]:
                q = np.zeros(3)
                q[i] = d[i] * s
                q[j] = d[j] * t
                q[k] = d[k] * u
                v.append(p + R @ q)
            face(v, c, R @ np.eye(3)[i] * s)


def tube(a, b, r, c, N=8, R=None):
    a = A(a, float)
    b = A(b, float)
    w = b - a
    length = np.linalg.norm(w)
    if length < 1e-6:
        return
    w /= length
    u = np.cross(w, [0, 0, 1] if abs(w[2]) < 0.9 else [1, 0, 0])
    u /= np.linalg.norm(u)
    v = np.cross(w, u)
    q = A([u * cos(t * 2 * pi / N) + v * sin(t * 2 * pi / N) for t in range(N)])
    r2 = r if R is None else R
    l = a + r * q
    h = b + r2 * q
    if r > 1e-6:
        face(l, c, -w)
    if r2 > 1e-6:
        face(h, c, w)
    for i in range(N):
        pts = [l[i - 1], l[i], h[i]] + ([] if r2 <= 1e-6 else [h[i - 1]])
        # Explicit cylindrical horizontal UV mapping so brick courses stay horizontal on smokestacks!
        if c == C_SOOT_BRICK:
            u0, u1 = i / N, (i + 1) / N
            uvs = [(u0, 0.0), (u1, 0.0), (u1, 1.0)] + ([] if r2 <= 1e-6 else [(u0, 1.0)])
            face(pts, c, q[i] + q[i - 1], uv=uvs)
        else:
            face(pts, c, q[i] + q[i - 1])


def Z(x, y, z, h, r, c, N=8, R=None):
    tube((x, y, z), (x, y, z + h), r, c, N, R)


def beam(a, b, r, c, N=6):
    tube(a, b, r, c, N)


def smooth(b, start):
    v, w = b[:2]
    q = {}
    for a, n in zip(v[start:], w[start:]):
        k = (round(a[0], 4), round(a[1], 4), round(a[2], 4))
        q[k] = q.get(k, np.zeros(3)) + n
    for i in range(start, len(v)):
        a = v[i]
        k = (round(a[0], 4), round(a[1], 4), round(a[2], 4))
        n = q[k]
        ln = np.linalg.norm(n)
        if ln > 1e-9:
            w[i] = n / ln


def turn(n, dx=0.0, dy=0.0):
    if n not in D:
        return
    for v, w, u, f in D[n].values():
        v[:] = [A([dx + y, dy - x, z]) for x, y, z in v]
        w[:] = [A([y, -x, z]) for x, y, z in w]


def lantern(x, y, z, scale=1.0, lit=True):
    prev, old = key, mat
    s = scale
    Z(x, y, z, 0.22 * s, 0.66 * s, C_IRON, 8)
    Z(x, y, z + 1.42 * s, 0.54 * s, 0.84 * s, C_IRON, 8, 0.26 * s)
    Z(x, y, z + 1.96 * s, 0.24 * s, 0.14 * s, C_BRASS, 6)
    for side in S:
        Z(x + side * 0.52 * s, y, z + 0.2 * s, 1.24 * s, 0.068 * s, C_BRASS, 5)
    if lit:
        part("Glow")
        Z(x, y, z + 0.19 * s, 1.25 * s, 0.50 * s, C_LANTERN, 8)
    else:
        part("Glass")
        Z(x, y, z + 0.19 * s, 1.25 * s, 0.50 * s, C_GLASS, 8)
    obj(prev, P[prev], old)


def wall_bracket_lamp(x, y, z, face_dir=-1, scale=0.82, lit=True):
    B(x, y + face_dir * 0.20, z + 0.15, 0.44, 1.35, 0.92, C_IRON)
    B(x, y + face_dir * 1.15, z + 0.15, 0.34, 1.35, 0.28, C_TIMBER_DARK)
    top_cap = z - 1.35 * scale + 1.96 * scale
    Z(x, y + face_dir * 1.5, top_cap - 0.1, max(0.35, z + 0.25 - top_cap + 0.1), 0.10, C_IRON, 6)
    lantern(x, y + face_dir * 1.5, z - 1.35 * scale, scale=scale, lit=lit)


def post(x, y, z, h, c=C_TIMBER_DARK, w=1.0):
    B(x, y, z + h / 2, w, w, h, c)
    for t in [min(0.55, h * 0.12), max(h - 0.55, h * 0.85)]:
        B(x, y, z + t, w * 1.18, w * 1.18, 0.48, C_IRON)


def corner_trim(x, y, z, h, c1=C_TIMBER_DARK, c2=C_TIMBER_GREY):
    B(x, y, z + 0.6, 1.45, 1.45, 1.2, C_STONE)
    B(x, y, z + 1.25, 1.52, 1.52, 0.18, C_IRON)
    B(x, y, z + 1.2 + (h - 1.2) / 2, 1.18, 1.18, h - 1.2, c1)


def icicle_row(x0, y0, x1, y1, z, count=7, min_len=0.7, max_len=2.1, r_base=0.14):
    for i in range(count):
        t = max(0.05, min(0.95, (i + 0.35 + rng.uniform(-0.16, 0.16)) / count))
        x = x0 + (x1 - x0) * t
        y = y0 + (y1 - y0) * t
        Z(x, y, z + 0.06, -rng.uniform(min_len, max_len), r_base * rng.uniform(0.75, 1.2), C_SNOW, 5, 0)


def window_frame(x, y, z, w, h, axis="y", face_dir=-1, warm=False, boarded=False, trim_c=C_TIMBER_DARK, sill_c=C_TIMBER_LIGHT):
    """Non-overlapping framed window (glass >= 0.14 thick). Supports warm/unlit/boarded states."""
    prev, old = key, mat
    gc = C_GLASS_WARM if warm else C_GLASS
    gn = "GlassWarm" if warm else "Glass"
    if axis == "y":
        part(gn)
        B(x, y, z, w - 0.1, 0.14, h - 0.1, gc)
        obj(prev, P[prev], old)
        for s in S:
            B(x + s * (w / 2 + 0.12), y, z, 0.56, 0.98, h + 1.15, trim_c)
            B(x, y, z + s * (h / 2 + 0.36), w + 1.25, 1.10, 0.88, sill_c)
        B(x, y + face_dir * 0.44, z - h / 2 - 0.06, w + 1.05, 0.92, 0.34, C_TIMBER_DARK)
        B(x, y + face_dir * 0.58, z - h / 2 + 0.18, w + 0.85, 0.56, 0.18, C_SNOW, 0.05)
        B(x, y, z, 0.2, 0.42, h, C_IRON)
        B(x, y, z, w, 0.42, 0.18, C_IRON)
        if boarded:
            for k, ang in [(-0.18, 0.22), (0.28, -0.14)]:
                rot_box(x, y + face_dir * 0.46, z + k * h, w + 0.8, 0.22, 0.62, C_TIMBER_GREY, ry=ang)
    else:
        part(gn)
        B(x, y, z, 0.14, w - 0.1, h - 0.1, gc)
        obj(prev, P[prev], old)
        for s in S:
            B(x, y + s * (w / 2 + 0.12), z, 0.98, 0.56, h + 1.15, trim_c)
            B(x, y, z + s * (h / 2 + 0.36), 1.10, w + 1.25, 0.88, sill_c)
        B(x + face_dir * 0.44, y, z - h / 2 - 0.06, 0.92, w + 1.05, 0.34, C_TIMBER_DARK)
        B(x + face_dir * 0.58, y, z - h / 2 + 0.18, 0.56, w + 0.85, 0.18, C_SNOW, 0.05)
        B(x, y, z, 0.42, 0.2, h, C_IRON)
        B(x, y, z, 0.42, w, 0.18, C_IRON)
        if boarded:
            for k, ang in [(-0.18, 0.22), (0.28, -0.14)]:
                rot_box(x + face_dir * 0.46, y, z + k * h, 0.22, w + 0.8, 0.62, C_TIMBER_GREY, rx=ang)


def _split_wall_cells(u0, u1, z0, z1, openings):
    zcuts = [z0, z1]
    for ou0, ou1, oz0, oz1 in openings:
        if z1 > oz0 + 1e-4 and z0 < oz1 - 1e-4:
            if z0 < oz0 < z1:
                zcuts.append(oz0)
            if z0 < oz1 < z1:
                zcuts.append(oz1)
    zcuts = sorted(set(round(v, 4) for v in zcuts))
    cells = []
    for za, zb in zip(zcuts, zcuts[1:]):
        if zb - za < 0.02:
            continue
        zm = (za + zb) / 2.0
        ucuts = [u0, u1]
        active = []
        for ou0, ou1, oz0, oz1 in openings:
            if oz0 < zm < oz1:
                oc0 = max(u0, min(u1, ou0))
                oc1 = max(u0, min(u1, ou1))
                if oc1 - oc0 > 0.02:
                    active.append((oc0, oc1))
                    ucuts.extend([oc0, oc1])
        ucuts = sorted(set(round(v, 4) for v in ucuts))
        for ua, ub in zip(ucuts, ucuts[1:]):
            if ub - ua < 0.02:
                continue
            um = (ua + ub) / 2.0
            if any(oc0 < um < oc1 for oc0, oc1 in active):
                continue
            cells.append((ua, ub, za, zb))
    return cells


def plank_wall_y(x, y, z, w, h, c=C_TIMBER_GREY, thick=0.76, door_w=0.0, door_h=8.5, door_x=0.0, windows=(), n_planks=None, face_dir=-1, warm=False):
    if n_planks is None:
        n_planks = max(2, int(round(h / 6.0))) if c == C_SOOT_BRICK else max(6, int(round(h / 1.15)))
    ph = h / n_planks
    x0, x1 = x - w / 2, x + w / 2
    openings = []
    if door_w > 0:
        dx = x + door_x
        openings.append((dx - door_w / 2, dx + door_w / 2, z, z + door_h))
    for win in windows:
        wx, wz, ww, wh = win[:4]
        openings.append((wx - ww / 2, wx + ww / 2, wz - wh / 2, wz + wh / 2))
    for i in range(n_planks):
        z0, z1 = z + i * ph, z + (i + 1) * ph
        jitter = 0.0 if c == C_SOOT_BRICK else rng.uniform(-0.04, 0.04)
        for a, b, za, zb in _split_wall_cells(x0, x1, z0, z1, openings):
            if c == C_SOOT_BRICK and (b - a) > 8.5:
                nc = max(2, int(round((b - a) / 6.5)))
                cw = (b - a) / nc
                for ci in range(nc):
                    B(a + (ci + 0.5) * cw, y, (za + zb) / 2.0, cw + 0.01, thick, zb - za + 0.02, c)
            else:
                B((a + b) / 2.0, y + jitter, (za + zb) / 2.0, b - a + 0.01, thick + abs(jitter) * 0.5, zb - za + 0.02, c)
    if door_w > 0:
        dx = x + door_x
        B(dx, y, z + door_h + 0.35, door_w + 1.1, thick + 0.36, 0.72, C_TIMBER_DARK)
        for s in S:
            B(dx + s * (door_w / 2 + 0.25), y, z + door_h / 2, 0.52, thick + 0.32, door_h, C_TIMBER_LIGHT)
    for win in windows:
        wx, wz, ww, wh = win[:4]
        boarded = win[4] if len(win) > 4 else False
        wm = win[5] if len(win) > 5 else warm
        window_frame(wx, y, wz, ww, wh, axis="y", face_dir=face_dir, warm=wm, boarded=boarded)


def plank_wall_x(x, y, z, w, h, c=C_TIMBER_GREY, thick=0.76, door_w=0.0, door_h=8.5, door_y=0.0, windows=(), n_planks=None, face_dir=1, warm=False):
    if n_planks is None:
        n_planks = max(2, int(round(h / 6.0))) if c == C_SOOT_BRICK else max(6, int(round(h / 1.15)))
    ph = h / n_planks
    y0, y1 = y - w / 2, y + w / 2
    openings = []
    if door_w > 0:
        dy = y + door_y
        openings.append((dy - door_w / 2, dy + door_w / 2, z, z + door_h))
    for win in windows:
        wy, wz, ww, wh = win[:4]
        openings.append((wy - ww / 2, wy + ww / 2, wz - wh / 2, wz + wh / 2))
    for i in range(n_planks):
        z0, z1 = z + i * ph, z + (i + 1) * ph
        jitter = 0.0 if c == C_SOOT_BRICK else rng.uniform(-0.04, 0.04)
        for a, b, za, zb in _split_wall_cells(y0, y1, z0, z1, openings):
            B(x + jitter, (a + b) / 2.0, (za + zb) / 2.0, thick + abs(jitter) * 0.5, b - a + 0.01, zb - za + 0.02, c)
    if door_w > 0:
        dy = y + door_y
        B(x, dy, z + door_h + 0.35, thick + 0.36, door_w + 1.1, 0.72, C_TIMBER_DARK)
        for s in S:
            B(x, dy + s * (door_w / 2 + 0.25), z + door_h / 2, thick + 0.32, 0.52, door_h, C_TIMBER_LIGHT)
    for win in windows:
        wy, wz, ww, wh = win[:4]
        boarded = win[4] if len(win) > 4 else False
        wm = win[5] if len(win) > 5 else warm
        window_frame(x, wy, wz, ww, wh, axis="x", face_dir=face_dir, warm=wm, boarded=boarded)


def gable_fill(w, y, h, r, c, thickness=0.72):
    for side in S:
        face([[-w, y + side * thickness / 2, h], [w, y + side * thickness / 2, h], [0, y + side * thickness / 2, h + r]], c, [0, side, 0])
    for s in S:
        face([[s * w, y - thickness / 2, h], [0, y - thickness / 2, h + r], [0, y + thickness / 2, h + r], [s * w, y + thickness / 2, h]], c, [s * r, 0, w])


def snow_roof(w, d, y, h, rise, accent=C_RUST, plank_c=C_CORRUGATED, icicles=True, icicle_n=8, overhang_x=1.4, overhang_y=1.35):
    prev, old = key, mat
    part("Roof")
    W = w + overhang_x
    L = d + overhang_y
    for s in S:
        for a, b, c in [(-L, L, plank_c), (-L - 0.16, -L, accent), (L, L + 0.16, accent)]:
            def pt(x, v, k):
                return [s * x, y + v, h + rise * (1 - x / W) + k]
            for zoff in [-0.66, 0.06]:
                face([pt(x, v, zoff) for x, v in [(0, a), (W, a), (W, b), (0, b)]], c, [0, 0, zoff])
            for v in [a, b]:
                face([pt(x, v, zoff) for x, zoff in [(0, -0.66), (W, -0.66), (W, 0.06), (0, 0.06)]], c, [0, v - (a + b) / 2, 0])
            face([pt(W, v, zoff) for v, zoff in [(a, -0.66), (b, -0.66), (b, 0.06), (a, 0.06)]], c, [s, 0, 0])
        for v in S:
            beam((0, y + v * (L + 0.16), h + rise - 0.45), (s * W, y + v * (L + 0.16), h - 0.45), 0.12, C_IRON)
        if icicles:
            icicle_row(s * (W - 0.2), y - L + 0.4, s * (W - 0.2), y + L - 0.4, h + 0.05, count=icicle_n)
    B(0, y, h + rise + 0.16, 0.9, 2 * L + 0.4, 0.68, accent, 0.08)
    mesh = D[key][0]
    start = len(mesh[0])
    last = None
    nx, ny = 12, 14
    for j in range(ny + 1):
        v = (j - ny / 2) / (ny / 2)
        ring = []
        for i in range(nx + 1):
            u = (i - nx / 2) / (nx / 2)
            edge = max(abs(u), abs(v))
            wave = 0.14 * sin(i * 1.9 + j * 1.1) + 0.10 * cos(j * 2.1 - i * 0.9)
            x = u * (W + 0.40 + wave * 0.4)
            yy = y + v * (L + 0.46 + wave * 0.5)
            z = h + rise * (1 - abs(u)) + 0.94 + 0.15 * cos(i + j * 0.7) + wave * 0.4 - 0.34 * edge ** 8
            ring.append(A([x, yy, z]))
        if last is not None:
            for i in range(nx):
                face([last[i], last[i + 1], ring[i + 1], ring[i]], C_SNOW, [0, 0, 1])
        segs = (list(zip(ring, ring[1:])) if abs(v) == 1 else []) + ([(last[0], ring[0]), (ring[-1], last[-1])] if last is not None else [])
        for a, b in segs:
            def lip(p, k):
                px, py, pz = p
                return [px * k, y + (py - y) * k, h + rise * (1 - abs(px) / W) - 0.14 + 0.14 * sin(px * 1.5 + py * 1.2)]
            mid = [lip(p, 1.01) for p in (a, b)]
            low = [lip(p, 0.94) for p in (a, b)]
            n = (a + b) / 2 - [0, y, 0]
            n[2] = 0
            face([a, b, *mid[::-1]], C_SNOW, n)
            face(mid + low[::-1], C_SNOW, [0, 0, -1])
        last = ring
    smooth(mesh, start)
    obj(prev, P[prev], old)


def ridge_roof(w, d, h, r, accent=C_RUST, plank_c=C_CORRUGATED, gable_c=C_TIMBER_GREY, x=0.0, y=0.0, icicle_n=8):
    snow_roof(d / 2, w / 2, 0, h, r, accent=accent, plank_c=plank_c, icicle_n=icicle_n)
    turn("Roof_" + name, x, y)
    prev, old = key, mat
    part("Gable")
    for s in S:
        gable_fill(d / 2 + 0.2, s * w / 2, h - 0.55, r + 0.2, gable_c, thickness=0.72)
    turn("Gable_" + name, x, y)
    obj(prev, P[prev], old)


def stair(x, y, z, s, n, r, t, w=5.2, rails=True):
    for i in range(n):
        B(x + s * t * (i + 0.5), y, z + r * (i + 1) - 0.28, t + 0.06, w, 0.56, C_TIMBER_LIGHT)
    for a in S:
        Y = y + a * (w / 2 + 0.05)
        beam((x, Y, z - 0.14), (x + s * t * n, Y, z + n * r - 0.14), 0.42, C_TIMBER_DARK)
        if rails:
            beam((x, Y, z + 3.05), (x + s * t * n, Y, z + n * r + 3.05), 0.18, C_IRON)
            for i in [0, n // 2, n]:
                Z(x + s * i * t, Y, z + i * r - 0.25, 3.45, 0.16, C_TIMBER_DARK, 6)


def rail(a, b, z, c_post=C_TIMBER_DARK, c_bar=C_IRON):
    for h in [1.0, 3.05]:
        beam((*a, z + h), (*b, z + h), 0.2, c_bar)
    steps = 1 + math.ceil(math.dist(a, b) / 5.0)
    for p in np.linspace(a, b, steps):
        Z(p[0], p[1], z, 3.35, 0.24, c_post, 6)


def barrel(x, y, z, h=3.2, r=1.15, c=C_TIMBER_GREY):
    Z(x, y, z, h * 0.5, r * 0.88, c, 10, r)
    Z(x, y, z + h * 0.5, h * 0.5, r, c, 10, r * 0.88)
    for f in [0.18, 0.5, 0.82]:
        Z(x, y, z + h * f - 0.1, 0.2, r * (1.03 if abs(f - 0.5) < 0.1 else 0.94), C_IRON, 10)


def crate_bin(x, y, z, w=3.0, d=2.6, h=1.8, c=C_TIMBER_LIGHT):
    B(x, y, z + 0.14, w, d, 0.28, C_TIMBER_DARK)
    for s in S:
        B(x + s * (w / 2 - 0.12), y, z + h / 2, 0.24, d, h, c)
        B(x, y + s * (d / 2 - 0.12), z + h / 2, w, 0.24, h, C_TIMBER_GREY)
        B(x, y + s * (d / 2 - 0.1), z + h - 0.14, w + 0.22, 0.28, 0.22, C_IRON)


def bench(x, y, z, w=6.8, c_top=C_TIMBER_LIGHT, c_leg=C_TIMBER_DARK):
    B(x, y, z + 2.65, w, 2.3, 0.42, c_top, 0.06)
    for s in S:
        B(x + s * (w / 2 - 0.55), y, z + 1.25, 0.6, 2.0, 2.5, c_leg)
    B(x, y, z + 0.55, w - 0.5, 1.7, 0.24, C_TIMBER_GREY)


def table(x, y, z, w=7.0, d=4.2, h=3.1, c_top=C_TIMBER_LIGHT):
    B(x, y, z + h, w, d, 0.38, c_top, 0.06)
    for s in S:
        for t in S:
            B(x + s * (w / 2 - 0.48), y + t * (d / 2 - 0.48), z + (h - 0.19) / 2, 0.48, 0.48, h - 0.19, C_TIMBER_DARK)
    B(x, y, z + 0.9, w - 0.5, 0.32, 0.28, C_TIMBER_GREY)
    for s in S:
        B(x + s * (w / 2 - 0.48), y, z + 0.9, 0.32, d - 0.5, 0.28, C_TIMBER_GREY)


def shelf_rack(x, y, z, w=5.6):
    for s in S:
        B(x + s * (w / 2 - 0.18), y, z + 2.9, 0.34, 1.4, 5.8, C_TIMBER_DARK)
    for j in range(3):
        a = z + 0.55 + j * 2.45
        B(x, y, a, w, 1.5, 0.24, C_TIMBER_LIGHT)
        if j < 2:
            for i in range(4):
                X = x + (i - 1.5) * w * 0.2
                hh = 1.0 + 0.4 * cos(i * 1.4 + j)
                B(X, y, a + 0.12 + hh / 2, w * 0.16, 0.95, hh, [C_RUST, C_IRON, C_FADED_YELLOW, C_FADED_TEAL][i])


def snow_drift_blob(x, y, z, rx=3.5, ry=2.6, h=1.25):
    Z(x, y, z, h * 0.68, max(rx, ry), C_SNOW, 10, max(rx, ry) * 0.62)
    Z(x, y, z + h * 0.68, h * 0.35, max(rx, ry) * 0.62, C_SNOW, 10, max(rx, ry) * 0.18)


def blank_sign(x, y, z, w=12.0, h=3.2, face_dir=-1):
    B(x, y, z, w, 0.58, h, C_TIMBER_DARK, 0.08)
    B(x, y + face_dir * 0.28, z, w - 0.8, 0.22, h - 0.65, C_IRON, 0.05)
    B(x, y + face_dir * 0.38, z, w - 1.3, 0.18, h - 1.05, C_TIMBER_GREY, 0.04)


def rail_strip(x0, y0, x1, y1, z=0.0, gauge=4.8, n_ties=None):
    """Mine/narrow-gauge track running from (x0,y0) to (x1,y1) on ground z."""
    dx, dy = x1 - x0, y1 - y0
    ln = math.hypot(dx, dy)
    if ln < 0.1:
        return
    ux, uy = dx / ln, dy / ln
    nx, ny = -uy, ux
    if n_ties is None:
        n_ties = max(2, int(round(ln / 2.2)))
    for i in range(n_ties):
        t = (i + 0.5) / n_ties
        cx, cy = x0 + dx * t, y0 + dy * t
        rot_box(cx, cy, z + 0.18, 0.72, gauge + 2.2, 0.36, C_TIMBER_DARK, rz=math.atan2(dy, dx))
    for s in S:
        rx0, ry0 = x0 + nx * s * (gauge / 2), y0 + ny * s * (gauge / 2)
        rx1, ry1 = x1 + nx * s * (gauge / 2), y1 + ny * s * (gauge / 2)
        beam((rx0, ry0, z + 0.48), (rx1, ry1, z + 0.48), 0.2, C_IRON, 6)


def save(out_name):
    EXPORT_DIR.mkdir(parents=True, exist_ok=True)
    data = bytearray()
    g = dict(
        asset={"version": "2.0"},
        scene=0,
        scenes=[{"nodes": []}],
        nodes=[],
        meshes=[],
        materials=[],
        images=[],
        textures=[],
        bufferViews=[],
        accessors=[],
    )

    def view(b):
        i = len(data)
        data.extend(b)
        data.extend(bytes(-len(data) % 4))
        g["bufferViews"].append(dict(buffer=0, byteOffset=i, byteLength=len(b)))
        return len(g["bufferViews"]) - 1

    def acc(v, t):
        a = A(v, "<u4" if t == "SCALAR" else "<f4")
        if t == "VEC3":
            a = (a[:, [0, 2, 1]] * [1.0, 1.0, -1.0]).astype("<f4")
        g["accessors"].append(
            dict(
                bufferView=view(a.tobytes()),
                componentType=5125 if t == "SCALAR" else 5126,
                count=len(a),
                type=t,
                min=np.atleast_1d(a.min(0)).tolist(),
                max=np.atleast_1d(a.max(0)).tolist(),
            )
        )
        return len(g["accessors"]) - 1

    used = sorted(set(i for bs in D.values() for i in bs))
    for i in used:
        nm = MAT_NAMES[i]
        p = dict(metallicFactor=0.0, roughnessFactor=0.78)
        m = dict(name=nm, pbrMetallicRoughness=p)
        if i == 0:
            j = len(g["images"])
            g["images"].append(
                dict(
                    name="Mining",
                    mimeType="image/png",
                    bufferView=view((TEX_DIR / "Mining.png").read_bytes()),
                )
            )
            g["textures"].append(dict(source=j))
            p["baseColorTexture"] = dict(index=j)
        elif i == 1:  # Glass (cold dusty abandoned)
            p.update(baseColorFactor=[0.46, 0.56, 0.66, 0.42], roughnessFactor=0.32)
            m.update(alphaMode="BLEND", doubleSided=True)
        elif i == 2:  # GlassWarm (raider/camp/lit rooms)
            p.update(baseColorFactor=[1.0, 0.76, 0.42, 0.34], roughnessFactor=0.14)
            m.update(emissiveFactor=[0.85, 0.40, 0.08], alphaMode="BLEND", doubleSided=True)
        elif i == 3:  # Lantern
            p.update(baseColorFactor=[1.0, 0.72, 0.28, 1.0], roughnessFactor=0.22)
            m.update(emissiveFactor=[1.0, 0.72, 0.28])
        elif i == 4:  # FlameOrange
            p.update(baseColorFactor=[0.95, 0.22, 0.03, 1.0], roughnessFactor=0.35)
            m.update(emissiveFactor=[0.95, 0.22, 0.03])
        elif i == 5:  # FlameGold
            p.update(baseColorFactor=[1.0, 0.70, 0.08, 1.0], roughnessFactor=0.35)
            m.update(emissiveFactor=[1.0, 0.70, 0.08])
        g["materials"].append(m)

    total = 0
    max_mesh = (0, "")
    for j, (nk, bs) in enumerate(D.items()):
        x, y, z = P[nk].tolist()
        g["nodes"].append(dict(name=nk, mesh=j, translation=[x, z, -y]))
        g["scenes"][0]["nodes"].append(j)
        pr = []
        mt = 0
        for i, (v, w, u, f) in bs.items():
            if not f:
                continue
            pr.append(
                dict(
                    attributes=dict(
                        POSITION=acc(v, "VEC3"),
                        NORMAL=acc(w, "VEC3"),
                        TEXCOORD_0=acc(u, "VEC2"),
                    ),
                    indices=acc(f, "SCALAR"),
                    material=used.index(i),
                )
            )
            tris = len(f) // 3
            total += tris
            mt += tris
        if mt > max_mesh[0]:
            max_mesh = (mt, nk)
        g["meshes"].append(dict(name=nk, primitives=pr))

    out_path = BASE_DIR / (out_name + ".glb")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    g["buffers"] = [dict(byteLength=len(data))]
    js = json.dumps(g).encode()
    js += b" " * (-len(js) % 4)
    out_path.write_bytes(
        struct.pack("<4sIII4s", b"glTF", 2, 28 + len(js) + len(data), len(js), b"JSON")
        + js
        + struct.pack("<I4s", len(data), b"BIN\0")
        + data
    )
    print(f"EXPORT {out_name}.glb | {total:5d} tris | max mesh {max_mesh[0]:5d} ({max_mesh[1]}) | {len(D)} nodes")
    return total


def finish():
    return save(f"exports/{name}")
