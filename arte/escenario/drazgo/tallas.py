"""Tallas drazgas: las formas que comparten las piezas del kit (sillar tosco, prismas biselados, curvas, emblema de
luna y llama, friso de hojas, fuste en espiral y capitel de carnero). Lenguaje visual: docs/drazgos.md.

Todo en el marco de Blender: el frente de una pieza es -Y; arriba, +Z.
"""
import json
import math
import random
import sys
from pathlib import Path

PROYECTO = Path(__file__).resolve().parents[3]
sys.path[:0] = [str(PROYECTO / "arte" / "kit"), str(PROYECTO / "arte" / "escenario" / "estatua_diosa")]

import bmesh  # noqa: E402
from mathutils.geometry import tessellate_polygon  # noqa: E402
from mathutils import Vector  # noqa: E402

import kit  # noqa: E402
from estatua_diosa_v1 import llama_relieve  # noqa: E402  (la llama de Elanda es la de la estatua)

# nombre → (color sRGB, rugosidad, metal). El acabado del juego lo pone KitDrazgo por el nombre del material.
PALETA = {
    "verde": ("#68715A", 0.95, 0.0),
    "verde_osc": ("#555E4B", 0.95, 0.0),
    "ocre": ("#9C8552", 0.95, 0.0),
    "claro": ("#CDB57C", 0.85, 0.0),
    "hueso": ("#E4D4A4", 0.85, 0.0),
    "junta": ("#2B2F25", 1.0, 0.0),
    "hierro": ("#3E2C24", 0.6, 0.6),
}
M = {}
RNG = random.Random(0)


def preparar(semilla):
    """Tras kit.reset(): materiales y azar propio de cada pieza (así una pieza no cambia al tocar otra)."""
    RNG.seed(semilla)
    M.clear()
    for n, (color, rugosidad, metal) in PALETA.items():
        M[n] = kit.material("drazgo_" + n, color, rough=rugosidad, metal=metal)


def piedra():
    """Tono de un sillar: casi todos verdosos, alguno ocre."""
    return M[RNG.choice(("verde", "verde", "verde_osc", "ocre"))]


def plano(ob):
    """Sombreado plano: con los vértices movidos, el suave manchaba la cara entera."""
    for p in ob.data.polygons:
        p.use_smooth = False
    return ob


def sillar(tam, centro, mat=None, bisel=0.07, tosco=0.03, **kw):
    """Bloque con bisel de una sola cara (arista viva), vértices movidos y, a veces, una o dos esquinas rotas."""
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.scale(bm, vec=Vector(tam), verts=bm.verts)
    bm.verts.ensure_lookup_table()
    for v in bm.verts:
        v.co += Vector([RNG.uniform(-tosco, tosco) for _ in range(3)])
    if tosco > 0.02 and min(tam) > 0.15:
        for v in RNG.sample(list(bm.verts), RNG.choice((0, 1, 1, 2))):
            v.co -= Vector([math.copysign(RNG.uniform(0.03, min(0.13, t * 0.2)), c) for c, t in zip(v.co, tam)])
    bmesh.ops.bevel(bm, geom=list(bm.edges), offset=min(bisel, min(tam) * 0.3), segments=1, affect="EDGES",
                    clamp_overlap=True)
    return plano(kit._obj("sillar", bm, mat or piedra(), loc=centro, **kw))


def _prisma(nombre, delante, detras, mat, bisel, loc):
    bm = bmesh.new()
    a = [bm.verts.new(p) for p in delante]
    b = [bm.verts.new(p) for p in detras]
    bm.faces.new(a)
    bm.faces.new(list(reversed(b)))
    n = len(a)
    for i in range(n):
        bm.faces.new([a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bmesh.ops.bevel(bm, geom=list(bm.edges), offset=bisel, segments=1, affect="EDGES", clamp_overlap=True)
    return plano(kit._obj(nombre, bm, mat, loc=loc))


def dovela(contorno, fondo, mat, bisel=0.06, y=0.0):
    """Prisma de un contorno (x, z), con su fondo en Y."""
    return _prisma("dovela", [(x, -fondo / 2, z) for x, z in contorno], [(x, fondo / 2, z) for x, z in contorno],
                   mat, bisel, (0, y, 0))


def losa(contorno, z0, z1, mat, bisel=0.03):
    """Prisma de un contorno (x, y) visto desde arriba."""
    return _prisma("losa", [(x, y, z1) for x, y in contorno], [(x, y, z0) for x, y in contorno], mat, bisel, (0, 0, 0))


def curva(pts, r0, mat, lados=6, anillos=0.0, afilado=0.93):
    """Cuerno o colmillo: tubo por una curva, que se afila. anillos > 0 marca las estrías del carnero."""
    pts = kit.suavizar(pts, 3)
    n = len(pts)
    radios = [r0 * (1 - afilado * (i / (n - 1)) ** 1.4) * (1 + anillos * (i % 2)) for i in range(n)]
    return kit.tube("curva", pts, radios, mat, sides=lados, estable=True)


def emblema(x, y, z, alto):
    """Media luna abierta hacia arriba que abraza la llama de Elanda: el símbolo drazgo de la diosa."""
    radio, cz = alto * 0.72, z + alto * 0.45
    angulos = [math.radians(150 + 240 * i / 12) for i in range(13)]
    pts = [(x + radio * math.cos(a), y, cz + radio * math.sin(a)) for a in angulos]
    radios = [alto * 0.14 * max(0.08, math.sin(math.pi * i / 12)) for i in range(13)]
    kit.tube("luna", pts, radios, M["claro"], sides=4, estable=True)
    llama_relieve(M["claro"], Vector((x, y, z)), alto * 0.8, 0.09)


def friso(x0, x1, y, z):
    """Banda élfica: un tallo grueso que ondula, con hojas apuntadas a los dos lados."""
    onda = lambda x: z + 0.09 * math.sin(math.tau * (x - x0) / 1.3)
    n = max(8, int((x1 - x0) * 7))
    pts = [(x0 + (x1 - x0) * i / n, y, onda(x0 + (x1 - x0) * i / n)) for i in range(n + 1)]
    kit.tube("tallo", pts, [0.06] * len(pts), M["claro"], sides=3, estable=True)
    largo = 0.45
    x, s = x0 + 0.15, 1
    while x + largo * 0.8 < x1:
        kit.prism("hoja", [(0, 0), (largo * 0.3, largo * 0.24), (largo, 0), (largo * 0.3, -largo * 0.18)], 0.07,
                  M["claro"], loc=(x, y, onda(x)), rot=(0, -36 * s, 0))
        x, s = x + 0.5, -s


def fuste(z0, z1, r0, r1, estrias=10, fondo=0.09, giro=55.0, aros=11, rotura=0.0, mat=None):
    """Fuste estriado en espiral, con éntasis, centrado en el eje Z. «rotura» desgarra el borde de arriba."""
    perfil = ((0.0, 0.0), (0.08, 0.0), (0.26, 0.65), (0.5, 1.0), (0.74, 0.65), (0.92, 0.0))  # (fracción, hondo)
    bm = bmesh.new()
    anillos = []
    for k in range(aros):
        t = k / (aros - 1)
        r = r0 + (r1 - r0) * t + 0.035 * math.sin(math.pi * t)
        aro = []
        for e in range(estrias):
            for f, d in perfil:
                a = math.tau * (e + f) / estrias + math.radians(giro) * t
                z = z0 + (z1 - z0) * t
                if rotura and k == aros - 1:
                    z += rotura * (1.2 * math.sin(e * math.tau / estrias + 1.3) + 0.15 * RNG.uniform(-1, 1))
                aro.append(bm.verts.new(((r - fondo * d) * math.cos(a), (r - fondo * d) * math.sin(a), z)))
        anillos.append(aro)
    n = len(anillos[0])
    for i in range(len(anillos) - 1):
        for s in range(n):
            bm.faces.new([anillos[i][s], anillos[i][(s + 1) % n], anillos[i + 1][(s + 1) % n], anillos[i + 1][s]])
    bm.faces.new(list(reversed(anillos[0])))
    bm.faces.new(anillos[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return kit._obj("fuste", bm, mat or M["verde"])


def pinchos(z, r, n=10):
    """Corona de pinchos de hierro alrededor del eje Z."""
    for i in range(n):
        a = math.tau * i / n
        d = Vector((math.cos(a), math.sin(a), 0))
        kit.cylinder("pincho", 0.065, 0.0, 0.18, M["hierro"], segments=3, loc=Vector((0, 0, z)) + d * (r + 0.05),
                     rot=(0, 90, math.degrees(a)))


def carnero(s, z=3.15):
    """Un cuerno de carnero a un lado (s = ±1) del capitel: nace arriba, cae por el costado y se enrosca hacia delante."""
    def p(dx, dy, dz):
        return (s * (0.3 + (dx - 0.3) * 0.82), dy, z + (dz - 3.15) * 0.85)
    curva([p(0.3, 0.05, 3.2), p(0.8, 0.08, 3.42), p(1.14, 0.02, 3.14), p(1.12, -0.1, 2.68), p(0.82, -0.26, 2.48),
           p(0.64, -0.4, 2.7), p(0.8, -0.5, 2.92), p(0.98, -0.55, 2.82)], 0.19, M["claro"], lados=6,
          anillos=0.16, afilado=0.88)


# --- Grabados y suelo (tarea kit-drazgo-camara) ----------------------------------------------------------------------
GRABADOS_JSON = PROYECTO / "docs" / "niveles" / "tutorial_03_grabados.json"


def leer_motivo(id_json, fichero=GRABADOS_JSON):
    """Un motivo de un JSON de docs/niveles (por defecto tutorial_03_grabados.json): la fuente de los grabados y del
    relieve del bastón (no se redibujan aquí)."""
    for m in json.loads(fichero.read_text(encoding="utf-8"))["motivos"]:
        if m["id"] == id_json:
            return m
    raise ValueError(f"no hay motivo «{id_json}» en {fichero.name}")


def _area(lazo):
    """Área con signo de un contorno (x, y): positiva si va a izquierdas."""
    return 0.5 * sum(a[0] * b[1] - b[0] * a[1] for a, b in zip(lazo, lazo[1:] + lazo[:1]))


def relieve(borde, huecos, saliente, mat, ancho, bisel=0.005):
    """Una forma del JSON extruida «saliente» metros hacia el frente (-Y) desde el fondo del campo (Y = 0).
    Los vértices (x, y) del JSON van tal cual: x desde la izquierda del campo (aquí, centrado en X) e y hacia arriba (Z).
    Sin cara trasera (queda pegada al campo) y con un bisel pequeño solo en el contorno de la cara delantera."""
    lazos = [borde] + list(huecos)
    for lazo in lazos:
        if len(lazo) < 3:
            raise ValueError("un contorno de un grabado necesita al menos 3 vértices")
        if abs(_area(lazo)) < 1e-6:
            raise ValueError("un contorno de un grabado no puede ser plano")
    bm = bmesh.new()
    delante, detras = [], []
    for lazo in lazos:
        delante.append([bm.verts.new((x - ancho / 2, -saliente, y)) for x, y in lazo])
        detras.append([bm.verts.new((x - ancho / 2, 0.0, y)) for x, y in lazo])
    todos = [v for f in delante for v in f]
    for a, b, c in tessellate_polygon([[Vector(v.co) for v in f] for f in delante]):
        p, q, r = todos[a], todos[b], todos[c]
        if (q.co - p.co).cross(r.co - p.co).y > 0:  # la tapa mira al frente (-Y)
            q, r = r, q
        try:
            bm.faces.new((p, q, r))
        except ValueError:
            pass  # triángulo repetido o sin área
    for lazo, f, b in zip(lazos, delante, detras):
        n = len(f)
        for i in range(n):
            j = (i + 1) % n
            quad = [f[i], b[i], b[j], f[j]] if _area(lazo) > 0 else [f[i], f[j], b[j], b[i]]
            try:
                bm.faces.new(quad)
            except ValueError:
                pass
    cantos = [e for e in bm.edges if len(e.link_faces) == 2 and {len(f.verts) for f in e.link_faces} == {3, 4}
              and all(abs(v.co.y + saliente) < 1e-9 for v in e.verts)]
    if cantos and bisel > 0:
        bmesh.ops.bevel(bm, geom=cantos, offset=min(bisel, saliente * 0.4), segments=1, affect="EDGES",
                        clamp_overlap=True)
    return plano(kit._obj("relieve", bm, mat))


def prisma_plano(contorno, z0, z1, mat, nombre="losa", loc=(0, 0, 0)):
    """Prisma recto sin bisel de un contorno (x, y) visto desde arriba, de la altura z0 a la z1. Lo que se pisa:
    pocos triángulos, nada que se enganche."""
    bm = bmesh.new()
    abajo = [bm.verts.new((x, y, z0)) for x, y in contorno]
    arriba = [bm.verts.new((x, y, z1)) for x, y in contorno]
    bm.faces.new(arriba if _area(contorno) > 0 else list(reversed(arriba)))
    bm.faces.new(list(reversed(abajo)) if _area(contorno) > 0 else abajo)
    n = len(contorno)
    for i in range(n):
        j = (i + 1) % n
        q = [abajo[i], abajo[j], arriba[j], arriba[i]]
        bm.faces.new(q if _area(contorno) > 0 else list(reversed(q)))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return plano(kit._obj(nombre, bm, mat, loc=loc))


def anillo_plano(r0, r1, z0, z1, mat, lados=40, nombre="anillo"):
    """Corona circular de radio interior r0 y exterior r1, cerrada, de la altura z0 a la z1."""
    bm = bmesh.new()
    cs = [(math.cos(math.tau * i / lados), math.sin(math.tau * i / lados)) for i in range(lados)]
    v = {(r, z): [bm.verts.new((r * c, r * s, z)) for c, s in cs] for r in (r0, r1) for z in (z0, z1)}
    for i in range(lados):
        j = (i + 1) % lados
        bm.faces.new([v[(r0, z1)][i], v[(r1, z1)][i], v[(r1, z1)][j], v[(r0, z1)][j]])
        bm.faces.new([v[(r0, z0)][j], v[(r1, z0)][j], v[(r1, z0)][i], v[(r0, z0)][i]])
        bm.faces.new([v[(r1, z0)][i], v[(r1, z0)][j], v[(r1, z1)][j], v[(r1, z1)][i]])
        bm.faces.new([v[(r0, z0)][j], v[(r0, z0)][i], v[(r0, z1)][i], v[(r0, z1)][j]])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return plano(kit._obj(nombre, bm, mat))


def contorno_luna(radio, hueco=0.8, desplazo=0.38, puntos=8):
    """Contorno (x, y) de una media luna creciente que se abre hacia +X: el círculo de «radio» menos otro, más pequeño
    («hueco» × radio) y desplazado «desplazo» × radio. Los cuernos son los dos cruces de los círculos."""
    d, r2 = radio * desplazo, radio * hueco
    x = (radio ** 2 - r2 ** 2 + d ** 2) / (2 * d)
    y = math.sqrt(max(radio ** 2 - x ** 2, 1e-9))
    fuera0 = math.atan2(y, x)
    fuera = [fuera0 + (math.tau - 2 * fuera0) * i / puntos for i in range(puntos + 1)]
    dentro0 = math.atan2(y, x - d)
    dentro = [dentro0 + (math.tau - 2 * dentro0) * i / puntos for i in range(puntos + 1)]
    exterior = [(radio * math.cos(a), radio * math.sin(a)) for a in fuera]
    interior = [(d + r2 * math.cos(a), r2 * math.sin(a)) for a in reversed(dentro)]
    return exterior + interior[1:-1]
