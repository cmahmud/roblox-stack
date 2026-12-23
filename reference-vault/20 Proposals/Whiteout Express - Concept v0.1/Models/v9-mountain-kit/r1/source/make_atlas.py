"""Generate shared 1024x1024 4x4 atlas Mountain.png for Zone 4 (Mountain Pass)."""
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw

OUT = Path(__file__).resolve().parent.parent / "textures" / "Mountain.png"
S = 256
rng = np.random.default_rng(404)


def noise(h, w, amp=4.5):
    return rng.normal(0, amp, (h, w, 1))


def tile_wood(base_rgb, grain_amp=12, streaks=15):
    y = np.linspace(0, 1, S)[:, None]
    x = np.linspace(0, 1, S)[None, :]
    wave = np.sin(y * streaks * 3.14159 + np.sin(x * 7.0) * 0.6) * 0.55 + np.sin(y * streaks * 6.28 + x * 3.0) * 0.25
    img = np.ones((S, S, 3), float) * np.array(base_rgb, float) + wave[:, :, None] * grain_amp + noise(S, S, 4.0)
    for row in [64, 128, 192]:
        img[row - 2 : row + 2] *= 0.66
        img[row + 2 : row + 4] *= 1.06
    return np.clip(img, 0, 255).astype(np.uint8)


def tile_ashlar(base_rgb=(90, 98, 112), mortar_rgb=(48, 52, 62)):
    """Crisp dark railway granite masonry blocks (horizontal coursing)."""
    img = np.ones((S, S, 3), float) * np.array(mortar_rgb, float)
    bh, bw = 42, 85
    for r in range(S // bh + 1):
        off = (bw // 2) if r % 2 else 0
        for c in range(-1, S // bw + 2):
            x0, x1 = max(0, c * bw + off + 3), min(S, (c + 1) * bw + off - 3)
            y0, y1 = max(0, r * bh + 3), min(S, (r + 1) * bh - 3)
            if x1 <= x0 or y1 <= y0:
                continue
            shade = rng.uniform(0.84, 1.15)
            img[y0:y1, x0:x1] = np.array(base_rgb, float) * shade
            img[y0 : min(y0 + 3, y1), x0:x1] *= 1.12
            img[max(y0, y1 - 3) : y1, x0:x1] *= 0.78
    img += noise(S, S, 4.0)
    return np.clip(img, 0, 255).astype(np.uint8)


def tile_faceted(base_rgb, n_cells=20, contrast=0.22, edge_mult=0.68):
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
    edge = (np.sqrt(d2) - np.sqrt(dmin)) < 2.2
    img = np.ones((S, S, 3), float) * np.array(base_rgb, float) * shades[idx][:, :, None]
    img[edge] *= edge_mult
    img += noise(S, S, 3.5)
    return np.clip(img, 0, 255).astype(np.uint8)


def tile_riveted_steel(base_rgb=(74, 84, 98)):
    img = np.ones((S, S, 3), float) * np.array(base_rgb, float) + noise(S, S, 5.0)
    # Plate seams
    for pos in [0, 128]:
        img[pos : pos + 4, :] *= 0.65
        img[:, pos : pos + 4] *= 0.65
    # Crisp rivets along borders
    im = Image.fromarray(np.clip(img, 0, 255).astype(np.uint8))
    dr = ImageDraw.Draw(im)
    for r in range(16, S, 32):
        for p in [10, 118, 138, 246]:
            dr.ellipse([p - 3, r - 3, p + 3, r + 3], fill=(42, 48, 58))
            dr.ellipse([r - 3, p - 3, r + 3, p + 3], fill=(42, 48, 58))
    return np.array(im)


def tile_solid(base_rgb, amp=4.5, bevel=True):
    img = np.ones((S, S, 3), float) * np.array(base_rgb, float) + noise(S, S, amp)
    if bevel:
        b = 6
        img[:b] *= 1.07
        img[-b:] *= 0.88
        img[:, :b] *= 1.05
        img[:, -b:] *= 0.90
    return np.clip(img, 0, 255).astype(np.uint8)


tiles = [
    tile_faceted((44, 96, 148), 16, 0.22, 0.78),      # 0: deep glacial sapphire ice
    tile_ashlar((92, 100, 114), (48, 52, 62)),        # 1: dark railway granite masonry
    tile_wood((182, 138, 92), 11, 14),                # 2: warm alpine honey timber
    tile_solid((224, 138, 36), amp=5.0),              # 3: signal orange-amber
    tile_solid((194, 150, 66), amp=5.5),              # 4: warm antique brass
    tile_riveted_steel((74, 86, 102)),                # 5: heavy riveted railway steel
    tile_solid((42, 46, 54), amp=4.5),                # 6: dark forged charcoal iron
    tile_solid((230, 240, 252), amp=3.5),             # 7: crisp alpine snow
    tile_wood((142, 98, 66), 12, 15),                 # 8: warm cedar timber (SummitRefuge!)
    tile_wood((72, 56, 48), 10, 15),                  # 9: dark heavy alpine timber
    tile_solid((176, 58, 48), amp=5.5),               # 10: expedition rust-red
    tile_faceted((76, 82, 94), 22, 0.24, 0.64),       # 11: dark faceted granite rock
    tile_faceted((96, 162, 212), 18, 0.24, 0.80),     # 12: bright faceted blue ice
    tile_solid((218, 224, 232), amp=4.5),             # 13: weather-station off-white
    tile_ashlar((58, 68, 86), (34, 40, 52)),          # 14: dark slate roof shingles
    tile_faceted((52, 58, 70), 20, 0.22, 0.62),       # 15: deep basalt/granite shadow rock
]

atlas = Image.new("RGB", (S * 4, S * 4))
for idx, arr in enumerate(tiles):
    atlas.paste(Image.fromarray(arr), ((idx % 4) * S, (idx // 4) * S))

OUT.parent.mkdir(parents=True, exist_ok=True)
atlas.save(OUT)
print(f"SAVED {OUT} ({atlas.size})")
