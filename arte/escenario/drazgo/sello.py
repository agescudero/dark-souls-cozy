"""Kit drazgo del sello (tarea kit-drazgo-sello, tutorial 04): el cristal, el pedestal alto, la puerta grande con su sello
partido, el relieve del bastón y la balaustrada rota del mirador. Mismo lenguaje que drazgo_v1.py (docs/drazgos.md);
las piezas se registran allí, en PIEZAS. Todo en el marco de Blender: frente −Y (+Z en Godot), arriba +Z.
"""
import math

import bmesh
import bpy
from mathutils import Vector

import tallas as t
from tallas import M, kit

RELIEVE_JSON = t.PROYECTO / "docs" / "niveles" / "tutorial_04_relieve.json"

COBALTO = "#2A55FF"  # núcleo del cristal y mitades del sello (docs/niveles/tutorial_04_prompt.md §1)
COBALTO_CLARO = "#8FB0FF"  # aristas del cristal. Nada blanco: ningún canal pasa de 0,9
ALTO_CRISTAL = 0.75
RADIO_CRISTAL = 0.25


def _materiales_cobalto():
    """Materiales que brillan con su propio color. El juego les da su acabado por el nombre (KitDrazgo.CRISTALES)."""
    return {
        "nucleo": kit.material("drazgo_cristal_nucleo", COBALTO, rough=0.35, emit=1.0),
        "aristas": kit.material("drazgo_cristal_aristas", COBALTO_CLARO, rough=0.4, emit=1.0),
        "izq": kit.material("drazgo_sello_izq", COBALTO, rough=0.4, emit=1.0),
        "der": kit.material("drazgo_sello_der", COBALTO, rough=0.4, emit=1.0),
    }


# --- El cristal ------------------------------------------------------------------------------------------------------
def cristal_drazgo():
    """Bipirámide hexagonal facetada, con el origen en su centro (es su eje de giro y de flotación). El cuerpo es el
    núcleo; las aristas son varillas de 3 cm sobre sus 18 bordes, de otro material, que dibujan las facetas."""
    mats = _materiales_cobalto()
    alto, radio = ALTO_CRISTAL / 2, RADIO_CRISTAL
    arriba, abajo = Vector((0, 0, alto)), Vector((0, 0, -alto))
    ecuador = [Vector((radio * math.cos(math.tau * i / 6), radio * math.sin(math.tau * i / 6), 0)) for i in range(6)]
    bm = bmesh.new()
    va, vb = bm.verts.new(arriba), bm.verts.new(abajo)
    ring = [bm.verts.new(p) for p in ecuador]
    for i in range(6):
        j = (i + 1) % 6
        bm.faces.new((va, ring[i], ring[j]))
        bm.faces.new((vb, ring[j], ring[i]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    t.plano(kit._obj("nucleo", bm, mats["nucleo"]))
    bordes = [(arriba, p) for p in ecuador] + [(abajo, p) for p in ecuador] + \
             [(ecuador[i], ecuador[(i + 1) % 6]) for i in range(6)]
    for a, b in bordes:
        t.plano(kit.tube("arista", [a, b], [0.015, 0.015], mats["aristas"], sides=4, estable=True))


# --- El pedestal alto ------------------------------------------------------------------------------------------------
def pedestal_alto():
    """Plinto de 2,4 × 2,4 × 1,3 m (zócalo, moldura, cuerpo, moldura y cornisa), columna estriada de radio 0,35 hasta
    2,85 m y un remate de cuatro garras donde flota el cristal (su centro, a 3,6 m: nodo «Cristal»)."""
    t.sillar((2.4, 2.4, 0.3), (0, 0, 0.15), M["verde_osc"], bisel=0.06, tosco=0.015)
    t.sillar((2.26, 2.26, 0.12), (0, 0, 0.36), M["ocre"], bisel=0.04, tosco=0.01)
    t.sillar((2.0, 2.0, 0.7), (0, 0, 0.77), M["verde"], bisel=0.06, tosco=0.012)
    kit.box("cincho", (2.06, 2.06, 0.1), M["hierro"], bevel=0.02, loc=(0, 0, 0.77))
    t.sillar((2.26, 2.26, 0.12), (0, 0, 1.16), M["ocre"], bisel=0.04, tosco=0.01)
    t.sillar((2.4, 2.4, 0.1), (0, 0, 1.25), M["verde_osc"], bisel=0.05, tosco=0.012)
    t.emblema(0, -1.03, 0.55, 0.5)
    kit.cylinder("basa", 0.5, 0.42, 0.18, M["ocre"], segments=8, loc=(0, 0, 1.39))
    t.fuste(1.45, 2.8, 0.33, 0.30, estrias=8, fondo=0.05, giro=40.0, aros=8)
    kit.cylinder("cincho_col", 0.38, 0.38, 0.14, M["hierro"], segments=8, loc=(0, 0, 1.75))
    t.pinchos(1.75, 0.37, n=8)
    kit.cylinder("platillo", 0.46, 0.5, 0.15, M["ocre"], segments=8, loc=(0, 0, 2.9))
    for i in range(4):
        a = math.tau * (i + 0.5) / 4
        d = Vector((math.cos(a), math.sin(a), 0))
        t.curva([d * 0.42 + Vector((0, 0, 2.95)), d * 0.52 + Vector((0, 0, 3.03)), d * 0.5 + Vector((0, 0, 3.09))],
                0.075, M["claro"], lados=4, afilado=0.8)


# --- La puerta grande y su sello ---------------------------------------------------------------------------------------
ANCHO_LOSA, ALTO_LOSA, GRUESO_LOSA = 6.0, 4.5, 0.8
CENTRO_SELLO = (0.0, -GRUESO_LOSA / 2, 3.0)  # el frente de la losa, a 3,0 m de alto
RADIO_SELLO, ANILLO_SELLO, RENDIJA_SELLO, ESPINA_SELLO = 0.8, 0.10, 0.04, 0.08  # 1,6 m con las puntas de las espinas
NODOS = {"puerta_losa_grande": {"Marco": (None, (0, 0, 0)), "Losa": (None, (0, 0, 0)),
                                "SelloIzq": ("Losa", CENTRO_SELLO), "SelloDer": ("Losa", CENTRO_SELLO)}}


def _nodo(obj, nombre):
    """Marca una malla para que fundir() la cuelgue del nodo de ese nombre."""
    obj["nodo"] = nombre
    return obj


def _bezier(p0, c, p1, n=6):
    """Curva cuadrática de p0 a p1 con el control c, en n tramos."""
    return [((1 - k / n) ** 2 * p0[0] + 2 * (1 - k / n) * (k / n) * c[0] + (k / n) ** 2 * p1[0],
             (1 - k / n) ** 2 * p0[1] + 2 * (1 - k / n) * (k / n) * c[1] + (k / n) ** 2 * p1[1]) for k in range(n + 1)]


def _cinta(ruta, anchos):
    """Contorno de un trazo que sigue una ruta (x, z) y se afila: los lados izquierdo y derecho, desplazados la mitad del
    ancho de cada punto (el último, de punta)."""
    izq, der = [], []
    for k, (x, z) in enumerate(ruta):
        a, b = ruta[max(k - 1, 0)], ruta[min(k + 1, len(ruta) - 1)]
        dx, dz = b[0] - a[0], b[1] - a[1]
        largo = math.hypot(dx, dz) or 1.0
        nx, nz = -dz / largo, dx / largo
        w = anchos[k] / 2
        izq.append((x + nx * w, z + nz * w))
        der.append((x - nx * w, z - nz * w))
    return izq + list(reversed(der))


def _prisma_liso(contorno, y_frente, y_fondo, mat, nodo):
    """Prisma recto de un contorno (x, z) sin bisel (la runa va tallada a canto vivo y así gasta pocos triángulos)."""
    bm = bmesh.new()
    d = [bm.verts.new((x, y_frente, z)) for x, z in contorno]
    e = [bm.verts.new((x, y_fondo, z)) for x, z in contorno]
    bm.faces.new(d)
    bm.faces.new(list(reversed(e)))
    n = len(d)
    for k in range(n):
        bm.faces.new([d[k], d[(k + 1) % n], e[(k + 1) % n], e[k]])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return _nodo(t.plano(kit._obj("runa", bm, mat)), nodo)


def _mitad_sello(lado, mat, nodo):
    """Una mitad del sello (lado −1 = izquierda): una runa orca, angulosa pero fina. Aro de espinas por fuera y, dentro,
    un eje en punta del que salen dos cuernos curvos hacia arriba y dos espolones hacia abajo. La otra mitad es su
    espejo, con la rendija en medio; es un contorno por trazo (sin bisel) para gastar pocos triángulos."""
    _, cy, cz = CENTRO_SELLO
    m = RENDIJA_SELLO / 2
    ext, tope, ancho_aro = RADIO_SELLO - ESPINA_SELLO, RADIO_SELLO, ANILLO_SELLO

    def p(x, z):
        return (lado * (m + x), cz + z)

    # El aro: siete espinas en gancho por mitad (todas torcidas hacia arriba, como dientes de sierra) y la cara de
    # dentro lisa.
    fuera = []
    espinas = (-72, -36, 0, 36, 72)
    fuera.append(p(ext * math.cos(math.radians(-90)), ext * math.sin(math.radians(-90))))
    for ang in espinas:
        for da, r in ((-8, ext), (1, tope), (6, ext)):
            fuera.append(p(r * math.cos(math.radians(ang + da)), r * math.sin(math.radians(ang + da))))
    fuera.append(p(ext * math.cos(math.radians(90)), ext * math.sin(math.radians(90))))
    dentro = [p((ext - ancho_aro) * math.cos(math.radians(-90 + 18 * k)), (ext - ancho_aro) * math.sin(math.radians(-90 + 18 * k)))
              for k in range(11)]
    _prisma_liso(fuera + list(reversed(dentro)), cy - 0.07, cy - 0.01, mat, nodo)
    # La runa, 5 mm por delante del aro para que no se pisen las caras: un eje en punta de cuyo pie salen dos colmillos que
    # suben abriéndose y se cierran en la punta (como un tridente), y dos púas y una garra sobre el eje.
    delante, fondo = cy - 0.075, cy - 0.03
    _prisma_liso([p(0.0, -0.58), p(0.07, -0.44), p(0.07, 0.44), p(0.0, 0.60)], delante, fondo, mat, nodo)
    colmillo = _cinta([(0.06, -0.26), (0.26, -0.24), (0.42, -0.04), (0.45, 0.22), (0.35, 0.42)],
                      [0.12, 0.105, 0.09, 0.07, 0.006])
    _prisma_liso([p(x, z) for x, z in colmillo], delante, fondo, mat, nodo)
    for z in (0.12, 0.30):  # púas que se abren sobre el eje, entre los colmillos
        _prisma_liso([p(0.07, z), p(0.22, z + 0.12), p(0.07, z + 0.10)], delante, fondo, mat, nodo)
    _prisma_liso([p(0.07, -0.34), p(0.20, -0.52), p(0.07, -0.50)], delante, fondo, mat, nodo)  # la garra del pie


def puerta_losa_grande():
    """Marco (jambas y dintel), losa de 6 × 4,5 × 0,8 m y, delante, el sello de 1,6 m a 3,0 m de alto partido en dos
    mitades. Cada parte lleva la propiedad «nodo» y sale como su propio nodo (NODOS, fundir)."""
    mats = _materiales_cobalto()
    # El marco: a cada lado una jamba de 0,8 m de ancho; encima, el dintel de 0,9 m.
    for s in (-1, 1):
        x, z = s * (ANCHO_LOSA / 2 + 0.4), 0.0
        for alto, mat in ((0.4, "verde_osc"), (1.3, "verde"), (1.3, "verde_osc"), (1.5, "verde")):
            _nodo(t.sillar((0.8, 1.0, alto), (x, 0, z + alto / 2), M[mat], tosco=0.012), "Marco")
            z += alto
        for zc in (1.7, 3.2):
            _nodo(kit.box("cincho", (0.86, 1.06, 0.14), M["hierro"], bevel=0.02, loc=(x, 0, zc)), "Marco")
        _nodo(t.curva([(s * 3.0, -0.5, 3.6), (s * 3.05, -0.8, 3.9), (s * 3.1, -0.85, 4.2), (s * 3.15, -0.8, 4.6)], 0.15,
                      M["claro"], lados=4), "Marco")
    for x, ancho, mat in ((-2.5, 2.5, "verde_osc"), (0.0, 2.6, "ocre"), (2.5, 2.5, "verde_osc")):
        _nodo(t.sillar((ancho, 1.0, 0.9), (x, 0, ALTO_LOSA + 0.45), M[mat], tosco=0.015), "Marco")
    t.emblema(0, -0.52, ALTO_LOSA + 0.14, 0.6)
    for o in [o for o in bpy.data.objects if o.type == "MESH" and "nodo" not in o]:  # el emblema es del marco
        _nodo(o, "Marco")
    # La losa: sillares y, en medio, un campo liso donde se lee el sello.
    for x in (-2.0, 0.0, 2.0):
        _nodo(t.sillar((2.0, GRUESO_LOSA, 1.9), (x, 0, 0.95), M["verde"], tosco=0.012), "Losa")
        _nodo(t.sillar((2.0, GRUESO_LOSA, 0.5), (x, 0, 4.25), M["verde_osc"], tosco=0.012), "Losa")
    for s in (-1, 1):
        _nodo(t.sillar((1.9, GRUESO_LOSA, 2.1), (s * 2.05, 0, 2.95), M["verde_osc"], tosco=0.012), "Losa")
    _nodo(t.sillar((2.2, GRUESO_LOSA, 2.1), (0, 0, 2.95), M["verde"], bisel=0.03, tosco=0.0), "Losa")
    for z in (0.45, 4.0):
        _nodo(kit.box("banda", (5.9, 0.06, 0.14), M["hierro"], bevel=0.02, loc=(0, -GRUESO_LOSA / 2 - 0.02, z)), "Losa")
    _mitad_sello(-1, mats["izq"], "SelloIzq")
    _mitad_sello(1, mats["der"], "SelloDer")


# --- El relieve del bastón -----------------------------------------------------------------------------------------------
def relieve_baston():
    """Campo liso de 2,4 × 1,6 m con marco y el motivo de docs/niveles/tutorial_04_relieve.json en sus capas. Origen:
    centro de la base del campo. Sin emisión ni color: es piedra, y se lee por el sombreado."""
    motivo = t.leer_motivo("relieve_baston", RELIEVE_JSON)
    ancho, alto = motivo["ancho"], motivo["alto"]
    kit.box("campo", (ancho, 0.12, alto), M["verde"], loc=(0, 0.06, alto / 2))
    kit.box("marco_sup", (ancho + 0.3, 0.2, 0.15), M["verde_osc"], loc=(0, 0, alto + 0.075))
    for s in (-1, 1):
        kit.box("marco_lado", (0.15, 0.2, alto), M["verde_osc"], loc=(s * (ancho / 2 + 0.075), 0, alto / 2))
    capas = sorted(motivo["capas"], key=lambda c: c["saliente_cm"])
    n = len(capas)
    tonos = ["ocre"] if n == 1 else ["ocre", "claro"] if n == 2 else ["ocre"] + ["claro"] * (n - 2) + ["hueso"]
    for capa, tono in zip(capas, tonos):
        for forma in capa["formas"]:
            t.relieve(forma["borde"], forma["huecos"], capa["saliente_cm"] / 100, M[tono], ancho)


# --- La balaustrada del mirador -----------------------------------------------------------------------------------------
def _balaustre(x, alto=0.62):
    z0 = 0.22
    kit.cylinder("balaustre", 0.07, 0.06, alto, M["verde"], segments=8, loc=(x, 0, z0 + alto / 2))
    if alto > 0.5:
        kit.cylinder("collar", 0.09, 0.09, 0.05, M["claro"], segments=8, loc=(x, 0, z0 + alto / 2))


def balaustrada_entera_2():
    """Tramo de 2 m, 1 m de alto y 0,5 de fondo: zócalo, dos pilastras, siete balaustres y el pasamanos."""
    t.sillar((2.0, 0.5, 0.22), (0, 0, 0.11), M["verde_osc"], tosco=0.012)
    for s in (-1, 1):
        t.sillar((0.24, 0.44, 0.7), (s * 0.88, 0, 0.57), M["verde"], tosco=0.01)
    for k in range(7):
        _balaustre(-0.72 + 0.24 * k)
    t.sillar((2.0, 0.4, 0.16), (0, 0, 0.92), M["ocre"], tosco=0.012)
    kit.box("remate", (1.9, 0.12, 0.04), M["claro"], loc=(0, -0.05, 1.0))


def balaustrada_huecos_2():
    """El mismo tramo, roto: faltan cinco balaustres y un trozo del pasamanos y del zócalo (un hueco de 0,8 m por donde se pasa); queda un tocón."""
    t.sillar((0.7, 0.5, 0.22), (-0.65, 0, 0.11), M["verde_osc"], tosco=0.012)
    t.sillar((0.5, 0.5, 0.22), (0.75, 0, 0.11), M["verde_osc"], tosco=0.012)
    t.sillar((0.4, 0.45, 0.1), (0.1, 0.02, 0.05), M["verde_osc"], tosco=0.02)
    t.sillar((0.24, 0.44, 0.7), (-0.88, 0, 0.57), M["verde"], tosco=0.01)
    t.sillar((0.24, 0.44, 0.4), (0.88, 0, 0.42), M["verde"], tosco=0.02)
    for k in (0, 1):
        _balaustre(-0.72 + 0.24 * k)
    _balaustre(0.1, alto=0.28)  # el tocón
    t.sillar((0.7, 0.4, 0.16), (-0.65, 0, 0.92), M["ocre"], tosco=0.012)
    t.sillar((0.5, 0.4, 0.16), (0.75, 0, 0.92), M["ocre"], tosco=0.02)


def balaustrada_caida_2():
    """El tramo caído: el zócalo partido y el pasamanos y los balaustres tirados por el suelo (≤ 0,3 m), dentro de una
    planta de 2 × 0,7 m."""
    t.sillar((0.95, 0.46, 0.2), (-0.5, 0.0, 0.1), M["verde_osc"], tosco=0.02)
    t.sillar((0.8, 0.44, 0.16), (0.55, 0.02, 0.08), M["verde_osc"], tosco=0.02, rot=(0, 0, 6))
    t.sillar((0.95, 0.3, 0.14), (0.05, -0.2, 0.07), M["ocre"], tosco=0.015, rot=(0, 0, -6))
    t.sillar((0.7, 0.3, 0.14), (-0.55, 0.24, 0.07), M["ocre"], tosco=0.015, rot=(0, 0, 9))
    for x, y, ang in ((-0.1, 0.24, 8), (0.45, 0.25, -7), (0.75, -0.22, 5)):
        kit.cylinder("balaustre_caido", 0.06, 0.055, 0.5, M["verde"], segments=8, loc=(x, y, 0.06), rot=(0, 90, ang))
    t.sillar((0.24, 0.3, 0.22), (0.1, 0.05, 0.11), M["verde"], tosco=0.02)
