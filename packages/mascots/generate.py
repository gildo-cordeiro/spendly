#!/usr/bin/env python3
"""Gera os SVGs de Penny e Max (uma ilustração por personagem, cor e pose).

Sem filtros nem máscaras, só caminhos e degradês, para renderizar igual no flutter_svg e no navegador.
"""
import colorsys
import sys
from pathlib import Path

COLORS = {
    "purple": "#7058C8",
    "lilac": "#A99AE8",
    "blue": "#5487CC",
    "mint": "#70C6A5",
    "yellow": "#F4C56E",
    "coral": "#EF858C",
}
POSES = ["happy", "calm", "worried", "sad", "celebrate", "coin", "welcome"]
INK = "#2A2140"


def rgb(h):
    h = h.lstrip("#")
    return tuple(int(h[i : i + 2], 16) for i in (0, 2, 4))


def hexs(c):
    return "#%02X%02X%02X" % tuple(max(0, min(255, round(v))) for v in c)


def mix(a, b, t):
    ca, cb = rgb(a), rgb(b)
    return hexs([ca[i] + (cb[i] - ca[i]) * t for i in range(3)])


def shade(h, light=0.0, sat=1.0, val=1.0):
    r, g, b = [v / 255 for v in rgb(h)]
    hh, ss, vv = colorsys.rgb_to_hsv(r, g, b)
    r, g, b = colorsys.hsv_to_rgb(hh, max(0, min(1, ss * sat)), max(0, min(1, vv * val)))
    return mix(hexs((r * 255, g * 255, b * 255)), "#FFFFFF", light)


class Palette:
    def __init__(self, character, color_hex):
        if character == "penny":
            self.fur = color_hex
            self.fur_light = shade(color_hex, 0.35, 0.85)
            self.fur_dark = shade(color_hex, 0.0, 1.05, 0.72)
            self.patch = mix("#FFFFFF", color_hex, 0.10)
            self.patch_dark = mix("#FFFFFF", color_hex, 0.28)
            self.inner_ear = "#F7A8B8"
            self.accent = color_hex
            self.accent_light = self.fur_light
            self.accent_dark = self.fur_dark
            self.collar = shade(color_hex, 0.0, 1.1, 0.55)
            self.iris = "#6B3FD4"
            self.iris_light = "#A98BFF"
        else:
            self.fur = "#F7ECDA"
            self.fur_light = "#FFF8EE"
            self.fur_dark = "#DCCBB0"
            self.patch = "#FFFBF4"
            self.patch_dark = "#EBDFCB"
            self.inner_ear = "#F7A8B8"
            self.accent = color_hex
            self.accent_light = shade(color_hex, 0.3, 0.9)
            self.accent_dark = shade(color_hex, 0.0, 1.05, 0.68)
            self.collar = shade(color_hex, 0.0, 1.1, 0.7)
            self.iris = "#2F6FD0"
            self.iris_light = "#6FB1FF"


def defs(p):
    def rg(i, c0, c1, c2, cx=0.4, cy=0.3, r=0.85):
        return (
            f'<radialGradient id="{i}" cx="{cx}" cy="{cy}" r="{r}">'
            f'<stop offset="0" stop-color="{c0}"/><stop offset="0.65" stop-color="{c1}"/>'
            f'<stop offset="1" stop-color="{c2}"/></radialGradient>'
        )

    return "<defs>" + "".join(
        [
            rg("fur", p.fur_light, p.fur, p.fur_dark),
            rg("acc", p.accent_light, p.accent, p.accent_dark),
            rg("patch", "#FFFFFF", p.patch, p.patch_dark),
            rg("iris", p.iris_light, p.iris, mix(p.iris, "#000000", 0.45), 0.5, 0.35, 0.8),
            f'<radialGradient id="ear" cx="0.5" cy="0.8" r="0.8"><stop offset="0" stop-color="{p.inner_ear}"/>'
            f'<stop offset="1" stop-color="{mix(p.inner_ear, "#C75D86", 0.5)}"/></radialGradient>',
            '<radialGradient id="coin" cx="0.35" cy="0.3" r="0.9"><stop offset="0" stop-color="#FFE794"/>'
            '<stop offset="0.7" stop-color="#F4B93A"/><stop offset="1" stop-color="#D68A12"/></radialGradient>',
            f'<linearGradient id="shadow" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{p.fur_dark}" stop-opacity="0.55"/>'
            f'<stop offset="1" stop-color="{p.fur_dark}" stop-opacity="0"/></linearGradient>',
        ]
    ) + "</defs>"


def ear(p, side, droop=0.0, top_fur="url(#fur)"):
    # side: -1 esquerda, 1 direita. Tudo desenhado para a esquerda e espelhado.
    rot = droop * 30
    g = (
        f'<g transform="translate(256 0) scale({side} 1) translate(-256 0) rotate({-rot} 150 130)">'
        f'<path d="M142 150 C128 105 128 62 138 40 C146 28 160 32 172 40 C200 56 228 80 244 104 Z" fill="{top_fur}"/>'
        f'<path d="M150 134 C142 104 142 74 148 58 C156 54 170 60 184 70 C202 84 216 98 224 110 Z" fill="url(#ear)"/>'
        f'<path d="M156 76 C168 70 182 80 194 90" stroke="#FFFFFF" stroke-opacity="0.45" stroke-width="5" '
        'stroke-linecap="round" fill="none"/></g>'
    )
    return g


def eye(p, cx, cy, kind, mirror=1, lashes=True):
    if kind == "happy":
        return (
            f'<path d="M{cx-28} {cy+4} Q{cx} {cy-34} {cx+28} {cy+4}" stroke="{INK}" stroke-width="10" '
            'stroke-linecap="round" fill="none"/>'
            + (
                f'<path d="M{cx+mirror*26} {cy-6} l{mirror*12} -8 M{cx+mirror*28} {cy+2} l{mirror*14} -2" stroke="{INK}" '
                'stroke-width="5" stroke-linecap="round"/>'
                if lashes
                else ""
            )
        )
    s = 1.0
    out = (
        f'<ellipse cx="{cx}" cy="{cy}" rx="{30*s}" ry="{36*s}" fill="{INK}"/>'
        f'<ellipse cx="{cx}" cy="{cy+2}" rx="25" ry="31" fill="url(#iris)"/>'
        f'<ellipse cx="{cx}" cy="{cy+3}" rx="13" ry="18" fill="{INK}"/>'
        f'<circle cx="{cx-9}" cy="{cy-13}" r="9.5" fill="#FFFFFF"/>'
        f'<circle cx="{cx+10}" cy="{cy+15}" r="4.5" fill="#FFFFFF" fill-opacity="0.85"/>'
    )
    if lashes:
        out += (
            f'<path d="M{cx+mirror*26} {cy-16} l{mirror*13} -9 M{cx+mirror*29} {cy-5} l{mirror*15} -3" stroke="{INK}" '
            'stroke-width="5" stroke-linecap="round"/>'
        )
    return out


def lid(p, cx, cy, mirror, ident):
    """Pálpebra caída: preenche com o pelo a parte de cima do olho, inclinada para fora."""
    y_in, y_out = cy - 6, cy - 30
    left, right = (y_in, y_out) if mirror > 0 else (y_out, y_in)
    return (
        f'<clipPath id="eye{ident}"><ellipse cx="{cx}" cy="{cy}" rx="31" ry="37"/></clipPath>'
        f'<path clip-path="url(#eye{ident})" d="M{cx-40} {cy-50} L{cx+40} {cy-50} L{cx+40} {right} L{cx-40} {left} Z" fill="{p.fur}"/>'
        f'<path d="M{cx-31} {left} L{cx+31} {right}" stroke="{INK}" stroke-width="5" stroke-linecap="round"/>'
    )


def mouth(kind):
    if kind in ("happy", "celebrate", "welcome", "coin"):
        return (
            f'<path d="M226 246 Q256 252 286 246 Q282 290 256 292 Q230 290 226 246 Z" fill="#7A2342"/>'
            '<path d="M236 278 Q256 262 276 278 Q268 290 256 291 Q244 290 236 278 Z" fill="#F36E8F"/>'
            f'<path d="M226 246 Q256 254 286 246" stroke="{INK}" stroke-width="4" fill="none" stroke-linecap="round"/>'
        )
    if kind == "calm":
        return (
            f'<path d="M256 240 L256 250 M256 250 Q240 266 224 254 M256 250 Q272 266 288 254" stroke="{INK}" '
            'stroke-width="5" fill="none" stroke-linecap="round" stroke-linejoin="round"/>'
        )
    if kind == "worried":
        return (
            f'<path d="M256 240 L256 250 M232 268 Q244 254 256 266 Q268 278 280 264" stroke="{INK}" stroke-width="5" '
            'fill="none" stroke-linecap="round" stroke-linejoin="round"/>'
        )
    return (  # sad
        f'<path d="M256 240 L256 250 M234 274 Q256 252 278 274" stroke="{INK}" stroke-width="5" fill="none" '
        'stroke-linecap="round" stroke-linejoin="round"/>'
    )


def brows(kind):
    if kind == "worried":
        return (
            f'<path d="M172 150 Q196 138 228 150 M284 150 Q316 138 340 150" stroke="{INK}" stroke-width="6" fill="none" stroke-linecap="round" transform="translate(0 0)"/>'
        )
    if kind == "sad":
        return (
            f'<path d="M168 168 Q190 150 228 142 M344 168 Q322 150 284 142" stroke="{INK}" stroke-width="6" '
            'fill="none" stroke-linecap="round"/>'
        )
    return ""


def blob(cx, cy, rx, ry, amp=0.035, bumps=11, cheek_only=True, n=72):
    """Contorno arredondado com tufos de pelo, como curva suave por n pontos."""
    import math

    pts = []
    for i in range(n):
        t = 2 * math.pi * i / n
        weight = (1.0 if not cheek_only else max(0.0, abs(math.cos(t)) - 0.55) / 0.45 + 0.25 * max(0.0, math.sin(t)))
        k = 1 + amp * weight * math.sin(bumps * t)
        pts.append((cx + rx * math.cos(t) * k, cy + ry * math.sin(t) * k))
    d = f"M{pts[0][0]:.1f} {pts[0][1]:.1f}"
    for i in range(n):
        p0, p1, p2, p3 = pts[(i - 1) % n], pts[i], pts[(i + 1) % n], pts[(i + 2) % n]
        c1 = (p1[0] + (p2[0] - p0[0]) / 6, p1[1] + (p2[1] - p0[1]) / 6)
        c2 = (p2[0] - (p3[0] - p1[0]) / 6, p2[1] - (p3[1] - p1[1]) / 6)
        d += f"C{c1[0]:.1f} {c1[1]:.1f} {c2[0]:.1f} {c2[1]:.1f} {p2[0]:.1f} {p2[1]:.1f}"
    return d + "Z"


def paw(cx, cy, p, rx=24, ry=19):
    return (
        f'<ellipse cx="{cx}" cy="{cy}" rx="{rx}" ry="{ry}" fill="url(#patch)"/>'
        f'<path d="M{cx-8} {cy+2} v{ry-8} M{cx+8} {cy+2} v{ry-8}" stroke="{p.patch_dark}" stroke-width="3" stroke-linecap="round"/>'
    )


def arm_down(p, side):
    x = 256 + side * 22
    return (
        f'<path d="M{x-17} 318 C{x-24} 360 {x-22} 420 {x-20} 450 L{x+20} 450 C{x+22} 420 {x+24} 360 {x+17} 318 Z" fill="{p.fur}"/>'
        + paw(x, 452, p)
    )


def arm_up(p, side, tx=None, ty=None):
    x0 = 256 + side * 70
    tx = tx if tx is not None else 256 + side * 112
    ty = ty if ty is not None else 250
    return (
        f'<path d="M{x0-18*side} 330 C{x0+side*10} 320 {tx-side*14} {ty+50} {tx-side*13} {ty+12} L{tx+side*13} {ty+12} '
        f'C{tx+side*14} {ty+46} {x0+side*34} 330 {x0+side*10} 350 Z" fill="{p.fur}"/>'
        + paw(tx, ty, p, 23, 20)
    )


def sparkles(p):
    c = p.accent_dark if p.accent_dark != p.fur_dark else "#F4C56E"
    parts = []
    for (x, y, d) in [(120, 90, 1), (400, 80, -1), (92, 190, 0.8), (430, 190, -0.8)]:
        parts.append(
            f'<path d="M{x} {y-16} L{x+4} {y-4} L{x+16} {y} L{x+4} {y+4} L{x} {y+16} L{x-4} {y+4} L{x-16} {y} L{x-4} {y-4} Z" fill="#F4C56E"/>'
        )
    parts.append(
        f'<path d="M138 140 l-22 -8 M374 140 l22 -8 M130 230 l-24 2 M382 230 l24 2" stroke="{c}" stroke-width="6" stroke-linecap="round"/>'
    )
    return "".join(parts)


def coin(p):
    return (
        '<circle cx="256" cy="388" r="40" fill="url(#coin)"/>'
        '<circle cx="256" cy="388" r="32" fill="none" stroke="#C57F0D" stroke-width="3"/>'
        '<path d="M264 372 C246 366 238 380 256 386 C274 392 266 408 246 402 M256 364 v8 M256 402 v8" stroke="#B26E08" '
        'stroke-width="6" stroke-linecap="round" fill="none"/>'
    )


def render(character, color_name, pose):
    color_hex = COLORS[color_name]
    p = Palette(character, color_hex)
    fur_top = "url(#acc)" if character == "max" else "url(#fur)"
    droop = {"worried": 0.35, "sad": 0.75}.get(pose, 0.0)
    out = [
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512" width="512" height="512" role="img">',
        f"<title>{'Penny' if character == 'penny' else 'Max'}</title>",
        defs(p),
    ]
    # sombra no chão
    out.append(f'<ellipse cx="256" cy="472" rx="150" ry="18" fill="{INK}" fill-opacity="0.10"/>')
    # cauda
    tail_fill = "url(#acc)" if character == "max" else "url(#fur)"
    sway = -18 if pose in ("happy", "celebrate", "welcome") else 0
    out.append(
        f'<g transform="rotate({sway} 330 440)">'
        f'<path d="M318 450 C400 462 470 420 468 340 C466 290 430 262 404 282 C384 298 410 318 412 346 C414 384 380 404 330 396 Z" fill="{tail_fill}"/>'
        f'<path d="M404 282 C430 262 466 290 468 340 C468 356 464 368 458 378 C456 330 440 300 404 282 Z" fill="{p.fur_light}" fill-opacity="0.35"/>'
        "</g>"
    )
    # corpo
    out.append(
        '<path d="M170 462 C144 440 150 350 196 306 C226 290 286 290 316 306 C362 350 368 440 342 462 C300 476 212 476 170 462 Z" fill="url(#fur)"/>'
    )
    if character == "max":
        out.append(
            f'<path d="M196 306 C168 330 150 380 156 430 C170 400 184 366 214 338 Z" fill="url(#acc)" fill-opacity="0.9"/>'
        )
    out.append('<ellipse cx="256" cy="378" rx="44" ry="68" fill="url(#patch)"/>')
    # patas traseiras
    out.append(
        '<ellipse cx="196" cy="462" rx="40" ry="20" fill="url(#patch)"/><ellipse cx="316" cy="462" rx="40" ry="20" fill="url(#patch)"/>'
        f'<path d="M184 466 v-8 M200 468 v-8 M312 468 v-8 M328 466 v-8" stroke="{p.patch_dark}" stroke-width="3" stroke-linecap="round"/>'
    )
    # braços
    if pose == "coin":
        out.append(arm_down(p, -1) + arm_down(p, 1))
        out.append(coin(p))
        out.append(paw(222, 404, p, 20, 16) + paw(290, 404, p, 20, 16))
    elif pose in ("happy", "celebrate"):
        out.append(arm_up(p, -1) + arm_up(p, 1))
    elif pose == "welcome":
        out.append(arm_down(p, -1) + arm_up(p, 1, 372, 232))
    else:
        out.append(arm_down(p, -1) + arm_down(p, 1))
    # coleira
    out.append(
        f'<path d="M196 296 Q256 330 316 296 L320 314 Q256 352 192 314 Z" fill="{p.collar}"/>'
        f'<path d="M200 300 Q256 328 312 300" stroke="#FFFFFF" stroke-opacity="0.35" stroke-width="4" fill="none" stroke-linecap="round"/>'
        f'<circle cx="256" cy="340" r="19" fill="{p.collar}"/><circle cx="256" cy="340" r="15" fill="#FFFFFF" fill-opacity="0.18"/>'
        '<path d="M263 332 C248 328 246 340 256 341 C266 342 264 354 249 350" stroke="#FFFFFF" stroke-width="4.5" fill="none" stroke-linecap="round"/>'
    )
    # orelhas (atrás da cabeça)
    out.append(ear(p, -1, droop, fur_top) + ear(p, 1, droop, fur_top))
    # cabeça
    head = blob(256, 214, 130, 106)
    out.append(f'<path d="{head}" fill="url(#fur)"/>')
    if character == "max":
        out.append(
            '<path d="M140 196 C140 136 184 104 236 102 C214 124 196 150 200 190 C186 200 170 206 160 226 C150 220 142 210 140 196 Z" fill="url(#acc)"/>'
        )
    out.append('<ellipse cx="226" cy="140" rx="64" ry="26" fill="#FFFFFF" fill-opacity="0.22" transform="rotate(-8 226 140)"/>')
    out.append(
        '<path d="M236 108 C228 92 244 84 250 98 C256 84 272 92 264 108 Z" fill="url(#fur)"/>'
    )
    # focinho
    out.append('<ellipse cx="256" cy="252" rx="52" ry="36" fill="url(#patch)"/>')
    # bochechas
    out.append('<ellipse cx="168" cy="244" rx="24" ry="14" fill="#F58AA6" fill-opacity="0.55"/><ellipse cx="344" cy="244" rx="24" ry="14" fill="#F58AA6" fill-opacity="0.55"/>')
    # olhos
    ek = "happy" if pose in ("happy", "celebrate") else "open"
    if pose == "coin":
        out.append(eye(p, 190, 206, "open", -1, character == "penny"))
        out.append(eye(p, 322, 206, "happy", 1, character == "penny"))
    else:
        out.append(eye(p, 196, 206, ek, -1, character == "penny"))
        out.append(eye(p, 316, 206, ek, 1, character == "penny"))
    if pose == "sad":
        out.append(lid(p, 194, 206, 1, "l") + lid(p, 318, 206, -1, "r"))
    out.append(brows(pose))
    # nariz e boca
    out.append(
        '<path d="M244 228 Q256 222 268 228 Q266 242 256 246 Q246 242 244 228 Z" fill="#F36E8F"/>'
        '<path d="M247 229 Q256 225 262 228" stroke="#FFFFFF" stroke-opacity="0.6" stroke-width="3" fill="none" stroke-linecap="round"/>'
    )
    out.append(mouth("happy" if pose in ("happy", "celebrate", "welcome", "coin") else pose))
    # bigodes
    out.append(
        f'<g stroke="{INK}" stroke-opacity="0.45" stroke-width="3" stroke-linecap="round" fill="none">'
        '<path d="M206 252 L150 244 M206 260 L152 266 M306 252 L362 244 M306 260 L360 266"/></g>'
    )
    if pose == "celebrate":
        out.append(sparkles(p))
    out.append("</svg>")
    return "".join(out)


def main(outdir):
    out = Path(outdir)
    out.mkdir(parents=True, exist_ok=True)
    for old in out.glob("*.svg"):
        old.unlink()
    for character in ("penny", "max"):
        for color in COLORS:
            for pose in POSES:
                (out / f"{character}-{color}-{pose}.svg").write_text(render(character, color, pose), encoding="utf-8")


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else str(Path(__file__).parent / "svg"))
