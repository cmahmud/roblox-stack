"""Generate upgraded crisp 1024x1024 4x4 atlas Mining.png for Zone 3 Round 2."""
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw

OUT = Path(__file__).resolve().parent.parent / "textures" / "Mining.png"
S = 256
rng = np.random.default_rng(91)


def noise(h, w, amp=5.0):
    return rng.normal(0, amp, (h, w, 1))


def tile_wood(base_rgb, grain_amp=12, streaks=16):
    y = np.linspace(0, 1, S)[:, None]
    x = np.linspace(0, 1, S)[None, :]
    wave = np.sin(y * streaks * 3.14159 + np.sin(x * 7.0) * 0.6) * 0.55 + np.sin(y * streaks * 6.28 + x * 3.0) * 0.25
    img = np.ones((S, S, 3), float) * np.array(base_rgb, float)
    img += wave[:, :, None] * grain_amp + noise(S, S, 4.5)
    for row in [64, 128, 192]:
        img[row - 2 : row + 2] *= 0.64
        img[row + 2 : row + 4] *= 1.06
    return np.clip(img, 0, 255).astype(np.uint8)


def tile_brick(base_rgb=(138, 68, 52), mortar_rgb=(82, 74, 68)):
    """Crisp readable horizontal running-bond brick courses (8 courses per tile)."""
    img = np.ones((S, S, 3), float) * np.array(mortar_rgb, float)
    bh, bw = 32, 64  # 8 horizontal courses x 4 bricks wide
    for r in range(S // bh):
        off = (bw // 2) if r % 2 else 0
        for c in range(-1, S // bw + 1):
            x0, x1 = max(0, c * bw + off + 3), min(S, (c + 1) * bw + off - 3)
            y0, y1 = max(0, r * bh + 3), min(S, (r + 1) * bh - 3)
            if x1 <= x0 or y1 <= y0:
                continue
            tint = rng.uniform(0.84, 1.14)
            warm = np.array([rng.uniform(0.95, 1.08), rng.uniform(0.92, 1.02), rng.uniform(0.88, 1.0)])
            col = np.array(base_rgb, float) * tint * warm
            img[y0:y1, x0:x1] = col
            # Crisp top highlight and bottom shadow on each brick course
            img[y0 : min(y0 + 3, y1), x0:x1] *= 1.12
            img[max(y0, y1 - 3) : y1, x0:x1] *= 0.80
    img += noise(S, S, 4.0)
    return np.clip(img, 0, 255).astype(np.uint8)


def tile_corrugated(base_rgb, rust_rgb=(128, 64, 42)):
    x = np.linspace(0, 1, S)[None, :]
    rib = np.sin(x * 14.0 * 2.0 * np.pi)
    img = np.ones((S, S, 3), float) * np.array(base_rgb, float) + rib[:, :, None] * 24.0
    # Crisp vertical rust streaks
    streak = (np.sin(x * 11.0 + np.linspace(0, 2.0, S)[:, None]) > 0.52).astype(float)
    patch = (rng.uniform(0, 1, (S, S)) > 0.86).astype(float)
    rm = np.clip((streak * 0.42 + patch * 0.25)[:, :, None], 0, 0.58)
    img = img * (1 - rm) + np.array(rust_rgb, float) * rm + noise(S, S, 4.5)
    return np.clip(img, 0, 255).astype(np.uint8)


def tile_faceted_stone(base_rgb, n_cells=20, contrast=0.22):
    """Crisp angular low-poly faceted rock (Voronoi cells) — NO cloudy sine blur!"""
    yy, xx = np.mgrid[0:S, 0:S]
    pts = rng.uniform(0, S, (n_cells, 2))
    shades = rng.uniform(1.0 - contrast, 1.0 + contrast, n_cells)
    # Periodic distance so tile edges blend cleanly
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
    shade = shades[idx][:, :, None]
    # Crisp dark fracture lines along cell boundaries
    edge = (np.sqrt(d2) - np.sqrt(dmin)) < 2.2
    img = np.ones((S, S, 3), float) * np.array(base_rgb, float) * shade
    img[edge] *= 0.68
    img += noise(S, S, 3.8)
    return np.clip(img, 0, 255).astype(np.uint8)


def tile_solid(base_rgb, amp=5.0, bevel=True):
    img = np.ones((S, S, 3), float) * np.array(base_rgb, float) + noise(S, S, amp)
    if bevel:
        b = 6
        img[:b] *= 1.07
        img[-b:] *= 0.88
        img[:, :b] *= 1.05
        img[:, -b:] *= 0.90
    return np.clip(img, 0, 255).astype(np.uint8)


tiles = [
    tile_solid((66, 114, 118), amp=5.5),               # 0: faded teal accent
    tile_brick((142, 68, 52), (82, 74, 68)),           # 1: crisp horizontal brick courses
    tile_wood((158, 142, 120), 10, 14),                # 2: bleached grey-tan plank
    tile_solid((206, 162, 58), amp=7.0),               # 3: faded industrial yellow (OreCrane!)
    tile_solid((176, 136, 62), amp=6.0),               # 4: oxidized dull brass
    tile_corrugated((112, 114, 120)),                  # 5: rusty corrugated steel
    tile_solid((52, 56, 64), amp=5.0),                 # 6: dark riveted soot iron
    tile_solid((226, 236, 248), amp=4.0),              # 7: cool winter snow
    tile_wood((122, 112, 100), 12, 16),                # 8: weathered grey-brown mining timber
    tile_wood((78, 64, 54), 10, 16),                   # 9: dark creosote timber (NO dark edge border!)
    tile_corrugated((136, 68, 50), (88, 48, 36)),      # 10: heavy rusted barn-red sheet
    tile_faceted_stone((112, 120, 132), 22, 0.24),     # 11: crisp faceted granite rock
    tile_faceted_stone((46, 50, 58), 18, 0.22),        # 12: crisp matte coal / soot ore
    tile_solid((200, 192, 176), amp=6.5),              # 13: peeling faded cream paint
    tile_faceted_stone((82, 108, 132), 20, 0.26),      # 14: crisp slate-blue ore rock
    tile_wood((62, 58, 60), 9, 18),                    # 15: weathered dark tarred shingles
]

atlas = Image.new("RGB", (S * 4, S * 4))
for idx, arr in enumerate(tiles):
    im = Image.fromarray(arr)
    dr = ImageDraw.Draw(im)
    if idx in (0, 3, 4, 6, 7, 13):
        dr.rectangle([0, 0, S - 1, S - 1], outline=(58, 54, 50), width=1)
    atlas.paste(im, ((idx % 4) * S, (idx // 4) * S))

OUT.parent.mkdir(parents=True, exist_ok=True)
atlas.save(OUT)
print(f"SAVED {OUT} ({atlas.size})")
