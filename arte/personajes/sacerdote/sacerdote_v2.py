"""Alto sacerdote v2 — pontífice de sotana rojo oscuro con tiara (tarea sacerdote-curandero-oscuro).

Petición de Álvaro: «un alto sacerdote, como un pontífice de sotana rojo oscuro. Será uno de los pocos personajes a
los que se les vea parte del rostro, aunque la mayoría estará oculta por la corona papal».
Decidido en el SPEC: tiara (corona papal en forma de colmena, con tres coronas) calada hasta las cejas, con dos
ínfulas (cintas) por detrás; iglesia propia del mundo: su emblema es el rombo del reino (el del rey), no una cruz;
esclavina corta sobre los hombros y estola dorada.

Mismo muñeco articulado que el caballero (pivotes con los mismos nombres salvo la raíz, «Sacerdote»), así que usa
sus animaciones. Rostro estándar (kit.rostro). Elementos con muelles (horneados por animaciones_v3.py):
  rig_faldon       sotana (16 cadenas de 3 huesos, 12 pliegues), con la estola encima (franjas con la misma piel)
  rig_manga_R/L    mangas acampanadas (6 cadenas de 2 huesos cada una)
  rig_infulas      las dos cintas de la tiara (2 cadenas de 3 huesos)

Uso:  blender --background --python arte/personajes/sacerdote/sacerdote_v2.py          # vistas
      blender --background --python arte/personajes/caballero/animaciones_v3.py -- personaje sacerdote
"""
import math
import sys
from pathlib import Path

AQUI = Path(__file__).resolve().parent
PROYECTO = AQUI.parents[2]
sys.path[:0] = [str(AQUI), str(PROYECTO / "arte" / "kit")]
import bpy  # noqa: E402

import kit  # noqa: E402

PREVIEWS = PROYECTO / "arte" / "previews" / "sacerdote" / "v2"
CLIPS = ("reposo", "caminar", "correr")  # los que exporta (ver animaciones_v3.py)
FALDON_CADENAS = 16
# Cadenas propias que simula animaciones_v3.cadenas(): las ínfulas, pegadas a la nuca (el primer hueso, firme) y
# blandas por la espalda; chocan con la cabeza (elipsoide de pelo_r) y el tronco (tronco_r), como el pelo.
MUELLES = {"rig_infulas": {"pref": "infula", "rigidez": [0, 0.45, 0.1, 0.06], "amort": 0.09, "grav": 0.55,
                           "colision": "pelo", "arrastre": 0.5}}
CARA_S = (0.86, 0.92, 1.07)  # el elipsoide del rostro estándar (como la realeza)
TIARA_Z = 0.224  # borde de abajo de la tiara (marco de la cabeza): tapa las cejas; se ven la nariz y la barbilla
# (altura sobre el borde, radio): cono alto de lados casi rectos (una colmena redonda y clara parecía un huevo)
TIARA_PERFIL = [(0.0, 0.188), (0.03, 0.19), (0.1, 0.17), (0.17, 0.144), (0.24, 0.112), (0.3, 0.076),
                (0.335, 0.036), (0.345, 0.0)]
CORONAS = (0.0, 0.115, 0.225)
# báculo (marco del pivote «baston», hijo de mano_L): eje z hacia arriba; x local = derecha del personaje, así que la
# vara se aparta hacia su izquierda (x negativa) para pasar por fuera de la mano y de la campana de la sotana.
BACULO_DIR = (0.08, -0.05, 1)
BACULO_X = -0.068
BACULO_Z = (-0.09, 0.8)  # de la contera al pie del remate (no llega al suelo: lo lleva, no se apoya en él)  # altura del pie de cada corona sobre el borde
TIARA_OVALO = (0.92, 0.98)  # la cabeza es más estrecha que honda


def pivotes(variante=None):
    return ["Sacerdote", "torso", "cabeza", "pierna_R", "pierna_L", "hombro_R", "hombro_L", "mano_R", "mano_L"]


def rigs(variante=None):
    return ["rig_faldon", "rig_manga_R", "rig_manga_L", "rig_infulas"]


def medidas(variante=None):
    """Medidas (marco de cada pivote) que leen las colisiones de los muelles en animaciones_v3."""
    return {
        "cara_c": (0.0, -0.005, 0.21),
        "cara_r": 0.18,
        "cara_s": CARA_S,
        "pelo_r": 0.19,  # las ínfulas no se meten en este elipsoide (la cabeza)
        "faldon_z": (0.02, -0.158),  # el bajo, a 4 cm del suelo
        "faldon_r": (0.165, 0.27),
        "tronco_r": (0.2, 0.27),
        # perfil del tronco (altura, radio) que no atraviesan las ínfulas: cuello, esclavina y sotana
        "tronco_perfil": ((0.34, 0.14), (0.27, 0.15), (0.24, 0.2), (0.19, 0.247), (0.13, 0.275), (0.1, 0.2),
                          (-0.15, 0.28)),
        "pie": ((0, 0.03, -0.177), (0, -0.09, -0.177), 0.055),
        "bast_reposo": BACULO_DIR,  # el báculo, casi vertical en la mano izquierda (animaciones_v3 lo reorienta)
    }


DETALLE = 4.0  # lados de las curvas (kit.DETALLE) mientras se construye: presupuesto de 16.000 triángulos (tarea mejora-modelos-realeza)


def construir(variante=None):
    anterior = kit.DETALLE
    kit.DETALLE = DETALLE
    try:
        return _construir(variante)
    finally:
        kit.DETALLE = anterior


def _construir(variante=None):
    kit.reset()
    # rojos vino oscuros (la primera versión, #5E1418, salía rojo ladrillo con la luz del juego)
    ROJO = kit.material("sacerdote_rojo", "#3E0A10", rough=0.8)
    ROJO_OSC = kit.material("sacerdote_rojo_osc", "#2A070B", rough=0.85)
    GRANATE = kit.material("sacerdote_granate", "#22060A", rough=0.85)
    VINO = kit.material("sacerdote_vino", "#561019", rough=0.7)  # esclavina e ínfulas: un punto más vivas
    TERCIOPELO = kit.material("sacerdote_terciopelo", "#4A0C14", rough=0.95)  # el cuerpo de la tiara
    GUANTE = kit.material("sacerdote_guante", "#E8E4DA", rough=0.75)
    ORO = kit.material("oro", "#C8962E", rough=0.3, metal=0.65)
    PIEL = kit.material("piel_sacerdote", "#E2C2A8", rough=0.8)
    SOMBRA = kit.material("rostro_sombra", "#9E8775", rough=1.0)  # la piel ×0,7
    GEMA = kit.material("gema_sacerdote", "#B01E2E", rough=0.2, emit=0.5)
    ZAPATO = kit.material("zapato_sacerdote", "#1E0507", rough=0.6)
    M = medidas()

    root = kit.empty("Sacerdote")
    for lado, x in (("R", -0.07), ("L", 0.07)):  # bajo la sotana solo asoman las puntas de los zapatos
        p = kit.empty(f"pierna_{lado}", loc=(x, 0, 0.20), parent=root)
        kit.cylinder(f"pierna_tela_{lado}", 0.045, 0.04, 0.15, ROJO_OSC, loc=(0, 0, -0.085), parent=p)
        kit.box(f"zapato_{lado}", (0.07, 0.13, 0.045), ZAPATO, bevel=0.018, loc=(0, -0.03, -0.177), parent=p)

    # --- Torso: sotana con botones, faja, esclavina con ribete, estola, rombo al pecho ---------------
    t = kit.empty("torso", loc=(0, 0, 0.20), parent=root)
    kit.cylinder("sotana", 0.158, 0.15, 0.22, ROJO, segments=12, loc=(0, 0.005, 0.11), parent=t)
    # la estola: dos bandas doradas que bajan del cuello a los lados de los botones y siguen por la sotana hasta las
    # rodillas (franjas del faldón: se mueven con él)
    estola = [(f"estola_baja_{s}", ORO, s * 0.2 - 0.075, s * 0.2 + 0.075, 0.0, 0.62) for s in (-1, 1)]
    fal, rig = kit.faldon(t, M, ROJO, nombre="sotana_faldon", pliegues=26, amplitud=0.012,
                          cadenas=FALDON_CADENAS, franjas=estola)
    for s in (-1, 1):
        kit.box(f"estola_alta_{s}", (0.05, 0.008, 0.22), ORO, loc=(s * 0.034, -0.158, 0.13), rot=(0, 0, 0),
                parent=t)
        # el rombo bordado en cada extremo de la estola, cosido a la tela (misma piel que el punto del faldón)
        ph, tt = s * 0.2, 0.56
        r = M["faldon_r"][0] + (M["faldon_r"][1] - M["faldon_r"][0]) * tt ** 1.2 + 0.012
        z = M["faldon_z"][0] + (M["faldon_z"][1] - M["faldon_z"][0]) * tt
        rombo = kit.prism(f"estola_rombo_{s}", [(0, 0.032), (0.022, 0), (0, -0.032), (-0.022, 0)], 0.006, ROJO,
                          loc=(r * math.sin(ph), 0.005 - r * math.cos(ph), z), rot=(0, 0, math.degrees(ph)),
                          parent=t)
        kit.piel(rombo, rig, [kit.faldon_peso(ph, tt, FALDON_CADENAS)] * len(rombo.data.vertices))
    for k in range(6):  # botones de la sotana, del cuello a la cintura
        kit.sphere(f"boton_{k}", 0.009, ORO, u=8, v=6, loc=(0, -0.158, 0.215 - 0.034 * k), parent=t)
    kit.cylinder("faja", 0.162, 0.162, 0.04, GRANATE, segments=24, loc=(0, 0.005, 0.015), parent=t)
    for k, (dz, largo) in enumerate(((0.0, 0.11), (0.01, 0.085))):  # dos caídas a su izquierda
        kit.box(f"faja_caida_{k}", (0.04, 0.012, largo), GRANATE, loc=(0.12 + 0.03 * k, -0.11, -largo / 2 + dz),
                rot=(0, 4 - 8 * k, 35), parent=t)
    # esclavina: capa corta en campana sobre los hombros, cerrada, con ribete de oro en el borde
    aros = [[(r * math.sin(a), 0.005 - r * 1.04 * math.cos(a), z)
             for a in [2 * math.pi * c / 44 for c in range(44)]]
            for r, z in ESCLAVINA]
    kit.anillo("esclavina", aros, 0.012, VINO, radial=True, parent=t)
    kit.anillo("esclavina_ribete", [[(x * 1.02, y * 1.02, z) for x, y, z in aros[-1]],
                                    [(x * 1.03, y * 1.03, z - 0.016) for x, y, z in aros[-1]]],
               0.014, ORO, radial=True, parent=t)
    # v2: segundo ribete de oro a media esclavina y rosario de cuentas colgado de la faja (a su izquierda)
    kit.anillo("esclavina_ribete_2", [[(x * 1.012, y * 1.012, z + 0.004) for x, y, z in aros[1]],
                                      [(x * 1.014, y * 1.014, z - 0.012) for x, y, z in aros[1]]],
               0.012, ORO, radial=True, parent=t)
    for k in range(12):
        a = math.radians(30 + 7 * k)
        kit.sphere(f"rosario_{k}", 0.0105, GRANATE if k % 3 else ORO, u=6, v=4,
                   loc=(0.158 * math.sin(a), 0.005 - 0.158 * math.cos(a), 0.015 - 0.012 * math.sin(k * 0.5)), parent=t)
    kit.cylinder("alzacuello", 0.105, 0.1, 0.05, ROJO, segments=20, loc=(0, 0.0, 0.282), parent=t)
    # el rombo del reino colgado al pecho de una cadena de oro
    cadena = [(0.075 * math.sin(a), -0.002 - 0.13 * math.cos(a) ** 0.5, 0.275 - 0.09 * math.cos(a) ** 2)
              for a in [math.radians(x) for x in range(-80, 81, 20)]]
    kit.tube("rombo_cadena", cadena, [0.004] * len(cadena), ORO, sides=8, parent=t)
    kit.prism("rombo_pecho", [(0, 0.05), (0.035, 0), (0, -0.05), (-0.035, 0)], 0.012, ORO,
              loc=(0, -0.178, 0.135), parent=t)
    kit.prism("rombo_pecho_gema", [(0, 0.022), (0.015, 0), (0, -0.022), (-0.015, 0)], 0.016, GEMA,
              loc=(0, -0.18, 0.135), parent=t)

    # --- Brazos: hombros, mangas acampanadas, puño dorado, guantes blancos y anillo -----------------
    for lado, s, rr in (("R", -1, (-10, 8, 0)), ("L", 1, (-10, -8, 0))):
        h = kit.empty(f"hombro_{lado}", loc=(0.155 * s, 0, 0.2), rot=rr, parent=t)
        # hombro pequeño: queda bajo la esclavina (uno grande asomaba por fuera como una bola)
        kit.sphere(f"hombro_tela_{lado}", 0.05, ROJO, u=10, v=7, loc=(0.0, 0, -0.005), scale=(1.0, 1, 0.9),
                   parent=h)
        if lado == "L":  # la del báculo, casi recta: con la boca acampanada la vara pasaba por dentro
            kit.manga(h, lado, ROJO, 0.05, 0.054, 0.15, -0.02, radio_min=0.044, pliegues=6, amplitud=0.005, puntos=24)
        else:
            kit.manga(h, lado, ROJO, 0.05, 0.088, 0.15, -0.02, radio_min=0.045, pliegues=10, amplitud=0.007, puntos=24)
        # v2: ribete de oro en la boca de la manga (a ras de la campana) y una pulsera sobre el guante
        r_boca = 0.054 if lado == "L" else 0.088
        for k2 in range(2):
            kit.cylinder(f"manga_ribete_{lado}{k2}", r_boca + 0.002, r_boca + 0.003, 0.012, ORO, segments=14,
                         face_front=False, loc=(0.02 * s, 0, -0.165 + 0.014 * k2), parent=h)
        m = kit.empty(f"mano_{lado}", loc=(0.02 * s, 0, -0.17), parent=h)
        kit.cylinder(f"puno_{lado}", 0.036, 0.036, 0.022, ORO, segments=10, loc=(0, 0, 0.035), parent=m)
        kit.box(f"guante_{lado}", (0.05, 0.05, 0.06), GUANTE, bevel=0.016, parent=m)
        if lado == "R":
            kit.cylinder("anillo", 0.028, 0.028, 0.01, ORO, segments=8, loc=(0, 0, -0.008), parent=m)
            kit.sphere("anillo_gema", 0.009, GEMA, u=5, v=3, loc=(0, -0.028, -0.008), parent=m)

    # --- Cabeza: rostro estándar, tiara calada hasta las cejas con ínfulas ---------------------------
    c = kit.empty("cabeza", loc=(0, 0, 0.22), parent=t)
    kit.cylinder("cuello", 0.05, 0.045, 0.06, PIEL, segments=8, loc=(0, 0, 0.03), parent=c)
    kit.rostro(c, M["cara_c"], M["cara_r"], CARA_S, PIEL, SOMBRA, ojos_baja=0.03)
    # la barbilla va pintada (v2) y las L de las cejas bajan 3 cm: con la tiara hasta las cejas solo se veían dos rendijas
    PERLA = kit.material("perla_sacerdote", "#EDE6D6", rough=0.3)
    _tiara(c, TERCIOPELO, ORO, GEMA, PERLA)
    _infulas(c, M, VINO, ORO)
    _baculo(ORO, GEMA)
    bpy.context.view_layer.update()
    return {n: bpy.data.objects[n] for n in pivotes() + rigs()}


def _tiara_r(h):
    """Radio de la tiara a la altura h sobre su borde (interpolado en TIARA_PERFIL)."""
    for (h0, r0), (h1, r1) in zip(TIARA_PERFIL, TIARA_PERFIL[1:]):
        if h <= h1:
            return r0 + (r1 - r0) * (h - h0) / (h1 - h0)
    return 0.0


def _tiara(c, mat, oro, gema, perla):
    """Tiara: cono de terciopelo granate con tres coronas de oro gruesas, cada una más estrecha, que sobresalen del
    cuerpo en escalones (la silueta de las tres coronas es lo que la hace reconocible), con florones altos, gemas y
    perlas, y un orbe con el rombo del reino arriba. Marco de la cabeza; centrada sobre el rostro."""
    import bmesh
    ox, oy = TIARA_OVALO
    cy = -0.005
    n = 40
    bm = bmesh.new()
    aros = []
    for h, r in TIARA_PERFIL[:-1]:
        aros.append([bm.verts.new((r * ox * math.sin(2 * math.pi * k / n), cy - r * oy * math.cos(2 * math.pi * k / n),
                                   TIARA_Z + h)) for k in range(n)])
    tapa = bm.verts.new((0, cy, TIARA_Z + TIARA_PERFIL[-1][0]))
    for a, b in zip(aros, aros[1:]):
        for k in range(n):
            bm.faces.new([a[k], a[(k + 1) % n], b[(k + 1) % n], b[k]])
    for k in range(n):
        bm.faces.new([aros[-1][k], aros[-1][(k + 1) % n], tapa])
    # por dentro, un poco más estrecha: el borde tiene grosor (se ve desde abajo)
    dentro = [bm.verts.new((v.co.x * 0.93, cy + (v.co.y - cy) * 0.93, v.co.z)) for v in aros[0]]
    for k in range(n):
        bm.faces.new([aros[0][(k + 1) % n], aros[0][k], dentro[k], dentro[(k + 1) % n]])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    kit._obj("tiara", bm, mat, parent=c)
    vuelta = [2 * math.pi * k / 40 for k in range(40)]
    for i, h in enumerate(CORONAS):
        alto = 0.05 - 0.006 * i
        r0, r1 = _tiara_r(h) + 0.018, _tiara_r(h + alto) + 0.016  # sobresale del cuerpo: escalón
        anillos = [[(rr * ox * math.sin(a), cy - rr * oy * math.cos(a), TIARA_Z + zz) for a in vuelta]
                   for rr, zz in ((r0, h), (r1, h + alto))]
        kit.anillo(f"tiara_corona_{i}", anillos, 0.012, oro, radial=True, parent=c)
        npuntas = 10 - 2 * i
        for k in range(npuntas):  # florones: puntas de flor de lis estilizada sobre el aro
            ph = 360 * (k + 0.5 * (i % 2)) / npuntas
            rr = r1 + 0.002
            piv = kit.empty(f"tiara_floron_{i}_{k}",
                            loc=(rr * ox * math.sin(math.radians(ph)), cy - rr * oy * math.cos(math.radians(ph)),
                                 TIARA_Z + h + alto - 0.006), rot=(0, 0, ph), parent=c)
            piv.rotation_euler.rotate_axis("X", math.radians(-14))
            alto_f = 0.055 - 0.008 * i
            kit.prism(f"tiara_floron_p_{i}_{k}", [(0, alto_f), (0.012, alto_f * 0.45), (0.02, alto_f * 0.3),
                                                 (0.009, 0.0), (-0.009, 0.0), (-0.02, alto_f * 0.3),
                                                 (-0.012, alto_f * 0.45)], 0.008, oro, parent=piv)
        for k in range(npuntas):  # en el aro, gemas rojas y perlas alternas
            ph = math.radians(360 * (k + 0.5) / npuntas + (180 / npuntas) * (i % 2))
            rr = (r0 + r1) / 2 + 0.003
            kit.sphere(f"tiara_gema_{i}_{k}", 0.0095 - 0.001 * i, gema if k % 2 == 0 else perla, u=6, v=4,
                       loc=(rr * ox * math.sin(ph), cy - rr * oy * math.cos(ph), TIARA_Z + h + alto / 2), parent=c)
    top = TIARA_Z + TIARA_PERFIL[-1][0]
    kit.sphere("tiara_orbe", 0.032, oro, u=8, v=6, loc=(0, cy, top + 0.02), parent=c)
    kit.prism("tiara_rombo", [(0, 0.075), (0.036, 0.037), (0, 0), (-0.036, 0.037)], 0.014, oro,
              loc=(0, cy, top + 0.044), parent=c)
    kit.prism("tiara_rombo_gema", [(0, 0.03), (0.015, 0.015), (0, 0), (-0.015, 0.015)], 0.018, gema,
              loc=(0, cy, top + 0.066), parent=c)


def _baculo(oro, gema):
    """Báculo: vara de oro con tres nudos y, arriba, el rombo del reino calado con una gema en el centro sobre un
    orbe. Lo que hace reconocible al pontífice a la distancia de la cámara. Cuelga del pivote «baston» de la mano
    izquierda: animaciones_v3 lo orienta en cada clave (MEDIDAS["bast_reposo"])."""
    from mathutils import Matrix, Vector
    b = kit.empty("baston", parent=bpy.data.objects["mano_L"])
    # orientado en el marco del torso, como en los clips (animaciones_v3: BAST_REPOSO), y no en el de la mano
    bpy.context.view_layer.update()
    z = Vector(BACULO_DIR).normalized()
    y = Vector((0, -1, 0))
    y = (y - y.dot(z) * z).normalized()
    giro = bpy.data.objects["torso"].matrix_world.to_3x3() @ Matrix((y.cross(z), y, z)).transposed()
    b.matrix_world = Matrix.Translation(b.matrix_world.translation) @ giro.to_4x4()
    x, (z0, z1) = BACULO_X, BACULO_Z
    kit.cylinder("baston_vara", 0.011, 0.011, z1 - z0, oro, segments=6, face_front=False,
                 loc=(x, 0, (z0 + z1) / 2), parent=b)
    kit.cylinder("baston_contera", 0.015, 0.006, 0.03, oro, segments=6, face_front=False, loc=(x, 0, z0 - 0.012),
                 parent=b)
    for k, z in enumerate((0.05, 0.42, z1 - 0.06)):  # nudos (el primero, junto a la mano)
        kit.sphere(f"baston_nudo_{k}", 0.019, oro, u=10, v=8, scale=(1, 1, 0.7), loc=(x, 0, z), parent=b)
    for k, z in enumerate((0.2, 0.3, 0.55, 0.65, z1 - 0.12)):  # v2: anillos de oro en la vara
        kit.cylinder(f"baston_anillo_{k}", 0.016, 0.016, 0.014, oro, segments=10, face_front=False, loc=(x, 0, z),
                     parent=b)
    kit.sphere("baston_orbe", 0.03, oro, u=8, v=6, loc=(x, 0, z1 + 0.02), parent=b)
    # el rombo: marco calado de oro en el plano del frente (local x–z), con gema roja en el centro
    alto, ancho, zc = 0.085, 0.06, z1 + 0.05 + 0.085
    marco = [(x, 0, zc - alto), (x + ancho, 0, zc), (x, 0, zc + alto), (x - ancho, 0, zc), (x, 0, zc - alto)]
    kit.tube("baston_rombo", marco, [0.012] * len(marco), oro, sides=5, parent=b)
    kit.sphere("baston_rombo_gema", 0.024, gema, u=6, v=4, scale=(1, 0.6, 1.3), loc=(x, 0, zc), parent=b)
    for dx, dz in ((0, alto + 0.022), (ancho + 0.02, 0), (-ancho - 0.02, 0)):  # remates en las puntas
        kit.sphere(f"baston_perla_{dx:+.2f}_{dz:.2f}", 0.012, oro, u=5, v=3, loc=(x + dx, 0, zc + dz), parent=b)


ESCLAVINA = ((0.125, 0.27), (0.185, 0.24), (0.232, 0.19), (0.258, 0.13))  # (radio, altura) en el marco del torso


def _radio_esclavina(z):
    """Radio de la esclavina a la altura z del torso (0 por debajo de su borde)."""
    for (r0, z0), (r1, z1) in zip(ESCLAVINA, ESCLAVINA[1:]):
        if z1 <= z <= z0:
            return r0 + (r1 - r0) * (z0 - z) / (z0 - z1)
    return ESCLAVINA[0][0] if z > ESCLAVINA[0][1] else 0.0


def _infulas(c, M, mat, oro):
    """Las dos ínfulas: cintas de marfil con flecos de oro que cuelgan del borde de atrás de la tiara, por la nuca,
    hasta media espalda. 2 cadenas de 3 huesos (rig_infulas, huesos infula<k>_<i>): el primero, firme (pegado a la
    cabeza); los otros, blandos."""
    from mathutils import Vector
    C, R = M["cara_c"], M["cara_r"]
    sx, sy, sz = CARA_S
    cad, piezas = {}, []
    for k, s in enumerate((-1, 1)):
        x = s * 0.055
        # bajan por fuera de la nuca (por debajo del centro de la cabeza, rectas: si siguieran el elipsoide se
        # meterían bajo la cabeza) y se apoyan en la esclavina, por fuera de su perfil (ESCLAVINA, marco del torso)
        zz = (TIARA_Z + 0.005 - C[2]) / sz
        y_nuca = C[1] + math.sqrt(max(R * R - zz * zz - (x / sx) ** 2, 1e-6)) * sy + 0.03
        eje = [Vector((x, y_nuca, z)) for z in (TIARA_Z + 0.005, 0.15, 0.08)]
        for z in (0.03, -0.04, -0.085):  # sobre la esclavina, hasta su borde (la cabeza está 0,22 m por encima del torso)
            eje.append(Vector((x * 1.1, max(y_nuca, _radio_esclavina(z + 0.22) + 0.02), z)))
        ancho = 0.05
        filas = [[(p.x - ancho / 2, p.y, p.z), (p.x, p.y + 0.002, p.z), (p.x + ancho / 2, p.y, p.z)]
                 for p in reversed(eje)]  # de abajo arriba
        cinta = kit.band(f"infula_{k}", filas, 0.006, mat, parent=c)
        piezas.append((cinta, len(filas), 3, k))
        flecos = kit.box(f"infula_fleco_{k}", (ancho, 0.01, 0.03), oro, loc=(eje[-1].x, eje[-1].y, eje[-1].z - 0.012),
                         parent=c)
        piezas.append((flecos, None, None, k))
        cad[f"infula{k}"] = [tuple(eje[0]), tuple(eje[2]), tuple(eje[4]), tuple(eje[5] + Vector((0, 0.008, -0.03)))]
    rig, _ = kit.armadura("rig_infulas", cad, parent=c)
    # pesos: largo acumulado a lo largo del eje → posición en la cadena (0..3)
    for ob, filas, cols, k in piezas:
        pts = cad[f"infula{k}"]
        segs = [(Vector(a), Vector(b)) for a, b in zip(pts, pts[1:])]
        pesos = []
        for v in ob.data.vertices:
            p = ob.matrix_basis @ v.co
            mejor = (1e9, 0.0)
            for i, (a, b) in enumerate(segs):
                ab = b - a
                u = min(max((p - a).dot(ab) / ab.length_squared, 0.0), 1.0)
                d = (a + ab * u - p).length
                if d < mejor[0]:
                    mejor = (d, i + u)
            pesos.append({f"infula{k}_{i}": w for i, w in kit.tienda(mejor[1], 3).items()})
        kit.piel(ob, rig, pesos)


if __name__ == "__main__":
    piv = construir()
    print("TRIANGULOS sacerdote", kit.tri_count(piv["Sacerdote"]))
    PREVIEWS.mkdir(parents=True, exist_ok=True)
    SUELO = kit.material("suelo", "#5E6857", rough=0.95)
    kit.cylinder("suelo", 0.9, 0.9, 0.04, SUELO, segments=16, face_front=False, loc=(0, 0, -0.02))
    kit.setup_preview(res=640, samples=24, sun=3.8, ambient=1.0)
    for sufijo, az, el, ortho, obj in [("frente", 270, 10, 1.45, (0, 0, 0.52)),
                                       ("juego", 225, 35, 1.55, (0, 0, 0.5)),
                                       ("cara", 270, 4, 0.9, (0, -0.1, 0.66)),
                                       ("espalda", 90, 14, 1.45, (0, 0, 0.52))]:
        cam = kit.camera(f"cam_{sufijo}", az, el, target=obj, ortho=ortho)
        kit.render(cam, str(PREVIEWS / f"sacerdote_{sufijo}.png"))
    print("RENDER OK")
