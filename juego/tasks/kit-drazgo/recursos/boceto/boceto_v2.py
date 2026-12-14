"""Segunda vuelta del boceto drazgo: «orcos de Warcraft + elfos nocturnos» (solo como referencia de estilo; los motivos
son propios). Más tosco (sillares desportillados, hierro, colmillos) y más élfico (arco esbelto con moldura, media luna,
friso de hojas, fuste en espiral). Capitel de carnero y remates claros.

    blender --background --python juego/tasks/kit-drazgo/recursos/boceto/boceto_v2.py
"""
import math
import sys
from pathlib import Path

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parent))

import bmesh  # noqa: E402
import bpy  # noqa: E402
from mathutils import Vector  # noqa: E402

import boceto_v1 as v1  # noqa: E402
from boceto_v1 import M, RNG, kit  # noqa: E402

LUZ_ARCO, ARRANQUE, RADIO, CANTO, FONDO = 2.0, 1.6, 3.8, 0.75, 1.3


def materiales():
    v1.materiales()
    for n, c, r, m in (("ocre", "#9C8552", 0.95, 0.0), ("ocre_claro", "#CDB57C", 0.85, 0.0),
                       ("hierro", "#3E2C24", 0.6, 0.6)):
        M[n] = kit.material("drazgo2_" + n, c, rough=r, metal=m)


def sillar(tam, centro, mat=None, bisel=0.07, tosco=0.035, **kw):
    """Sillar tosco: vértices movidos y, a veces, una o dos esquinas rotas."""
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.scale(bm, vec=Vector(tam), verts=bm.verts)
    bm.verts.ensure_lookup_table()
    for v in bm.verts:
        v.co += Vector([RNG.uniform(-tosco, tosco) for _ in range(3)])
    if tosco > 0.02 and min(tam) > 0.15:
        for v in RNG.sample(list(bm.verts), RNG.choice((0, 1, 1, 2))):
            v.co -= Vector([math.copysign(RNG.uniform(0.04, min(0.22, t * 0.3)), c) for c, t in zip(v.co, tam)])
    bmesh.ops.bevel(bm, geom=list(bm.edges), offset=min(bisel, min(tam) * 0.3), segments=1, affect="EDGES",
                    clamp_overlap=True)
    return kit._obj("sillar", bm, mat or v1.piedra(), loc=centro, **kw)


def curva(pts, r0, mat, lados=6, anillos=0.0, afilado=0.93):
    """Cuerno, colmillo o moldura: tubo por una curva, que se afila. anillos > 0 marca las estrías del carnero."""
    pts = kit.suavizar(pts, 3)
    n = len(pts)
    radios = [r0 * (1 - afilado * (i / (n - 1)) ** 1.4) * (1 + anillos * (i % 2)) for i in range(n)]
    return kit.tube("curva", pts, radios, mat, sides=lados, estable=True)


def media_luna(centro, radio, grosor=0.1):
    """Media luna abierta hacia arriba, que acoge la llama."""
    cx, cy, cz = centro
    pts = [(cx + radio * math.cos(a), cy, cz + radio * math.sin(a))
           for a in [math.radians(150 + 240 * i / 12) for i in range(13)]]
    radios = [grosor * max(0.08, math.sin(math.pi * i / 12)) for i in range(13)]
    kit.tube("luna", pts, radios, M["ocre_claro"], sides=4, estable=True)


def emblema(centro, alto):
    x, y, z = centro
    media_luna((x, y, z + alto * 0.45), alto * 0.72, alto * 0.14)
    v1.llama((x, y, z), alto * 0.8, 0.09)


def hoja(x, y, z, largo, giro):
    kit.prism("hoja", [(0, 0), (largo * 0.3, largo * 0.22), (largo, 0), (largo * 0.3, -largo * 0.16)], 0.05,
              M["ocre_claro"], loc=(x, y, z), rot=(0, giro, 0))


def friso(x0, x1, y, z):
    """Banda élfica: un tallo que ondula, con hojas apuntadas."""
    n = int((x1 - x0) * 10)
    pts = [(x0 + (x1 - x0) * i / n, y, z + 0.11 * math.sin(math.tau * (x1 - x0) * i / n / 1.3)) for i in range(n + 1)]
    kit.tube("tallo", pts, [0.035] * len(pts), M["ocre_claro"], sides=4, estable=True)
    x, s = x0 + 0.3, 1
    while x < x1 - 0.3:
        hz = z + 0.11 * math.sin(math.tau * (x - x0) / 1.3)
        hoja(x, y, hz, 0.34, -38 * s)
        x, s = x + 0.45, -s


def muro(x0, largo, alto, y=0.0, fondo=1.0, con_emblema=None):
    v1.muro(x0, largo, alto, y, fondo)
    frente = y - fondo / 2 - 0.05
    if alto > 1.5:
        hasta = x0 + (con_emblema - 0.75 if con_emblema else largo)
        friso(x0 + 0.15, hasta, frente, 1.32)
        if con_emblema:
            emblema((x0 + con_emblema, frente - 0.02, 1.35), 0.75)
        # Contrafuerte en talud, rematado en colmillo (orco).
        cx = x0 + 0.35
        for i, (a, f) in enumerate(((0.95, 0.75), (0.8, 0.55), (0.65, 0.4))):
            sillar((a, f, 0.62), (cx, y - fondo / 2 - f / 2 + 0.12, 0.31 + i * 0.62), M["verde_osc"])
        curva([(cx, frente - 0.2, 1.85), (cx, frente - 0.55, 2.15), (cx, frente - 0.55, 2.65),
               (cx, frente - 0.35, 3.0)], 0.17, M["ocre_claro"])


def remaches(x, y, z, r, n=10):
    for i in range(n):
        a = math.tau * i / n
        d = Vector((math.cos(a), math.sin(a), 0))
        kit.cylinder("pincho", 0.07, 0.0, 0.2, M["hierro"], segments=4, loc=Vector((x, y, z)) + d * (r + 0.06),
                     rot=(0, 90, math.degrees(a)))


def fuste(x, y, z0, z1, r0, r1, estrias=10, fondo=0.09, giro=55.0):
    """Fuste estriado en espiral (élfico)."""
    perfil = ((0.0, 0.0), (0.08, 0.0), (0.26, 0.65), (0.5, 1.0), (0.74, 0.65), (0.92, 0.0))
    bm = bmesh.new()
    aros = []
    for k in range(17):
        t = k / 16
        r = r0 + (r1 - r0) * t + 0.035 * math.sin(math.pi * t)
        aro = []
        for e in range(estrias):
            for f, d in perfil:
                a = math.tau * (e + f) / estrias + math.radians(giro) * t
                aro.append(bm.verts.new(((r - fondo * d) * math.cos(a), (r - fondo * d) * math.sin(a), z0 + (z1 - z0) * t)))
        aros.append(aro)
    n = len(aros[0])
    for i in range(len(aros) - 1):
        for s in range(n):
            bm.faces.new([aros[i][s], aros[i][(s + 1) % n], aros[i + 1][(s + 1) % n], aros[i + 1][s]])
    bm.faces.new(list(reversed(aros[0])))
    bm.faces.new(aros[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return kit._obj("fuste", bm, M["verde"], loc=(x, y, 0))


def columna(x, y):
    sillar((1.35, 1.35, 0.34), (x, y, 0.17), M["verde_osc"])
    kit.cylinder("basa", 0.66, 0.54, 0.24, M["ocre"], segments=8, loc=(x, y, 0.45))
    fuste(x, y, 0.55, 2.5, 0.52, 0.4)
    kit.cylinder("cincho", 0.56, 0.56, 0.2, M["hierro"], segments=10, loc=(x, y, 0.9))
    remaches(x, y, 0.9, 0.54)
    for i in range(10):  # corona de hojas apuntadas bajo el capitel
        a = math.tau * i / 10
        d = Vector((math.cos(a), math.sin(a), 0))
        p = Vector((x, y, 0))
        kit.tube("hoja_cap", [p + d * 0.42 + Vector((0, 0, 2.3)), p + d * 0.54 + Vector((0, 0, 2.6)),
                              p + d * 0.7 + Vector((0, 0, 2.84))], [0.13, 0.17, 0.008], M["verde_osc" if i % 2 else "ocre"], sides=4,
                 squash=(1.0, 0.3), estable=True)
    kit.cylinder("equino", 0.44, 0.62, 0.3, M["verde_osc"], segments=10, loc=(x, y, 2.73))
    sillar((1.25, 1.25, 0.36), (x, y, 3.04), M["ocre"])
    for s in (-1, 1):  # carnero: la rosca se abre hacia delante para que se vea desde la cámara de juego
        P = lambda dx, dy, z: (x + s * (0.3 + (dx - 0.3) * 0.82), y + dy, 3.15 + (z - 3.15) * 0.85)
        curva([P(0.3, 0.05, 3.2), P(0.8, 0.08, 3.42), P(1.14, 0.02, 3.14), P(1.12, -0.1, 2.68), P(0.82, -0.26, 2.48),
               P(0.64, -0.4, 2.7), P(0.8, -0.5, 2.92), P(0.98, -0.55, 2.82)], 0.19, M["ocre_claro"], lados=8,
              anillos=0.16, afilado=0.88)


def arco(x0, y=0.0):
    cx = RADIO - LUZ_ARCO

    def pto(a, r, s):
        return (-s * (cx + r * math.cos(math.radians(a))), ARRANQUE + r * math.sin(math.radians(a)))

    def alto(r):
        return ARRANQUE + math.sqrt(r * r - cx * cx)

    for s in (-1, 1):
        sillar((1.3, FONDO + 0.35, 0.34), (x0 + s * (LUZ_ARCO + 0.55), y, 0.17), M["verde_osc"])
        sillar((1.05, FONDO, 0.78), (x0 + s * (LUZ_ARCO + 0.52), y, 0.73), M["verde"])
        sillar((0.98, FONDO, 0.4), (x0 + s * (LUZ_ARCO + 0.49), y, 1.32), M["verde_osc"])
        kit.box("cincho", (1.1, FONDO + 0.08, 0.14), M["hierro"], bevel=0.02, loc=(x0 + s * (LUZ_ARCO + 0.51), y, 1.1))
        sillar((1.25, FONDO + 0.24, 0.2), (x0 + s * (LUZ_ARCO + 0.52), y, 1.62), M["ocre"])
        for dx, largo in ((0.45, 1.0), (0.95, 0.72)):  # colmillos que salen de la imposta
            bx, by = x0 + s * (LUZ_ARCO + dx), y - FONDO / 2
            curva([(bx, by, 1.45), (bx + s * 0.05, by - 0.45 * largo, 1.4), (bx + s * 0.12, by - 0.72 * largo, 1.75),
                   (bx + s * 0.16, by - 0.68 * largo, 2.35 * largo + 0.15)], 0.17 * largo, M["ocre_claro"])
    fin = math.degrees(math.acos(-cx / RADIO))
    clave = fin + 9
    for s in (1, -1):
        for i in range(4):
            a0, a1 = 180 - (180 - clave) * i / 4, 180 - (180 - clave) * (i + 1) / 4
            am, c = (a0 + a1) / 2, CANTO + RNG.uniform(-0.08, 0.16)
            cont = [pto(a0 - 0.35, RADIO, s), pto(am, RADIO, s), pto(a1 + 0.35, RADIO, s),
                    pto(a1 + 0.4, RADIO + c, s), pto(am, RADIO + c + RNG.uniform(-0.05, 0.08), s),
                    pto(a0 - 0.4, RADIO + c - RNG.uniform(0, 0.1), s)]
            v1.dovela(cont, FONDO - RNG.uniform(0, 0.14), x0, y, M["ocre"] if i % 2 else M["verde"], bisel=0.07)
    am = (clave + fin) / 2
    cont = [pto(clave - 0.35, RADIO, 1), pto(am, RADIO, 1), pto(fin, RADIO, 1), pto(am, RADIO, -1),
            pto(clave - 0.35, RADIO, -1), pto(clave - 0.35, RADIO + CANTO + 0.2, -1),
            (0.0, alto(RADIO + CANTO + 0.2) + 0.1), pto(clave - 0.35, RADIO + CANTO + 0.2, 1)]
    v1.dovela(cont, FONDO + 0.18, x0, y, M["verde_osc"], bisel=0.09)
    # Moldura élfica: un nervio fino que sigue el arco por delante, se riza en los arranques y acaba en aguja.
    r = RADIO + CANTO + 0.17
    for s in (1, -1):
        pts = [(x0 + pto(180, r, s)[0] - s * 0.12, y - 0.45, ARRANQUE + 0.55),
               (x0 + pto(180, r, s)[0] - s * 0.34, y - 0.55, ARRANQUE + 0.3),
               (x0 + pto(180, r, s)[0] - s * 0.3, y - 0.62, ARRANQUE + 0.02)]
        pts.reverse()
        pts += [(x0 + p[0], y - 0.62, p[1]) for p in (pto(180 - (180 - fin) * i / 10, r, s) for i in range(2, 11))]
        kit.tube("nervio", pts, [0.03 + 0.07 * min(1.0, i / 4) for i in range(len(pts))], M["ocre_claro"], sides=4,
                 estable=True)
    cima = alto(r)
    curva([(x0, y - 0.62, cima - 0.05), (x0, y - 0.62, cima + 0.25), (x0, y - 0.62, cima + 0.55)], 0.11,
          M["ocre_claro"], lados=4, afilado=0.96)
    emblema((x0, y - FONDO / 2 - 0.14, alto(RADIO) + 0.14), 0.66)


def montar():
    v1.suelo(-10, 10, -7, 1)
    arco(0.0)
    muro(-8.55, 5.45, 2.5, con_emblema=3.7)
    muro(3.1, 5.5, 1.0)
    columna(-6.2, -3.8)
    columna(6.0, -3.4)
    v1.muro_humano(-1.0, -6.2)
    v1.caballero(0.4, -1.4, 25)
    v1.caballero(-3.9, -3.6, 0)


def escena():
    kit.reset()
    materiales()
    kit.setup_preview(res=800, samples=24, sun=4.2, ambient=1.0)


def main():
    v1.sillar = sillar  # v1.muro y v1.muro_humano pasan a usar el sillar tosco
    escena()
    montar()
    juego = [v1.foto("v2_juego", 315, 35.264, (0, -2.2, 2.0), 18.5, 2000, 1240)]
    v1.luz(True)
    noche = [v1.foto("v2_noche", 315, 35.264, (0, -2.2, 2.0), 18.5, 2000, 1240)]

    escena()
    arco(0.0)
    muro(-8.55, 5.45, 2.5, con_emblema=3.7)
    frente = [v1.foto("v2_frente", 270, 4, (-2.4, 0, 3.25), 14.5, 2000, 1040)]

    escena()
    columna(0, 0)
    a = v1.foto("v2_cap_frente", 270, 14, (0, 0, 1.85), 4.2, 1000, 1080)
    b = v1.foto("v2_cap_juego", 315, 35.264, (0, 0, 1.75), 4.6, 1000, 1080)

    hoja_png = v1.AQUI.parent / "boceto_v2_hoja.png"
    v1.componer([juego, noche, frente, [a, b]], hoja_png)
    for p in v1.AQUI.glob("*.png"):  # las tomas sueltas no se guardan
        p.unlink()
    print("RENDER OK")


main()
