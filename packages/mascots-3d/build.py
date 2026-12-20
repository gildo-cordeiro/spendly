"""Gera as poses dos mascotes nas 6 cores oficiais, em WebP com transparência.

Uso: python build.py --sources provisorias/ altas/ --out dist/
Cada pasta de origem tem PNGs com alfa chamados <personagem>-<pose>.png (penny, max ou casal).
Pastas dadas depois sobrescrevem as anteriores, então poses em alta trocam as provisórias.
Penny e Max ganham uma versão por cor; as poses do casal ficam nas cores originais.
Dependências: pillow, numpy.
"""

import argparse
import colorsys
import os

import numpy as np
from PIL import Image

COLORS = {
    "purple": "#7058C8",
    "lilac": "#A99AE8",
    "blue": "#5487CC",
    "mint": "#70C6A5",
    "soft-yellow": "#F4C56E",
    "coral": "#EF858C",
}
ORIGINAL_COLOR = {"penny": "lilac", "max": "blue"}
FUR_HUE = {"penny": (230, 300), "max": (195, 240)}
FUR_LIMITS = {"penny": (0.75, 0.45), "max": (0.82, 0.2)}
MAX_SIDE = 320


def hsv_of(hex_color):
    r, g, b = (int(hex_color[i:i + 2], 16) / 255 for i in (1, 3, 5))
    return colorsys.rgb_to_hsv(r, g, b)


def rgb_to_hsv(rgb):
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    mx, mn = rgb.max(-1), rgb.min(-1)
    delta = mx - mn
    h = np.zeros_like(mx)
    safe = np.where(delta == 0, 1, delta)
    h = np.where(mx == r, ((g - b) / safe) % 6, h)
    h = np.where(mx == g, (b - r) / safe + 2, h)
    h = np.where(mx == b, (r - g) / safe + 4, h)
    h = np.where(delta == 0, 0, h) / 6
    s = np.where(mx == 0, 0, delta / np.where(mx == 0, 1, mx))
    return h, s, mx


def hsv_to_rgb(h, s, v):
    i = np.floor(h * 6).astype(int) % 6
    f = h * 6 - np.floor(h * 6)
    p, q, t = v * (1 - s), v * (1 - f * s), v * (1 - (1 - f) * s)
    choices = [(v, t, p), (q, v, p), (p, v, t), (p, q, v), (t, p, v), (v, p, q)]
    out = np.zeros(h.shape + (3,))
    for k, (r, g, b) in enumerate(choices):
        mask = i == k
        out[mask] = np.stack([r[mask], g[mask], b[mask]], -1)
    return out


def fur_mask(h, s, v, alpha, character):
    low, high = FUR_HUE[character]
    max_saturation, min_value = FUR_LIMITS[character]
    degrees = h * 360
    return (alpha > 0.02) & (degrees >= low) & (degrees <= high) & (s > 0.18) & (s < max_saturation) & (v > min_value)


def recolor(image, character, color):
    if color == ORIGINAL_COLOR[character]:
        return image
    data = np.array(image).astype(float) / 255
    rgb, alpha = data[..., :3], data[..., 3]
    h, s, v = rgb_to_hsv(rgb)
    mask = fur_mask(h, s, v, alpha, character)
    if not mask.any():
        return image
    reference = np.array([h[mask].mean(), s[mask].mean(), v[mask].mean()])
    target_h, target_s, target_v = hsv_of(COLORS[color])
    original_s, original_v = hsv_of(COLORS[ORIGINAL_COLOR[character]])[1:]
    new_h = np.where(mask, target_h, h)
    new_s = np.where(mask, np.clip(s * (target_s / original_s), 0, 1), s)
    new_v = np.where(mask, np.clip(v * (target_v / original_v), 0, 1), v)
    out = hsv_to_rgb(new_h, new_s, new_v)
    return Image.fromarray((np.dstack([out, alpha]) * 255).round().astype(np.uint8), "RGBA")


def trim(image):
    box = image.getchannel("A").point(lambda a: 255 if a > 8 else 0).getbbox()
    return image.crop(box) if box else image


def fit(image):
    scale = MAX_SIDE / max(image.size)
    if scale >= 1:
        return image
    return image.resize((round(image.width * scale), round(image.height * scale)), Image.LANCZOS)


def collect(sources):
    poses = {}
    for folder in sources:
        for name in sorted(os.listdir(folder)):
            if name.endswith(".png"):
                poses[name[:-4]] = os.path.join(folder, name)
    return poses


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--sources", nargs="+", required=True)
    parser.add_argument("--out", required=True)
    args = parser.parse_args()
    for key, path in collect(args.sources).items():
        character, pose = key.split("-", 1)
        image = fit(trim(Image.open(path).convert("RGBA")))
        if character == "casal":
            variants = {"": image}
        else:
            variants = {color: recolor(image, character, color) for color in COLORS}
        for color, variant in variants.items():
            folder = os.path.join(args.out, character, color)
            os.makedirs(folder, exist_ok=True)
            variant.save(os.path.join(folder, f"{pose}.webp"), quality=86, method=6)


if __name__ == "__main__":
    main()
