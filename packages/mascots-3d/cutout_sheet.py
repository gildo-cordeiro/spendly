"""Recorta as poses de uma prancha com xadrez desenhado no fundo (provisório).

Uso: python cutout_sheet.py prancha.png saida/
Depende de pillow, numpy, scipy e scikit-image. As posições (semente) são da prancha de
Penny/Max entregue em 2026-12-20; poses isoladas em alta resolução substituem estas.
"""

import os
import sys

import numpy as np
from PIL import Image
from scipy import ndimage as ndi
from skimage.segmentation import watershed

SEEDS = {
    "penny-feliz": (160, 150), "penny-tranquilo": (400, 140), "penny-preocupado": (610, 160),
    "penny-triste": (795, 190), "penny-comemorando": (980, 140), "penny-moeda": (1180, 150),
    "penny-pulando": (1410, 150),
    "max-feliz": (140, 430), "max-tranquilo": (360, 430), "max-preocupado": (600, 440),
    "max-triste": (800, 450), "max-comemorando": (985, 430), "max-moeda": (1215, 430),
    "max-acenando": (1415, 430),
    "casal-feliz": (130, 690), "casal-tranquilo": (400, 690), "casal-preocupado": (660, 690),
    "casal-comemorando": (930, 690), "casal-notebook": (1190, 690), "casal-meta": (1420, 690),
    "casal-abracados": (200, 910),
}


def background_mask(rgb):
    a = rgb.astype(int)
    mx, mn = a.max(2), a.min(2)
    neutral = ((mx - mn) <= 7) & (mn >= 200)
    gray = ((mx - mn) <= 7) & (mn >= 212) & (mx <= 234)
    labels, count = ndi.label(neutral)
    border = set(np.unique(np.concatenate([labels[0], labels[-1], labels[:, 0], labels[:, -1]]))) - {0}
    sizes = ndi.sum(neutral, labels, range(count + 1))
    grays = ndi.sum(gray, labels, range(count + 1))
    background = np.zeros_like(neutral)
    for i in range(1, count + 1):
        if i in border or sizes[i] > 2500 or (sizes[i] >= 60 and grays[i] / sizes[i] > 0.15):
            background |= labels == i
    blobs = ndi.binary_opening(gray, structure=np.ones((4, 4)))
    background |= ndi.binary_dilation(blobs, iterations=12) & neutral
    background |= ndi.binary_dilation(background, iterations=3) & neutral
    return background


def main(source, out_dir):
    rgb = np.array(Image.open(source).convert("RGB"))
    foreground = ndi.binary_fill_holes(ndi.binary_opening(~background_mask(rgb), iterations=1))
    markers = np.zeros(foreground.shape, int)
    names = list(SEEDS)
    for index, name in enumerate(names, 1):
        x, y = SEEDS[name]
        markers[y - 3:y + 4, x - 3:x + 4] = index
    markers[~foreground] = 0
    regions = watershed(-ndi.distance_transform_edt(foreground), markers, mask=foreground)
    alpha = ndi.gaussian_filter(ndi.binary_erosion(foreground, iterations=2).astype(float), 0.7)
    os.makedirs(out_dir, exist_ok=True)
    for index, name in enumerate(names, 1):
        mask = regions == index
        if mask.sum() < 2000:
            print("sem recorte:", name)
            continue
        ys, xs = np.nonzero(mask)
        box = (slice(ys.min(), ys.max() + 1), slice(xs.min(), xs.max() + 1))
        pose = np.dstack([rgb[box], (alpha * mask)[box].__mul__(255).astype(np.uint8)])
        Image.fromarray(pose, "RGBA").save(os.path.join(out_dir, f"{name}.png"))


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
