#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Генерирует PNG-плейсхолдеры (заглушки) вместо оригинальных иконок/банеров Shiori.

Чистый Python: собственная запись PNG (zlib + CRC), без внешних библиотек —
образам в песочнице недоступны PIL/ImageMagick/ffmpeg.

Использование:
    python3 scripts/make_placeholders.py
"""
import struct
import zlib

# --------------------------------------------------------------------------
#  Мини-рендерер PNG (RGBA, 8 бит)
# --------------------------------------------------------------------------

def new_canvas(w, h, bg):
    return [list(bg) + [255] for _ in range(w * h)]


def _blend(px, r, g, b, a):
    if a >= 255:
        px[0], px[1], px[2], px[3] = r, g, b, 255
    elif a > 0:
        sa = a / 255.0
        da = (255 - a) / 255.0
        px[0] = int(r * sa + px[0] * da)
        px[1] = int(g * sa + px[1] * da)
        px[2] = int(b * sa + px[2] * da)
        px[3] = int(255 * (sa + px[3] / 255.0 * da))


def fill_rect(canvas, w, h, x0, y0, x1, y1, color, alpha=255):
    x0, x1 = max(0, int(x0)), min(w, int(x1))
    y0, y1 = max(0, int(y0)), min(h, int(y1))
    for yy in range(y0, y1):
        off = yy * w
        for xx in range(x0, x1):
            _blend(canvas[off + xx], *color, alpha)


def fill_ring(canvas, w, h, cx, cy, r_out, r_in, color, alpha=255):
    r_out2, r_in2 = r_out * r_out, r_in * r_in
    for yy in range(max(0, int(cy - r_out)), min(h, int(cy + r_out) + 1)):
        off = yy * w
        dy = yy - cy
        for xx in range(max(0, int(cx - r_out)), min(w, int(cx + r_out) + 1)):
            dx = xx - cx
            d2 = dx * dx + dy * dy
            if r_in2 <= d2 <= r_out2:
                _blend(canvas[off + xx], *color, alpha)


def draw_axis(canvas, w, h, cx, y0, y1, width, color, alpha=255):
    half = width / 2
    for yy in range(max(0, int(y0)), min(h, int(y1) + 1)):
        off = yy * w
        for xx in range(max(0, int(cx - half)), min(w, int(cx + half) + 1)):
            _blend(canvas[off + xx], *color, alpha)


def encode_png(w, h, canvas):
    raw = bytearray()
    for yy in range(h):
        raw.append(0)  # filter: None
        off = yy * w * 4
        for xx in range(w):
            raw.extend(canvas[yy * w + xx])
    compressed = zlib.compress(bytes(raw), 9)

    def chunk(tag, data):
        c = struct.pack('>I', len(data)) + tag + data
        c += struct.pack('>I', zlib.crc32(tag + data) & 0xFFFFFFFF)
        return c

    ihdr = struct.pack('>IIBBBBB', w, h, 8, 6, 0, 0, 0)
    out = b'\x89PNG\r\n\x1a\n'
    out += chunk(b'IHDR', ihdr)
    out += chunk(b'IDAT', compressed)
    out += chunk(b'IEND', b'')
    return out


# Палитра Leyline
BG = (26, 29, 46)       # тёмно-синий (#1A1D2E)
CORE = (35, 41, 70)     # чуть светлее (#232946)
CYAN = (76, 201, 240)   # #4CC9F0
MAGENTA = (180, 99, 243)  # #B463F3
WHITE = (245, 247, 250)


def make_icon(size):
    w = h = size
    canvas = new_canvas(w, h, BG)
    cx = cy = size / 2
    # внешнее кольцо
    fill_ring(canvas, w, h, cx, cy, size * 0.36, size * 0.30, CYAN, 255)
    # ядро
    fill_ring(canvas, w, h, cx, cy, size * 0.28, 0, CORE, 255)
    # ось «линии лэй»
    draw_axis(canvas, w, h, cx, size * 0.06, size * 0.94, size * 0.014, MAGENTA, 220)
    # узел в центре
    fill_ring(canvas, w, h, cx, cy, size * 0.09, 0, WHITE, 255)
    return encode_png(w, h, canvas)


def make_banner(w, h):
    canvas = new_canvas(w, h, BG)
    # диагональная полоса-акцент
    for i in range(int(h * 0.22)):
        fill_rect(canvas, w, h, int(w * 0.08), h - int(h * 0.30) + i, int(w * 0.96), h - int(h * 0.30) + i, CYAN, 40)
    # кольцо слева
    cx, cy = w * 0.28, h * 0.5
    fill_ring(canvas, w, h, cx, cy, h * 0.30, h * 0.25, CYAN, 255)
    fill_ring(canvas, w, h, cx, cy, h * 0.20, 0, CORE, 255)
    draw_axis(canvas, w, h, cx, h * 0.04, h * 0.96, h * 0.012, MAGENTA, 220)
    # блоки-«текст» справа (заглушка заголовка)
    bx = w * 0.52
    fill_rect(canvas, w, h, bx, h * 0.30, w * 0.90, h * 0.44, WHITE, 235)
    fill_rect(canvas, w, h, bx, h * 0.52, w * 0.72, h * 0.58, WHITE, 150)
    fill_rect(canvas, w, h, bx, h * 0.63, w * 0.62, h * 0.69, WHITE, 110)
    return encode_png(w, h, canvas)


def make_inapp_mascot(w, h):
    """Portrait placeholder for the splash-screen mascot (paimon)."""
    canvas = new_canvas(w, h, BG)
    cx = w / 2
    # subtle diagonal accent near the bottom
    band_h = max(4, int(h * 0.10))
    for i in range(band_h):
        fill_rect(canvas, w, h, int(w * 0.05), h - int(h * 0.16) + i, int(w * 0.95), h - int(h * 0.16) + i, CYAN, 40)
    # head ring in the upper third
    cy_head = h * 0.30
    fill_ring(canvas, w, h, cx, cy_head, w * 0.30, w * 0.245, CYAN, 255)
    fill_ring(canvas, w, h, cx, cy_head, w * 0.22, 0, CORE, 255)
    # vertical axis as the body line
    draw_axis(canvas, w, h, cx, h * 0.02, h * 0.98, w * 0.016, MAGENTA, 220)
    # light core node as the belly
    fill_ring(canvas, w, h, cx, h * 0.64, w * 0.11, 0, WHITE, 255)
    return encode_png(w, h, canvas)


def make_inapp_slot(w, h):
    """Tall slot placeholder for a wish-result item card background."""
    canvas = new_canvas(w, h, BG)
    cx = w / 2
    # faint vertical accent line
    draw_axis(canvas, w, h, cx, h * 0.02, h * 0.98, max(1, w * 0.03), MAGENTA, 70)
    # ring on the upper half
    cy = h * 0.30
    fill_ring(canvas, w, h, cx, cy, w * 0.34, w * 0.27, CYAN, 255)
    fill_ring(canvas, w, h, cx, cy, w * 0.24, 0, CORE, 255)
    # light core node below the ring
    fill_ring(canvas, w, h, cx, h * 0.68, w * 0.16, 0, WHITE, 220)
    return encode_png(w, h, canvas)


def main():
    import os
    here = os.path.dirname(os.path.abspath(__file__))
    root = os.path.dirname(here)
    out = [
        ('assets/icon/icon.png', make_icon(1024)),
        ('assets/icon/icon_ios.png', make_icon(1024)),
        ('assets/icon/icon_macos.png', make_icon(1024)),
        ('images/banner.png', make_banner(1024, 500)),
        # In-app placeholders: Shiori branding shown inside the running app.
        ('assets/others/paimon.png', make_inapp_mascot(298, 400)),
        ('assets/others/wish_banner_background.png', make_banner(1796, 986)),
        ('assets/others/wish_banner_button.png', make_banner(355, 88)),
        ('assets/others/wish_banner_standard.png', make_banner(1037, 540)),
        ('assets/others/wish_banner_wish_result_background.png', make_banner(1920, 1080)),
        ('assets/others/wish_banner_wish_result_item_background.png', make_inapp_slot(142, 614)),
    ]
    for rel, data in out:
        p = os.path.join(root, rel)
        with open(p, 'wb') as f:
            f.write(data)
        print('wrote', rel, len(data), 'bytes')


if __name__ == '__main__':
    main()
