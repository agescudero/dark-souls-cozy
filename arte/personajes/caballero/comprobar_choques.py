"""Comprueba, fotograma a fotograma, que el escudo y la espada no atraviesan la cabeza ni el cuerpo.

Uso: python comprobar_choques.py defender [otra_animacion ...]
     blender --background --python comprobar_choques.py -- defender
"""
import os
import sys
from pathlib import Path

AQUI = Path(__file__).resolve().parent
PROYECTO = AQUI.parents[2]  # carpeta Gaming_Develop
sys.path[:0] = [str(AQUI), str(PROYECTO / "arte" / "kit")]
import bpy  # noqa: E402
from mathutils import Vector  # noqa: E402

import animaciones_v3 as A  # noqa: E402

E = 1.25
CONTORNO = [(x * E, z * E) for x, z in [(-0.18, 0.18), (0.18, 0.18), (0.18, 0.03), (0.15, -0.10),
                                        (0.085, -0.19), (0.0, -0.24), (-0.085, -0.19),
                                        (-0.15, -0.10), (-0.18, 0.03)]]
GROSOR = 0.034 / 2


def dentro(x, z, poly):
    c = False
    j = len(poly) - 1
    for i in range(len(poly)):
        xi, zi = poly[i]
        xj, zj = poly[j]
        if (zi > z) != (zj > z) and x < (xj - xi) * (z - zi) / (zj - zi + 1e-12) + xi:
            c = not c
        j = i
    return c


def vertices_mundo(objs):
    """Vértices en el mundo; las mallas con esqueleto (ala, capa…), ya deformadas por sus huesos."""
    out = []
    for o in objs:
        mw = o.matrix_world
        if o.modifiers:
            ev = o.evaluated_get(bpy.context.evaluated_depsgraph_get())
            m = ev.to_mesh()
            out += [mw @ v.co for v in m.vertices]
            ev.to_mesh_clear()
        else:
            out += [mw @ v.co for v in o.data.vertices]
    return out


cabeza_mallas = [o for o in A.P[A.C].children_recursive
                 if o.type == "MESH" and not o.name.startswith(("penacho", "mechon", "mago_"))]
cuerpo_mallas = [o for o in A.P[A.T].children_recursive
                 if o.type == "MESH" and o not in A.P[A.MR].children_recursive
                 and o not in A.P[A.ML].children_recursive and o.name != "capa_tela"
                 and not o.name.startswith("funda_")]  # armas a la espalda: se miden aparte
escudo = bpy.data.objects.get("escudo_borde")
# Capa (malla con esqueleto, ya deformada) frente al escudo: cuenta lo que un vértice de la capa se mete dentro del
# escudo (prisma cerrado). Hace falta desde la estocada en carrera, con el escudo hacia atrás (tarea correr).
capa_tela = bpy.data.objects.get("capa_tela")
# Hechicero: bastón y guantes frente al rostro y al sombrero (ver hechicero_v1.py), y bastón frente al suelo
import hechicero_v1  # noqa: E402
H = A.HECH if A.HECH is not None else hechicero_v1  # v2 en el protagonista, v1 en mago_enemigo
mago_piezas = [] if "mago_ala" not in bpy.data.objects else [o for o in bpy.data.objects if o.type == "MESH" and (o.name.startswith("baston_")
               or o.name.startswith("mago_guante") or o.name.startswith("mago_manga"))]
baston_piezas = [o for o in mago_piezas if o.name.startswith("baston_")]
sombrero_piezas = [o for o in bpy.data.objects if o.name in ("mago_ala", "mago_copa")]


def holgura_sombrero(q):
    """Distancia con signo de un punto (en el marco de la cabeza) a rostro ∪ ala ∪ copa del sombrero."""
    import math
    d_cara = (q - Vector(H.CARA_C)).length - H.CARA_R
    # Ala caída en su forma de reposo (marco del pivote «sombrero», en (0, 0,01, ALA_Z) de la cabeza)
    s = q - Vector((0.0, 0.01, H.ALA_Z))
    radial = math.hypot(s.x, s.y)
    phi = math.atan2(s.x, -s.y)
    ro = H.ala_radio(phi)
    t = min(max((radial - H.ALA_RI) / (ro - H.ALA_RI), 0.0), 1.0)
    zs = H.ala_punto(phi, t)[2] - H.ALA_GROSOR / 2
    dz = abs(s.z - zs) - H.ALA_GROSOR / 2
    dr = radial - ro
    d_ala = math.hypot(max(dr, 0), max(dz, 0)) if (dr > 0 or dz > 0) else max(dr, dz)
    d_copa = 1e9
    alto = getattr(H, "COPA_ALTO", 0.35 * H.ESCALA_COPA)
    base = getattr(H, "COPA_BASE", 0.2 * H.ESCALA_COPA)
    if 0 <= s.z <= alto:  # copa como cono recto (más gruesa que la real, se curva hacia atrás)
        d_copa = radial - base * (1 - s.z / alto)
    return min(d_cara, d_ala, d_copa)


hoja = bpy.data.objects.get("hoja")
# Arquero: arco y flecha frente a la calavera (esfera de 0,215 m en (0, 0,03, 0,27) del pivote cabeza)
arco = [bpy.data.objects[n] for n in ("arco", "arco_cuerda", "flecha_asta", "flecha_punta") if n in bpy.data.objects]
torso_caja = bpy.data.objects.get("coraza")
# Personajes sin armas (aldeanos, esqueleto mago): manos frente a las mallas reales de la cabeza y el tronco
# (distancia con signo a su superficie: negativo = la mano se mete dentro).
sin_armas = A.PERSONAJE.startswith(("aldeano", "esqueleto_mago", "rey", "reina")) or A.TELA_SI
manos = [o for o in A.P[A.MR].children_recursive + A.P[A.ML].children_recursive if o.type == "MESH"]
brazos = set(A.P["hombro_R"].children_recursive + A.P["hombro_L"].children_recursive) if sin_armas else set()
tronco = [o for o in A.P[A.T].children_recursive if o.type == "MESH" and o not in brazos
          and not o.name.startswith(("capa", "mago_capa", "pelo_tiras", "infula"))] if sin_armas else []  # telas y pelo blandos


# Realeza (tarea mejora-realeza): la tela del faldón no deja pasar las piernas (ni los zapatos) y las mangas no se
# meten en las manos. Los pies SÍ pueden asomar por debajo del bajo: eso no cuenta.
realeza = A.TELA_SI  # la realeza y la corte (tarea sacerdote-curandero-oscuro)
faldas = [o for o in A.P[A.T].children_recursive if o.type == "MESH" and "aros" in o.keys()] if realeza else []
piernas = [o for lado in ("R", "L") for o in A.P[f"pierna_{lado}"].children_recursive
           if o.type == "MESH"] if realeza else []
mangas_tela = [bpy.data.objects[n] for n in ("manga_R", "manga_L") if n in bpy.data.objects] if realeza else []

# Hechicero oscuro (tarea sacerdote-curandero-oscuro): el bastón no cuenta como mano; se mide frente a la capucha
# (elipsoide de radio CAPUCHA_R) y frente al suelo, y el bajo de la túnica (ya deformada) frente al suelo: flota.
oscuro = A.PERSONAJE == "hechicero_oscuro"
if oscuro:
    import hechicero_oscuro_v1 as HO  # noqa: E402
    baston_osc = [o for o in A.P["baston"].children_recursive if o.type == "MESH"]
    manos = [o for o in manos if o not in baston_osc]
    tunica_osc = [bpy.data.objects["tunica"]]


# Capitán (tarea capitan): los abalorios (laurel, charreteras, banda, medallas, broches, cordón, borlas) frente a las
# armas, las charreteras frente a la cabeza, el cordón frente a la hombrera izquierda y todo frente al suelo. Mallas
# reales, en las dos direcciones (vértices de unas dentro de las otras). Solo cuenta lo que añade el capitán: el
# caballero ya tiene cruces ocultos que nunca se midieron (el pomo se hunde ~2 cm en la coraza, las hombreras
# 3,5–5,7 cm en la gola y el cráneo, y en caer_bocabajo el cuerpo entra ~7 cm en el suelo). Por eso:
#  - abalorios–armas: lo que un abalorio se hunde en un arma MÁS de lo que esa arma ya se hunde en el cuerpo del
#    caballero (coraza, peto, faldón...) en ese fotograma;
#  - charreteras–cabeza: se da lo que la charretera se hunde MÁS que su hombrera en ese fotograma (exceso);
#  - abalorios–suelo: lo que un abalorio baja MÁS que el cuerpo del caballero en ese fotograma.
capitan = A.PERSONAJE == "capitan"
if capitan:
    import importlib  # noqa: E402
    CAP = importlib.import_module("capitan_v1" if os.environ.get("ARTE_V1") else "capitan_v2")
    abalorios = CAP.piezas_nuevas()
    armas = [o for o in A.P[A.MR].children_recursive + A.P[A.ML].children_recursive if o.type == "MESH"]
    charreteras = [o for o in abalorios if o.name.startswith("charretera_")]
    cordon = [bpy.data.objects["cordon"]]
    hombrera_l = [bpy.data.objects["hombrera_L"]]  # el cordón cuelga del broche izquierdo
    hombreras = [bpy.data.objects["hombrera_R"], bpy.data.objects["hombrera_L"]]
    cuerpo_caballero = [o for o in A.P[A.T].children_recursive if o.type == "MESH" and o not in armas
                        and o not in abalorios and not o.name.startswith(("capa", "penacho", "mechon"))]
    cuerpo_tapa = [bpy.data.objects[n] for n in ("coraza", "peto", "peto_ribete", "cinturon", "hebilla", "faldon",
                                                 "faldon_ribete", "gola", "gola_ribete")]


# Túnica v2 (tarea mago-v2): capa, faldón con abertura, cuello alto, caída del cinturón y colgante.
v2 = "mago_capa_tela" in bpy.data.objects
if v2:
    _O = bpy.data.objects
    capa_v2 = [_O["mago_capa_tela"], _O["mago_capa_forro"]]
    faldon_v2 = _O["mago_faldon"]
    brazos_v2 = [o for o in _O if o.type == "MESH" and o.name.startswith(("mago_manga", "mago_guante", "mago_hombro"))]
    cuerpo_v2 = [_O[n] for n in ("mago_tunica", "mago_cinturon", "mago_zurron", "mago_cara")]
    piernas_v2 = [o for o in _O if o.type == "MESH" and o.name.startswith(("mago_pantalon", "mago_bota"))]
    cuello_v2 = [_O["mago_cuello"]]
    ala_v2 = [_O["mago_ala"]]
    colgantes_v2 = [o for o in _O if o.type == "MESH" and o.name.startswith(("mago_caida", "mago_colgante"))]
    baston_v2 = [o for o in _O if o.type == "MESH" and o.name.startswith("baston_")]


def arbol_deformado(objs):
    """Como arbol_mundo, pero con las mallas ya deformadas por sus huesos."""
    from mathutils.bvhtree import BVHTree
    arboles = []
    dg = bpy.context.evaluated_depsgraph_get()
    for o in objs:
        ev = o.evaluated_get(dg)
        m = ev.to_mesh()
        mw = o.matrix_world
        arboles.append((o.name, BVHTree.FromPolygons([mw @ v.co for v in m.vertices],
                                                     [tuple(p.vertices) for p in m.polygons])))
        ev.to_mesh_clear()
    return arboles


def peor_contra(origen, arboles):
    peor = (1e9, "-")
    for o in origen:
        for p in vertices_mundo([o]):
            h, contra = holgura_mallas(p, arboles)
            if h < peor[0]:
                peor = (h, f"{o.name}→{contra}")
    return peor


def holgura_faldon_abierto(puntos):
    """Tela–piernas con el faldón de la v2: lo que le falta a un punto de pierna o bota para salir por la tela (radio
    de la cara de dentro del faldón deformado en su dirección, menos el del punto; marco del torso). No cuentan los
    puntos por debajo del bajo o por encima de la cintura (el pie que asoma), ni los que caen en la abertura."""
    import math
    Mi = A.P[A.T].matrix_world.inverted()
    vs = vertices_mundo([faldon_v2])
    C, R = faldon_v2["cols"], faldon_v2["filas"]
    filas = []  # de abajo arriba: (z media, [(phi, radio)] de los vértices de dentro)
    for r in range(R):
        fila = []
        for c in range(C):
            q = Mi @ vs[R * C + r * C + c]
            fila.append((math.atan2(q.x, -(q.y - 0.005)) % (2 * math.pi), math.hypot(q.x, q.y - 0.005), q.z))
        filas.append((sum(z for _, _, z in fila) / C, [(ph, rr) for ph, rr, _ in fila]))

    def radio_en(fila, phi):
        for (p0, r0), (p1, r1) in zip(fila, fila[1:]):
            if p0 <= phi <= p1:
                return r0 + (r1 - r0) * (phi - p0) / max(p1 - p0, 1e-9)
        return None  # en la abertura (entre el último punto y el primero)
    peor = (1e9, "-")
    for p, quien in puntos:
        q = Mi @ p
        phi = math.atan2(q.x, -(q.y - 0.005)) % (2 * math.pi)
        for (za, fa), (zb, fb) in zip(filas, filas[1:]):
            if za <= q.z <= zb:
                ra, rb = radio_en(fa, phi), radio_en(fb, phi)
                if ra is None or rb is None:
                    break
                t = (q.z - za) / max(zb - za, 1e-9)
                h = ra + (rb - ra) * t - math.hypot(q.x, q.y - 0.005)
                if h < peor[0]:
                    peor = (h, f"{quien} a z={q.z * 100:.0f} cm del torso, {math.degrees(phi):.0f}°")
                break
    return peor


def cruce(a, b):
    """Peor holgura entre dos grupos de mallas rígidas: vértices de a frente a b y de b frente a a."""
    peor = (1e9, "-")
    for origen, destino in ((a, b), (b, a)):
        arboles = arbol_mundo(destino)
        for o in origen:
            for p in vertices_mundo([o]):
                h, contra = holgura_mallas(p, arboles)
                if h < peor[0]:
                    peor = (h, f"{o.name}↔{contra}")
    return peor


def holgura_falda(falda, puntos):
    """Distancia (con signo) de unos puntos de las piernas a la cara interior de la falda deformada, medida en
    horizontal desde su eje (marco del torso). Negativo = la pierna sale atravesando la tela. Los puntos por encima
    de la cintura o por debajo del bajo (el pie que asoma) no cuentan."""
    import math
    Mi = A.P[A.T].matrix_world.inverted()
    vs = vertices_mundo([falda])
    n, R = falda["puntos"], falda["aros"]
    perfil = [[Mi @ vs[(r * n + c) * 2 + 1] for r in range(R)] for c in range(n)]  # vértices de la cara de dentro
    peor = (1e9, "-")
    for p, quien in puntos:
        q = Mi @ p
        phi = math.atan2(q.x, -(q.y - 0.005)) % (2 * math.pi)
        u = phi / (2 * math.pi) * n
        c0, f = int(u) % n, u - int(u)
        radios = []
        for c in (c0, (c0 + 1) % n):
            col = perfil[c]
            for r in range(R - 1):
                a, b = col[r], col[r + 1]
                if (a.z - q.z) * (b.z - q.z) <= 0 and a.z != b.z:
                    t = (a.z - q.z) / (a.z - b.z)
                    ra, rb = math.hypot(a.x, a.y - 0.005), math.hypot(b.x, b.y - 0.005)
                    radios.append(ra + (rb - ra) * t)
                    break
        if len(radios) < 2:
            continue
        h = radios[0] * (1 - f) + radios[1] * f - math.hypot(q.x, q.y - 0.005)
        if h < peor[0]:
            peor = (h, f"{quien} a z={q.z * 100:.0f} cm del torso, {math.degrees(phi):.0f}°")
    return peor


def arbol_mundo(objs):
    """BVH en coordenadas de mundo de unas mallas (cada una por separado, para saber cuál se toca)."""
    from mathutils.bvhtree import BVHTree
    arboles = []
    for o in objs:
        mw = o.matrix_world
        verts = [mw @ v.co for v in o.data.vertices]
        arboles.append((o.name, BVHTree.FromPolygons(verts, [tuple(p.vertices) for p in o.data.polygons])))
    return arboles


_RAYOS = [Vector((0.31, 0.17, 0.93)).normalized(), Vector((-0.57, 0.71, -0.41)).normalized()]


def _dentro(p, a):
    """Paridad de cortes de un rayo (impar = dentro de la malla cerrada). Dos rayos que deben coincidir: uno solo
    se equivoca si roza una arista."""
    for rayo in _RAYOS:
        cortes, o = 0, p.copy()
        for _ in range(16):
            loc, _n, _i, _d = a.ray_cast(o, rayo)
            if loc is None:
                break
            cortes += 1
            o = loc + rayo * 1e-4
        if cortes % 2 == 0:
            return False
    return True


def holgura_mallas(p, arboles):
    """Distancia con signo de un punto a la malla más cercana (negativo = dentro)."""
    mejor = (1e9, "-")
    for nombre, a in arboles:
        loc, _n, _i, dist = a.find_nearest(p)
        if loc is not None:
            mejor = min(mejor, (-dist if dist < 0.1 and _dentro(p, a) else dist, nombre))
    return mejor

# --- Armas guardadas a la espalda (tarea guardar-armas; fundas.py) ---------------------------------------------------
# Las copias de la espalda solo se ven con las armas guardadas: en sacar antes del cambio, en guardar después, en los
# clips «_libre» siempre, y en las acciones rápidas que se hacen con ellas guardadas (voltereta, salto, golpe), donde
# el cruce con la capa se acepta (solo se informa). Se miden con la coraza (espada y escudo) y con la túnica (bastón,
# todo el grupo desplazado FUNDAS_TUNICA), contra la capa deformada, la cabeza, el cuerpo, las piernas y el suelo.
FUNDAS = bpy.data.objects.get("fundas")
RAPIDAS_CON_FUNDAS = ("rodar", "saltar", "recibir_dano")


def fotogramas_con_fundas(nombre, n):
    if nombre == "sacar":
        return range(1, A.CAMBIO_SACAR)
    if nombre == "guardar":
        return range(A.CAMBIO_GUARDAR, n + 1)
    if nombre.endswith("_libre") or nombre in RAPIDAS_CON_FUNDAS or nombre in A.CLIPS_MEMORIAL:
        return range(1, n + 1)
    return range(0)


def medir_memorial(nombre, n):
    """Clips del memorial (tarea mecanica-memorial), de rodillas y con las armas a la espalda: manos (guanteletes)
    frente a la cabeza y al suelo, y lo que el cuerpo rígido baja por debajo del suelo (piernas plegadas, escarpes),
    con la coraza; con la túnica, también sus piernas. Devuelve la peor holgura (m) de las que deben ser ≥ 0 (el cuerpo
    puede apoyar a ras: −1 cm de margen)."""
    if nombre not in A.CLIPS_MEMORIAL + A.CLIPS_DESPERTAR:
        return None
    O = bpy.data.objects
    guantes = [O[f"guantelete_{lado}"] for lado in ("R", "L")]
    rigido = [o for o in A.P[A.RAIZ].children_recursive if o.type == "MESH" and not o.modifiers
              and not o.name.startswith(("funda_", "baston_")) and o not in A.P[A.MR].children_recursive
              and o not in A.P[A.ML].children_recursive and o.name not in ("capa_tela",)]
    peor = {}

    def anota(k, h, f, que=""):
        if h < peor.get(k, (1e9,))[0]:
            peor[k] = (h, f, que)
    for f in range(1, n + 1):
        A.sc.frame_set(f)
        bpy.context.view_layer.update()
        h, q = peor_contra(guantes, arbol_mundo(cabeza_mallas))
        anota("manos–cabeza", h, f, q)
        anota("manos–suelo", min(p.z for p in vertices_mundo(guantes)), f)
        zs = [(min((o.matrix_world @ v.co).z for v in o.data.vertices), o.name) for o in rigido]
        z, que = min(zs)
        anota("cuerpo–suelo (+1 cm de margen)", z + 0.01, f, que)
    print(f"{nombre}: [memorial] " + "; ".join(
        f"{k} = {h * 100:.1f} cm (fotograma {f}{', ' + q if q else ''})" for k, (h, f, q) in peor.items()))
    return min(h for h, _f, _q in peor.values())


def _mallas(objs):
    return [o for o in objs if o.type == "MESH"]


def medir_fundas(nombre, n):
    """Holguras de las armas de la espalda; devuelve la peor (en m) de las que deben ser ≥ 0."""
    import fundas as FU
    fs = list(fotogramas_con_fundas(nombre, n))
    if FUNDAS is None or not fs:
        return None
    O = bpy.data.objects
    copias_coraza = _mallas(O["funda_espada"].children) + _mallas(O["funda_escudo"].children)
    copias_tunica = _mallas(O["funda_baston"].children)
    piernas_k = [o for lado in ("R", "L") for o in _mallas(A.P[f"pierna_{lado}"].children_recursive)
                 if not o.name.startswith("mago_")]
    piernas_m = [o for lado in ("R", "L") for o in _mallas(A.P[f"pierna_{lado}"].children_recursive)
                 if o.name.startswith("mago_")]
    cuerpo_k = [o for o in cuerpo_mallas if not o.name.startswith("mago_")]
    cuerpo_m = [o for o in _mallas(A.P[A.T].children_recursive) if o.name.startswith("mago_")
                and not o.name.startswith(("mago_capa", "mago_manga", "mago_guante", "mago_hombro"))
                and o not in A.P[A.C].children_recursive]
    cabeza_k = [o for o in cabeza_mallas]
    capas_m = [o for o in O if o.type == "MESH" and o.name.startswith("mago_capa")]
    ala = [o for o in (O.get("mago_ala"), O.get("mago_copa")) if o]
    peor = {}

    def anota(k, h, f, que):
        if h < peor.get(k, (1e9,))[0]:
            peor[k] = (h, f, que)
    for tunica in (False, True):
        FUNDAS.location = FU.FUNDAS_TUNICA if tunica else Vector()
        copias = copias_tunica if tunica else copias_coraza
        v = "túnica" if tunica else "coraza"
        for f in fs:
            A.sc.frame_set(f)
            bpy.context.view_layer.update()
            capa = capas_m if tunica else [capa_tela]
            h, que = peor_contra(copias, arbol_deformado(capa))
            anota(f"{v}: armas–capa", h, f, que)
            h, que = peor_contra(copias, arbol_mundo(cuerpo_m if tunica else cuerpo_k))
            anota(f"{v}: armas–cuerpo", h, f, que)
            h, que = peor_contra(copias, arbol_mundo(piernas_m if tunica else piernas_k))
            anota(f"{v}: armas–piernas", h, f, que)
            cab = arbol_deformado(ala) + arbol_mundo([O["mago_cara"]]) if tunica else arbol_mundo(cabeza_k)
            h, que = peor_contra(copias, cab)
            anota(f"{v}: armas–cabeza/sombrero", h, f, que)
            anota(f"{v}: armas–suelo", min(p.z for p in vertices_mundo(copias)), f, "")
    FUNDAS.location = Vector()
    aceptado = nombre in RAPIDAS_CON_FUNDAS
    print(f"{nombre}: [fundas{' (acción rápida: el cruce con la capa se acepta)' if aceptado else ''}] " + "; ".join(
        f"{k} = {h * 100:.1f} cm (fotograma {f}{', ' + q if q else ''})" for k, (h, f, q) in peor.items()))
    return min(h for k, (h, _f, _q) in peor.items() if not (aceptado and k.endswith("capa")))


def medir_negro(nombre, n):
    """Mago negro (tarea diseno-mago-negro): mallas ya deformadas. En la derrota el cuerpo solo se mide hasta que el
    sombrero se lo traga (F_TRAGA) y el bastón hasta que se suelta; después, solo el sombrero contra el suelo."""
    import clips_mago_negro as CL
    O = [o for o in A.P[A.RAIZ].children_recursive if o.type == "MESH"]

    def de(*pref, sin=()):
        return [o for o in O if o.name.startswith(pref) and not o.name.startswith(tuple(sin) or "\0")]
    manos_n = {s: de(f"negro_palma_{s}", f"negro_dedo_{s}", f"negro_pulgar_{s}") for s in "RL"}
    cabeza, sombrero = de("negro_cara", "negro_ojo"), de("negro_ala", "negro_copa", "negro_cinta")
    tronco_n = de("negro_cuerpo", "negro_bufanda_alta", "negro_bufanda_baja", "negro_cinturon")
    vara, farol, libro = de("negro_baston"), de("negro_farol"), de("negro_grimorio")
    tela, botas = de("negro_tunica", "negro_forro"), de("negro_bota", "negro_puntera", "negro_cana", "negro_pantalon")
    andando = nombre in CL.ANDANDO
    peor = {}

    def anota(k, h, f, donde=""):
        if h < peor.get(k, (1e9,))[0]:
            peor[k] = (h, f, donde)
    for f in range(1, n + 1):
        A.sc.frame_set(f)
        bpy.context.view_layer.update()
        if nombre == "derrota" and f > CL.F_TRAGA:
            if f > CL.F_CAE:
                anota("sombrero–suelo", min(p.z for p in vertices_mundo(sombrero)), f)
            continue
        arb_cab = arbol_deformado(cabeza + sombrero)
        anota("manos–cara/sombrero", *(lambda r: (r[0], f, r[1]))(peor_contra(manos_n["R"] + manos_n["L"], arb_cab)))
        anota("manos–tronco", *(lambda r: (r[0], f, r[1]))(peor_contra(manos_n["R"] + manos_n["L"], arbol_deformado(tronco_n))))
        anota("mano izq.–farolillo", *(lambda r: (r[0], f, r[1]))(peor_contra(manos_n["L"], arbol_deformado(farol))))
        anota("mano der.–grimorio", *(lambda r: (r[0], f, r[1]))(peor_contra(manos_n["R"], arbol_deformado(libro))))
        if nombre != "derrota" or f < CL.IMPACTOS[3]:
            anota("bastón–cara/sombrero", *(lambda r: (r[0], f, r[1]))(peor_contra(vara, arb_cab)))
            anota("bastón–grimorio", *(lambda r: (r[0], f, r[1]))(peor_contra(vara, arbol_deformado(libro))))
            anota("bastón–suelo", min(p.z for p in vertices_mundo(vara)), f)
        anota("túnica–suelo", min(p.z for p in vertices_mundo(tela)), f)
        anota("farolillo–suelo", min(p.z for p in vertices_mundo(farol)), f)
        if andando:
            anota("botas–suelo", min(p.z for p in vertices_mundo(botas)), f)
            h, donde = holgura_falda(bpy.data.objects["negro_tunica"],
                                     [(p, o.name) for o in botas for p in vertices_mundo([o])])
            anota("tela–piernas", h, f, donde)
    print(f"{nombre}: [mago negro] " + "; ".join(
        f"{k} = {h * 100:.1f} cm (fotograma {f}{', ' + q if q else ''})" for k, (h, f, q) in peor.items()))


def medir_rume(nombre, n):
    """Los Rumes (tarea diseno-rumes): mallas ya deformadas. Su ropa son placas abiertas (sin reverso), así que el tronco no
    se mide contra la malla sino contra la superficie de la que salen (Ropa.punto) y, bajo la cintura, contra el faldón
    deformado. Como sus ropas van pegadas a esa superficie, se descuenta ROPA (lo que sobresale la capa de fuera)."""
    import math

    import rume_v1 as RU
    O = [o for o in A.P[A.RAIZ].children_recursive if o.type == "MESH"]
    variante = RU._clave(A.PERSONAJE)
    v = RU.VARIANTES[variante]
    ropa, capa = RU.Ropa(v, None), {"tunica_larga": 0.012, "vestido": 0.012, "tunica_corta": 0.016}[v["ropa"]]

    def de(*pref):
        return [o for o in O if o.name.startswith(pref)]
    manos_r, vara = de("palma_", "dedo_", "pulgar_"), de("cayado_")
    punos, cara = de("puno_"), de("cara", "nariz", "oreja", "ceja", "bigote")
    cara = [o for o in cara if not o.name.startswith("oreja_hueco")]
    barba = [o for o in de("barba_", "trenza_") if "seta" not in o.name]
    falda = bpy.data.objects["tunica_faldon"]
    bajos, botas = de("tunica_faldon", "tunica_bajo", "sobre_falda", "sobre_bajo", "estola_"), de("bota", "pantalon")
    orejas = [o for o in de("oreja") if not o.name.startswith("oreja_hueco")]
    hombros = de("hombrera_", "hombro_seta")
    peor = {}

    def anota(k, r, f):
        if r[0] < peor.get(k, (1e9,))[0]:
            peor[k] = (r[0], f, r[1])

    def contra_ropa(objs):
        """Lo que le falta a un punto para entrar en la ropa (horizontal, desde el eje del torso)."""
        Mi = A.P[A.T].matrix_world.inverted()
        vs = [Mi @ p for p in vertices_mundo([falda])]
        m, R = falda["puntos"], falda["aros"]
        r_malo = (1e9, "-")
        for o in objs:
            for p in vertices_mundo([o]):
                q = Mi @ p
                if q.z > v["tronco"][-1][0] - 0.02:
                    continue
                phi, r = math.atan2(q.x, -(q.y - 0.005)), math.hypot(q.x, q.y - 0.005)
                if q.z >= ropa.za:
                    rx, ry = ropa.radios(q.z)
                    s = 1 / math.hypot(math.sin(phi) / rx, math.cos(phi) / ry)
                else:
                    c = round(phi % (2 * math.pi) / (2 * math.pi) * m) % m
                    col = [vs[(k * m + c) * 2] for k in range(R)]
                    s = None
                    for a, b in zip(col, col[1:]):
                        if min(a.z, b.z) <= q.z <= max(a.z, b.z) and a.z != b.z:
                            t = (a.z - q.z) / (a.z - b.z)
                            s = math.hypot(a.x, a.y - 0.005) * (1 - t) + math.hypot(b.x, b.y - 0.005) * t
                    if s is None:
                        continue
                if r - s - capa < r_malo[0]:
                    r_malo = (r - s - capa, o.name)
        return r_malo
    for f in range(1, n + 1):
        A.sc.frame_set(f)
        bpy.context.view_layer.update()
        arb_cara, arb_barba = arbol_deformado(cara), arbol_deformado(barba)
        anota("manos–cara", peor_contra(manos_r, arb_cara), f)
        anota("puños–cara", peor_contra(punos, arb_cara), f)
        if barba:
            anota("manos–barba/trenzas", peor_contra(manos_r, arb_barba), f)
            anota("puños–barba/trenzas", peor_contra(punos, arb_barba), f)
            anota("barba/trenzas–ropa", contra_ropa(barba), f)
        anota("manos–ropa", contra_ropa(manos_r), f)
        anota("orejas–hombros", peor_contra(orejas, arbol_deformado(hombros + de("manga_"))), f)
        if vara:
            anota("cayado–cara", peor_contra(vara, arb_cara), f)
            anota("cayado–barba", peor_contra(vara, arb_barba), f)
            anota("cayado–ropa", contra_ropa(vara), f)
            anota("cayado–suelo", (min(p.z for p in vertices_mundo(vara)), "contera"), f)
        anota("bajo–suelo", min((min(p.z for p in vertices_mundo([o])), o.name) for o in bajos), f)
        anota("botas–suelo", (min(p.z for p in vertices_mundo(botas)), ""), f)
        anota("tela–piernas", holgura_falda(falda, [(p, o.name) for o in botas for p in vertices_mundo([o])]), f)
    print(f"{nombre}: [rume] " + "; ".join(
        f"{k} = {h * 100:.1f} cm (fotograma {f}{', ' + q if q else ''})" for k, (h, f, q) in peor.items()))


# --- Esqueleto: los clips del descenso (tarea clips-esqueleto-descenso; clips_esqueleto.py) -------------------------
# Sin armas (tabas, cuerno, empujar): manos (guanteletes) frente a cabeza, torso y suelo; cuerpo y capa frente al suelo;
# el atrezo del suelo frente al cuerpo; el cuerno frente a la calavera (y su boquilla, en la mandíbula al soplar); el
# tronco (cilindro exacto) frente a cada parte del cuerpo y las manos apoyadas en él hasta soltar. Con armas
# (golpear_*): la hoja se muestrea entera (sus vértices solo están en los extremos) contra escudo, cabeza, coraza y
# suelo. Todo en cm; negativo = dentro.
ESQ = A.CLIPS_ESQ
if ESQ is not None:
    import atrezo_esqueleto_v1 as AT  # noqa: E402
    ATREZO = AT.montar()
    ATREZO["cuerno"].parent = A.P[A.MR]
    CUERNO = [o for o in ATREZO["cuerno"].children_recursive if o.type == "MESH"]
    SUELTO = [o for n in ("espada_clavada", "escudo_apoyado") for o in ATREZO[n].children_recursive if o.type == "MESH"]


def _hoja_muestras():
    M = hoja.matrix_world
    return [M @ Vector((x * 0.0475, y, 0.09 + 0.01 * k)) for x in (-1, 0, 1) for y in (-0.009, 0.009)
            for k in range(78) if 0.09 + 0.01 * k <= 0.70 + 0.16 * (x + 1) / 2 or x == 0]


class Peores(dict):
    def anota(self, k, h, f, que=""):
        if h < self.get(k, (1e9,))[0]:
            self[k] = (h, f, que)

    def informe(self, nombre):
        print(f"{nombre}: [esqueleto] " + "; ".join(
            f"{k} = {h * 100:.1f} cm (fotograma {f}{', ' + q if q else ''})" for k, (h, f, q) in self.items()))


def medir_sin_armas(nombre, n):
    O = bpy.data.objects
    guantes = [O["guantelete_R"], O["guantelete_L"]]
    en_cuerno = set(CUERNO)
    armas = {o for m in (A.MR, A.ML) for o in A.P[m].children_recursive if o not in en_cuerno}
    rigido = [o for o in A.P[A.RAIZ].children_recursive
              if o.type == "MESH" and not o.modifiers and o not in armas and o not in en_cuerno]
    piernas = [o for lado in ("R", "L") for o in A.P[f"pierna_{lado}"].children_recursive if o.type == "MESH"]
    brazos = [o for lado in ("R", "L") for o in A.P[f"hombro_{lado}"].children_recursive
              if o.type == "MESH" and o in rigido]
    de_cabeza = [o for o in rigido if o in cabeza_mallas]
    torso = [o for o in rigido if o not in de_cabeza and o not in brazos and o not in piernas]
    capa = O["capa_tela"]
    peor = Peores()
    for f in range(1, n + 1):
        A.sc.frame_set(f)
        bpy.context.view_layer.update()
        peor.anota("manos–cabeza", *_con_fotograma(guantes, arbol_mundo(de_cabeza), f))
        peor.anota("manos–torso", *_con_fotograma(guantes, arbol_mundo(torso), f))
        peor.anota("manos–suelo", min(p.z for p in vertices_mundo(guantes)), f)
        z, que = min((min(p.z for p in vertices_mundo([o])), o.name) for o in rigido)
        peor.anota("cuerpo–suelo", z, f, que)
        peor.anota("cuerpo sin faldón–suelo", *min((min(p.z for p in vertices_mundo([o])), f, o.name) for o in rigido
                                                    if "faldon" not in o.name and "amuleto" not in o.name))
        peor.anota("capa–suelo", min(p.z for p in vertices_mundo([capa])), f)
        arb = arbol_mundo(rigido) + arbol_deformado([capa])
        peor.anota("atrezo–cuerpo", *_con_fotograma(SUELTO, arb, f))
        peor.anota("cuerpo–atrezo", *_con_fotograma(rigido, arbol_mundo(SUELTO), f))
        if nombre == "tocar_cuerno":
            cuerpo_cuerno = [o for o in CUERNO if o.name != "cuerno_boquilla"]
            peor.anota("cuerno–cabeza", *_con_fotograma(cuerpo_cuerno, arbol_mundo(de_cabeza), f))
            if ESQ.F_SOPLIDO + 1 <= f <= 15:
                punta = O["cuerno_boquilla"].matrix_world @ Vector((0, 0, 0.118))
                h, que = holgura_mallas(punta, arbol_mundo(de_cabeza))
                peor.anota("boquilla–mandíbula (contacto: −1,5…0,5)", -abs(h), f, f"{h * 100:.1f} cm con {que}")
        if nombre == "empujar" and f <= ESQ.F_SOLTAR_TRONCO:
            def tronco(o):
                return min(((p.y + ESQ.TRONCO_DIST) ** 2 + (p.z - ESQ.TRONCO_RADIO) ** 2) ** 0.5 - ESQ.TRONCO_RADIO
                           for p in vertices_mundo([o]))
            for k, grupo in (("tronco–cabeza", de_cabeza), ("tronco–torso", torso), ("tronco–piernas", piernas),
                             ("tronco–brazos", [o for o in brazos if o not in guantes]), ("tronco–atrezo", SUELTO)):
                peor.anota(k, *min((tronco(o), f, o.name) for o in grupo))
            for g in guantes:
                h = tronco(g)
                peor.anota("manos hundidas en el tronco", h, f, g.name)
                if f >= 7:
                    peor.anota(f"separación {g.name}–tronco (≤ 1)", -h, f)
    peor.informe(nombre)


def _con_fotograma(origen, arboles, f):
    h, que = peor_contra(origen, arboles)
    return h, f, que


def medir_golpe(nombre, n):
    O = bpy.data.objects
    partes = [o for o in A.P[A.ML].children_recursive if o.type == "MESH" and o.name.startswith("escudo_")]
    peor = Peores()
    contacto = ESQ.F_GOLPE_ESCUDO if nombre == "golpear_escudo" else ESQ.F_GOLPE_SUELO
    for f in range(1, n + 1):
        A.sc.frame_set(f)
        bpy.context.view_layer.update()
        pts = _hoja_muestras()
        arb = arbol_mundo(partes)
        d_esc = min(holgura_mallas(p, arb) for p in pts)
        d_cab = min(holgura_mallas(p, arbol_mundo(cabeza_mallas)) for p in pts)
        d_tor = min(holgura_mallas(p, arbol_mundo([torso_caja])) for p in pts)
        peor.anota("hoja–cabeza", d_cab[0], f, d_cab[1])
        peor.anota("hoja–coraza", d_tor[0], f)
        punta = min(p.z for p in pts)
        peor.anota("hoja–suelo", punta, f)
        if f == contacto:
            if nombre == "golpear_escudo":
                print(f"{nombre}: contacto hoja–escudo en el fotograma {f} = {d_esc[0] * 100:.1f} cm ({d_esc[1]})")
            else:
                print(f"{nombre}: punta de la hoja en el fotograma {f} = {punta * 100:.1f} cm del suelo")
        elif nombre == "golpear_suelo":
            peor.anota("hoja–escudo", d_esc[0], f, d_esc[1])
    peor.informe(nombre)


ARGS = A.ARGS
for nombre in ARGS:
    n = A.grabar(nombre)
    if A.PERSONAJE in A.RUMES:
        medir_rume(nombre, n)
        A.archivar(nombre, False)
        continue
    if A.PERSONAJE == "mago_negro":
        medir_negro(nombre, n)
        A.archivar(nombre, False)
        continue
    if ESQ is not None and nombre in ESQ.SIN_ARMAS:
        medir_sin_armas(nombre, n)
        A.archivar(nombre, False)
        continue
    if ESQ is not None and nombre.startswith("golpear_"):
        medir_golpe(nombre, n)  # y además, las medidas de siempre
    peor_escudo, peor_hoja, peor_hoja_suelo = (1e9, None), (1e9, None), (1e9, None)
    peor_escudo_capa = (1e9, None)
    peor_arco = (1e9, None)
    peor_manos = (1e9, None, "-")
    peor_tela, peor_mangas = (1e9, None, "-"), (1e9, None, "-")
    peor_mago, peor_suelo, peor_sombrero = (1e9, None, "-"), (1e9, None), (1e9, None)
    peor_cap = {k: (1e9, None, "-") for k in ("armas", "cabeza", "cordon", "suelo")}  # el orden del informe
    peor_osc = {k: (1e9, None, "-") for k in ("capucha", "suelo", "tunica")}
    NOMBRES_V2 = {"capa_brazos": "capa–brazos/mangas", "capa_cuerpo": "capa–cuerpo", "capa_piernas": "capa–piernas",
                  "capa_suelo": "capa–suelo", "faldon_suelo": "faldón–suelo", "tela_piernas": "tela–piernas",
                  "cuello_cabeza": "cuello alto–cabeza", "ala_cuello": "ala–cuello alto",
                  "colgantes_piernas": "caída/colgante–piernas", "baston_ala": "bastón–ala (deformada)",
                  "brazos_sombrero": "bastón/mangas/guantes–cara/sombrero (deformado)"}
    peor_v2 = {k: (1e9, None, "-") for k in NOMBRES_V2}
    for f in range(1, n + 1):
        A.sc.frame_set(f)
        bpy.context.view_layer.update()
        if mago_piezas:
            inv_c = A.P[A.C].matrix_world.inverted()
            for o in mago_piezas:
                for p in vertices_mundo([o]):
                    h = holgura_sombrero(inv_c @ p)
                    if h < peor_mago[0]:
                        peor_mago = (h, f, o.name)
            for p in vertices_mundo(baston_piezas):
                if p.z < peor_suelo[0]:
                    peor_suelo = (p.z, f)
            for p in vertices_mundo(sombrero_piezas):
                if p.z < peor_sombrero[0]:
                    peor_sombrero = (p.z, f)
        if v2:
            def anota(k, h, donde):
                if h < peor_v2[k][0]:
                    peor_v2[k] = (h, f, donde)
            anota("capa_brazos", *peor_contra(capa_v2, arbol_deformado(brazos_v2)))
            anota("capa_cuerpo", *peor_contra(capa_v2, arbol_mundo(cuerpo_v2)))
            arb_piernas = arbol_mundo(piernas_v2)
            anota("capa_piernas", *peor_contra(capa_v2, arb_piernas))
            # contra el suelo cuenta lo que la tela baja MÁS que el cuerpo rígido (botas, túnica, cara, hombros...): en
            # correr y paso_* los propios pies se hunden hasta 6 cm, y en rodar lo que toca el suelo es la espalda.
            # Lo hacen los clips del caballero, con cualquier ropa.
            z_botas = min(p.z for p in vertices_mundo(piernas_v2 + cuerpo_v2 + [o for o in brazos_v2
                                                                                if "hombro" in o.name]))
            z_c = min(p.z for p in vertices_mundo(capa_v2))
            anota("capa_suelo", z_c - min(z_botas, 0.0), f"capa a {z_c * 100:.1f}, cuerpo a {z_botas * 100:.1f} cm")
            z_f = min(p.z for p in vertices_mundo([faldon_v2]))
            anota("faldon_suelo", z_f - min(z_botas, 0.0), f"faldón a {z_f * 100:.1f}, cuerpo a {z_botas * 100:.1f} cm")
            anota("tela_piernas", *holgura_faldon_abierto([(p, o.name) for o in piernas_v2
                                                           for p in vertices_mundo([o])]))
            centro = A.P[A.C].matrix_world @ Vector(H.CARA_C)
            anota("cuello_cabeza", min((p - centro).length for p in vertices_mundo(cuello_v2)) - H.CARA_R,
                  "cuello→cara")
            anota("ala_cuello", *peor_contra(ala_v2, arbol_mundo(cuello_v2)))
            anota("colgantes_piernas", *peor_contra(colgantes_v2, arb_piernas))
            anota("baston_ala", *peor_contra(baston_v2, arbol_deformado(ala_v2)))
            arb_som = arbol_deformado(sombrero_piezas) + arbol_mundo([bpy.data.objects["mago_cara"]])
            anota("brazos_sombrero", *peor_contra(mago_piezas, arb_som))
        if sin_armas:
            arboles = arbol_mundo(tronco)
            for o in manos:
                for p in vertices_mundo([o]):
                    h, contra = holgura_mallas(p, arboles)
                    if h < peor_manos[0]:
                        peor_manos = (h, f, f"{o.name}→{contra}")
            if oscuro:
                Mi = A.P[A.C].matrix_world.inverted()
                c, sc_ = Vector(HO.medidas()["cara_c"]), Vector(HO.CARA_S)
                for o in baston_osc:
                    for p in vertices_mundo([o]):
                        q = Mi @ p - c
                        q = Vector((q.x / sc_.x, q.y / sc_.y, q.z / sc_.z))
                        h = (q.length - HO.CAPUCHA_R) * min(sc_)  # por lo bajo: la escala más estrecha
                        if h < peor_osc["capucha"][0]:
                            peor_osc["capucha"] = (h, f, o.name)
                        if p.z < peor_osc["suelo"][0]:
                            peor_osc["suelo"] = (p.z, f, o.name)
                z = min(p.z for p in vertices_mundo(tunica_osc))
                if z < peor_osc["tunica"][0]:
                    peor_osc["tunica"] = (z, f, "tunica")
            if realeza:
                puntos_pierna = [(p, o.name) for o in piernas for p in vertices_mundo([o])]
                for falda in faldas:
                    h, donde = holgura_falda(falda, puntos_pierna)
                    if h < peor_tela[0]:
                        peor_tela = (h, f, donde)
                arboles_manos = arbol_mundo(manos)
                for o in mangas_tela:
                    for p in vertices_mundo([o]):
                        h, contra = holgura_mallas(p, arboles_manos)
                        if h < peor_mangas[0]:
                            peor_mangas = (h, f, f"{o.name}→{contra}")
            continue
        if hoja is None and not arco:  # sin espada (mago_enemigo): solo las holguras del hechicero
            continue
        if arco:
            centro_c = A.P[A.C].matrix_world @ Vector((0, 0.03, 0.27))
            for o in arco:
                for p in vertices_mundo([o]):
                    h = (p - centro_c).length - 0.215
                    if h < peor_arco[0]:
                        peor_arco = (h, f, o.name)
            continue
        if A.PERSONAJE == "caballero" and A._armas_en_espalda(nombre, f):
            continue  # armas guardadas: las de la mano no se ven en el juego (las de la espalda, en medir_fundas)
        # Escudo frente a la cabeza: holgura entre la cara trasera del escudo y el yelmo (sin escudo, nada que medir)
        inv = escudo.matrix_world.inverted() if escudo else None
        for p in vertices_mundo(cabeza_mallas) if escudo else []:
            q = inv @ p
            if dentro(q.x, q.z, CONTORNO) and q.y > -0.10:
                h = q.y - GROSOR  # el cuerpo queda en +Y local; negativo = atraviesa
                if h < peor_escudo[0]:
                    peor_escudo = (h, f)
        if escudo and capa_tela:
            arb_escudo = arbol_mundo([escudo])
            for p in vertices_mundo([capa_tela]):
                h, _contra = holgura_mallas(p, arb_escudo)
                if h < peor_escudo_capa[0]:
                    peor_escudo_capa = (h, f)
        # Hoja frente a la cabeza y la coraza
        centro = A.P[A.C].matrix_world @ Vector((0, 0.01, 0.22))
        inv_t = torso_caja.matrix_world.inverted()
        for p in vertices_mundo([hoja]):
            d = (p - centro).length - 0.26
            q = inv_t @ p
            caja = max(abs(q.x) - 0.15, abs(q.y) - 0.11, abs(q.z) - 0.11)
            h = min(d, caja)
            if h < peor_hoja[0]:
                peor_hoja = (h, f)
            if p.z < peor_hoja_suelo[0]:  # la punta no debe atravesar el suelo (z = 0 en clips en el sitio)
                peor_hoja_suelo = (p.z, f)
        if capitan:
            h, donde = cruce(abalorios, armas)
            h_arma, _ = cruce(armas, cuerpo_tapa)  # lo que el arma ya se hunde en el cuerpo del caballero
            exceso = h - min(h_arma, 0.0)
            if exceso < peor_cap["armas"][0]:
                peor_cap["armas"] = (exceso, f, f"{donde}; abalorio {h * 100:.1f}, arma en el cuerpo {h_arma * 100:.1f} cm")
            h, donde = cruce(cordon, hombrera_l)
            if h < peor_cap["cordon"][0]:
                peor_cap["cordon"] = (h, f, donde)
            h_c, donde = cruce(charreteras, cabeza_mallas)
            h_h, _ = cruce(hombreras, cabeza_mallas)
            exceso = h_c - min(h_h, 0.0)
            if exceso < peor_cap["cabeza"][0]:
                peor_cap["cabeza"] = (exceso, f, f"{donde}; charretera {h_c * 100:.1f}, hombrera {h_h * 100:.1f} cm")
            z_cuerpo = min(min(p.z for p in vertices_mundo([o])) for o in cuerpo_caballero)
            for o in abalorios:
                z = min(p.z for p in vertices_mundo([o]))
                exceso = z - min(z_cuerpo, 0.0)
                if exceso < peor_cap["suelo"][0]:
                    peor_cap["suelo"] = (exceso, f, f"{o.name} a {z * 100:.1f} cm; cuerpo a {z_cuerpo * 100:.1f} cm")
    if mago_piezas:
        print(f"{nombre}: [hechicero] bastón/manos–rostro/sombrero = {peor_mago[0] * 100:.1f} cm "
              f"(fotograma {peor_mago[1]}, {peor_mago[2]}); bastón–suelo = {peor_suelo[0] * 100:.1f} cm "
              f"(fotograma {peor_suelo[1]}); sombrero–suelo = {peor_sombrero[0] * 100:.1f} cm "
              f"(fotograma {peor_sombrero[1]})")
    if v2:
        print(f"{nombre}: [túnica v2] " + "; ".join(
            f"{NOMBRES_V2[k]} = {v[0] * 100:.1f} cm (fotograma {v[1]}, {v[2]})" for k, v in peor_v2.items()))
    if sin_armas:
        print(f"{nombre}: holgura mínima manos–cabeza/torso = {peor_manos[0] * 100:.1f} cm "
              f"(fotograma {peor_manos[1]}, {peor_manos[2]})")
        if oscuro:
            print(f"{nombre}: [hechicero oscuro] " + "; ".join(
                f"{k} = {v[0] * 100:.1f} cm (fotograma {v[1]}, {v[2]})" for k, v in
                zip(("bastón–capucha", "bastón–suelo", "túnica–suelo"), peor_osc.values())))
        if realeza:  # (sin piernas, como el hechicero oscuro, no hay tela–piernas que medir)
            txt_tela = (f"{peor_tela[0] * 100:.1f} cm (fotograma {peor_tela[1]}, {peor_tela[2]})" if piernas
                        else "— (sin piernas)")
            print(f"{nombre}: holgura mínima tela–piernas = {txt_tela}; "
                  f"mangas–manos = {peor_mangas[0] * 100:.1f} cm (fotograma {peor_mangas[1]}, {peor_mangas[2]})")
        A.archivar(nombre, False)
        continue
    if hoja is None and not arco:
        A.archivar(nombre, False)
        continue
    if arco:
        print(f"{nombre}: holgura mínima arco/flecha–calavera = {peor_arco[0] * 100:.1f} cm (fotograma {peor_arco[1]}, {peor_arco[2] if len(peor_arco) > 2 else "-"})")
        A.archivar(nombre, False)
        continue
    txt_escudo = f"{peor_escudo[0] * 100:.1f} cm (fotograma {peor_escudo[1]})" if escudo else "— (sin escudo)"
    print(f"{nombre}: holgura mínima escudo–yelmo = {txt_escudo}; hoja–cuerpo = {peor_hoja[0] * 100:.1f} cm (fotograma {peor_hoja[1]}); "
          f"hoja–suelo = {peor_hoja_suelo[0] * 100:.1f} cm (fotograma {peor_hoja_suelo[1]})")
    if escudo and capa_tela:
        print(f"{nombre}: holgura mínima escudo–capa = {peor_escudo_capa[0] * 100:.1f} cm (fotograma {peor_escudo_capa[1]})")
    if capitan:
        print(f"{nombre}: [capitán] " + "; ".join(
            f"{k} = {v[0] * 100:.1f} cm (fotograma {v[1]}, {v[2]})" for k, v in
            zip(("abalorios–armas (exceso sobre arma–cuerpo)", "charreteras–cabeza (exceso sobre la hombrera)", "cordón–hombrera",
                     "abalorios–suelo (exceso sobre el cuerpo)"), peor_cap.values())))
    if A.PERSONAJE == "caballero":
        medir_fundas(nombre, n)
        medir_memorial(nombre, n)
    A.archivar(nombre, False)
