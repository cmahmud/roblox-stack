"""Generate shared 1024x1024 4x4 atlas Mining.png for Zone 3 (Abandoned Mining Town)."""
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw

OUT = Path(__file__).resolve().parent.parent / "textures" / "Mining.png"
S = 256  # tile size
rng = np.random.default_rng(77)


def noise(h, w, amp=8.0):
    return rng.normal(0, amp, (h, w, 1))


def tile_wood(base_rgb, grain_amp=14, streaks=18, dark_bias=0.0):
    y = np.linspace(0, 1, S)[:, None]
    x = np.linspace(0, 1, S)[None, :]
    wave = np.sin(y * streaks * 3.14159 + np.sin(x * 8.0) * 0.7) * 0.5 + np.sin(y * streaks * 6.28 + x * 4.0) * 0.25
    img = np.ones((S, S, 3), float) * np.array(base_rgb, float)
    img += wave[:, :, None] * grain_amp + noise(S, S, 5.5) - dark_bias
    # subtle weathered plank seams
    for row in [64, 128, 192]:
        img[row - 2 : row + 2, :, :] *= 0.68
    return np.clip(img, 0, 255).astype(np.uint8)


def tile_brick(base_rgb, mortar_rgb=(78, 72, 68)):
    img = np.ones((S, S, 3), float) * np.array(mortar_rgb, float)
    bh, bw = 32, 64
    for r in range(S // bh):
        off = (bw // 2) if r % 2 else 0
        for c in range(-1, S // bw + 1):
            x0, x1 = max(0, c * bw + off + 3), min(S, (c + 1) * bw + off - 3)
            y0, y1 = max(0, r * bh + 3), min(S, (r + 1) * bh - 3)
            if x1 <= x0 or y1 <= y0:
                continue
            tint = rng.uniform(0.78, 1.12)
            soot = rng.uniform(0.75, 1.0)
            img[y0:y1, x0:x1] = np.array(base_rgb, float) * tint * soot
    img += noise(S, S, 7.0)
    return np.clip(img, 0, 255).astype(np.uint8)


def tile_corrugated(base_rgb, rust_rgb=(122, 66, 44)):
    x = np.linspace(0, 1, S)[None, :]
    rib = np.sin(x * 16.0 * 2.0 * np.pi)
    img = np.ones((S, S, 3), float) * np.array(base_rgb, float)
    img += rib[:, :, None] * 20.0
    # rust streaks
    rust_mask = np.clip(np.sin(x * 9.0 + np.linspace(0, 4, S)[:, None] * 0.4) * 0.5 + rng.normal(0, 0.28, (S, S)), 0, 1)
    rust_mask = (rust_mask > 0.55).astype(float)[:, :, None] * 0.48
    img = img * (1 - rust_mask) + np.array(rust_rgb, float) * rust_mask + noise(S, S, 6.0)
    return np.clip(img, 0, 255).astype(np.uint8)


def tile_stone(base_rgb, amp=16.0):
    y = np.linspace(0, 1, S)[:, None]
    x = np.linspace(0, 1, S)[None, :]
    blotch = np.sin(x * 12 + y * 9) * np.cos(y * 15 - x * 7) * amp
    img = np.ones((S, S, 3), float) * np.array(base_rgb, float) + blotch[:, :, None] + noise(S, S, 9.0)
    return np.clip(img, 0, 255).astype(np.uint8)


def tile_solid(base_rgb, amp=6.5, bevel=True):
    img = np.ones((S, S, 3), float) * np.array(base_rgb, float) + noise(S, S, amp)
    if bevel:
        b = 6
        img[:b] *= 1.07
        img[-b:] *= 0.88
        img[:, :b] *= 1.05
        img[:, -b:] *= 0.90
    return np.clip(img, 0, 255).astype(np.uint8)


tiles = [
    tile_solid((64, 110, 116), amp=7.0),           # 0: faded teal accent
    tile_brick((118, 66, 56), (62, 56, 54)),       # 1: soot-stained brick
    tile_wood((156, 140, 118), 11, 14),            # 2: bleached grey-tan plank
    tile_solid((196, 154, 62), amp=8.5),           # 3: faded industrial yellow (OreCrane!)
    tile_solid((166, 128, 64), amp=7.0),           # 4: oxidized dull brass
    tile_corrugated((106, 108, 114)),              # 5: rusty corrugated steel
    tile_solid((50, 54, 60), amp=6.0),             # 6: dark riveted soot iron
    tile_solid((224, 234, 246), amp=5.0),          # 7: cool winter snow
    tile_wood((118, 108, 98), 13, 16),             # 8: weathered grey-brown mining timber
    tile_wood((74, 62, 54), 12, 16),               # 9: dark creosote timber
    tile_corrugated((128, 68, 52), (82, 48, 38)),  # 10: heavy rusted barn-red sheet
    tile_stone((104, 112, 124), 18.0),             # 11: rough cold granite rock
    tile_stone((40, 44, 52), 12.0),                # 12: matte coal / soot ore
    tile_solid((198, 190, 174), amp=8.0),          # 13: peeling faded cream paint
    tile_stone((76, 98, 118), 16.0),               # 14: cold slate-blue ore rock
    tile_wood((58, 56, 58), 10, 20),               # 15: weathered dark tarred shingles
]

atlas = Image.new("RGB", (S * 4, S * 4))
for idx, arr in enumerate(tiles):
    im = Image.fromarray(arr)
    # gentle edge frame for crisp stylized reads
    dr = ImageDraw.Draw(im)
    if idx not in (1, 5, 10, 11, 12, 14):
        dr.rectangle([0, 0, S - 1, S - 1], outline=(40, 38, 36), width=2)
    atlas.paste(im, ((idx % 4) * S, (idx // 4) * S))

OUT.parent.mkdir(parents=True, exist_ok=True)
atlas.save(OUT)
print(f"SAVED {OUT} ({atlas.size})")
