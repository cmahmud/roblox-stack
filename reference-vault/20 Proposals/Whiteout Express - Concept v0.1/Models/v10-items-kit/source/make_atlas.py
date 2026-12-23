"""Generate shared 1024x1024 4x4 atlas Items.png for v10-items-kit."""
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw

OUT = Path(__file__).resolve().parent.parent / "textures" / "Items.png"
S = 256
rng = np.random.default_rng(1010)


def noise(h, w, amp=4.0):
    return rng.normal(0, amp, (h, w, 1))


def tile_wood(base_rgb, grain_amp=12, streaks=14):
    y = np.linspace(0, 1, S)[:, None]
    x = np.linspace(0, 1, S)[None, :]
    wave = (
        np.sin(y * streaks * 3.14159 + np.sin(x * 7.0) * 0.55) * 0.55
        + np.sin(y * streaks * 6.28 + x * 3.0) * 0.25
    )
    img = np.ones((S, S, 3), float) * np.array(base_rgb, float) + wave[:, :, None] * grain_amp + noise(S, S, 3.5)
    for row in [64, 128, 192]:
        img[row - 2 : row + 2] *= 0.70
        img[row + 2 : row + 4] *= 1.05
    return np.clip(img, 0, 255).astype(np.uint8)


def tile_faceted(base_rgb, n_cells=18, contrast=0.22, edge_mult=0.68):
    yy, xx = np.mgrid[0:S, 0:S]
    pts = rng.uniform(0, S, (n_cells, 2))
    shades = rng.uniform(1.0 - contrast, 1.0 + contrast, n_cells)
    dmin = np.full((S, S), 1e12, float)
    d2 = np.full((S, S), 1e12, float)
    idx = np.zeros((S, S), int)
    for k in range(n_cells):
        dx = np.abs(xx - pts[k, 1])
        dy = np.abs(yy - pts[k, 0])
        dx = np.minimum(dx, S - dx)
        dy = np.minimum(dy, S - dy)
        dist = dx * dx + dy * dy
        m1 = dist < dmin
        d2 = np.where(m1, dmin, np.minimum(d2, dist))
        dmin = np.where(m1, dist, dmin)
        idx = np.where(m1, k, idx)
    edge = (np.sqrt(d2) - np.sqrt(dmin)) < 2.4
    img = np.ones((S, S, 3), float) * np.array(base_rgb, float) * shades[idx][:, :, None]
    img[edge] *= edge_mult
    img += noise(S, S, 3.0)
    return np.clip(img, 0, 255).astype(np.uint8)


def tile_riveted_steel(base_rgb=(96, 108, 124)):
    img = np.ones((S, S, 3), float) * np.array(base_rgb, float) + noise(S, S, 4.5)
    for pos in [0, 128]:
        img[pos : pos + 4, :] *= 0.68
        img[:, pos : pos + 4] *= 0.68
    im = Image.fromarray(np.clip(img, 0, 255).astype(np.uint8))
    dr = ImageDraw.Draw(im)
    for r in range(16, S, 32):
        for p in [10, 118, 138, 246]:
            dr.ellipse([p - 3, r - 3, p + 3, r + 3], fill=(52, 58, 70))
            dr.ellipse([r - 3, p - 3, r + 3, p + 3], fill=(52, 58, 70))
    return np.array(im)


def tile_canvas(base_rgb=(186, 164, 124)):
    y = np.arange(S)[:, None]
    x = np.arange(S)[None, :]
    weave = ((np.sin(x * 0.65) + np.sin(y * 0.65)) * 5.0)[:, :, None]
    img = np.ones((S, S, 3), float) * np.array(base_rgb, float) + weave + noise(S, S, 4.0)
    return np.clip(img, 0, 255).astype(np.uint8)


def tile_rust(base_rgb=(148, 72, 46)):
    yy, xx = np.mgrid[0:S, 0:S]
    patch = (
        np.sin(xx * 0.05) * np.cos(yy * 0.04)
        + 0.6 * np.sin((xx + yy) * 0.08)
    )
    img = np.ones((S, S, 3), float) * np.array(base_rgb, float)
    img[:, :, 0] += patch * 22.0
    img[:, :, 1] += patch * 12.0
    img[:, :, 2] += patch * 6.0
    img += noise(S, S, 6.0)
    for pos in [0, 128]:
        img[pos : pos + 3, :] *= 0.62
        img[:, pos : pos + 3] *= 0.62
    return np.clip(img, 0, 255).astype(np.uint8)


def tile_solid(base_rgb, amp=4.0, bevel=True):
    img = np.ones((S, S, 3), float) * np.array(base_rgb, float) + noise(S, S, amp)
    if bevel:
        b = 6
        img[:b] *= 1.07
        img[-b:] *= 0.89
        img[:, :b] *= 1.05
        img[:, -b:] *= 0.90
    return np.clip(img, 0, 255).astype(np.uint8)


tiles = [
    tile_faceted((28, 30, 38), 16, 0.25, 0.62),      # 0: C_COAL
    tile_wood((192, 144, 88), 11, 14),               # 1: C_WOOD_LIGHT
    tile_wood((136, 90, 56), 12, 15),                # 2: C_WOOD_MED
    tile_wood((66, 46, 36), 10, 15),                 # 3: C_WOOD_DARK
    tile_solid((202, 50, 42), amp=4.5),              # 4: C_RED
    tile_solid((232, 152, 34), amp=4.5),             # 5: C_AMBER
    tile_solid((216, 170, 62), amp=4.5),             # 6: C_BRASS
    tile_riveted_steel((96, 108, 124)),              # 7: C_STEEL
    tile_solid((48, 54, 64), amp=4.0),               # 8: C_IRON
    tile_solid((234, 242, 252), amp=3.0),            # 9: C_SNOW
    tile_canvas((186, 164, 124)),                    # 10: C_CANVAS
    tile_solid((52, 118, 74), amp=5.0),              # 11: C_FOREST
    tile_solid((46, 118, 184), amp=4.5),             # 12: C_BLUE
    tile_faceted((44, 192, 212), 18, 0.26, 0.72),    # 13: C_ORE
    tile_rust((148, 72, 46)),                        # 14: C_RUST
    tile_solid((226, 214, 190), amp=3.5),            # 15: C_CREAM
]

atlas = Image.new("RGB", (S * 4, S * 4))
for idx, arr in enumerate(tiles):
    atlas.paste(Image.fromarray(arr), ((idx % 4) * S, (idx // 4) * S))

OUT.parent.mkdir(parents=True, exist_ok=True)
atlas.save(OUT)
print(f"SAVED {OUT} ({atlas.size})")
