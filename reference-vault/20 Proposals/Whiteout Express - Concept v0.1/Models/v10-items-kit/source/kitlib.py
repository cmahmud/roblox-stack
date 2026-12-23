"""Shared geometry & glTF exporter library for v10-items-kit."""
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

MAT_NAMES = ["Items", "Glass", "GlassWarm", "Lantern", "FlameOrange", "FlameGold", "Ice", "RedGlow"]

# Atlas tile indices (4x4 Items.png)
C_COAL = 0
C_WOOD_LIGHT = 1
C_WOOD_MED = 2
C_WOOD_DARK = 3
C_RED = 4
C_AMBER = 5
C_BRASS = 6
C_STEEL = 7
C_IRON = 8
C_SNOW = 9
C_CANVAS = 10
C_FOREST = 11
C_BLUE = 12
C_ORE = 13
C_RUST = 14
C_CREAM = 15

# PBR special material indices (mapped to mat_id = c - 15)
C_GLASS = 16
C_GLASS_WARM = 17
C_LANTERN = 18
C_FLAME_O = 19
C_FLAME_G = 20
C_ICE = 21
C_RED_GLOW = 22

rng = random.Random(1010)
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
    """Create a separate named node with optional pivot p (Blender XYZ)."""
    obj(n, p, m)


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
        if np.ptp(q[:, 1]) > np.ptp(q[:, 0]) * 1.3 and c in (C_WOOD_LIGHT, C_WOOD_MED, C_WOOD_DARK):
            q = q[:, ::-1]
        span = np.maximum(0.0001, np.ptp(q, axis=0))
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


def poly_prism(pts2d, z0, z1, c, plane="xy", offset=0.0):
    """Extrude a 2D polygon into a watertight prism."""
    def to3(p, t):
        if plane == "xy":
            return A([p[0], p[1], t], float)
        if plane == "xz":
            return A([p[0], t, p[1]], float)
        return A([t, p[0], p[1]], float)

    n = len(pts2d)
    bot = [to3(p, z0 + offset) for p in pts2d]
    top = [to3(p, z1 + offset) for p in pts2d]
    cb = sum(bot, A([0.0, 0.0, 0.0])) / n
    ct = sum(top, A([0.0, 0.0, 0.0])) / n
    n_dir = {"xy": A([0, 0, 1]), "xz": A([0, 1, 0]), "yz": A([1, 0, 0])}[plane]
    for i in range(n):
        j = (i + 1) % n
        face([bot[j], bot[i], cb], c, -n_dir)
        face([top[i], top[j], ct], c, n_dir)
        mid = (bot[i] + bot[j] + top[i] + top[j]) / 4.0
        face([bot[i], bot[j], top[j], top[i]], c, mid - (cb + ct) / 2.0)


def ring_torus(cx, cy, cz, R, r, c, n_maj=10, n_min=6, axis="z"):
    """Low-poly closed torus/coil/rope ring."""
    def pt(th, ph):
        x = (R + r * cos(ph)) * cos(th)
        y = (R + r * cos(ph)) * sin(th)
        z = r * sin(ph)
        if axis == "z":
            return A([cx + x, cy + y, cz + z])
        if axis == "y":
            return A([cx + x, cy + z, cz + y])
        return A([cx + z, cy + x, cz + y])

    def ctr(th):
        if axis == "z":
            return A([cx + R * cos(th), cy + R * sin(th), cz])
        if axis == "y":
            return A([cx + R * cos(th), cy, cz + R * sin(th)])
        return A([cx, cy + R * cos(th), cz + R * sin(th)])

    for i in range(n_maj):
        th0 = 2 * pi * i / n_maj
        th1 = 2 * pi * (i + 1) / n_maj
        cm = (ctr(th0) + ctr(th1)) / 2.0
        for j in range(n_min):
            ph0 = 2 * pi * j / n_min
            ph1 = 2 * pi * (j + 1) / n_min
            p00 = pt(th0, ph0)
            p10 = pt(th1, ph0)
            p11 = pt(th1, ph1)
            p01 = pt(th0, ph1)
            mid = (p00 + p10 + p11 + p01) / 4.0
            face([p00, p10, p11, p01], c, mid - cm)


def ellipsoid(cx, cy, cz, rx, ry, rz, c, nu=8, nv=5):
    """Low-poly closed UV ellipsoid (for sacks, bread, snow lumps, bulbs)."""
    rings = []
    for iv in range(1, nv):
        ph = -pi / 2 + pi * iv / nv
        cp, sp = cos(ph), sin(ph)
        rings.append([A([cx + rx * cp * cos(2 * pi * iu / nu), cy + ry * cp * sin(2 * pi * iu / nu), cz + rz * sp]) for iu in range(nu)])
    bot = A([cx, cy, cz - rz])
    top = A([cx, cy, cz + rz])
    ctr = A([cx, cy, cz])
    for iu in range(nu):
        ju = (iu + 1) % nu
        p0, p1 = rings[0][iu], rings[0][ju]
        face([bot, p1, p0], c, (bot + p0 + p1) / 3.0 - ctr)
        q0, q1 = rings[-1][iu], rings[-1][ju]
        face([top, q0, q1], c, (top + q0 + q1) / 3.0 - ctr)
    for iv in range(len(rings) - 1):
        for iu in range(nu):
            ju = (iu + 1) % nu
            p00, p10 = rings[iv][iu], rings[iv][ju]
            p11, p01 = rings[iv + 1][ju], rings[iv + 1][iu]
            face([p00, p10, p11, p01], c, (p00 + p10 + p11 + p01) / 4.0 - ctr)


def boulder(x, y, z, rx, ry, rz, c=C_COAL, rng_loc=None, snow_cap=False, n=6):
    r = rng_loc or rng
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


def shift_all_to_ground():
    """Shift every vertex & pivot down so min Z across the whole model is exactly 0."""
    min_z = None
    for nk, bs in D.items():
        pz = P[nk][2]
        for v, w, u, f in bs.values():
            for pt in v:
                z = pt[2] + pz
                if min_z is None or z < min_z:
                    min_z = z
    if min_z is not None and abs(min_z) > 1e-6:
        for nk in P:
            P[nk][2] -= min_z


def save(out_name):
    data = bytearray()
    g = dict(
        asset=dict(version="2.0", generator="v10-items-kit/kitlib.py"),
        scene=0,
        scenes=[dict(nodes=[])],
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
                    name="Items",
                    mimeType="image/png",
                    bufferView=view((TEX_DIR / "Items.png").read_bytes()),
                )
            )
            g["textures"].append(dict(source=j))
            p["baseColorTexture"] = dict(index=j)
        elif i == 1:  # Glass
            p.update(baseColorFactor=[0.52, 0.72, 0.88, 0.44], roughnessFactor=0.22)
            m.update(alphaMode="BLEND", doubleSided=True)
        elif i == 2:  # GlassWarm
            p.update(baseColorFactor=[1.0, 0.76, 0.36, 0.38], roughnessFactor=0.14)
            m.update(emissiveFactor=[0.90, 0.42, 0.08], alphaMode="BLEND", doubleSided=True)
        elif i == 3:  # Lantern
            p.update(baseColorFactor=[1.0, 0.74, 0.24, 1.0], roughnessFactor=0.20)
            m.update(emissiveFactor=[1.0, 0.70, 0.22])
        elif i == 4:  # FlameOrange
            p.update(baseColorFactor=[0.98, 0.28, 0.05, 1.0], roughnessFactor=0.30)
            m.update(emissiveFactor=[0.98, 0.28, 0.05])
        elif i == 5:  # FlameGold
            p.update(baseColorFactor=[1.0, 0.78, 0.14, 1.0], roughnessFactor=0.30)
            m.update(emissiveFactor=[1.0, 0.76, 0.12])
        elif i == 6:  # Ice
            p.update(baseColorFactor=[0.46, 0.78, 0.96, 0.78], roughnessFactor=0.14, metallicFactor=0.05)
            m.update(alphaMode="BLEND", doubleSided=True, emissiveFactor=[0.06, 0.14, 0.24])
        elif i == 7:  # RedGlow
            p.update(baseColorFactor=[1.0, 0.16, 0.12, 1.0], roughnessFactor=0.20)
            m.update(emissiveFactor=[1.0, 0.16, 0.10])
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
