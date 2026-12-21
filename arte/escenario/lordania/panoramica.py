"""Panorámica de Lordania: maqueta low-poly vista desde el mirador y telones cilíndricos de noche.

Fuente de verdad: docs/niveles/tutorial_04_panoramica.json (lugares, rumbos, capas) y
arte/escenario/lordania/siluetas.json (forma y altura de cada silueta). Si cambia el mapa, se corrige el JSON
y se vuelve a ejecutar.

Uso (desde la raíz del repo):
  blender --background --python arte/escenario/lordania/panoramica.py -- capa C4 C5     # renderiza esas capas
  blender --background --python arte/escenario/lordania/panoramica.py -- hoja C4 C5     # hoja de validación
  blender --background --python arte/escenario/lordania/panoramica.py -- comprobar      # medidas automáticas

Convenciones: rumbo 0° = norte (+Y de Blender), positivo hacia el este (+X). Cámara en el origen. Cada capa es un
cilindro de radio R: columnas lineales en el rumbo y filas lineales en tan(elevación) (cilindro verdadero), que es
lo que pondrá Godot en cada telón.
"""
import json
import math
import os
import random
import sys

import bpy
import numpy as np
from mathutils import Euler, Vector

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.abspath(os.path.join(AQUI, "..", "..", ".."))
RUTA_PANORAMICA = os.path.join(RAIZ, "docs", "niveles", "tutorial_04_panoramica.json")
RUTA_SILUETAS = os.path.join(AQUI, "siluetas.json")
SALIDA = os.path.join(RAIZ, "juego", "arte", "panoramica")
PREVIEWS = os.path.join(RAIZ, "arte", "previews", "lordania")
BLANCO_MAX = 0.90          # nunca blanco puro: el blanco es solo la esperanza
SUPERMUESTREO = 2          # filas renderizadas por fila final


def cargar():
    with open(RUTA_PANORAMICA, encoding="utf-8") as f:
        pan = json.load(f)
    with open(RUTA_SILUETAS, encoding="utf-8") as f:
        sil = json.load(f)
    return pan, sil


def rango(sil):
    r = sil["rango"]
    az0, az1, ancho, alto, el_bajo = r["az0"], r["az1"], r["ancho"], r["alto"], r["el_bajo"]
    # píxeles cuadrados: el alto en tan(elevación) sale del ancho en radianes
    ancho_tan = alto / (ancho / math.radians(az1 - az0))
    tan_alto = math.tan(math.radians(el_bajo)) + ancho_tan
    return az0, az1, ancho, alto, el_bajo, math.degrees(math.atan(tan_alto)), tan_alto


# ---------------------------------------------------------------- geometría propia (mallas con color por cara)
class Malla:
    def __init__(self):
        self.luces_gen = []          # luces que generan los constructores (poblado, plaza…)
        self.v = []
        self.f = []
        self.c = []

    def vert(self, p):
        self.v.append(tuple(p))
        return len(self.v) - 1

    def cara(self, idx, col):
        self.f.append(tuple(idx))
        self.c.append(tuple(col))


def pol(az, r):
    a = math.radians(az)
    return r * math.sin(a), r * math.cos(a)


def girar(x, y, az):
    """Gira (x, y) locales (x tangente, y radial) al marco del mundo para un rumbo az."""
    a = math.radians(-az)
    return x * math.cos(a) - y * math.sin(a), x * math.sin(a) + y * math.cos(a)


def variar(col, rnd, a=0.07):
    k = 1.0 + rnd.uniform(-a, a)
    return (col[0] * k, col[1] * k, col[2] * k)


def mezcla(a, b, t):
    return tuple(a[i] * (1 - t) + b[i] * t for i in range(3))


def caja(m, az, r, x0, ancho, alto, z0, fondo, col, rnd):
    """Caja con la cara delantera hacia el mirador. x0 = desplazamiento tangente (m)."""
    pts = []
    for dx, dy, dz in [(-1, -1, 0), (1, -1, 0), (1, 1, 0), (-1, 1, 0), (-1, -1, 1), (1, -1, 1), (1, 1, 1), (-1, 1, 1)]:
        lx, ly = girar(x0 + dx * ancho / 2, r + dy * fondo / 2 - r, az)
        cx, cy = pol(az, r)
        pts.append(m.vert((cx + lx, cy + ly, z0 + dz * alto)))
    for q in [(0, 1, 2, 3), (4, 7, 6, 5), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)]:
        m.cara([pts[i] for i in q], variar(col, rnd))


def cono(m, cx, cy, z0, r1, r2, alto, lados, col, col_alto, rnd, nieve=None, giro=0.0, irreg=0.0):
    ruido = [1.0 + rnd.uniform(-irreg, irreg) for _ in range(lados)]
    a = [m.vert((cx + r1 * ruido[i] * math.cos(2 * math.pi * i / lados + giro), cy + r1 * ruido[i] * math.sin(2 * math.pi * i / lados + giro), z0))
         for i in range(lados)]
    b = [m.vert((cx + r2 * math.cos(2 * math.pi * i / lados + giro), cy + r2 * math.sin(2 * math.pi * i / lados + giro), z0 + alto))
         for i in range(lados)]
    for i in range(lados):
        j = (i + 1) % lados
        # cada cara toma un tono según hacia dónde mira: lado del mirador más claro
        ang = (i + 0.5) / lados * 2 * math.pi + giro
        c = mezcla(col, col_alto, 0.5 + 0.5 * math.sin(ang))
        if r2 > 0:
            m.cara([a[i], a[j], b[j], b[i]], variar(c, rnd, 0.05))
        else:
            m.cara([a[i], a[j], b[i]], variar(c, rnd, 0.05))
    if r2 > 0:
        m.cara(list(reversed(b)), variar(col_alto, rnd))
    return a, b


def piramide_techo(m, az, r, x0, ancho, z0, alto, col, rnd):
    cx, cy = pol(az, r)
    lx, _ = girar(x0, 0, az)
    _, ly = girar(x0, 0, az)
    cono(m, cx + lx, cy + ly, z0, ancho * 0.72, 0.0, alto, 4, col, mezcla(col, (1, 1, 1), 0.10), rnd, giro=math.radians(45 - az))


def viga(m, p0, p1, ancho, grueso, col, rnd):
    d = Vector(p1) - Vector(p0)
    largo = d.length
    ejex = d.normalized()
    ejey = Vector((-ejex.y, ejex.x, 0)).normalized() if abs(ejex.z) < 0.99 else Vector((1, 0, 0))
    ejez = ejex.cross(ejey).normalized()
    pts = []
    for dx, dy, dz in [(0, -1, -1), (1, -1, -1), (1, 1, -1), (0, 1, -1), (0, -1, 1), (1, -1, 1), (1, 1, 1), (0, 1, 1)]:
        p = Vector(p0) + ejex * (dx * largo) + ejey * (dy * ancho / 2) + ejez * (dz * grueso / 2)
        pts.append(m.vert(tuple(p)))
    for q in [(0, 1, 2, 3), (4, 7, 6, 5), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)]:
        m.cara([pts[i] for i in q], variar(col, rnd))


# ---------------------------------------------------------------- terreno (cordilleras de la capa)
TIPOS_PICO = ("pico", "atalaya", "espiral")          # colinas/picos triangulares que modifican la cresta


def cresta_fn(puntos):
    a = [p[0] for p in puntos]
    e = [p[1] for p in puntos]
    return lambda az: np.interp(az, a, e)


GENERADAS = {}      # capa -> luces generadas por los constructores


def semiancho(d):
    t = d["tipo"]
    if t in TIPOS_PICO:
        return d.get("ancho", 0)
    if t == "ciudad":
        return d.get("ancho_loma", 0) / 2
    if t == "castillo":
        return d.get("ancho_risco", 0) / 2
    if t in ("meseta", "costa", "fiordo", "cementerio"):
        return d.get("ancho", 0) / 2
    return 0.0


def hacer_el_cresta(puntos, mods):
    """Elevación de la cresta (°) en cada rumbo (admite arrays): la poligonal base más los lugares que la modifican."""
    cresta = cresta_fn(puntos)

    def el_cresta(az):
        az = np.asarray(az, dtype=np.float64)
        e = cresta(az)
        for lug, d in mods:
            dx = az - lug["rumbo"]
            t_ = d["tipo"]
            if t_ == "collado":
                e = np.where(np.abs(dx) < d["ancho"] + 1, np.minimum(e, d["el"] + d["pendiente"] * np.abs(dx)), e)
            elif t_ in TIPOS_PICO:
                t = np.maximum(0.0, 1 - np.abs(dx) / d["ancho"])
                t = np.minimum(1.0, t / (1 - 3 * d.get("achatado", 0.0)))      # cima achatada (macizo) si hay 'achatado'
                rug = 0.05 * (d["el_cima"] - d["el_base"]) * (np.sin(dx * 2.7) + np.sin(dx * 5.9 + 1.0))
                e = np.where(t > 0, np.maximum(e, d["el_base"] + (d["el_cima"] - d["el_base"]) * t + rug * (1 - t)), e)
            elif t_ in ("ciudad", "castillo", "meseta"):
                half = semiancho(d)
                top = {"ciudad": d.get("el_loma"), "castillo": d.get("el_risco"), "meseta": d.get("el_top")}[t_]
                plateau = 0.55 if t_ == "ciudad" else d.get("meseta", 0.45)
                t = np.clip((1 - np.abs(dx) / half) / (1 - plateau), 0.0, 1.0)
                t = t ** d.get("perfil", 1.0)                                   # <1: laderas más escarpadas (risco)
                base = cresta(lug["rumbo"] + dx)
                e = np.where((t > 0) & (top > e), base + (top - base) * t, e)
                if t_ == "castillo" and "puente" in d:                          # barranco bajo el puente-viaducto
                    p = d["puente"]
                    x0, x1 = -p["largo"] - 0.4, -half * 0.9
                    dentro = (dx > x0) & (dx < x1)
                    prof = p["el_barranco"] + 0.9 * np.minimum(np.abs(dx - x0), np.abs(dx - x1)) / 1.0
                    e = np.where(dentro, np.minimum(e, np.minimum(prof, e)), e)
            elif t_ == "costa":                                                   # franja de tierra que sale del agua
                half = d["ancho"] / 2
                t = np.clip((half - np.abs(dx)) / 1.2, 0.0, 1.0)
                e = np.where(t > 0, np.maximum(e, e * (1 - t) + d["el"] * t), e)
            elif t_ == "fiordo":                                                  # agua que entra entre las colinas
                half = d["ancho"] / 2
                t = np.clip((half - np.abs(dx)) / 1.5, 0.0, 1.0)
                e = np.where(t > 0, e * (1 - t) + d["el_agua"] * t, e)
        return e
    return el_cresta


# --- ruido de valor con tabla fija (sin dependencias): relieve fractal "ridged" ---
_TAB = {}


def _tabla(seed):
    if seed not in _TAB:
        _TAB[seed] = np.random.default_rng(seed).random((256, 256)).astype(np.float32)
    return _TAB[seed]


def ruido(x, y, seed):
    t = _tabla(seed)
    x0 = np.floor(x).astype(np.int64)
    y0 = np.floor(y).astype(np.int64)
    fx = (x - x0).astype(np.float32)
    fy = (y - y0).astype(np.float32)
    sx = fx * fx * (3 - 2 * fx)
    sy = fy * fy * (3 - 2 * fy)
    a, b = t[x0 & 255, y0 & 255], t[(x0 + 1) & 255, y0 & 255]
    c, d = t[x0 & 255, (y0 + 1) & 255], t[(x0 + 1) & 255, (y0 + 1) & 255]
    return (a * (1 - sx) + b * sx) * (1 - sy) + (c * (1 - sx) + d * sx) * sy


def relieve(x, y, seed, octavas=5):
    """Crestas y barrancos: ruido 'ridged' (1-|2n-1|) elevado a 1,3; 0..1."""
    tot = 0.0
    amp, f, norm = 1.0, 1.0, 0.0
    for o in range(octavas):
        n = ruido(x * f, y * f, seed + 17 * o)
        n = (1 - np.abs(2 * n - 1)) ** 1.3
        tot = tot + n * amp
        norm += amp
        amp *= 0.5
        f *= 2.07
    return tot / norm


PASO_AZ = 0.25         # grados entre columnas de la rejilla
N_RADIO = 64           # filas radiales


def _c(v):
    return np.array(v, dtype=np.float64)[None, :]


def cordillera(m, Rr, el_cresta, mods, cd, sil, seed, bruma=0.0, oscuro=1.0, principal=False, escala=1.0):
    """Una cordillera modelada: campo de altura polar a radio Rr con relieve fractal (espolones y barrancos
    que bajan hacia el mirador). Color por cara según altura, pendiente, agua y bruma de valle."""
    az0, az1, ancho, alto, el_bajo, el_alto, _ = rango(sil)
    pal = cd["paleta"]
    roca, alta = _c(cd["roca"]), _c(cd["roca_alta"])
    neb = _c(cd["neblina"]["color"])
    valle = _c(cd["neblina"]["valle"])
    agua = cd.get("agua")
    azs = np.arange(az0 - 12, az1 + 12 + PASO_AZ, PASO_AZ)
    fr = np.concatenate([np.linspace(0.50, 1.0, N_RADIO), np.linspace(1.0, 1.30, 12)[1:]])
    A, F = np.meshgrid(azs, fr, indexing="ij")
    na, nf = A.shape
    e = el_cresta(A)
    H = Rr * np.tan(np.radians(e))
    r = Rr * F
    suelo = -r * math.tan(math.radians(-el_bajo + 1.5))
    s = np.clip((F - 0.5) / 0.5, 0, 1)
    macro = suelo * (1 - s ** 1.5) + H * s ** 1.5
    atras = np.where(F > 1.0, np.where(H > 0, H * (1 - 0.65 * (F - 1.0) / 0.30), H), 0.0)   # el mar no sube detrás de la cresta
    z = np.where(F <= 1.0, macro, atras)
    # relieve: más alto y áspero hacia la cresta; sin relieve sobre el agua
    cizalla = (F - 0.5) * 22.0 * (1 if seed % 2 else -1)       # los espolones se inclinan al acercarse: diagonales, no telones
    n1 = relieve((A + cizalla) * 0.20 * escala, F * 5.5, seed)
    n2 = relieve((A + cizalla * 0.5) * 0.9 * escala, F * 8.0, seed + 101, 4)
    peso = np.clip(s, 0, 1) ** 1.2 * np.where(F > 1.0, np.clip(1 - (F - 1.0) / 0.3, 0, 1), 1.0)
    if agua is not None:
        peso = peso * np.clip((e - agua["e_max"]) / 1.2, 0, 1)
    z = z + np.maximum(H, Rr * cd.get("relieve_base", 0.02)) * (0.30 * (n1 - 0.40) + 0.10 * (n2 - 0.40)) * peso
    if principal:
        for lug, d in mods:
            if d["tipo"] == "tajo":
                g = np.exp(-((A - lug["rumbo"]) / d["ancho"]) ** 2)
                z = z - d["hondo"] * H * 0.5 * g * np.clip((F - 0.80) / 0.2, 0, 1) * (F <= 1.0)
    X = r * np.sin(np.radians(A))
    Y = r * np.cos(np.radians(A))
    V = np.stack([X, Y, z], axis=-1)                         # (na, nf, 3)
    base = len(m.v)
    m.v.extend(map(tuple, V.reshape(-1, 3).tolist()))
    idx = np.arange(na * nf).reshape(na, nf) + base
    a, b, c, d_ = idx[:-1, :-1], idx[1:, :-1], idx[1:, 1:], idx[:-1, 1:]
    par = ((np.arange(na - 1)[:, None] + np.arange(nf - 1)[None, :]) % 2 == 0)
    t1 = np.where(par[..., None], np.stack([a, b, c], -1), np.stack([a, b, d_], -1))
    t2 = np.where(par[..., None], np.stack([a, c, d_], -1), np.stack([b, c, d_], -1))
    tris = np.concatenate([t1.reshape(-1, 3), t2.reshape(-1, 3)])
    # --- color por cara ---
    P = V.reshape(-1, 3)
    pa, pb, pc = P[tris[:, 0] - base], P[tris[:, 1] - base], P[tris[:, 2] - base]
    nrm = np.cross(pb - pa, pc - pa)
    nrm = nrm / (np.linalg.norm(nrm, axis=1, keepdims=True) + 1e-9)
    nrm = nrm * np.where(nrm[:, 2:3] < 0, -1.0, 1.0)         # normal hacia arriba
    plano = np.clip(nrm[:, 2], 0, 1)                         # 1 = suelo llano, 0 = pared
    cen = (pa + pb + pc) / 3.0
    rc = np.hypot(cen[:, 0], cen[:, 1])
    azc = np.degrees(np.arctan2(cen[:, 0], cen[:, 1]))
    elc = np.degrees(np.arctan2(cen[:, 2], rc))
    ec = el_cresta(azc)
    Hc = Rr * np.tan(np.radians(ec))
    zf_pos = cen[:, 2] / np.maximum(Hc, 1.0)
    zf_neg = (elc - el_bajo) / np.maximum(ec - el_bajo, 1e-3)  # cresta bajo el horizonte: 0 = borde inferior, 1 = cresta
    zf = np.clip(np.where(Hc > 1.0, zf_pos, zf_neg), 0, 1.3)    # 0 pie .. 1 cresta
    rng = np.random.default_rng(seed + 5)
    ru = ruido(azc * 0.9, rc / Rr * 24.0, seed + 33)
    ru2 = ruido(azc * 3.1, rc / Rr * 60.0, seed + 71)
    zc = np.clip(zf, 0, 1)[:, None]
    col = roca * (1 - zc) + alta * zc
    col = col * (0.80 + 0.35 * plano[:, None] ** 1.5)        # pared más oscura, llano más claro
    u = np.clip((azc - az0) / (az1 - az0), 0, 1)[:, None]    # deriva de tono oeste→este
    col = col * 0.72 + (_c(pal["oeste"]) * (1 - u) + _c(pal["este"]) * u) * 0.28
    bosq = np.clip((0.95 - zf) * 3.0, 0, 1) * np.clip((plano - 0.45) * 3.5, 0, 1) * np.clip((ru - 0.30) * 3.2, 0, 1)
    col = col * (1 - 0.80 * bosq[:, None]) + _c(pal["bosque"]) * 0.80 * bosq[:, None]
    tie = np.clip((0.75 - plano) * 3.0, 0, 1) * np.clip((ru2 - 0.55) * 4.0, 0, 1) * np.clip(1 - zf, 0, 1)
    col = col * (1 - 0.65 * tie[:, None]) + _c(pal["tierra"]) * 0.65 * tie[:, None]
    nie = np.clip((zf - 0.80) * 6.0, 0, 1) * np.clip((plano - 0.55) * 4.0, 0, 1) * np.clip((ru2 + 0.15), 0, 1)
    nie = nie * (ec >= pal["nieve_desde"])
    col = col * (1 - 0.85 * nie[:, None]) + _c(pal["nieve"]) * 0.85 * nie[:, None]
    if principal:
        for lug, d in mods:
            dx = np.abs(azc - lug["rumbo"])
            t_ = d["tipo"]
            if t_ in ("pico", "ciudad", "castillo", "meseta", "costa", "atalaya", "espiral") and "color" in d:
                half = semiancho(d)
                w = np.clip(1 - dx / half, 0, 1) * np.clip((zf - 0.35) * 3.0, 0, 1)
                if t_ in ("meseta", "costa"):
                    w = np.clip(1 - dx / half, 0, 1) * 0.0 + (dx < half) * 1.0
                    w = w * np.clip((zf - 0.05) * 4.0, 0, 1)
                w = np.clip(w * 2.2, 0, 1)
                col = col * (1 - w[:, None]) + _c(d["color"]) * w[:, None]
                if "nieve" in d:
                    wn = np.clip(1 - dx / (half * 0.55), 0, 1) * np.clip((zf - 0.82) * 8.0, 0, 1) * np.clip((plano - 0.3) * 3, 0, 1)
                    col = col * (1 - wn[:, None]) + _c(d["nieve"]["color"]) * wn[:, None]
                if t_ == "espiral":                       # senda en espiral que sube por el monte
                    fase = zf * d["vueltas"] * 2 * math.pi + np.clip((azc - lug["rumbo"]) / half, -1, 1) * math.pi * 0.5
                    banda = (np.cos(fase) > 0.80) & (zf > 0.12) & (zf < 0.97) & (dx < half)
                    col[banda] = np.array(d["color_senda"])
            elif t_ in ("plaza", "boca"):                    # elipse de color en (rumbo, elevación)
                en = (((azc - lug["rumbo"]) / (d["ancho"] / 2)) ** 2 + ((elc - d["el"]) / (d["alto"] / 2)) ** 2) < 1.0
                col[en] = np.array(d["color"])
            elif t_ == "cinta":                              # calzada / camino: cinta pálida que sube hacia el horizonte
                K = 6.0                                       # grados de rumbo que «vale» una unidad de zf (para medir distancias)
                pts = d["puntos"]
                dist = np.full(azc.shape, 1e9)
                for (x0, z0), (x1, z1) in zip(pts[:-1], pts[1:]):
                    vx, vz = x1 - x0, (z1 - z0) * K
                    wx, wz = azc - x0, (zf - z0) * K
                    t = np.clip((wx * vx + wz * vz) / (vx * vx + vz * vz), 0, 1)
                    dist = np.minimum(dist, np.hypot(wx - t * vx, wz - t * vz))
                en = dist < d["ancho"] * (1 - 0.45 * zf)
                col[en] = np.array(d["color"])[None, :] * (0.92 + 0.16 * ru2[en][:, None])
            elif t_ == "tajo":
                dentro = (dx < d["ancho"] * 0.8) & (zf > 0.55) & (zf < 1.05)
                col[dentro] = np.array(d["color_escombro"])
                dentro2 = (dx < d["ancho"] * 0.6) & (zf >= 0.80) & (zf < 1.05)
                col[dentro2] = np.array(d["color_tajo"])
    # agua: donde la cresta baja del nivel del mar el terreno es mar; reflejos de luna a retales y remolino en la bahía
    if agua is not None:
        wa = np.clip((agua["e_max"] + agua.get("orilla", 1.2) - ec) / (2 * agua.get("orilla", 1.2)), 0, 1)   # 1 = mar, 0 = tierra, orilla suave
        wa = wa * wa * (3 - 2 * wa)
        wc = _c(agua["color"])
        br = _c(agua["brillo"])
        reflejo = np.clip((ruido(azc * 0.25, elc * 3.0, seed + 9) - 0.50) * 2.0, 0, 1)      # reflejos de luna: vetas horizontales
        acol = wc * (1 - 0.7 * reflejo[:, None]) + br * 0.7 * reflejo[:, None]
        if True:
            for lug, d in mods:
                if d["tipo"] == "cementerio" and "remolino" in d:
                    rm = d["remolino"]
                    dxr = azc - (lug["rumbo"] + rm["az_rel"])
                    dist = np.hypot(dxr, (elc - rm["el"]) * 4.0)
                    anillo = (np.sin(dist * rm["frecuencia"]) > 0.55) & (dist < rm["radio"])
                    acol[anillo] = np.array(agua["brillo"]) * 1.1
        col = col * (1 - wa[:, None]) + acol * wa[:, None]
    filo = np.clip((zf - 0.93) * 14.0, 0, 1)
    if agua is not None:
        filo = filo * (1 - wa)
    col = col * (1 - 0.28 * filo[:, None]) + _c(pal["filo"]) * 0.28 * filo[:, None]
    kv = np.clip((0.45 - zf) / 0.45, 0, 1) * 0.55
    if agua is not None:
        kv = kv * (1 - wa)
    col = col * (1 - kv[:, None]) + valle * kv[:, None]
    col = col * (1 - bruma) + neb * bruma
    col = col * oscuro
    ruido_cara = rng.uniform(-0.06, 0.06, size=(col.shape[0], 1))
    if agua is not None:
        ruido_cara = ruido_cara * (1 - 0.8 * wa[:, None])
    col = col * (1.0 + ruido_cara)
    m.f.extend(map(tuple, tris.tolist()))
    m.c.extend(map(tuple, np.clip(col, 0, 0.9).tolist()))


TIPOS_MODS = ("collado", "tajo", "pico", "ciudad", "castillo", "meseta", "costa", "fiordo", "atalaya", "espiral", "cementerio",
              "plaza", "boca")


def terreno(capa, sil, pan, rnd):
    """La capa = varias cordilleras escalonadas en profundidad (fondos, principal y frentes)."""
    cd = sil["capas"][capa]
    R = cd["radio"]
    sem = {"C2": 200, "C3": 300, "C4": 400, "C5": 500}[capa]
    mods = []
    for lug in pan["lugares"]:
        if lug["capa"] != capa:
            continue
        d = sil["lugares"].get(lug["id"])
        if d is None:
            raise SystemExit("ERROR: el lugar '%s' (capa %s) no tiene silueta en siluetas.json" % (lug["id"], capa))
        if d["tipo"] in TIPOS_MODS:
            mods.append((lug, d))
    rumbos = {l["id"]: l["rumbo"] for l in pan["lugares"]}
    for c in cd.get("cintas", []):                      # caminos: sus rumbos salen del JSON de la panorámica
        pts = [[rumbos[ref], zf_] for ref, zf_ in c["nodos"]]
        mods.append(({"rumbo": pts[0][0]}, {"tipo": "cinta", "puntos": pts, "ancho": c["ancho"], "color": c["color"]}))
    for p in cd.get("picos", []):                       # picos sueltos de la capa (no son lugares del mapa)
        mods.append(({"rumbo": p["rumbo"]}, dict(p, tipo="pico")))
    m = Malla()
    for i, f in enumerate(sorted(cd.get("fondos", []), key=lambda f: -f["radio_f"])):
        cordillera(m, R * f["radio_f"], hacer_el_cresta(f["cresta"], [({"rumbo": p["rumbo"]}, dict(p, tipo="pico")) for p in f.get("picos", [])]),
                   [], cd, sil, sem + 10 * (i + 1), bruma=f["bruma"], oscuro=f.get("oscuro", 1.0))
    m.el_cresta = hacer_el_cresta(cd["cresta"], mods)
    cordillera(m, R, m.el_cresta, mods, cd, sil, sem, principal=True)
    for i, f in enumerate(sorted(cd.get("frentes", []), key=lambda f: -f["radio_f"])):
        rem = [(lg, dd) for lg, dd in mods if dd["tipo"] == "cementerio"]          # el remolino se ve también en el mar cercano
        cordillera(m, R * f["radio_f"], hacer_el_cresta(f["cresta"], []), rem, cd, sil, sem + 50 + 10 * i,
                   bruma=f.get("bruma", 0.0), oscuro=f.get("oscuro", 0.8))
    return m


# ---------------------------------------------------------------- lugares de la maqueta
def lugar_ciudad(m, lug, d, R, rnd):
    az = lug["rumbo"]
    cx, cy = pol(az, R)
    z0 = -R * 0.12
    zl = R * math.tan(math.radians(d["el_loma"]))
    rl = R * math.tan(math.radians(d["ancho_loma"] / 2))
    mu = d["murallas"]
    zm = R * math.tan(math.radians(mu["el"]))
    for a0 in np.arange(mu["desde"], mu["hasta"], 1.6):
        xx = R * math.tan(math.radians(a0 + 0.8))
        caja(m, az, R, xx, R * math.tan(math.radians(1.7)), zm - zl + R * 0.05, zl - R * 0.05, R * 0.015, d["color"], rnd)
    # casas: un caserío denso de alturas distintas a los pies de las torres (silueta de ciudad, no de bloque)
    for a0 in np.arange(mu["desde"], mu["hasta"], 0.6):
        w = rnd.uniform(0.4, 0.8)
        zt = R * math.tan(math.radians(d["el_loma"] + 0.15 + rnd.uniform(0.0, 1.1)))
        xx = R * math.tan(math.radians(a0))
        ancho = R * math.tan(math.radians(w))
        c = mezcla(d["color"], (0.34, 0.20, 0.42), rnd.uniform(0.0, 0.5))
        caja(m, az, R, xx, ancho, zt - (zl - R * 0.05), zl - R * 0.05, ancho, c, rnd)
        if rnd.random() < 0.55:
            piramide_techo(m, az, R, xx, ancho * 1.05, zt, ancho * rnd.uniform(0.9, 1.8), c, rnd)
    for ar, el, w in d["torres"]:
        xx = R * math.tan(math.radians(ar))
        ancho = R * math.tan(math.radians(w))
        zt = R * math.tan(math.radians(el))
        zb = zl - R * 0.002
        caja(m, az, R, xx, ancho, zt - zb + R * 0.05, zb - R * 0.05, ancho, d["color"], rnd)
        piramide_techo(m, az, R, xx, ancho * 1.05, zt, ancho * 2.4, d["color"], rnd)


def lugar_castillo(m, lug, d, R, rnd):
    """Castillo sobre su risco: muralla almenada, torre del homenaje con cuerpo escalonado, torreones de alturas
    distintas, casas en la ladera y un puente-viaducto con pilares que baja a la izquierda (hacia Galen)."""
    az = lug["rumbo"]
    cx, cy = pol(az, R)
    zr = R * math.tan(math.radians(d["el_risco"]))
    tg = lambda g: R * math.tan(math.radians(g))
    zb = zr - R * 0.004
    col = d["color"]
    claro = mezcla(col, (0.45, 0.42, 0.62), 0.22)
    # muralla con almenas
    mu = d["muralla"]
    caja(m, az, R, tg((mu["desde"] + mu["hasta"]) / 2), tg(mu["hasta"] - mu["desde"]), tg(mu["alto"]) + R * 0.05, zb - R * 0.05, R * 0.02, col, rnd)
    zm = zb + tg(mu["alto"])
    for a0 in np.arange(mu["desde"] + 0.15, mu["hasta"] - 0.1, 0.34):
        caja(m, az, R, tg(a0), tg(0.18), tg(0.16), zm, R * 0.02, claro, rnd)
    # cuerpos: (rumbo_rel, alto sobre el risco °, ancho °, tejado altura/ancho; 0 = almenado)
    for ar, alto, w, tej in d["cuerpos"]:
        xx = tg(ar)
        ancho = tg(w)
        z_top = zb + tg(alto)
        caja(m, az, R, xx, ancho, z_top - zb + R * 0.05, zb - R * 0.05, ancho * 0.9, col, rnd)
        if tej > 0:
            piramide_techo(m, az, R, xx, ancho * 1.12, z_top, ancho * tej, claro, rnd)
        else:
            for a0 in (-0.30, 0.0, 0.30):
                caja(m, az, R, xx + ancho * a0, ancho * 0.18, tg(0.14), z_top, ancho * 0.5, claro, rnd)
    # casas escalonadas por la ladera
    for ar in np.arange(d["casas"]["desde"], d["casas"]["hasta"], 0.45):
        w = rnd.uniform(0.3, 0.5)
        h = rnd.uniform(0.15, 0.55)
        caja(m, az, R, tg(ar), tg(w), tg(h) + R * 0.03, zb - tg(rnd.uniform(0.2, 1.2)) - R * 0.03, tg(w), mezcla(col, (0.30, 0.20, 0.34), rnd.uniform(0, 0.5)), rnd)
    # puente-viaducto: tablero horizontal hacia la izquierda con pilares que llegan al suelo del barranco
    p = d["puente"]
    z_t = R * math.tan(math.radians(p["el_tablero"]))
    x_a = tg(-d["ancho_risco"] / 2 * 0.9)
    x_b = tg(-p["largo"])
    n = p["pilares"]
    ix, iy = girar(x_a, 0, az)
    fx, fy = girar(x_b, 0, az)
    viga(m, (cx + ix, cy + iy, z_t), (cx + fx, cy + fy, z_t), R * 0.012, tg(0.22), claro, rnd)
    for i in range(1, n + 1):
        xp = x_a + (x_b - x_a) * i / (n + 1)
        px, py = girar(xp, 0, az)
        caja(m, az, R, xp, tg(0.30), z_t - (-R * 0.02) - tg(0.11) + 0.0, -R * 0.02, R * 0.012, col, rnd)


EL_BAJO = -15.0
MIRADOR_ALTURA = 30.0       # m sobre el mar (el nivel del agua queda a -atan(30/R) del horizonte)


def _base(m, az, R, hundir=0.004):
    """z de la cresta en un rumbo, algo hundido para que lo construido no flote."""
    return R * math.tan(math.radians(float(m.el_cresta(az)))) - R * hundir


def lugar_puertas(m, lug, d, R, rnd):
    az = lug["rumbo"]
    tg = lambda g: R * math.tan(math.radians(g))
    zb = _base(m, az, R, 0.02)
    col, claro = d["color"], mezcla(d["color"], (0.40, 0.42, 0.60), 0.25)
    sep = d["separacion"] / 2
    caja(m, az, R, 0, tg(d["separacion"]), tg(d["muro_alto"]) + R * 0.02, zb, R * 0.02, col, rnd)           # muro
    caja(m, az, R, 0, tg(d["separacion"] * 0.36), tg(d["muro_alto"] * 0.78), zb + R * 0.02, R * 0.025, d["color_puerta"], rnd)  # hoja cerrada
    for sgn in (-1, 1):
        xx = tg(sgn * sep)
        caja(m, az, R, xx, tg(d["torre_ancho"]), tg(d["torre_alto"]) + R * 0.02, zb, tg(d["torre_ancho"]), col, rnd)
        zt = zb + tg(d["torre_alto"]) + R * 0.02
        for a0 in (-0.33, 0.0, 0.33):
            caja(m, az, R, xx + tg(d["torre_ancho"]) * a0, tg(d["torre_ancho"]) * 0.2, tg(0.16), zt, tg(d["torre_ancho"]) * 0.5, claro, rnd)
    zt = zb + tg(d["muro_alto"]) + R * 0.02
    for a0 in np.arange(-sep + 0.5, sep - 0.4, 0.34):
        caja(m, az, R, tg(a0), tg(0.16), tg(0.12), zt, R * 0.015, claro, rnd)


def lugar_catedral(m, lug, d, R, rnd):
    """La Catedral del Aullido corona el monte en espiral: nave, dos torres y una aguja central."""
    az = lug["rumbo"]
    tg = lambda g: R * math.tan(math.radians(g))
    zb = _base(m, az, R, 0.006)
    col = d["capilla"]["color"]
    claro = mezcla(col, (0.50, 0.54, 0.72), 0.25)
    caja(m, az, R, 0, tg(2.0), tg(0.8) + R * 0.02, zb, R * 0.03, col, rnd)
    for sgn in (-1, 1):
        xx = tg(sgn * 0.8)
        caja(m, az, R, xx, tg(0.5), tg(1.9) + R * 0.02, zb, tg(0.5), col, rnd)
        piramide_techo(m, az, R, xx, tg(0.55), zb + tg(1.9) + R * 0.02, tg(1.3), claro, rnd)
    caja(m, az, R, 0, tg(0.42), tg(2.3) + R * 0.02, zb + tg(0.8), tg(0.42), col, rnd)
    piramide_techo(m, az, R, 0, tg(0.5), zb + tg(3.1) + R * 0.02, tg(2.2), claro, rnd)


def lugar_atalaya(m, lug, d, R, rnd):
    """Torre altísima y fina sobre un promontorio: fuste, cámara del fanal más ancha y tejado cónico."""
    az = lug["rumbo"]
    tg = lambda g: R * math.tan(math.radians(g))
    t = d["torre"]
    zb = _base(m, az, R, 0.008)
    col = d["color"]
    claro = mezcla(col, (0.45, 0.40, 0.65), 0.25)
    alto = tg(t["el_top"]) - zb
    caja(m, az, R, 0, tg(t["ancho"] * 1.5), alto * 0.30, zb, tg(t["ancho"] * 1.5), col, rnd)            # zócalo
    caja(m, az, R, 0, tg(t["ancho"]), alto * 0.72, zb + alto * 0.25, tg(t["ancho"]), col, rnd)           # fuste
    zc = zb + alto * 0.95
    caja(m, az, R, 0, tg(t["ancho"] * 1.9), alto * 0.07, zc - alto * 0.06, tg(t["ancho"] * 1.9), claro, rnd)  # cámara
    piramide_techo(m, az, R, 0, tg(t["ancho"] * 1.9), zc + alto * 0.01, tg(t["ancho"] * 2.6), col, rnd)


def lugar_costa(m, lug, d, R, rnd):
    """Pueblo pesquero: casitas a la orilla y un muelle que entra en el agua."""
    az = lug["rumbo"]
    tg = lambda g: R * math.tan(math.radians(g))
    half = d["ancho"] / 2
    c = d["casas"]
    for i in range(c["n"]):
        a0 = rnd.uniform(-half * 0.85, half * 0.85)
        w = rnd.uniform(*c["ancho"])
        h = rnd.uniform(*c["alto"])
        zb = _base(m, az + a0, R, 0.004) + 0
        col = mezcla(d["color"], (0.32, 0.22, 0.26), rnd.uniform(0, 0.5))
        caja(m, az, R, tg(a0), tg(w), tg(h), zb, tg(w), col, rnd)
        piramide_techo(m, az, R, tg(a0), tg(w) * 1.1, zb + tg(h), tg(w) * rnd.uniform(0.7, 1.2), mezcla(col, (0.4, 0.3, 0.3), 0.3), rnd)
    zw = -MIRADOR_ALTURA
    for a0 in (-half * 0.5, half * 0.1):                       # muelles
        x0 = tg(a0)
        ix, iy = girar(x0, 0, az)
        cx, cy = pol(az, R)
        fx, fy = girar(x0 - tg(1.4), 0, az)
        viga(m, (cx + ix, cy + iy, zw + R * 0.003), (cx + fx, cy + fy, zw + R * 0.003), R * 0.004, R * 0.002, (0.10, 0.08, 0.10), rnd)


def lugar_cementerio(m, lug, d, R, rnd):
    """Cementerio de Barcos: mástiles torcidos, vergas y cascos medio hundidos."""
    az = lug["rumbo"]
    tg = lambda g: R * math.tan(math.radians(g))
    zw = -MIRADOR_ALTURA
    cx0, cy0 = pol(az, R)
    for i in range(d["mastiles"]):
        a0 = rnd.uniform(-d["dispersion"], d["dispersion"])
        h = tg(rnd.uniform(*d["alto"]))
        incl = rnd.uniform(-0.18, 0.18)                              # inclinación en la tangente
        x0 = tg(a0)
        bx, by = girar(x0, 0, az)
        tx, ty = girar(x0 + h * incl, 0, az)
        viga(m, (cx0 + bx, cy0 + by, zw), (cx0 + tx, cy0 + ty, zw + h), R * 0.0045, tg(0.10), d["color"], rnd)
        for fr_ in (0.55, 0.8):                                      # vergas
            yx = x0 + h * incl * fr_
            wx, wy = girar(yx - tg(0.35), 0, az)
            ex, ey = girar(yx + tg(0.35), 0, az)
            zz = zw + h * fr_
            viga(m, (cx0 + wx, cy0 + wy, zz), (cx0 + ex, cy0 + ey, zz + tg(rnd.uniform(-0.1, 0.1))), R * 0.003, tg(0.05), d["color"], rnd)
        casco = tg(rnd.uniform(0.7, 1.4))
        caja(m, az, R, x0, casco, tg(0.22), zw - R * 0.002, R * 0.012, mezcla(d["color"], (0.2, 0.15, 0.15), 0.3), rnd)


def _z_suelo(m, az, fr, R):
    """z de la superficie (sin ruido) a la fracción de radio fr: la misma curva que el terreno."""
    e = float(m.el_cresta(az))
    H = R * math.tan(math.radians(e))
    r = R * fr
    s = (fr - 0.5) / 0.5
    return -r * math.tan(math.radians(-EL_BAJO + 1.5)) * (1 - s ** 1.5) + H * s ** 1.5


def lugar_poblado(m, lug, d, R, rnd):
    """Poblado de refugiados: chozas bajas con tejado a dos aguas, ≈ 40 luces cálidas (datos) y humo de chimeneas (datos)."""
    casas = []
    for i in range(d["casas"]):
        a0 = rnd.uniform(-d["ancho"] / 2, d["ancho"] / 2)
        fr = rnd.uniform(*d["fr"])
        r = R * fr
        az = lug["rumbo"] + d.get("desp", 0.0) + a0
        zb = _z_suelo(m, az, fr, R) - R * 0.002
        w = r * math.tan(math.radians(rnd.uniform(*d["ancho_casa"])))
        h = r * math.tan(math.radians(rnd.uniform(*d["alto"])))
        col = mezcla(d["color"], (0.26, 0.17, 0.12), rnd.uniform(0, 0.6))
        caja(m, az, r, 0, w, h, zb, w * 0.9, col, rnd)
        piramide_techo(m, az, r, 0, w * 1.12, zb + h, w * rnd.uniform(0.45, 0.8), mezcla(col, (0.30, 0.22, 0.14), 0.4), rnd)
        casas.append((az, r, zb, h, w))
    luces = 0
    while luces < d["luces_n"]:
        az, r, zb, h, w = casas[luces % len(casas)]
        a_w = math.degrees(w / r)
        el = math.degrees(math.atan2(zb + h * rnd.uniform(0.35, 0.7), r))
        hoguera = luces >= d["luces_n"] - 3                       # las 3 últimas: hogueras de la plaza del poblado
        m.luces_gen.append({"id": "%s_%02d" % (lug["id"], luces), "capa": "C2", "rumbo": round(az + rnd.uniform(-0.3, 0.3) * a_w, 3),
                            "elevacion": round(el, 3), "color": d["color_luz"][luces % len(d["color_luz"])],
                            "radio_px": 7 if hoguera else rnd.choice([3, 4]), "intensidad": 1.0 if hoguera else round(rnd.uniform(0.6, 0.9), 2),
                            "titila": True, "periodo": round(rnd.uniform(0.8, 2.4), 2)})
        luces += 1
    for i in range(d["humo"]):
        az, r, zb, h, w = casas[(i * 5 + 2) % len(casas)]
        m.luces_gen.append({"id": "%s_humo_%02d" % (lug["id"], i), "capa": "C2", "tipo": "humo", "rumbo": round(az, 3),
                            "elevacion": round(math.degrees(math.atan2(zb + h * 1.5, r)), 3), "color": d["color_humo"],
                            "intensidad": 0.4})


def lugar_plaza(m, lug, d, R, rnd):
    """El cruce: explanada pintada (color) con tres farolillos de piedra drazga y su luz cálida tenue (datos)."""
    for a0 in d["lamparas"]:
        az = lug["rumbo"] + a0
        fr = 0.99
        r = R * fr
        zb = _z_suelo(m, az, fr, R) - R * 0.002
        w = r * math.tan(math.radians(0.28))
        h = r * math.tan(math.radians(0.55))
        caja(m, az, r, 0, w, h, zb, w, (0.16, 0.17, 0.26), rnd)
        m.luces_gen.append({"id": "%s_%+.1f" % (lug["id"], a0), "capa": "C2", "rumbo": round(az, 3),
                            "elevacion": round(math.degrees(math.atan2(zb + h * 1.05, r)), 3), "color": d["luz_color"],
                            "radio_px": 5, "intensidad": 0.45, "titila": True, "periodo": 2.6})


def pinos(m, cd, sil, rnd, R):
    """Bosque de pinos oscuros sobre la cresta de la capa (cientos de conos de 5 caras)."""
    p = cd["pinos"]
    excl = p.get("excluir", [])
    for az in np.arange(p["desde"], p["hasta"], p["paso"]):
        if rnd.random() > p["densidad"]:
            continue
        e = float(m.el_cresta(az))
        if e < p["e_min"] or e > p["e_max"] or any(a <= az <= b for a, b in excl):
            continue
        fr_ = rnd.uniform(0.86, 1.0)
        r = R * fr_
        s = (fr_ - 0.5) / 0.5
        Hc = R * math.tan(math.radians(e))
        z0 = (-r * math.tan(math.radians(-sil["rango"]["el_bajo"] + 1.5))) * (1 - s ** 1.5) + Hc * s ** 1.5 - R * 0.006
        h = R * math.tan(math.radians(rnd.uniform(*p["alto"])))
        cx, cy = pol(az, r)
        cono(m, cx, cy, z0, h * rnd.uniform(0.22, 0.34), 0.0, h, 5, p["color"], mezcla(p["color"], (0.12, 0.28, 0.26), 0.5), rnd)


CONSTRUCTORES = {"ciudad": lugar_ciudad, "castillo": lugar_castillo, "puertas": lugar_puertas,
                 "espiral": lugar_catedral, "atalaya": lugar_atalaya, "costa": lugar_costa, "cementerio": lugar_cementerio,
                 "poblado": lugar_poblado, "plaza": lugar_plaza}


def construir_capa(capa, sil, pan):
    global MIRADOR_ALTURA, EL_BAJO
    MIRADOR_ALTURA = sil["rango"].get("mirador_altura", 30.0)
    EL_BAJO = sil["rango"]["el_bajo"]
    rnd = random.Random({"C2": 2, "C3": 3, "C4": 4, "C5": 5}[capa])
    cd = sil["capas"][capa]
    R = cd["radio"]
    m = terreno(capa, sil, pan, rnd)
    for lug in pan["lugares"]:
        if lug["capa"] != capa:
            continue
        d = sil["lugares"].get(lug["id"])
        if d is None:
            raise SystemExit("ERROR: el lugar '%s' (capa %s) no tiene silueta en siluetas.json" % (lug["id"], capa))
        if d["tipo"] in CONSTRUCTORES:
            CONSTRUCTORES[d["tipo"]](m, lug, d, R, rnd)
    if "pinos" in cd:
        pinos(m, cd, sil, rnd, R)
    return m


# ---------------------------------------------------------------- Blender: escena, luz, render
def limpiar():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def malla_a_objeto(m, nombre):
    me = bpy.data.meshes.new(nombre)
    me.from_pydata(m.v, [], m.f)
    me.update()
    atr = me.color_attributes.new("Col", "FLOAT_COLOR", "CORNER")
    datos = []
    for p, c in zip(me.polygons, m.c):
        for _ in p.loop_indices:
            datos.extend([c[0], c[1], c[2], 1.0])
    atr.data.foreach_set("color", datos)
    ob = bpy.data.objects.new(nombre, me)
    bpy.context.scene.collection.objects.link(ob)
    mat = bpy.data.materials.new("maqueta")
    mat.use_nodes = True
    nt = mat.node_tree
    pr = nt.nodes["Principled BSDF"]
    at = nt.nodes.new("ShaderNodeAttribute")
    at.attribute_name = "Col"
    nt.links.new(at.outputs["Color"], pr.inputs["Base Color"])
    pr.inputs["Roughness"].default_value = 1.0
    for nombre_in in ("Specular IOR Level",):
        if nombre_in in pr.inputs:
            pr.inputs[nombre_in].default_value = 0.0
    me.materials.append(mat)
    return ob


def sol(nombre, rumbo, elev, color, fuerza):
    a, e = math.radians(rumbo), math.radians(elev)
    haca = Vector((math.sin(a) * math.cos(e), math.cos(a) * math.cos(e), math.sin(e)))     # hacia la fuente
    ld = bpy.data.lights.new(nombre, "SUN")
    ld.color = color
    ld.energy = fuerza
    ld.angle = math.radians(4)
    ob = bpy.data.objects.new(nombre, ld)
    bpy.context.scene.collection.objects.link(ob)
    ob.rotation_euler = (-haca).to_track_quat("-Z", "Y").to_euler()


def preparar_escena(sil, ancho_px, alto_px, lat_min, lat_max):
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"
    sc.cycles.device = "CPU"
    sc.cycles.samples = 24
    sc.cycles.use_denoising = False
    sc.render.film_transparent = True
    sc.render.resolution_x = ancho_px
    sc.render.resolution_y = alto_px
    sc.render.resolution_percentage = 100
    sc.render.image_settings.file_format = "PNG"
    sc.render.image_settings.color_mode = "RGBA"
    sc.render.image_settings.color_depth = "16"
    sc.view_settings.view_transform = "Standard"
    sc.view_settings.look = "None"
    cam = bpy.data.cameras.new("pano")
    cam.type = "PANO"
    cam.panorama_type = "EQUIRECTANGULAR"
    cam.latitude_min, cam.latitude_max = math.radians(lat_min), math.radians(lat_max)
    az0, az1 = sil["rango"]["az0"], sil["rango"]["az1"]
    cam.longitude_min, cam.longitude_max = math.radians(az0), math.radians(az1)
    cam.clip_end = 20000
    co = bpy.data.objects.new("pano", cam)
    sc.collection.objects.link(co)
    sc.camera = co
    co.rotation_euler = (math.radians(90), 0, 0)
    w = bpy.data.worlds.new("noche")
    w.use_nodes = True
    fondo = w.node_tree.nodes["Background"]
    amb = sil["luz"]["ambiente"]
    fondo.inputs["Color"].default_value = (*amb["color"], 1.0)
    fondo.inputs["Strength"].default_value = amb["fuerza"]
    sc.world = w
    for k, l in (("llave", sil["luz"]["llave"]), ("contraluz_luna", sil["luz"]["contraluz_luna"])):
        sol(k, l["rumbo"], l["elevacion"], l["color"], l["fuerza"])


def leer_png(ruta):
    im = bpy.data.images.load(ruta)
    im.alpha_mode = "STRAIGHT"
    im.colorspace_settings.name = "Non-Color"
    w, h = im.size
    a = np.array(im.pixels[:], dtype=np.float32).reshape(h, w, 4)       # fila 0 = abajo
    bpy.data.images.remove(im)
    return a


def guardar_png(a, ruta):
    h, w = a.shape[:2]
    im = bpy.data.images.new("salida", w, h, alpha=True)
    im.alpha_mode = "STRAIGHT"
    im.colorspace_settings.name = "Non-Color"
    im.pixels.foreach_set(np.clip(a, 0, 1).astype(np.float32).ravel())
    im.filepath_raw = ruta
    im.file_format = "PNG"
    im.save()
    bpy.data.images.remove(im)


def a_cilindro(eq, sil):
    """Remapea las filas (lineales en el ángulo) a lineales en tan(elevación). eq en straight; se interpola premultiplicado."""
    az0, az1, ancho, alto, el_bajo, el_alto, tan_alto = rango(sil)
    hr = eq.shape[0]
    pre = eq.copy()
    pre[..., :3] *= pre[..., 3:4]
    tan_bajo = math.tan(math.radians(el_bajo))
    t = tan_bajo + (np.arange(alto) + 0.5) / alto * (tan_alto - tan_bajo)
    el = np.degrees(np.arctan(t))
    fi = (el - el_bajo) / (el_alto - el_bajo) * hr - 0.5
    i0 = np.clip(np.floor(fi).astype(int), 0, hr - 1)
    i1 = np.clip(i0 + 1, 0, hr - 1)
    f = (fi - np.floor(fi))[:, None, None]
    out = pre[i0] * (1 - f) + pre[i1] * f
    # reduce el ancho si se renderizó con supermuestreo horizontal
    if out.shape[1] != ancho:
        k = out.shape[1] // ancho
        out = out.reshape(alto, ancho, k, 4).mean(axis=2)
    al = out[..., 3:4]
    out[..., :3] = np.where(al > 1e-4, out[..., :3] / np.maximum(al, 1e-4), 0.0)
    return out, el


def aplicar_neblina(img, el, cd):
    n = cd["neblina"]
    bajo = el[0]
    alto = el[-1]
    t = np.clip((alto - el) / (alto - bajo), 0, 1)
    k = (n["k_alto"] + (n["k_bajo"] - n["k_alto"]) * t)[:, None, None]
    haze = np.array(n["color"], dtype=np.float32)[None, None, :]
    img[..., :3] = img[..., :3] * (1 - k) + haze * k
    return img


def tono_noche(img):
    rgb = img[..., :3]
    mx = rgb.max(axis=2, keepdims=True)
    esc = np.where(mx > BLANCO_MAX, BLANCO_MAX / np.maximum(mx, 1e-6), 1.0)
    img[..., :3] = rgb * esc
    return img


def renderizar_capa(capa, sil, pan):
    az0, az1, ancho, alto, el_bajo, el_alto, _ = rango(sil)
    limpiar()
    bpy.context.scene.unit_settings.system = "METRIC"
    ar = alto * SUPERMUESTREO
    preparar_escena(sil, ancho, ar, el_bajo, el_alto)
    maqueta = construir_capa(capa, sil, pan)
    GENERADAS[capa] = maqueta.luces_gen
    ob = malla_a_objeto(maqueta, "maqueta_" + capa)
    os.makedirs(SALIDA, exist_ok=True)
    tmp = os.path.join(SALIDA, "_tmp_%s.png" % capa)
    bpy.context.scene.render.filepath = tmp
    bpy.ops.render.render(write_still=True)
    eq = leer_png(tmp)
    os.remove(tmp)
    img, el = a_cilindro(eq, sil)
    img = aplicar_neblina(img, el, sil["capas"][capa])
    img = tono_noche(img)
    ruta = os.path.join(SALIDA, capa.lower() + ".png")
    guardar_png(img, ruta)
    print("OK", ruta)
    return ruta


# ---------------------------------------------------------------- el Aullido (capa propia, con alfa)
def renderizar_aullido(sil, pan):
    """La ventisca sobre la Catedral: remolino de ruido con alfa, para que Godot lo anime (sin Blender)."""
    az0, az1, ancho, alto, el_bajo, el_alto, tan_alto = rango(sil)
    lug = d = None
    for l in pan["lugares"]:
        dd = sil["lugares"].get(l["id"])
        if dd and "aullido" in dd:
            lug, d = l, dd
    if lug is None:
        raise SystemExit("ERROR: ningún lugar define 'aullido' en siluetas.json")
    cfg = d["aullido"]
    az = az0 + (np.arange(ancho) + 0.5) / ancho * (az1 - az0)
    tan_bajo = math.tan(math.radians(el_bajo))
    el = np.degrees(np.arctan(tan_bajo + (np.arange(alto) + 0.5) / alto * (tan_alto - tan_bajo)))
    X, Y = np.meshgrid((az - lug["rumbo"]) / cfg["radio_az"], (el - cfg["el_centro"]) / cfg["radio_el"])
    r = np.hypot(X, Y)
    ang = np.arctan2(Y, X) + 2.6 * np.clip(1 - r, 0, 1)             # remolino: más giro hacia el centro
    u, v = r * np.cos(ang), r * np.sin(ang)
    dens = relieve(u * 2.6 + 11.0, v * 2.6 + 5.0, 909, 5)
    dens = np.clip((dens - 0.22) * 2.3, 0, 1)
    alfa = dens * np.clip(1 - r, 0, 1) ** 1.1 * cfg["alfa"]
    tono = np.clip(dens, 0, 1)[..., None]
    col = np.array(cfg["color"])[None, None, :] * (0.65 + 0.35 * tono)
    out = np.concatenate([np.clip(col, 0, BLANCO_MAX), alfa[..., None]], axis=2).astype(np.float32)
    ruta = os.path.join(SALIDA, "aullido.png")
    os.makedirs(SALIDA, exist_ok=True)
    guardar_png(out, ruta)
    print("OK", ruta)


# ---------------------------------------------------------------- luces (datos para los sprites de Godot)
def escribir_luces(sil, pan, capas):
    az0, az1, ancho, alto, el_bajo, el_alto, tan_alto = rango(sil)
    luces = []
    for lug in pan["lugares"]:
        d = sil["lugares"].get(lug["id"])
        if d is None or lug["capa"] not in capas:
            continue
        for l in d.get("luces", []):
            luces.append({"id": lug["id"], "capa": lug["capa"], "rumbo": round(lug["rumbo"] + l["az_rel"], 3),
                          "elevacion": l["el"], "color": l["color"], "radio_px": l["radio_px"],
                          "intensidad": l["intensidad"], "titila": l["titila"], "periodo": l.get("periodo", 0.0)})
        if "luces_auto" in d:                           # luces repartidas con semilla fija (pueblo pesquero, etc.)
            la = d["luces_auto"]
            r2 = random.Random(sum(map(ord, lug["id"])))
            for i in range(la["n"]):
                luces.append({"id": "%s_%02d" % (lug["id"], i), "capa": lug["capa"],
                              "rumbo": round(lug["rumbo"] + r2.uniform(*la["az_rel"]), 3),
                              "elevacion": round(r2.uniform(*la["el"]), 3), "color": la["color"], "radio_px": la["radio_px"],
                              "intensidad": la["intensidad"], "titila": la["titila"],
                              "periodo": round(r2.uniform(*la["periodo"]), 2)})
        if "neblina" in d:
            nb = d["neblina"]
            luces.append({"id": lug["id"] + "_neblina", "capa": lug["capa"], "tipo": "neblina",
                          "rumbo": [lug["rumbo"] + nb["az_rel"][0], lug["rumbo"] + nb["az_rel"][1]],
                          "elevacion": nb["el"], "color": nb["color"], "intensidad": nb["intensidad"]})
    for c in capas:
        luces.extend(GENERADAS.get(c, []))
    ruta = os.path.join(SALIDA, "luces.json")
    previo = []
    if os.path.exists(ruta):
        with open(ruta, encoding="utf-8") as f:
            previo = [x for x in json.load(f)["luces"] if x["capa"] not in capas]
    with open(ruta, "w", encoding="utf-8") as f:
        json.dump({"_nota": "Generado por panoramica.py. rumbo/elevacion en grados; radio_px en la textura de su capa.",
                   "capas": {c: sil["capas"][c]["radio"] for c in sil["capas"]},
                   "luces": previo + luces}, f, indent=1, ensure_ascii=False)


# ---------------------------------------------------------------- hoja de validación y comprobaciones
def cielo(sil):
    az0, az1, ancho, alto, el_bajo, el_alto, _ = rango(sil)
    s = np.zeros((alto, ancho, 3), np.float32)
    for y in range(alto):
        el = el_bajo + (y + 0.5) / alto * (el_alto - el_bajo)
        t = float(np.clip((el + 2) / 32, 0, 1))
        s[y, :] = np.array([0.10, 0.11, 0.19]) * (1 - t) + np.array([0.015, 0.02, 0.06]) * t
    return s


def hoja(nombres, sil):
    img = cielo(sil)
    capas = [n for n in nombres if n.upper() != "AULLIDO"]
    for capa in sorted(capas, reverse=True):            # la más lejana primero
        a = leer_png(os.path.join(SALIDA, capa.lower() + ".png"))
        img = img * (1 - a[..., 3:4]) + a[..., :3] * a[..., 3:4]
    if any(n.upper() == "AULLIDO" for n in nombres):    # la ventisca va por delante de la Catedral
        a = leer_png(os.path.join(SALIDA, "aullido.png"))
        img = img * (1 - a[..., 3:4]) + a[..., :3] * a[..., 3:4]
    os.makedirs(PREVIEWS, exist_ok=True)
    ruta = os.path.join(PREVIEWS, "hoja_" + "_".join(n.lower() for n in sorted(nombres)) + ".png")
    out = np.concatenate([img, np.ones(img.shape[:2] + (1,), np.float32)], axis=2)
    guardar_png(out, ruta)
    print("OK", ruta)


ENCUADRES = {"A": (-80.0, -4.0), "B": (5.0, -4.0), "C": (-5.0, -14.0)}     # rumbo central, cabeceo (°)


def compuesto(sil):
    """Cielo + capas C5…C2 + Aullido, como la hoja entera (RGB)."""
    img = cielo(sil)
    for capa in ("C5", "C4", "C3", "C2", "AULLIDO"):
        ruta = os.path.join(SALIDA, capa.lower() + ".png")
        if os.path.exists(ruta):
            q = leer_png(ruta)
            img = img * (1 - q[..., 3:4]) + q[..., :3] * q[..., 3:4]
    return img


def encuadres(sil):
    """Hoja de encuadres: lo que vería una cámara en perspectiva (43° de vertical, 16:9) mirando a cada rumbo."""
    az0, az1, ancho, alto, el_bajo, el_alto, _ = rango(sil)
    img = compuesto(sil)
    W, H = 1280, 720
    tv = math.tan(math.radians(43.0 / 2))
    th = tv * W / H
    u = (np.arange(W) + 0.5) / W * 2 - 1
    v = (np.arange(H) + 0.5) / H * 2 - 1                      # fila 0 = abajo (como las capas y guardar_png)
    X, Y = np.meshgrid(u * th, v * tv)
    tb, tt = math.tan(math.radians(el_bajo)), math.tan(math.radians(el_alto))
    tiras = []
    for nombre, (rumbo, cab) in ENCUADRES.items():
        c, sn = math.cos(math.radians(cab)), math.sin(math.radians(cab))
        # base: adelante = (0, c, sn) en (este, norte, arriba) antes de girar al rumbo; derecha = (1,0,0); arriba = (0,-sn,c)
        fx, fy, fz = X * 0 + 0.0, X * 0 + c, X * 0 + sn
        dx = X * 1.0
        dy = fy + Y * (-sn)
        dz = fz + Y * c
        ang = math.radians(rumbo)
        ex = dx * math.cos(ang) + dy * math.sin(ang)            # girar al rumbo
        no = -dx * math.sin(ang) + dy * math.cos(ang)
        az = np.degrees(np.arctan2(ex, no))
        az = (az + 180) % 360 - 180
        tel = dz / np.maximum(np.hypot(ex, no), 1e-6)
        col = (az - az0) / (az1 - az0) * ancho - 0.5
        fil = (tel - tb) / (tt - tb) * alto - 0.5
        ok = (col >= 0) & (col <= ancho - 1)
        c0 = np.clip(col, 0, ancho - 1.001)
        f0 = np.clip(fil, 0, alto - 1.001)
        i, j = f0.astype(int), c0.astype(int)
        fy_, fx_ = (f0 - i)[..., None], (c0 - j)[..., None]
        m = (img[i, j] * (1 - fx_) + img[i, j + 1] * fx_) * (1 - fy_) + (img[i + 1, j] * (1 - fx_) + img[i + 1, j + 1] * fx_) * fy_
        base = img[0, :].mean(axis=0)                           # bajo el borde inferior: la franja última, oscurecida
        m = np.where((fil < 0)[..., None], base * 0.85, m)
        m = np.where(ok[..., None], m, np.array([0.015, 0.02, 0.06]))
        tiras.append(m)
        out = np.concatenate([m, np.ones((H, W, 1), np.float32)], axis=2)
        os.makedirs(PREVIEWS, exist_ok=True)
        guardar_png(out, os.path.join(PREVIEWS, "encuadre_%s.png" % nombre.lower()))
    print("OK encuadres A, B, C en", PREVIEWS)


SALTO_MAX = 0.035        # salto de color mediano admitido entre columnas vecinas (por canal, 0–1)


def comprobar(sil, pan):
    az0, az1, ancho, alto, el_bajo, el_alto, _ = rango(sil)
    fallos = []
    capas = [c for c in ("C2", "C3", "C4", "C5") if os.path.exists(os.path.join(SALIDA, c.lower() + ".png"))]
    if not capas:
        fallos.append("no hay ninguna capa renderizada")
    for c in capas:
        a = leer_png(os.path.join(SALIDA, c.lower() + ".png"))
        if a.shape[:2] != (alto, ancho):
            fallos.append("%s: tamaño %s" % (c, a.shape[:2]))
            continue
        blancos = int(((a[..., :3] >= 0.95).all(axis=2) & (a[..., 3] > 0.01)).sum())
        if blancos:
            fallos.append("%s: %d píxeles blancos" % (c, blancos))
        # cortes verticales artificiales: en las filas de suelo (las 200 de abajo) el color no puede saltar entre columnas vecinas
        suelo = a[:200, :, :3]
        salto = np.abs(suelo[:, 1:] - suelo[:, :-1]).max(axis=2)                # (filas, columnas-1)
        solido = (a[:200, 1:, 3] > 0.99) & (a[:200, :-1, 3] > 0.99)
        cortes = [x for x in range(salto.shape[1]) if solido[:, x].sum() > 100 and np.median(salto[solido[:, x], x]) > SALTO_MAX]
        if cortes:
            fallos.append("%s: %d cortes verticales de color (columna %d, rumbo %.1f°)" % (c, len(cortes), cortes[0], az0 + cortes[0] * (az1 - az0) / ancho))
        if (a[-1, :, 3] > 0.99).any():
            fallos.append("%s: hay montaña tocando el borde superior (cresta cortada)" % c)
        base = a[0, :, 3]
        if (base < 0.99).any():
            fallos.append("%s: huecos en el borde inferior (%d columnas)" % (c, int((base < 0.99).sum())))
        # el cuerpo es macizo: bajo la cresta más baja no hay ningún píxel transparente
        op = a[..., 3] > 0.5
        tops = np.array([np.where(op[:, x])[0].max() if op[:, x].any() else -1 for x in range(ancho)])
        # el espacio bajo un puente-viaducto es legítimo: esas columnas no cuentan
        exentas = np.zeros(ancho, bool)
        for lug in pan["lugares"]:
            d = sil["lugares"].get(lug["id"])
            if lug["capa"] == c and d and d["tipo"] == "castillo" and "puente" in d:
                x0 = int((lug["rumbo"] - d["puente"]["largo"] - 1 - az0) / (az1 - az0) * ancho)
                x1 = int((lug["rumbo"] - d["ancho_risco"] / 2 * 0.9 + 1 - az0) / (az1 - az0) * ancho)
                exentas[max(0, x0):min(ancho, x1)] = True
        piso = int(tops[~exentas].min()) if (~exentas).any() else -1
        huecos = int((a[:max(piso, 0), :, 3][:, ~exentas] < 0.5).sum()) if piso >= 0 else ancho
        if huecos > 0:
            fallos.append("%s: %d píxeles transparentes bajo la cresta más baja" % (c, huecos))
        # lugares de la capa: cumbre (o valle) en su rumbo
        for lug in pan["lugares"]:
            if lug["capa"] != c:
                continue
            d = sil["lugares"].get(lug["id"])
            if d is None:
                fallos.append("%s: '%s' sin silueta" % (c, lug["id"]))
                continue

            def tope(az_a, az_b):
                x0 = int((az_a - az0) / (az1 - az0) * ancho)
                x1 = int((az_b - az0) / (az1 - az0) * ancho)
                x0, x1 = max(0, x0), min(ancho, x1)
                col = a[:, x0:x1, 3] > 0.5
                filas = np.where(col.any(axis=1))[0]
                return (filas.max() if len(filas) else 0)       # fila más alta (0 = abajo)
            rb = lug["rumbo"]
            px_deg = ancho / (az1 - az0)
            if d["tipo"] == "ciudad":
                cerca, lejos = tope(rb - 8, rb + 8), tope(rb - 11, rb + 11)
                if lejos - cerca > px_deg * 1.0:
                    fallos.append("%s: '%s' no tiene su cima cerca del rumbo %+g°" % (c, lug["id"], rb))
            elif d["tipo"] in ("pico", "castillo"):
                cerca, lejos = tope(rb - 1.5, rb + 1.5), tope(rb - 9, rb + 9)
                if lejos - cerca > px_deg * 1.0:
                    fallos.append("%s: '%s' no tiene su cima en el rumbo %+g°" % (c, lug["id"], rb))
            elif d["tipo"] in ("espiral", "atalaya"):
                cerca, lejos = tope(rb - 1.5, rb + 1.5), tope(rb - 9, rb + 9)
                if lejos - cerca > px_deg * 1.0:
                    fallos.append("%s: '%s' no tiene su cima en el rumbo %+g°" % (c, lug["id"], rb))
            elif d["tipo"] in ("collado", "fiordo"):
                cerca, lejos = tope(rb - 1.0, rb + 1.0), tope(rb - 14, rb + 14)
                if lejos - cerca < px_deg * 1.0:
                    fallos.append("%s: '%s' no baja en el rumbo %+g°" % (c, lug["id"], rb))
    # luces: ni blancas ni fuera de rango
    rl = os.path.join(SALIDA, "luces.json")
    if os.path.exists(rl):
        with open(rl, encoding="utf-8") as f:
            for l in json.load(f)["luces"]:
                if min(l["color"]) >= 0.95:
                    fallos.append("luz '%s' blanca" % l["id"])
                rbs = l["rumbo"] if isinstance(l["rumbo"], list) else [l["rumbo"]]
                if any(r < az0 or r > az1 for r in rbs):
                    fallos.append("luz '%s' fuera del rango de rumbo" % l["id"])
    if fallos:
        print("FALLOS:")
        for x in fallos:
            print(" -", x)
        sys.exit(1)
    print("COMPROBAR OK (%s)" % ", ".join(capas))


def main():
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    pan, sil = cargar()
    if not args:
        print(__doc__)
        return
    if args[0] == "capa":
        capas = [c for c in (args[1:] or ["C4", "C5"]) if c.upper() != "AULLIDO"]
        for c in capas:
            renderizar_capa(c, sil, pan)
        if capas:
            escribir_luces(sil, pan, capas)
        if any(c.upper() == "AULLIDO" for c in args[1:]):
            renderizar_aullido(sil, pan)
    elif args[0] == "hoja":
        hoja(args[1:], sil)
    elif args[0] == "encuadres":
        encuadres(sil)
    elif args[0] == "comprobar":
        comprobar(sil, pan)
    else:
        raise SystemExit("orden desconocida: " + args[0])


main()
