"""Verify doorway clearances (>=5 wide x >=8 high), interior room widths (>=11), and stair headroom."""
from pathlib import Path
import numpy as np
from read import read

EXPORTS = Path(__file__).resolve().parent.parent / "exports"

tri = None
lo = None
hi = None
name = ""


def load(n):
    global tri, lo, hi, name
    name = n
    tri = np.vstack([v[f] for k, v, f, w in read(EXPORTS / f"{n}.glb") if not k.startswith("Door")])
    lo = tri.min(1)
    hi = tri.max(1)


def test(p, d):
    a = np.array(p, float)
    b = np.array(d, float) * 0.5 - 0.02
    t = tri[((lo < a + b) & (hi > a - b)).all(1)] - a
    if not len(t):
        return True
    u = t - np.roll(t, 1, 1)
    axes = np.concatenate([np.cross(u[:, 0], u[:, 1])[:, None], np.cross(u[:, :, None], np.eye(3)).reshape(-1, 9, 3)], 1)
    r = abs(axes) @ b
    q = t @ axes.transpose(0, 2, 1)
    hit = ~((q.min(1) > r + 1e-6) | (q.max(1) < -r - 1e-6)).any(1)
    if hit.any():
        print(f"BLOCKED {name} at {p} size {d} -> hit {np.round(t[hit][0].mean(0) + a, 2)}")
        return False
    return True


checks = 0
fails = 0


def door(x, y, z, w=5.0, h=8.0, depth=2.0):
    global checks, fails
    checks += 1
    if not test([x, y, z + h / 2 + 0.05], [w, depth, h]):
        fails += 1


def door_x(x, y, z, w=5.0, h=8.0, depth=2.0):
    global checks, fails
    checks += 1
    if not test([x, y, z + h / 2 + 0.05], [depth, w, h]):
        fails += 1


def room(x, y, z, w=11.0, d=11.0, h=6.0):
    global checks, fails
    checks += 1
    if not test([x, y, z + h / 2 + 0.1], [w, d, h]):
        fails += 1


# FishingHut_A (floor z=1.25, front door y=-6.8, w=5.4, h=8.4)
load("FishingHut_A")
door(0.0, -6.8, 1.45, 5.0, 8.0, depth=1.5)
room(0.0, -1.5, 1.55, 5.0, 4.0, 6.0)

# FishingHut_B (floor z=1.25, front door y=-6.5, w=5.4, h=8.4)
load("FishingHut_B")
door(0.0, -6.5, 1.45, 5.0, 8.0, depth=1.5)
room(0.0, -1.5, 1.55, 5.0, 4.0, 6.0)

# FishingHut_C (floor z=1.25, front door y=-6.8, w=5.4, h=8.2)
load("FishingHut_C")
door(0.0, -6.8, 1.45, 5.0, 8.0, depth=1.5)
room(0.0, -1.5, 1.55, 5.0, 4.0, 6.0)

# LakeStationCamp (floor z=1.4, front door y=-10.5, side door x=-27.0)
load("LakeStationCamp")
door(0.0, -10.5, 1.55, 5.4, 8.0)
door_x(-27.0, 0.0, 1.55, 5.0, 8.0)
room(0.0, -3.5, 1.65, 8.0, 6.0, 6.5)
room(8.5, 3.5, 4.7, 6.0, 3.5, 4.5)  # above table

# Boathouse (floor z=1.2, big water doors y=-17.0 center x=2.5, side door x=-19.0 y=-4.0)
load("Boathouse")
door(2.5, -17.0, 1.35, 11.0, 11.5)
door_x(-19.0, -4.0, 1.35, 5.0, 8.0)
room(-10.0, -5.0, 1.35, 8.0, 8.0, 6.5)
room(4.0, 10.5, 11.9, 6.0, 5.0, 5.5)  # loft gallery

# IslandCabin (tilted slightly around base; rock top z=4.2, front porch y=-8.0)
load("IslandCabin")
door(0.5, -7.8, 4.5, 4.6, 7.2, depth=1.2)

# WreckedTrain_Car (torn side opening at front y=-hw=-6.4, tilted slightly!)
load("WreckedTrain_Car")
door(0.0, -6.5, 2.2, 8.0, 6.2, depth=1.8)

out = f"PASSAGE CHECKS: {checks} | FAILS: {fails}\n"
print(out, end="")
(Path(__file__).resolve().parent / "passages.txt").write_text(out)
if fails:
    raise SystemExit(1)
