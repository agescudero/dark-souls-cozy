"""Hechicero oscuro v1 — encapuchado siniestro que flota (tarea sacerdote-curandero-oscuro).

Petición de Álvaro: «un hechicero oscuro y siniestro, con el rostro envuelto en sombras», con una imagen de referencia
(juego/tasks/sacerdote-curandero-oscuro/recursos/hechicero_oscuro_ref.png): túnica azul noche con capucha honda, cara
en negro absoluto, esclavina en picos con ribete dorado y runas, banda central de runas, broche con una gema que brilla,
guantes oscuros y un bastón retorcido con garras doradas que sujetan una llama violeta.
Decidido en el SPEC: flota (sin pies; la túnica no toca el suelo); runas de un alfabeto propio generado por código;
emblemas propios (un rombo con un ojo cerrado).

Mismo muñeco articulado que el caballero (pivotes con los mismos nombres salvo la raíz, «HechiceroOscuro»): usa sus
animaciones. Las piernas no tienen mallas. animaciones_v3 lo hace flotar y le recorta el balanceo de los brazos
(medidas() «flota», «brazos», «zancada»). Elementos con muelles (horneados por animaciones_v3.py):
  rig_faldon       túnica hasta 3 cm del suelo (16 cadenas de 3 huesos, 14 pliegues), con la banda, las runas y las
                   estrellas encima (misma piel)
  rig_manga_R/L    mangas anchas (6 cadenas de 2 huesos cada una)
  rig_capucha      la punta de la capucha (1 cadena de 2 huesos)
  rig_llama        las lenguas de la llama (una cadena de 2 huesos por lengua; la «gravedad» tira hacia arriba)
La llama tiene un pivote «llama» (en el juego, ahí va la luz violeta) y el bastón cuelga del pivote «baston», que
animaciones_v3 reorienta en cada clave (no sigue los giros de muñeca).

Uso:  blender --background --python arte/personajes/hechicero_oscuro/hechicero_oscuro_v1.py     # vistas
      blender --background --python arte/personajes/caballero/animaciones_v3.py -- personaje hechicero_oscuro
"""
import math
import sys
from pathlib import Path

AQUI = Path(__file__).resolve().parent
PROYECTO = AQUI.parents[2]
sys.path[:0] = [str(AQUI), str(PROYECTO / "arte" / "kit")]
import bpy  # noqa: E402
import bmesh  # noqa: E402
from mathutils import Vector  # noqa: E402

import kit  # noqa: E402

PREVIEWS = PROYECTO / "arte" / "previews" / "hechicero_oscuro"
CLIPS = ("reposo", "caminar", "correr")  # los que exporta (ver animaciones_v3.py)
FALDON_CADENAS = 16
AGARRE = (-0.035, -0.012)  # desplazamiento (x, y) del bastón respecto a la mano derecha, hacia fuera y adelante
AGARRE_MANO = (-0.012, -0.004)  # y el del guante (menos: el puño no se mete bajo la esclavina); el bastón queda en su borde
CARA_S = (0.86, 0.92, 1.07)
CAPUCHA_R = 0.235  # radio de la capucha (elipsoide CARA_S alrededor del centro de la cabeza)
ESCLAVINA = ((0.13, 0.28), (0.2, 0.25), (0.255, 0.2), (0.28, 0.15))  # (radio, altura) marco del torso
PICOS = 0.07  # cuánto bajan los picos de la esclavina (a ±30°, ±90° y ±150° del frente)
MUELLES = {
    "rig_capucha": {"pref": "capucha", "rigidez": [0, 0.3, 0.12], "amort": 0.1, "grav": 0.5, "colision": "pelo",
                    "arrastre": 0.5},
    # la llama: blanda, se queda atrás al moverse y ondea; la «gravedad» negativa la estira hacia arriba
    "rig_llama": {"pref": "llama", "rigidez": [0, 0.25, 0.14], "amort": 0.15, "grav": -0.35, "arrastre": 0.7},
}


def pivotes(variante=None):
    return ["HechiceroOscuro", "torso", "cabeza", "pierna_R", "pierna_L", "hombro_R", "hombro_L", "mano_R", "mano_L"]


def rigs(variante=None):
    return ["rig_faldon", "rig_manga_R", "rig_manga_L", "rig_capucha", "rig_llama"]


def medidas(variante=None):
    """Medidas (marco de cada pivote) que leen las colisiones de los muelles en animaciones_v3."""
    return {
        "cara_c": (0.0, -0.005, 0.21),
        "cara_r": 0.19,
        "cara_s": CARA_S,
        "pelo_r": CAPUCHA_R + 0.01,  # la punta de la capucha no se mete en la capucha
        # la túnica: flota 6 cm (±2): con el bajo a -0,20 del torso no toca el suelo ni al correr (el clip baja 5 cm)
        "faldon_z": (0.02, -0.2),
        "faldon_r": (0.17, 0.32),
        "tronco_r": (0.2, 0.3),
        "tronco_perfil": ((0.34, 0.14), (0.28, 0.14), (0.25, 0.2), (0.2, 0.256), (0.15, 0.282), (0.08, 0.2),
                          (-0.2, 0.32)),
        "pie": None,  # no tiene pies
        "zancada": 0.0,  # ni piernas que muevan: se desliza
        "brazos": 0.4,  # los brazos se balancean al 40 %
        "flota": (0.06, 0.02),  # m más alto, y vaivén arriba y abajo
        "bast_reposo": (-0.4, -0.1, 1),  # bastón abierto hacia fuera: así sale de la manga y no la atraviesa
    }


DETALLE = 3.0  # kit.DETALLE mientras se construye el hechicero oscuro (presupuesto común: 12.000 triángulos)


def construir(variante=None):
    anterior = kit.DETALLE
    kit.DETALLE = DETALLE
    try:
        return _construir(variante)
    finally:
        kit.DETALLE = anterior


def _construir(variante=None):
    kit.reset()
    NOCHE = kit.material("oscuro_noche", "#141B33", rough=0.85)
    BANDA = kit.material("oscuro_banda", "#1E2747", rough=0.8)
    ORO = kit.material("oscuro_oro", "#B8923A", rough=0.35, metal=0.6)
    GUANTE = kit.material("oscuro_guante", "#1A2140", rough=0.8)
    VACIO = kit.material("oscuro_vacio", "#000000", rough=1.0)
    LLAMA = kit.material("oscuro_llama", "#9B4DFF", rough=0.5, emit=2.5)
    NUCLEO = kit.material("oscuro_llama_nucleo", "#EBDDFF", rough=0.5, emit=4.0)
    GEMA = kit.material("oscuro_gema", "#CFE6FF", rough=0.2, emit=5.0)
    MADERA = kit.material("oscuro_madera", "#1C1820", rough=0.45, metal=0.2)
    M = medidas()

    root = kit.empty("HechiceroOscuro")
    for lado, x in (("R", -0.07), ("L", 0.07)):  # sin mallas: flota
        kit.empty(f"pierna_{lado}", loc=(x, 0, 0.20), parent=root)

    # --- Torso: túnica en campana con banda central de runas y estrellas ------------------------------
    t = kit.empty("torso", loc=(0, 0, 0.20), parent=root)
    kit.cylinder("tunica_cuerpo", 0.162, 0.155, 0.24, NOCHE, segments=12, loc=(0, 0.005, 0.12), parent=t)
    franjas = [("banda", BANDA, -0.13, 0.13, 0.0, 1.0),
               ("banda_filo_d", ORO, -0.16, -0.13, 0.0, 1.0), ("banda_filo_i", ORO, 0.13, 0.16, 0.0, 1.0)]
    fal, rig = kit.faldon(t, M, NOCHE, nombre="tunica", pliegues=20, amplitud=0.014, cadenas=FALDON_CADENAS,
                          franjas=franjas, aros=11)
    # la banda sigue por el pecho (rígida), bajo la esclavina
    kit.box("banda_pecho", (0.07, 0.008, 0.16), BANDA, loc=(0, -0.156, 0.08), parent=t)
    for s in (-1, 1):
        kit.box(f"banda_pecho_filo_{s}", (0.008, 0.009, 0.16), ORO, loc=(s * 0.039, -0.156, 0.08), parent=t)
    # runas: 2 en el pecho (rígidas) y 9 en la banda del faldón (con su piel); estrellas sueltas por la tela
    (za, zb), (ra, rb) = M["faldon_z"], M["faldon_r"]

    def en_faldon(phi, tt, sobre):
        r = ra + (rb - ra) * tt ** 1.2 + sobre
        p = Vector((r * math.sin(phi), 0.005 - r * math.cos(phi), za + (zb - za) * tt))
        n = Vector((math.sin(phi), -math.cos(phi), 0.0))
        return p, n

    runas_pecho = [(Vector((0, -0.161, z)), Vector((0, -1, 0)), 0.042, k) for k, z in enumerate((0.115, 0.055))]
    _runas("runas_pecho", runas_pecho, ORO, t)
    colocar, tts = [], [0.07 + 0.86 * k / 8 for k in range(9)]
    for k, tt in enumerate(tts):
        p, n = en_faldon(0.0, tt, 0.012)
        colocar.append((p, n, 0.045 + 0.02 * tt, k + 2))
    ob = _runas("runas_faldon", colocar, ORO, t)
    kit.piel(ob, rig, [kit.faldon_peso(0.0, tts[i], FALDON_CADENAS) for i in ob["runa_de"]])
    estrellas = []
    for k in range(22):
        phi = math.radians(30 + (k * 137.5) % 300)  # ángulo dorado: repartidas, sin caer en la banda (±30°)
        tt = 0.12 + 0.8 * ((k * 0.618) % 1.0)
        p, n = en_faldon(phi, tt, 0.006)
        estrellas.append((p, n, phi, tt))
    ob = _estrellas("estrellas", estrellas, ORO, t)
    kit.piel(ob, rig, [kit.faldon_peso(estrellas[i][2], estrellas[i][3], FALDON_CADENAS) for i in ob["estrella_de"]])

    # --- Esclavina en picos con ribete dorado, runas pequeñas y dos emblemas -------------------------
    def tri(a):  # 1 en los picos (±30°, ±90°, ±150°), 0 entre ellos
        return abs(((math.degrees(a) - 30) % 60) - 30) / 30

    N = 60
    angs = [2 * math.pi * k / N for k in range(N)]
    aros = []
    for i, (r, z) in enumerate(ESCLAVINA):
        aros.append([(r * math.sin(a), 0.005 - r * 1.04 * math.cos(a),
                      z - (PICOS * tri(a) if i == len(ESCLAVINA) - 1 else 0.0)) for a in angs])
    kit.anillo("esclavina", aros, 0.012, NOCHE, radial=True, parent=t)
    bajo = aros[-1]
    kit.anillo("esclavina_ribete", [[(x * 1.025, y * 1.025, z) for x, y, z in bajo],
                                    [(x * 1.02, y * 1.02, z + 0.026) for x, y, z in bajo]], 0.014, ORO,
               radial=True, parent=t)
    r_bajo = ESCLAVINA[-1][0]
    for k in (0, 2, 3, 5):  # borlas doradas en los picos delanteros y traseros (en los de los lados las manos las rozan)
        a = math.radians(30 + 60 * k - 180)
        x, y, z = r_bajo * 1.03 * math.sin(a), 0.005 - r_bajo * 1.07 * math.cos(a), ESCLAVINA[-1][1] - PICOS
        kit.tube(f"esclavina_borla_cordel_{k}", [(x, y, z + 0.01), (x * 1.02, y * 1.02, z - 0.03)], [0.004, 0.004], ORO,
                 sides=4, parent=t)
        kit.sphere(f"esclavina_borla_{k}", 0.014, ORO, u=6, v=4, loc=(x * 1.02, y * 1.02, z - 0.045), scale=(1, 1, 1.4),
                   parent=t)
    runas_ribete = []
    for k in range(12):
        a = math.radians(15 + 30 * k)
        z = ESCLAVINA[-1][1] - PICOS * tri(a) + 0.013
        n = Vector((math.sin(a), -1.04 * math.cos(a), 0)).normalized()
        runas_ribete.append((Vector((r_bajo * 1.03 * math.sin(a), 0.005 - r_bajo * 1.07 * math.cos(a), z)), n,
                             0.018, 20 + k))
    _runas("runas_ribete", runas_ribete, BANDA, t, trazos=2)
    for s in (-1, 1):  # emblemas: rombo de oro con un ojo cerrado
        a = math.radians(s * 34)
        piv = kit.empty(f"emblema_{s}", loc=(0.252 * math.sin(a), 0.005 - 0.264 * math.cos(a), 0.2),
                        rot=(0, 0, math.degrees(a)), parent=t)
        piv.rotation_euler.rotate_axis("X", math.radians(-32))
        kit.prism(f"emblema_rombo_{s}", [(0, 0.034), (0.026, 0), (0, -0.034), (-0.026, 0)], 0.006, ORO, parent=piv)
        ojo = [(-0.016, 0.003), (-0.008, -0.004), (0.0, -0.006), (0.008, -0.004), (0.016, 0.003)]
        kit.tube(f"emblema_ojo_{s}", [(x, -0.005, z) for x, z in ojo], [0.0025] * 5, NOCHE, sides=4, parent=piv)

    # --- Broche: disco de oro con gema que brilla y medallón con estrella ----------------------------
    kit.cylinder("broche", 0.03, 0.03, 0.012, ORO, segments=10, loc=(0, -0.13, 0.255), rot=(70, 0, 0), parent=t)
    kit.sphere("broche_gema", 0.016, GEMA, u=6, v=4, loc=(0, -0.138, 0.258), parent=t)
    kit.prism("medallon", [(0, 0.03), (0.008, 0.008), (0.03, 0), (0.008, -0.008), (0, -0.03), (-0.008, -0.008),
                           (-0.03, 0), (-0.008, 0.008)][::-1], 0.008, ORO, loc=(0, -0.168, 0.165), parent=t)

    # --- Brazos: hombros, mangas anchas con puño bordado, guantes -------------------------------------
    for lado, s, rr in (("R", -1, (-10, 8, 0)), ("L", 1, (-10, -8, 0))):
        h = kit.empty(f"hombro_{lado}", loc=(0.17 * s, 0, 0.2), rot=rr, parent=t)
        kit.sphere(f"hombro_tela_{lado}", 0.05, NOCHE, u=8, v=6, loc=(0, 0, -0.005), parent=h)
        kit.manga(h, lado, NOCHE, 0.055, 0.1, 0.165, -0.02, radio_min=0.05, pliegues=6, amplitud=0.008, puntos=30, aros=6)
        m = kit.empty(f"mano_{lado}", loc=(0.02 * s, 0, -0.17), parent=h)
        ox, oy = AGARRE_MANO if lado == "R" else (0.0, 0.0)  # la mano que lleva el bastón se corre un poco hacia él
        kit.cylinder(f"puno_{lado}", 0.04, 0.04, 0.026, ORO, segments=10, loc=(ox, oy, 0.036), parent=m)
        kit.box(f"guante_{lado}", (0.05, 0.05, 0.062), GUANTE, bevel=0.016, loc=(ox, oy, 0.0), parent=m)

    # --- Cabeza: capucha honda con el hueco negro, ribete dorado, adorno en la frente y punta flexible -
    c = kit.empty("cabeza", loc=(0, 0, 0.22), parent=t)
    kit.sphere("capucha_vacio", 0.2, VACIO, u=9, v=7, loc=M["cara_c"], scale=CARA_S, parent=c)
    Mc = dict(M, pelo_r=CAPUCHA_R)
    kit.cabellera("capucha", c, Mc, NOCHE, nuca=165, patillas=150, flequillo=50, ancho_cara=48)
    C = M["cara_c"]

    def en_capucha(ph, th, sobre=0.0):
        rr = CAPUCHA_R + sobre
        p, q = math.radians(ph), math.radians(th)
        return (C[0] + rr * math.sin(q) * math.sin(p) * CARA_S[0], C[1] - rr * math.sin(q) * math.cos(p) * CARA_S[1],
                C[2] + rr * math.cos(q) * CARA_S[2])
    borde = [(-48, 132), (-48, 100), (-48, 70), (-38, 54), (-20, 49), (0, 48), (20, 49), (38, 54), (48, 70),
             (48, 100), (48, 132)]
    kit.tube("capucha_ribete", [en_capucha(p, q, 0.004) for p, q in borde], [0.011] * len(borde), ORO, sides=6,
             parent=c)
    piv = kit.empty("capucha_adorno_piv", loc=en_capucha(0, 36, 0.006), parent=c)
    piv.rotation_euler.rotate_axis("X", math.radians(-50))
    kit.prism("capucha_adorno", [(0, 0.03), (0.016, 0), (0, -0.022), (-0.016, 0)], 0.006, ORO, parent=piv)
    # la punta: nace arriba y detrás y cae hacia atrás
    p0 = Vector(en_capucha(180, 28, -0.02))
    ruta = [p0, p0 + Vector((0, 0.05, 0.06)), p0 + Vector((0, 0.12, 0.06)), p0 + Vector((0, 0.17, 0.0))]
    punta = kit.tube("capucha_punta", ruta, [0.085, 0.055, 0.03, 0.008], NOCHE, sides=8, parent=c)
    rig_c, _ = kit.armadura("rig_capucha", {"capucha0": [tuple(ruta[0]), tuple(ruta[2]), tuple(ruta[3])]}, parent=c)
    lados = punta["lados"]
    kit.piel(punta, rig_c, [{f"capucha0_{i}": w for i, w in kit.tienda(min(v // lados, 3) / 3 * 2, 2).items()}
                            for v in range(len(punta.data.vertices))])

    _baston(MADERA, ORO, LLAMA, NUCLEO)
    bpy.context.view_layer.update()
    return {n: bpy.data.objects[n] for n in pivotes() + rigs()}


# --- Runas: alfabeto propio ------------------------------------------------------------------------
# Cada runa son 2–4 trazos rectos entre puntos de una rejilla de 3×3, elegidos de forma fija a partir de su número
# (nada de azar: el modelo sale igual siempre). Todas las de un grupo van en una sola malla.

def _trazos(k, n=None):
    n = n or 2 + (k * 5) % 3
    out = []
    for s in range(n):
        a, b = (k * 3 + s * 7) % 9, (k * 5 + s * 4 + 1) % 9
        if a == b:
            b = (b + 4) % 9
        out.append(((a % 3 - 1) * 0.5, (a // 3 - 1) * 0.5, (b % 3 - 1) * 0.5, (b // 3 - 1) * 0.5))
    return out


def _caja(bm, a, b, u, v, n, ancho, fondo):
    """Prisma fino del punto a al b (en mundo del padre), en el plano (u, v) y saliendo por n."""
    d = (b - a)
    perp = n.cross(d).normalized() * (ancho / 2) if d.length > 1e-6 else u * (ancho / 2)
    vs = [bm.verts.new(p) for p in (a - perp, a + perp, b + perp, b - perp)]
    vs += [bm.verts.new(p.co + n * fondo) for p in vs]
    for cara in ((0, 1, 2, 3), (7, 6, 5, 4), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)):
        bm.faces.new([vs[i] for i in cara])
    return 8


def _runas(nombre, colocaciones, mat, padre, trazos=None):
    """Runas (p, normal, tamaño, número) en una malla. ob["runa_de"]: a qué runa pertenece cada vértice."""
    bm = bmesh.new()
    de = []
    for i, (p, n, tam, k) in enumerate(colocaciones):
        n = n.normalized()
        u = Vector((0, 0, 1)).cross(n).normalized()
        v = n.cross(u)
        for x0, z0, x1, z1 in _trazos(k, trazos):
            a = p + u * x0 * tam + v * z0 * tam
            b = p + u * x1 * tam + v * z1 * tam
            de += [i] * _caja(bm, a, b, u, v, n, tam * 0.16, 0.003)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    ob = kit._obj(nombre, bm, mat, parent=padre)
    ob["runa_de"] = de
    return ob


def _estrellas(nombre, colocaciones, mat, padre):
    """Estrellitas de cuatro puntas (dos trazos en cruz) sobre la tela. ob["estrella_de"]: de qué estrella es cada
    vértice."""
    bm = bmesh.new()
    de = []
    for i, (p, n, _phi, _tt) in enumerate(colocaciones):
        u = Vector((0, 0, 1)).cross(n).normalized()
        v = n.cross(u)
        for d in (u, v):
            de += [i] * _caja(bm, p - d * 0.009, p + d * 0.009, u, v, n, 0.004, 0.002)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    ob = kit._obj(nombre, bm, mat, parent=padre)
    ob["estrella_de"] = de
    return ob


def _baston(madera, oro, llama, nucleo):
    """Bastón retorcido (tres hebras en hélice), remate de cinco garras doradas abiertas como una flor y una llama
    violeta de cinco lenguas con muelles. Cuelga del pivote «baston» (hijo de la mano derecha)."""
    mano = bpy.data.objects["mano_R"]
    b = kit.empty("baston", parent=mano)
    b.location = (AGARRE[0], AGARRE[1], 0.0)
    kit.orient(b, z_dir=(-0.4, -0.1, 1.0), y_hint=(0.0, 1.0, 0.0))
    z0, z1 = -0.2, 0.74
    for h in range(3):
        ruta = []
        for i in range(19):
            f = i / 18
            a = 2 * math.pi * (3 * f + h / 3)
            ruta.append((0.011 * math.cos(a), 0.011 * math.sin(a), z0 + (z1 - z0) * f))
        kit.tube(f"baston_hebra_{h}", ruta, [0.009] * len(ruta), madera, sides=6, parent=b)
    kit.cylinder("baston_contera", 0.018, 0.008, 0.035, oro, segments=6, face_front=False, loc=(0, 0, z0 - 0.015),
                 parent=b)
    kit.cylinder("baston_anillo", 0.022, 0.022, 0.02, oro, segments=8, face_front=False, loc=(0, 0, z1 - 0.01),
                 parent=b)
    for k, z in enumerate((0.0, 0.22, 0.44, 0.62)):  # anillos dorados a lo largo del bastón
        kit.cylinder(f"baston_aro_{k}", 0.019, 0.019, 0.012, oro, segments=8, face_front=False, loc=(0, 0, z), parent=b)
    for k in range(5):  # garras
        a = 2 * math.pi * k / 5
        ca, sa = math.cos(a), math.sin(a)
        ruta = [(0.012 * ca, 0.012 * sa, z1), (0.04 * ca, 0.04 * sa, z1 + 0.04), (0.05 * ca, 0.05 * sa, z1 + 0.09),
                (0.032 * ca, 0.032 * sa, z1 + 0.125)]
        kit.tube(f"baston_garra_{k}", ruta, [0.009, 0.008, 0.006, 0.002], oro, sides=6, parent=b)
    piv = kit.empty("llama", loc=(0, 0, z1 + 0.06), parent=b)
    kit.sphere("baston_llama_nucleo", 0.026, nucleo, u=6, v=5, loc=(0, 0, 0.0), parent=piv)
    cad, tubos = {}, []
    for k in range(5):
        a = 2 * math.pi * k / 5 + 0.3
        alto = 0.1 + 0.035 * ((k * 3) % 4) / 3
        ruta = [(0.014 * math.cos(a), 0.014 * math.sin(a), -0.03), (0.02 * math.cos(a), 0.02 * math.sin(a), 0.02),
                (0.008 * math.cos(a), 0.008 * math.sin(a), alto * 0.6), (0.0, 0.0, alto)]
        tubos.append(kit.tube(f"baston_llama_{k}", ruta, [0.02, 0.018, 0.01, 0.002], llama, sides=8, parent=piv))
        cad[f"llama{k}"] = [ruta[0], ruta[2], ruta[3]]
    rig, _ = kit.armadura("rig_llama", cad, parent=piv)
    for k, tubo in enumerate(tubos):
        lados = tubo["lados"]
        kit.piel(tubo, rig, [{f"llama{k}_{i}": w for i, w in kit.tienda(min(v // lados, 3) / 3 * 2, 2).items()}
                             for v in range(len(tubo.data.vertices))])


if __name__ == "__main__":
    piv = construir()
    print("TRIANGULOS hechicero_oscuro", kit.tri_count(piv["HechiceroOscuro"]))
    if "detalle" in sys.argv:  # en qué se van los triángulos
        mallas = sorted(((sum(len(p.vertices) - 2 for p in o.data.polygons), o.name)
                         for o in piv["HechiceroOscuro"].children_recursive if o.type == "MESH"), reverse=True)
        print("  ", ", ".join(f"{n} {c}" for c, n in mallas[:26]))
    PREVIEWS.mkdir(parents=True, exist_ok=True)
    SUELO = kit.material("suelo", "#5E6857", rough=0.95)
    kit.cylinder("suelo", 0.9, 0.9, 0.04, SUELO, segments=16, face_front=False, loc=(0, 0, -0.02))
    piv["HechiceroOscuro"].location.z = 0.06  # como flota en el juego
    kit.setup_preview(res=640, samples=24, sun=3.8, ambient=1.0)
    for sufijo, az, el, ortho, obj in [("frente", 270, 10, 1.55, (0, 0, 0.58)),
                                       ("juego", 225, 35, 1.65, (0, 0, 0.55)),
                                       ("cara", 270, 4, 0.9, (0, -0.1, 0.7)),
                                       ("espalda", 90, 14, 1.55, (0, 0, 0.58))]:
        cam = kit.camera(f"cam_{sufijo}", az, el, target=obj, ortho=ortho)
        kit.render(cam, str(PREVIEWS / f"hechicero_oscuro_{sufijo}.png"))
    print("RENDER OK")
