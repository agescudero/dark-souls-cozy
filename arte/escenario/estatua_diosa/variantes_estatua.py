"""Variantes de la estatua de Elanda (tarea estatua-elanda-variantes), sobre la geometría de estatua_diosa_v1.py:

  musgo: la estatua entera, gastada e invadida por la naturaleza (naturaleza_estatua.py) y con musgo pintado;
  rota:  derrumbada por el tiempo: un corte en diagonal deja en pie el hombro y el brazo de la antorcha alta; en el
         suelo, la cabeza, el otro lado del pecho, el brazo de la antorcha baja y el ala (en dos).

El musgo se pinta en el canal verde del color de vértice (piedra_tallada.gdshader, «musgo_pintado»), nunca en el rostro.
No se ejecuta solo: lo llama el script de la estatua, que se pasa a sí mismo como «e».
"""
import math
import random

import bmesh
import bpy
from mathutils import Matrix, Vector
from mathutils.geometry import delaunay_2d_cdt
from mathutils.bvhtree import BVHTree

import kit
import naturaleza_estatua

MELLAS = 2.2  # las esquinas del pedestal, más comidas
TRIS_MAX = {"musgo": 22000, "rota": 10000}
ROSTRO_C, ROSTRO_R = Vector((0.0, 0.03, 2.60)), 0.24  # para comprobar que ahí no hay musgo (solo en «musgo»)


def aplicar(e, variante, M, vacios):
    """Transforma la estatua recién construida y deja en e.INFO lo que fundir() necesita saber."""
    if variante == "musgo":
        _musgo(e)
        return vacios
    if variante == "rota":
        return _rota(e, M, vacios)
    raise ValueError("variante desconocida: " + variante)


def _codificar(m):
    """El color de vértice se guarda en sRGB y el glTF lo pasa a lineal: así el sombreador recibe «m» tal cual."""
    m = min(max(m, 0.0), 1.0)
    return m * 12.92 if m <= 0.0031308 else 1.055 * m ** (1 / 2.4) - 0.055


def _tris(e):
    return sum(len(p.vertices) - 2 for obs in e.PIEZAS.values() for o in obs for p in o.data.polygons)


def _es_rostro(grupo, ob):
    return grupo == "cara" or ob.name.startswith(("sombra", "nariz", "cara"))


# --- musgo --------------------------------------------------------------------------------------------------------
def _musgo_figura(grupo, ob, co, n):
    """Cuánto musgo (0 a 1) lleva un vértice de la estatua entera."""
    if _es_rostro(grupo, ob) or grupo == "naturaleza" or (co - ROSTRO_C).length < ROSTRO_R:
        return 0.0
    if grupo == "pedestal":
        return 1.0 if n.z > 0.5 else 0.9 if co.z < 0.25 else 0.72
    if ob.name.startswith("pie"):
        return 1.0
    if grupo == "tunica":  # más abajo y en el fondo de los pliegues
        alto = min(max((co.z - 0.7) / 1.1, 0.0), 1.0)
        hondo = math.cos(18 * math.atan2(co.x, -co.y))
        return 0.95 - 0.4 * alto + (0.05 if hondo < -0.3 else -0.2)
    if ob.name.startswith("hombrera") or (grupo == "torso" and co.z > 2.15 and n.z > 0.2):
        return 1.0 if n.z > 0.0 else 0.6
    if grupo in ("yelmo", "pelo", "cuello"):
        return 0.8 if n.z > 0.5 else 0.45
    return 0.95 if n.z > 0.25 else 0.55


def _musgo(e):
    naturaleza_estatua.invadir(e)

    def destino(grupo, ob, por_defecto):
        return ob.data.materials[0].name.removeprefix("diosa_") if grupo == "naturaleza" else por_defecto

    def musgo(grupo, ob, co, n):
        m = _musgo_figura(grupo, ob, co, n)
        if (co - ROSTRO_C).length < ROSTRO_R and m > 0:
            raise AssertionError("musgo en el rostro: %s / %s" % (grupo, ob.name))
        return _codificar(m)

    def medir():
        vs = [o.matrix_world @ v.co for o in e.PIEZAS["naturaleza"] for v in o.data.vertices]
        radio = max(Vector((v.x, v.y)).length for v in vs if v.z < 0.45)
        cara = min((v - ROSTRO_C).length for v in vs)
        llama = [v for v in vs if v.y < -0.4 and abs(v.x) < 0.12 and 0.24 < v.z < 0.46]
        print("PLANTAS radio al pie %.2f m | a %.2f m de la cabeza %s | sobre la llama: %d vértices %s" % (
            radio, cara, "" if cara >= ROSTRO_R else "<<<", len(llama), "" if len(llama) < 30 else "<<<"))
        t = _tris(e)
        print("VARIANTE musgo TRIANGULOS %d %s" % (t, "" if t <= TRIS_MAX["musgo"] else "<<<"))

    e.INFO.update(destino=destino, musgo=musgo, medir=medir)


# --- rota ---------------------------------------------------------------------------------------------------------
# Altura de la rotura según el ángulo desde el frente (positivo hacia su izquierda): en diagonal, del hombro que aguanta
# el brazo en alto (90°) a la cintura del lado contrario (270°), con escalones. La llama del peto (0°) se salva.
CORTE = [(0, 2.17), (20, 2.20), (28, 2.30), (55, 2.27), (65, 2.34), (112, 2.33), (122, 2.22), (150, 2.21), (158, 2.08),
         (185, 2.06), (195, 1.94), (225, 1.98), (235, 1.87), (272, 1.89), (282, 2.02), (308, 1.97), (318, 2.07),
         (332, 2.15), (360, 2.17)]
CIMA = 2.34  # lo más alto de la piedra partida


def corte(grados):
    """Altura de la rotura en ese ángulo desde el frente. La comparten el tronco en pie y el torso caído: encajan."""
    x = grados % 360
    for (a, za), (b, zb) in zip(CORTE, CORTE[1:]):
        if x <= b:
            return za + (zb - za) * (x - a) / (b - a)
    return CORTE[-1][1]


def _superficie_partida(borde, rng):
    """Cierra un borde irregular con triángulos sin orden (ni aros ni abanico: eso parece una tapa). Las alturas van del
    borde hacia la media, con saltos."""
    medio = sum(borde, Vector()) / len(borde)
    n, dentro = len(borde), []
    for fraccion, cuantos in ((0.74, 17), (0.45, 9), (0.14, 3)):
        desfase = rng.random()
        for i in range(cuantos):
            p = borde[int((i + desfase) * n / cuantos) % n]
            r = fraccion + rng.uniform(-0.09, 0.09)
            q = medio.lerp(p, r)
            q.z = min(medio.z + (p.z - medio.z) * r + rng.uniform(-0.035, 0.035), CIMA)
            dentro.append(q)
    puntos = borde + dentro
    _, _, caras, orig, _, _ = delaunay_2d_cdt([p.xy for p in puntos], [(k, (k + 1) % n) for k in range(n)],
                                              [list(range(n))], 1, 1e-6)
    return puntos, [[orig[v][0] for v in f] for f in caras]


def _busto(z, phi):
    d = min(abs((phi - c + 180) % 360 - 180) for c in (30, -30))
    return 0.035 * math.exp(-(d / 19) ** 2) * math.exp(-((z - 2.07) / 0.07) ** 2)


def _torso_en_pie(e, M):
    """El peto desde el cinturón hasta la rotura, con la piedra partida a la vista."""
    rng = random.Random(31)
    n = 48
    filas = []
    for t in (0.0, 0.25, 0.5, 0.75, 1.0):
        fila = []
        for k in range(n):
            phi = 360 * k / n
            z = 1.78 + (corte(phi) - 1.78) * t + (rng.uniform(-0.018, 0.012) if t == 1.0 else 0.0)
            fila.append(e.torso_en(z, phi, _busto(z, phi)))
        filas.append(fila)
    puntos, caras = _superficie_partida(filas[-1], rng)
    peto = e.en("torso", e.malla("peto_roto", filas, M, tapas=False))
    bm = bmesh.new()
    bm.from_mesh(peto.data)
    bm.faces.new([v for v in bm.verts if v.co.z < 1.781][::-1])
    bm.to_mesh(peto.data)
    bm.free()
    bm = bmesh.new()
    vs = [bm.verts.new(p) for p in puntos]
    for f in caras:
        cara = bm.faces.new([vs[i] for i in f])
        cara.normal_update()
        if cara.normal.z < 0:
            cara.normal_flip()
    rotura = e.en("torso", kit._obj("rotura_pecho", bm, M))
    for poligono in rotura.data.polygons:
        poligono.use_smooth = False


def _torso_caido(e, M):
    """La otra mitad del pecho: la espalda y el costado del lado que se hundió, desde la rotura hasta el cuello."""
    rng = random.Random(33)
    filas = []
    for t in (0.0, 0.3, 0.55, 0.8, 1.0):
        fila = []
        for k in range(15):
            phi = 160 + 180 * k / 14
            z = corte(phi) + (2.35 - corte(phi)) * t
            fila.append(e.torso_en(z, phi, _busto(z, phi)))
        for s in (0.25, 0.5, 0.75):  # la cara partida, por dentro
            q = fila[14].lerp(fila[0], s)
            q += Vector((rng.uniform(-0.05, 0.03), rng.uniform(-0.04, 0.04), rng.uniform(-0.02, 0.02)))
            fila.append(q)
        filas.append(fila)
    e.en("torso_caido", e.malla("peto_caido", filas, M))


def _repartir_peto(e):
    """Las escamas de la égida se quedan con su lado del pecho; las que cruzan la rotura se han perdido."""
    for o in [o for o in e.PIEZAS["torso"] if o.name.startswith("escama")]:
        puntos = [o.matrix_world @ v.co for v in o.data.vertices]
        sobra = [p.z - corte(math.degrees(math.atan2(p.x, -p.y))) for p in puntos]
        if max(sobra) <= 0.02:
            continue
        e.PIEZAS["torso"].remove(o)
        if min(sobra) >= -0.02:
            e.en("torso_caido", o)
        else:
            bpy.data.objects.remove(o, do_unlink=True)


def _munon(e, grupo, punto, eje, radio, M, semilla):
    """Piedra partida en el extremo de un cuello, un hombro o el hueso del ala: un tapón irregular."""
    rng = random.Random(semilla)
    eje = Vector(eje).normalized()
    u = eje.orthogonal().normalized()
    v = eje.cross(u)
    aro = lambda d, r, ruido: [Vector(punto) + eje * (d + rng.uniform(-ruido, ruido)) +  # noqa: E731
                               (u * math.cos(a) + v * math.sin(a)) * r for a in (2 * math.pi * k / 7 for k in range(7))]
    e.en(grupo, e.malla("rotura", [aro(0.0, radio, 0.0), aro(0.025, radio * 0.95, 0.018), aro(0.035, radio * 0.4, 0.015)], M))


def _partir_ala(e, M):
    """Reparte las plumas entre la raíz y la punta y rehace el hueso en dos."""
    for o in [o for o in e.PIEZAS["ala"] if o.name.startswith("hueso")]:
        e.PIEZAS["ala"].remove(o)
        bpy.data.objects.remove(o, do_unlink=True)
    hueso = kit.suavizar(e.ALA_HUESO, 3)
    n, mitad = len(hueso), len(hueso) // 2
    radios = [0.07 - 0.035 * i / (n - 1) for i in range(n)]
    plumas = e.PIEZAS.pop("ala")
    partes = {"ala_raiz": [], "ala_punta": []}
    corte_u = e.ala_punto(hueso[mitad].x, hueso[mitad].y)
    for o in plumas:  # las 4 primeras esquinas de una pluma son su base, sobre el hueso
        base = sum((o.data.vertices[i].co for i in range(4)), Vector()) / 4
        partes["ala_raiz" if (base - e.ALA_RAIZ).length < (corte_u - e.ALA_RAIZ).length else "ala_punta"].append(o)
    for nombre, desde, hasta in (("ala_raiz", 0, mitad + 1), ("ala_punta", mitad, n)):
        e.PIEZAS[nombre] = partes[nombre]
        e.en(nombre, kit.tube("hueso", [e.ala_punto(p.x, p.y) for p in hueso[desde:hasta]], radios[desde:hasta], M,
                              sides=6, estable=True))
    eje = e.ala_punto(hueso[mitad + 1].x, hueso[mitad + 1].y) - e.ala_punto(hueso[mitad - 1].x, hueso[mitad - 1].y)
    _munon(e, "ala_raiz", corte_u - eje.normalized() * 0.01, eje, radios[mitad], M, 41)
    _munon(e, "ala_punta", corte_u + eje.normalized() * 0.01, -eje, radios[mitad], M, 42)


# Cómo cae cada trozo: giros (eje, grados) aplicados en orden alrededor de su centro, y dónde queda (x, y). El frente es
# -Y y la cámara del juego mira desde +X, -Y. «hunde»: cuánto se clava en el suelo (m).
CAIDA = {
    # Cabeza boca arriba: el rostro sigue mirando al cielo, algo vuelto hacia la cámara.
    "trozo_cabeza": ([("X", -30), ("Y", 16), ("Z", 28)], (0.42, -1.22), 0.02),
    "trozo_torso": ([("Y", 74), ("Z", -35)], (-0.78, -0.98), 0.04),
    "trozo_brazo": ([("alinear", (-0.335, -0.375, -0.455))], (1.15, -0.05), 0.02),
    "trozo_ala_raiz": ([("Z", 16), ("Y", 8), ("X", -84), ("Z", 62)], (-1.30, 0.20), 0.02),
    "trozo_ala_punta": ([("Z", 16), ("X", -86), ("Z", 195)], (0.62, 1.30), 0.02),
}
GRUPOS = {"trozo_cabeza": ["cuello", "cara", "yelmo", "pelo"], "trozo_torso": ["torso_caido"],
          "trozo_brazo": ["brazo_bajo", "antorcha_baja", "antorcha_baja_mano"],
          "trozo_ala_raiz": ["ala_raiz"], "trozo_ala_punta": ["ala_punta"]}
ENTEROS = ["pedestal", "tunica", "torso", "brazo_alto", "antorcha_alta", "antorcha_alta_mano"]  # lo que sigue en pie


def _quitar(e, grupo, prefijos=None):
    for o in [o for o in e.PIEZAS.get(grupo, []) if prefijos is None or o.name.startswith(prefijos)]:
        e.PIEZAS[grupo].remove(o)
        bpy.data.objects.remove(o, do_unlink=True)


def _rota(e, M, vacios):
    llama_alta, llama_baja = vacios
    # En pie: pedestal, túnica, cinturón y faldellín, el pecho hasta la rotura y el brazo de la antorcha alta.
    _repartir_peto(e)
    _quitar(e, "torso", ("peto",))
    _torso_en_pie(e, M)
    _torso_caido(e, M)
    # La cabeza, partida por el cuello.
    _quitar(e, "cuello")
    e.en("cuello", kit.tube("cuello", [(0, 0.024, 2.37), (0, 0.027, 2.43), (0, 0.03, 2.5)], [0.076, 0.072, 0.078], M, sides=8))
    _munon(e, "cuello", (0, 0.024, 2.375), (0, -0.05, -1), 0.072, M, 43)
    _munon(e, "brazo_bajo", (-0.285, 0.0, 2.24), (1, 0, -0.55), 0.074, M, 44)
    _partir_ala(e, M)
    bpy.context.view_layer.update()

    origenes = {}
    for nombre, (giros, (x, y), hunde) in CAIDA.items():
        obs = [o for g in GRUPOS[nombre] for o in e.PIEZAS[g]]
        mundo = {o: o.matrix_world.copy() for o in obs}
        vs = [mundo[o] @ v.co for o in obs for v in o.data.vertices]
        centro = sum(vs, Vector()) / len(vs)
        R = Matrix.Identity(4)
        for eje, grados in giros:
            if eje == "alinear":  # tumba esa dirección en el suelo, a lo largo de Y
                R = Vector(grados).rotation_difference(Vector((0.12, 1.0, 0.0))).to_matrix().to_4x4() @ R
            else:
                R = Matrix.Rotation(math.radians(grados), 4, eje) @ R
        T = R @ Matrix.Translation(-centro)
        caidos = [T @ v for v in vs]
        cx = (min(v.x for v in caidos) + max(v.x for v in caidos)) / 2
        cy = (min(v.y for v in caidos) + max(v.y for v in caidos)) / 2
        T = Matrix.Translation((x - cx, y - cy, -min(v.z for v in caidos) - hunde)) @ T
        for o in obs:
            o.data.transform(T @ mundo[o])
        for o in obs:
            o.parent = None
            o.matrix_world = Matrix.Identity(4)
        if nombre == "trozo_brazo":
            llama_baja.location = T @ llama_baja.matrix_world.translation
        origenes[nombre] = Vector((x, y, 0))
    bpy.context.view_layer.update()
    trozo_de = {g: nombre for nombre, grupos in GRUPOS.items() for g in grupos}

    def destino(grupo, ob, por_defecto):
        if grupo not in trozo_de:
            return por_defecto
        return trozo_de[grupo] + ("_sombra" if ob.name.startswith("sombra") else "")

    def musgo(grupo, ob, co, n):
        if _es_rostro(grupo, ob):
            return 0.0
        if grupo == "pedestal":
            return _codificar(_musgo_figura(grupo, ob, co, n))
        if grupo in ENTEROS:
            if ob.name.startswith("rotura"):
                return _codificar(0.65 if n.z > 0.3 else 0.25)  # en la rotura, donde se posa el agua
            if grupo == "tunica":
                hondo = math.cos(18 * math.atan2(co.x, -co.y))
                alto = min(max((co.z - 0.7) / 1.0, 0.0), 1.0)
                return _codificar((0.95 - 0.45 * alto) if hondo < -0.3 or ob.name.startswith("pie") else 0.2)
            return _codificar(0.8 if n.z > 0.45 else 0.0)
        return _codificar(0.8 if n.z > 0.55 else 0.45 if co.z < 0.07 else 0.0)  # caídos: lo que mira al cielo

    def medir():
        arboles = {nombre: _arbol(e, grupos) for nombre, grupos in GRUPOS.items()}
        pie = _arbol(e, ENTEROS)
        nombres = list(arboles)
        for i, a in enumerate(nombres):
            vs, bvh = arboles[a]
            bajo = min(v.z for v in vs)
            radio = max(Vector((v.x, v.y)).length for v in vs)
            cruces = [b for b in nombres[i + 1:] if bvh.overlap(arboles[b][1])] + (["en pie"] if bvh.overlap(pie[1]) else [])
            print("TROZO %-16s suelo %5.1f cm | radio %.2f m | alto %.2f m | cruza %s %s" % (
                a, bajo * 100, radio, max(v.z for v in vs), cruces or "nada",
                "<<<" if cruces or radio > 2.2 or not -0.05 <= bajo <= 0.005 else ""))
        alto = max(v.z for v in pie[0])
        print("ROTA en pie %.2f m %s" % (alto, "" if 3.0 < alto <= 3.15 else "<<<"))
        t = _tris(e)
        print("VARIANTE rota TRIANGULOS %d %s" % (t, "" if t <= TRIS_MAX["rota"] else "<<<"))

    e.INFO.update(destino=destino, musgo=musgo, medir=medir, origenes=origenes, vacios_de={"trozo_brazo": "llama_baja"})
    return [llama_alta, llama_baja]


def _arbol(e, grupos):
    vs, fs = [], []
    for g in grupos:
        for o in e.PIEZAS[g]:
            b = len(vs)
            vs += [o.matrix_world @ v.co for v in o.data.vertices]
            fs += [[b + i for i in p.vertices] for p in o.data.polygons]
    return vs, BVHTree.FromPolygons(vs, fs)
