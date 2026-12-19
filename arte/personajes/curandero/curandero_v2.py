"""Curandero v2 — anciano orondo, calvo y de barba blanca (tarea sacerdote-curandero-oscuro).

Petición de Álvaro: «un hombre de frondosa barba blanca, calvo, con pelo blanco solo en la coronilla. Será un hombre
orondo, con una capa que le cubre bien el cuello de colores pardos y grises oscuros».
Decidido en el SPEC: pelo en herradura (lados y nuca), cejas pobladas, barba en tiras con muelles hasta la barriga,
bigote; cuello alto envolvente gris; capa parda; zurrón, tres frascos que brillan suave y ramilletes de hierbas;
manos libres.

Mismo muñeco articulado que el caballero (pivotes con los mismos nombres salvo la raíz, «Curandero»), así que usa sus
animaciones. Rostro estándar (kit.rostro). Elementos con muelles (horneados por animaciones_v3.py):
  rig_faldon       túnica hasta media caña (16 cadenas de 3 huesos)
  rig_capa         capa parda (5 cadenas de 3 huesos)
  rig_manga_R/L    mangas (6 cadenas de 2 huesos cada una)
  rig_pelo         herradura de pelo (una cadena de 3 huesos por tira)
  rig_barba        barba (una cadena de 3 huesos por tira; ver MUELLES)

Uso:  blender --background --python arte/personajes/curandero/curandero_v2.py          # vistas
      blender --background --python arte/personajes/caballero/animaciones_v3.py -- personaje curandero
"""
import math
import sys
from pathlib import Path

AQUI = Path(__file__).resolve().parent
PROYECTO = AQUI.parents[2]
sys.path[:0] = [str(AQUI), str(PROYECTO / "arte" / "kit")]
import bpy  # noqa: E402

import kit  # noqa: E402

PREVIEWS = PROYECTO / "arte" / "previews" / "curandero" / "v2"
CLIPS = ("reposo", "caminar", "correr")  # los que exporta (ver animaciones_v3.py)
FALDON_CADENAS = 16
CAPA_CADENAS = 5
CARA_S = (0.86, 0.92, 1.07)  # el elipsoide del rostro estándar (como la realeza)
# La barriga: elipsoide (marco del torso), bastante más ancho y hondo que el tronco del caballero
BARRIGA_C, BARRIGA_R = (0.0, -0.02, 0.09), (0.2, 0.216, 0.16)
# Cadenas propias que simula animaciones_v3.cadenas(): la barba, como el pelo (primer hueso firme, pegado a la cara;
# los otros, blandos). Choca con la cabeza (pelo_r) y con la barriga y el pecho (tronco_perfil).
MUELLES = {"rig_barba": {"pref": "barba", "rigidez": [0, 0.45, 0.12, 0.08], "amort": 0.1, "grav": 0.5,
                         "colision": "pelo", "arrastre": 0.4}}


def pivotes(variante=None):
    return ["Curandero", "torso", "cabeza", "pierna_R", "pierna_L", "hombro_R", "hombro_L", "mano_R", "mano_L", "capa"]


def rigs(variante=None):
    return ["rig_faldon", "rig_capa", "rig_manga_R", "rig_manga_L", "rig_pelo", "rig_barba"]


def medidas(variante=None):
    """Medidas (marco de cada pivote) que leen las colisiones de los muelles en animaciones_v3."""
    return {
        "cara_c": (0.0, -0.005, 0.21),
        "cara_r": 0.185,
        "cara_s": CARA_S,
        "pelo_r": 0.192,
        "faldon_z": (0.0, -0.1),  # la túnica hasta media caña (el bajo, a 10 cm del suelo)
        "faldon_r": (0.205, 0.25),
        "tronco_r": (0.2, 0.26),
        # perfil del tronco (altura, radio) que no atraviesan barba, pelo y capa: cuello envolvente, pecho, barriga
        "tronco_perfil": ((0.34, 0.15), (0.27, 0.2), (0.2, 0.205), (0.15, 0.222), (0.09, 0.245), (0.0, 0.225),
                          (-0.1, 0.26)),
        "pie": ((0, 0.03, -0.17), (0, -0.095, -0.17), 0.058),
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
    TUNICA = kit.material("curandero_tunica", "#6B5E4E", rough=0.9)
    TUNICA_OSC = kit.material("curandero_tunica_osc", "#4E4438", rough=0.9)
    PARDO = kit.material("curandero_pardo", "#5A4632", rough=0.9)
    GRIS = kit.material("curandero_gris", "#3E3D3A", rough=0.95)
    CUERO = kit.material("curandero_cuero", "#6A4A2E", rough=0.8)
    CUERO_OSC = kit.material("curandero_cuero_osc", "#4A3320", rough=0.85)
    HIERRO = kit.material("curandero_hierro", "#5B5E63", rough=0.5, metal=0.5)
    BLANCO = kit.material("curandero_barba", "#E9E6DF", rough=0.85)
    PIEL = kit.material("piel_curandero", "#E8B9A0", rough=0.8)
    SOMBRA = kit.material("rostro_sombra", "#A2816F", rough=1.0)  # la piel ×0,7
    HIERBA = kit.material("curandero_hierba", "#6E6A3A", rough=0.9)
    HIERBA2 = kit.material("curandero_hierba_seca", "#9A7E45", rough=0.9)
    CORDEL = kit.material("curandero_cordel", "#B59A6A", rough=0.9)
    VIDRIO = kit.material("curandero_vidrio", "#8FA89A", rough=0.15)
    CORCHO = kit.material("curandero_corcho", "#8A6A45", rough=0.9)
    POCIONES = [kit.material(f"curandero_pocion_{n}", c, rough=0.2, emit=0.8)
                for n, c in (("verde", "#5FBF6A"), ("ambar", "#E0A040"), ("roja", "#C04A3A"))]
    M = medidas()

    root = kit.empty("Curandero")
    for lado, x in (("R", -0.085), ("L", 0.085)):  # piernas cortas con botas de cuero gastadas
        p = kit.empty(f"pierna_{lado}", loc=(x, 0, 0.20), parent=root)
        kit.cylinder(f"pierna_tela_{lado}", 0.05, 0.046, 0.12, TUNICA_OSC, loc=(0, 0, -0.06), parent=p)
        kit.cylinder(f"bota_cana_{lado}", 0.052, 0.054, 0.06, CUERO, segments=14, loc=(0, 0, -0.135), parent=p)
        kit.box(f"bota_{lado}", (0.09, 0.15, 0.055), CUERO, bevel=0.02, loc=(0, -0.025, -0.172), parent=p)

    # --- Torso: barriga, túnica hasta media caña, cinturón con zurrón, frascos y hierbas ----------------------
    t = kit.empty("torso", loc=(0, 0, 0.20), parent=root)
    kit.sphere("barriga", 1.0, TUNICA, u=9, v=7, loc=BARRIGA_C, scale=BARRIGA_R, parent=t)
    kit.faldon(t, M, TUNICA, nombre="tunica", pliegues=26, amplitud=0.01, cadenas=FALDON_CADENAS)
    # cinturón bajo la barriga: aro de cuero (algo caído por delante) y hebilla de hierro
    cint = [(0.212 * math.sin(a), -0.02 - 0.228 * math.cos(a), 0.012 - 0.018 * max(math.cos(a), 0))
            for a in [2 * math.pi * k / 20 for k in range(21)]]
    kit.tube("cinturon", cint, [0.0135] * len(cint), CUERO_OSC, sides=8, squash=(1.0, 0.45), parent=t)
    kit.box("hebilla", (0.05, 0.014, 0.04), HIERRO, bevel=0.005, loc=(0, -0.252, -0.004), parent=t)
    # v2: cuentas de hueso y madera ensartadas en una vuelta sobre el cinturón, y las correas del zurrón
    for k in range(14):
        a = math.radians(-100 + 9 * k)
        kit.sphere(f"cuenta_{k}", 0.0105, CUERO if k % 2 else CORCHO, u=6, v=4,
                   loc=(0.212 * math.sin(a), -0.02 - 0.228 * math.cos(a) + 0.002, 0.034), parent=t)
    # zurrón de cuero en la cadera derecha (su derecha: -X), con solapa
    zur = kit.empty("zurron_piv", loc=(-0.205, -0.03, -0.045), rot=(0, 8, -15), parent=t)
    kit.box("zurron", (0.05, 0.11, 0.095), CUERO, bevel=0.015, parent=zur)
    kit.box("zurron_solapa", (0.056, 0.115, 0.04), CUERO_OSC, bevel=0.01, loc=(-0.004, 0, 0.032), parent=zur)
    # tres frascos colgados en la cadera izquierda (+X): vidrio con poción que brilla suave, cuello y tapón
    for k, (ang, pocion) in enumerate(zip((34, 50, 66, 82, 98), POCIONES + POCIONES[:2])):
        a = math.radians(ang)
        piv = kit.empty(f"frasco_piv_{k}", loc=(0.222 * math.sin(a), -0.02 - 0.235 * math.cos(a), -0.05),
                        rot=(0, 0, ang), parent=t)
        kit.cylinder(f"frasco_{k}", 0.021, 0.021, 0.05, pocion, segments=14, loc=(0, 0, -0.008), parent=piv)
        kit.cylinder(f"frasco_cuello_{k}", 0.009, 0.009, 0.022, VIDRIO, segments=10, loc=(0, 0, 0.026), parent=piv)
        kit.cylinder(f"frasco_tapon_{k}", 0.011, 0.01, 0.012, CORCHO, segments=10, loc=(0, 0, 0.042), parent=piv)
    # ramilletes de hierbas secas atados con cordel: dos en el cinturón (delante a la izquierda y detrás)
    for k, (ang, mat) in enumerate(((-40, HIERBA), (150, HIERBA2))):
        a = math.radians(ang)
        _ramillete(f"ramillete_{k}", t, (0.224 * math.sin(a), -0.02 - 0.238 * math.cos(a), -0.02), ang, mat,
                   CORDEL)

    # --- Cuello alto envolvente (gris oscuro, abierto por delante para la barba) y capa parda -----------
    angs = [math.radians(42 + 276 * k / 16) for k in range(17)]
    aro = [(0.165 * math.sin(a), -0.165 * math.cos(a), 0.262) for a in angs]
    kit.tube("cuello_envolvente", aro, [0.04] + [0.058] * 15 + [0.04], GRIS, sides=12, squash=(1.0, 0.85), parent=t)
    kit.capa_larga(t, PARDO, cadenas=CAPA_CADENAS, z_bajo=-0.1, alto=0.31, radio=0.31, abre=84)
    # un ramillete prendido en el borde de la capa (a su izquierda), rígido con el torso
    _ramillete("ramillete_2", t, (0.255, 0.02, 0.17), 95, HIERBA, CORDEL)

    # --- Brazos: hombros, mangas, manos desnudas ------------------------------------------------------
    for lado, s, rr in (("R", -1, (-8, 6, 0)), ("L", 1, (-8, -6, 0))):
        h = kit.empty(f"hombro_{lado}", loc=(0.215 * s, 0, 0.19), rot=rr, parent=t)
        kit.sphere(f"hombro_tela_{lado}", 0.062, TUNICA, u=8, v=6, loc=(0.004 * s, 0, 0.0), scale=(1.0, 1, 0.9),
                   parent=h)
        kit.manga(h, lado, TUNICA, 0.055, 0.07, 0.12, -0.02, radio_min=0.05, pliegues=10, amplitud=0.005, puntos=24)
        for k2 in range(2):  # v2: puño de cuero en la boca de la manga y una correa
            kit.cylinder(f"manga_puno_{lado}{k2}", 0.068 + 0.002 * k2, 0.07 + 0.002 * k2, 0.014, CUERO_OSC, segments=14,
                         face_front=False, loc=(0.02 * s, 0, -0.13 - 0.016 * k2), parent=h)
        m = kit.empty(f"mano_{lado}", loc=(0.02 * s, 0, -0.165), parent=h)
        kit.box(f"mano_piel_{lado}", (0.055, 0.055, 0.06), PIEL, bevel=0.018, parent=m)

    # --- Cabeza: rostro estándar calvo, herradura de pelo, cejas, barba y bigote ---------------------
    c = kit.empty("cabeza", loc=(0, 0, 0.22), parent=t)
    C, R = M["cara_c"], M["cara_r"]
    kit.rostro(c, C, R, CARA_S, PIEL, SOMBRA)
    # herradura: de oreja a oreja por la nuca, corta y rizada hacia fuera en la punta
    kit.tiras_pelo(c, M, BLANCO, 13, 62, lambda d: 0.1 + 0.03 * d, abre=0.035, nombre="pelo", mechones=True,
                   arco=(78, 88, 98, 108))
    # barba frondosa: de mejilla a mejilla por delante, cae abombada sobre el pecho hasta lo alto de la barriga
    kit.tiras_pelo(c, M, BLANCO, 16, 80, lambda d: -0.075 + 0.11 * d ** 1.5, abre=0.07, nombre="barba", mechones=True,
                   arco=(110, 118, 126, 134), frente=True, rig="rig_barba", pref="barba", grosor=0.014)
    # cejas: dos mechones pobladísimos que caen sobre la zona de los ojos (tapan el tramo alto de las L)
    for s in (-1, 1):
        ruta = [kit.en_cabeza(C, R, CARA_S, s * a, C[2] + z, sobre=0.012 + e)
                for a, z, e in ((12, 0.045, 0.0), (26, 0.05, 0.006), (40, 0.042, 0.01), (50, 0.025, 0.008))]
        ruta = [(x + C[0], y + C[1], z) for x, y, z in ruta]
        kit.tube(f"ceja_{s}", ruta, [0.016, 0.022, 0.02, 0.01], BLANCO, sides=10, squash=(1.0, 0.7), parent=c)
    # bigote: dos mechones que nacen bajo la nariz y caen sobre la barba
    for s in (-1, 1):
        ruta = [kit.en_cabeza(C, R, CARA_S, s * a, C[2] + z, sobre=0.01 + e)
                for a, z, e in ((3, -0.045, 0.004), (14, -0.058, 0.012), (24, -0.085, 0.02), (28, -0.115, 0.026))]
        ruta = [(x + C[0], y + C[1], z) for x, y, z in ruta]
        kit.tube(f"bigote_{s}", ruta, [0.014, 0.02, 0.016, 0.006], BLANCO, sides=10, squash=(1.0, 0.75), parent=c)
    bpy.context.view_layer.update()
    return {n: bpy.data.objects[n] for n in pivotes() + rigs()}


def _ramillete(nombre, padre, loc, ang, mat, cordel):
    """Manojo de 4 tallos secos atados con cordel, colgado boca abajo (las hojas, abajo)."""
    piv = kit.empty(nombre, loc=loc, rot=(0, 0, ang), parent=padre)
    for k in range(7):
        a = 2 * math.pi * k / 7
        dx, dy = 0.008 * math.cos(a), 0.008 * math.sin(a)
        largo = 0.075 + 0.012 * ((k * 5) % 3)
        ruta = [(dx * 0.4, dy * 0.4, 0.0), (dx, dy, -0.03), (dx * 2.4, dy * 2.4, -largo)]
        kit.tube(f"{nombre}_tallo_{k}", ruta, [0.004, 0.006, 0.011], mat, sides=6, parent=piv)
    kit.cylinder(f"{nombre}_cordel", 0.01, 0.01, 0.012, cordel, segments=6, loc=(0, 0, -0.012), parent=piv)


if __name__ == "__main__":
    piv = construir()
    print("TRIANGULOS curandero", kit.tri_count(piv["Curandero"]))
    PREVIEWS.mkdir(parents=True, exist_ok=True)
    SUELO = kit.material("suelo", "#5E6857", rough=0.95)
    kit.cylinder("suelo", 0.9, 0.9, 0.04, SUELO, segments=16, face_front=False, loc=(0, 0, -0.02))
    kit.setup_preview(res=640, samples=24, sun=3.8, ambient=1.0)
    for sufijo, az, el, ortho, obj in [("frente", 270, 10, 1.3, (0, 0, 0.45)),
                                       ("juego", 225, 35, 1.4, (0, 0, 0.43)),
                                       ("cara", 270, 4, 0.9, (0, -0.1, 0.6)),
                                       ("espalda", 90, 14, 1.3, (0, 0, 0.45))]:
        cam = kit.camera(f"cam_{sufijo}", az, el, target=obj, ortho=ortho)
        kit.render(cam, str(PREVIEWS / f"curandero_{sufijo}.png"))
    print("RENDER OK")
