"""La naturaleza que invade la variante «musgo» de Elanda (tarea estatua-elanda-variantes): enredaderas pegadas a la
piedra, ramas que cuelgan, raíces sobre el pedestal, maleza al pie y cojines de musgo con volumen. Nada toca el rostro.

Todo va al grupo «naturaleza»; el material de cada pieza («diosa_<nombre>») decide en qué malla del .glb acaba, y
EstatuaDiosa.PLANTAS le da su color en el juego. Lo llama variantes_estatua.py.
"""
import math
import random

import bmesh
import bpy
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree

import kit

ROSTRO_C = Vector((0.0, 0.03, 2.60))
LIBRE = 0.27  # m alrededor del centro de la cabeza sin ninguna planta
ARRIBA = Vector((0, 0, 1))
COLORES = {"hiedra": "#344A26", "hiedra_clara": "#52692E", "raiz": "#4A3A28", "bulto": "#46592A",
           "bulto_claro": "#606D2E", "maleza": "#4A5E2A"}


def _mat(nombre):
    return kit.material("diosa_" + nombre, COLORES[nombre], rough=0.95)


def _superficie(e, grupos):
    """Caras de la estatua de esos grupos: (BVH, [(centro, normal, área, esquinas)])."""
    vs, fs, caras = [], [], []
    for g in grupos:
        for o in e.PIEZAS[g]:
            base = len(vs)
            mios = [o.matrix_world @ v.co for v in o.data.vertices]
            vs += mios
            giro = o.matrix_world.to_3x3().inverted().transposed()
            for p in o.data.polygons:
                fs.append([base + i for i in p.vertices])
                caras.append(((o.matrix_world @ p.center), (giro @ p.normal).normalized(), p.area,
                              [mios[i] for i in p.vertices]))
    return BVHTree.FromPolygons(vs, fs), caras


def _hoja(e, base, a, n, largo, mat):
    """Hoja: rombo con el centro levantado, cerrada (6 triángulos). a: hacia la punta; n: hacia fuera."""
    a = (a - n * a.dot(n) * 0.8).normalized()
    b = n.cross(a).normalized()
    if any((base + a * largo * k - ROSTRO_C).length < LIBRE for k in (0.0, 1.0)):
        return
    bm = bmesh.new()
    P = lambda u, v, w: bm.verts.new(base + a * u * largo + b * v * largo + n * w)  # noqa: E731
    pie, der, punta, izq, centro = P(0, 0, 0), P(0.42, -0.46, 0.004), P(1, 0, 0.008), P(0.42, 0.46, 0.004), P(0.42, 0, 0.018)
    for t in ((pie, der, centro), (der, punta, centro), (punta, izq, centro), (izq, pie, centro), (pie, izq, punta, der)):
        bm.faces.new(t)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    e.en("naturaleza", kit._obj("hoja", bm, mat))


def _tallo_con_hojas(e, rng, pts, grueso, largo=(0.055, 0.085), cada=1.0):
    """pts: [(punto, normal hacia fuera)]. cada: fracción de puntos que llevan hojas."""
    puntos = [p for p, _ in pts]
    radios = [grueso - grueso * 0.65 * i / (len(puntos) - 1) for i in range(len(puntos))]
    e.en("naturaleza", kit.tube("tallo", puntos, radios, _mat("hiedra"), sides=3, estable=True))
    for i, (p, fuera) in enumerate(pts):
        if rng.random() > cada:
            continue
        seguir = (puntos[min(i + 1, len(pts) - 1)] - puntos[max(i - 1, 0)]).normalized()
        lado = fuera.cross(seguir).normalized()
        for k in (1, -1):
            if rng.random() < 0.2:
                continue
            a = (lado * k + seguir * rng.uniform(-0.3, 0.8)).normalized() + fuera * rng.uniform(0.1, 0.45)
            _hoja(e, p + fuera * 0.008, a.normalized(), fuera, rng.uniform(*largo),
                  _mat("hiedra_clara" if rng.random() < 0.45 else "hiedra"))


def _trepar(bvh, guia, paso=0.055, sobre=0.014):
    """Recorre la guía (puntos por fuera de la piedra) y pega cada tramo a la superficie más cercana."""
    pts = []
    for a, b in zip(guia, guia[1:]):
        n = max(int((b - a).length / paso), 1)
        for i in range(n):
            p = a.lerp(b, i / n)
            loc, normal, _, dist = bvh.find_nearest(p)
            fuera = (p - loc).normalized() if dist > 0.004 else normal
            q = loc + fuera * sobre
            if (q - ROSTRO_C).length >= LIBRE and (not pts or (q - pts[-1][0]).length > 0.012):
                pts.append((q, fuera))
    return pts


def _helice(z0, z1, a0, a1, radio=0.42, n=14):
    """Guía alrededor del cuerpo; ángulos en grados desde el frente, positivos hacia su izquierda (+X)."""
    guia = []
    for i in range(n + 1):
        t = i / n
        a = math.radians(a0 + (a1 - a0) * t)
        guia.append(Vector((radio * math.sin(a), -radio * math.cos(a), z0 + (z1 - z0) * t)))
    return guia


def _enroscar(camino, radio, vueltas, fase, n=22):
    """Guía en espiral alrededor de una polilínea (un brazo)."""
    largos = [(b - a).length for a, b in zip(camino, camino[1:])]
    total, guia = sum(largos), []
    for i in range(n + 1):
        d = total * i / n
        for (a, b), l in zip(zip(camino, camino[1:]), largos):
            if d <= l or b is camino[-1]:
                eje = (b - a).normalized()
                u = eje.orthogonal().normalized()
                giro = fase + 2 * math.pi * vueltas * i / n
                guia.append(a + eje * min(d, l) + (u * math.cos(giro) + eje.cross(u) * math.sin(giro)) * radio)
                break
            d -= l
    return guia


def _medio_ancho(z):
    """Semiancho del pedestal a la altura z (ver e.pedestal())."""
    for hasta, medio in ((0.14, 0.55), (0.2, 0.50), (0.5, 0.45), (0.56, 0.50), (0.66, 0.53)):
        if z <= hasta:
            return medio
    return 0.53


def _enredaderas_pedestal(e, rng):
    # Caras del pedestal: (normal, a lo largo). El frente es -Y; en él la hiedra no pasa del centro (la llama tallada).
    caras = {"frente": (Vector((0, -1, 0)), Vector((1, 0, 0))), "izquierda": (Vector((1, 0, 0)), Vector((0, 1, 0))),
             "derecha": (Vector((-1, 0, 0)), Vector((0, -1, 0))), "detras": (Vector((0, 1, 0)), Vector((-1, 0, 0)))}
    tallos = [("frente", [(0.40, 0.0), (0.33, 0.19), (0.37, 0.36), (0.26, 0.52), (0.29, 0.65)]),
              ("frente", [(0.45, 0.02), (0.44, 0.22), (0.30, 0.30), (0.21, 0.44)]),
              ("frente", [(-0.42, 0.0), (-0.36, 0.22), (-0.24, 0.36), (-0.30, 0.55), (-0.18, 0.65)]),
              ("izquierda", [(-0.38, 0.0), (-0.28, 0.18), (-0.34, 0.34), (-0.12, 0.45), (-0.16, 0.65)]),
              ("izquierda", [(-0.30, 0.0), (-0.02, 0.16), (0.03, 0.31), (0.22, 0.40), (0.20, 0.62)]),
              ("izquierda", [(-0.36, 0.2), (-0.14, 0.27), (0.08, 0.22), (0.38, 0.30)]),
              ("derecha", [(0.34, 0.0), (0.22, 0.2), (0.33, 0.40), (0.18, 0.58), (0.22, 0.65)]),
              ("derecha", [(0.30, 0.04), (0.02, 0.17), (-0.06, 0.36), (-0.24, 0.50)]),
              ("detras", [(0.30, 0.0), (0.10, 0.25), (0.20, 0.45), (0.05, 0.65)])]
    for cara, camino in tallos:
        n, t = caras[cara]
        pts = []
        for (a0, z0), (a1, z1) in zip(camino, camino[1:]):
            for i in range(4):
                q = i / 4
                z = z0 + (z1 - z0) * q
                a = a0 + (a1 - a0) * q + rng.uniform(-0.012, 0.012)
                pts.append((n * (_medio_ancho(z) + 0.012) + t * a + ARRIBA * max(z, 0.01), n))
        if camino[-1][1] > 0.6:  # pasa el canto y se arrastra hacia los pies
            a = camino[-1][0]
            for d, da in ((0.50, 0.0), (0.44, -0.05), (0.38, -0.02)):
                pts.append((n * d + t * (a + da) + ARRIBA * 0.664, ARRIBA))
        _tallo_con_hojas(e, rng, pts, 0.015)


def _enredaderas_figura(e, rng, bvh):
    V = Vector
    # Por la túnica hasta el pecho y la cadera.
    for guia, grueso in ((_helice(0.66, 2.16, 150, -55, n=20), 0.022), (_helice(0.66, 1.85, 250, 450), 0.018),
                         (_helice(0.66, 1.45, 20, -110, n=10), 0.015), (_helice(1.55, 2.02, 30, 130, n=8), 0.013)):
        _tallo_con_hojas(e, rng, _trepar(bvh, guia), grueso)
    # Enroscadas en los brazos.
    bajo = [V((-0.275, 0.0, 2.235)), V((-0.46, -0.04, 1.95)), V((-0.60, -0.34, 1.80))]
    alto = [V((0.275, 0.0, 2.235)), V((0.53, -0.04, 2.42)), V((0.62, -0.09, 2.68))]
    _tallo_con_hojas(e, rng, _trepar(bvh, _enroscar(bajo, 0.10, 2.0, 0.4), 0.05), 0.013, (0.045, 0.07))
    _tallo_con_hojas(e, rng, _trepar(bvh, _enroscar(alto, 0.10, 1.7, 2.2), 0.05), 0.012, (0.045, 0.07))
    # Por el ala: el hueso y el arranque de las plumas, por delante y por arriba.
    hueso = kit.suavizar(e.ALA_HUESO, 2)
    _tallo_con_hojas(e, rng, _trepar(bvh, [e.ala_punto(p.x, p.y + 0.09, -0.04) for p in hueso]), 0.018, (0.06, 0.095))
    _tallo_con_hojas(e, rng, _trepar(bvh, [e.ala_punto(p.x + 0.05, p.y - 0.14, -0.1) for p in hueso[:-1]]), 0.013)


def _colgantes(e, rng, bvh):
    """Ramas que cuelgan del ala, los brazos, el cinturón y la cornisa."""
    V = Vector
    desde = [(e.ala_punto(0.30, 0.34, -0.09), 0.55), (e.ala_punto(0.52, 0.56, -0.09), 0.62),
             (e.ala_punto(0.78, 0.74, -0.08), 0.42), (e.ala_punto(1.02, 0.66, -0.06), 0.28),
             (V((-0.47, -0.10, 1.90)), 0.50), (V((0.54, -0.10, 2.36)), 0.36), (V((0.26, -0.22, 1.78)), 0.34),
             (V((0.55, -0.40, 0.60)), 0.42), (V((0.57, 0.22, 0.62)), 0.50), (V((-0.55, -0.36, 0.60)), 0.40)]
    for punto, largo in desde:
        fuera = V((punto.x * 0.4, -1.0, 0)).normalized()
        if punto.z < 0.7:
            fuera = V((punto.x, punto.y, 0)).normalized()
        n = max(int(largo / 0.06), 3)
        pts = [(punto + V((rng.uniform(-0.015, 0.015), rng.uniform(-0.015, 0.015), -largo * i / n)), fuera)
               for i in range(n + 1)]
        pts = [(p, f) for p, f in pts if p.z > 0.03]
        _tallo_con_hojas(e, rng, pts, 0.008, (0.04, 0.066), 0.85)


def _raices(e, rng):
    """Raíces que suben desde el suelo y se agarran al pedestal, siguiendo sus escalones; cada una se abre en dos."""
    V = Vector
    ARRANQUE = [(0.0, 0.66), (0.10, 0.575), (0.18, 0.53), (0.34, 0.47), (0.52, 0.52), (0.66, 0.54), (0.672, 0.40)]
    for cara, donde, deriva, grueso in ((0, 0.36, -0.20, 0.038), (90, -0.22, 0.26, 0.034), (90, 0.34, -0.10, 0.028),
                                        (270, 0.05, 0.22, 0.036), (180, -0.12, 0.20, 0.03)):
        giro = Matrix.Rotation(math.radians(cara), 3, "Z")
        for rama, (hasta, separa) in enumerate(((len(ARRANQUE), 0.0), (5, 0.20))):
            pts = []
            for i, (z, fondo) in enumerate(ARRANQUE[:hasta]):
                t = i / (len(ARRANQUE) - 1)
                lado = donde + deriva * t + separa * max(t - 0.2, 0.0) * (1 if deriva < 0 else -1)
                lado += rng.uniform(-0.035, 0.035)
                pts.append(giro @ V((lado, -(fondo + 0.008), max(z, 0.005))))
            pts = kit.suavizar(pts, 2)
            r = grueso * (0.6 if rama else 1.0)
            radios = [r * (1.0 - 0.7 * i / (len(pts) - 1)) for i in range(len(pts))]
            e.en("naturaleza", kit.tube("raigon", pts, radios, _mat("raiz"), sides=5, estable=True))


def _cojin(e, rng, centro, normal, r, mat):
    """Cojín de musgo: un bulto irregular y aplastado, medio hundido en la piedra."""
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=1, radius=1.0)
    giro = normal.to_track_quat("Z", "Y").to_matrix()
    for v in bm.verts:
        k = rng.uniform(0.7, 1.25)
        v.co = centro + giro @ Vector((v.co.x * r * k, v.co.y * r * k * rng.uniform(0.7, 1.1), v.co.z * r * 0.5 * k))
    e.en("naturaleza", kit._obj("cojin", bm, mat))


def _cojines(e, rng, grupos, cuantos, radio, sube=0.35, donde=lambda p: True):
    """Reparte cojines por las caras que miran arriba de esos grupos, según su área."""
    _, caras = _superficie(e, grupos)
    validas = [c for c in caras if c[1].z > sube and donde(c[0]) and (c[0] - ROSTRO_C).length > LIBRE + radio[1]]
    if not validas:
        return
    for centro, normal, _, esquinas in rng.choices(validas, weights=[c[2] for c in validas], k=cuantos):
        a, b = rng.random(), rng.random()
        punto = centro.lerp(esquinas[0].lerp(esquinas[1], a), b * 0.8)
        _cojin(e, rng, punto, normal, rng.uniform(*radio), _mat("bulto_claro" if rng.random() < 0.35 else "bulto"))


def _maleza(e, rng):
    """Matas de hierba y helechos al pie, sin tapar la llama del frente."""
    mat = _mat("maleza")
    for k in range(34):
        a = 2 * math.pi * (k + rng.uniform(-0.4, 0.4)) / 34
        d = rng.uniform(0.60, 0.82)
        pie = Vector((d * math.sin(a), -d * math.cos(a), -0.01))
        alto = rng.uniform(0.1, 0.27) * (0.5 if abs(pie.x) < 0.25 and pie.y < 0 else 1.0)
        for _ in range(6):
            raiz = pie + Vector((rng.uniform(-0.05, 0.05), rng.uniform(-0.05, 0.05), 0))
            punta = raiz + Vector((rng.uniform(-0.09, 0.09), rng.uniform(-0.09, 0.09), alto * rng.uniform(0.6, 1.0)))
            bm = bmesh.new()
            base = [bm.verts.new(raiz + Vector((0.016 * math.cos(t), 0.016 * math.sin(t), 0))) for t in (0, 2.1, 4.2)]
            p = bm.verts.new(punta)
            for i in range(3):
                bm.faces.new([base[i], base[(i + 1) % 3], p])
            bm.faces.new(base[::-1])
            bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
            e.en("naturaleza", kit._obj("brizna", bm, mat))
    for x, y in ((0.70, -0.42), (-0.74, -0.30), (0.66, 0.46), (-0.60, 0.55)):  # helechos
        centro = Vector((x, y, 0.02))
        for k in range(6):
            a = 2 * math.pi * k / 6 + rng.uniform(-0.3, 0.3)
            d = Vector((math.cos(a), math.sin(a), 0))
            medio = centro + d * 0.09 + ARRIBA * 0.11
            _hoja(e, centro, (medio - centro).normalized(), (ARRIBA - d * 0.6).normalized(), 0.15, mat)
            _hoja(e, medio, (d - ARRIBA * 0.35).normalized(), (ARRIBA + d * 0.3).normalized(), 0.14, mat)


def invadir(e):
    rng = random.Random(21)
    bpy.context.view_layer.update()
    piedra = ["pedestal", "tunica", "torso", "brazo_alto", "brazo_bajo", "ala", "antorcha_alta", "antorcha_baja"]
    bvh, _ = _superficie(e, piedra)
    # Los cojines se reparten sobre la piedra antes de que las plantas la tapen.
    _cojines(e, rng, ["pedestal"], 46, (0.035, 0.085), donde=lambda p: p.z > 0.6 or p.z < 0.2)
    _cojines(e, rng, ["torso"], 34, (0.03, 0.06), 0.3, lambda p: p.z > 2.1)
    _cojines(e, rng, ["brazo_alto", "brazo_bajo"], 26, (0.028, 0.055), 0.3)
    _cojines(e, rng, ["ala"], 60, (0.028, 0.07), 0.25)
    _cojines(e, rng, ["tunica"], 22, (0.03, 0.065), -0.2, lambda p: p.z < 1.05)
    _enredaderas_pedestal(e, rng)
    _enredaderas_figura(e, rng, bvh)
    _colgantes(e, rng, bvh)
    _raices(e, rng)
    _maleza(e, rng)
    bpy.context.view_layer.update()
