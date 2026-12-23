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
# c in 0..15 -> Exterior.png 4x4 atlas, material index 0
# c == 16 -> Glass (mat 1)
# c == 17 -> Lantern (mat 2)
# c == 18 -> FlameOrange (mat 3)
# c == 19 -> FlameGold (mat 4)
# c == 20 -> Ice (mat 5)
# c == 21 -> Water (mat 6)
MAT_NAMES = ["Exterior", "Glass", "Lantern", "FlameOrange", "FlameGold", "Ice", "Water"]

# Atlas palette reference (from v6-forest-kit/textures/Exterior.png)
C_TEAL = 0
C_DEEP_TEAL = 1
C_WOOD_LIGHT = 2
C_CREAM = 3
C_BRASS = 4
C_SLATE = 5
C_IRON = 6
C_SNOW = 7
C_WOOD_MED = 8
C_WOOD_DARK = 9
C_RUST = 10
C_PARCHMENT = 11
C_LAKE_BLUE = 12
C_PLAID = 13
C_LOUVER = 15

C_GLASS = 16
C_LANTERN = 17
C_FLAME_O = 18
C_FLAME_G = 19
C_ICE = 20
C_WATER = 21

rng = random.Random(2026)

# Current model build state
name = ""
key = ""
mat = 0
D = {}
P = {}
kit = {}


def seed(s):
    rng.seed(s)


def begin(n, s=None):
    global name, D, P, key, mat
    if s is not None:
        rng.seed(s)
    name = n
    D = {}
    P = {}
    kit[n] = (D, P)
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


def rot_box(x, y, z, a, b, h, c, rx=0.0, ry=0.0, rz=0.0):
    """Box rotated around its center (x, y, z) by Euler angles in radians (rx, ry, rz)."""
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
            n = R @ np.eye(3)[i] * s
            face(v, c, n)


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


def slat(a, b, w, d, c):
    a = A(a, float)
    b = A(b, float)
    u = b - a
    ln = np.linalg.norm(u)
    if ln < 1e-6:
        return
    u /= ln
    ref = A([0, 1, 0]) if abs(u[1]) < 0.9 else A([1, 0, 0])
    v = np.cross(u, ref)
    v /= np.linalg.norm(v)
    q = np.cross(v, u)
    rings = [[p + v * i * d / 2 + q * j * w / 2 for i, j in [(-1, -1), (1, -1), (1, 1), (-1, 1)]] for p in (a, b)]
    for p, sign in zip(rings, (-u, u)):
        face(p, c, sign)
    for i in range(4):
        p = [rings[j][k] for j, k in [(0, i - 1), (0, i), (1, i), (1, i - 1)]]
        face(p, c, np.mean(p, 0) - (a + b) / 2)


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


def transform_all(rot_mat, offset=(0, 0, 0), nodes=None):
    """Apply a 3x3 rotation + translation to vertices/normals of current model (or named nodes)."""
    off = A(offset, float)
    targets = list(D.keys()) if nodes is None else nodes
    for nk in targets:
        if nk not in D:
            continue
        p0 = P[nk]
        for bs in D[nk].values():
            v, w = bs[0], bs[1]
            for i in range(len(v)):
                world = v[i] + p0
                nw = rot_mat @ world + off
                v[i] = nw - p0
                w[i] = rot_mat @ w[i]


def rot_matrix(rx=0.0, ry=0.0, rz=0.0):
    cx, sx = cos(rx), sin(rx)
    cy, sy = cos(ry), sin(ry)
    cz, sz = cos(rz), sin(rz)
    Rx = A([[1, 0, 0], [0, cx, -sx], [0, sx, cx]])
    Ry = A([[cy, 0, sy], [0, 1, 0], [-sy, 0, cy]])
    Rz = A([[cz, -sz, 0], [sz, cz, 0], [0, 0, 1]])
    return Rz @ Ry @ Rx


def turn(n, dx=0.0, dy=0.0):
    if n not in D:
        return
    for v, w, u, f in D[n].values():
        v[:] = [A([dx + y, dy - x, z]) for x, y, z in v]
        w[:] = [A([y, -x, z]) for x, y, z in w]


def lantern(x, y, z, scale=1.0):
    prev, old = key, mat
    s = scale
    Z(x, y, z, 0.22 * s, 0.68 * s, C_IRON, 8)
    Z(x, y, z + 1.42 * s, 0.56 * s, 0.85 * s, C_IRON, 8, 0.26 * s)
    Z(x, y, z + 1.98 * s, 0.26 * s, 0.14 * s, C_BRASS, 6)
    for side in S:
        Z(x + side * 0.54 * s, y, z + 0.2 * s, 1.24 * s, 0.068 * s, C_BRASS, 5)
    part("Glow")
    Z(x, y, z + 0.19 * s, 1.25 * s, 0.52 * s, C_LANTERN, 8)
    obj(prev, P[prev], old)


def wall_bracket_lamp(x, y, z, face_dir=-1, scale=0.85):
    """Wall-mounted lantern facing along Y (face_dir=-1 for -Y front, +1 for +Y rear)."""
    B(x, y + face_dir * 0.45, z + 0.15, 0.42, 0.65, 0.9, C_IRON)
    B(x, y + face_dir * 1.15, z + 0.15, 0.34, 1.35, 0.28, C_WOOD_DARK)
    Z(x, y + face_dir * 1.5, z - 0.15, 0.35, 0.09, C_IRON, 6)
    lantern(x, y + face_dir * 1.5, z - 1.35 * scale, scale=scale)


def post(x, y, z, h, c=C_WOOD_DARK, w=1.0):
    B(x, y, z + h / 2, w, w, h, c)
    for t in [min(0.55, h * 0.12), max(h - 0.55, h * 0.85)]:
        B(x, y, z + t, w * 1.18, w * 1.18, 0.52, C_IRON)
        B(x, y, z + t + 0.26, w * 1.24, w * 1.24, 0.1, C_BRASS)


def corner_trim(x, y, z, h, c1=C_WOOD_DARK, c2=C_WOOD_LIGHT):
    """Alternating log/timber corner quoins with slate footing."""
    B(x, y, z + 0.55, 1.45, 1.45, 1.1, C_LAKE_BLUE)
    B(x, y, z + 1.15, 1.52, 1.52, 0.16, C_SLATE)
    n_blocks = max(3, int(h // 1.7))
    bh = (h - 1.2) / n_blocks
    for i in range(n_blocks):
        w1 = 1.45 if i % 2 == 0 else 1.02
        w2 = 1.02 if i % 2 == 0 else 1.45
        B(x, y, z + 1.2 + (i + 0.5) * bh, w1, w2, bh - 0.05, c1 if i % 2 == 0 else c2)


def icicle_row(x0, y0, x1, y1, z, count=7, min_len=0.7, max_len=2.1, r_base=0.16):
    for i in range(count):
        t = (i + 0.35 + rng.uniform(-0.18, 0.18)) / count
        t = max(0.05, min(0.95, t))
        x = x0 + (x1 - x0) * t
        y = y0 + (y1 - y0) * t
        ln = rng.uniform(min_len, max_len)
        r = r_base * rng.uniform(0.75, 1.25)
        Z(x, y, z + 0.08, -ln, r, C_ICE, 5, 0)


def window_frame(x, y, z, w, h, axis="y", face_dir=-1, shutter_c=C_TEAL, with_shutters=True):
    """Framed window with thick glass (>=0.14), mullions, sill, header and optional shutters.
    Single non-overlapping header/sill/jamb depth avoids coplanar z-fighting lines."""
    prev, old = key, mat
    if axis == "y":
        part("Glass")
        B(x, y, z, w - 0.1, 0.14, h - 0.1, C_GLASS)
        obj(prev, P[prev], old)
        for s in S:
            B(x + s * (w / 2 + 0.12), y, z, 0.56, 0.98, h + 1.15, C_WOOD_DARK)
            B(x, y, z + s * (h / 2 + 0.36), w + 1.25, 1.10, 0.88, C_WOOD_LIGHT)
        # sill lip
        B(x, y + face_dir * 0.44, z - h / 2 - 0.06, w + 1.05, 0.92, 0.34, C_WOOD_DARK)
        # snow dusting on sill
        B(x, y + face_dir * 0.58, z - h / 2 + 0.18, w + 0.85, 0.58, 0.18, C_SNOW, 0.05)
        # mullions
        B(x, y, z, 0.22, 0.42, h, C_BRASS)
        B(x, y, z, w, 0.42, 0.2, C_BRASS)
        if with_shutters and shutter_c is not None:
            for s in S:
                sx = x + s * (w / 2 + 0.95)
                B(sx, y + face_dir * 0.44, z, 1.45, 0.32, h, shutter_c)
                for k in S:
                    B(sx, y + face_dir * 0.62, z + k * h * 0.32, 1.48, 0.12, 0.26, C_BRASS)
    else:
        part("Glass")
        B(x, y, z, 0.14, w - 0.1, h - 0.1, C_GLASS)
        obj(prev, P[prev], old)
        for s in S:
            B(x, y + s * (w / 2 + 0.12), z, 0.98, 0.56, h + 1.15, C_WOOD_DARK)
            B(x, y, z + s * (h / 2 + 0.36), 1.10, w + 1.25, 0.88, C_WOOD_LIGHT)
        B(x + face_dir * 0.44, y, z - h / 2 - 0.06, 0.92, w + 1.05, 0.34, C_WOOD_DARK)
        B(x + face_dir * 0.58, y, z - h / 2 + 0.18, 0.58, w + 0.85, 0.18, C_SNOW, 0.05)
        B(x, y, z, 0.42, 0.22, h, C_BRASS)
        B(x, y, z, 0.42, w, 0.2, C_BRASS)
        if with_shutters and shutter_c is not None:
            for s in S:
                sy = y + s * (w / 2 + 0.95)
                B(x + face_dir * 0.44, sy, z, 0.32, 1.45, h, shutter_c)
                for k in S:
                    B(x + face_dir * 0.62, sy, z + k * h * 0.32, 0.12, 1.48, 0.26, C_BRASS)


def snow_roof(w, d, y, h, rise, accent=C_RUST, plank_c=C_WOOD_DARK, icicles=True, icicle_n=8, overhang_x=1.4, overhang_y=1.35):
    """Pitched gable roof running along Y with timber underside, fascia, rafters, rounded snow cap & icicles."""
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
    # Chunky ridge beam
    B(0, y, h + rise + 0.18, 0.9, 2 * L + 0.5, 0.72, accent, 0.08)
    # Lofted snow blanket
    mesh = D[key][0]
    start = len(mesh[0])
    last = None
    nx, ny = 14, 16
    for j in range(ny + 1):
        v = (j - ny / 2) / (ny / 2)
        ring = []
        for i in range(nx + 1):
            u = (i - nx / 2) / (nx / 2)
            edge = max(abs(u), abs(v))
            wave = 0.14 * sin(i * 1.9 + j * 1.1) + 0.11 * cos(j * 2.1 - i * 0.9)
            x = u * (W + 0.42 + wave * 0.45)
            yy = y + v * (L + 0.48 + wave * 0.55)
            z = h + rise * (1 - abs(u)) + 0.98 + 0.16 * cos(i + j * 0.7) + wave * 0.42 - 0.34 * edge ** 8
            ring.append(A([x, yy, z]))
        if last is not None:
            for i in range(nx):
                face([last[i], last[i + 1], ring[i + 1], ring[i]], C_SNOW, [0, 0, 1])
        segs = (list(zip(ring, ring[1:])) if abs(v) == 1 else []) + ([(last[0], ring[0]), (ring[-1], last[-1])] if last is not None else [])
        for a, b in segs:
            def lip(p, k):
                px, py, pz = p
                return [px * k, y + (py - y) * k, h + rise * (1 - abs(px) / W) - 0.14 + 0.15 * sin(px * 1.5 + py * 1.2)]
            mid = [lip(p, 1.01) for p in (a, b)]
            low = [lip(p, 0.94) for p in (a, b)]
            n = (a + b) / 2 - [0, y, 0]
            n[2] = 0
            face([a, b, *mid[::-1]], C_SNOW, n)
            face(mid + low[::-1], C_SNOW, [0, 0, -1])
        last = ring
    smooth(mesh, start)
    obj(prev, P[prev], old)


def gable_fill(w, y, h, r, c, thickness=0.72):
    """Solid triangular gable wall with thickness."""
    for side in S:
        face([[-w, y + side * thickness / 2, h], [w, y + side * thickness / 2, h], [0, y + side * thickness / 2, h + r]], c, [0, side, 0])
    # Side slopes
    for s in S:
        face([[s * w, y - thickness / 2, h], [0, y - thickness / 2, h + r], [0, y + thickness / 2, h + r], [s * w, y + thickness / 2, h]], c, [s * r, 0, w])


def ridge_roof(w, d, h, r, accent=C_RUST, gable_c=C_LAKE_BLUE, x=0.0, y=0.0, icicle_n=8):
    """Roof whose ridge runs along X (rotated 90° from snow_roof)."""
    snow_roof(d / 2, w / 2, 0, h, r, accent=accent, icicle_n=icicle_n)
    turn("Roof_" + name, x, y)
    prev, old = key, mat
    part("Gable")
    for s in S:
        gable_fill(d / 2 + 0.2, s * w / 2, h - 0.55, r + 0.2, gable_c, thickness=0.72)
    turn("Gable_" + name, x, y)
    obj(prev, P[prev], old)


def plank_wall_y(x, y, z, w, h, c=C_LAKE_BLUE, thick=0.76, door_w=0.0, door_h=8.5, door_x=0.0, windows=(), n_planks=None, shutter_c=C_TEAL, face_dir=-1):
    """Horizontal plank wall centered at (x, y), bottom at z, width w along X, height h along Z.
    windows: list of (wx, wz_center, ww, wh).
    door_x: offset relative to x.
    """
    if n_planks is None:
        n_planks = max(6, int(round(h / 1.1)))
    ph = h / n_planks
    x0, x1 = x - w / 2, x + w / 2
    openings = []
    if door_w > 0:
        dx = x + door_x
        openings.append((dx - door_w / 2, dx + door_w / 2, z, z + door_h))
    for wx, wz, ww, wh in windows:
        openings.append((wx - ww / 2, wx + ww / 2, wz - wh / 2, wz + wh / 2))
    for i in range(n_planks):
        z0 = z + i * ph
        z1 = z0 + ph
        zc = (z0 + z1) / 2
        cuts = [x0, x1]
        active = []
        for ox0, ox1, oz0, oz1 in openings:
            if z1 > oz0 + 0.02 and z0 < oz1 - 0.02:
                ox0c = max(x0, min(x1, ox0))
                ox1c = max(x0, min(x1, ox1))
                active.append((ox0c, ox1c))
                cuts.extend([ox0c, ox1c])
        cuts = sorted(set(round(v, 4) for v in cuts))
        jitter = rng.uniform(-0.045, 0.045)
        for a, b in zip(cuts, cuts[1:]):
            if b - a < 0.05:
                continue
            mid = (a + b) / 2
            if any(ox0 < mid < ox1 for ox0, ox1 in active):
                continue
            B(mid, y + jitter, zc, b - a, thick + abs(jitter) * 0.6, ph + 0.015, c)
    if door_w > 0:
        dx = x + door_x
        B(dx, y, z + door_h + 0.35, door_w + 1.1, thick + 0.36, 0.72, C_WOOD_DARK)
        for s in S:
            B(dx + s * (door_w / 2 + 0.25), y, z + door_h / 2, 0.52, thick + 0.32, door_h, C_WOOD_LIGHT)
    for wx, wz, ww, wh in windows:
        window_frame(wx, y, wz, ww, wh, axis="y", face_dir=face_dir, shutter_c=shutter_c)


def plank_wall_x(x, y, z, w, h, c=C_LAKE_BLUE, thick=0.76, door_w=0.0, door_h=8.5, door_y=0.0, windows=(), n_planks=None, shutter_c=C_TEAL, face_dir=1):
    """Horizontal plank wall centered at (x, y), bottom at z, width w along Y, height h along Z."""
    if n_planks is None:
        n_planks = max(6, int(round(h / 1.1)))
    ph = h / n_planks
    y0, y1 = y - w / 2, y + w / 2
    openings = []
    if door_w > 0:
        dy = y + door_y
        openings.append((dy - door_w / 2, dy + door_w / 2, z, z + door_h))
    for wy, wz, ww, wh in windows:
        openings.append((wy - ww / 2, wy + ww / 2, wz - wh / 2, wz + wh / 2))
    for i in range(n_planks):
        z0 = z + i * ph
        z1 = z0 + ph
        zc = (z0 + z1) / 2
        cuts = [y0, y1]
        active = []
        for oy0, oy1, oz0, oz1 in openings:
            if z1 > oz0 + 0.02 and z0 < oz1 - 0.02:
                oy0c = max(y0, min(y1, oy0))
                oy1c = max(y0, min(y1, oy1))
                active.append((oy0c, oy1c))
                cuts.extend([oy0c, oy1c])
        cuts = sorted(set(round(v, 4) for v in cuts))
        jitter = rng.uniform(-0.045, 0.045)
        for a, b in zip(cuts, cuts[1:]):
            if b - a < 0.05:
                continue
            mid = (a + b) / 2
            if any(oy0 < mid < oy1 for oy0, oy1 in active):
                continue
            B(x + jitter, mid, zc, thick + abs(jitter) * 0.6, b - a, ph + 0.015, c)
    if door_w > 0:
        dy = y + door_y
        B(x, dy, z + door_h + 0.35, thick + 0.36, door_w + 1.1, 0.72, C_WOOD_DARK)
        for s in S:
            B(x, dy + s * (door_w / 2 + 0.25), z + door_h / 2, thick + 0.32, 0.52, door_h, C_WOOD_LIGHT)
    for wy, wz, ww, wh in windows:
        window_frame(x, wy, wz, ww, wh, axis="x", face_dir=face_dir, shutter_c=shutter_c)


def stair(x, y, z, s, n, r, t, w=5.5, rails=True):
    """Walkable stair flight along X starting at (x, y, z), direction s in (-1, 1)."""
    for i in range(n):
        B(x + s * t * (i + 0.5), y, z + r * (i + 1) - 0.28, t + 0.06, w, 0.56, C_WOOD_LIGHT)
    for a in S:
        Y = y + a * (w / 2 + 0.05)
        beam((x, Y, z - 0.14), (x + s * t * n, Y, z + n * r - 0.14), 0.42, C_WOOD_DARK)
        if rails:
            beam((x, Y, z + 3.05), (x + s * t * n, Y, z + n * r + 3.05), 0.19, C_WOOD_MED)
            for i in [0, n // 2, n]:
                Z(x + s * i * t, Y, z + i * r - 0.25, 3.45, 0.16, C_WOOD_DARK, 6)


def rail(a, b, z, c_post=C_WOOD_DARK, c_bar=C_WOOD_MED, snow_caps=True):
    for h in [1.0, 3.05]:
        beam((*a, z + h), (*b, z + h), 0.22, c_bar)
    steps = 1 + math.ceil(math.dist(a, b) / 5.0)
    for p in np.linspace(a, b, steps):
        Z(p[0], p[1], z, 3.35, 0.27, c_post, 6)
        if snow_caps:
            Z(p[0], p[1], z + 3.3, 0.18, 0.34, C_SNOW, 6)


def stove(x, y, z, h, pipe_r=0.58):
    """Chunky potbelly/box iron stove with glowing ember window and flue pipe."""
    B(x, y, z + 0.22, 3.4, 2.9, 0.44, C_SLATE)
    for s in S:
        for t in S:
            Z(x + s * 1.15, y + t * 0.9, z + 0.44, 0.52, 0.24, C_IRON, 6)
    B(x, y, z + 2.55, 3.1, 2.6, 3.3, C_IRON, 0.16)
    B(x, y - 1.32, z + 2.5, 2.4, 0.18, 1.85, C_BRASS)
    prev, old = key, mat
    part("Glow")
    B(x, y - 1.42, z + 2.5, 1.9, 0.14, 1.4, C_FLAME_O)
    B(x, y - 1.46, z + 2.25, 1.4, 0.12, 0.85, C_FLAME_G)
    obj(prev, P[prev], old)
    for i in range(-2, 3):
        B(x + i * 0.36, y - 1.5, z + 2.5, 0.12, 0.12, 1.65, C_IRON)
    # Flue pipe
    Z(x, y, z + 4.1, h - 4.1, pipe_r, C_IRON, 8)
    for rz in [4.5, 7.0, h - 0.8]:
        if rz < h:
            Z(x, y, z + rz, 0.28, pipe_r * 1.18, C_SLATE, 8)
    # Chimney rain cap
    Z(x, y, z + h, 0.45, pipe_r * 1.45, C_IRON, 8, pipe_r * 0.55)


def bench(x, y, z, w=6.8, c_top=C_WOOD_LIGHT, c_leg=C_WOOD_DARK):
    B(x, y, z + 2.65, w, 2.4, 0.42, c_top, 0.07)
    for s in S:
        B(x + s * (w / 2 - 0.55), y, z + 1.25, 0.62, 2.1, 2.5, c_leg)
    B(x, y, z + 0.55, w - 0.6, 1.8, 0.24, C_WOOD_MED)


def table(x, y, z, w=7.0, d=4.2, h=3.2, c_top=C_WOOD_LIGHT):
    B(x, y, z + h, w, d, 0.38, c_top, 0.06)
    for s in S:
        for t in S:
            B(x + s * (w / 2 - 0.48), y + t * (d / 2 - 0.48), z + (h - 0.19) / 2, 0.48, 0.48, h - 0.19, C_WOOD_DARK)
    B(x, y, z + 0.9, w - 0.5, 0.32, 0.28, C_WOOD_MED)
    for s in S:
        B(x + s * (w / 2 - 0.48), y, z + 0.9, 0.32, d - 0.5, 0.28, C_WOOD_MED)


def crate_bin(x, y, z, w=3.0, d=2.6, h=1.8, c=C_WOOD_MED):
    B(x, y, z + 0.14, w, d, 0.28, C_WOOD_DARK)
    for s in S:
        B(x + s * (w / 2 - 0.12), y, z + h / 2, 0.24, d, h, c)
        B(x, y + s * (d / 2 - 0.12), z + h / 2, w, 0.24, h, C_WOOD_LIGHT)
        B(x, y + s * (d / 2 - 0.1), z + h - 0.14, w + 0.22, 0.28, 0.22, C_IRON)


def barrel(x, y, z, h=3.2, r=1.15, c=C_WOOD_MED):
    Z(x, y, z, h * 0.5, r * 0.88, c, 10, r)
    Z(x, y, z + h * 0.5, h * 0.5, r, c, 10, r * 0.88)
    for f in [0.18, 0.5, 0.82]:
        Z(x, y, z + h * f - 0.1, 0.2, r * (1.03 if abs(f - 0.5) < 0.1 else 0.94), C_IRON, 10)


def shelf_rack(x, y, z, w=5.6):
    for s in S:
        B(x + s * (w / 2 - 0.18), y, z + 2.9, 0.34, 1.4, 5.8, C_WOOD_DARK)
    for j in range(3):
        a = z + 0.55 + j * 2.45
        B(x, y, a, w, 1.5, 0.24, C_WOOD_LIGHT)
        if j < 2:
            for i in range(4):
                X = x + (i - 1.5) * w * 0.2
                hh = 1.0 + 0.45 * cos(i * 1.4 + j)
                B(X, y, a + 0.12 + hh / 2, w * 0.16, 0.95, hh, [C_RUST, C_LAKE_BLUE, C_TEAL, C_BRASS, C_WOOD_MED][i + j % 2])


def cot(x, y, z, bunk=True):
    levels = [0, 1] if bunk else [0]
    for i in levels:
        a = z + 1.0 + i * 3.4
        B(x, y, a, 3.3, 6.8, 0.42, C_WOOD_DARK)
        B(x, y, a + 0.44, 3.15, 6.6, 0.52, C_CREAM, 0.12)
        B(x, y - 0.75, a + 0.74, 3.3, 4.7, 0.32, C_LAKE_BLUE if i else C_PLAID)
        B(x, y + 2.35, a + 0.88, 2.6, 1.4, 0.46, C_PARCHMENT, 0.14)
        for s in S:
            B(x + s * 1.48, y + s * 2.95, a - 0.5, 0.34, 0.34, 1.0, C_WOOD_DARK)
    if bunk:
        for s in S:
            for t in S:
                B(x + s * 1.58, y + t * 3.25, z + 3.0, 0.3, 0.3, 6.0, C_WOOD_MED)


def rope_coil(x, y, z, r=0.95, turns=3):
    for i in range(turns):
        rr = r - i * 0.16
        zz = z + 0.18 + i * 0.28
        for k in range(8):
            a0 = k * pi / 4
            a1 = (k + 1) * pi / 4
            tube((x + rr * cos(a0), y + rr * sin(a0), zz), (x + rr * cos(a1), y + rr * sin(a1), zz), 0.16, C_CREAM, 5)


def fishing_rod(x, y, z, angle=0.55, yaw=0.0, length=6.8):
    """Simple fishing rod tilted upward at angle from XY plane."""
    dx = cos(angle) * cos(yaw) * length
    dy = cos(angle) * sin(yaw) * length
    dz = sin(angle) * length
    p0 = (x, y, z)
    p1 = (x + dx * 0.65, y + dy * 0.65, z + dz * 0.72)
    p2 = (x + dx, y + dy, z + dz * 0.92)
    tube(p0, p1, 0.11, C_WOOD_MED, 6, 0.075)
    tube(p1, p2, 0.075, C_WOOD_LIGHT, 6, 0.04)
    # cork grip & reel
    tube(p0, (x + dx * 0.14, y + dy * 0.14, z + dz * 0.16), 0.16, C_CREAM, 6)
    Z(x + dx * 0.18, y + dy * 0.18, z + dz * 0.18 - 0.16, 0.32, 0.22, C_BRASS, 6)
    # taut fishing line straight down
    tube(p2, (p2[0], p2[1], 0.08), 0.025, C_SNOW, 4)


def snow_drift_blob(x, y, z, rx=3.5, ry=2.6, h=1.25):
    Z(x, y, z, h * 0.68, max(rx, ry), C_SNOW, 10, max(rx, ry) * 0.62)
    Z(x, y, z + h * 0.68, h * 0.35, max(rx, ry) * 0.62, C_SNOW, 10, max(rx, ry) * 0.18)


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
        p = dict(metallicFactor=0.0, roughnessFactor=0.72)
        m = dict(name=nm, pbrMetallicRoughness=p)
        if i == 0:
            j = len(g["images"])
            g["images"].append(
                dict(
                    name="Exterior",
                    mimeType="image/png",
                    bufferView=view((TEX_DIR / "Exterior.png").read_bytes()),
                )
            )
            g["textures"].append(dict(source=j))
            p["baseColorTexture"] = dict(index=j)
        elif i == 1:  # Glass
            p.update(baseColorFactor=[1.0, 0.78, 0.48, 0.28], roughnessFactor=0.14)
            m.update(emissiveFactor=[0.78, 0.34, 0.08], alphaMode="BLEND", doubleSided=True)
        elif i == 2:  # Lantern
            p.update(baseColorFactor=[1.0, 0.72, 0.30, 1.0], roughnessFactor=0.25)
            m.update(emissiveFactor=[1.0, 0.72, 0.28])
        elif i == 3:  # FlameOrange
            p.update(baseColorFactor=[0.92, 0.16, 0.02, 1.0], roughnessFactor=0.4)
            m.update(emissiveFactor=[0.92, 0.16, 0.02])
        elif i == 4:  # FlameGold
            p.update(baseColorFactor=[1.0, 0.68, 0.05, 1.0], roughnessFactor=0.4)
            m.update(emissiveFactor=[1.0, 0.68, 0.05])
        elif i == 5:  # Ice
            p.update(baseColorFactor=[0.56, 0.80, 0.94, 0.80], roughnessFactor=0.16, metallicFactor=0.05)
            m.update(alphaMode="BLEND", doubleSided=True, emissiveFactor=[0.06, 0.12, 0.18])
        elif i == 6:  # Water
            p.update(baseColorFactor=[0.06, 0.18, 0.28, 0.96], roughnessFactor=0.08, metallicFactor=0.1)
            m.update(alphaMode="BLEND", doubleSided=True)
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
