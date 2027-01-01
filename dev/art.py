#!/usr/bin/env python3
"""dev/art.py - paints the table's own pictures into Art/ (the felt table on its rug, the floor, a die, a coin, a glow, a portal).
    python dev/art.py            (needs Pillow and numpy; run again after a change, then restart the game: a new picture is not seen by /reload)"""
import os
import numpy as np
from PIL import Image, ImageFilter
OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "Art")
rng = np.random.default_rng(7)


def hexa(h): return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], float) / 255


def save(name, a):
    Image.fromarray((np.clip(a, 0, 1) * 255 + .5).astype("uint8"), "RGBA").save(os.path.join(OUT, name + ".tga"))


def over(dst, rgb, a):
    a = np.clip(a, 0, 1)[..., None]
    dst[..., :3] = (rgb * a + dst[..., :3] * dst[..., 3:] * (1 - a)) / np.maximum(a + dst[..., 3:] * (1 - a), 1e-6)
    dst[..., 3:] = a + dst[..., 3:] * (1 - a)


def table(w=1024, h=512):
    # the picture spans the rug: -1..1 both ways. The table's top stands a little higher than the rug (UP)
    y, x = np.mgrid[0:h, 0:w]
    x, y = (x + .5) / w * 2 - 1, (y + .5) / h * 2 - 1
    px = 2 / h
    im = np.zeros((h, w, 4))
    def ell(rx, ry, cy=0): return np.hypot(x / rx, (y - cy) / ry)
    def edge(d, r=1.0, soft=1.6): return (r - d) / (px * soft) + .5
    d = ell(1, 1)
    grain = rng.normal(0, .016, (h, w))[..., None]
    for r, c in ((1, "a37a38"), (.965, "4a1917"), (.86, "a37a38"), (.82, "5b1f1c")):
        over(im, hexa(c) + grain, edge(d, r))
    for k in range(24):                                     # the rug's border: small gold lozenges
        t = (k + .5) / 24 * 2 * np.pi
        over(im, hexa("a37a38"), edge(np.abs(x - .912 * np.cos(t)) / .018 + np.abs(y - .912 * np.sin(t)) / .03, 1, 30))
    UP, RX, RY = -.125, .737, .70
    shade = Image.fromarray((np.clip(edge(ell(RX * 1.03, RY * 1.05, .07)), 0, 1) * 255).astype("uint8")).filter(ImageFilter.GaussianBlur(14))
    over(im, np.zeros(3), np.asarray(shade) / 255 * .62)
    for i in range(41):                                     # the table's side, from the floor up
        c = .02 + (UP - .02) * i / 40
        over(im, hexa("3a2110") * (.62 + .5 * i / 40) * (1 + .16 * np.cos(x * 60))[..., None], edge(ell(RX, RY, c)))
    wood = hexa("6b4020") + (hexa("b87a42") - hexa("6b4020")) * np.clip(.62 - (y - UP) * .6, 0, 1)[..., None]
    over(im, wood + grain * 1.4, edge(ell(RX, RY, UP)))
    over(im, hexa("e0a468"), np.clip(1 - np.abs(ell(RX, RY, UP) - .985) / .012, 0, 1) * np.clip(.35 - y * .5, 0, 1))
    f = ell(RX * .915, RY * .895, UP)
    felt = hexa("185a38") + (hexa("37a06b") - hexa("185a38")) * np.clip(1 - f ** 1.7, 0, 1)[..., None]
    weave = rng.normal(0, .02, (h, w))[..., None]
    over(im, hexa("0c2c1b"), edge(f, 1.02))
    over(im, felt + weave, edge(f))
    over(im, np.zeros(3), np.clip((f - .8) / .2, 0, 1) * np.clip(.55 - (y - UP) * 1.1, 0, .6) * np.clip(edge(f), 0, 1))
    over(im, hexa("d9b25a"), np.clip(1 - np.abs(f - .9) / .006, 0, 1) * .55)
    save("table", im)


def floor(w=1024, h=512):
    y, x = np.mgrid[0:h, 0:w]
    im = np.ones((h, w, 4))
    rows, base = 15, hexa("4a2e1a")
    tone = rng.uniform(.78, 1.2, (rows + 1, 12))
    off = rng.uniform(0, 1, rows + 1)
    r = (y * rows / h).astype(int)
    u = x / w * 4.5 + off[r] * 3
    plank = u.astype(int) % 12
    col = base * tone[r, plank][..., None]
    lines = np.cumsum(rng.normal(0, 1, (h, 48)), 1)
    lines = np.asarray(Image.fromarray(((lines - lines.min()) / np.ptp(lines) * 255).astype("uint8")).resize((w, h), Image.BICUBIC)) / 255
    col = col * (.86 + .28 * lines)[..., None]
    fy, fx = (y * rows / h) % 1, u % 1
    col *= (1 - .6 * np.clip(1 - fy * h / rows / 2.4, 0, 1))[..., None]
    col *= (1 - .5 * np.clip(1 - fx * w / 4.5 / 2.4, 0, 1))[..., None]
    v = np.hypot((x / w - .5) / .62, (y / h - .52) / .66)
    im[..., :3] = col * np.clip(1.12 - .95 * np.clip(v - .25, 0, 1) ** 1.1, .1, 1.1)[..., None]
    save("floor", im)


def small():
    n = 128
    y, x = np.mgrid[0:n, 0:n]
    x, y = (x + .5) / n, (y + .5) / n
    def box(x0, y0, x1, y1, r):
        qx, qy = np.abs(x - (x0 + x1) / 2) - (x1 - x0) / 2 + r, np.abs(y - (y0 + y1) / 2) - (y1 - y0) / 2 + r
        return .5 - (np.hypot(np.maximum(qx, 0), np.maximum(qy, 0)) + np.minimum(np.maximum(qx, qy), 0) - r) * n / 1.5
    im = np.zeros((n, n, 4))                                # the die: one grey picture, coloured in the game (cream, gold, red)
    over(im, np.zeros(3), np.clip(box(.08, .22, .94, 1.0, .24), 0, 1) * .42)
    over(im, np.full(3, .6), box(.06, .12, .94, .94, .23))
    over(im, (np.full((n, n), .97) + .03 * (1 - y))[..., None] * np.ones(3), box(.06, .03, .94, .82, .23))
    save("die", im)
    im = np.zeros((n, n, 4))                                # a coin lying down
    e = lambda cy, k=1: .5 + (1 - np.hypot((x - .5) / (.47 * k), (y - cy) / (.27 * k))) * .27 * n / 1.5
    over(im, hexa("8a5d08"), np.maximum(e(.62), e(.56)))
    over(im, hexa("ffd75e"), e(.45)); over(im, hexa("b98412"), e(.45, .84)); over(im, hexa("ffe28a"), e(.45, .74))
    save("coin", im)
    im = np.ones((n, n, 4)); im[..., 3] = np.clip(1 - np.hypot(x - .5, y - .5) * 2, 0, 1) ** 1.5
    save("glow", im)



def portal(n=256):
    """What people step out of (Arn, 31 Dec 2026): a dark hole, blue light turning round its edge. Round, so it may spin."""
    y, x = np.mgrid[0:n, 0:n]
    x, y = (x + .5) / n * 2 - 1, (y + .5) / n * 2 - 1
    r, a = np.hypot(x, y), np.arctan2(y, x)
    arms = .5 + .5 * np.sin(3 * a + 9 * r)                     # the light is drawn inward in three arms
    thin = .5 + .5 * np.sin(7 * a - 15 * r + 1.3)
    edge = .80 + .035 * np.sin(5 * a + 1) + .025 * np.sin(9 * a)
    ring = np.exp(-((r - edge) / .055) ** 2)
    haze = np.exp(-(np.maximum(r - edge, 0) / .085) ** 2) * (r > edge) + (r <= edge)
    light = np.clip(ring * (.75 + .5 * thin) + np.clip(r / .8, 0, 1) ** 2.2 * (r < edge) * (.75 * arms + .25 * thin), 0, 1)
    dark, blue, white = hexa("070a1e"), hexa("3f6bff"), hexa("d5e6ff")
    rgb = dark + (blue - dark) * np.clip(light * 1.5, 0, 1)[..., None]
    rgb = rgb + (white - rgb) * (np.clip(light - .62, 0, 1) * 1.9)[..., None]
    im = np.ones((n, n, 4))
    im[..., :3] = rgb
    im[..., 3] = np.clip(np.where(r <= edge, 1, haze * .8), 0, 1) * np.clip((1 - r) / .06, 0, 1)
    save("portal", im)


table(); floor(); small(); portal()
