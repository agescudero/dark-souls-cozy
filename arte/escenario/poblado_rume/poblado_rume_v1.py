"""Poblado Rume v1 (tarea poblado-rume): piezas del anexo subterráneo, una aldea dentro de un nudo de raíces gigantes.

Cada pieza es un .glb: paredes, tunel, arbol_raiz, casa_1, casa_2, pasarela, setas_alta y setas_corro.
Las que encajan con la planta (paredes, tunel y pasarela) se modelan en su sitio, con las coordenadas de Godot (P());
las demás, en el origen y con el frente en -Y. Los choques no salen de aquí: los pone PobladoRume con cajas sencillas.

La veta la pinta el juego (raiz.gdshader) con las UV: U = metros a lo largo de la raíz, V = vueltas enteras alrededor
(sin costura). El color de los vértices lleva la oclusión.

Uso:  blender --background --python arte/escenario/poblado_rume/poblado_rume_v1.py [-- sin_vistas]
"""
import math
import random
import sys
from pathlib import Path

AQUI = Path(__file__).resolve().parent
PROYECTO = AQUI.parents[2]
sys.path[:0] = [str(PROYECTO / "arte" / "kit")]
import bmesh  # noqa: E402
import bpy  # noqa: E402
from mathutils import Vector  # noqa: E402
from mathutils.bvhtree import BVHTree  # noqa: E402

import kit  # noqa: E402

EXPORTADOS = PROYECTO / "arte" / "exportados" / "poblado_rume"
PREVIEWS = PROYECTO / "arte" / "previews" / "poblado_rume"

ORIGEN = (-12.0, 17.0)  # (x, z) de Godot donde el juego pone paredes, túnel y pasarela (PobladoRume.ORIGEN)
ALTO_PARED = 2.6  # m: nada lo supera (taparía la cripta)
# Planta de la pasarela: la misma que PobladoRume (PIE_RAMPA, CURVA, MIRADOR...)
PIE_RAMPA, CURVA = (-11.5, 13.72), [(-14.4, 13.72), (-15.1, 13.72), (-15.8, 14.5), (-15.85, 15.8)]
MIRADOR, ALTO_PASARELA, ANCHO_PASARELA = (-15.75, 16.4), 0.9, 1.4
PASO_VETA = 0.3  # m de perímetro por vuelta de la textura

M = {}


def P(x, h, z):
    """De Godot (x, altura, z) al marco de Blender, con el origen en ORIGEN."""
    return Vector((x - ORIGEN[0], -(z - ORIGEN[1]), h))


def materiales():
    M.clear()
    for n, color, rough, emit in (("raiz", "#54402C", 0.9, 0), ("raiz_osc", "#33261B", 0.95, 0), ("tabla", "#6B5238", 0.85, 0),
                                  ("talla", "#8E7048", 0.8, 0), ("roca", "#3F3C42", 1.0, 0), ("cobre", "#A8622F", 0.45, 0),
                                  ("seta", "#E9D9B4", 0.7, 0), ("seta_luz", "#5FE0B8", 0.4, 2.0),
                                  ("ventana", "#FFC27A", 0.5, 2.0)):
        M[n] = kit.material("poblado_" + n, color, rough=rough, metal=0.6 if n == "cobre" else 0.0, emit=emit)


# --- Superficies con UV --------------------------------------------------------------------------------------------
def malla(nombre, aros, mat, tapas=True, cerrada=True, **kw):
    """Superficie por aros de puntos. U = metros entre aros; V = vueltas enteras alrededor."""
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new("UVMap")
    V = [[bm.verts.new(p) for p in a] for a in aros]
    n = len(aros[0])
    medio = aros[len(aros) // 2]
    perimetro = sum((Vector(medio[i]) - Vector(medio[(i + 1) % n])).length for i in range(n))
    vueltas = max(1, round(perimetro / PASO_VETA))
    u = [0.0]
    for a, b in zip(aros, aros[1:]):
        u.append(u[-1] + sum((Vector(p) - Vector(q)).length for p, q in zip(a, b)) / n)
    for i in range(len(V) - 1):
        for c in range(n if cerrada else n - 1):
            d = (c + 1) % n
            f = bm.faces.new([V[i][c], V[i][d], V[i + 1][d], V[i + 1][c]])
            for l, (k, j) in zip(f.loops, ((i, c), (i, c + 1), (i + 1, c + 1), (i + 1, c))):
                l[uv].uv = (u[k], vueltas * j / n)
    if tapas and cerrada:
        bm.faces.new(list(reversed(V[0])))
        bm.faces.new(V[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    ob = kit._obj(nombre, bm, mat, **kw)
    for e in ob.data.edges:  # redondas aunque tengan pocos lados; solo se marca el canto de las tapas
        e.use_edge_sharp = False
    for p in ob.data.polygons:
        if len(p.vertices) > 4:
            p.use_smooth = False
    return ob


def raiz(puntos, r0, r1, rng, mat=None, sub=2, lados=7, nudos=0.1, punta=False):
    """Raíz: tubo que sigue una curva suave, con nudos y sección algo aplastada. «punta»: acaba en punta."""
    C = kit.suavizar([Vector(p) for p in puntos], sub)
    n = len(C)
    aros, previo = [], None
    fase = rng.uniform(0, 6.28)
    for i, c in enumerate(C):
        t = (C[min(i + 1, n - 1)] - C[max(i - 1, 0)]).normalized()
        ref = previo if previo else (Vector((0, 0, 1)) if abs(t.z) < 0.9 else Vector((1, 0, 0)))
        a = previo = (ref - ref.dot(t) * t).normalized()
        b = t.cross(a)
        k = i / (n - 1)
        r = (r0 + (r1 - r0) * k) * (1 + nudos * math.sin(fase + i * 1.7) + rng.uniform(-0.5, 0.5) * nudos)
        if punta and k > 0.75:
            r *= max(0.12, 1 - ((k - 0.75) / 0.25) ** 1.5)
        aro = []
        for s in range(lados):
            g = 2 * math.pi * s / lados
            e = 1 + 0.12 * math.cos(3 * g + fase + i * 0.35)  # surcos que giran a lo largo de la raíz
            aro.append(c + (a * math.cos(g) + b * math.sin(g) * 0.9) * r * e)
        aros.append(aro)
    return malla("raiz", aros, mat or M["raiz"])


def disco(nombre, centro, radio, fondo, mat, n=20, fi=0.0, **kw):
    """Cilindro corto tumbado que mira hacia «fi» (grados desde -Y, positivo hacia +X); «centro» es su cara de delante."""
    f = math.radians(fi)
    fuera, lado, arriba = Vector((math.sin(f), -math.cos(f), 0)), Vector((math.cos(f), math.sin(f), 0)), Vector((0, 0, 1))
    aros = []
    for d, r in ((-fondo, radio * 1.04), (-0.015, radio), (0.0, radio * 0.97)):
        aros.append([Vector(centro) + fuera * d + (lado * math.cos(2 * math.pi * i / n) + arriba * math.sin(2 * math.pi * i / n)) * r
                     for i in range(n)])
    return malla(nombre, aros, mat, **kw)


def aro(centro, radio, grosor, mat, fi=0.0, n=20):
    """Cerco redondo (puertas y ventanas) que mira hacia «fi»."""
    f = math.radians(fi)
    fuera, lado, arriba = Vector((math.sin(f), -math.cos(f), 0)), Vector((math.cos(f), math.sin(f), 0)), Vector((0, 0, 1))
    aros = []
    for i in range(n + 1):
        g = 2 * math.pi * i / n
        d = lado * math.cos(g) + arriba * math.sin(g)
        aros.append([Vector(centro) + d * (radio + grosor * math.cos(a)) + fuera * grosor * math.sin(a)
                     for a in (0.0, 1.257, 2.513, 3.77, 5.027)])
    return malla("aro", aros, mat, tapas=False)


def roca(puntos_base, alto, rng, hacia):
    """Lomo de roca detrás de las raíces: sigue una línea de puntos; «hacia» es el lado de la plaza."""
    aros = []
    for i, p in enumerate(puntos_base):
        h = alto * rng.uniform(0.86, 0.97)
        o = [(-0.02, 0.0), (0.05, 0.35), (-0.03, 0.7), (-0.08, 0.92), (-0.2, 1.0), (-0.36, 0.9), (-0.4, 0.0)]
        aros.append([Vector(p) + Vector(hacia) * (d + (rng.uniform(-0.05, 0.07) if 0 < f < 1 else 0)) + Vector((0, 0, h * f))
                     for d, f in o])
    return malla("roca", aros, M["roca"])


# --- Piezas --------------------------------------------------------------------------------------------------------
def muro(rng, sitio, largo, hacia, gordas):
    """Pared alta: roca y, encima, raíces gigantes que bajan del techo en diagonal y se abren al llegar al suelo, con
    otras que se cruzan ondulando. sitio(s, h, o): punto a «s» m del principio, «h» de alto y «o» hacia la plaza desde
    la cara del choque. «gordas»: (s arriba, s abajo, radio)."""
    pasos = int(largo / 0.55)
    roca([sitio(largo * i / pasos, 0, 0.0) for i in range(pasos + 1)], 2.35, rng, hacia)
    for k, (h, r, amp) in enumerate(((0.2, 0.24, 0.12), (0.95, 0.15, 0.5), (1.5, 0.19, 0.45), (2.0, 0.21, 0.32), (2.15, 0.15, 0.25))):
        fase, n = rng.uniform(0, 6.28), int(largo / 0.95)
        pts = []
        for i in range(n + 1):
            y = h + amp * math.sin(fase + i * (0.75 + 0.13 * k)) + rng.uniform(-0.1, 0.1)
            pts.append(sitio(largo * i / n, min(max(y, 0.05), ALTO_PARED - r * 1.35), -0.14 + 0.1 * math.sin(fase * 2 + i * 1.3)))
        raiz(pts, r, r * rng.uniform(0.6, 0.9), rng, M["raiz_osc"] if k % 2 else M["raiz"])
    for k, (a, b, r) in enumerate(gordas):
        d = b - a
        s = 1 if d >= 0 else -1
        raiz([sitio(a - 0.25 * s, 2.28, -0.24), sitio(a, 2.12, -0.06), sitio(a + d * 0.2, 1.65, 0.02), sitio(a + d * 0.5, 1.05, -0.02),
              sitio(a + d * 0.8, 0.5, 0.03), sitio(b, 0.14, 0.12), sitio(b + 0.35 * s, -0.04, 0.3), sitio(b + 0.8 * s, -0.12, 0.42)],
             r * 0.8, r * 0.75, rng, M["raiz"] if k % 3 else M["raiz_osc"], lados=9, punta=True, sub=3)
        raiz([sitio(a + d * 0.35, 1.35, 0.02), sitio(a + d * 0.35 - 0.25 * s, 0.85, 0.06), sitio(a + d * 0.3 - 0.3 * s, 0.35, 0.08),
              sitio(a + d * 0.3 - 0.6 * s, -0.04, 0.28)], r * 0.5, r * 0.3, rng, M["raiz"], punta=True)


def borde(rng, sitio, largo):
    """Borde bajo (0,5 m): dos raíces gordas trenzadas y alguna fina encima."""
    n = max(2, int(largo / 0.8))
    for k, (r, h, o) in enumerate(((0.24, 0.16, -0.2), (0.17, 0.29, -0.17), (0.1, 0.36, -0.2))):
        fase = k * 2.1 + rng.uniform(0, 1)
        pts = [sitio(largo * i / n, h + 0.06 * math.sin(fase + i * 1.4), o + 0.08 * math.cos(fase + i * 1.4)) for i in range(n + 1)]
        raiz(pts, r, r * rng.uniform(0.8, 1.0), rng, M["raiz_osc"] if k == 1 else M["raiz"])
    for i in range(int(largo / 1.6)):  # raicillas que cuelgan hacia fuera, sobre el corte de la roca
        s = (i + rng.uniform(0.3, 0.7)) * 1.6
        raiz([sitio(s, 0.34, -0.2), sitio(s + 0.1, 0.2, -0.46), sitio(s + 0.2, -0.3, -0.5), sitio(s + 0.1, -0.9, -0.46)],
             0.09, 0.05, rng, punta=True, lados=6)


def paredes():
    rng = random.Random(4)
    muro(rng, lambda s, h, o: P(-17.0 + s, h, 13.0 + o), 10.0, (0, -1, 0),
         ((0.7, 1.7, 0.24), (3.9, 2.7, 0.2), (4.6, 5.8, 0.28), (8.0, 7.0, 0.19), (8.9, 9.5, 0.26)))
    muro(rng, lambda s, h, o: P(-16.6 + o, h, 12.9 + s), 8.7, (1, 0, 0),
         ((1.0, 0.5, 0.22), (2.0, 3.2, 0.25), (5.2, 4.3, 0.23), (7.9, 7.0, 0.25)))
    borde(rng, lambda s, h, o: P(-17.0 + s, h, 21.2 - o), 10.0)
    borde(rng, lambda s, h, o: P(-7.4 - o, h, 15.35 + s), 6.1)
    # Remates de las paredes altas: una raíz gorda que cae en cada punta
    raiz([P(-7.3, 2.3, 12.75), P(-7.1, 1.9, 12.85), P(-7.12, 1.1, 12.9), P(-7.1, 0.4, 13.05), P(-7.0, 0.1, 13.3)], 0.2, 0.26, rng)
    raiz([P(-16.85, 2.25, 21.1), P(-16.85, 1.7, 21.4), P(-16.8, 0.9, 21.35), P(-16.6, 0.2, 21.5)], 0.2, 0.27, rng)
    # Raíces a ras de suelo, hundidas: asoman 2-3 cm y salen del árbol hacia los bordes
    for a, largo in ((15, 4.2), (75, 4.0), (150, 3.2), (215, 3.0), (285, 3.4), (335, 3.8)):
        g, pts = math.radians(a), []
        for i in range(6):
            d = 0.7 + largo * i / 5
            b = g + 0.16 * math.sin(i * 1.5 + a)
            pts.append(P(-12.3 + d * math.cos(b), -0.085, 17.2 + d * math.sin(b)))
        raiz(pts, 0.12, 0.1, rng, M["raiz_osc"], punta=True, nudos=0.05)


def tunel():
    rng = random.Random(9)
    borde(rng, lambda s, h, o: P(-7.1 + s, h, 13.6 + o), 3.2)
    borde(rng, lambda s, h, o: P(-7.1 + s, h, 15.2 - o), 3.2)

    def arco(x, alto, r, dx, mat):
        pts = [P(x - dx, 0.0, 13.36), P(x - dx * 0.8, 0.7, 13.3), P(x - dx * 0.4, 1.45, 13.52), P(x, alto, 14.15),
               P(x + dx * 0.3, alto - 0.04, 14.75), P(x + dx * 0.5, 1.35, 15.32), P(x + dx * 0.9, 0.6, 15.46), P(x + dx, 0.0, 15.42)]
        raiz(pts, r, r * 0.85, rng, mat)
    for x, alto in ((-6.75, 1.95), (-5.55, 2.05)):
        arco(x, alto, 0.17, 0.16, M["raiz"])
        arco(x + 0.1, alto - 0.04, 0.11, -0.22, M["raiz_osc"])
    # Entrada: dos raíces gordas que nacen a cada lado, se cruzan en alto y siguen
    for s, mat, dx in ((1, M["raiz"], 0.0), (-1, M["raiz_osc"], 0.2)):
        x, z = -4.05 - dx, 14.4
        raiz([P(x, -0.05, z + s * 1.15), P(x + 0.02, 0.6, z + s * 1.12), P(x, 1.25, z + s * 0.92), P(x, 1.85, z + s * 0.35),
              P(x, 2.15, z - s * 0.3), P(x - 0.05, 2.3, z - s * 0.85), P(x - 0.1, 2.2, z - s * 1.25)], 0.25, 0.1, rng, mat, punta=True)
        raiz([P(x + 0.1, 0.5, z + s * 1.1), P(x + 0.2, 0.2, z + s * 1.2), P(x + 0.45, -0.03, z + s * 1.35)], 0.14, 0.06, rng, mat,
             punta=True)


def arbol_raiz():
    rng = random.Random(21)
    # Corazón y siete raíces que lo trenzan: abiertas en el pie, apretadas a media altura y abiertas arriba en copa, como si
    # siguieran hacia un techo que no se ve
    raiz([(0, 0, -0.05), (0.02, 0, 0.8), (-0.02, 0.02, 1.5), (0.05, 0, 2.0), (0.1, -0.05, 2.35)], 0.46, 0.2, rng, M["raiz_osc"], lados=10,
         punta=True)
    for k in range(7):
        g0 = 2 * math.pi * (k + 0.5) / 7 - math.pi / 2
        r = 0.27 if k % 2 == 0 else 0.2
        pts = []
        for h, d, giro in ((-0.3, 1.15, -14), (0.08, 0.8, -4), (0.45, 0.5, 12), (0.95, 0.37, 40), (1.45, 0.33, 75), (1.85, 0.42, 105),
                           (2.12, 0.7, 122), (2.2, 1.0, 130)):
            g = g0 + math.radians(giro)
            pts.append((d * math.cos(g), d * math.sin(g), h + (0.1 * (k % 3 - 1) if h > 1.6 else 0)))
        raiz(pts, r, r * 0.55, rng, M["raiz"] if k % 3 else M["raiz_osc"], lados=8, punta=True)
    # La llama de la diosa, tallada en una placa de madera clara entre las raíces; PobladoRume la gira hacia la cámara
    centro = Vector((0, -0.72, 0.98))
    disco("placa", centro, 0.42, 0.35, M["tabla"], n=22)
    aro(centro, 0.42, 0.05, M["raiz"], n=22)
    for dx, e, vence in ((0, 1.0, 0.06), (-0.2, 0.6, -0.14), (0.2, 0.6, 0.14)):
        izq, der = [], []
        for i in range(9):  # gota: ancha abajo y con la punta vencida
            q = i / 8
            w = 0.155 * e * math.sin(math.pi * min(q * 0.92 + 0.08, 1)) ** 0.75 * (1.15 - 0.75 * q)
            izq.append((dx + vence * q * q - w, 0.62 * e * q))
            der.append((dx + vence * q * q + w, 0.62 * e * q))
        kit.prism("llama", der + list(reversed(izq[:-1])), 0.08 if dx == 0 else 0.05, M["talla"], loc=centro + Vector((0, -0.01, -0.3)))
    for a, h, d, e in ((-62, 0.5, 0.66, 1.0), (-50, 0.72, 0.6, 0.7), (58, 1.25, 0.56, 0.9), (70, 1.45, 0.56, 0.65), (48, 0.3, 0.76, 0.7)):
        g = math.radians(a)
        repisa((d * math.sin(g), -d * math.cos(g), h), a, 0.17 * e)


def casa(semilla, lado):
    """Bulto de raíz hueco, con puerta redonda (frente -Y). lado = ±1: hacia dónde van las ventanas (+1 = +X)."""
    rng = random.Random(semilla)
    n = 34
    perfil = [(-0.05, 1.0), (0.12, 0.93), (0.4, 0.87), (0.8, 0.9), (1.15, 0.88), (1.45, 0.76), (1.7, 0.58), (1.88, 0.38), (2.02, 0.22),
              (2.16, 0.13), (2.3, 0.05)]
    aros = []
    for z, r in perfil:
        q = max(0.0, z - 1.5)
        cx, cy = lado * 0.42 * q ** 1.5, 0.15 * q  # la punta se vence hacia un lado
        fila = []
        for i in range(n):
            g = 2 * math.pi * i / n
            onda = 0.05 * math.cos(9 * g + z * 2.2 * lado) + 0.025 * math.cos(5 * g - z * 3 + semilla)
            fila.append((cx + (r * (1 + onda)) * math.sin(g), cy - r * (1 + onda) * math.cos(g), z))
        aros.append(fila)
    malla("casa", aros, M["raiz"])
    # Raíces que la abrazan: suben en espiral desde el suelo hasta la punta
    for k, a0 in enumerate((38, 108, 165, 222, 292, 332)):
        pts = []
        for z, r, giro in ((-0.06, 1.16, -10), (0.15, 0.98, 0), (0.6, 0.92, 12), (1.1, 0.93, 26), (1.5, 0.76, 44), (1.78, 0.52, 66)):
            g = math.radians(lado * (a0 + giro))
            pts.append((r * math.sin(g), -r * math.cos(g), z))
        raiz(pts, 0.14 if k % 2 else 0.1, 0.05, rng, M["raiz_osc"] if k % 2 else M["raiz"], punta=True)
    # Puerta redonda de tablas con cerco de cobre
    disco("portal", (0, -1.0, 0.5), 0.5, 0.5, M["raiz_osc"], n=24)
    aro((0, -1.0, 0.5), 0.45, 0.045, M["cobre"], n=24)
    for i in range(5):
        x = -0.32 + 0.16 * i
        h = math.sqrt(max(0.42 ** 2 - (abs(x) + 0.07) ** 2, 0.01))
        tabla((x, -1.0, 0.5), (0.15, 0.05, 2 * h + 0.06), 2)
    for z in (0.32, 0.68):
        caja((0.6, 0.02, 0.05), M["cobre"], 0.008, loc=(0, -1.03, z))
    kit.sphere("pomo", 0.04, M["cobre"], loc=(0.22 * lado, -1.06, 0.5))
    caja((0.75, 0.3, 0.06), M["tabla"], 0.02, loc=(0, -1.08, 0.01))
    # Ventanas redondas encendidas
    for a, z, r in ((lado * 48, 1.22, 0.16), (lado * 92, 0.95, 0.19), (-lado * 35, 1.35, 0.1)):
        g, d = math.radians(a), 0.95 if z < 1.3 else 0.88
        c = Vector((d * math.sin(g), -d * math.cos(g), z))
        disco("marco", c, r + 0.05, 0.3, M["raiz_osc"], n=16, fi=a)
        disco("luz", c + Vector((math.sin(g), -math.cos(g), 0)) * 0.012, r, 0.02, M["ventana"], n=16, fi=a)
        aro(c, r + 0.01, 0.028, M["cobre"], fi=a, n=16)
        kit.box("cruz", (0.022, 0.03, 2 * r), M["raiz_osc"], loc=c + Vector((math.sin(g), -math.cos(g), 0)) * 0.02, rot=(0, 0, a))
        kit.box("cruz", (2 * r, 0.03, 0.022), M["raiz_osc"], loc=c + Vector((math.sin(g), -math.cos(g), 0)) * 0.02, rot=(0, 0, a))
    for a, h, d, e in ((lado * 68, 1.5, 0.74, 0.16), (lado * 78, 1.68, 0.62, 0.11), (-lado * 60, 0.35, 0.95, 0.13)):
        g = math.radians(a)
        repisa((d * math.sin(g), -d * math.cos(g), h), a, e)


def caja(tam, mat, bisel, **kw):
    """Caja con bisel de un solo corte (la de kit lleva dos: el triple de triángulos)."""
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.scale(bm, vec=Vector(tam), verts=bm.verts)
    bmesh.ops.bevel(bm, geom=list(bm.edges), offset=bisel, segments=1, affect="EDGES", clamp_overlap=True)
    return kit._obj("caja", bm, mat, **kw)


def tabla(centro, tam, eje, giro=0.0, inclina=0.0, mat=None):
    """Tabla con la veta a lo largo de «eje» (0 = X, 1 = Y, 2 = Z)."""
    ob = caja(tam, mat or M["tabla"], 0.012, loc=centro)
    ob.rotation_euler = (math.radians(inclina), 0, math.radians(giro))
    uv = ob.data.uv_layers.new(name="UVMap")
    otro = [i for i in range(3) if i != eje]
    azar = hash((round(centro[0], 3), round(centro[1], 3))) % 97 / 10
    for p in ob.data.polygons:
        for li in p.loop_indices:
            v = ob.data.vertices[ob.data.loops[li].vertex_index].co
            uv.data[li].uv = (v[eje] + azar, (v[otro[0]] + v[otro[1]]) / PASO_VETA + azar)
    return ob


def pasarela():
    rng = random.Random(33)
    # Eje del piso: la rampa (recta) y la curva de arriba
    eje = [P(PIE_RAMPA[0], 0.0, PIE_RAMPA[1])]
    eje += [P(x, ALTO_PASARELA, z) for x, z in CURVA]
    arriba = kit.suavizar(eje[1:], 6)
    largo_rampa = (eje[1] - eje[0]).length
    muestras = [eje[0].lerp(eje[1], i / 13) for i in range(13)] + arriba
    # Tablas atravesadas, cada una un poco distinta
    d, paso = 0.0, 0.215
    tramos = [(a, b, (b - a).length) for a, b in zip(muestras, muestras[1:])]
    total = sum(t[2] for t in tramos)

    def en_eje(s):
        for a, b, l in tramos:
            if s <= l:
                return a.lerp(b, s / l), (b - a).normalized()
            s -= l
        return tramos[-1][1], (tramos[-1][1] - tramos[-1][0]).normalized()
    while d < total:
        c, t = en_eje(d)
        giro = math.degrees(math.atan2(t.y, t.x)) + 90
        ancho = ANCHO_PASARELA + rng.uniform(-0.04, 0.1)
        tabla(c + Vector((0, 0, -0.035)), (ancho, paso * 0.97, 0.07), 0, giro + rng.uniform(-1.5, 1.5),
              -math.degrees(math.asin(t.z)) if d < largo_rampa - 0.05 else 0.0)
        d += paso
    # Mirador: piso redondo de tablas
    c = P(MIRADOR[0], ALTO_PASARELA, MIRADOR[1])
    for i in range(8):
        y = -0.8 + 0.215 * i
        w = 2 * math.sqrt(max(0.95 ** 2 - y * y, 0.1))
        tabla(c + Vector((0, y, -0.03)), (min(w, 1.75), 0.208, 0.07), 0, rng.uniform(-1, 1))
    # Largueros: dos raíces que siguen los bordes; asoman como un bordillo
    for s in (-1, 1):
        pts = []
        for q in range(0, len(muestras), 2):
            t = (muestras[min(q + 1, len(muestras) - 1)] - muestras[max(q - 1, 0)]).normalized()
            lado = Vector((-t.y, t.x, 0)).normalized() * s * (ANCHO_PASARELA / 2 + 0.03)
            pts.append(muestras[q] + lado + Vector((0, 0, -0.05 + rng.uniform(-0.02, 0.02))))
        pts[0].z = -0.08
        raiz(pts, 0.1, 0.12, rng, M["raiz"], sub=2)
    cerco = [c + Vector((0.92 * math.cos(g), 0.92 * math.sin(g), -0.05)) for g in [math.radians(a) for a in range(-205, 60, 24)]]
    raiz(cerco, 0.13, 0.1, rng, M["raiz"], sub=2)
    # Apoyos: raíces que suben del suelo y se abren bajo el piso, y sombra maciza detrás
    for s in (1.6, 2.2, 2.8, 3.5, 4.2, 4.9, 5.5):
        q, t = en_eje(s)
        for k in (-1, 1):
            lado = Vector((-t.y, t.x, 0)).normalized() * k
            b = q + lado * 0.62
            raiz([(b.x + lado.x * 0.16, b.y + lado.y * 0.16, -0.06), (b.x, b.y, q.z * 0.35), (b.x - t.x * 0.12, b.y - t.y * 0.12, q.z - 0.14)],
                 0.14, 0.09, rng, M["raiz_osc"])
    for a in range(-150, 0, 30):
        g = math.radians(a)
        raiz([c + Vector((1.0 * math.cos(g), 1.0 * math.sin(g), -0.95)), c + Vector((0.8 * math.cos(g), 0.8 * math.sin(g), -0.5)),
              c + Vector((0.72 * math.cos(g + 0.2), 0.72 * math.sin(g + 0.2), -0.22))], 0.14, 0.08, rng, M["raiz_osc"])


# --- Setas ---------------------------------------------------------------------------------------------------------
def sombrero(centro, eje, radio, alto, n=10):
    """Sombrero claro con láminas y borde que brillan."""
    e = Vector(eje).normalized()
    a = e.cross(Vector((0, 1, 0)) if abs(e.y) < 0.9 else Vector((1, 0, 0))).normalized()
    b = e.cross(a)

    def vuelta(r, h):
        return [Vector(centro) + (a * math.cos(2 * math.pi * i / n) + b * math.sin(2 * math.pi * i / n)) * r * radio + e * h * alto
                for i in range(n)]
    malla("seta_luz", [vuelta(0.9, -0.04), vuelta(1.0, 0.1), vuelta(0.96, 0.26)], M["seta_luz"])
    malla("seta", [vuelta(0.97, 0.22), vuelta(0.84, 0.58), vuelta(0.52, 0.88), vuelta(0.12, 1.0)], M["seta"])
    if radio > 0.1:
        for g, q in ((0.4, 0.5), (2.5, 0.62), (4.6, 0.45)):  # motas
            kit.sphere("mota", radio * 0.11, M["seta_luz"], u=4, v=3,
                       loc=Vector(centro) + (a * math.cos(g) + b * math.sin(g)) * radio * q + e * alto * (1 - 0.55 * q ** 2.2))


def seta(x, y, alto, radio, inclina, rng):
    g = rng.uniform(0, 6.28)
    punta = Vector((x + inclina * math.cos(g), y + inclina * math.sin(g), alto))
    raiz([(x, y, -0.03), (x + inclina * 0.2 * math.cos(g), y + inclina * 0.2 * math.sin(g), alto * 0.5), punta], radio * 0.3, radio * 0.2,
         rng, M["seta"], sub=2 if radio > 0.18 else 1, lados=6, nudos=0.05)
    sombrero(punta, (inclina * math.cos(g), inclina * math.sin(g), alto), radio, radio * 0.75, n=16 if radio > 0.18 else 10)


def repisa(donde, a, radio):
    """Seta de repisa: media seta clavada en un tronco, que mira hacia «a» grados (desde -Y)."""
    g = math.radians(a)
    sombrero(Vector(donde), (0.25 * math.sin(g), -0.25 * math.cos(g), 1), radio, radio * 0.5)


def setas_alta():
    rng = random.Random(2)
    for s in ((0, 0, 0.78, 0.3, 0.1), (0.3, -0.16, 0.46, 0.19, 0.07), (-0.24, -0.2, 0.3, 0.14, 0.05), (0.12, -0.34, 0.17, 0.09, 0.03)):
        seta(*s, rng)


def setas_corro():
    rng = random.Random(6)
    for s in ((0, 0, 0.32, 0.15, 0.05), (0.2, 0.07, 0.2, 0.11, 0.04), (-0.17, 0.05, 0.24, 0.12, 0.05), (0.06, -0.19, 0.13, 0.08, 0.03),
              (-0.13, -0.16, 0.1, 0.06, 0.02)):
        seta(*s, rng)


PIEZAS = {"paredes": paredes, "tunel": tunel, "arbol_raiz": arbol_raiz, "casa_1": lambda: casa(1, 1), "casa_2": lambda: casa(2, -1),
          "pasarela": pasarela, "setas_alta": setas_alta, "setas_corro": setas_corro}
VECES = {"setas_alta": 3, "setas_corro": 5}  # cuántas pone el juego, para el presupuesto


# --- Salida --------------------------------------------------------------------------------------------------------
def fundir(nombre, nodos=None):
    """Una malla por material, con la oclusión de cada vértice en su color.
    nodos (opcional, kit drazgo del sello): {nombre: (padre o None, origen)}. Cada malla con la propiedad «nodo» cuelga de
    un vacío de ese nombre (colocado en «origen», marco de la pieza) y sus vértices quedan en el marco del nodo; sin
    la propiedad, de la raíz. Así una pieza lleva partes que el juego mueve por separado (losa, mitades del sello)."""
    obs = [o for o in bpy.data.objects if o.type == "MESH"]
    bpy.context.view_layer.update()
    vs, fs = [], []
    for o in obs:
        b = len(vs)
        vs += [o.matrix_world @ v.co for v in o.data.vertices]
        fs += [[b + i for i in p.vertices] for p in o.data.polygons]
    todo = BVHTree.FromPolygons(vs, fs)
    rng, rayos = random.Random(5), []
    while len(rayos) < 40:
        d = Vector([rng.uniform(-1, 1) for _ in range(3)])
        if 0.1 < d.length < 1:
            rayos.append(d.normalized())
    grupo = kit.empty(nombre)
    vacios, origenes = {None: grupo}, {None: Vector((0, 0, 0))}
    for n, (padre, origen) in (nodos or {}).items():
        origenes[n] = Vector(origen)
        vacios[n] = kit.empty(n, loc=origenes[n] - origenes[padre], parent=vacios[padre])
    por_mat = {}
    for o in obs:
        por_mat.setdefault((o.get("nodo"), o.data.materials[0]), []).append(o)
    for (nodo, mat), lista in por_mat.items():
        bm = bmesh.new()
        uv, col = bm.loops.layers.uv.new("UVMap"), bm.verts.layers.float_color.new("Color")
        for o in lista:
            me = o.data.copy()
            me.transform(o.matrix_world)
            bm.from_mesh(me)
            bpy.data.meshes.remove(me)
        bm.normal_update()
        for f in bm.faces:
            f.material_index = 0
        for v in bm.verts:
            util = [d for d in rayos if d.dot(v.normal) > 0.05]
            p = v.co + v.normal * 0.012
            tapa = 0.0
            for d in util:
                h = todo.ray_cast(p, d, 0.45)[3]
                if h is not None:
                    tapa += d.dot(v.normal) * (1 - h / 0.45)
            c = max(0.0, 1 - tapa / max(sum(d.dot(v.normal) for d in util), 1e-6))
            v[col] = (c, c, c, 1)
        if nodo:
            bmesh.ops.translate(bm, vec=-origenes[nodo], verts=bm.verts)
        me = bpy.data.meshes.new(f"{nodo or nombre}_{mat.name}")
        bm.to_mesh(me)
        bm.free()
        me.color_attributes.active_color_index = me.color_attributes.render_color_index = 0
        me.materials.append(mat)
        ob = bpy.data.objects.new(me.name, me)
        bpy.context.scene.collection.objects.link(ob)
        ob.parent = vacios[nodo]
    for o in obs:
        bpy.data.objects.remove(o, do_unlink=True)
    return grupo


def exportar(grupo, nombre):
    EXPORTADOS.mkdir(parents=True, exist_ok=True)
    bpy.context.view_layer.update()
    for o in bpy.context.view_layer.objects:
        o.select_set(o == grupo or o in grupo.children_recursive)
    bpy.ops.export_scene.gltf(filepath=str(EXPORTADOS / f"poblado_{nombre}_v1.glb"), export_format="GLB", use_selection=True,
                              export_animations=False, export_vertex_color="ACTIVE", export_all_vertex_colors=False)


def medir(grupo, nombre):
    tris = kit.tri_count(grupo)
    pts = [o.matrix_world @ v.co for o in grupo.children_recursive if o.type == "MESH" for v in o.data.vertices]
    alto = max(p.z for p in pts)
    print(f"PIEZA {nombre}: {tris} triángulos, alto {alto:.2f} m, radio en planta {max(p.to_2d().length for p in pts):.2f}"
          + (" <<< PASA DE 2,6" if alto > ALTO_PARED else ""))
    return tris


SUELTAS = [("setas_alta", (-16.0, 17.9, 0)), ("setas_alta", (-7.9, 20.7, 200)), ("setas_corro", (-8.3, 13.5, 30)),
           ("setas_corro", (-13.1, 18.5, 0)), ("setas_corro", (-7.8, 16.2, 140))]


def vista_conjunto():
    """Monta la plaza como en el juego (solo para las vistas)."""
    sitios = [("paredes", (*ORIGEN, 0)), ("tunel", (*ORIGEN, 0)), ("pasarela", (*ORIGEN, 0)), ("arbol_raiz", (-12.3, 17.2, 45)),
              ("casa_1", (-9.7, 13.9, 0)), ("casa_2", (-15.7, 19.6, 90)), *SUELTAS]
    for nombre, (x, z, giro) in sitios:
        antes = set(bpy.data.objects)
        bpy.ops.import_scene.gltf(filepath=str(EXPORTADOS / f"poblado_{nombre}_v1.glb"))
        for o in set(bpy.data.objects) - antes:
            if o.parent is None:
                o.location = P(x, 0, z)
                o.rotation_mode = "XYZ"
                o.rotation_euler = (0, 0, math.radians(giro))
    tierra = kit.material("suelo", "#4A3A2A", rough=0.95)
    kit.box("suelo", (10, 9, 0.5), tierra, loc=P(-12, -0.25, 17.1))
    kit.box("suelo_t", (3.4, 2.4, 0.5), tierra, loc=P(-5.4, -0.25, 14.4))


def vistas():
    PREVIEWS.mkdir(parents=True, exist_ok=True)
    kit.reset()
    materiales()
    vista_conjunto()
    kit.setup_preview(res=1400, samples=24, sun=5.5, ambient=2.2)
    for nombre, az, el, (x, h, z), orto in (("conjunto", 315, 35, (-11.2, 0.6, 17.0), 14.5), ("arbol_y_casa_2", 315, 30, (-14.0, 0.9, 18.2), 5.5),
                                            ("casa_1_y_rampa", 315, 30, (-11.2, 0.9, 14.2), 5.5), ("tunel", 315, 30, (-5.4, 0.9, 14.4), 4.5)):
        kit.render(kit.camera("cam_" + nombre, az, el, P(x, h, z), dist=30, ortho=orto), str(PREVIEWS / f"{nombre}.png"))
    print("RENDER OK")


if __name__ == "__main__":
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    total = 0
    for nombre, hacer in PIEZAS.items():
        kit.reset()
        materiales()
        hacer()
        grupo = fundir(nombre)
        total += medir(grupo, nombre) * VECES.get(nombre, 1)
        exportar(grupo, nombre)
    print(f"TOTAL EN EL JUEGO {total} triángulos (límite 40.000)")
    if "sin_vistas" not in args:
        vistas()
