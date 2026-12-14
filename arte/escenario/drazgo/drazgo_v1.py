"""Kit de arquitectura drazga (tarea kit-drazgo): una función por pieza, exportada a arte/exportados/drazgo/ y medida
contra su planta, su altura y su presupuesto de triángulos. El choque y el acabado los pone el juego (KitDrazgo).

Rejilla de 1 m: el origen de cada pieza es el centro de su planta, a ras de suelo; el frente mira a -Y (+Z en Godot).

    blender --background --python arte/escenario/drazgo/drazgo_v1.py                    # todas: .glb, medidas y hoja
    blender --background --python arte/escenario/drazgo/drazgo_v1.py -- columna arco    # solo esas (sin hoja)
    blender --background --python arte/escenario/drazgo/drazgo_v1.py -- hoja            # solo la hoja de vistas
"""
import math
import sys
from pathlib import Path

AQUI = Path(__file__).resolve().parent
PROYECTO = AQUI.parents[2]
sys.dont_write_bytecode = True
sys.path[:0] = [str(AQUI), str(PROYECTO / "arte" / "escenario" / "poblado_rume")]

import bpy  # noqa: E402
import numpy as np  # noqa: E402
from mathutils import Vector  # noqa: E402

import tallas as t  # noqa: E402
from tallas import M, RNG, kit  # noqa: E402
from poblado_rume_v1 import fundir  # noqa: E402  (una malla por material, con la oclusión en el vértice)

EXPORTADOS = PROYECTO / "arte" / "exportados" / "drazgo"
PREVIEWS = PROYECTO / "arte" / "previews" / "drazgo"


# --- Muros -------------------------------------------------------------------------------------------------------------
def hilada(x0, x1, z, alto, fondo, mat=None, traba=False):
    """Una fila de sillares de x0 a x1, con su cara de abajo en z. «traba» empieza con uno corto."""
    x, i = x0, 0
    while x < x1 - 0.01:
        a = 0.9 if (traba and i == 0) else RNG.uniform(1.4, 2.0)
        if x1 - (x + a) < 0.7:
            a = x1 - x
        t.sillar((a - 0.04, fondo - 0.06, alto - 0.03), (x + a / 2, 0, z + alto / 2), mat, tosco=0.025)
        x, i = x + a, i + 1


def nucleo(x0, x1, alto, fondo=0.46):
    """La junta: lo oscuro que se ve entre sillares."""
    t.sillar((x1 - x0 - 0.32, fondo, alto - 0.18), ((x0 + x1) / 2, 0, alto / 2 - 0.09), M["junta"], bisel=0.01, tosco=0)


def muro(largo, alto, con_emblema=False):
    x0, x1 = -largo / 2, largo / 2
    zocalo, alba = (0.25, 0.3) if alto > 1.5 else (0.2, 0.24)
    hiladas = 2 if alto > 1.5 else 1
    h = (alto - zocalo - alba) / hiladas
    nucleo(x0, x1, alto - 0.06)
    hilada(x0, x1, 0, zocalo, 1.0, M["verde_osc"])
    for i in range(hiladas):
        hilada(x0, x1, zocalo + i * h, h, 0.86, traba=i % 2 == 1)
    hilada(x0, x1, alto - alba, alba, 1.0, M["ocre"])
    if alto > 1.5:
        frente = -0.47
        t.friso(x0 + 0.15, x1 - 1.45 if con_emblema else x1 - 0.1, frente, 1.32)
        if con_emblema:
            t.emblema(x1 - 0.75, frente - 0.02, 1.36, 0.72)


def muro_roto():
    """Entero por la izquierda y desmoronado hacia la derecha; los tres escalones son los de su choque."""
    nucleo(-2.0, -0.6, 2.4)
    nucleo(-0.6, 0.8, 1.55)
    nucleo(0.8, 2.0, 0.75)
    hilada(-2.0, 2.0, 0, 0.25, 1.0, M["verde_osc"])
    hilada(-2.0, 0.85, 0.25, 0.65, 0.86)
    hilada(0.85, 1.95, 0.25, 0.6, 0.86, M["verde_osc"])
    hilada(-2.0, 0.6, 0.9, 0.72, 0.86, traba=True)
    hilada(-2.0, -0.55, 1.62, 0.6, 0.86)
    hilada(-2.0, -0.7, 2.22, 0.28, 1.0, M["ocre"])
    for x, z, tam, giro in ((1.5, 0.98, (0.6, 0.6, 0.3), (8, -14, 20)), (0.2, 1.73, (0.55, 0.6, 0.28), (0, 12, -8)),
                            (-0.4, 2.0, (0.35, 0.5, 0.4), (-6, 25, 10))):
        t.sillar(tam, (x, -0.05, z), tosco=0.05, rot=giro)


def contrafuerte():
    for i, (ancho, fondo) in enumerate(((0.96, 0.98), (0.82, 0.76), (0.68, 0.54))):
        t.sillar((ancho, fondo, 0.79), (0, 0.5 - fondo / 2, 0.4 + i * 0.8), M["verde_osc"], tosco=0.02)
    t.curva([(0, 0.05, 2.3), (0, -0.28, 2.55), (0, -0.3, 2.95), (0, -0.1, 3.2)], 0.17, M["claro"])


def hornacina():
    for s in (-1, 1):
        for i, (alto, mat) in enumerate(((0.45, "verde"), (0.55, "verde_osc"), (0.5, "verde"))):
            t.sillar((0.46, 0.86, alto), (s * 0.77, 0, 0.7 + sum((0.45, 0.55, 0.5)[:i]) + alto / 2), M[mat], tosco=0.015)
    hilada(-1.0, 1.0, 0, 0.25, 1.0, M["verde_osc"])
    hilada(-1.0, 1.0, 0.25, 0.45, 0.94)
    t.sillar((1.9, 0.36, 1.55), (0, 0.22, 1.45), M["junta"], bisel=0.01, tosco=0)  # el fondo del nicho
    for s in (-1, 1):  # el arco apuntado del nicho: dos piezas que se juntan arriba
        t.dovela([(s * 0.54, 1.45), (s * 0.34, 1.82), (s * 0.02, 2.04), (s * 0.02, 2.2), (s * 0.98, 2.2),
                  (s * 0.98, 1.45)], 0.9, M["verde"], bisel=0.04)
        t.curva([(s * 0.62, -0.47, 1.42), (s * 0.45, -0.47, 1.85), (s * 0.03, -0.47, 2.1)], 0.05, M["claro"],
                lados=4, afilado=0.3)
    hilada(-1.0, 1.0, 2.2, 0.3, 1.0, M["ocre"])


# --- Columnas ------------------------------------------------------------------------------------------------------------
def columna():
    t.sillar((1.33, 1.33, 0.34), (0, 0, 0.17), M["verde_osc"], tosco=0.015)
    kit.cylinder("basa", 0.66, 0.54, 0.24, M["ocre"], segments=8, loc=(0, 0, 0.45))
    t.fuste(0.55, 2.5, 0.52, 0.4)
    kit.cylinder("cincho", 0.56, 0.56, 0.2, M["hierro"], segments=7, loc=(0, 0, 0.9))
    t.pinchos(0.9, 0.55)
    for i in range(10):  # corona de hojas apuntadas bajo el capitel
        a = math.tau * i / 10
        d = Vector((math.cos(a), math.sin(a), 0))
        kit.tube("hoja_cap", [d * 0.42 + Vector((0, 0, 2.3)), d * 0.54 + Vector((0, 0, 2.6)),
                              d * 0.7 + Vector((0, 0, 2.84))], [0.13, 0.17, 0.008],
                 M["verde_osc" if i % 2 else "ocre"], sides=3, squash=(1.0, 0.3), estable=True)
    kit.cylinder("equino", 0.44, 0.62, 0.3, M["verde_osc"], segments=7, loc=(0, 0, 2.73))
    t.sillar((1.2, 1.2, 0.36), (0, 0, 3.04), M["ocre"], tosco=0.02)
    for s in (-1, 1):
        t.carnero(s)


def columna_rota():
    kit.cylinder("plinto", 0.84, 0.8, 0.3, M["verde_osc"], segments=4, loc=(0, 0, 0.15))
    kit.cylinder("basa", 0.8, 0.72, 0.2, M["ocre"], segments=8, loc=(0, 0, 0.38))
    t.fuste(0.45, 1.45, 0.72, 0.68, estrias=12, fondo=0.1, giro=28, aros=6, rotura=0.16)
    kit.cylinder("cincho", 0.76, 0.76, 0.18, M["hierro"], segments=8, loc=(0, 0, 0.75))
    t.pinchos(0.75, 0.73, n=12)
    for x, y, tam, giro in ((0.62, -0.45, (0.36, 0.3, 0.24), (10, 20, 30)), (-0.6, -0.55, (0.28, 0.3, 0.18), (0, -14, 65))):
        t.sillar(tam, (x, y, 0.36), M["verde"], tosco=0.04, rot=giro)


def columna_caida():
    """Los tambores del fuste tumbados a lo largo de X y el capitel volcado al final."""
    for x, y, largo, gira, ladea in ((-1.35, 0.05, 1.15, 0, -4), (-0.1, -0.12, 1.1, 40, 7), (0.95, 0.15, 0.8, 85, -12)):
        o = t.fuste(-largo / 2, largo / 2, 0.47, 0.45, giro=16, aros=4, rotura=0.05)
        o.rotation_euler = (math.radians(gira), math.radians(90), math.radians(ladea))
        o.location = (x, y, 0.44)
    t.sillar((0.34, 1.0, 1.0), (1.72, 0.0, 0.47), M["ocre"], rot=(4, 9, 6), tosco=0.02)
    t.curva([(1.7, -0.45, 0.8), (1.85, -0.82, 0.62), (1.72, -0.9, 0.25), (1.5, -0.72, 0.12)], 0.17, M["claro"],
            anillos=0.16, afilado=0.86)
    for x, y in ((-0.75, -0.65), (0.45, 0.7), (-1.75, 0.6)):
        t.sillar((0.3, 0.26, 0.2), (x, y, 0.08), M["verde"], tosco=0.05, rot=(0, 0, RNG.uniform(0, 90)))


# --- Arco y puerta -----------------------------------------------------------------------------------------------------
LUZ_ARCO, ARRANQUE, RADIO, CANTO = 2.0, 1.6, 3.8, 0.72


def arco():
    """Apuntado: luz de 4 m, arranque a 1,6 m y vértice a unos 5 m; las jambas ocupan de x ±2 a ±3."""
    cx = RADIO - LUZ_ARCO  # centro del lado izquierdo, a la derecha del eje

    def pto(a, r, s):
        return (-s * (cx + r * math.cos(math.radians(a))), ARRANQUE + r * math.sin(math.radians(a)))

    def alto(r):
        return ARRANQUE + math.sqrt(r * r - cx * cx)

    for s in (-1, 1):
        t.sillar((1.0, 1.0, 0.34), (s * 2.5, 0, 0.17), M["verde_osc"], tosco=0.012)
        t.sillar((0.96, 0.94, 0.78), (s * 2.5, 0, 0.73), M["verde"], tosco=0.015)
        t.sillar((0.94, 0.92, 0.4), (s * 2.49, 0, 1.32), M["verde_osc"], tosco=0.015)
        kit.box("cincho", (1.02, 1.0, 0.14), M["hierro"], bevel=0.02, loc=(s * 2.5, 0, 1.1))
        t.sillar((1.08, 1.08, 0.2), (s * 2.52, 0, 1.62), M["ocre"], tosco=0.015)
        for dx, largo in ((2.35, 0.8), (2.78, 0.58)):  # colmillos que salen de la imposta
            t.curva([(s * dx, -0.45, 1.45), (s * (dx + 0.04), -0.5 - 0.3 * largo, 1.4),
                     (s * (dx + 0.09), -0.5 - 0.48 * largo, 1.72), (s * (dx + 0.12), -0.5 - 0.42 * largo, 2.3 * largo + 0.2)],
                    0.18 * largo, M["claro"])
    fin = math.degrees(math.acos(-cx / RADIO))  # ángulo del vértice
    clave = fin + 9
    for s in (1, -1):
        for i in range(4):
            a0, a1 = 180 - (180 - clave) * i / 4, 180 - (180 - clave) * (i + 1) / 4
            am, c = (a0 + a1) / 2, CANTO + RNG.uniform(-0.08, 0.12)
            t.dovela([pto(a0 - 0.35, RADIO, s), pto(am, RADIO, s), pto(a1 + 0.35, RADIO, s), pto(a1 + 0.4, RADIO + c, s),
                      pto(am, RADIO + c + RNG.uniform(-0.05, 0.08), s), pto(a0 - 0.4, RADIO + c - RNG.uniform(0, 0.1), s)],
                     0.92 - RNG.uniform(0, 0.1), M["ocre"] if i % 2 else M["verde"], bisel=0.07)
    am = (clave + fin) / 2
    t.dovela([pto(clave - 0.35, RADIO, 1), pto(am, RADIO, 1), pto(fin, RADIO, 1), pto(am, RADIO, -1),
              pto(clave - 0.35, RADIO, -1), pto(clave - 0.35, RADIO + CANTO + 0.2, -1),
              (0.0, alto(RADIO + CANTO + 0.2) + 0.1), pto(clave - 0.35, RADIO + CANTO + 0.2, 1)],
             1.02, M["verde_osc"], bisel=0.09)
    r = RADIO + CANTO + 0.14
    for s in (1, -1):  # el nervio: fino, se riza en el arranque y sigue el arco por delante
        rizo = [(pto(180, r, s)[0] - s * 0.02, -0.52, ARRANQUE + 0.02), (pto(180, r, s)[0] - s * 0.08, -0.5, ARRANQUE + 0.34),
                (pto(180, r, s)[0] + s * 0.08, -0.47, ARRANQUE + 0.55)]
        pts = rizo + [(p[0], -0.52, p[1]) for p in (pto(180 - (180 - fin) * i / 10, r, s) for i in range(2, 11))]
        kit.tube("nervio", pts, [0.03 + 0.06 * min(1.0, i / 4) for i in range(len(pts))], M["claro"], sides=4,
                 estable=True)
    cima = alto(r)
    t.curva([(0, -0.52, cima - 0.05), (0, -0.52, cima + 0.25), (0, -0.52, cima + 0.55)], 0.11, M["claro"], lados=4,
            afilado=0.96)
    t.emblema(0, -0.56, alto(RADIO) + 0.14, 0.62)


def puerta_marco():
    """Dos jambas y el dintel: paso de 4 m de ancho y 2,6 de alto (la losa va aparte)."""
    for s in (-1, 1):
        t.sillar((0.5, 1.0, 0.34), (s * 2.25, 0, 0.17), M["verde_osc"], tosco=0.012)
        t.sillar((0.46, 0.92, 1.1), (s * 2.25, 0, 0.89), M["verde"], tosco=0.012)
        t.sillar((0.46, 0.92, 1.14), (s * 2.25, 0, 2.03), M["verde_osc"], tosco=0.012)
        kit.box("cincho", (0.5, 0.98, 0.14), M["hierro"], bevel=0.02, loc=(s * 2.25, 0, 1.46))
        t.curva([(s * 2.25, -0.44, 1.7), (s * 2.3, -0.75, 1.68), (s * 2.34, -0.85, 2.0), (s * 2.36, -0.8, 2.45)], 0.15,
                M["claro"])
    for x, ancho in ((-1.7, 1.56), (0.0, 1.8), (1.7, 1.56)):
        t.sillar((ancho, 0.98, 0.46), (x, 0, 2.86), M["ocre" if x else "verde_osc"], tosco=0.015)
    t.emblema(0, -0.52, 2.66, 0.34)
    for s in (-1, 1):
        t.curva([(s * 2.3, -0.1, 3.0), (s * 2.55, -0.1, 3.1), (s * 2.6, -0.1, 3.3)], 0.12, M["claro"])


def puerta_losa():
    """La losa que se hunde: nada sobresale por arriba de sus 2,6 m."""
    for z, alto in ((0.02, 1.28), (1.32, 1.26)):
        for s in (-1, 1):
            t.sillar((1.96, 0.3, alto), (s * 0.99, 0, z + alto / 2), M["verde" if z < 1 else "verde_osc"], tosco=0.012)
    for z in (0.42, 2.22):
        kit.box("banda", (3.94, 0.36, 0.14), M["hierro"], bevel=0.02, loc=(0, 0, z))
        for i in range(8):
            kit.cylinder("pincho", 0.07, 0.0, 0.14, M["hierro"], segments=3, loc=(-1.75 + i * 0.5, -0.24, z), rot=(90, 0, 0))
    t.emblema(0, -0.19, 0.92, 0.86)


# --- Suelo, pretil, relieve y brasero ------------------------------------------------------------------------------------
def peldano(largo):
    """Se posa sobre una rampa (inclinado como ella): una losa fina y el labio del escalón delante."""
    x = -largo / 2
    n = 2 if largo > 3 else 1
    for i in range(n):
        a = largo / n
        t.sillar((a - 0.04, 0.6, 0.06), (x + a / 2, 0.05, -0.018), M["verde" if i % 2 else "verde_osc"], bisel=0.015,
                 tosco=0.004)
        t.sillar((a - 0.04, 0.12, 0.08), (x + a / 2, -0.29, -0.006), M["ocre"], bisel=0.02, tosco=0.004)
        x += a


def losa_a():
    t.losa([(-0.985, -0.985), (0.985, -0.985), (0.985, 0.985), (-0.985, 0.985)], -0.1, 0.018, M["verde"])


def losa_b():
    """Partida en diagonal."""
    t.losa([(-0.985, -0.985), (0.2, -0.985), (-0.15, -0.1), (0.12, 0.985), (-0.985, 0.985)], -0.1, 0.018, M["verde"])
    t.losa([(0.25, -0.985), (0.985, -0.985), (0.985, 0.985), (0.17, 0.985), (-0.1, -0.1)], -0.1, 0.012, M["verde_osc"])


def losa_c():
    """Con una esquina rota en trozos."""
    t.losa([(-0.985, -0.985), (0.45, -0.985), (0.985, -0.35), (0.985, 0.985), (-0.985, 0.985)], -0.1, 0.016,
           M["verde_osc"])
    t.losa([(0.53, -0.985), (0.985, -0.985), (0.985, -0.75)], -0.12, 0.002, M["verde"], bisel=0.02)
    t.losa([(0.53, -0.9), (0.95, -0.68), (0.98, -0.45)], -0.12, 0.008, M["ocre"], bisel=0.02)


def pretil_2():
    nucleo(-1.0, 1.0, 0.45, 0.3)
    hilada(-1.0, 1.0, 0, 0.12, 0.54, M["verde_osc"])
    hilada(-1.0, 1.0, 0.12, 0.32, 0.46)
    hilada(-1.0, 1.0, 0.44, 0.16, 0.54, M["ocre"])


def panel_relieve():
    """Marco drazgo con un campo liso de 4,4 × 1,2 m, rehundido, para el motivo (nodo «Hueco»)."""
    for x in (-2.0, 0.0, 2.0):
        t.sillar((1.97, 0.5, 0.4), (x, 0, 0.2), M["verde_osc"], tosco=0.012)
        t.sillar((1.97, 0.5, 0.4), (x, 0, 1.8), M["ocre"], tosco=0.012)
    for s in (-1, 1):
        t.sillar((0.78, 0.46, 1.18), (s * 2.6, 0, 1.0), M["verde"], tosco=0.012)
        t.emblema(s * 2.6, -0.26, 0.8, 0.44)
    kit.box("campo", (4.42, 0.24, 1.22), M["verde"], loc=(0, 0.1, 1.0))
    t.friso(-2.3, 2.3, -0.27, 1.8)


def brasero():
    kit.cylinder("pie", 0.4, 0.3, 0.18, M["verde_osc"], segments=4, loc=(0, 0, 0.09))
    kit.cylinder("fuste", 0.24, 0.2, 0.5, M["verde"], segments=4, loc=(0, 0, 0.42))
    kit.cylinder("cuello", 0.27, 0.27, 0.1, M["hierro"], segments=8, loc=(0, 0, 0.62))
    kit.cylinder("cuenco", 0.22, 0.46, 0.26, M["ocre"], segments=8, loc=(0, 0, 0.78))
    kit.cylinder("borde", 0.47, 0.47, 0.06, M["hierro"], segments=8, loc=(0, 0, 0.88))
    kit.cylinder("brasas", 0.36, 0.36, 0.04, M["junta"], segments=8, loc=(0, 0, 0.91))
    for i in range(4):
        a = math.tau * (i + 0.5) / 4
        d = Vector((math.cos(a), math.sin(a), 0))
        t.curva([d * 0.34 + Vector((0, 0, 0.84)), d * 0.5 + Vector((0, 0, 0.9)), d * 0.52 + Vector((0, 0, 1.02)),
                 d * 0.44 + Vector((0, 0, 1.12))], 0.08, M["claro"])


# id → (cómo se hace, planta (ancho X, fondo Y), alto máximo, triángulos máximos, nodos vacíos {nombre: sitio})
PIEZAS = {
    "muro_alto_4": (lambda: muro(4, 2.5, True), (4, 1), 2.56, 2500, {}),
    "muro_alto_2": (lambda: muro(2, 2.5), (2, 1), 2.56, 2500, {}),
    "muro_bajo_4": (lambda: muro(4, 1.0), (4, 1), 1.0, 2500, {}),
    "muro_bajo_2": (lambda: muro(2, 1.0), (2, 1), 1.0, 2500, {}),
    "muro_roto": (muro_roto, (4, 1), 2.56, 2500, {}),
    "contrafuerte": (contrafuerte, (1, 1), 3.3, 2500, {}),
    "columna": (columna, (1.35, 1.35), 3.6, 4500, {}),
    "columna_rota": (columna_rota, (1.7, 1.7), 1.7, 2500, {}),
    "columna_caida": (columna_caida, (4, 2), 1.1, 2500, {}),
    "arco": (arco, (6, 1), 6.7, 4500, {}),
    "peldano_4": (lambda: peldano(4), (4, 0.7), 0.04, 300, {}),
    "peldano_2": (lambda: peldano(2), (2, 0.7), 0.04, 300, {}),
    "losa_a": (losa_a, (2, 2), 0.02, 300, {}),
    "losa_b": (losa_b, (2, 2), 0.02, 300, {}),
    "losa_c": (losa_c, (2, 2), 0.02, 300, {}),
    "pretil_2": (pretil_2, (2, 0.55), 0.6, 2500, {}),
    "hornacina": (hornacina, (2, 1), 2.56, 2500, {}),
    "panel_relieve": (panel_relieve, (6, 0.5), 2.05, 2500, {"Hueco": (0, -0.02, 1.0)}),
    "brasero": (brasero, (1, 1), 1.15, 2500, {"Fuego": (0, 0, 0.96)}),
    "puerta_marco": (puerta_marco, (5, 1), 3.35, 2500, {}),
    "puerta_losa": (puerta_losa, (4, 0.4), 2.6, 2500, {}),
}
ROTULOS = {"muro_alto_4": "muro alto 4", "muro_alto_2": "muro alto 2", "muro_bajo_4": "muro bajo 4",
           "muro_bajo_2": "muro bajo 2", "muro_roto": "muro roto", "contrafuerte": "contrafuerte", "columna": "columna",
           "columna_rota": "columna rota", "columna_caida": "columna caída", "arco": "arco", "peldano_4": "peldaño 4",
           "peldano_2": "peldaño 2", "losa_a": "losa a", "losa_b": "losa b", "losa_c": "losa c", "pretil_2": "pretil",
           "hornacina": "hornacina", "panel_relieve": "panel de relieve", "brasero": "brasero",
           "puerta_marco": "puerta: marco", "puerta_losa": "puerta: losa"}


# --- Salida ------------------------------------------------------------------------------------------------------------
def recortar(alto):
    """Nada pasa de la altura de la pieza (los muros bajos, los del lado de la cámara, no pueden tapar)."""
    bpy.context.view_layer.update()
    for o in [o for o in bpy.data.objects if o.type == "MESH"]:
        m, inv = o.matrix_world, o.matrix_world.inverted()
        for v in o.data.vertices:
            p = m @ v.co
            if p.z > alto:
                p.z = alto
                v.co = inv @ p


def aclarar_oclusion(grupo, suelo=0.82):
    """Los sillares tienen vértices solo en las esquinas: sin esto, la oclusión de las juntas ensucia la cara entera."""
    for o in grupo.children:
        for d in o.data.color_attributes["Color"].data:
            c = suelo + (1 - suelo) * d.color[0]
            d.color = (c, c, c, 1)


def construir(nombre):
    hacer, _planta, alto, _tris, vacios = PIEZAS[nombre]
    kit.reset()
    t.preparar(nombre)
    hacer()
    recortar(alto)
    grupo = fundir(nombre)
    aclarar_oclusion(grupo)
    for n, sitio in vacios.items():
        kit.empty(n, loc=sitio, parent=grupo)
    return grupo


def exportar(grupo, nombre):
    EXPORTADOS.mkdir(parents=True, exist_ok=True)
    bpy.context.view_layer.update()
    for o in bpy.context.view_layer.objects:
        o.select_set(o == grupo or o in grupo.children_recursive)
    bpy.ops.export_scene.gltf(filepath=str(EXPORTADOS / f"drazgo_{nombre}_v1.glb"), export_format="GLB",
                              use_selection=True, export_animations=False, export_vertex_color="ACTIVE",
                              export_all_vertex_colors=False)


def medir(grupo, nombre):
    """Devuelve True si la pieza cabe en su planta (los adornos pueden sobresalir), su altura y su presupuesto."""
    _hacer, planta, alto, maximo, _v = PIEZAS[nombre]
    tris = kit.tri_count(grupo)
    pts = [o.matrix_world @ v.co for o in grupo.children_recursive if o.type == "MESH" for v in o.data.vertices]
    mn = [min(p[i] for p in pts) for i in range(3)]
    mx = [max(p[i] for p in pts) for i in range(3)]
    print(f"PIEZA {nombre:14s} {tris:5d} tris (máx {maximo})  x {mn[0]:5.2f}..{mx[0]:5.2f}  y {mn[1]:5.2f}..{mx[1]:5.2f}"
          f"  z {mn[2]:5.2f}..{mx[2]:5.2f}  planta {planta[0]}×{planta[1]}, alto {alto}")
    bien = tris <= maximo and mx[2] <= alto + 0.001
    if not bien:
        print(f"MAL {nombre}")
    return bien


# --- Hoja de vistas ----------------------------------------------------------------------------------------------------
def rotulo(texto, pos, az, el, tam):
    cu = bpy.data.curves.new(texto, "FONT")
    cu.body, cu.size, cu.align_x = texto, tam, "CENTER"
    cu.materials.append(kit.material("rotulo", "#F2E9D0", rough=1.0, emit=1.0))
    ob = bpy.data.objects.new(texto, cu)
    bpy.context.scene.collection.objects.link(ob)
    ob.location = pos
    ob.rotation_euler = (math.radians(90 - el), 0, math.radians(az - 270))


def importar(nombre, x=0.0, y=0.0):
    antes = set(bpy.data.objects)
    ruta = EXPORTADOS / f"drazgo_{nombre}_v1.glb" if nombre else PROYECTO / "arte/exportados/caballero/caballero_v3.glb"
    bpy.ops.import_scene.gltf(filepath=str(ruta))
    for o in set(bpy.data.objects) - antes:
        if o.parent is None:
            o.location = (x, y, 0)


def foto(ruta, az, el, centro, orto, ancho, alto):
    bpy.context.scene.render.resolution_x, bpy.context.scene.render.resolution_y = ancho, alto
    kit.render(kit.camera("cam", az, el, centro, dist=60, ortho=orto), str(ruta))
    return ruta


def ficha(nombres, ruta, orto, ancho_px, alto_px, az=315.0, el=35.264):
    """Una toma con varias piezas en fila (según se ven en pantalla), cada una con su rótulo, y el caballero."""
    kit.reset()
    kit.setup_preview(res=800, samples=16, sun=4.2, ambient=1.1)
    derecha = Vector((-math.sin(math.radians(az)), math.cos(math.radians(az)), 0))  # la derecha de la cámara
    anchos = [max(PIEZAS[n][1][0] * 0.82 + PIEZAS[n][1][1] * 0.3, 1.9) if n else 1.4 for n in nombres]
    total = sum(anchos) + 0.5 * (len(nombres) - 1)
    u = -total / 2
    for n, a in zip(nombres, anchos):
        p = derecha * (u + a / 2)
        importar(n, p.x, p.y)
        abajo = Vector((math.cos(math.radians(az)), math.sin(math.radians(az)), 0))  # hacia la cámara
        rotulo(ROTULOS.get(n, "caballero"), p + abajo * 2.3, az, el, orto * 0.017)
        u += a + 0.5
    alto_centro = max(PIEZAS[n][2] for n in nombres if n) * 0.33
    return foto(ruta, az, el, (0, 0, alto_centro), orto, ancho_px, alto_px)


def hoja():
    PREVIEWS.mkdir(parents=True, exist_ok=True)
    filas = [
        ficha([None, "muro_alto_4", "muro_alto_2", "contrafuerte", "muro_roto"], PREVIEWS / "f1.png", 19, 2400, 900),
        ficha([None, "muro_bajo_4", "muro_bajo_2", "pretil_2", "hornacina", "brasero"], PREVIEWS / "f2.png", 19, 2400, 760),
        ficha([None, "columna", "columna_rota", "columna_caida", "arco"], PREVIEWS / "f3.png", 19, 2400, 1150),
        ficha([None, "puerta_marco", "puerta_losa", "panel_relieve"], PREVIEWS / "f4.png", 19, 2400, 800),
        ficha([None, "peldano_4", "peldano_2", "losa_a", "losa_b", "losa_c"], PREVIEWS / "f5.png", 17, 2400, 560),
    ]
    # Detalles de cerca: capitel, emblema de la clave y puerta.
    detalles = []
    for nombre, centro, orto, az, el in (("columna", (0, 0, 2.7), 2.9, 315, 25), ("arco", (0, 0, 5.0), 3.2, 270, 8),
                                         ("puerta_losa", (0, 0, 1.3), 4.3, 270, 8)):
        kit.reset()
        kit.setup_preview(res=800, samples=16, sun=4.2, ambient=1.1)
        importar(nombre)
        detalles.append(foto(PREVIEWS / f"d_{nombre}.png", az, el, centro, orto, 800, 800))
    componer([[f] for f in filas] + [detalles], PREVIEWS / "hoja_kit.png", 2400)
    for f in filas + detalles:
        f.unlink()


def componer(filas, salida, ancho):
    fondo = np.array([0.085, 0.09, 0.105, 1], dtype=np.float32)
    bandas = []
    for fila in filas:
        arrs = []
        for ruta in fila:
            img = bpy.data.images.load(str(ruta), check_existing=False)
            w, h = img.size
            a = np.array(img.pixels[:], dtype=np.float32).reshape(h, w, 4)
            a[..., :3] = a[..., :3] * a[..., 3:] + fondo[:3] * (1 - a[..., 3:])
            a[..., 3] = 1
            arrs.append(a)
            bpy.data.images.remove(img)
        banda = np.concatenate(arrs, axis=1)
        if banda.shape[1] < ancho:
            banda = np.concatenate([banda, np.tile(fondo, (banda.shape[0], ancho - banda.shape[1], 1))], axis=1)
        bandas.append(banda)
    todo = np.concatenate(list(reversed(bandas)), axis=0)  # las imágenes de Blender empiezan por abajo
    out = bpy.data.images.new("hoja", todo.shape[1], todo.shape[0], alpha=True)
    out.pixels.foreach_set(todo.ravel())
    out.filepath_raw, out.file_format = str(salida), "PNG"
    out.save()


def main(args):
    pedidas = [a for a in args if a != "hoja"] or ([] if "hoja" in args else list(PIEZAS))
    mal = []
    for nombre in pedidas:
        grupo = construir(nombre)
        if not medir(grupo, nombre):
            mal.append(nombre)
        exportar(grupo, nombre)
    if "hoja" in args or not args:
        hoja()
    print("MAL:", mal if mal else "ninguna")


if __name__ == "__main__":
    main(sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else [])
