#!/usr/bin/env python3
"""Mapa del mundo de Lordania (v1, base). Genera SVG y PNG.

Uso: python3 mapa_mundo.py [--zoom 1.5]   (deja mapa_lordania.png junto al script)
Necesita rsvg-convert o, si no lo hay, cairosvg (pip install cairosvg). Fuentes: Inter y DejaVu.
Guía que lo acompaña: lordania.md (las celdas que cita salen de esta cuadrícula).
Coordenadas del mapa en px locales (0..1400 × 0..1000), norte arriba.
Cuadrícula de referencia: columnas A..N (100 px), filas 1..10 (100 px).
"""
import html
import math
import os
import random
import shutil
import subprocess
import sys
import tempfile

W, H = 2000, 1432
MX, MY, MW, MH = 50, 120, 1400, 1000
FONT = "Inter, DejaVu Sans, sans-serif"
SERIF = "DejaVu Serif, serif"
GOLD = "#e8b84a"
TEAL = "#2fbf9b"
RED = "#ff5a44"
CYAN = "#5fd3e6"

out = []


def add(s):
    out.append(s)


def esc(t):
    return html.escape(t, quote=False)


def text(x, y, t, size=14, fill="#e9e4d4", weight="normal", anchor="start", family=FONT, italic=False,
         halo=False, spacing=0, opacity=1.0):
    st = ' font-style="italic"' if italic else ""
    hl = ' stroke="#070c0b" stroke-width="3.2" paint-order="stroke"' if halo else ""
    sp = ' letter-spacing="%s"' % spacing if spacing else ""
    op = ' opacity="%s"' % opacity if opacity != 1.0 else ""
    add('<text x="%.1f" y="%.1f" font-family="%s" font-size="%s" font-weight="%s" fill="%s" text-anchor="%s"%s%s%s%s>%s</text>'
        % (x, y, family, size, weight, fill, anchor, st, hl, sp, op, esc(t)))


def text_mix(x, y, segs, anchor="start"):
    s = '<text x="%.1f" y="%.1f" font-family="%s" text-anchor="%s" xml:space="preserve">' % (x, y, FONT, anchor)
    for seg in segs:
        t, size, fill = seg[0], seg[1], seg[2]
        weight = seg[3] if len(seg) > 3 else "normal"
        spacing = seg[4] if len(seg) > 4 else 0
        dx = seg[5] if len(seg) > 5 else 0
        s += '<tspan font-size="%s" fill="%s" font-weight="%s" letter-spacing="%s" dx="%s">%s</tspan>' % (size, fill, weight, spacing, dx, esc(t))
    add(s + '</text>')


def note(x, y, t, anchor="start", color="#d9d3c2", size=12.5):
    text(x, y, t, size=size, fill=color, anchor=anchor, italic=True, halo=True)


def smooth(pts, closed=False):
    n = len(pts)
    if n < 3:
        return "M %.1f %.1f " % pts[0] + " ".join("L %.1f %.1f" % p for p in pts[1:])
    d = "M %.1f %.1f" % pts[0]
    rng = range(n) if closed else range(n - 1)
    for i in rng:
        p0 = pts[i - 1] if (i > 0 or closed) else pts[i]
        p1 = pts[i]
        p2 = pts[(i + 1) % n]
        p3 = pts[(i + 2) % n] if (i + 2 < n or closed) else p2
        c1 = (p1[0] + (p2[0] - p0[0]) / 6, p1[1] + (p2[1] - p0[1]) / 6)
        c2 = (p2[0] - (p3[0] - p1[0]) / 6, p2[1] - (p3[1] - p1[1]) / 6)
        d += " C %.1f %.1f %.1f %.1f %.1f %.1f" % (c1 + c2 + p2)
    if closed:
        d += " Z"
    return d


def dentro(pt, poly):
    x, y = pt
    ins = False
    j = len(poly) - 1
    for i in range(len(poly)):
        xi, yi = poly[i]
        xj, yj = poly[j]
        if (yi > y) != (yj > y) and x < (xj - xi) * (y - yi) / (yj - yi + 1e-9) + xi:
            ins = not ins
        j = i
    return ins


def dist_seg(p, a, b):
    ax, ay = a
    bx, by = b
    px, py = p
    dx, dy = bx - ax, by - ay
    t = max(0, min(1, ((px - ax) * dx + (py - ay) * dy) / (dx * dx + dy * dy + 1e-9)))
    return math.hypot(px - (ax + t * dx), py - (ay + t * dy))


def cerca_de(p, lineas, d):
    for ln in lineas:
        for a, b in zip(ln, ln[1:]):
            if dist_seg(p, a, b) < d:
                return True
    return False


def celda(x, y):
    return "%s%d" % (chr(65 + int(x // 100)), int(y // 100) + 1)


# ---------------------------------------------------------------- geografía (coordenadas locales)
COSTA = [(250, -60), (250, 0), (238, 55), (262, 115), (228, 175), (252, 235), (218, 300), (244, 360), (212, 420),
         (236, 455), (298, 468), (348, 490), (334, 514), (292, 526), (234, 542), (204, 585), (228, 625), (272, 640),
         (302, 656), (268, 674), (216, 684), (204, 724), (236, 760), (302, 778), (362, 800), (394, 842), (398, 892),
         (374, 942), (326, 972), (276, 980), (250, 1060), (1460, 1060), (1460, -60)]
BRAZO = [(206, 742), (166, 796), (146, 866), (166, 934), (204, 962), (228, 930), (210, 884), (208, 822), (236, 776)]
BOSQUE = [(545, 790), (620, 742), (705, 760), (800, 772), (885, 748), (985, 762), (1075, 805), (1115, 885),
          (1100, 1010), (530, 1010), (515, 905)]
TUNDRA = [(1000, 255), (1120, 236), (1260, 244), (1410, 226), (1410, 730), (1280, 708), (1150, 690), (1045, 648),
          (992, 565), (1012, 470), (985, 380)]
ROJAS = [(318, 160), (420, 142), (552, 172), (598, 252), (566, 362), (506, 422), (410, 434), (322, 412), (304, 330),
         (306, 240)]
FIORDO = [(232, 425), (560, 432), (622, 472), (640, 560), (600, 640), (520, 690), (420, 722), (300, 702), (222, 640),
          (216, 500)]
VALLE = [(470, 662), (560, 612), (640, 602), (662, 652), (602, 722), (522, 782), (452, 802), (420, 762)]
LLANURA_GL = [(540, -20), (1420, -20), (1420, 178), (1300, 192), (1150, 172), (1000, 178), (850, 168), (700, 184),
              (600, 152)]
CIUDAD = [(720, 30), (860, 14), (1020, 22), (1160, 30), (1222, 70), (1202, 142), (1080, 162), (940, 160), (800, 152),
          (730, 120)]
RISCO = [(1252, 40), (1322, 18), (1384, 50), (1378, 122), (1322, 152), (1264, 132)]
MONTE_OCULTO = (905, 285)

# ---------------------------------------------------------------- caminos
P_TUTORIAL = [(700, 1000), (735, 935), (718, 872), (765, 830), (800, 797), (772, 754), (760, 714)]
P_CALZADA = [(760, 714), (760, 660), (760, 600), (760, 548), (760, 480), (760, 424)]
P_TUNDRA = [(772, 545), (860, 536), (950, 518), (1005, 502), (1080, 502), (1122, 506)]
P_CATEDRAL = [(1122, 506), (1170, 480), (1200, 452), (1214, 418)]
P_FIORDO = [(748, 542), (680, 530), (600, 516), (520, 516), (440, 538)]
P_ATALAYA = [(440, 538), (405, 520), (376, 508)]
P_VALLE = [(752, 556), (720, 574), (650, 612), (575, 662), (500, 726), (464, 766)]
P_CUEVA = [(464, 766), (440, 794), (424, 826)]
P_RUTA = [(760, 424), (750, 384), (722, 348), (690, 330)]
P_RUTA_O = [(690, 330), (600, 324), (520, 326), (456, 326)]
P_RUTA_E = [(690, 330), (760, 348), (806, 354), (832, 352)]
P_SILVA_M = [(456, 326), (410, 290), (372, 248), (352, 214)]
P_REAL = [(690, 330), (676, 276), (668, 244)]
P_REAL_CORTADO = [(668, 244), (688, 200), (730, 168), (770, 150)]
P_OCULTO = [(832, 352), (866, 312), (900, 290), (936, 262), (930, 222)]
P_PASO = [(930, 222), (908, 196), (930, 176), (962, 160), (976, 150)]
P_CIUDAD = [(976, 150), (976, 120), (976, 98)]
P_PUENTE = [(1212, 96), (1262, 92)]
P_CASTILLO = [(1262, 92), (1300, 82), (1318, 70)]
CAMINOS = [P_TUTORIAL, P_CALZADA, P_TUNDRA, P_CATEDRAL, P_FIORDO, P_ATALAYA, P_VALLE, P_CUEVA, P_RUTA, P_RUTA_O,
           P_RUTA_E, P_SILVA_M, P_REAL, P_OCULTO, P_PASO]

# ---------------------------------------------------------------- lugares
ESTATUAS = {
    "Poblado de refugiados": (760, 652),
    "Aldea de la Catedral": (1118, 514),
    "Pueblo de la Atalaya": (424, 552),
    "Pueblo pesquero": (452, 846),
    "Aldea silvafauz": (446, 340),
    "Aldea rume": (872, 304),
    "Galen Lorian": (976, 94),
}
MEMORIALES = [(788, 776), (742, 708), (952, 530), (1090, 518), (500, 530), (458, 556), (532, 708), (444, 822),
              (734, 362), (488, 338), (850, 330), (918, 204), (958, 168), (1250, 106)]
NOBLES = {  # posición del noble / jefe
    "Obispo": (1215, 394), "Princesa": (372, 466), "Príncipe": (282, 900), "Capitán": (350, 190),
    "Herborista": (950, 246), "Rey y Reina": (1316, 26),
}
ZONAS = [  # n, nombre, posición del número
    (1, "Bosque Profundo", (905, 875)),
    (2, "Poblado de refugiados", (816, 672)),
    (3, "Camino de la tundra", (905, 504)),
    (4, "Catedral del Aullido", (1268, 430)),
    (5, "Camino del fiordo", (645, 496)),
    (6, "Atalaya Onírica", (400, 476)),
    (7, "Valle y cueva", (588, 694)),
    (8, "Cementerio de Barcos", (316, 812)),
    (9, "Ruta de montaña", (792, 384)),
    (10, "Región de los Silvafauces", (476, 268)),
    (11, "Aldea Rume", (846, 286)),
    (12, "Bosque de los Centinelas", (978, 262)),
    (13, "Paso de montaña", (888, 182)),
    (14, "Galen Lorian", (1050, 60)),
    (15, "Castillo de Galen Lorian", (1352, 168)),
]


# ---------------------------------------------------------------- iconos
def ico_estatua(x, y, r=10):
    s = '<circle cx="%.1f" cy="%.1f" r="%.1f" fill="url(#halo_blanco)"/>' % (x, y, r * 2.6)
    s += '<circle cx="%.1f" cy="%.1f" r="%.1f" fill="#18242a" stroke="#eef5ff" stroke-width="2"/>' % (x, y, r)
    s += ('<path d="M %.1f %.1f C %.1f %.1f %.1f %.1f %.1f %.1f C %.1f %.1f %.1f %.1f %.1f %.1f Z" fill="#ffffff"/>'
          % (x, y - r * 0.68, x + r * 0.5, y - r * 0.15, x + r * 0.45, y + r * 0.45, x, y + r * 0.55,
             x - r * 0.45, y + r * 0.45, x - r * 0.5, y - r * 0.15, x, y - r * 0.68))
    return s


def ico_memorial(x, y, r=6.5):
    return ('<polygon points="%.1f,%.1f %.1f,%.1f %.1f,%.1f %.1f,%.1f" fill="%s" stroke="#ffffff" stroke-width="1.6"/>'
            % (x, y - r, x + r, y, x, y + r, x - r, y, TEAL))


def ico_corona(x, y, k=1.0):
    pts = [(-9, 5), (-9, -3), (-5, 1), (0, -7), (5, 1), (9, -3), (9, 5)]
    p = " ".join("%.1f,%.1f" % (x + a * k, y + b * k) for a, b in pts)
    return ('<polygon points="%s" fill="%s" stroke="#2a1d06" stroke-width="%.1f" stroke-linejoin="round"/>'
            % (p, GOLD, 1.4 * k) + '<circle cx="%.1f" cy="%.1f" r="%.1f" fill="#b8433a"/>' % (x, y + 1.5 * k, 1.8 * k))


def ico_numero(x, y, n, r=13):
    return ('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="%s" stroke="#0b1612" stroke-width="2"/>' % (x, y, r, GOLD) +
            '<text x="%.1f" y="%.1f" font-family="%s" font-size="%d" font-weight="700" fill="#14110a" text-anchor="middle">%d</text>'
            % (x, y + r * 0.36, FONT, int(r * 1.05) if n < 10 else int(r * 0.92), n))


def ico_cierre(x, y, ang=0, largo=30):
    a = math.radians(ang)
    dx, dy = math.cos(a) * largo / 2, math.sin(a) * largo / 2
    s = '<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="#1a0b08" stroke-width="9" stroke-linecap="round"/>' % (x - dx, y - dy, x + dx, y + dy)
    s += '<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="%s" stroke-width="5" stroke-linecap="round"/>' % (x - dx, y - dy, x + dx, y + dy, RED)
    return s


def ico_candado(x, y):
    return ('<path d="M %.1f %.1f v -4 a 4 4 0 0 1 8 0 v 4" fill="none" stroke="#ffd2c8" stroke-width="1.8"/>' % (x - 4, y - 1) +
            '<rect x="%.1f" y="%.1f" width="11" height="8" rx="1.5" fill="%s" stroke="#1a0b08" stroke-width="1.2"/>' % (x - 5.5, y - 1.5, RED))


def ico_aullido(x, y, k=1.0):
    s = ""
    for i, (rr, op) in enumerate([(16, .55), (11, .75), (6, .95)]):
        rr *= k
        s += ('<path d="M %.1f %.1f a %.1f %.1f 0 1 1 %.1f %.1f" fill="none" stroke="#a9cfe2" stroke-width="2.2" opacity="%.2f" stroke-linecap="round"/>'
              % (x - rr, y, rr, rr * 0.8, rr * 1.6, rr * 0.5, op))
    return s


def ico_ruina(x, y, k=1.0):
    return ('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="#8f826a" stroke="#2c261c" stroke-width="1.2"/>'
            % (x - 3.5 * k, y - 3.5 * k, 7 * k, 7 * k) +
            '<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="#2c261c" stroke-width="1"/>' % (x - 3.5 * k, y - 1 * k, x + 3.5 * k, y - 2.5 * k))


def ico_anillos(x, y, k=1.0):
    s = '<circle cx="%.1f" cy="%.1f" r="%.1f" fill="#1b1a17" stroke="#2a2520" stroke-width="2"/>' % (x, y, 12 * k)
    for rr in (10, 6.5, 3):
        s += '<circle cx="%.1f" cy="%.1f" r="%.1f" fill="none" stroke="#d9b86a" stroke-width="1.6"/>' % (x, y, rr * k)
    return s


def ico_derrumbe(x, y):
    s = ""
    for dx, dy, r in [(-8, 4, 5), (3, -2, 6), (9, 6, 4), (-2, 8, 4)]:
        s += '<circle cx="%.1f" cy="%.1f" r="%.1f" fill="#5d636a" stroke="#2b2f33" stroke-width="1.2"/>' % (x + dx, y + dy, r)
    s += ('<path d="M %.1f %.1f L %.1f %.1f M %.1f %.1f L %.1f %.1f" stroke="%s" stroke-width="3.2" stroke-linecap="round"/>'
          % (x - 9, y - 9, x + 9, y + 9, x + 9, y - 9, x - 9, y + 9, RED))
    return s


def ico_atajo(a, b, curva=18):
    (x1, y1), (x2, y2) = a, b
    mx, my = (x1 + x2) / 2, (y1 + y2) / 2
    dx, dy = x2 - x1, y2 - y1
    L = math.hypot(dx, dy) + 1e-9
    cx, cy = mx - dy / L * curva, my + dx / L * curva
    s = ('<path d="M %.1f %.1f Q %.1f %.1f %.1f %.1f" fill="none" stroke="%s" stroke-width="2.2" stroke-dasharray="5 4"/>'
         % (x1, y1, cx, cy, x2, y2, CYAN))
    ang = math.atan2(y2 - cy, x2 - cx)
    p1 = (x2 - 8 * math.cos(ang - .45), y2 - 8 * math.sin(ang - .45))
    p2 = (x2 - 8 * math.cos(ang + .45), y2 - 8 * math.sin(ang + .45))
    s += '<polygon points="%.1f,%.1f %.1f,%.1f %.1f,%.1f" fill="%s"/>' % (x2, y2, p1[0], p1[1], p2[0], p2[1], CYAN)
    return s


def camino(pts, tipo="normal"):
    d = smooth(pts)
    if tipo == "normal":
        add('<path d="%s" fill="none" stroke="#14110c" stroke-width="9" stroke-linecap="round" stroke-linejoin="round" opacity="0.85"/>' % d)
        add('<path d="%s" fill="none" stroke="#b39a6e" stroke-width="4.2" stroke-linecap="round" stroke-linejoin="round"/>' % d)
    elif tipo == "calzada":
        add('<path d="%s" fill="none" stroke="#14110c" stroke-width="11" stroke-linecap="round" opacity="0.85"/>' % d)
        add('<path d="%s" fill="none" stroke="#8f826a" stroke-width="6.5" stroke-linecap="round"/>' % d)
        add('<path d="%s" fill="none" stroke="#c9b48a" stroke-width="4.5" stroke-dasharray="5 3"/>' % d)
    elif tipo == "secreto":
        add('<path d="%s" fill="none" stroke="#14110c" stroke-width="7" stroke-linecap="round" opacity="0.8"/>' % d)
        add('<path d="%s" fill="none" stroke="#c9b48a" stroke-width="3" stroke-dasharray="2 6" stroke-linecap="round"/>' % d)
    elif tipo == "cortado":
        add('<path d="%s" fill="none" stroke="#7a7266" stroke-width="3" stroke-dasharray="7 6" opacity="0.8"/>' % d)


def placa(cx, y, nombre, sub, ancho=None):
    w1 = len(nombre) * 10.4 + 24
    w2 = len(sub) * 6.3 + 24
    w = ancho or max(w1, w2)
    add('<rect x="%.1f" y="%.1f" width="%.1f" height="42" rx="6" fill="#0c1110" fill-opacity="0.86" stroke="#3a4640" stroke-width="1"/>'
        % (cx - w / 2, y, w))
    text(cx, y + 18, nombre, size=15, fill="#efe6cf", weight="700", anchor="middle", spacing=1.2)
    text(cx, y + 34, sub, size=11.5, fill="#a9b3ac", anchor="middle")


# ---------------------------------------------------------------- SVG
add('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d">' % (W, H, W, H))
add('''<defs>
<radialGradient id="halo_blanco"><stop offset="0" stop-color="#ffffff" stop-opacity="0.35"/><stop offset="1" stop-color="#ffffff" stop-opacity="0"/></radialGradient>
<radialGradient id="halo_violeta"><stop offset="0" stop-color="#7a45b8" stop-opacity="0.55"/><stop offset="1" stop-color="#7a45b8" stop-opacity="0"/></radialGradient>
<radialGradient id="halo_verde"><stop offset="0" stop-color="#5fcf7a" stop-opacity="0.45"/><stop offset="1" stop-color="#5fcf7a" stop-opacity="0"/></radialGradient>
<radialGradient id="halo_hielo"><stop offset="0" stop-color="#bfe2f2" stop-opacity="0.45"/><stop offset="1" stop-color="#bfe2f2" stop-opacity="0"/></radialGradient>
<clipPath id="recorte"><rect x="0" y="0" width="%d" height="%d" rx="4"/></clipPath>
<pattern id="olas" width="46" height="26" patternUnits="userSpaceOnUse"><path d="M 2 14 q 6 -6 12 0 q 6 6 12 0" fill="none" stroke="#2a4a5e" stroke-width="1.3" opacity="0.55"/></pattern>
</defs>''' % (MW, MH))
add('<rect width="%d" height="%d" fill="#0a0f0e"/>' % (W, H))

# título
text(MX, 62, "LORDANIA — MAPA DEL MUNDO", size=38, fill="#efe6cf", weight="700", family=SERIF, spacing=2)
text(MX, 94, "Esquema base (v1, 13-12-2026) · no a escala · nombres provisionales · cuadrícula de referencia A–N × 1–10 · norte arriba",
     size=16, fill="#a9b0a8")

# cuadrícula exterior
for i in range(14):
    text(MX + i * 100 + 50, MY - 8, chr(65 + i), size=13, fill="#8d968f", anchor="middle", weight="600")
for j in range(10):
    text(MX - 14, MY + j * 100 + 55, str(j + 1), size=13, fill="#8d968f", anchor="middle", weight="600")

add('<g transform="translate(%d %d)" clip-path="url(#recorte)">' % (MX, MY))
# mar
add('<rect x="0" y="0" width="%d" height="%d" fill="#0d2130"/>' % (MW, MH))
add('<rect x="0" y="0" width="%d" height="%d" fill="url(#olas)"/>' % (MW, MH))
# tierra
add('<path d="%s" fill="#2a332b" stroke="#c9b48a" stroke-width="2" stroke-opacity="0.35"/>' % smooth(COSTA, closed=True))
add('<path d="%s" fill="#2a332b" stroke="#c9b48a" stroke-width="2" stroke-opacity="0.35"/>' % smooth(BRAZO, closed=True))
# regiones
add('<path d="%s" fill="#24342d" opacity="0.95"/>' % smooth(FIORDO, closed=True))
add('<path d="%s" fill="#2f3a2a" opacity="0.9"/>' % smooth(VALLE, closed=True))
add('<path d="%s" fill="#5b3221" opacity="0.95"/>' % smooth(ROJAS, closed=True))
add('<path d="%s" fill="#55636d" opacity="0.95"/>' % smooth(TUNDRA, closed=True))
add('<path d="%s" fill="#132a1f"/>' % smooth(BOSQUE, closed=True))
add('<path d="%s" fill="#221d29"/>' % smooth(LLANURA_GL, closed=True))

rnd = random.Random(7)
# tundra: escarcha
for _ in range(520):
    p = (rnd.uniform(985, 1400), rnd.uniform(230, 730))
    if dentro(p, TUNDRA):
        add('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="#c7d3da" opacity="%.2f"/>' % (p[0], p[1], rnd.uniform(0.8, 2.0), rnd.uniform(0.2, 0.55)))
# borde de la meseta
add('<path d="%s" fill="none" stroke="#1e2428" stroke-width="5" stroke-dasharray="3 5" opacity="0.8"/>'
    % smooth([(1000, 255), (985, 380), (1012, 470), (992, 565), (1045, 648), (1150, 690)]))
add('<circle cx="1215" cy="440" r="150" fill="url(#halo_hielo)"/>')

# tierras rojas: mesetas
for _ in range(16):
    x, y = rnd.uniform(330, 580), rnd.uniform(175, 420)
    if not dentro((x, y), ROJAS) or math.hypot(x - 350, y - 210) < 60 or math.hypot(x - 446, y - 330) < 40:
        continue
    w, h = rnd.uniform(16, 30), rnd.uniform(8, 14)
    add('<polygon points="%.1f,%.1f %.1f,%.1f %.1f,%.1f %.1f,%.1f" fill="#7a4128" stroke="#3a1c10" stroke-width="1.2"/>'
        % (x - w / 2, y, x - w / 3, y - h, x + w / 3, y - h, x + w / 2, y))
    add('<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="#a5603c" stroke-width="1.5"/>' % (x - w / 3, y - h, x + w / 3, y - h))

# montañas
def montana(x, y, w, h, claro="#4d4a43", oscuro="#2c2a26", nieve=True):
    add('<polygon points="%.1f,%.1f %.1f,%.1f %.1f,%.1f" fill="%s"/>' % (x - w / 2, y, x, y - h, x + w * 0.05, y, claro))
    add('<polygon points="%.1f,%.1f %.1f,%.1f %.1f,%.1f" fill="%s"/>' % (x + w * 0.05, y, x, y - h, x + w / 2, y, oscuro))
    if nieve and h > 42:
        k = 0.3
        add('<polygon points="%.1f,%.1f %.1f,%.1f %.1f,%.1f %.1f,%.1f" fill="#c9d2d8" opacity="0.85"/>'
            % (x - w / 2 * k, y - h * (1 - k), x, y - h, x + w / 2 * k, y - h * (1 - k), x, y - h * (1 - k * 0.6)))


lista = []
for gy in range(178, 420, 34):
    for gx in range(236, 1410, 44):
        x, y = gx + rnd.uniform(-14, 14), gy + rnd.uniform(-10, 10)
        if dentro((x, y), ROJAS) or dentro((x, y + 10), TUNDRA) and y > 250:
            continue
        if math.hypot(x - MONTE_OCULTO[0], (y - MONTE_OCULTO[1]) * 1.3) < 118:
            continue
        if y > 390 and not (x < 320 or 560 < x < 990):
            continue
        if not dentro((x, y), COSTA):
            continue
        if cerca_de((x, y - 12), [P_RUTA, P_RUTA_O, P_RUTA_E, P_REAL, P_PASO], 16):
            continue
        lista.append((y, x))
# montañas de la costa del fiordo
for gy in range(40, 430, 36):
    x, y = 290 + rnd.uniform(-20, 12), gy + rnd.uniform(-8, 8)
    if dentro((x, y), COSTA) and not dentro((x, y), ROJAS):
        lista.append((y, x))
for y, x in sorted(lista):
    montana(x, y, rnd.uniform(44, 70), rnd.uniform(32, 60))

# el monte oculto de los Centinelas
mx, my = MONTE_OCULTO
add('<ellipse cx="%d" cy="%d" rx="125" ry="95" fill="url(#halo_verde)"/>' % (mx, my))
for dx, dy, w, h in [(-62, 40, 90, 92), (58, 42, 96, 98), (-8, 26, 140, 150), (34, 60, 80, 70), (-40, 66, 76, 64)]:
    montana(mx + dx, my + dy, w, h, "#47504a", "#262b28")
add('<ellipse cx="%d" cy="%d" rx="70" ry="44" fill="#173a26" fill-opacity="0.82" stroke="#5fcf7a" stroke-width="1.6" stroke-dasharray="4 4"/>' % (mx + 10, my - 2))
for _ in range(60):
    a, r = rnd.uniform(0, 2 * math.pi), rnd.uniform(0, 1)
    x, y = mx + 10 + math.cos(a) * 62 * math.sqrt(r), my - 2 + math.sin(a) * 38 * math.sqrt(r)
    if math.hypot(x - 872, y - 304) < 16:
        continue
    add('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="%s"/>' % (x, y, rnd.uniform(3, 6), rnd.choice(["#2f6b3f", "#3b7f4a", "#25573a"])))

# Silvafauces: el pico de su mazmorra
montana(352, 236, 110, 92, "#8a4a2e", "#4a2516")

# bosque profundo
for _ in range(1300):
    p = (rnd.uniform(515, 1115), rnd.uniform(740, 1000))
    if not dentro(p, BOSQUE) or cerca_de(p, [P_TUTORIAL], 16):
        continue
    if math.hypot(p[0] - 790, p[1] - 795) < 26:
        continue
    r = rnd.uniform(7, 13)
    c = rnd.choice(["#173b2c", "#1d4634", "#12301f", "#1a3f2a"])
    add('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="%s" stroke="#0a1a12" stroke-width="1"/>' % (p[0], p[1], r, c))
    add('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="#2c5a40" opacity="0.5"/>' % (p[0] - r * .3, p[1] - r * .3, r * .45))

# pinos del fiordo y del valle
for _ in range(240):
    p = (rnd.uniform(220, 660), rnd.uniform(430, 800))
    if not (dentro(p, FIORDO) or dentro(p, VALLE)) or not dentro(p, COSTA):
        continue
    if cerca_de(p, [P_FIORDO, P_ATALAYA, P_VALLE, P_CUEVA], 14):
        continue
    if math.hypot(p[0] - 430, p[1] - 545) < 34 or math.hypot(p[0] - 372, p[1] - 500) < 26:
        continue
    s = rnd.uniform(5, 8)
    add('<polygon points="%.1f,%.1f %.1f,%.1f %.1f,%.1f" fill="#1c3a2b" stroke="#0c1a12" stroke-width="0.8"/>'
        % (p[0], p[1] - s * 1.6, p[0] + s, p[1] + s * 0.6, p[0] - s, p[1] + s * 0.6))

# Galen Lorian: halo, murallas, manzanas
add('<ellipse cx="975" cy="90" rx="330" ry="150" fill="url(#halo_violeta)"/>')
add('<path d="%s" fill="#2d2735" stroke="#6b5b7b" stroke-width="3"/>' % smooth(CIUDAD, closed=True))
for _ in range(420):
    x, y = rnd.uniform(722, 1222), rnd.uniform(14, 162)
    if not dentro((x, y), CIUDAD) or math.hypot(x - 976, y - 94) < 30:
        continue
    if abs(x - 976) < 5 or abs(y - 94) < 4 or abs((x - 976) - (y - 94) * 1.6) < 6 or abs((x - 976) + (y - 94) * 1.6) < 6:
        continue
    w, h = rnd.uniform(6, 13), rnd.uniform(5, 10)
    add('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="%s" stroke="#17131c" stroke-width="0.8"/>'
        % (x, y, w, h, rnd.choice(["#4a4054", "#3e3647", "#544a5e", "#382f40"])))
add('<circle cx="976" cy="94" r="30" fill="#3a3344" stroke="#8a7a9a" stroke-width="1.5"/>')
for x, y in [(790, 128), (806, 120), (782, 116)]:
    add(ico_ruina(x, y, 1.1))
note(812, 140, "cimientos drazgos", size=11.5, color="#cfc2a4")
# el risco y el castillo
add('<path d="%s" fill="#2b2730" stroke="#5c5266" stroke-width="2"/>' % smooth(RISCO, closed=True))
add('<rect x="1296" y="62" width="44" height="40" fill="#3c3446" stroke="#a08fb6" stroke-width="1.5"/>')
for tx in (1290, 1336):
    add('<rect x="%d" y="52" width="12" height="54" fill="#4a405a" stroke="#a08fb6" stroke-width="1.2"/>' % tx)
    add('<polygon points="%d,52 %d,38 %d,52" fill="#6b4fa0"/>' % (tx, tx + 6, tx + 12))
add('<rect x="1310" y="48" width="16" height="20" fill="#4a405a" stroke="#a08fb6" stroke-width="1.2"/>')

# el cementerio de barcos: bahía, remolino y pecios
add('<ellipse cx="292" cy="884" rx="62" ry="74" fill="#0f2a3a" opacity="0.6"/>')
for i, r in enumerate([34, 25, 16, 8]):
    add('<path d="M %.1f %.1f a %.1f %.1f 0 1 1 %.1f %.1f" fill="none" stroke="#4c7a92" stroke-width="1.6" opacity="%.2f"/>'
        % (262 - r, 892, r, r * 0.85, r * 1.7, r * 0.6, 0.5 + i * 0.12))
for x, y, ang, tipo in [(250, 830, 30, "drakkar"), (330, 846, -20, "trirreme"), (232, 946, 70, "nave"), (352, 920, 110, "drakkar"),
                        (300, 960, 10, "trirreme"), (220, 880, 95, "nave"), (334, 882, 60, "nave"), (276, 806, -50, "trirreme")]:
    g = '<g transform="translate(%.1f %.1f) rotate(%.1f)">' % (x, y, ang)
    g += '<path d="M -14 0 Q -10 -6 0 -6 Q 12 -6 15 0 Q 12 6 0 6 Q -10 6 -14 0 Z" fill="#5e4630" stroke="#24180e" stroke-width="1.2"/>'
    if tipo == "drakkar":
        g += '<path d="M 15 0 q 6 -3 3 -9" fill="none" stroke="#5e4630" stroke-width="2.2"/>'
    if tipo == "trirreme":
        g += '<path d="M -8 -6 v -4 M -2 -6 v -4 M 4 -6 v -4 M -8 6 v 4 M -2 6 v 4 M 4 6 v 4" stroke="#24180e" stroke-width="1.2"/>'
    if tipo == "nave":
        g += '<line x1="0" y1="-5" x2="0" y2="5" stroke="#24180e" stroke-width="2"/>'
    g += '</g>'
    add(g)

# acantilados y cueva
add('<ellipse cx="462" cy="768" rx="11" ry="8" fill="#050606" stroke="#55524a" stroke-width="2"/>')

# ---------------------------------------------------------------- caminos
camino(P_TUTORIAL)
camino(P_CALZADA, "calzada")
for p in (P_TUNDRA, P_CATEDRAL, P_FIORDO, P_ATALAYA, P_VALLE, P_RUTA_O, P_SILVA_M, P_REAL):
    camino(p)
camino(P_RUTA, "calzada")
camino(P_RUTA_E)
camino(P_CUEVA, "secreto")
camino(P_OCULTO, "secreto")
camino(P_PASO, "secreto")
camino(P_REAL_CORTADO, "cortado")
camino(P_CIUDAD)
camino(P_PUENTE, "calzada")
camino(P_CASTILLO)

# ruinas drazgas
for x, y in [(784, 800), (806, 790), (796, 812), (818, 806), (774, 786)]:
    add(ico_ruina(x, y, 1.2))
for x, y in [(744, 610), (776, 610), (744, 680), (776, 690), (644, 450), (1060, 420), (540, 596), (1180, 620), (600, 880)]:
    add(ico_ruina(x, y))
# el cruce: plaza drazga
add('<circle cx="760" cy="548" r="22" fill="none" stroke="#c9b48a" stroke-width="2" stroke-dasharray="3 4"/>')
for a in range(0, 360, 60):
    add(ico_ruina(760 + 22 * math.cos(math.radians(a)), 548 + 22 * math.sin(math.radians(a)), 0.9))
# puertas de piedra drazgas
add('<rect x="738" y="404" width="10" height="24" fill="#8f826a" stroke="#2c261c" stroke-width="1.5"/>')
add('<rect x="772" y="404" width="10" height="24" fill="#8f826a" stroke="#2c261c" stroke-width="1.5"/>')
add(ico_cierre(760, 418, 0, 26))
add(ico_candado(760, 404))

# el poblado de refugiados
add('<circle cx="760" cy="652" r="42" fill="#3a3326" fill-opacity="0.55" stroke="#8a6a44" stroke-width="2" stroke-dasharray="2 3"/>')
for x, y in [(736, 632), (786, 634), (734, 670), (786, 674), (760, 684), (748, 622), (775, 622)]:
    add('<polygon points="%.1f,%.1f %.1f,%.1f %.1f,%.1f" fill="#a58c62" stroke="#3a2c18" stroke-width="1"/>' % (x - 6, y + 4, x, y - 6, x + 6, y + 4))
for x, y, t in [(686, 640, "ruinas"), (842, 614, "arena"), (690, 690, "cripta")]:
    add('<circle cx="%.1f" cy="%.1f" r="5" fill="#3a3326" stroke="#c9b48a" stroke-width="1.4"/>' % (x, y))
    note(x, y + 17, t, anchor="middle", size=11, color="#cfc2a4")

# aldeas (chozas)
def chozas(lst, color="#8a7356"):
    for x, y in lst:
        add('<rect x="%.1f" y="%.1f" width="9" height="7" fill="%s" stroke="#1d150d" stroke-width="1"/>' % (x - 4.5, y - 3.5, color))
        add('<polygon points="%.1f,%.1f %.1f,%.1f %.1f,%.1f" fill="#4a3a2a"/>' % (x - 6, y - 3, x, y - 8, x + 6, y - 3))


chozas([(1104, 498), (1134, 494), (1106, 528), (1140, 522)], "#7d8a92")
chozas([(440, 532), (458, 548), (436, 568)])
chozas([(470, 840), (468, 862), (436, 870), (456, 880)], "#6d6a60")
for x, y in [(398, 856), (394, 876)]:  # muelles
    add('<line x1="%d" y1="%d" x2="%d" y2="%d" stroke="#7a6040" stroke-width="3"/>' % (x + 22, y, x - 4, y))
for x, y in [(428, 322), (462, 318), (432, 352), (466, 350)]:  # chozas silvafauces, con púas
    add('<polygon points="%.1f,%.1f %.1f,%.1f %.1f,%.1f" fill="#a5603c" stroke="#3a1c10" stroke-width="1"/>' % (x - 8, y + 5, x, y - 9, x + 8, y + 5))
    add('<path d="M %.1f %.1f l -4 -6 M %.1f %.1f l 4 -6" stroke="#e2cd98" stroke-width="1.4"/>' % (x - 4, y - 3, x + 4, y - 3))

# el monte y la catedral
add('<ellipse cx="1215" cy="446" rx="60" ry="40" fill="#6c7a84" stroke="#2b3236" stroke-width="2"/>')
add('<path d="M 1172 462 Q 1215 480 1250 450 Q 1235 425 1200 430 Q 1222 418 1215 410" fill="none" stroke="#b39a6e" stroke-width="2" stroke-dasharray="3 3"/>')
add('<rect x="1200" y="396" width="30" height="20" fill="#525a66" stroke="#c9d2d8" stroke-width="1.2"/>')
for tx in (1200, 1224):
    add('<polygon points="%d,396 %d,378 %d,396" fill="#3a414b" stroke="#c9d2d8" stroke-width="1"/>' % (tx, tx + 3, tx + 6))

# la torre de la Atalaya
add('<circle cx="372" cy="490" r="34" fill="none" stroke="#9a6be0" stroke-width="1.8" stroke-dasharray="3 4" opacity="0.9"/>')
add('<rect x="366" y="470" width="12" height="38" fill="#6b6f78" stroke="#1f2228" stroke-width="1.4"/>')
add('<polygon points="363,472 372,452 381,472" fill="#4a3f66" stroke="#1f2228" stroke-width="1.2"/>')
add('<rect x="369" y="478" width="5" height="6" fill="#d8c8ff" opacity="0.8"/>')

# puerta rúnica
add(ico_anillos(832, 352))
add(ico_cierre(818, 366, 45, 18))

# mazmorras (contorno)
def mazmorra(svg):
    add(svg.replace("/>", ' fill="#7a1f2b" fill-opacity="0.12" stroke="#d0604f" stroke-width="2" stroke-dasharray="6 4"/>'))


mazmorra('<circle cx="1215" cy="420" r="44"/>')
mazmorra('<ellipse cx="292" cy="884" rx="70" ry="88"/>')
mazmorra('<ellipse cx="352" cy="206" rx="58" ry="46"/>')
mazmorra('<ellipse cx="944" cy="262" rx="40" ry="30"/>')
mazmorra('<path d="%s"/>' % smooth(RISCO, closed=True))

# atajos
for a, b in [((1196, 432), (1132, 502)), ((380, 500), (418, 540)), ((330, 906), (440, 868)), ((372, 236), (436, 318)),
             ((930, 278), (884, 300))]:
    add(ico_atajo(a, b))

# cierres
add(ico_aullido(570, 498))
add(ico_cierre(572, 516, 90, 24))
add(ico_aullido(612, 618))
add(ico_cierre(614, 636, 40, 24))
add(ico_derrumbe(668, 242))
add(ico_cierre(1238, 94, 90, 22))
add(ico_candado(1238, 78))

# memoriales, estatuas, nobles
for x, y in MEMORIALES:
    add(ico_memorial(x, y))
for nombre, (x, y) in ESTATUAS.items():
    add(ico_estatua(x, y))
for nombre, (x, y) in NOBLES.items():
    add(ico_corona(x, y, 1.15))
add(ico_corona(1340, 26, 1.15))  # el segundo (rey y reina)

# notas del mapa
note(560, 476, "el Aullido", anchor="middle", color="#bfe2f2")
note(592, 622, "el Aullido", anchor="end", color="#bfe2f2")
note(876, 562, "camino de la tundra", color="#d9d3c2")
note(470, 500, "camino del fiordo", anchor="middle")
note(520, 760, "valle", anchor="middle")
note(400, 794, "cueva", anchor="middle")
note(796, 430, "puertas drazgas · 2 sellos", color="#ffcfc6")
note(700, 400, "ruta de montaña", anchor="end")
note(820, 386, "puerta rúnica de anillos", color="#e8d29a")
note(656, 236, "camino real cortado", anchor="end", color="#ffcfc6")
note(1012, 206, "paso de montaña (secreto)", color="#d9d3c2")
note(1238, 128, "5 llamas + estatua", anchor="middle", color="#ffcfc6")
note(372, 438, "la torre · pesadilla", anchor="middle", color="#d8c8ff")
note(262, 990, "remolino", anchor="middle", color="#9fc3d8")
note(990, 132, "plaza de la diosa", color="#e7dcf2")
note(1000, 286, "dentro de la montaña", color="#bfe9c9", size=11.5)
note(60, 560, "mar", color="#6f93a8", size=14)
note(786, 822, "ruinas drazgas", color="#cfc2a4")
note(722, 922, "tutorial 01 (hecho)", anchor="end", color="#cfc2a4")
note(720, 760, "mago negro", anchor="end", color="#d9d3c2")
note(783, 556, "cruce", color="#cfc2a4")

# placas de zona
placa(860, 950, "BOSQUE PROFUNDO", "tutorial · bosque → ruinas drazgas → mago negro")
placa(936, 690, "POBLADO DE REFUGIADOS", "la demo · estatua · corte en el exilio")
placa(1262, 570, "CATEDRAL DEL AULLIDO", "tundra · aldea al pie del monte · Obispo")
placa(400, 610, "ATALAYA ONÍRICA", "fiordo · pueblo y torre · Princesa")
placa(470, 944, "CEMENTERIO DE BARCOS", "bahía · pueblo pesquero · Príncipe")
placa(452, 100, "REGIÓN DE LOS SILVAFAUCES", "tierras rojas · aldea + montaña · Capitán")
placa(1110, 322, "BOSQUE DE LOS CENTINELAS", "montaña oculta · aldea rume + bosque · Herborista")
placa(640, 18, "GALEN LORIAN", "capital caída · exploración libre")
placa(1300, 186, "CASTILLO", "Rey y Reina · final")

for n, nombre, (x, y) in ZONAS:
    add(ico_numero(x, y, n))

# rosa de los vientos
add('<circle cx="1352" cy="946" r="24" fill="#0c1110" fill-opacity="0.8" stroke="#3a4640"/>')
add('<polygon points="1352,926 1359,948 1352,943 1345,948" fill="%s"/>' % GOLD)
add('<polygon points="1352,966 1359,948 1352,953 1345,948" fill="#6d7570"/>')
text(1352, 916, "N", size=13, fill="#d9d3c2", anchor="middle", weight="700")
add('</g>')
add('<rect x="%d" y="%d" width="%d" height="%d" rx="4" fill="none" stroke="#3a4640" stroke-width="1.5"/>' % (MX, MY, MW, MH))

# ---------------------------------------------------------------- panel derecho
PX, PY, PW = 1478, MY, 492
add('<rect x="%d" y="%d" width="%d" height="%d" rx="8" fill="#0e1413" stroke="#26302c"/>' % (PX, PY, PW, MH))
text_mix(PX + 20, PY + 34, [("RECORRIDO", 17, GOLD, "700", 2), ("   orden de juego · 5–6 y 7–8 en cualquier orden", 12, "#8d968f")])
recorrido = [
    ("Bosque Profundo", "tutorial"),
    ("Poblado de refugiados", "la demo"),
    ("Camino de la tundra", "abierto desde el inicio"),
    ("Catedral del Aullido", "Obispo"),
    ("Camino del fiordo", "tras la Catedral"),
    ("Atalaya Onírica", "Princesa · sello"),
    ("Valle y cueva", "tras la Catedral"),
    ("Cementerio de Barcos", "Príncipe · sello"),
    ("Ruta de montaña", "pide los 2 sellos"),
    ("Región de los Silvafauces", "Capitán"),
    ("Aldea Rume", "tras la puerta rúnica"),
    ("Bosque de los Centinelas", "Herborista"),
    ("Paso de montaña", "el camino secreto"),
    ("Galen Lorian", "exploración libre"),
    ("Castillo de Galen Lorian", "Rey y Reina"),
]
for i, (nom, sub) in enumerate(recorrido):
    y = PY + 66 + i * 27.5
    add(ico_numero(PX + 32, y - 5, i + 1, r=11))
    text_mix(PX + 52, y, [(nom, 14, "#e9e4d4", "600"), ("  ·  " + sub, 13, "#9aa39c")])

ly = PY + 66 + 15 * 27.5 + 18
text(PX + 20, ly, "LEYENDA", size=17, fill=GOLD, weight="700", spacing=2)
leyenda = [
    (lambda x, y: ico_numero(x, y, 1, r=10), "Zona (orden de juego)"),
    (lambda x, y: ico_estatua(x, y, 9), "Estatua de la diosa · viaje"),
    (lambda x, y: ico_memorial(x, y), "Memorial (orientativo)"),
    (lambda x, y: ico_corona(x, y), "Noble a rescatar"),
    (lambda x, y: '<circle cx="%.1f" cy="%.1f" r="10" fill="#7a1f2b" fill-opacity="0.12" stroke="#d0604f" stroke-width="2" stroke-dasharray="5 3"/>' % (x, y), "Mazmorra"),
    (lambda x, y: ico_cierre(x, y, 0, 24), "Cierre que se abre"),
    (lambda x, y: ico_derrumbe(x, y), "Cierre permanente"),
    (lambda x, y: ico_aullido(x, y + 3, 0.8), "El Aullido (ventisca)"),
    (lambda x, y: '<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="#14110c" stroke-width="9" stroke-linecap="round"/><line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="#b39a6e" stroke-width="4.2" stroke-linecap="round"/>' % (x - 12, y, x + 12, y, x - 12, y, x + 12, y), "Camino"),
    (lambda x, y: '<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="#8f826a" stroke-width="6.5"/><line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="#c9b48a" stroke-width="4.5" stroke-dasharray="5 3"/>' % (x - 12, y, x + 12, y, x - 12, y, x + 12, y), "Calzada drazga"),
    (lambda x, y: '<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="#c9b48a" stroke-width="3" stroke-dasharray="2 6" stroke-linecap="round"/>' % (x - 12, y, x + 12, y), "Paso secreto o cueva"),
    (lambda x, y: ico_atajo((x - 12, y + 4), (x + 12, y + 2), 8), "Atajo de vuelta a la aldea"),
    (lambda x, y: ico_ruina(x - 5, y) + ico_ruina(x + 6, y + 3), "Ruinas drazgas"),
    (lambda x, y: ico_anillos(x, y, 0.85), "Puerta rúnica"),
]
for i, (ico, t) in enumerate(leyenda):
    col, fila = i % 2, i // 2
    x = PX + 36 + col * 238
    y = ly + 30 + fila * 31
    add(ico(x, y))
    text(x + 22, y + 5, t, size=13, fill="#d9d3c2")

ny = ly + 30 + 7 * 31 + 14
text(PX + 20, ny, "NOTAS", size=17, fill=GOLD, weight="700", spacing=2)
notas = [
    "· Esquema, no a escala: el tiempo de cada zona, en la barra de abajo.",
    "· «La diosa te lleva donde hay esperanza»: viaje entre estatuas",
    "  de aldeas amistosas ya visitadas (Galen Lorian, siempre).",
    "· Los nobles rescatados van al poblado: la corte en el exilio.",
    "· La sala del trono de la demo (probador) queda fuera del mapa.",
    "· Jefes, servicios de la corte y nombres: por definir.",
    "· Barra de duración: verde = tutorial y poblado; gris = conexión;",
    "  ocre = enclave con noble y Galen Lorian.",
]
for i, t in enumerate(notas):
    text(PX + 20, ny + 26 + i * 19, t, size=12.5, fill="#b9c0b8")

# ---------------------------------------------------------------- panel inferior: progresión
BX, BY, BW, BH = MX, MY + MH + 22, W - MX - 30, H - (MY + MH + 22) - 18
add('<rect x="%d" y="%d" width="%d" height="%d" rx="8" fill="#0e1413" stroke="#26302c"/>' % (BX, BY, BW, BH))
text_mix(BX + 20, BY + 32, [("PROGRESIÓN", 17, GOLD, "700", 2), ("   qué abre cada paso (en rojo) · corona: noble rescatado", 12.5, "#8d968f")])

nodos = {  # n: (columna, fila, nombre corto, subtítulo, noble)
    1: (0, 1, "Bosque", "tutorial", False), 2: (1, 1, "Poblado", "la demo", False),
    3: (2, 1, "Tundra", "conexión", False), 4: (3, 1, "Catedral", "Obispo", True),
    5: (4, 0, "Fiordo", "conexión", False), 6: (5, 0, "Atalaya", "Princesa", True),
    7: (4, 2, "Valle y cueva", "conexión", False), 8: (5, 2, "Cementerio", "Príncipe", True),
    9: (6, 1, "Ruta de montaña", "conexión", False), 10: (7, 1, "Silvafauces", "Capitán", True),
    11: (8, 1, "Aldea Rume", "aldea", False), 12: (9, 1, "Centinelas", "Herborista", True),
    13: (10, 1, "Paso", "conexión", False), 14: (11, 1, "Galen Lorian", "capital", False),
    15: (12, 1, "Castillo", "Rey y Reina", True),
}
NW, NH = 132, 40
paso = (BW - 32 - NW) / 12
c0 = BX + 16 + NW / 2
filas = {0: BY + 66, 1: BY + 118, 2: BY + 170}


def centro(n):
    c, f = nodos[n][0], nodos[n][1]
    return c0 + c * paso, filas[f]


def flecha(a, b, etiqueta=None, ey=-8, rojo=True):
    (x1, y1), (x2, y2) = centro(a), centro(b)
    x1 += NW / 2
    x2 -= NW / 2
    if abs(y1 - y2) > 1:
        d = "M %.1f %.1f C %.1f %.1f %.1f %.1f %.1f %.1f" % (x1, y1, x1 + 12, y1, x2 - 12, y2, x2 - 4, y2)
    else:
        d = "M %.1f %.1f L %.1f %.1f" % (x1, y1, x2 - 4, y2)
    add('<path d="%s" fill="none" stroke="#8d968f" stroke-width="2"/>' % d)
    add('<polygon points="%.1f,%.1f %.1f,%.1f %.1f,%.1f" fill="#8d968f"/>' % (x2, y2, x2 - 8, y2 - 4.5, x2 - 8, y2 + 4.5))
    if etiqueta:
        text((x1 + x2) / 2, (y1 + y2) / 2 + ey, etiqueta, size=11, fill="#ffb3a6" if rojo else "#bfe2f2",
             anchor="middle", italic=True)


for a, b in [(1, 2), (2, 3), (3, 4), (4, 5), (4, 7), (5, 6), (7, 8), (6, 9), (8, 9), (9, 10), (10, 11), (11, 12),
             (12, 13), (13, 14), (14, 15)]:
    flecha(a, b)

for n, (c, f, nom, sub, noble) in nodos.items():
    x, y = centro(n)
    add('<rect x="%.1f" y="%.1f" width="%d" height="%d" rx="7" fill="%s" stroke="%s" stroke-width="1.4"/>'
        % (x - NW / 2, y - NH / 2, NW, NH, "#1e1a12" if noble else "#141b19", GOLD if noble else "#3a4640"))
    add(ico_numero(x - NW / 2 + 15, y, n, r=10))
    text(x - NW / 2 + 30, y - 3, nom, size=12.5, fill="#efe6cf", weight="700")
    if noble:
        add(ico_corona(x - NW / 2 + 36, y + 10, 0.62))
        text(x - NW / 2 + 45, y + 14, sub, size=11, fill="#e8d29a")
    else:
        text(x - NW / 2 + 30, y + 14, sub, size=11, fill="#9aa39c")

# etiquetas de cierres sobre la fila central
for a, b, et in [(8, 9, ""), (9, 10, ""), (10, 11, "puerta rúnica"), (11, 12, ""), (14, 15, "llamas + estatua")]:
    if et:
        (x1, y1), (x2, y2) = centro(a), centro(b)
        text((x1 + x2) / 2, y1 - 26, et, size=11, fill="#ffb3a6", anchor="middle", italic=True)
(xg, yg) = centro(9)
text(xg, filas[0] + 4, "los 2 sellos", size=11, fill="#ffb3a6", anchor="middle", italic=True)
(xg, yg) = centro(4)
text(xg, filas[0] + 4, "cae: amaina el Aullido", size=11, fill="#ffb3a6", anchor="middle", italic=True)
(x1, y1), (x2, _) = centro(1), centro(2)
text((x1 + x2) / 2, y1 - 26, "mago negro", size=11, fill="#d9d3c2", anchor="middle", italic=True)

# barra de duración
DUR = [(1, 30), (2, 32), (3, 12), (4, 57), (5, 12), (6, 57), (7, 17), (8, 57), (9, 25), (10, 57), (11, 17), (12, 47),
       (13, 17), (14, 75), (15, 52)]
total = sum(m for _, m in DUR)
bx0, bx1, by = c0 - NW / 2, c0 + 12 * paso + NW / 2, BY + 222
text_mix(bx0, by - 10, [("DURACIÓN ORIENTATIVA", 12.5, GOLD, "700", 1.5), ("   primera partida, camino principal ≈ 9,5 h (8–11 h) · restaurar aldeas y secretos, ≈ +1 h", 12, "#9aa39c")])
x = bx0
conex = {3, 5, 7, 9, 11, 13}
for n, m in DUR:
    w = (bx1 - bx0) * m / total
    col = "#2b3631" if n in conex else ("#3b3220" if nodos[n][4] or n == 14 else "#1f3a3a")
    add('<rect x="%.1f" y="%.1f" width="%.1f" height="22" fill="%s" stroke="#0a0f0e" stroke-width="1.5"/>' % (x, by, w, col))
    if w > 22:
        text(x + w / 2, by + 15.5, str(n), size=11.5, fill="#e9e4d4", anchor="middle", weight="700")
    x += w
acc = 0
for h_ in range(0, 10):
    xx = bx0 + (bx1 - bx0) * (h_ * 60) / total
    if xx > bx1 + 1:
        break
    add('<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="#5d665f" stroke-width="1"/>' % (xx, by + 22, xx, by + 28))
    text(xx, by + 40, "%d h" % h_, size=11, fill="#8d968f", anchor="middle")

add('</svg>')

svg = "\n".join(out)
base = os.path.dirname(os.path.abspath(__file__))
svg_path = os.path.join(tempfile.gettempdir(), "mapa_lordania.svg")
png_path = os.path.join(base, "mapa_lordania.png")
open(svg_path, "w", encoding="utf-8").write(svg)
zoom = "1.5"
if "--zoom" in sys.argv:
    zoom = sys.argv[sys.argv.index("--zoom") + 1]
if shutil.which("rsvg-convert"):
    subprocess.run(["rsvg-convert", "-z", zoom, svg_path, "-o", png_path], check=True)
else:
    import cairosvg  # type: ignore  # pip install cairosvg
    cairosvg.svg2png(url=svg_path, write_to=png_path, scale=float(zoom))
print("PNG:", png_path)

# celdas para la guía
for n, nombre, (x, y) in ZONAS:
    print(n, nombre, celda(x, y))
for nombre, (x, y) in ESTATUAS.items():
    print("estatua", nombre, celda(x, y))
