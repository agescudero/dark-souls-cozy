"""Mago negro v1 — minijefe recurrente (tarea diseno-mago-negro). Sustituye como enemigo al mago v1 (hechicero_v1.py).

Un «Orko que ha salido mal»: travieso y siniestro. Encorvado, sombrero enorme quebrado y remendado con un mordisco en
el ala, ojos de brasa desiguales en una cara de ébano, bufanda que tapa la boca, manos grandes de dedos afilados, túnica
en jirones, bastón de raíz con una brasa, farolillo con una llamita de esperanza robada, amuletos y grimorio.
Nada se repite en espejo a propósito. El ala se levanta por delante (±60°) para que los ojos se vean desde la cámara
del juego (35° de elevación).

Mismo muñeco articulado que el caballero (pivotes con los mismos nombres salvo la raíz, «MagoNegro»). Las mallas se
llaman negro_*, NUNCA mago_*: animaciones_v3.min_z() ignora las mago_* y el personaje no se apoyaría en el suelo.
Elementos con muelles (horneados por animaciones_v3.py):
  rig_ala, rig_copa   el sombrero (los amuletos del ala llevan la piel del ala)
  rig_faldon          túnica en jirones y su forro (los amuletos del cinto llevan su piel)
  rig_manga_R/L       mangas raídas
  rig_bufanda         las dos puntas sueltas
  rig_farol           el farolillo
Pivotes para el motor: «brasa» (bastón) y «baston» (animaciones_v3 lo reorienta en cada clave).

Uso:  blender --background --python arte/personajes/mago_negro/mago_negro_v1.py                 # vistas
      blender --background --python arte/personajes/mago_negro/mago_negro_v1.py -- comparativa  # con los otros magos
"""
import math
import sys
from pathlib import Path

AQUI = Path(__file__).resolve().parent
PROYECTO = AQUI.parents[2]
sys.path[:0] = [str(AQUI), str(PROYECTO / "arte" / "kit")]
import bmesh  # noqa: E402
import bpy  # noqa: E402
from mathutils import Vector  # noqa: E402

import kit  # noqa: E402

PREVIEWS = PROYECTO / "arte" / "previews" / "mago_negro"

# --- Sombrero y cara (marco del pivote «cabeza»; los leen animaciones_v3 y comprobar_choques) ---
CARA_R = 0.19
CARA_C = (0.0, -0.005, 0.2)
ALA_Z = 0.345
ALA_RI = 0.2
ALA_GROSOR = 0.02
MORDISCO = 64  # grados desde el frente, hacia su izquierda
ALA_PHIS = sorted([math.radians(g) for g in range(0, 360, 5) if abs(g - MORDISCO) > 20]
                  + [math.radians(MORDISCO + e) for e in (-18.5, -13, -9, -5, 0, 4, 8, 13, 18.5)])
ALA_PUNTOS = len(ALA_PHIS)  # más juntos en el mordisco
ALA_AROS = 9
ALA_CADENAS = 10
SOMBRERO_GIRO = (-5, 8, 0)  # echado hacia atrás (se ven los ojos) y torcido
COPA_RUTA = [(0, 0, 0.0), (0.005, 0.0, 0.12), (0.03, 0.02, 0.235), (0.065, 0.045, 0.315), (0.035, 0.085, 0.385),
             (-0.06, 0.12, 0.405), (-0.15, 0.145, 0.345), (-0.185, 0.155, 0.245)]
COPA_RADIOS = (0.235, 0.2, 0.15, 0.128, 0.074, 0.084, 0.04, 0.008)  # se estrecha en el doblez: quebrada
COPA_JUNTAS = (0, 2, 3, 5, 6, 7)  # puntos de COPA_RUTA donde empiezan y acaban los huesos de rig_copa
COPA_HUESOS = len(COPA_JUNTAS) - 1
COPA_RIGIDEZ = [0, 0.5, 0.35, 0.22, 0.14, 0.08]
SUB = 3

CLIPS = ("caminar", "correr", "reir", "elevarse", "flotar", "flotar_avanzar", "flotar_atras", "flotar_der", "flotar_izq",
         "lanzar", "conjuro_grande", "recibir_dano", "aturdido", "posarse", "derrota", "reposo")  # clips_mago_negro.py
ALA_SUELO = 0.02  # las juntas del ala no bajan de aquí (el sombrero acaba en el suelo)
MUELLES = {
    "rig_bufanda": {"pref": "bufanda", "rigidez": [0, 0.16, 0.07, 0.04], "amort": 0.09, "grav": 0.5, "colision": "capa",
                    "arrastre": 0.9},
    "rig_farol": {"pref": "farol", "rigidez": [0, 0.6, 0.1], "amort": 0.05, "grav": 0.6, "arrastre": 0.25},
}
FALDON_CADENAS = 16
PLIEGUES = 16
FALDON_AROS = 11
MANGA_PUNTOS = 24
MANGA_AROS = 6


def pivotes(variante=None):
    return ["MagoNegro", "torso", "cabeza", "pierna_R", "pierna_L", "hombro_R", "hombro_L", "mano_R", "mano_L"]


def rigs(variante=None):
    return ["rig_faldon", "rig_manga_R", "rig_manga_L", "rig_ala", "rig_copa", "rig_bufanda", "rig_farol"]


def medidas(variante=None):
    """Medidas (marco de cada pivote) que leen las colisiones de los muelles en animaciones_v3."""
    return {
        "cara_c": CARA_C, "cara_r": CARA_R, "cara_s": (1.0, 1.0, 1.0), "pelo_r": CARA_R + 0.02,
        "faldon_z": (0.02, -0.165),
        "faldon_r": (0.168, 0.262),
        "tronco_r": (0.18, 0.24),
        "pie": ((0, 0.01, -0.165), (0, -0.115, -0.14), 0.08),
        "bast_reposo": (-0.38, -0.12, 1),
        "zancada": 0.42,
        # en vuelo los jirones se juntan: la tela puede entrar hasta esta fracción de su forma de reposo
        "suelo_faldon": 0.065,  # los muelles no bajan los huesos del bajo de aquí (con 48 columnas el bajo asoma 2,5 cm más)
        "faldon_min": 0.6, "faldon_min_salvo": ("reposo", "caminar", "correr", "reir"),
    }


# --- Formas del sombrero ----------------------------------------------------------------------------

def _grados(phi):
    """Ángulo desde el frente en (-180, 180], positivo hacia su izquierda."""
    a = math.degrees(phi) % 360
    return a - 360 if a > 180 else a


def _caida(phi):
    """0 en todo el frente (±60°) y sube suave hasta 1 en la nuca."""
    s = min(max((abs(_grados(phi)) - 60) / 120, 0.0), 1.0)
    return s * s * (3 - 2 * s)


def ala_radio(phi):
    r = 0.36 + 0.085 * _caida(phi) + 0.01 * math.sin(3 * phi + 0.7) + 0.007 * math.sin(7 * phi)
    d = abs(_grados(phi) - MORDISCO)
    if d < 18:  # el mordisco: bordes casi rectos y tres dentelladas desiguales
        e = _grados(phi) - MORDISCO
        r -= 0.125 * min(1.0, (18 - d) / 5) * (1.0 - 0.3 * abs(math.cos(math.radians(e * 14 + 20))))
    return r


def ala_punto(phi, t):
    """Punto de la cara de arriba del ala (marco del pivote «sombrero»); t = 0 en el arranque, 1 en el borde."""
    r = ALA_RI + (ala_radio(phi) - ALA_RI) * t
    sube = 0.045 * (1 - _caida(phi)) - 0.15 * _caida(phi)
    z = sube * t ** 1.5 + 0.013 * math.sin(4 * phi + 1.0) * t ** 2
    return (r * math.sin(phi), -r * math.cos(phi), z)


def _peso_ala(phi, t):
    u = (phi % (2 * math.pi)) / (2 * math.pi) * ALA_CADENAS
    k0, f = int(u) % ALA_CADENAS, u - int(u)
    d = {}
    for k, wk in ((k0, 1 - f), ((k0 + 1) % ALA_CADENAS, f)):
        if wk > 0:
            for i, wb in kit.tienda(t * 2, 2).items():
                d[f"ala{k}_{i}"] = d.get(f"ala{k}_{i}", 0) + wk * wb
    return d


def _ala(som, carbon):
    phis = ALA_PHIS
    ts = [r / (ALA_AROS - 1) for r in range(ALA_AROS)]
    cad = {f"ala{k}": [ala_punto(2 * math.pi * k / ALA_CADENAS, t) for t in (0.0, 0.5, 1.0)]
           for k in range(ALA_CADENAS)}
    rig, _ = kit.armadura("rig_ala", cad, parent=som)
    ala = kit.anillo("negro_ala", [[ala_punto(p, t) for p in phis] for t in ts], ALA_GROSOR, carbon, parent=som)
    kit.piel(ala, rig, [_peso_ala(phis[(v // 2) % ALA_PUNTOS], ts[(v // 2) // ALA_PUNTOS])
                        for v in range(len(ala.data.vertices))])
    return rig


def _copa(som, carbon):
    """Copa quebrada. Devuelve (rig, en_copa, peso): en_copa(s, a, sobre) da un punto sobre la tela."""
    ruta = kit.suavizar(COPA_RUTA, sub=SUB)
    radios = kit.interpolar(list(COPA_RADIOS), sub=SUB)
    tramos = [j * SUB for j in COPA_JUNTAS]
    rig, _ = kit.armadura("rig_copa", {"copa": [ruta[j] for j in tramos]}, parent=som)
    copa = kit.tube("negro_copa", ruta, radios, carbon, sides=9, estable=True, parent=som)
    lados = copa["lados"]

    def peso(aro):
        s = COPA_HUESOS
        for j in range(COPA_HUESOS):
            if tramos[j] <= aro <= tramos[j + 1]:
                s = j + (aro - tramos[j]) / (tramos[j + 1] - tramos[j])
                break
        return {f"copa_{i}": w for i, w in kit.tienda(s, COPA_HUESOS).items()}
    kit.piel(copa, rig, [peso(v // lados) for v in range(len(copa.data.vertices))])
    V = [[copa.data.vertices[r * lados + c].co.copy() for c in range(lados)] for r in range(len(ruta))]

    def en_copa(s, grados, sobre=0.0):
        """Punto sobre la copa: s = aro (con decimales), grados desde el frente hacia su izquierda."""
        r0 = min(int(s), len(ruta) - 2)
        centro = ruta[r0].lerp(ruta[r0 + 1], s - r0)
        a = math.radians(grados)
        busca = Vector((math.sin(a), -math.cos(a), 0))
        aro = [V[r0][c].lerp(V[r0 + 1][c], s - r0) for c in range(lados)]
        mejor = sorted(aro, key=lambda q: -(q - centro).normalized().dot(busca))[:2]  # entre los dos más cercanos
        w = [max((q - centro).normalized().dot(busca), 0) ** 60 for q in mejor]
        p = (mejor[0] * w[0] + mejor[1] * w[1]) / (w[0] + w[1])
        return p + (p - centro).normalized() * sobre
    return rig, en_copa, peso


# --- Remiendos: un parche que sigue la superficie, con puntadas gruesas en el borde -------------------

def _remiendo(nombre, punto, peso, rig, padre, tela, hilo, u0, u1, v0, v1):
    """punto(u, v, sobre) → Vector sobre la superficie; peso(u, v) → pesos de piel. El parche va de (u0, v0) a (u1, v1),
    algo torcido, y las puntadas cruzan su borde."""
    N = 4

    def uv(i, j):
        a, b = i / (N - 1), j / (N - 1)
        return u0 + (u1 - u0) * (a + 0.10 * (b - 0.5)), v0 + (v1 - v0) * (b + 0.14 * (a - 0.5))
    bm, pesos = bmesh.new(), []
    g = []
    for i in range(N):
        g.append([])
        for j in range(N):
            borde = i in (0, N - 1) or j in (0, N - 1)
            g[-1].append(bm.verts.new(punto(*uv(i, j), 0.001 if borde else 0.008)))
            pesos.append(peso(*uv(i, j)))
    for i in range(N - 1):
        for j in range(N - 1):
            bm.faces.new([g[i][j], g[i + 1][j], g[i + 1][j + 1], g[i][j + 1]])
    centro = punto(*uv(1, 1), 0.0)
    fuera = punto(*uv(1, 1), 0.02) - centro
    bm.normal_update()
    if next(iter(bm.faces)).normal.dot(fuera) < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    ob = kit._obj(nombre, bm, tela, parent=padre)
    kit.piel(ob, rig, pesos)

    bm, pesos = bmesh.new(), []
    for lado in range(4):
        for k in range(3):
            f = (k + 0.5) / 3 * (N - 1)
            dentro, sale = {0: ((f, 0.35), (f, -0.35)), 1: ((f, N - 1.35), (f, N - 0.65)),
                            2: ((0.35, f), (-0.35, f)), 3: ((N - 1.35, f), (N - 0.65, f))}[lado]
            a, b = punto(*uv(*dentro), 0.009), punto(*uv(*sale), 0.005)
            n = (punto(*uv(*dentro), 0.03) - punto(*uv(*dentro), 0.0)).normalized()
            d = (b - a).normalized()
            lat = n.cross(d).normalized() * 0.0032
            vs = [bm.verts.new(p) for p in (a - lat, a + lat, b + lat, b - lat)]
            vs += [bm.verts.new(q.co + n * 0.005) for q in vs]
            for cara in ((7, 6, 5, 4), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)):
                bm.faces.new([vs[i] for i in cara])
            pesos += [peso(*uv(*dentro))] * 8
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    ob = kit._obj(nombre + "_hilo", bm, hilo, parent=padre)
    kit.piel(ob, rig, pesos)


# --- Personaje --------------------------------------------------------------------------------------

DETALLE = 3.0  # kit.DETALLE mientras se construye el mago negro (presupuesto de jefe: 18.000 triángulos)


def construir(variante=None):
    anterior = kit.DETALLE
    kit.DETALLE = DETALLE
    try:
        return _construir(variante)
    finally:
        kit.DETALLE = anterior


def _construir(variante=None):
    kit.reset()
    CARBON = kit.material("negro_carbon", "#33313A", rough=0.9)
    CARBON_OSC = kit.material("negro_carbon_osc", "#211F26", rough=0.95)
    GRANATE = kit.material("negro_granate", "#6A1C26", rough=0.9)
    HILO = kit.material("negro_hilo", "#A8977A", rough=0.9)
    CUERO = kit.material("negro_cuero", "#3A2A1E", rough=0.85)
    GUANTE = kit.material("negro_guante", "#1B181A", rough=0.85)
    LATON = kit.material("negro_laton", "#9A7434", rough=0.45, metal=0.5)
    HUESO = kit.material("negro_hueso", "#D8C79C", rough=0.8)
    RAIZ = kit.material("negro_raiz", "#3B2A20", rough=0.85)
    BRASA = kit.material("negro_brasa", "#FF6A1E", rough=0.4, emit=2.2)
    ESPERANZA = kit.material("negro_esperanza", "#FFFFFF", rough=0.4, emit=4.0)
    EBANO = kit.material("negro_ebano", "#1E1A19", rough=0.4)  # en el juego, madera (tabla Maderas)
    M = medidas()

    root = kit.empty("MagoNegro")

    # --- Piernas: cortas, botas con la puntera levantada --------------------------------------------
    for lado, x in (("R", -0.08), ("L", 0.08)):
        p = kit.empty(f"pierna_{lado}", loc=(x, 0, 0.20), parent=root)
        kit.cylinder(f"negro_pantalon_{lado}", 0.05, 0.048, 0.12, CARBON_OSC, loc=(0, 0, -0.06), parent=p)
        kit.cylinder(f"negro_cana_{lado}", 0.052, 0.056, 0.05, CUERO, loc=(0, 0, -0.135), parent=p)
        kit.box(f"negro_bota_{lado}", (0.095, 0.15, 0.06), CUERO, bevel=0.02, loc=(0, -0.03, -0.17), parent=p)
        kit.tube(f"negro_puntera_{lado}", [(0, -0.085, -0.17), (0, -0.113, -0.164), (0, -0.13, -0.142),
                                           (0, -0.122, -0.122)], [0.03, 0.022, 0.013, 0.004], CUERO, sides=6, parent=p)

    # --- Torso: túnica en jirones con forro granate --------------------------------------------------
    t = kit.empty("torso", loc=(0, 0, 0.20), rot=(7, 0, 0), parent=root)  # encorvado
    kit.cylinder("negro_cuerpo", 0.165, 0.15, 0.23, CARBON, segments=12, loc=(0, 0.005, 0.115), parent=t)
    (za, zb), (ra, rb) = M["faldon_z"], M["faldon_r"]
    fal, rig_f = kit.faldon(t, M, CARBON, nombre="negro_tunica", pliegues=PLIEGUES, amplitud=0.014, aros=FALDON_AROS,
                            cadenas=FALDON_CADENAS)
    puntos = fal["puntos"]
    for v in fal.data.vertices:  # los jirones: se recorta el bajo en picos de largo desigual
        r, c = divmod(v.index // 2, puntos)
        corte = (0.0, 0.07, 0.02, 0.095, 0.0, 0.045, 0.08)[(c * 4) % 7]
        corte = max(corte, 0.125 * max(0.0, 1 - abs(_grados(2 * math.pi * c / puntos)) / 50))  # delante asoman las botas
        if r == fal["aros"] - 1:
            v.co.z += corte + 0.02  # 0,02: con más columnas los muelles bajan más el bajo (túnica–suelo)
        elif r == fal["aros"] - 2:
            v.co.z += corte * 0.45 + 0.009

    def en_tunica(phi, tt, sobre=0.0):
        r = ra + (rb - ra) * tt ** 1.2 + 0.014 * tt ** 1.5 * math.cos(PLIEGUES * phi) + sobre
        return Vector((r * math.sin(phi), 0.005 - r * math.cos(phi), za + (zb - za) * tt))

    def peso_tunica(phi, tt):
        return kit.faldon_peso(phi, tt, FALDON_CADENAS)
    nf, tf = 40, (0.4, 0.55, 0.7, 0.85, 1.0)  # el forro asoma entre los jirones

    def sube_forro(c):
        return 0.03 + 0.014 * ((c * 5) % 3) + 0.11 * max(0.0, 1 - abs(_grados(2 * math.pi * c / nf)) / 50)
    forro = kit.anillo("negro_forro", [[tuple(en_tunica(2 * math.pi * c / nf, tt, -0.02)
                                              + Vector((0, 0, sube_forro(c) if tt == 1.0 else 0)))
                                        for c in range(nf)] for tt in tf], 0.008, GRANATE, radial=True, parent=t)
    kit.piel(forro, rig_f, [peso_tunica(2 * math.pi * ((v // 2) % nf) / nf, tf[(v // 2) // nf])
                            for v in range(len(forro.data.vertices))])
    _remiendo("negro_remiendo_tunica", en_tunica, peso_tunica, rig_f, t, GRANATE, HILO,
              math.radians(-76), math.radians(-106), 0.3, 0.62)
    _runas(t, en_tunica, peso_tunica, rig_f, LATON)
    _collar(t, HUESO, CUERO)
    for s, z0 in ((1, 0.19), (-1, 0.175)):  # solapas cruzadas, la izquierda por encima
        kit.tube(f"negro_solapa_{s}", [(0.085 * s, -0.128, z0), (0.03 * s, -0.166, 0.1), (-0.035 * s, -0.168, 0.02)],
                 [0.016, 0.018, 0.014], GRANATE if s > 0 else CARBON_OSC, sides=6, squash=(1.0, 0.45), parent=t)

    # --- Cinturón: hebilla torcida, farolillo, grimorio y amuletos ------------------------------------
    kit.cylinder("negro_cinturon", 0.182, 0.18, 0.04, CUERO, segments=12, loc=(0, 0.005, 0.02), parent=t)
    kit.box("negro_hebilla", (0.058, 0.016, 0.05), LATON, bevel=0.006, loc=(0.012, -0.182, 0.02), rot=(0, 9, 0), parent=t)
    kit.box("negro_hebilla_hueco", (0.032, 0.018, 0.026), CUERO, loc=(0.012, -0.184, 0.02), rot=(0, 9, 0), parent=t)
    _farolillo(t, LATON, ESPERANZA)
    piv = kit.empty("negro_grimorio_piv", loc=(-0.114, -0.19, -0.028), rot=(-10, 6, -32), parent=t)
    kit.box("negro_grimorio", (0.082, 0.036, 0.1), CUERO, bevel=0.006, parent=piv)
    kit.box("negro_grimorio_hojas", (0.074, 0.026, 0.104), HILO, loc=(0.005, 0, 0), parent=piv)
    for k, giro in enumerate((40, -40)):
        kit.box(f"negro_grimorio_correa_{k}", (0.012, 0.042, 0.115), CARBON_OSC, rot=(0, giro, 0), parent=piv)
    kit.box("negro_grimorio_cierre", (0.018, 0.046, 0.018), LATON, rot=(0, 45, 0), parent=piv)
    for k, (g, largo) in enumerate(((-13, 0.055), (17, 0.07))):
        a = math.radians(g)
        arriba = en_tunica(a, 0.02, 0.016)
        _amuleto(f"negro_amuleto_cinto_{k}", arriba, largo, k, t, rig_f, peso_tunica(a, 0.3), HUESO, CUERO)

    # --- Brazos: mangas raídas y manos grandes de dedos afilados --------------------------------------
    for lado, s, rr in (("R", -1, (-12, 10, 0)), ("L", 1, (-14, -12, 0))):
        h = kit.empty(f"hombro_{lado}", loc=(0.168 * s, -0.012, 0.212), rot=rr, parent=t)
        kit.sphere(f"negro_hombro_{lado}", 0.066, CARBON, u=6, v=4, loc=(0, 0, 0), scale=(1, 1, 0.85), parent=h)
        manga = kit.manga(h, lado, CARBON, 0.058, 0.1, 0.135, -0.015, radio_min=0.05, pliegues=4, amplitud=0.011, puntos=MANGA_PUNTOS, aros=MANGA_AROS)
        manga.name = f"negro_manga_{lado}"
        for v in manga.data.vertices:  # puño deshilachado
            r, c = divmod(v.index // 2, MANGA_PUNTOS)
            if r == MANGA_AROS - 1:
                v.co.z += (0.0, 0.03, 0.012)[(c * 2 + (s > 0)) % 3]
        m = kit.empty(f"mano_{lado}", loc=(0.02 * s, 0, -0.172), parent=h)
        _mano(m, lado, s, GUANTE, HUESO)

    # --- Cabeza adelantada: cara de ébano, ojos de brasa desiguales y bufanda ---------------------------
    c = kit.empty("cabeza", loc=(0, -0.04, 0.21), rot=(-8, 0, 0), parent=t)
    kit.sphere("negro_cara", CARA_R, EBANO, u=7, v=5, loc=CARA_C, parent=c)
    # Contornos (x hacia fuera, z): el izquierdo muy abierto y en pico, el derecho entrecerrado.
    izq = [(-0.05, -0.014), (-0.02, -0.036), (0.034, -0.014), (0.054, 0.046), (0.02, 0.028)]
    der = [(-0.046, -0.016), (-0.016, -0.027), (0.036, -0.004), (0.05, 0.026)]
    for s, forma in ((1, izq), (-1, der)):
        if s < 0:
            forma = [(-x, z) for x, z in reversed(forma)]
        kit.prism(f"negro_ojo_{'L' if s > 0 else 'R'}", forma, 0.022, BRASA, loc=(0.07 * s, -0.176, 0.222),
                  rot=(0, 0, 21 * s), parent=c)
    _bufanda(t, c, GRANATE)

    # --- Sombrero --------------------------------------------------------------------------------------
    som = kit.empty("sombrero", loc=(0, 0.01, ALA_Z), rot=SOMBRERO_GIRO, parent=c)
    rig_a = _ala(som, CARBON)
    rig_c, en_copa, peso_copa = _copa(som, CARBON)
    kit.cylinder("negro_cinta", 0.24, 0.228, 0.05, GRANATE, segments=12, loc=(0.001, 0, 0.034), parent=som)
    kit.box("negro_cinta_hebilla", (0.05, 0.016, 0.055), LATON, bevel=0.006, loc=(-0.07, -0.226, 0.036),
            rot=(0, -10, -17), parent=som)
    _remiendo("negro_remiendo_copa_0", en_copa_uv(en_copa), lambda g, s: peso_copa(s), rig_c, som, GRANATE, HILO,
              6, 44, 2.0, 3.9)
    _remiendo("negro_remiendo_copa_1", en_copa_uv(en_copa), lambda g, s: peso_copa(s), rig_c, som, GRANATE, HILO,
              -112, -72, 2.5, 4.3)
    for k, (g, largo) in enumerate(((-66, 0.05), (-80, 0.075), (-95, 0.055))):  # amuletos en el borde, a su derecha
        a = math.radians(g)
        borde = Vector(ala_punto(a, 0.96)) + Vector((0, 0, -ALA_GROSOR))
        _amuleto(f"negro_amuleto_ala_{k}", borde, largo, k + 2, som, rig_a, _peso_ala(a, 1.0), HUESO, CUERO)

    _baston(RAIZ, BRASA, LATON)
    bpy.context.view_layer.update()
    return {n: bpy.data.objects[n] for n in pivotes() + rigs()}


# Runas bordadas en relieve en el bajo de la túnica: (phi en grados, t de 0 cintura a 1 bajo, trazo (u, z) en metros).
RUNAS = (
    (-150, 0.8, ((-0.012, 0.022), (0.0, 0.006), (-0.01, -0.01), (0.012, -0.024), (0.0, -0.034))),
    (-112, 0.74, ((0.0, 0.026), (0.0, 0.0), (0.014, -0.012), (-0.014, -0.012), (0.0, -0.03))),
    (-40, 0.78, ((-0.014, 0.02), (0.012, 0.014), (-0.01, -0.004), (0.014, -0.014), (-0.012, -0.03))),
    (12, 0.8, ((0.0, 0.03), (-0.014, 0.008), (0.012, -0.004), (-0.012, -0.018), (0.0, -0.032))),
    (60, 0.74, ((0.012, 0.024), (-0.012, 0.012), (0.0, -0.004), (0.014, -0.02), (-0.012, -0.03))),
    (108, 0.78, ((-0.012, 0.026), (0.012, 0.012), (0.012, -0.008), (-0.012, -0.012), (0.0, -0.03))),
    (152, 0.8, ((0.0, 0.03), (0.0, 0.008), (-0.014, -0.006), (0.0, 0.008), (0.014, -0.006), (0.0, -0.03))),
)


def _runas(t, en_tunica, peso_tunica, rig_f, laton):
    """Runas de latón en relieve sobre la túnica: trazos de tubo que siguen la tela (misma piel que el faldón)."""
    for k, (g, tt, trazo) in enumerate(RUNAS):
        phi = math.radians(g)
        base = en_tunica(phi, tt, 0.004)
        tang = Vector((math.cos(phi), math.sin(phi), 0.0))
        ruta = [tuple(base + tang * u + Vector((0, 0, z))) for u, z in trazo]
        runa = kit.tube(f"negro_runa_{k}", ruta, [0.0042] * len(ruta), laton, sides=6, estable=True, parent=t)
        kit.piel(runa, rig_f, [peso_tunica(phi, tt)] * len(runa.data.vertices))


def _collar(t, hueso, cuerda):
    """Collar de huesecillos sobre el pecho, bajo la bufanda."""
    n = 9
    for k in range(n):
        a = math.radians(-64 + 128 * k / (n - 1))
        z = 0.168 - 0.058 * math.cos(a * 1.4)
        r = 0.174
        kit.sphere(f"negro_collar_{k}", 0.0105 if k % 2 == 0 else 0.0085, hueso, u=7, v=5,
                   loc=(r * math.sin(a), 0.005 - r * math.cos(a), z), scale=(1, 1, 1.5), parent=t)
    ruta = [(0.172 * math.sin(math.radians(a)), 0.005 - 0.172 * math.cos(math.radians(a)),
             0.168 - 0.058 * math.cos(math.radians(a) * 1.4)) for a in range(-70, 71, 14)]
    kit.tube("negro_collar_cordel", ruta, [0.0035] * len(ruta), cuerda, sides=5, estable=True, parent=t)


def en_copa_uv(en_copa):
    return lambda g, s, sobre=0.0: en_copa(s, g, sobre)


def _amuleto(nombre, arriba, largo, tipo, padre, rig, peso, hueso, cuerda):
    """Cordel con un huesecillo (tipo par) o un diente (impar). Toda la pieza sigue a la tela de la que cuelga."""
    x, y, z = arriba
    hilo = kit.tube(nombre + "_cordel", [(x, y, z + 0.012), (x, y, z - largo * 0.55)], [0.003, 0.003], cuerda, sides=4,
                    parent=padre)
    b = z - largo * 0.5
    if tipo % 2 == 0:
        ruta = [(x, y, b), (x, y, b - 0.008), (x, y, b - 0.03), (x, y, b - 0.04), (x, y, b - 0.046)]
        radios = [0.006, 0.011, 0.005, 0.011, 0.006]
    else:
        ruta = [(x, y, b), (x, y, b - 0.012), (x + 0.004, y, b - 0.03), (x + 0.012, y, b - 0.046)]
        radios = [0.008, 0.012, 0.008, 0.001]
    pieza = kit.tube(nombre, ruta, radios, hueso, sides=6, parent=padre)
    for ob in (hilo, pieza):
        kit.piel(ob, rig, [peso] * len(ob.data.vertices))


def _farolillo(t, laton, esperanza):
    """Jaulita con la llamita de esperanza robada, a su izquierda. Cuelga de una cadena de 2 huesos (rig_farol)."""
    a = math.radians(40)
    r = 0.25
    x, y = r * math.sin(a), 0.005 - r * math.cos(a)
    rig, _ = kit.armadura("rig_farol", {"farol0": [(x * 0.86, y * 0.86, 0.035), (x, y, 0.01), (x, y, -0.093)]}, parent=t)
    piezas = [(kit.tube("negro_farol_asa", [(x * 0.74, y * 0.74, 0.034), (x * 0.95, y * 0.95, 0.036), (x, y, 0.01)],
                        [0.005] * 3, laton, sides=5, parent=t), 1),
              (kit.cylinder("negro_farol_tapa", 0.036, 0.008, 0.026, laton, segments=8, loc=(x, y, -0.001), parent=t), 1),
              (kit.cylinder("negro_farol_base", 0.03, 0.035, 0.014, laton, segments=8, loc=(x, y, -0.086), parent=t), 1),
              (kit.sphere("negro_farol_llama", 0.019, esperanza, u=8, v=6, loc=(x, y, -0.048), scale=(1, 1, 1.45),
                          parent=t), 1)]
    for k in range(5):
        b = 2 * math.pi * k / 5
        bx, by = 0.03 * math.cos(b), 0.03 * math.sin(b)
        piezas.append((kit.tube(f"negro_farol_barra_{k}", [(x + bx, y + by, -0.012), (x + bx * 1.12, y + by * 1.12, -0.048),
                                                           (x + bx, y + by, -0.082)], [0.0036] * 3, laton, sides=4,
                                parent=t), 1))
    for ob, hueso in piezas:
        loc = ob.location.copy()  # las primitivas con «loc» se pasan al marco del torso: la piel las necesita ahí
        esc = ob.scale.copy()
        for v in ob.data.vertices:
            v.co = Vector((v.co.x * esc.x, v.co.y * esc.y, v.co.z * esc.z)) + loc
        ob.location, ob.scale = (0, 0, 0), (1, 1, 1)
        kit.piel(ob, rig, [{f"farol0_{hueso}": 1.0}] * len(ob.data.vertices))


def _mano(m, lado, s, guante, una):
    """Mano grande: palma y cuatro dedos largos que acaban en punta. La derecha se cierra sobre el bastón."""
    kit.box(f"negro_palma_{lado}", (0.088, 0.07, 0.074), guante, bevel=0.02, parent=m)
    for k in range(3):
        x = (k - 1) * 0.03
        if lado == "R":  # abrazan la vara
            ruta = [(x, -0.02, -0.028), (x, -0.064, -0.036), (x * 0.9, -0.08, 0.0), (x * 0.8, -0.054, 0.03)]
        else:  # abiertos en abanico, como garras
            ab = x * 1.5
            ruta = [(x, -0.01, -0.03), (x + ab * 0.35, -0.026, -0.068), (x + ab * 0.6, -0.052, -0.094),
                    (x + ab * 0.75, -0.094, -0.108)]
        _dedo(f"negro_dedo_{lado}_{k}", ruta, guante, una, m)
    if lado == "R":
        ruta = [(0.028, -0.01, 0.0), (0.06, -0.04, 0.012), (0.04, -0.074, 0.02), (0.004, -0.08, 0.026)]
    else:
        ruta = [(-0.028, -0.014, 0.008), (-0.064, -0.042, -0.008), (-0.068, -0.072, -0.022), (-0.056, -0.104, -0.034)]
    _dedo(f"negro_pulgar_{lado}", ruta, guante, una, m)


def _dedo(nombre, ruta, guante, una, m):
    """Dos falanges enguantadas y, saliendo por la punta rota del guante, una uña larga de hueso."""
    kit.tube(nombre, ruta[:3], [0.019, 0.018, 0.0145], guante, sides=6, parent=m)
    a, b = Vector(ruta[2]), Vector(ruta[3])
    kit.tube(nombre + "_una", [a - (b - a) * 0.15, b], [0.0105, 0.001], una, sides=5, parent=m)


def _bufanda(t, c, granate):
    """Dos vueltas gruesas y torcidas (la de arriba, con la cabeza, tapa la boca) y dos puntas sueltas con muelles."""
    def vuelta(nombre, padre, r, z, grueso, ladeo, alto, n=28):
        ruta = []
        for i in range(n + 2):  # los dos últimos aros se montan sobre los primeros: sin rendija
            a = 2 * math.pi * i / n + math.pi
            ruta.append((r * math.sin(a), 0.004 - r * 1.02 * math.cos(a),
                         z + ladeo * math.sin(a) + 0.006 * math.sin(3 * a)))
        radios = [grueso * (1 + 0.1 * math.sin(i * 2.1)) for i in range(n + 2)]
        return kit.tube(nombre, ruta, radios, granate, sides=8, squash=(1.0, alto), estable=True, parent=padre)
    vuelta("negro_bufanda_alta", c, 0.168, 0.068, 0.044, 0.012, 1.0)
    vuelta("negro_bufanda_baja", t, 0.152, 0.222, 0.048, -0.014, 0.9)
    kit.sphere("negro_bufanda_nudo", 0.044, granate, u=6, v=4, loc=(0.135, 0.125, 0.215), scale=(1, 0.8, 1), parent=t)
    cad, tiras = {}, []
    for k, (dx, largo) in enumerate(((0.0, 0.3), (0.05, 0.21))):
        x0, y0 = 0.135 + dx * 0.6, 0.15 - dx * 0.4
        ruta = [(x0, y0, 0.215), (x0 + dx * 0.5 + 0.02, y0 + 0.055, 0.215 - largo * 0.3),
                (x0 + dx + 0.03, y0 + 0.09, 0.215 - largo * 0.68), (x0 + dx * 1.3 + 0.035, y0 + 0.11, 0.215 - largo)]
        cad[f"bufanda{k}"] = ruta
        fina = kit.suavizar(ruta, sub=2)
        tira = kit.tube(f"negro_bufanda_punta_{k}", fina, [0.03, 0.036, 0.04, 0.042, 0.04, 0.034, 0.012], granate, sides=6,
                        squash=(1.0, 0.22), estable=True, parent=t)
        tiras.append((k, tira, len(fina) - 1))
    rig, _ = kit.armadura("rig_bufanda", cad, parent=t)
    for k, tira, n in tiras:
        lados = tira["lados"]
        kit.piel(tira, rig, [{f"bufanda{k}_{i}": w for i, w in kit.tienda(min(v // lados, n) / n * 3, 3).items()}
                             for v in range(len(tira.data.vertices))])


def _baston(raiz, brasa, laton):
    """Raíz nudosa y retorcida; arriba, cuatro raíces se cierran como una garra sobre la brasa."""
    b = kit.empty("baston", parent=bpy.data.objects["mano_R"])
    kit.orient(b, z_dir=medidas()["bast_reposo"], y_hint=(0.0, 1.0, 0.0))
    cy = -0.03  # la vara pasa por dentro del puño
    z0, z1, n = -0.27, 0.62, 17
    ruta, radios = [], []
    for i in range(n + 1):
        f = i / n
        lejos = min(abs(f * (z1 - z0) + z0) / 0.12, 1.0)  # recta donde la agarra
        onda = lejos * (0.4 + 0.6 * f)
        ruta.append((0.026 * onda * math.sin(f * 11), cy + 0.02 * onda * math.cos(f * 8.3), z0 + (z1 - z0) * f))
        radios.append(0.012 + 0.012 * f + (0.006 if i in (3, 10, 14) else 0))
    kit.tube("negro_baston_vara", ruta, radios, raiz, sides=8, estable=True, parent=b)
    for i in (3, 10, 14):  # engarces de latón en los nudos de la vara
        x, y, z = ruta[i]
        kit.cylinder(f"negro_baston_engarce_{i}", radios[i] + 0.007, radios[i] + 0.005, 0.018, laton, segments=10,
                     loc=(x, y, z), parent=b)
        for q in range(3):
            a = 2 * math.pi * q / 3 + i
            kit.sphere(f"negro_baston_remache_{i}_{q}", 0.0062, laton, u=5, v=4,
                       loc=(x + (radios[i] + 0.008) * math.cos(a), y + (radios[i] + 0.008) * math.sin(a), z), parent=b)
    hebra = []
    for i in range(7, n + 1):  # una raíz fina que trepa por la vara
        x, y, z = ruta[i]
        a = i * 1.15
        hebra.append((x + 0.024 * math.cos(a), y + 0.024 * math.sin(a), z))
    kit.tube("negro_baston_hebra", hebra, [0.004] + [0.0085] * (len(hebra) - 2) + [0.006], raiz, sides=4, estable=True, parent=b)
    x, y, z = ruta[-1]
    for k in range(4):  # la garra: raíces de largo desigual
        a = 2 * math.pi * k / 4 + 0.5
        ca, sa = math.cos(a), math.sin(a)
        alto = (0.155, 0.125, 0.17, 0.135)[k]
        garra = [(x + 0.008 * ca, y + 0.008 * sa, z - 0.02), (x + 0.048 * ca, y + 0.048 * sa, z + 0.025),
                 (x + 0.06 * ca, y + 0.06 * sa, z + 0.075), (x + 0.038 * ca, y + 0.038 * sa, z + alto * 0.85),
                 (x + 0.008 * ca, y + 0.008 * sa, z + alto)]
        kit.tube(f"negro_baston_garra_{k}", garra, [0.018, 0.016, 0.013, 0.009, 0.002], raiz, sides=5, estable=True, parent=b)
    piv = kit.empty("brasa", loc=(x, y, z + 0.065), parent=b)
    kit.sphere("negro_baston_brasa", 0.04, brasa, u=7, v=5, parent=piv)


# --- Vistas -----------------------------------------------------------------------------------------

def _suelo(x=0.0, r=0.9):
    kit.cylinder(f"suelo_{x}", r, r, 0.04, kit.material("suelo", "#5E6857", rough=0.95), segments=16, face_front=False,
                 loc=(x, 0, -0.02))


def vistas():
    piv = construir()
    print("TRIANGULOS mago_negro", kit.tri_count(piv["MagoNegro"]))
    if "detalle" in sys.argv:  # en qué se van los triángulos
        mallas = [(sum(len(p.vertices) - 2 for p in o.data.polygons), o.name)
                  for o in piv["MagoNegro"].children_recursive if o.type == "MESH"]
        print("  ", ", ".join(f"{n} {c}" for c, n in sorted(mallas, reverse=True)[:28]))
    _suelo()
    kit.setup_preview(res=640, samples=24, sun=3.8, ambient=1.0)
    for nombre, az, el, ortho, obj in [("frente", 270, 10, 1.6, (-0.05, 0, 0.6)),
                                       ("juego", 225, 35, 1.75, (0, 0, 0.5)),
                                       ("juego_frente", 270, 35, 1.75, (0, 0, 0.5)),
                                       ("juego_izquierda", 315, 35, 1.75, (0, 0, 0.5)),
                                       ("cara", 270, 5, 0.95, (0, -0.1, 0.68)),
                                       ("detalle", 300, 12, 0.8, (0, -0.1, 0.3)),
                                       ("espalda", 90, 14, 1.6, (0, 0, 0.6))]:
        kit.render(kit.camera(f"cam_{nombre}", az, el, target=obj, ortho=ortho), str(PREVIEWS / f"{nombre}.png"))
    print("RENDER OK")


def comparativa():
    """Los cuatro magos juntos desde la cámara del juego: v1, mago negro, túnica v2 del caballero y hechicero oscuro."""
    construir()
    exp = PROYECTO / "arte" / "exportados"
    for x, ruta, solo in [(-1.15, "mago_enemigo/mago_enemigo_v1_animado.glb", None),
                          (1.15, "caballero/caballero_v3_animado.glb", ("mago_", "baston_")),
                          (2.3, "hechicero_oscuro/hechicero_oscuro_v1_animado.glb", None)]:
        antes = set(bpy.data.objects)
        bpy.ops.import_scene.gltf(filepath=str(exp / ruta))
        nuevos = [o for o in bpy.data.objects if o not in antes]
        for o in nuevos:
            if o.type == "MESH" and (o.name.startswith("Icosphere")
                                     or (solo and not o.name.startswith(solo))):
                o.hide_render = True
        grupo = kit.empty(f"grupo_{x}", loc=(x, 0, 0))
        for o in nuevos:
            if o.parent is None:
                o.parent = grupo
    bpy.context.scene.frame_set(1)
    piso = kit.material("suelo", "#5E6857", rough=0.95)
    kit.box("suelo", (14, 14, 0.04), piso, loc=(0.6, 0, -0.02))
    kit.setup_preview(res=1200, samples=24, sun=3.8, ambient=1.0)
    bpy.context.scene.render.resolution_y = 560
    kit.render(kit.camera("cam_comp", 270, 35, target=(0.58, 0, 0.45), ortho=4.8, dist=8), str(PREVIEWS / "comparativa.png"))
    print("RENDER OK")


if __name__ == "__main__":
    PREVIEWS.mkdir(parents=True, exist_ok=True)
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    comparativa() if "comparativa" in args else vistas()
