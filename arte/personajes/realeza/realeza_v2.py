"""Realeza v2 (tarea mejora-modelos-realeza: mismo diseño, más rico, hasta 16.000 triángulos) — el rey y la reina, cada uno en dos versiones: antes de la corrupción y corrompido.

Petición de Álvaro:
- Rey oscuro (referencias: rey en sombra con corona de puntas que brillan y ojos blancos; rey con armadura negra
  y oro viejo; rey consumido con corona de púas, pelo lacio y capa harapienta). Antes de la corrupción: «rey de
  cabello plateado, con porte elegante, recio».
- Reina oscura (referencia: reina de pelo negro larguísimo, piel muy pálida, vestido negro con encaje de hombros
  caídos, collares y corona gótica negra). Antes de la corrupción: «muy similar, pero la corona es radiante y el
  traje, azul cobalto intenso y la piel menos pálida».
- Rostros sin ojos ni boca: se perfilan con sombras. Una «L invertida» a cada lado (ceja que baja por el lado de
  la nariz: perfila el ojo y la nariz, que queda entre las dos) y otra más baja que marca la barbilla.

v1.2 (tarea mejora-realeza): ropas como tela: faldón y falda con más muelles y pliegues en el bajo, mangas con
muelles (rey y reina), capa del rey más suelta; el rostro estándar pasa al kit (kit.rostro).

v1.1 (correcciones de Álvaro): cabeza más fina (elipsoide, no bola); sombras del rostro más sutiles y gruesas,
como pinceladas; el pelo, en tiras finas paralelas, cada una con su muelle, más abultado y tapando los flancos de la
cara; piel más clara en las versiones sin corromper; bajo del faldón más alto (se hundía en el suelo).

Cada pareja comparte TODA la base (mismas formas y medidas, mismas piezas): lo que cambia es el color y el
estado de las piezas (corona pulida → negra y de púas; armiño → plumas negras; capa entera → harapienta...).
Las referencias son de ambiente y de idea; los diseños son propios.

Mismo muñeco articulado que el caballero (pivotes con los mismos nombres salvo la raíz), así que usa sus
animaciones. Elementos con muelles (horneados en cada clip por animaciones_v3.py):
  rig_faldon  falda del vestido / faldones del manto (16 cadenas de 3 huesos, con pliegues en el bajo)
  rig_capa    capa del rey (5 cadenas de 3 huesos, con pliegues)
  rig_manga_R/L  mangas de tela (6 cadenas de 2 huesos cada una), colgadas de los hombros
  rig_pelo    el pelo: una cadena de 3 huesos por tira (ver _pelo y animaciones_v3.cadenas())

Uso:  blender --background --python arte/personajes/realeza/realeza_v2.py              # vistas de los cuatro
      blender --background --python arte/personajes/caballero/animaciones_v3.py -- personaje rey   (rey_oscuro,
      reina, reina_oscura)
"""
import math
import sys
from pathlib import Path

AQUI = Path(__file__).resolve().parent
PROYECTO = AQUI.parents[2]
sys.path[:0] = [str(AQUI), str(PROYECTO / "arte" / "kit")]
import bpy  # noqa: E402

import kit  # noqa: E402

PREVIEWS = PROYECTO / "arte" / "previews" / "realeza" / "v2"
VARIANTES = ("rey", "rey_oscuro", "reina", "reina_oscura")
CLIPS = ("reposo", "caminar", "correr")  # los que exporta (ver animaciones_v3.py)
FALDON_CADENAS = 16  # muelles del faldón / falda (animaciones_v3.cadenas() los cuenta en el rig)
CAPA_CADENAS = 5  # muelles de la capa del rey
CARA_S = (0.86, 0.92, 1.07)  # la cabeza no es una bola: más estrecha (x), algo menos honda (y) y más alta (z)


def pivotes(variante):
    raiz = "Rey" if variante.startswith("rey") else "Reina"
    base = [raiz, "torso", "cabeza", "pierna_R", "pierna_L", "hombro_R", "hombro_L", "mano_R", "mano_L"]
    return base + (["capa"] if raiz == "Rey" else [])


def rigs(variante):
    return (["rig_faldon", "rig_pelo", "rig_manga_R", "rig_manga_L"]
            + (["rig_capa"] if variante.startswith("rey") else []))


# --- Medidas (marco de cada pivote), compartidas con animaciones_v3 (colisiones de los muelles) ---------
def medidas(variante):
    rey = variante.startswith("rey")
    return {
        "cara_c": (0.0, -0.005, 0.21),
        "cara_r": 0.19 if rey else 0.178,
        "cara_s": CARA_S,  # escala del elipsoide de la cabeza (rostro y pelo)
        "pelo_r": 0.2 if rey else 0.19,
        # Faldón (marco del torso): de la cintura al bajo; radio arriba y abajo
        "faldon_z": (0.0, -0.128) if rey else (0.02, -0.158),  # el bajo, a 7 y 4 cm del suelo
        "faldon_r": (0.19, 0.25) if rey else (0.15, 0.3),
        # Radio del tronco que no atraviesan capa y melena (marco del torso; arriba, abajo)
        "tronco_r": (0.2, 0.28) if rey else (0.16, 0.25),
        # Cápsula del pie (marco de la pierna: de, a, radio) contra la que choca el faldón: escarpe o zapato
        "pie": (((0, 0.03, -0.17), (0, -0.095, -0.17), 0.062) if rey else ((0, 0.03, -0.177), (0, -0.09, -0.177), 0.055)),
    }


DETALLE = 4.0  # lados de las curvas (kit.DETALLE) mientras se construye: presupuesto de 16.000 triángulos


def construir(variante="rey"):
    anterior = kit.DETALLE
    kit.DETALLE = DETALLE
    try:
        return _construir(variante)
    finally:
        kit.DETALLE = anterior


def _construir(variante):
    kit.reset()
    rey = variante.startswith("rey")
    oscuro = variante.endswith("oscuro") or variante.endswith("oscura")
    M = medidas(variante)
    if rey:
        _rey(oscuro, M)
    else:
        _reina(oscuro, M)
    bpy.context.view_layer.update()
    return {n: bpy.data.objects[n] for n in pivotes(variante) + rigs(variante)}


# =========================================================================================================
# Piezas comunes
# =========================================================================================================

def _corona(c, z, r, alturas, mat, punta=None, gemas=None, ancho=0.03, grosor=0.012, inclina=8.0, alto_aro=0.045,
            nombre="corona", ovalo=(0.9, 0.96)):
    """Corona (marco de la cabeza): aro y una punta por cada altura de «alturas» (repartidas en círculo, la
    primera delante). «punta»: material de la punta (que brilla en la corona oscura del rey). «gemas»: material de
    una piedra en la base de cada punta. «inclina»: grados que se abren hacia fuera. «ovalo»: escala en x e y, para
    que asiente en la cabeza, que es más estrecha que honda."""
    ox, oy = ovalo
    # aro abierto (sin tapas: un cilindro cerrado taparía la cabeza por arriba)
    vuelta = [2 * math.pi * k / 40 for k in range(40)]
    aros = [[(rr * ox * math.sin(a), -0.005 - rr * oy * math.cos(a), zz) for a in vuelta]
            for rr, zz in ((r * 1.04, z - alto_aro / 2), (r * 1.04, z - alto_aro / 2 + 0.012), (r, z + alto_aro / 2))]
    kit.anillo(f"{nombre}_aro", aros, 0.008, mat, radial=True, parent=c)
    n = len(alturas)
    for k, h in enumerate(alturas):
        ph = 360 * k / n
        x, y = r * ox * math.sin(math.radians(ph)), -0.005 - r * oy * math.cos(math.radians(ph))
        base = z + alto_aro / 2 - 0.004
        piv = kit.empty(f"{nombre}_p{k}", loc=(x, y, base), rot=(0, 0, ph), parent=c)
        piv.rotation_euler.rotate_axis("X", math.radians(inclina))
        w = ancho * (0.85 + 0.3 * min(h / 0.12, 1))
        kit.prism(f"{nombre}_punta_{k}", [(-w / 2, 0), (w / 2, 0), (0, h)], grosor, mat, parent=piv)
        if punta is not None:
            kit.prism(f"{nombre}_brillo_{k}", [(-w * 0.16, h * 0.72), (w * 0.16, h * 0.72), (0, h * 1.03)],
                      grosor + 0.006, punta, parent=piv)
        if gemas is not None:
            kit.sphere(f"{nombre}_gema_{k}", 0.011, gemas, u=5, v=3, loc=(0, -grosor / 2 - 0.003, 0.012),
                       parent=piv)


# =========================================================================================================
# El rey
# =========================================================================================================

def _rey(oscuro, M):
    if oscuro:  # corrompido: hierro negro, oro viejo, armiño hecho plumas negras, capa harapienta, pelo ceniza
        METAL = kit.material("metal_rey", "#25252B", rough=0.5, metal=0.45)
        METAL_OSC = kit.material("metal_rey_osc", "#16161A", rough=0.55, metal=0.4)
        ORO = kit.material("oro_rey", "#6E5A2E", rough=0.55, metal=0.5)
        MANTO = kit.material("manto", "#141317", rough=0.95)
        MANTO_OSC = kit.material("manto_osc", "#0C0B0E", rough=1.0)
        CAPA = kit.material("capa_rey", "#100F12", rough=1.0)
        CUELLO = kit.material("plumas", "#0E0D10", rough=1.0)
        PELO = kit.material("pelo_rey", "#8C8A86", rough=0.9)
        PIEL = kit.material("piel_rey", "#9A9792", rough=0.85)
        SOMBRA = kit.material("rostro_sombra", "#3E3C3D", rough=1.0)  # la más honda: dentro brillan los ojos
        CORONA = kit.material("corona_rey", "#121114", rough=0.45, metal=0.5)
        BRILLO = kit.material("brillo_corona", "#E6ECFF", rough=0.4, emit=5.0)
        OJO = kit.material("ojo_rey", "#F2F6FF", rough=0.4, emit=7.0)
        GEMA = None
        CUERO = kit.material("cuero_rey", "#1A1614", rough=0.9)
    else:  # sabio y justo: plata, oro, manto marfil, capa azul real con ribete de oro, armiño, pelo plateado
        METAL = kit.material("metal_rey", "#AEB4BE", rough=0.35, metal=0.6)
        METAL_OSC = kit.material("metal_rey_osc", "#7D838E", rough=0.4, metal=0.55)
        ORO = kit.material("oro_rey", "#D2A23A", rough=0.3, metal=0.65)
        MANTO = kit.material("manto", "#D9D0BD", rough=0.9)
        MANTO_OSC = kit.material("manto_osc", "#B5AA94", rough=0.9)
        CAPA = kit.material("capa_rey", "#1F3F99", rough=0.85)
        CUELLO = kit.material("arminio", "#ECE8E0", rough=0.95)
        PELO = kit.material("pelo_rey", "#CDD1D8", rough=0.75)
        PIEL = kit.material("piel_rey", "#E6C7AE", rough=0.8)
        SOMBRA = kit.material("rostro_sombra", "#A3816E", rough=1.0)
        CORONA = kit.material("corona_rey", "#E0B048", rough=0.25, metal=0.7)
        BRILLO = None
        OJO = None
        GEMA = kit.material("gema_rey", "#C2223A", rough=0.2, emit=0.6)
        CUERO = kit.material("cuero_rey", "#5A3A22", rough=0.85)
    NEGRO = kit.material("motas_arminio", "#151416", rough=1.0)

    root = kit.empty("Rey")
    # --- Piernas: grebas y escarpes (asoman bajo el manto) --------------------------------------------
    for lado, x in (("R", -0.075), ("L", 0.075)):
        p = kit.empty(f"pierna_{lado}", loc=(x, 0, 0.20), parent=root)
        kit.cylinder(f"muslo_{lado}", 0.052, 0.05, 0.1, MANTO_OSC, loc=(0, 0, -0.05), parent=p)
        kit.cylinder(f"greba_{lado}", 0.05, 0.05, 0.075, METAL_OSC, loc=(0, 0, -0.13), parent=p)
        kit.box(f"escarpe_{lado}", (0.10, 0.16, 0.06), METAL_OSC, bevel=0.016, loc=(0, -0.02, -0.17), parent=p)

    # --- Torso: peto con ribete de oro y emblema, cinturón, manto con faldones flexibles ---------------
    t = kit.empty("torso", loc=(0, 0, 0.20), parent=root)
    kit.cylinder("jubon", 0.165, 0.15, 0.24, MANTO, segments=12, loc=(0, 0.005, 0.12), parent=t)
    kit.faldon(t, M, MANTO, ribete=ORO if not oscuro else None, harapos=oscuro, nombre="manto", pliegues=24,
               cadenas=FALDON_CADENAS)
    kit.box("peto", (0.305, 0.275, 0.215), METAL, bevel=0.06, loc=(0, -0.005, 0.12), parent=t)
    # v2: el peto es de lamas de acero escalonadas (cada una un poco más ancha que la de arriba) y el cuello, un gorjal
    for k in range(5):
        kit.cylinder(f"peto_lama_{k}", 0.148 + 0.001 * k, 0.15 + 0.001 * k, 0.042, METAL if k % 2 else METAL_OSC,
                     segments=16, face_front=False, loc=(0, -0.005, 0.04 + 0.04 * k), scale=(1.03, 0.93, 1), parent=t)
    for k in range(2):
        kit.cylinder(f"gorjal_{k}", 0.118 - 0.006 * k, 0.126 - 0.006 * k, 0.03, METAL, segments=14, face_front=False,
                     loc=(0, 0.0, 0.236 + 0.022 * k), parent=t)
    contorno = [(-0.12, 0.215), (0.12, 0.215), (0.12, 0.1), (0.07, 0.045), (0.0, 0.025), (-0.07, 0.045),
                (-0.12, 0.1)]
    kit.prism("peto_ribete", contorno, 0.012, ORO, loc=(0, -0.142, 0), parent=t)
    kit.prism("peto_frente", [(x * 0.84, z * 0.84 + 0.022) for x, z in contorno], 0.012, METAL,
              loc=(0, -0.149, 0), parent=t)
    # emblema: un rombo (en el rey oscuro, del mismo oro viejo)
    kit.prism("emblema", [(0.0, 0.105), (0.03, 0.135), (0.0, 0.165), (-0.03, 0.135)], 0.01, ORO, loc=(0, -0.156, 0), parent=t)
    kit.box("cinturon", (0.345, 0.29, 0.04), CUERO, loc=(0, 0.0, 0.005), parent=t)
    kit.box("hebilla", (0.055, 0.02, 0.05), ORO, bevel=0.006, loc=(0, -0.147, 0.005), parent=t)

    # --- Cuello: armiño (o plumas negras) sobre los hombros --------------------------------------------
    if oscuro:
        for fila, (zf, rf, largo, n) in enumerate(((0.235, 0.2, 0.13, 18), (0.27, 0.17, 0.1, 14))):
            for k in range(n):
                ph = 360 * (k + 0.5 * fila) / n
                piv = kit.empty(f"pluma_piv_{fila}_{k}", loc=(rf * math.sin(math.radians(ph)),
                                                              -rf * math.cos(math.radians(ph)), zf),
                                rot=(0, 0, ph), parent=t)
                piv.rotation_euler.rotate_axis("X", math.radians(118 + 9 * ((k * 7) % 3)))
                l = largo * (0.8 + 0.25 * ((k * 5) % 4) / 3)
                kit.prism(f"pluma_{fila}_{k}", [(-0.03, 0), (0.03, 0), (0.008, l), (-0.004, l * 0.85)], 0.01,
                          CUELLO, parent=piv)
        kit.cylinder("cuello_plumas", 0.2, 0.15, 0.06, CUELLO, segments=12, loc=(0, 0.0, 0.25), parent=t)
    else:
        # abierto por delante (deja ver la barba y el peto): de hombro a hombro por detrás
        angs = [math.radians(48 + 264 * k / 14) for k in range(15)]
        aro = [(0.205 * math.sin(a), -0.205 * math.cos(a), 0.24) for a in angs]
        kit.tube("cuello_arminio", aro, [0.03] + [0.042] * 13 + [0.03], CUELLO, sides=12, squash=(1.0, 0.75), parent=t)
        for k in range(15):  # motas negras del armiño
            ph = math.radians(60 + 240 * k / 14)
            kit.box(f"mota_{k}", (0.012, 0.012, 0.03), NEGRO,
                    loc=(0.25 * math.sin(ph), -0.25 * math.cos(ph), 0.236), rot=(0, 0, math.degrees(ph)), parent=t)
    kit.capa_larga(t, CAPA, ribete=ORO if not oscuro else None, harapos=oscuro, cadenas=CAPA_CADENAS)

    # --- Brazos: hombreras grandes con filo de oro, mangas del manto, guanteletes ----------------------
    for lado, s, rr in (("R", -1, (-12, 10, 0)), ("L", 1, (-12, -10, 0))):
        h = kit.empty(f"hombro_{lado}", loc=(0.17 * s, 0, 0.20), rot=rr, parent=t)
        kit.sphere(f"hombrera_{lado}", 0.088, METAL, u=8, v=6, loc=(0.012 * s, 0, 0.005), scale=(1.15, 1.05, 0.82),
                   parent=h)
        kit.cylinder(f"hombrera_filo_{lado}", 0.095, 0.1, 0.014, ORO, segments=8, loc=(0.012 * s, 0, -0.03),
                     parent=h)
        for k in range(3):  # v2: lamas escalonadas bajo el filo (caben dentro de la hombrera)
            kit.cylinder(f"hombrera_lama_{lado}{k}", 0.088 - 0.004 * k, 0.092 - 0.004 * k, 0.02,
                         METAL if k % 2 == 0 else METAL_OSC, segments=12, face_front=False,
                         loc=(0.012 * s, 0, -0.046 - 0.017 * k), parent=h)
        kit.manga(h, lado, MANTO, 0.054, 0.064, 0.075, -0.025, radio_min=0.058, pliegues=6, amplitud=0.004, puntos=12)
        m = kit.empty(f"mano_{lado}", loc=(0.02 * s, 0, -0.165), parent=h)
        kit.box(f"guantelete_{lado}", (0.07, 0.068, 0.072), METAL_OSC, bevel=0.018, parent=m)
        kit.cylinder(f"guantelete_puno_{lado}", 0.05, 0.046, 0.03, METAL, segments=8, loc=(0, 0, 0.042), parent=m)

    # --- Cabeza: rostro con sombras, pelo, barba, corona ----------------------------------------------
    c = kit.empty("cabeza", loc=(0, 0, 0.22), parent=t)
    C = M["cara_c"]
    kit.rostro(c, M["cara_c"], M["cara_r"], CARA_S, PIEL, SOMBRA, ojo=OJO, ceno=oscuro)
    kit.cabellera("cabellera", c, M, PELO, nuca=128, patillas=106, flequillo=46 if not oscuro else 52)
    # hasta la nuca y por encima de las hombreras; el oscuro, más largo y lacio (le cae por la espalda)
    if oscuro:
        kit.tiras_pelo(c, M, PELO, 30, 52, lambda d: 0.0 + 0.1 * d, abre=0.045, mechones=True)
    else:
        kit.tiras_pelo(c, M, PELO, 30, 54, lambda d: 0.05 + 0.06 * d, mechones=True)
    if oscuro:
        # barba corta y poblada como la del rey sabio, algo más puntiaguda; la boca, en ceño (amenazador)
        kit.tube("barba", [(0, -0.13, 0.07), (0, -0.155, 0.03), (0, -0.172, -0.018), (0, -0.186, -0.058)],
                 [0.062, 0.052, 0.03, 0.004], PELO, sides=16, squash=(1.2, 0.75), parent=c)
        _corona(c, 0.355, 0.15, [0.16, 0.09, 0.13, 0.07, 0.12, 0.08, 0.14, 0.1], CORONA, punta=BRILLO,
                ancho=0.032, inclina=14)
    else:
        # barba corta y poblada, bien recortada, y la melena hasta los hombros
        BARBA = kit.material("barba_rey", "#A9AEB8", rough=0.8)
        kit.tube("barba", [(0, -0.13, 0.07), (0, -0.155, 0.03), (0, -0.17, -0.01), (0, -0.18, -0.04)],
                 [0.062, 0.052, 0.03, 0.008], BARBA, sides=16, squash=(1.2, 0.75), parent=c)
        _corona(c, 0.355, 0.15, [0.1, 0.065, 0.1, 0.065, 0.1, 0.065, 0.1, 0.065], CORONA, gemas=GEMA,
                ancho=0.034, inclina=8)


# =========================================================================================================
# La reina
# =========================================================================================================

def _reina(oscuro, M):
    if oscuro:  # corrompida: vestido negro con encaje negro, piel muy pálida, corona gótica negra
        VESTIDO = kit.material("vestido", "#131217", rough=0.85)
        VESTIDO_OSC = kit.material("vestido_osc", "#0B0A0E", rough=0.9)
        ENCAJE = kit.material("encaje", "#2C2833", rough=0.7, metal=0.2)
        PIEL = kit.material("piel_reina", "#E2DEE4", rough=0.7)
        SOMBRA = kit.material("rostro_sombra", "#A29CAA", rough=1.0)
        CORONA = kit.material("corona_reina", "#141317", rough=0.4, metal=0.55)
        GEMA = kit.material("gema_reina", "#5A1020", rough=0.2, emit=0.4)
        COLLAR = kit.material("collar", "#1E1C22", rough=0.35, metal=0.6)
        COLGANTE = kit.material("colgante", "#3A1018", rough=0.2, emit=0.3)
    else:  # antes de la corrupción: cobalto intenso con plata, piel más cálida, corona radiante
        VESTIDO = kit.material("vestido", "#1F48C8", rough=0.75)
        VESTIDO_OSC = kit.material("vestido_osc", "#14307F", rough=0.85)
        ENCAJE = kit.material("encaje", "#D8DCE6", rough=0.35, metal=0.5)
        PIEL = kit.material("piel_reina", "#F0D3BE", rough=0.7)
        SOMBRA = kit.material("rostro_sombra", "#B98F7C", rough=1.0)
        CORONA = kit.material("corona_reina", "#EBDBA6", rough=0.25, metal=0.7)  # oro platino metálico, sin brillo propio
        GEMA = kit.material("gema_reina", "#7FC4FF", rough=0.1, emit=3.0)
        COLLAR = kit.material("collar", "#D9DDE6", rough=0.3, metal=0.7)
        COLGANTE = kit.material("colgante", "#4FA8FF", rough=0.1, emit=2.0)
    PELO = kit.material("pelo_reina", "#121016", rough=0.6)
    ZAPATO = kit.material("zapato_reina", "#0F0E12", rough=0.6)

    root = kit.empty("Reina")
    for lado, x in (("R", -0.07), ("L", 0.07)):  # bajo la falda solo asoman las puntas de los zapatos
        p = kit.empty(f"pierna_{lado}", loc=(x, 0, 0.20), parent=root)
        kit.cylinder(f"pierna_tela_{lado}", 0.045, 0.04, 0.15, VESTIDO_OSC, loc=(0, 0, -0.085), parent=p)
        kit.box(f"zapato_{lado}", (0.07, 0.13, 0.045), ZAPATO, bevel=0.018, loc=(0, -0.03, -0.177), parent=p)

    # --- Torso: corpiño de hombros caídos con encaje, falda larga con muelles, collares ----------------
    t = kit.empty("torso", loc=(0, 0, 0.20), parent=root)
    kit.cylinder("corpino", 0.15, 0.142, 0.17, VESTIDO, segments=12, loc=(0, 0.005, 0.085), parent=t)
    kit.cylinder("pecho_piel", 0.14, 0.1, 0.07, PIEL, segments=12, loc=(0, 0.005, 0.205), parent=t)
    kit.faldon(t, M, VESTIDO, ribete=ENCAJE, nombre="falda", pliegues=28, cadenas=FALDON_CADENAS)
    kit.cylinder("cintura", 0.155, 0.155, 0.03, VESTIDO_OSC, segments=12, loc=(0, 0.005, 0.02), parent=t)
    # v2: el corpiño lleva ballenas en bandas (a ras de la silueta vieja) y la cintura, gemas engastadas
    for k in range(3):
        kit.cylinder(f"corpino_banda_{k}", 0.147 - 0.004 * k, 0.15 - 0.004 * k, 0.05, VESTIDO_OSC if k % 2 else VESTIDO,
                     segments=16, face_front=False, loc=(0, 0.005, 0.07 + 0.05 * k), parent=t)
    for k in range(9):
        ph = math.radians(-120 + 30 * k)
        kit.sphere(f"cintura_gema_{k}", 0.011, GEMA, u=6, v=4, loc=(0.146 * math.sin(ph), 0.005 - 0.146 * math.cos(ph), 0.02),
                   parent=t)
    # escote: encaje en forma de corazón y una tira que baja por delante
    for k in range(-10, 11):
        ph = math.radians(k * 9)
        z = 0.17 + 0.012 * math.cos(k * math.pi / 5) - 0.02 * math.cos(ph) ** 8
        kit.box(f"encaje_{k}", (0.03, 0.012, 0.03), ENCAJE, loc=(0.153 * math.sin(ph), 0.005 - 0.153 * math.cos(ph), z),
                rot=(0, 45, math.degrees(ph)), parent=t)
    for k in range(5):
        kit.box(f"encaje_tira_{k}", (0.02, 0.01, 0.02), ENCAJE, loc=(0, -0.152, 0.14 - 0.03 * k),
                rot=(0, 45, 0), parent=t)
    # collares: tres vueltas en V y un colgante
    for vuelta, (caida, r) in enumerate(((0.03, 0.108), (0.05, 0.11), (0.07, 0.112), (0.095, 0.114), (0.12, 0.116))):
        ruta = []
        for k in range(-8, 9):
            ph = math.radians(k * 8)
            ruta.append((r * math.sin(ph), 0.005 - r * math.cos(ph) - 0.008, 0.245 - caida * (1 - abs(k) / 8)))
        kit.tube(f"collar_{vuelta}", ruta, [0.005] * len(ruta), COLLAR, sides=8, parent=t)
    kit.prism("colgante", [(-0.014, 0.0), (0.014, 0.0), (0.0, -0.035)], 0.012, COLGANTE, loc=(0, -0.115, 0.15),
              parent=t)

    # --- Brazos: hombros desnudos, mangas largas acampanadas -----------------------------------------
    for lado, s, rr in (("R", -1, (-10, 8, 0)), ("L", 1, (-10, -8, 0))):
        h = kit.empty(f"hombro_{lado}", loc=(0.15 * s, 0, 0.2), rot=rr, parent=t)
        kit.sphere(f"hombro_piel_{lado}", 0.058, PIEL, u=10, v=7, loc=(0.008 * s, 0, 0.0), scale=(1.05, 1, 0.9), parent=h)
        kit.manga(h, lado, VESTIDO, 0.047, 0.09, 0.16, -0.02, radio_min=0.042, pliegues=10, amplitud=0.007, puntos=24)
        kit.cylinder(f"manga_encaje_{lado}", 0.05, 0.05, 0.016, ENCAJE, segments=10, loc=(0.02 * s, 0, -0.025),
                     parent=h)
        for k in range(3):  # v2: puño de encaje en tres vueltas
            kit.cylinder(f"manga_puno_{lado}{k}", 0.083 + 0.004 * k, 0.085 + 0.004 * k, 0.014, ENCAJE, segments=12,
                         face_front=False, loc=(0.02 * s, 0, -0.15 - 0.012 * k), parent=h)
        m = kit.empty(f"mano_{lado}", loc=(0.02 * s, 0, -0.17), parent=h)
        kit.box(f"mano_piel_{lado}", (0.05, 0.05, 0.06), PIEL, bevel=0.016, parent=m)

    # --- Cabeza: rostro con sombras, melena negra larguísima, corona gótica ---------------------------
    c = kit.empty("cabeza", loc=(0, 0, 0.22), parent=t)
    kit.cylinder("cuello", 0.05, 0.045, 0.06, PIEL, segments=8, loc=(0, 0, 0.03), parent=c)
    OJO = kit.material("ojo_reina", "#F2F6FF", rough=0.4, emit=7.0) if oscuro else None  # corrompida: ojos que brillan, como el rey
    kit.rostro(c, M["cara_c"], M["cara_r"], CARA_S, PIEL, SOMBRA, ojo=OJO)
    kit.cabellera("cabellera", c, M, PELO, nuca=130, patillas=112, flequillo=44, ancho_cara=62)
    # larguísimo por la espalda; a los lados, hasta por encima de los hombros desnudos (si no, los atravesaría)
    kit.tiras_pelo(c, M, PELO, 36, 50, lambda d: -0.3 if d < 0.4 else 0.05 + 0.04 * (d - 0.4), abre=0.05, mechones=True)
    # corona gótica: la punta de delante, la más alta; bajan hacia atrás
    n = 10
    alturas = [0.055 + 0.12 * (0.5 + 0.5 * math.cos(2 * math.pi * k / n)) ** 2.2 for k in range(n)]
    _corona(c, 0.345, 0.14, alturas, CORONA, gemas=GEMA, ancho=0.03, inclina=6, nombre="corona")


if __name__ == "__main__":
    sys.path.insert(0, str(PROYECTO / "arte" / "kit"))
    pedidas = [v for v in VARIANTES if v in sys.argv] or list(VARIANTES)
    PREVIEWS.mkdir(parents=True, exist_ok=True)
    for variante in pedidas:
        piv = construir(variante)
        raiz = pivotes(variante)[0]
        print("TRIANGULOS", variante, kit.tri_count(piv[raiz]))
        SUELO = kit.material("suelo", "#5E6857", rough=0.95)
        kit.cylinder("suelo", 0.9, 0.9, 0.04, SUELO, segments=16, face_front=False, loc=(0, 0, -0.02))
        kit.setup_preview(res=640, samples=24, sun=3.8, ambient=1.0)
        for sufijo, az, el, ortho, obj in [("frente", 270, 10, 1.3, (0, 0, 0.47)),
                                           ("juego", 225, 35, 1.4, (0, 0, 0.45)),
                                           ("cara", 270, 4, 0.9, (0, -0.1, 0.64)),
                                           ("espalda", 90, 14, 1.3, (0, 0, 0.47))]:
            cam = kit.camera(f"cam_{sufijo}", az, el, target=obj, ortho=ortho)
            kit.render(cam, str(PREVIEWS / f"{variante}_{sufijo}.png"))
    print("RENDER OK")
