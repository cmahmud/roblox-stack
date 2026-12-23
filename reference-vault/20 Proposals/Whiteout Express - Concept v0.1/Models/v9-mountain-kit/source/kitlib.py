"""Shared geometry & glTF exporter library for v9-mountain-kit (Zone 4: Mountain Pass)."""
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

# Clear track envelope required across Zone 4 rail structures:
TRACK_W = 28.0
TRACK_H = 26.0

MAT_NAMES = ["Mountain", "Glass", "GlassWarm", "Lantern", "FlameOrange", "FlameGold", "Ice"]

C_GLACIER_DARK = 0
C_ASHLAR = 1
C_TIMBER_LIGHT = 2
C_SIGNAL_AMBER = 3
C_BRASS = 4
C_STEEL = 5
C_IRON = 6
C_SNOW = 7
C_TIMBER_MED = 8
C_TIMBER_DARK = 9
C_RED_FLAG = 10
C_GRANITE = 11
C_ICE_BLUE = 12
C_OFFWHITE = 13
C_SLATE_ROOF = 14
C_GRANITE_DARK = 15

C_GLASS = 16
C_GLASS_WARM = 17
C_LANTERN = 18
C_FLAME_O = 19
C_FLAME_G = 20
C_ICE = 21

rng = random.Random(4040)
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
        if np.ptp(q[:, 1]) > np.ptp(q[:, 0]) * 1.3 and c in (2, 8, 9):
            q = q[:, ::-1]
        span = np.maximum(0.0001, np.ptp(q, axis=0))
        if c in (1, 14):
            # Keep horizontal masonry/slate courses proportional across wide and narrow blocks
            uv = np.zeros_like(q)
            uv[:, 0] = (q[:, 0] - q[:, 0].min()) / max(0.0001, span[0]) * max(0.35, min(1.0, span[0] / max(span[0], 10.0)))
            uv[:, 1] = (q[:, 1] - q[:, 1].min()) / max(0.0001, span[1]) * max(0.35, min(1.0, span[1] / max(span[1], 10.0)))
        else:
            uv = (q - q.min(0)) / span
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
    R = rot_matrix(rx, ry, rz)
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
        face(pts, c, q[i] + q[i - 1])


def Z(x, y, z, h, r, c, N=8, R=None):
    tube((x, y, z), (x, y, z + h), r, c, N, R)


def beam(a, b, r, c, N=6):
    tube(a, b, r, c, N)


def boulder(x, y, z, rx, ry, rz, c=C_GRANITE, rng_loc=None, snow_cap=False, n=7):
    """Chunky faceted low-poly rock/cliff mass with guaranteed outward fan-triangulated caps."""
    r = rng_loc or random.Random(1)
    bot, mid, top = [], [], []
    for i in range(n):
        a = i * 2 * pi / n + r.uniform(-0.18, 0.18)
        s0 = r.uniform(0.82, 1.18)
        s1 = r.uniform(0.88, 1.24)
        s2 = r.uniform(0.45, 0.78)
        bot.append((x + rx * s0 * cos(a), y + ry * s0 * sin(a), z))
        mid.append((x + rx * s1 * cos(a), y + ry * s1 * sin(a), z + rz * r.uniform(0.42, 0.66)))
        top.append((x + rx * s2 * cos(a), y + ry * s2 * sin(a), z + rz * r.uniform(0.86, 1.08)))
    cxb, cyb, czb = sum(p[0] for p in bot) / n, sum(p[1] for p in bot) / n, sum(p[2] for p in bot) / n
    cxt, cyt, czt = sum(p[0] for p in top) / n, sum(p[1] for p in top) / n, sum(p[2] for p in top) / n
    for i in range(n):
        j = (i + 1) % n
        face([bot[i], bot[j], mid[j], mid[i]], c)
        face([mid[i], mid[j], top[j], top[i]], C_SNOW if (snow_cap and r.random() < 0.35) else c)
        face([bot[j], bot[i], (cxb, cyb, czb)], c, [0, 0, -1])
        face([top[i], top[j], (cxt, cyt, czt)], C_SNOW if snow_cap else c, [0, 0, 1])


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
    Z(x, y, z, 0.22 * s, 0.68 * s, C_IRON, 8)
    Z(x, y, z + 1.42 * s, 0.56 * s, 0.86 * s, C_IRON, 8, 0.26 * s)
    Z(x, y, z + 1.98 * s, 0.26 * s, 0.14 * s, C_BRASS, 6)
    for side in S:
        Z(x + side * 0.54 * s, y, z + 0.2 * s, 1.24 * s, 0.068 * s, C_BRASS, 5)
    part("Glow" if lit else "Glass")
    Z(x, y, z + 0.19 * s, 1.25 * s, 0.52 * s, C_LANTERN if lit else C_GLASS, 8)
    obj(prev, P[prev], old)


def wall_bracket_lamp(x, y, z, face_dir=-1, scale=0.84, lit=True):
    B(x, y + face_dir * 0.20, z + 0.15, 0.44, 1.35, 0.92, C_IRON)
    B(x, y + face_dir * 1.15, z + 0.15, 0.34, 1.35, 0.28, C_TIMBER_DARK)
    top_cap = z - 1.35 * scale + 1.98 * scale
    Z(x, y + face_dir * 1.5, top_cap - 0.1, max(0.35, z + 0.25 - top_cap + 0.1), 0.10, C_IRON, 6)
    lantern(x, y + face_dir * 1.5, z - 1.35 * scale, scale=scale, lit=lit)


def post(x, y, z, h, c=C_TIMBER_DARK, w=1.0):
    B(x, y, z + h / 2, w, w, h, c)
    for t in [min(0.55, h * 0.12), max(h - 0.55, h * 0.85)]:
        B(x, y, z + t, w * 1.18, w * 1.18, 0.48, C_IRON)


def corner_trim(x, y, z, h, c1=C_ASHLAR, c2=C_TIMBER_DARK):
    B(x, y, z + 0.7, 1.55, 1.55, 1.4, c1)
    B(x, y, z + 1.45, 1.65, 1.65, 0.18, C_BRASS)
    B(x, y, z + 1.5 + (h - 1.5) / 2, 1.25, 1.25, h - 1.5, c2)


def icicle_row(x0, y0, x1, y1, z, count=8, min_len=0.8, max_len=2.5, r_base=0.16):
    for i in range(count):
        t = max(0.05, min(0.95, (i + 0.35 + rng.uniform(-0.16, 0.16)) / count))
        x = x0 + (x1 - x0) * t
        y = y0 + (y1 - y0) * t
        Z(x, y, z + 0.06, -rng.uniform(min_len, max_len), r_base * rng.uniform(0.75, 1.25), C_ICE, 5, 0)


def window_frame(x, y, z, w, h, axis="y", face_dir=-1, warm=True, trim_c=C_TIMBER_DARK, sill_c=C_BRASS):
    prev, old = key, mat
    gc = C_GLASS_WARM if warm else C_GLASS
    gn = "GlassWarm" if warm else "Glass"
    if axis == "y":
        part(gn)
        B(x, y, z, w - 0.1, 0.14, h - 0.1, gc)
        obj(prev, P[prev], old)
        for s in S:
            B(x + s * (w / 2 + 0.12), y, z, 0.56, 1.0, h + 1.25, trim_c)
            B(x, y, z + s * (h / 2 + 0.38), w + 1.28, 1.12, 0.92, trim_c)
        B(x, y + face_dir * 0.44, z - h / 2 - 0.06, w + 1.05, 0.94, 0.34, C_ASHLAR)
        B(x, y + face_dir * 0.58, z - h / 2 + 0.18, w + 0.85, 0.56, 0.18, C_SNOW, 0.05)
        B(x, y, z, 0.22, 0.42, h, sill_c)
        B(x, y, z, w, 0.42, 0.20, sill_c)
    else:
        part(gn)
        B(x, y, z, 0.14, w - 0.1, h - 0.1, gc)
        obj(prev, P[prev], old)
        for s in S:
            B(x, y + s * (w / 2 + 0.12), z, 1.0, 0.56, h + 1.25, trim_c)
            B(x, y, z + s * (h / 2 + 0.38), 1.12, w + 1.28, 0.92, trim_c)
        B(x + face_dir * 0.44, y, z - h / 2 - 0.06, 0.94, w + 1.05, 0.34, C_ASHLAR)
        B(x + face_dir * 0.58, y, z - h / 2 + 0.18, 0.56, w + 0.85, 0.18, C_SNOW, 0.05)
        B(x, y, z, 0.42, 0.22, h, sill_c)
        B(x, y, z, 0.42, w, 0.20, sill_c)


def _split_wall_cells(u0, u1, z0, z1, openings):
    """Exact 2D partition of one horizontal plank band [u0,u1] x [z0,z1] around openings.
    Guarantees zero holes above/below window headers and doors for ANY plank height."""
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


def plank_wall_y(x, y, z, w, h, c=C_TIMBER_MED, thick=0.82, door_w=0.0, door_h=8.6, door_x=0.0, windows=(), n_planks=None, face_dir=-1, warm=True, trim_c=C_TIMBER_DARK):
    if n_planks is None:
        n_planks = max(3, int(round(h / 4.2))) if c == C_ASHLAR else (max(4, int(round(h / 2.2))) if c == C_STEEL else max(6, int(round(h / 1.25))))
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
        jitter = 0.0 if c in (C_ASHLAR, C_STEEL, C_OFFWHITE) else rng.uniform(-0.035, 0.035)
        for xa, xb, za, zb in _split_wall_cells(x0, x1, z0, z1, openings):
            B((xa + xb) / 2.0, y + jitter, (za + zb) / 2.0, xb - xa + 0.01, thick + abs(jitter) * 0.4, zb - za + 0.025, c)
    if door_w > 0:
        dx = x + door_x
        B(dx, y, z + door_h + 0.38, door_w + 1.2, thick + 0.42, 0.78, trim_c)
        for s in S:
            B(dx + s * (door_w / 2 + 0.25), y, z + door_h / 2, 0.56, thick + 0.36, door_h + 0.06, C_TIMBER_LIGHT)
    for win in windows:
        wx, wz, ww, wh = win[:4]
        wm = win[4] if len(win) > 4 else warm
        window_frame(wx, y, wz, ww, wh, axis="y", face_dir=face_dir, warm=wm, trim_c=trim_c)


def plank_wall_x(x, y, z, w, h, c=C_TIMBER_MED, thick=0.82, door_w=0.0, door_h=8.6, door_y=0.0, windows=(), n_planks=None, face_dir=1, warm=True, trim_c=C_TIMBER_DARK):
    if n_planks is None:
        n_planks = max(3, int(round(h / 4.2))) if c == C_ASHLAR else (max(4, int(round(h / 2.2))) if c == C_STEEL else max(6, int(round(h / 1.25))))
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
        jitter = 0.0 if c in (C_ASHLAR, C_STEEL, C_OFFWHITE) else rng.uniform(-0.035, 0.035)
        for ya, yb, za, zb in _split_wall_cells(y0, y1, z0, z1, openings):
            B(x + jitter, (ya + yb) / 2.0, (za + zb) / 2.0, thick + abs(jitter) * 0.4, yb - ya + 0.01, zb - za + 0.025, c)
    if door_w > 0:
        dy = y + door_y
        B(x, dy, z + door_h + 0.38, thick + 0.42, door_w + 1.2, 0.78, trim_c)
        for s in S:
            B(x, dy + s * (door_w / 2 + 0.25), z + door_h / 2, thick + 0.36, 0.56, door_h + 0.06, C_TIMBER_LIGHT)
    for win in windows:
        wy, wz, ww, wh = win[:4]
        wm = win[4] if len(win) > 4 else warm
        window_frame(x, wy, wz, ww, wh, axis="x", face_dir=face_dir, warm=wm, trim_c=trim_c)


def gable_fill(w, y, h, r, c, thickness=0.76):
    for side in S:
        face([[-w, y + side * thickness / 2, h], [w, y + side * thickness / 2, h], [0, y + side * thickness / 2, h + r]], c, [0, side, 0])
    for s in S:
        face([[s * w, y - thickness / 2, h], [0, y - thickness / 2, h + r], [0, y + thickness / 2, h + r], [s * w, y + thickness / 2, h]], c, [s * r, 0, w])


def snow_roof(w, d, y, h, rise, accent=C_BRASS, plank_c=C_SLATE_ROOF, icicles=True, icicle_n=10, overhang_x=1.5, overhang_y=1.45):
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
            beam((0, y + v * (L + 0.16), h + rise - 0.45), (s * W, y + v * (L + 0.16), h - 0.45), 0.12, C_BRASS)
        if icicles:
            icicle_row(s * (W - 0.2), y - L + 0.4, s * (W - 0.2), y + L - 0.4, h + 0.05, count=icicle_n)
    B(0, y, h + rise + 0.18, 0.95, 2 * L + 0.45, 0.72, accent, 0.08)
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
            wave = 0.14 * sin(i * 1.9 + j * 1.1) + 0.11 * cos(j * 2.1 - i * 0.9)
            x = u * (W + 0.42 + wave * 0.42)
            yy = y + v * (L + 0.48 + wave * 0.5)
            z = h + rise * (1 - abs(u)) + 0.98 + 0.16 * cos(i + j * 0.7) + wave * 0.42 - 0.34 * edge ** 8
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


def ridge_roof(w, d, h, r, accent=C_BRASS, plank_c=C_SLATE_ROOF, gable_c=C_TIMBER_MED, x=0.0, y=0.0, icicle_n=10):
    snow_roof(d / 2, w / 2, 0, h, r, accent=accent, plank_c=plank_c, icicle_n=icicle_n)
    turn("Roof_" + name, x, y)
    prev, old = key, mat
    part("Gable")
    for s in S:
        gable_fill(d / 2 + 0.2, s * w / 2, h - 0.55, r + 0.2, gable_c, thickness=0.76)
    turn("Gable_" + name, x, y)
    obj(prev, P[prev], old)


def stair(x, y, z, s, n, r, t, w=5.4, rails=True):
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
    steps = 1 + math.ceil(math.dist(a, b) / 5.5)
    for p in np.linspace(a, b, steps):
        Z(p[0], p[1], z, 3.35, 0.24, c_post, 6)


def table(x, y, z, w=7.0, d=4.2, h=3.1, c_top=C_TIMBER_LIGHT):
    B(x, y, z + h, w, d, 0.38, c_top, 0.06)
    for s in S:
        for t in S:
            B(x + s * (w / 2 - 0.48), y + t * (d / 2 - 0.48), z + (h - 0.19) / 2, 0.48, 0.48, h - 0.19, C_TIMBER_DARK)
    B(x, y, z + 0.9, w - 0.5, 0.32, 0.28, C_TIMBER_MED)
    for s in S:
        B(x + s * (w / 2 - 0.48), y, z + 0.9, 0.32, d - 0.5, 0.28, C_TIMBER_MED)


def bench(x, y, z, w=6.8, c_top=C_TIMBER_LIGHT, c_leg=C_TIMBER_DARK):
    B(x, y, z + 2.65, w, 2.3, 0.42, c_top, 0.06)
    for s in S:
        B(x + s * (w / 2 - 0.55), y, z + 1.25, 0.6, 2.0, 2.5, c_leg)
    B(x, y, z + 0.55, w - 0.5, 1.7, 0.24, C_TIMBER_MED)


def crate_bin(x, y, z, w=3.0, d=2.6, h=1.8, c=C_TIMBER_LIGHT):
    B(x, y, z + 0.14, w, d, 0.28, C_TIMBER_DARK)
    for s in S:
        B(x + s * (w / 2 - 0.12), y, z + h / 2, 0.24, d, h, c)
        B(x, y + s * (d / 2 - 0.12), z + h / 2, w, 0.24, h, C_TIMBER_MED)
        B(x, y + s * (d / 2 - 0.1), z + h - 0.14, w + 0.22, 0.28, 0.22, C_IRON)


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
                B(X, y, a + 0.12 + hh / 2, w * 0.16, 0.95, hh, [C_RED_FLAG, C_STEEL, C_SIGNAL_AMBER, C_GLACIER_DARK][i])


def snow_drift_blob(x, y, z, rx=3.5, ry=2.6, h=1.25):
    Z(x, y, z, h * 0.68, max(rx, ry), C_SNOW, 10, max(rx, ry) * 0.62)
    Z(x, y, z + h * 0.68, h * 0.35, max(rx, ry) * 0.62, C_SNOW, 10, max(rx, ry) * 0.18)


def arch_voussoirs(cx, cy, cz, r_inner, r_outer, depth, axis="y", segs=14, c_stone=C_ASHLAR, c_key=C_GRANITE):
    """Curved stone arch ring built from individual wedge-shaped voussoirs + proud keystone."""
    for i in range(segs):
        a0 = pi * i / segs
        a1 = pi * (i + 1) / segs
        am = 0.5 * (a0 + a1)
        is_key = (segs % 2 == 1 and i == segs // 2) or (segs % 2 == 0 and i in (segs // 2 - 1, segs // 2))
        ro = r_outer + (0.95 if is_key else (0.18 if i % 2 == 0 else -0.05))
        dp = depth + (0.55 if is_key else 0.0)
        cc = c_key if is_key else (c_stone if i % 2 == 0 else C_GRANITE_DARK)
        # Slightly narrower gap visually between voussoirs for crisp stonework
        if axis == "y":
            p0 = (cx + r_inner * cos(a0), cy - dp / 2, cz + r_inner * sin(a0))
            p1 = (cx + r_inner * cos(a1), cy - dp / 2, cz + r_inner * sin(a1))
            p2 = (cx + ro * cos(a1), cy - dp / 2, cz + ro * sin(a1))
            p3 = (cx + ro * cos(a0), cy - dp / 2, cz + ro * sin(a0))
            q0 = (p0[0], cy + dp / 2, p0[2])
            q1 = (p1[0], cy + dp / 2, p1[2])
            q2 = (p2[0], cy + dp / 2, p2[2])
            q3 = (p3[0], cy + dp / 2, p3[2])
            face([p0, p1, p2, p3], cc, [0, -1, 0])
            face([q3, q2, q1, q0], cc, [0, 1, 0])
            face([p0, q0, q1, p1], cc, [-cos(am), 0, -sin(am)])
            face([p3, p2, q2, q3], cc, [cos(am), 0, sin(am)])
            face([p0, p3, q3, q0], cc, [-sin(a0), 0, cos(a0)])
            face([p1, q1, q2, p2], cc, [sin(a1), 0, -cos(a1)])
        else:
            p0 = (cx - dp / 2, cy + r_inner * cos(a0), cz + r_inner * sin(a0))
            p1 = (cx - dp / 2, cy + r_inner * cos(a1), cz + r_inner * sin(a1))
            p2 = (cx - dp / 2, cy + ro * cos(a1), cz + ro * sin(a1))
            p3 = (cx - dp / 2, cy + ro * cos(a0), cz + ro * sin(a0))
            q0 = (cx + dp / 2, p0[1], p0[2])
            q1 = (cx + dp / 2, p1[1], p1[2])
            q2 = (cx + dp / 2, p2[1], p2[2])
            q3 = (cx + dp / 2, p3[1], p3[2])
            face([p0, p1, p2, p3], cc, [-1, 0, 0])
            face([q3, q2, q1, q0], cc, [1, 0, 0])
            face([p0, q0, q1, p1], cc, [0, -cos(am), -sin(am)])
            face([p3, p2, q2, q3], cc, [0, cos(am), sin(am)])
            face([p0, p3, q3, q0], cc, [0, -sin(a0), cos(a0)])
            face([p1, q1, q2, p2], cc, [0, sin(a1), -cos(a1)])


def woodpile(x, y, z, w=4.6, d=2.2, rows=4, c_log=C_TIMBER_MED):
    """Stacked firewood pile with snow cap."""
    r = 0.34
    for j in range(rows):
        n = max(3, int(w / (r * 2.05)) - (j % 2))
        x0 = x - (n - 1) * r * 1.02
        for i in range(n):
            tube((x0 + i * r * 2.04, y - d / 2, z + r + j * r * 1.72),
                 (x0 + i * r * 2.04, y + d / 2, z + r + j * r * 1.72), r, c_log if (i + j) % 2 == 0 else C_TIMBER_DARK, 6)
    B(x, y, z + r + rows * r * 1.65, w * 0.88, d * 0.92, 0.34, C_SNOW, 0.12)


def flag_banner(x, y, z, h=9.0, c_flag=C_RED_FLAG, dir_x=1.0, w=3.2, fh=1.9):
    """Wooden flagpole with brass finial and angled pennant."""
    Z(x, y, z, h, 0.18, C_TIMBER_DARK, 6)
    Z(x, y, z + h, 0.48, 0.28, C_BRASS, 6, 0.08)
    pts = [
        (x, y, z + h - 0.3),
        (x + dir_x * w, y - 0.25, z + h - 0.75),
        (x + dir_x * w * 0.82, y - 0.15, z + h - 0.3 - fh * 0.55),
        (x + dir_x * w, y - 0.28, z + h - 0.3 - fh + 0.15),
        (x, y, z + h - 0.3 - fh),
    ]
    for sgn in S:
        p = [(px, py + sgn * 0.06, pz) for px, py, pz in pts]
        face(p if sgn > 0 else p[::-1], c_flag, [0, sgn, 0])


def blank_sign(x, y, z, w=14.0, h=3.4, face_dir=-1):
    B(x, y, z, w, 0.6, h, C_TIMBER_DARK, 0.08)
    B(x, y + face_dir * 0.28, z, w - 0.8, 0.22, h - 0.65, C_BRASS, 0.05)
    B(x, y + face_dir * 0.38, z, w - 1.4, 0.18, h - 1.1, C_SLATE_ROOF, 0.04)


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
        p = dict(metallicFactor=0.0, roughnessFactor=0.76)
        m = dict(name=nm, pbrMetallicRoughness=p)
        if i == 0:
            j = len(g["images"])
            g["images"].append(
                dict(
                    name="Mountain",
                    mimeType="image/png",
                    bufferView=view((TEX_DIR / "Mountain.png").read_bytes()),
                )
            )
            g["textures"].append(dict(source=j))
            p["baseColorTexture"] = dict(index=j)
        elif i == 1:  # Glass
            p.update(baseColorFactor=[0.46, 0.58, 0.72, 0.40], roughnessFactor=0.28)
            m.update(alphaMode="BLEND", doubleSided=True)
        elif i == 2:  # GlassWarm
            p.update(baseColorFactor=[1.0, 0.74, 0.36, 0.34], roughnessFactor=0.14)
            m.update(emissiveFactor=[0.92, 0.42, 0.08], alphaMode="BLEND", doubleSided=True)
        elif i == 3:  # Lantern
            p.update(baseColorFactor=[1.0, 0.68, 0.22, 1.0], roughnessFactor=0.22)
            m.update(emissiveFactor=[1.0, 0.68, 0.22])
        elif i == 4:  # FlameOrange
            p.update(baseColorFactor=[0.96, 0.24, 0.03, 1.0], roughnessFactor=0.35)
            m.update(emissiveFactor=[0.96, 0.24, 0.03])
        elif i == 5:  # FlameGold
            p.update(baseColorFactor=[1.0, 0.70, 0.08, 1.0], roughnessFactor=0.35)
            m.update(emissiveFactor=[1.0, 0.70, 0.08])
        elif i == 6:  # Ice
            p.update(baseColorFactor=[0.32, 0.60, 0.86, 0.82], roughnessFactor=0.14, metallicFactor=0.05)
            m.update(alphaMode="BLEND", doubleSided=True, emissiveFactor=[0.04, 0.10, 0.18])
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
