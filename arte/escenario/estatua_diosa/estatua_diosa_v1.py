"""Estatua de la diosa v1 (tarea estatua-diosa): la esperanza. Pieza recurrente del escenario.

Mujer joven de piedra gris oscura que mira al cielo, con un ala única en el lado derecho de la espalda, una antorcha
en alto (izquierda) y otra adelantada (derecha), y armadura a lo Atenea. Esbelta a propósito (cabeza 1/5), no cabezona:
es una escultura, no un personaje. Las llamas las pone el juego en los vacíos «llama_alta» y «llama_baja».

Frente = -Y, su derecha = -X, arriba = +Z; origen en el suelo, centro del pedestal.
Uso:  blender --background --python arte/escenario/estatua_diosa/estatua_diosa_v1.py      # medidas, cruces, .glb y vistas
      ...estatua_diosa_v1.py -- variante musgo|rota [vistas]       # las Elandas del santuario (variantes_estatua.py)
La estatua se llama Elanda, diosa de la esperanza. Una variante nunca escribe el .glb de la original.
"""
import math
import random
import sys
from pathlib import Path

AQUI = Path(__file__).resolve().parent
PROYECTO = AQUI.parents[2]
sys.path[:0] = [str(PROYECTO / "arte" / "kit"), str(AQUI)]
import bmesh  # noqa: E402
import bpy  # noqa: E402
from mathutils import Matrix, Vector  # noqa: E402
from mathutils.bvhtree import BVHTree  # noqa: E402

import kit  # noqa: E402
import variantes_estatua  # noqa: E402

EXPORTADOS = PROYECTO / "arte" / "exportados" / "estatua_diosa"
PREVIEWS = PROYECTO / "arte" / "previews" / "estatua_diosa"

PED_ALTO, PED_LADO = 0.65, 1.1
CABEZA_C = Vector((0.0, 0.03, 2.60))  # centro de la cabeza
CABEZA_R, CABEZA_ESC = 0.19, (0.86, 0.92, 1.07)  # medidas para las que está hecho kit.rostro
CABEZA_ESCALA = 1.08
MIRADA = 37.0  # grados que levanta el rostro
YELMO_ATRAS = 48.0  # grados que el yelmo está echado hacia atrás respecto a la cabeza

PIEZAS = {}  # grupo -> objetos (para medir los cruces antes de fundir)
INFO = {}  # lo que añade la variante construida (ver variantes_estatua.aplicar); vacío en la original


def en(grupo, *obs):
    PIEZAS.setdefault(grupo, []).extend(obs)
    return obs[0]


def malla(nombre, filas, mat, cerrada=True, tapas=True, **kw):
    """Superficie por filas de puntos (de abajo arriba). cerrada: cada fila da la vuelta."""
    bm = bmesh.new()
    V = [[bm.verts.new(p) for p in f] for f in filas]
    n = len(V[0])
    for a, b in zip(V, V[1:]):
        for c in range(n if cerrada else n - 1):
            d = (c + 1) % n
            bm.faces.new([a[c], a[d], b[d], b[c]])
    if tapas and cerrada:
        bm.faces.new(list(reversed(V[0])))
        bm.faces.new(V[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return kit._obj(nombre, bm, mat, **kw)


# --- Cuerpo -------------------------------------------------------------------------------------------------------
# Torso: (z, semieje x, semieje y, centro y)
TORSO = [(1.78, 0.185, 0.145, 0.0), (1.88, 0.178, 0.138, 0.0), (1.98, 0.205, 0.158, -0.005), (2.08, 0.235, 0.182, -0.015),
         (2.16, 0.245, 0.178, -0.01), (2.24, 0.225, 0.145, 0.005), (2.31, 0.15, 0.105, 0.015), (2.35, 0.09, 0.085, 0.02)]


def torso_en(z, phi, sobre=0.0):
    """Punto de la superficie del torso; phi en grados desde el frente, positivo hacia su izquierda (+X)."""
    for a, b in zip(TORSO, TORSO[1:]):
        if z <= b[0] or b is TORSO[-1]:
            t = min(max((z - a[0]) / (b[0] - a[0]), 0.0), 1.0)
            rx, ry, cy = (a[i] + (b[i] - a[i]) * t for i in (1, 2, 3))
            break
    f = math.radians(phi)
    return Vector(((rx + sobre) * math.sin(f), cy - (ry + sobre) * math.cos(f), z))


def tunica(M):
    n, filas = 54, []
    # (z, rx, ry, cy, amplitud de los pliegues)
    perfil = [(0.66, 0.36, 0.31, 0.02, 0.026), (0.72, 0.345, 0.295, 0.02, 0.026), (0.95, 0.30, 0.25, 0.015, 0.022),
              (1.2, 0.275, 0.225, 0.01, 0.018), (1.45, 0.255, 0.205, 0.0, 0.012), (1.65, 0.23, 0.18, 0.0, 0.006),
              (1.82, 0.18, 0.14, 0.0, 0.0)]
    for z, rx, ry, cy, amp in perfil:
        fila = []
        for k in range(n):
            f = 2 * math.pi * k / n
            o = amp * math.cos(18 * f)
            # La rodilla izquierda adelantada: bulto suave que además alisa los pliegues.
            d = math.degrees(math.atan2(math.sin(f - 0.42), math.cos(f - 0.42)))
            g = math.exp(-(d / 24) ** 2) * math.exp(-((z - 1.22) / 0.26) ** 2)
            o = o * (1 - 0.75 * g) + 0.075 * g
            fila.append(((rx + o) * math.sin(f), cy - (ry + o) * math.cos(f), z))
        filas.append(fila)
    en("tunica", malla("tunica", filas, M))
    for s, y in ((1, -0.33), (-1, -0.28)):  # puntas de las sandalias
        en("tunica", kit.sphere("pie", 0.06, M, u=6, v=4, loc=(0.13 * s, y, 0.675), scale=(0.85, 1.5, 0.75)))


def coraza(M):
    def busto(z, phi):  # insinuado en la propia chapa del peto
        d = min(abs((phi - c + 180) % 360 - 180) for c in (30, -30))
        return 0.035 * math.exp(-(d / 19) ** 2) * math.exp(-((z - 2.07) / 0.07) ** 2)
    zs = [1.78, 1.88, 1.96, 2.02, 2.07, 2.12, 2.18, 2.24, 2.31, 2.35]
    filas = [[torso_en(z, 360 * k / 24, busto(z, 360 * k / 24)) for k in range(24)] for z in zs]
    en("torso", malla("peto", filas, M))
    # Égida: cuatro hileras de escamas sobre el pecho alto, los hombros y la espalda.
    for h, z in enumerate((2.155, 2.2, 2.245, 2.29)):
        cuantas = (18, 17, 15, 12)[h]
        for k in range(cuantas):
            p = 360 * (k + 0.5 * (h % 2)) / cuantas
            c, abajo = torso_en(z, p, 0.012), torso_en(z - 0.065, p, 0.026 + 0.6 * busto(z - 0.065, p))
            lado = Vector((math.cos(math.radians(p)), math.sin(math.radians(p)), 0)) * 0.041
            fuera = Vector((math.sin(math.radians(p)), -math.cos(math.radians(p)), 0)) * 0.012
            medio = c.lerp(abajo, 0.6)
            filas = [[abajo, abajo + fuera, abajo + fuera * 0.2], [medio - lado, medio + fuera, medio + lado],
                     [c - lado, c + fuera * 0.6, c + lado]]
            en("torso", malla("escama", filas, M, cerrada=False))
    # Emblema: una llama en el centro del peto.
    en("torso", *llama_relieve(M, Vector((0, -0.165, 1.885)), 0.15, 0.05))
    en("torso", kit.cylinder("cinturon", 0.222, 0.212, 0.075, M, segments=10, loc=(0, 0, 1.8), scale=(1, 0.83, 1)))
    # Faldellín de tiras (pteruges), dos capas.
    for capa, (n, largo, r0, r1) in enumerate(((15, 0.36, 0.2, 0.275), (15, 0.25, 0.215, 0.275))):
        for k in range(n):
            f = 2 * math.pi * (k + 0.5 * capa) / n
            lado = Vector((math.cos(f), math.sin(f), 0)) * 0.038
            def p(r, z):
                return Vector((r * math.sin(f), -(r * 0.82) * math.cos(f), z))
            fuera = p(0.013, 0)
            a, b, c = p(r0, 1.79), p(r1, 1.79 - largo + 0.03), p(r1 + 0.004, 1.79 - largo)
            en("torso", malla("tira", [[q - lado * w - fuera, q + lado * w - fuera, q + lado * w + fuera, q - lado * w + fuera]
                                       for q, w in ((c, 0.45), (b, 1), (a, 0.85))], M))


def llama_relieve(M, base, alto, grosor):
    """Llama tallada (tres lenguas); mira al frente (-Y)."""
    lengua = [(-0.14, 0.0), (0.14, 0.0), (0.3, 0.22), (0.22, 0.5), (0.0, 1.0), (-0.22, 0.5), (-0.3, 0.22)]
    obs = []
    for dx, e, giro in ((0, 1.0, 0), (-0.26, 0.62, -20), (0.26, 0.62, 20)):
        pts = [(x * alto * e, z * alto * e) for x, z in lengua]
        obs.append(kit.prism("llama_relieve", pts, grosor * (1 if dx == 0 else 0.75), M,
                             loc=base + Vector((dx * alto, 0, 0)), rot=(0, giro, 0)))
    return obs


# --- Cabeza -------------------------------------------------------------------------------------------------------
def cabeza(M, SOMBRA):
    en("cuello", kit.tube("cuello", [(0, 0.02, 2.28), (0, 0.025, 2.38), (0, 0.03, 2.5)], [0.088, 0.072, 0.078], M, sides=8))
    piv = kit.empty("cabeza", loc=CABEZA_C, rot=(-MIRADA, 0, 0))
    piv.scale = (CABEZA_ESCALA,) * 3
    # Sin la pincelada de la barbilla: con la frente tapada por el yelmo se lee como una boca (ver kit.rostro). La barbilla
    # la da la propia cara, afinada hacia el mentón.
    kit.rostro(piv, (0, 0, 0), CABEZA_R, CABEZA_ESC, M, SOMBRA, barbilla=False)
    alto = CABEZA_R * CABEZA_ESC[2]
    for o in piv.children:
        for v in o.data.vertices:
            z = v.co.z * (CABEZA_ESC[2] if o.name.startswith("cara") else 1)
            q = min(max(-z / alto, 0.0), 1.0)
            v.co.x *= 1 - 0.36 * q ** 1.4
            if v.co.y > 0:  # la quijada sube hacia la nuca: el mentón queda delante
                v.co.y *= 1 - 0.3 * q
    nariz = [(0.056, 0.006, 0.006), (0.015, 0.013, 0.02), (-0.04, 0.023, 0.042), (-0.056, 0.018, 0.014)]
    filas = []
    for z, w, d in reversed(nariz):
        y = kit.en_cabeza((0, 0, 0), CABEZA_R, CABEZA_ESC, 0, z)[1]
        filas.append([(-w, y + 0.012, z), (0, y - d, z), (w, y + 0.012, z)])
    malla("nariz", filas, M, parent=piv)
    en("cara", *[o for o in piv.children if o.type == "MESH"])
    # Yelmo corintio echado hacia atrás: casco con máscara (nasal, huecos de los ojos y carrilleras).
    yel = kit.empty("yelmo", loc=(0, 0.004, 0.012), rot=(YELMO_ATRAS, 0, 0), parent=piv)
    yel.rotation_euler.x = -math.radians(YELMO_ATRAS)

    def borde(f):
        a = abs(f)
        if a < 6:
            return 94
        if a < 31:
            return 70
        if a < 76:
            return 106 - (a - 31) * 0.1
        return 88 - 10 * min((a - 76) / 60, 1)

    def casco(theta, f, r):
        t, p = math.radians(theta), math.radians(f)
        return Vector((r * 0.9 * math.sin(t) * math.sin(p), -r * 1.04 * math.sin(t) * math.cos(p), r * 1.06 * math.cos(t)))
    angs = [0, 5.9, 6.1, 18, 30.9, 31.1, 46, 61, 75.9, 76.1, 95, 115, 137, 158]
    angs = [-a for a in reversed(angs[1:])] + angs + [180]
    R = 0.203
    bm = bmesh.new()
    tramos = 5
    capas = []
    for r in (R, R - 0.014):
        col = [[bm.verts.new(casco(4 + (borde(f) - 4) * i / tramos, f, r + (0.008 if i == tramos and r == R else 0)))
                for i in range(tramos + 1)] for f in angs]
        capas.append(col)
    n = len(angs)
    for c in range(n):
        d = (c + 1) % n
        for i in range(tramos):
            bm.faces.new([capas[0][c][i], capas[0][c][i + 1], capas[0][d][i + 1], capas[0][d][i]])
        bm.faces.new([capas[0][c][-1], capas[1][c][-1], capas[1][d][-1], capas[0][d][-1]])
        for i in range(2, tramos):  # por dentro, solo la franja que se puede ver
            bm.faces.new([capas[1][c][i], capas[1][d][i], capas[1][d][i + 1], capas[1][c][i + 1]])
    bm.faces.new([capas[0][c][0] for c in range(n)])
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context="VERTS")
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    en("yelmo", kit._obj("casco", bm, M, parent=yel))
    # Cresta: media luna en el plano del medio, con muescas de crin.
    filas = []
    for i in range(17):
        t = -48 + 122 * i / 16
        alto = 0.085 * math.sin(math.pi * (0.12 + 0.8 * i / 16)) + (0.006 if i % 2 else 0)
        a, b = (casco(abs(t), 0 if t < 0 else 180, r) for r in (R - 0.004, R + 0.018 + alto))
        g = Vector((0.02, 0, 0))
        filas.append([a - g, b - g * 0.8, b + g * 0.8, a + g])
    en("yelmo", malla("cresta", filas, M, parent=yel))
    # Pelo: mechones gruesos que caen por la nuca.
    for x in (-0.085, -0.043, 0.0, 0.043, 0.085):
        pts = [(x * 0.8, 0.14, 2.49), (x * 0.95, 0.165, 2.41), (x * 1.0, 0.158, 2.34), (x * 0.9, 0.165, 2.27 + abs(x) * 0.5)]
        en("pelo", kit.tube("mechon", kit.suavizar(pts, 2), [0.03, 0.033, 0.034, 0.033, 0.03, 0.024, 0.01], M, sides=4))


# --- Brazos y antorchas -------------------------------------------------------------------------------------------
def brazo(nombre, hombro, codo, mano, M):
    H, C, N = Vector(hombro), Vector(codo), Vector(mano)
    en(nombre, kit.tube("brazo", [H, H.lerp(C, 0.5), C, C.lerp(N, 0.35), N], [0.072, 0.064, 0.052, 0.056, 0.04], M,
                        sides=7, estable=True))
    en(nombre, kit.tube("brazal", [C.lerp(N, 0.22), C.lerp(N, 0.5), C.lerp(N, 0.82)], [0.068, 0.063, 0.053], M, sides=7,
                        estable=True))
    # Hombrera de dos láminas que sigue el brazo, como una campana abierta hacia el codo.
    e = (C - H).normalized()
    for k, (z0, z1, r) in enumerate(((0.035, 0.125, 0.098), (-0.085, 0.07, 0.1))):
        en(nombre, kit.tube("hombrera", [H + e * z0, H + e * (z0 * 0.6 + z1 * 0.4), H + e * z1],
                            [r * (0.35 if k else 0.85), r * 0.88, r], M, sides=7, estable=True))


def antorcha(nombre, mano, eje, M):
    """Mango, anillas y cuenco; «mano» es el punto del mango que se agarra. Devuelve el centro del cuenco."""
    e = Vector(eje).normalized()
    P = Vector(mano)
    en(nombre, kit.tube("mango", [P - e * 0.25, P - e * 0.23, P + e * 0.2], [0.014, 0.026, 0.034], M, sides=7))
    en(nombre, kit.tube("anilla", [P + e * 0.12, P + e * 0.145], [0.046, 0.046], M, sides=7))
    r = [(0.19, 0.036), (0.215, 0.062), (0.27, 0.088), (0.32, 0.1), (0.345, 0.108), (0.345, 0.084), (0.29, 0.06)]
    en(nombre, kit.tube("cuenco", [P + e * a for a, _ in r], [b for _, b in r], M, sides=6, estable=True))
    # Puño: palma y cuatro dedos alrededor del mango.
    en(nombre + "_mano", kit.sphere("palma", 0.052, M, u=6, v=5, loc=P, scale=(1, 1, 1.15)))
    for k in range(4):
        q = P + e * (-0.042 + 0.028 * k)
        en(nombre + "_mano", kit.tube("dedo", [q - e * 0.012, q, q + e * 0.012], [0.048, 0.06, 0.048], M, sides=4))
    v = kit.empty(nombre.replace("antorcha", "llama"), loc=P + e * 0.31)
    return v


# --- Ala ----------------------------------------------------------------------------------------------------------
ALA_RAIZ, ALA_ATRAS = Vector((-0.115, 0.205, 2.12)), math.radians(16)
ALA_HUESO = [(0.0, 0.0, 0), (0.17, 0.24, 0), (0.38, 0.55, 0), (0.60, 0.80, 0), (0.80, 0.90, 0)]  # (u, v, w)


def ala_punto(u, v, w=0.0):
    """Del plano del ala (u hacia fuera, v hacia arriba, w hacia atrás) al mundo: hacia su derecha y algo atrás."""
    c, s = math.cos(ALA_ATRAS), math.sin(ALA_ATRAS)
    return ALA_RAIZ + Vector((-u * c + w * s, u * s + w * c, v))


def pluma(base, ang, largo, ancho, grosor, w, M, curva=0.0):
    """Pluma con nervio, de «base» (u, v) hacia «ang» grados (0 = afuera, 90 = arriba)."""
    filas = []
    for t, a in ((0, 0.5), (0.5, 1.0), (0.83, 0.8), (1.0, 0.12)):
        g = math.radians(ang + curva * t)
        d, n = Vector((math.cos(g), math.sin(g))), Vector((-math.sin(g), math.cos(g)))
        c = Vector(base) + d * largo * t
        a1, a2 = c + n * ancho / 2 * a, c - n * ancho / 2 * a
        h = grosor / 2
        filas.append([ala_punto(*a1, w), ala_punto(*c, w - h), ala_punto(*a2, w), ala_punto(*c, w + h)])
    en("ala", malla("pluma", filas, M))


def ala(M):
    rng = random.Random(3)
    hueso = kit.suavizar(ALA_HUESO, 3)
    n = len(hueso)
    en("ala", kit.tube("hueso", [ala_punto(p.x, p.y) for p in hueso],
                       [0.07 - 0.035 * i / (n - 1) for i in range(n)], M, sides=6, estable=True))

    def en_hueso(t):
        i = min(int(t * (n - 1)), n - 2)
        return hueso[i].lerp(hueso[i + 1], t * (n - 1) - i).to_2d()
    for cuantas, l0, l1, ancho, grosor, w, t0 in ((17, 0.60, 0.46, 0.145, 0.022, 0.0, 0.03),
                                                  (14, 0.34, 0.30, 0.125, 0.055, 0.0, 0.05),
                                                  (12, 0.19, 0.18, 0.105, 0.095, 0.0, 0.06)):
        for k in range(cuantas):
            q = k / (cuantas - 1)  # 0 = punta del ala, 1 = raíz
            ang = 58 - 142 * q ** 0.8
            largo = l1 + (l0 - l1) * (1 - q) + 0.12 * l0 * math.sin(math.pi * q)
            largo *= rng.uniform(0.93, 1.04)  # ninguna pluma igual a otra: talla a mano y siglos de desgaste
            ang += rng.uniform(-2, 2)
            pluma(en_hueso(1 - q * (1 - t0)), ang, largo, ancho, grosor, w + (0.005 if k % 2 else -0.005), M, curva=-10)


def pedestal(M, mellas=1.0):
    """mellas: cuánto se hunden las esquinas (> 1 en las variantes, más gastadas; siempre hacia dentro)."""
    L, rng = PED_LADO, random.Random(11)
    for nombre, lado, z0, z1 in (("zocalo", L, 0.0, 0.14), ("zocalo_2", L - 0.1, 0.14, 0.2), ("cuerpo", L - 0.2, 0.2, 0.5),
                                 ("cornisa", L - 0.1, 0.5, 0.56), ("cornisa_2", L - 0.04, 0.56, PED_ALTO)):
        o = en("pedestal", kit.box(nombre, (lado, lado, z1 - z0), M, bevel=0.022, loc=(0, 0, (z0 + z1) / 2)))
        # Esquinas melladas: cada una se hunde un poco, sin añadir vértices.
        for sx in (-1, 1):
            for sy in (-1, 1):
                for sz in (-1, 1):
                    mella = rng.choice((0.0, 0.005, 0.01, 0.02)) * mellas
                    for v in o.data.vertices:
                        if v.co.x * sx > 0 and v.co.y * sy > 0 and v.co.z * sz > 0:
                            v.co.x -= sx * mella * rng.uniform(0.6, 1)
                            v.co.y -= sy * mella * rng.uniform(0.6, 1)
                            if z0 > 0:
                                v.co.z -= sz * mella * 0.35
    en("pedestal", *llama_relieve(M, Vector((0, -(L - 0.2) / 2, 0.235)), 0.22, 0.05))


def construir(variante=""):
    """variante: "" (la original), "musgo" o "rota"."""
    kit.reset()
    PIEZAS.clear()
    INFO.clear()
    M = kit.material("diosa_piedra", "#55565B", rough=0.95)
    SOMBRA = kit.material("diosa_sombra", "#3A3B3F", rough=0.95)
    pedestal(M, variantes_estatua.MELLAS if variante else 1.0)
    tunica(M)
    coraza(M)
    cabeza(M, SOMBRA)
    brazo("brazo_alto", (0.275, 0.0, 2.235), (0.53, -0.04, 2.42), (0.63, -0.1, 2.75), M)
    brazo("brazo_bajo", (-0.275, 0.0, 2.235), (-0.46, -0.04, 1.95), (-0.60, -0.34, 1.80), M)
    vacios = [antorcha("antorcha_alta", (0.635, -0.11, 2.79), (0.1, -0.05, 1), M),
              antorcha("antorcha_baja", (-0.61, -0.375, 1.78), (-0.08, -0.14, 1), M)]
    ala(M)
    bpy.context.view_layer.update()
    if variante:
        vacios = variantes_estatua.aplicar(sys.modules[__name__], variante, M, vacios)
    return vacios


# --- Medidas ------------------------------------------------------------------------------------------------------
def arbol(grupo):
    vs, fs = [], []
    for o in PIEZAS[grupo]:
        b = len(vs)
        vs += [o.matrix_world @ v.co for v in o.data.vertices]
        fs += [[b + i for i in p.vertices] for p in o.data.polygons]
    return vs, BVHTree.FromPolygons(vs, fs)


def medir():
    A = {g: arbol(g) for g in PIEZAS}
    peor = 1.0
    for a, b in (("yelmo", "ala"), ("yelmo", "torso"), ("pelo", "ala"), ("cara", "ala"), ("antorcha_alta", "cara"),
                 ("antorcha_alta", "yelmo"), ("antorcha_alta", "ala"), ("brazo_alto", "yelmo"), ("brazo_alto", "cara"),
                 ("antorcha_baja", "ala"), ("antorcha_baja", "tunica"), ("antorcha_baja", "torso"),
                 ("brazo_bajo", "ala"), ("ala", "tunica")):
        d = min(min(A[y][1].find_nearest(v)[3] for v in A[x][0]) for x, y in ((a, b), (b, a)))
        if A[a][1].overlap(A[b][1]):
            d = -d if d else -0.001
        peor = min(peor, d)
        print(f"CRUCE {a} - {b}: {d * 100:.1f} cm {'' if d >= 0.01 else '<<<'}")
    todos = [v for vs, _ in A.values() for v in vs]
    tris = 0
    for g, obs in PIEZAS.items():
        t = sum(sum(len(p.vertices) - 2 for p in o.data.polygons) for o in obs)
        tris += t
        print("TRIANGULOS", g, t)
    print("TRIANGULOS TOTAL", tris)
    print("ALTO yelmo %.2f | ala %.2f | antorcha %.2f | cara %.2f" % tuple(
        max(v.z for v in A[g][0]) for g in ("yelmo", "ala", "antorcha_alta", "cara")))
    print("ANCHO x %.2f a %.2f | y %.2f a %.2f" % (min(v.x for v in todos), max(v.x for v in todos),
                                                  min(v.y for v in todos), max(v.y for v in todos)))
    return peor


# --- Salida -------------------------------------------------------------------------------------------------------
def fundir(vacios):
    """Deja tres mallas (pedestal, figura y sombra del rostro) con la oclusión de cada vértice en su color: las
    hendiduras entre pliegues, plumas y escamas salen oscuras en el juego."""
    datos = {g: arbol(g) for g in PIEZAS}
    vs, fs = [], []
    for v, _ in datos.values():
        b = len(vs)
        vs += v
        fs.append(b)
    caras = []
    for b, g in zip(fs, PIEZAS):
        k = b
        for o in PIEZAS[g]:
            caras += [[k + i for i in p.vertices] for p in o.data.polygons]
            k += len(o.data.vertices)
    todo = BVHTree.FromPolygons(vs, caras)
    rng = random.Random(5)
    rayos = []
    while len(rayos) < 48:
        d = Vector([rng.uniform(-1, 1) for _ in range(3)])
        if 0.1 < d.length < 1:
            rayos.append(d.normalized())
    raiz = kit.empty("EstatuaDiosa")
    destinos = {"pedestal": [], "figura": [], "sombra": []}
    grupo_de = {}
    for g, obs in PIEZAS.items():
        for o in obs:
            grupo_de[o] = g
            d = "pedestal" if g == "pedestal" else "sombra" if o.name.startswith("sombra") else "figura"
            if INFO:
                d = INFO["destino"](g, o, d)
            destinos.setdefault(d, []).append(o)
    creados = {}
    for nombre, obs in destinos.items():
        if not obs:
            continue
        origen = Vector(INFO.get("origenes", {}).get(nombre.removesuffix("_sombra"), (0, 0, 0)))
        de_cara = []  # (grupo, objeto) de cada cara fundida: la máscara de musgo depende de ellos
        bm = bmesh.new()
        capa = bm.loops.layers.color.new("Color")
        for o in obs:
            me = o.data.copy()
            me.transform(o.matrix_world)
            antes = len(bm.faces)
            bm.from_mesh(me)
            bpy.data.meshes.remove(me)
            bm.faces.ensure_lookup_table()
            for f in bm.faces[antes:]:
                f.material_index = 0
            de_cara += [(grupo_de[o], o)] * (len(bm.faces) - antes)
        bm.normal_update()
        cache = {}
        for i, f in enumerate(bm.faces):
            for l in f.loops:
                clave = (l.vert.index if l.vert.index >= 0 else id(l.vert), tuple(round(c, 1) for c in f.normal), l.vert)
                if clave not in cache:
                    n = f.normal
                    p = l.vert.co.lerp(f.calc_center_median(), 0.12) + n * 0.004
                    utiles = [d for d in rayos if d.dot(n) > 0.05]
                    tapa = sum(d.dot(n) * (1 - (h / 0.35)) for d in utiles
                               if (h := todo.ray_cast(p, d, 0.35)[3]) is not None)
                    cache[clave] = max(0.0, 1 - tapa / max(sum(d.dot(n) for d in utiles), 1e-6))
                c = cache[clave]
                # Rojo: oclusión. Verde: en la original, lo mismo; en las variantes, dónde va el musgo pintado.
                g = INFO["musgo"](*de_cara[i], l.vert.co, f.normal) if INFO else c
                l[capa] = (c, g, c, 1)
        bmesh.ops.translate(bm, vec=-origen, verts=bm.verts)
        me = bpy.data.meshes.new(nombre)
        mat = obs[0].data.materials[0]
        bm.to_mesh(me)
        bm.free()
        me.color_attributes.active_color_index = me.color_attributes.render_color_index = 0
        me.materials.append(mat)
        ob = bpy.data.objects.new(nombre, me)
        bpy.context.scene.collection.objects.link(ob)
        ob.location = origen
        ob.parent = raiz
        creados[nombre] = ob
    for nombre, ob in creados.items():  # la sombra pintada de un trozo va con él
        padre = creados.get(nombre.removesuffix("_sombra")) if nombre.endswith("_sombra") else None
        if padre:
            ob.parent, ob.location = padre, (0, 0, 0)
    for o in list(bpy.data.objects):
        if o not in vacios and o is not raiz and o not in creados.values():
            bpy.data.objects.remove(o, do_unlink=True)
    for v in vacios:
        v.parent = raiz
        for nombre, vacio in INFO.get("vacios_de", {}).items():
            if v.name == vacio:
                v.parent, v.location = creados[nombre], v.location - creados[nombre].location
    PIEZAS.clear()
    return raiz


def exportar(raiz, variante=""):
    EXPORTADOS.mkdir(parents=True, exist_ok=True)
    bpy.context.view_layer.update()
    for o in bpy.context.view_layer.objects:
        o.select_set(o == raiz or o in raiz.children_recursive)
    ruta = EXPORTADOS / f"estatua_diosa_{variante or 'v1'}.glb"
    bpy.ops.export_scene.gltf(filepath=str(ruta), export_format="GLB", use_selection=True, export_animations=False,
                              export_vertex_color="ACTIVE", export_all_vertex_colors=False)
    print("EXPORT OK", ruta.name, "tris", kit.tri_count(raiz))


VISTAS = [("frente", 270, 5, 1.75, 3.9), ("espalda", 90, 10, 1.75, 3.9), ("derecha", 180, 5, 1.75, 3.9),
          ("izquierda", 0, 5, 1.75, 3.9), ("juego_225", 225, 35, 1.7, 4.0), ("juego_315", 315, 35, 1.7, 4.0),
          ("cara", 235, 35, 2.55, 1.0)]

if __name__ == "__main__":
    pedidas = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    variante = ""
    if pedidas[:1] == ["variante"]:
        variante, pedidas = pedidas[1], pedidas[2:]
        PREVIEWS = PREVIEWS / "variantes" / "blender" / variante
    PREVIEWS.mkdir(parents=True, exist_ok=True)
    vacios = construir(variante)
    if variante != "rota" and medir() < 0.01:
        print("CRUCES POR DEBAJO DE 1 cm <<<")
    if variante:
        INFO["medir"]()
    exportar(fundir(vacios), variante)
    kit.cylinder("suelo", 1.7, 1.7, 0.04, kit.material("suelo", "#6E6A62", rough=0.95), segments=20, loc=(0, 0, -0.02))
    kit.setup_preview(res=800, samples=24, sun=5.0, ambient=1.5)
    for nombre, az, el, z, orto in VISTAS:
        if not pedidas or nombre in pedidas:
            kit.render(kit.camera("cam_" + nombre, az, el, (-0.2 if nombre in ("frente", "espalda", "juego_225", "juego_315")
                                                           else 0, 0, z), dist=8, ortho=orto),
                       str(PREVIEWS / f"{nombre}.png"))
    print("RENDER OK")
