"""Remove o fundo branco liso de uma pose (JPEG ou PNG) e salva PNG com transparência.

Uso: python remove_white_background.py entrada.jpg saida.png
Dependências: pillow, numpy, scipy.
"""

import sys, numpy as np
from PIL import Image
from scipy import ndimage as ndi
src, dst = sys.argv[1:3]
im = Image.open(src).convert("RGB")
a = np.array(im).astype(int)
mn, mx = a.min(-1), a.max(-1)
cand = (mn >= 214) & (mx - mn <= 11)
core = ndi.binary_opening(cand, structure=np.ones((3, 3)), iterations=7)
lab, n = ndi.label(core)
border = set(np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))) - {0}
seed = np.isin(lab, list(border))
pure = (mn >= 247) & (mx - mn <= 5)
core2 = ndi.binary_opening(pure, structure=np.ones((3, 3)), iterations=7)
pure2 = ndi.binary_opening((mn >= 254), structure=np.ones((3, 3)), iterations=3)
l3, n3 = ndi.label(pure2)
sz3 = ndi.sum(pure2, l3, range(1, n3 + 1))
core3 = np.isin(l3, [i + 1 for i, z in enumerate(sz3) if z > 600])
seed = seed | core3
bgc = ndi.binary_dilation(seed, structure=np.ones((3, 3)), iterations=30, mask=cand) | seed
fg = ~bgc
lab2, n2 = ndi.label(fg)
sizes = ndi.sum(fg, lab2, range(1, n2 + 1))
fg = np.isin(lab2, [i + 1 for i, s in enumerate(sizes) if s > 0.003 * fg.size])
filled = ndi.binary_fill_holes(fg)
hl, hn = ndi.label(filled & ~fg)
for i in range(1, hn + 1):
    comp = hl == i
    if not (comp & seed).any():
        fg = fg | comp
fg = ndi.binary_erosion(fg, iterations=1)
alpha = ndi.gaussian_filter(fg.astype(float), 1.0)
alpha = np.clip((alpha - 0.25) / 0.5, 0, 1)
Image.fromarray(np.dstack([a, (alpha * 255).astype(int)]).astype(np.uint8), "RGBA").save(dst)
