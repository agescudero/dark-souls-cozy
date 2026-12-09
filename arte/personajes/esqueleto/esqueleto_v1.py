"""Esqueleto v1 — muñeco de entrenamiento. Petición de Álvaro:

«Una copia del caballero, pero con la armadura más gastada, sin yelmo y cabeza de muerto viviente.»

- MISMO muñeco articulado y mismas medidas que el caballero v3 (pivotes con los mismos nombres salvo la raíz),
  así que reutiliza todas sus animaciones: animaciones_v3.py -- personaje esqueleto
- Armadura: hierro sin brillo, óxido, ribetes de bronce apagado en vez de oro; faltan piezas
  (hombrera y muslo derechos), por donde asoma el hueso; un boquete en la coraza deja ver las costillas.
- Cabeza: calavera grande (≈ el tamaño del yelmo) con cuencas oscuras y pupilas que brillan.
- Capa raída y descolorida; espada oxidada; escudo desconchado sin emblema.
- Presupuesto de enemigo común: < 2.000 triángulos.

Variantes (construir(variante)):
- "espada": espada y escudo (el original).
- "arco": el arquero.
- "sin_escudo": como el de espada, pero sin escudo (no se cubre); guantelete vacío en la izquierda.
- "mago": esqueleto cubierto por una túnica morada oscura con capucha, sin nada en las manos (manos de hueso).
  Lanza bolas de fuego (clip «conjurar»). Ojos violetas para distinguirlo de lejos.
"""
import math
import sys
from pathlib import Path

AQUI = Path(__file__).resolve().parent
PROYECTO = AQUI.parents[2]  # carpeta Gaming_Develop
sys.path[:0] = [str(AQUI), str(PROYECTO / "arte" / "kit")]
import bpy  # noqa: E402

import kit  # noqa: E402

OUT = PROYECTO / "arte" / "exportados" / "esqueleto"
PREVIEWS = PROYECTO / "arte" / "previews" / "esqueleto"
OUT.mkdir(parents=True, exist_ok=True)
PREVIEWS.mkdir(parents=True, exist_ok=True)
PIVOTES = ["Esqueleto", "torso", "cabeza", "pierna_R", "pierna_L", "hombro_R", "hombro_L",
           "mano_R", "mano_L", "capa"]
RIGS = ["rig_capa"]


def construir(variante="espada"):
    """Construye el esqueleto en una escena vacía y devuelve pivotes y esqueletos por nombre.

    variante: "espada" (espada y escudo, cuerpo a cuerpo), "arco" (arquero: arco, flecha en la mano y carcaj),
    "sin_escudo" (solo espada) o "mago" (túnica morada, manos vacías).
    """
    kit.reset()
    if variante == "mago":
        return _mago()

    HIERRO = kit.material("hierro", "#5E5B55", rough=0.75, metal=0.3)
    HIERRO_OSC = kit.material("hierro_oscuro", "#38363A", rough=0.8, metal=0.25)
    OXIDO = kit.material("oxido", "#7A4628", rough=0.95)
    BRONCE = kit.material("bronce", "#7D6A3A", rough=0.6, metal=0.35)
    HUESO = kit.material("hueso", "#D9CFB4", rough=0.8)
    HUESO_OSC = kit.material("hueso_oscuro", "#A69A7E", rough=0.85)
    CUENCA = kit.material("cuenca", "#0E0F11", rough=1.0)
    BRILLO = kit.material("brillo", "#9FF0DC", rough=0.5, emit=6.0)
    TELA = (kit.material("tela_verde", "#3E4A34", rough=0.95) if variante == "arco"
            else kit.material("tela", "#5A2421", rough=0.95))
    AZUL = kit.material("azul_gastado", "#3A5068", rough=0.8)
    CUERO = kit.material("cuero_viejo", "#4E3420", rough=0.9)
    HOJA = kit.material("hoja_oxidada", "#8F8B82", rough=0.6, metal=0.4)
    HOJA_OSC = kit.material("acanaladura_oxidada", "#6E5A48", rough=0.8, metal=0.2)

    root = kit.empty("Esqueleto")

    # --- Piernas: la izquierda conserva la armadura; la derecha enseña el hueso --------------------
    for lado, x in (("R", -0.075), ("L", 0.075)):
        p = kit.empty(f"pierna_{lado}", loc=(x, 0, 0.20), parent=root)
        if lado == "L":
            kit.cylinder(f"muslo_{lado}", 0.05, 0.05, 0.10, HIERRO_OSC, loc=(0, 0, -0.05), parent=p)
            kit.sphere(f"rodillera_{lado}", 0.036, HIERRO, u=6, v=4, loc=(0, -0.035, -0.10), parent=p)
            kit.cylinder(f"greba_{lado}", 0.048, 0.048, 0.07, OXIDO, loc=(0, 0, -0.135), parent=p)
        else:
            kit.cylinder(f"femur_{lado}", 0.02, 0.018, 0.10, HUESO, segments=6, loc=(0, 0, -0.05), parent=p)
            kit.sphere(f"rotula_{lado}", 0.03, HUESO, u=6, v=4, loc=(0, -0.01, -0.10), parent=p)
            kit.cylinder(f"tibia_{lado}", 0.018, 0.016, 0.07, HUESO_OSC, segments=6, loc=(0, 0, -0.135), parent=p)
        kit.box(f"escarpe_{lado}", (0.10, 0.16, 0.06), HIERRO_OSC, bevel=0.015,
                loc=(0, -0.02, -0.17), parent=p)

    # --- Torso -------------------------------------------------------------------------------------
    torso = kit.empty("torso", loc=(0, 0, 0.20), parent=root)
    kit.cylinder("faldon", 0.19, 0.155, 0.08, HIERRO_OSC, loc=(0, 0, -0.04), parent=torso)
    kit.cylinder("faldon_ribete", 0.195, 0.195, 0.015, BRONCE, loc=(0, 0, -0.075), parent=torso)
    kit.box("coraza", (0.30, 0.22, 0.22), HIERRO_OSC, bevel=0.04, loc=(0, 0, 0.11), parent=torso)
    peto = [(-0.12, 0.21), (0.12, 0.21), (0.12, 0.09), (0.07, 0.035), (0.0, 0.015),
            (-0.07, 0.035), (-0.12, 0.09)]
    kit.prism("peto_ribete", peto, 0.012, BRONCE, loc=(0, -0.112, 0), parent=torso)
    kit.prism("peto", [(x * 0.82, z * 0.82 + 0.025) for x, z in peto], 0.012, HIERRO,
              loc=(0, -0.12, 0), parent=torso)
    # Boquete en el costado derecho del peto con tres costillas
    kit.box("boquete", (0.075, 0.012, 0.085), CUENCA, loc=(-0.045, -0.13, 0.13), parent=torso)
    for i in range(3):
        kit.box(f"costilla_{i}", (0.085, 0.014, 0.012), HUESO, loc=(-0.045, -0.135, 0.103 + 0.027 * i),
                rot=(0, -8, 0), parent=torso)
    kit.box("mancha_oxido", (0.06, 0.014, 0.045), OXIDO, loc=(0.06, -0.128, 0.06), rot=(0, 20, 0), parent=torso)
    kit.box("cinturon", (0.32, 0.245, 0.04), CUERO, loc=(0, 0, 0.0), parent=torso)
    kit.box("hebilla", (0.05, 0.02, 0.045), BRONCE, loc=(0, -0.128, 0.0), parent=torso)

    # --- Capa raída: como la del caballero, más corta y con el bajo deshilachado -------------------
    capa_piv = kit.empty("capa", loc=(0, 0.18, 0.21), parent=torso)
    FILAS = 7
    filas = []
    for i in range(FILAS):
        t = i / (FILAS - 1)
        z = -0.08 + 0.29 * t
        r = 0.26 - 0.045 * min(t / 0.515, 1) - 0.03 * max(0, (t - 0.515) / 0.485)
        fila = kit.beak_row(z, r, 0.0, 70 + 5 * t, n=4, center_deg=180)
        if i == 0:  # jirones: el bajo sube y baja de una columna a otra
            jir = [0.0, 0.05, 0.01, 0.07, 0.0, 0.06, 0.02, 0.05, 0.0]
            fila = [(x, y, zz + jir[c % len(jir)]) for c, (x, y, zz) in enumerate(fila)]
        filas.append([(x, y - 0.18, zz - 0.21) for x, y, zz in fila])
    C = len(filas[0])
    cadenas_capa = {}
    for k, c in enumerate((0, (C - 1) // 2, C - 1)):
        cadenas_capa[f"capa{k}"] = [filas[r][c] for r in (6, 4, 2, 0)]
    rig_capa, _ = kit.armadura("rig_capa", cadenas_capa, parent=capa_piv)
    tela = kit.band("capa_tela", filas, 0.015, TELA, parent=capa_piv)
    pesos = []
    for v in range(len(tela.data.vertices)):
        rem = v % (FILAS * C)
        r, c = rem // C, rem % C
        s = (FILAS - 1 - r) / 2
        u = c / ((C - 1) / 2)
        d = {}
        for k in range(3):
            wc = max(0.0, 1 - abs(u - k))
            if wc <= 0:
                continue
            for i, wb in kit.tienda(s, 3).items():
                d[f"capa{k}_{i}"] = d.get(f"capa{k}_{i}", 0) + wc * wb
        pesos.append(d)
    kit.piel(tela, rig_capa, pesos)

    # --- Cabeza: calavera ------------------------------------------------------------------------
    cabeza = kit.empty("cabeza", loc=(0, 0, 0.22), parent=torso)
    kit.cylinder("gola", 0.21, 0.17, 0.06, HIERRO_OSC, segments=10, loc=(0, 0, 0.03), parent=cabeza)
    kit.cylinder("gola_ribete", 0.215, 0.215, 0.016, BRONCE, segments=10, loc=(0, 0, 0.008), parent=cabeza)
    kit.cylinder("vertebra", 0.035, 0.035, 0.06, HUESO_OSC, segments=6, loc=(0, 0.02, 0.07), parent=cabeza)
    kit.sphere("craneo", 0.215, HUESO, u=12, v=8, loc=(0, 0.03, 0.27), scale=(1.0, 1.06, 0.92), parent=cabeza)
    # Pómulos y maxilar: una cuña ancha bajo los ojos
    kit.box("maxilar", (0.2, 0.12, 0.07), HUESO, bevel=0.02, loc=(0, -0.1, 0.155), parent=cabeza)
    kit.box("mandibula", (0.17, 0.11, 0.045), HUESO_OSC, bevel=0.015, loc=(0, -0.09, 0.1), rot=(-6, 0, 0),
            parent=cabeza)
    kit.box("boca", (0.15, 0.012, 0.012), CUENCA, loc=(0, -0.157, 0.123), parent=cabeza)
    for i in range(4):  # separaciones entre dientes
        kit.box(f"diente_{i}", (0.006, 0.014, 0.035), CUENCA, loc=(-0.045 + 0.03 * i, -0.158, 0.135),
                parent=cabeza)
    for s in (-1, 1):
        kit.sphere(f"cuenca_{s}", 0.06, CUENCA, u=8, v=6, loc=(0.078 * s, -0.152, 0.265),
                   scale=(1.0, 0.55, 0.85), parent=cabeza)
        kit.sphere(f"pupila_{s}", 0.019, BRILLO, u=6, v=4, loc=(0.075 * s, -0.178, 0.258), parent=cabeza)
    kit.prism("nariz", [(-0.024, -0.025), (0.024, -0.025), (0.0, 0.03)], 0.012, CUENCA,
              loc=(0, -0.183, 0.2), parent=cabeza)
    kit.box("grieta", (0.012, 0.012, 0.12), CUENCA, loc=(0.09, -0.11, 0.39), rot=(30, 25, 0), parent=cabeza)

    # --- Brazos: la hombrera derecha se perdió; ahí asoma el húmero -------------------------------
    hombros = {}
    for lado, s, rot in (("R", -1, (-20, 14, 0)), ("L", 1, (-18, -24, 0))):
        h = kit.empty(f"hombro_{lado}", loc=(0.17 * s, 0, 0.20), rot=rot, parent=torso)
        if lado == "L":
            kit.sphere(f"hombrera_{lado}", 0.09, HIERRO, u=8, v=5, loc=(0.01 * s, 0, 0),
                       scale=(1.1, 1, 0.75), rot=(0, 12, 0), parent=h)
            kit.cylinder(f"brazo_{lado}", 0.042, 0.042, 0.11, HIERRO_OSC, loc=(0.02 * s, 0, -0.08), parent=h)
        else:
            kit.sphere(f"cabeza_humero_{lado}", 0.04, HUESO, u=6, v=4, loc=(0.0, 0, -0.005), parent=h)
            kit.cylinder(f"humero_{lado}", 0.02, 0.018, 0.11, HUESO, segments=6, loc=(0.02 * s, 0, -0.08),
                         parent=h)
        kit.cylinder(f"puno_ribete_{lado}", 0.05, 0.05, 0.02, BRONCE, loc=(0.02 * s, 0, -0.125), parent=h)
        kit.box(f"guantelete_{lado}", (0.085, 0.085, 0.08), OXIDO if lado == "R" else HIERRO_OSC, bevel=0.018,
                loc=(0.02 * s, 0, -0.165), parent=h)
        hombros[lado] = h

    if variante == "arco":
        _arco_y_flecha(hombros, torso, BRONCE, CUERO, HUESO_OSC, HOJA)
        bpy.context.view_layer.update()
        return {n: bpy.data.objects[n] for n in PIVOTES + RIGS}

    # --- Espada oxidada (mismas medidas que la del caballero) ------------------------------------
    mano_r = kit.empty("mano_R", loc=(-0.02, 0, -0.165), parent=hombros["R"])
    kit.cylinder("empunadura", 0.02, 0.02, 0.11, CUERO, face_front=False, parent=mano_r)
    kit.sphere("pomo", 0.031, BRONCE, u=6, v=4, loc=(0, 0, -0.075), parent=mano_r)
    kit.box("guarda", (0.25, 0.04, 0.035), BRONCE, bevel=0.009, loc=(0, 0, 0.075), parent=mano_r)
    kit.prism("hoja", [(-0.0475, 0.09), (0.0475, 0.09), (0.0475, 0.74), (0.0, 0.86), (-0.0475, 0.70)],
              0.018, HOJA, parent=mano_r)
    kit.box("acanaladura", (0.018, 0.0195, 0.5), HOJA_OSC, loc=(0, 0, 0.4), parent=mano_r)
    kit.orient(mano_r, z_dir=(-0.85, -0.45, -0.15), y_hint=(0.0, 1.0, 0.0))

    # --- Escudo desconchado: le falta una esquina y el emblema; una grieta lo cruza --------------
    mano_l = kit.empty("mano_L", loc=(0.02, 0, -0.165), parent=hombros["L"])
    if variante == "sin_escudo":  # la mano izquierda va vacía (el guantelete ya cuelga del brazo)
        bpy.context.view_layer.update()
        return {n: bpy.data.objects[n] for n in PIVOTES + RIGS}
    E = 1.25
    contorno = [(x * E, z * E) for x, z in [(-0.18, 0.18), (0.08, 0.18), (0.18, 0.08), (0.15, -0.10),
                                            (0.085, -0.19), (0.0, -0.24), (-0.085, -0.19),
                                            (-0.15, -0.10), (-0.18, 0.03)]]
    kit.prism("escudo_borde", contorno, 0.034, BRONCE, loc=(0.05, -0.10, 0.08), parent=mano_l)
    kit.prism("escudo_campo", [(x * 0.86, z * 0.86 - 0.01) for x, z in contorno], 0.012, AZUL,
              loc=(0.05, -0.123, 0.08), parent=mano_l)
    kit.box("escudo_grieta", (0.012, 0.008, 0.24), CUENCA, loc=(0.07, -0.131, 0.09), rot=(0, 28, 0),
            parent=mano_l)
    kit.orient(mano_l, z_dir=(0, 0, 1), y_hint=(-0.78, 0.62, 0.0))

    bpy.context.view_layer.update()
    return {n: bpy.data.objects[n] for n in PIVOTES + RIGS}


def _mago():
    """Esqueleto mago: túnica morada oscura de cuerpo entero con capucha, mangas anchas y manos de hueso.

    Mismos pivotes que el resto (mismas animaciones). No tiene capa: su rig_capa es la tela que cuelga de la
    espalda de la capucha (una esclavina corta), para que el muelle de la capa siga sirviendo.
    """
    MORADO = kit.material("tunica_morada", "#3A2048", rough=0.95)
    MORADO_OSC = kit.material("tunica_morada_osc", "#24132E", rough=0.95)
    RIBETE = kit.material("ribete_hueso", "#8C7A9A", rough=0.9)
    HUESO = kit.material("hueso", "#D9CFB4", rough=0.8)
    HUESO_OSC = kit.material("hueso_oscuro", "#A69A7E", rough=0.85)
    CUENCA = kit.material("cuenca", "#0E0F11", rough=1.0)
    BRILLO = kit.material("brillo_violeta", "#D58CFF", rough=0.5, emit=6.0)
    CUERDA = kit.material("cordon", "#6E5A3A", rough=0.9)

    root = kit.empty("Esqueleto")
    # --- Piernas: casi tapadas por la túnica; asoman los pies huesudos --------------------------------
    for lado, x in (("R", -0.075), ("L", 0.075)):
        p = kit.empty(f"pierna_{lado}", loc=(x, 0, 0.20), parent=root)
        kit.cylinder(f"pernera_{lado}", 0.05, 0.055, 0.14, MORADO_OSC, loc=(0, 0, -0.08), parent=p)
        kit.cylinder(f"tibia_{lado}", 0.018, 0.016, 0.05, HUESO_OSC, segments=6, loc=(0, 0, -0.16), parent=p)
        kit.box(f"pie_{lado}", (0.07, 0.13, 0.035), HUESO, bevel=0.012, loc=(0, -0.025, -0.183), parent=p)
    # --- Torso: túnica larga acampanada con cordón ---------------------------------------------------
    torso = kit.empty("torso", loc=(0, 0, 0.20), parent=root)
    kit.cylinder("tunica_falda", 0.25, 0.175, 0.19, MORADO, segments=10, loc=(0, 0, -0.085), parent=torso)
    kit.cylinder("tunica_bajo", 0.255, 0.255, 0.015, RIBETE, segments=10, loc=(0, 0, -0.175), parent=torso)
    kit.cylinder("tunica_pecho", 0.165, 0.145, 0.23, MORADO, segments=10, loc=(0, 0, 0.11), parent=torso)
    kit.box("tunica_costillas", (0.07, 0.012, 0.09), CUENCA, loc=(0, -0.155, 0.14), parent=torso)
    for i in range(3):  # el pecho asoma por la abertura
        kit.box(f"costilla_{i}", (0.075, 0.012, 0.012), HUESO, loc=(0, -0.16, 0.112 + 0.027 * i), parent=torso)
    kit.cylinder("cordon", 0.18, 0.18, 0.025, CUERDA, segments=10, loc=(0, 0, 0.0), parent=torso)
    kit.box("cordon_nudo", (0.03, 0.03, 0.09), CUERDA, loc=(0.06, -0.18, -0.04), rot=(0, 10, 0), parent=torso)
    # Esclavina corta a la espalda (lleva el muelle de la capa)
    capa_piv = kit.empty("capa", loc=(0, 0.17, 0.21), parent=torso)
    FILAS = 5
    filas = []
    for i in range(FILAS):
        t = i / (FILAS - 1)
        z = 0.02 + 0.19 * t
        r = 0.23 - 0.03 * t
        fila = kit.beak_row(z, r, 0.0, 70, n=4, center_deg=180)
        filas.append([(x, y - 0.17, zz - 0.21) for x, y, zz in fila])
    C = len(filas[0])
    cadenas_capa = {f"capa{k}": [filas[r][c] for r in (4, 3, 2, 0)] for k, c in enumerate((0, (C - 1) // 2, C - 1))}
    rig_capa, _ = kit.armadura("rig_capa", cadenas_capa, parent=capa_piv)
    tela = kit.band("capa_tela", filas, 0.015, MORADO_OSC, parent=capa_piv)
    pesos = []
    for v in range(len(tela.data.vertices)):
        rem = v % (FILAS * C)
        r, c = rem // C, rem % C
        s = (FILAS - 1 - r) * 3 / (FILAS - 1)
        u = c / ((C - 1) / 2)
        d = {}
        for k in range(3):
            wc = max(0.0, 1 - abs(u - k))
            if wc <= 0:
                continue
            for i, wb in kit.tienda(s, 3).items():
                d[f"capa{k}_{i}"] = d.get(f"capa{k}_{i}", 0) + wc * wb
        pesos.append(d)
    kit.piel(tela, rig_capa, pesos)
    # --- Cabeza: calavera bajo una capucha abierta por delante ---------------------------------------
    cabeza = kit.empty("cabeza", loc=(0, 0, 0.22), parent=torso)
    kit.cylinder("cuello_tunica", 0.19, 0.17, 0.06, MORADO_OSC, segments=10, loc=(0, 0, 0.03), parent=cabeza)
    kit.sphere("craneo", 0.205, HUESO, u=12, v=8, loc=(0, 0.03, 0.26), scale=(1.0, 1.06, 0.92), parent=cabeza)
    kit.box("maxilar", (0.19, 0.11, 0.065), HUESO, bevel=0.02, loc=(0, -0.095, 0.15), parent=cabeza)
    kit.box("mandibula", (0.16, 0.1, 0.04), HUESO_OSC, bevel=0.015, loc=(0, -0.085, 0.1), rot=(-6, 0, 0),
            parent=cabeza)
    kit.box("boca", (0.14, 0.012, 0.012), CUENCA, loc=(0, -0.15, 0.118), parent=cabeza)
    for s in (-1, 1):
        kit.sphere(f"cuenca_{s}", 0.057, CUENCA, u=8, v=6, loc=(0.074 * s, -0.146, 0.255),
                   scale=(1.0, 0.55, 0.85), parent=cabeza)
        kit.sphere(f"pupila_{s}", 0.019, BRILLO, u=6, v=4, loc=(0.071 * s, -0.171, 0.248), parent=cabeza)
    kit.prism("nariz", [(-0.022, -0.024), (0.022, -0.024), (0.0, 0.028)], 0.012, CUENCA,
              loc=(0, -0.176, 0.192), parent=cabeza)
    # Capucha: bandas alrededor de la nuca y la coronilla (abiertas por delante), con la punta caída atrás
    # (la abertura se estrecha arriba: el borde cae sobre la frente y deja la calavera en penumbra)
    filas = []
    for i in range(10):  # 10 filas de 17 puntos: con menos, la silueta se veía facetada
        t = i / 9
        ang = math.radians(-40 + 125 * t)  # de la mandíbula a la coronilla
        r = 0.245 * math.cos(ang) + 0.03
        z = 0.25 + 0.25 * math.sin(ang)
        filas.append(kit.beak_row(z, max(r, 0.035), 0.0, 138 + 34 * t ** 2, n=8, center_deg=180))
    filas = [[(x, y + 0.02, zz) for x, y, zz in fila] for fila in filas]
    kit.band("capucha", filas, 0.02, MORADO, parent=cabeza)
    kit.sphere("capucha_coronilla", 0.07, MORADO, u=8, v=5, loc=(0, 0.06, 0.49), scale=(1.0, 1.2, 0.6), parent=cabeza)
    kit.tube("capucha_punta", [(0, 0.16, 0.46), (0, 0.26, 0.41), (0, 0.3, 0.32)], [0.06, 0.035, 0.012], MORADO,
             sides=6, parent=cabeza)
    # --- Brazos: mangas anchas y manos de hueso (vacías) --------------------------------------------
    for lado, s, rr in (("R", -1, (-20, 14, 0)), ("L", 1, (-18, -24, 0))):
        h = kit.empty(f"hombro_{lado}", loc=(0.17 * s, 0, 0.20), rot=rr, parent=torso)
        kit.sphere(f"hombro_tela_{lado}", 0.075, MORADO, loc=(0.01 * s, 0, 0), scale=(1.1, 1, 0.85), parent=h)
        kit.cylinder(f"manga_{lado}", 0.05, 0.068, 0.13, MORADO, segments=8, loc=(0.02 * s, 0, -0.08), parent=h)
        kit.cylinder(f"manga_ribete_{lado}", 0.07, 0.07, 0.014, RIBETE, segments=8, loc=(0.02 * s, 0, -0.142),
                     parent=h)
        m = kit.empty(f"mano_{lado}", loc=(0.02 * s, 0, -0.165), parent=h)
        kit.box(f"palma_{lado}", (0.05, 0.03, 0.045), HUESO, bevel=0.008, loc=(0, 0, 0.0), parent=m)
        for i in range(3):
            kit.box(f"dedo_{lado}_{i}", (0.011, 0.011, 0.05), HUESO_OSC, loc=(-0.016 + 0.016 * i, 0, -0.04),
                    parent=m)
    bpy.context.view_layer.update()
    return {n: bpy.data.objects[n] for n in PIVOTES + RIGS}


def _arco_y_flecha(hombros, torso, BRONCE, CUERO, HUESO_OSC, HOJA):
    """Arquero: arco en la mano izquierda, una flecha en la derecha y un carcaj a la espalda.

    En el marco de mano_L el arco va a lo largo de Z (vertical) con la cuerda hacia +Y; así las poses del
    escudo (esc: normal, arriba) sirven para orientarlo: la panza del arco mira hacia la «normal».
    En mano_R la flecha va a lo largo de Z como la hoja de la espada, con la punta en +Z.
    """
    MADERA = kit.material("madera_arco", "#5B3B22", rough=0.85)
    CUERDA = kit.material("cuerda", "#CFC6AE", rough=0.9)
    PLUMA = kit.material("pluma", "#7E2E26", rough=0.9)
    mano_l = kit.empty("mano_L", loc=(0.02, 0, -0.165), parent=hombros["L"])
    L = 0.3
    ruta = [(0.0, 0.11 * (z / L) ** 2, z) for z in [-L + 2 * L * i / 8 for i in range(9)]]
    radios = [0.008, 0.012, 0.016, 0.019, 0.02, 0.019, 0.016, 0.012, 0.008]
    kit.tube("arco", ruta, radios, MADERA, sides=5, parent=mano_l)
    kit.cylinder("arco_agarre", 0.026, 0.026, 0.07, CUERO, segments=6, face_front=False, parent=mano_l)
    kit.box("arco_cuerda", (0.005, 0.005, 2 * L), CUERDA, loc=(0, 0.11, 0), parent=mano_l)
    kit.orient(mano_l, z_dir=(0.45, 0, 1), y_hint=(-0.78, 0.62, 0.0))  # reposo: arco inclinado hacia fuera

    mano_r = kit.empty("mano_R", loc=(-0.02, 0, -0.165), parent=hombros["R"])
    flecha = kit.empty("flecha_mano", parent=mano_r)
    kit.cylinder("flecha_asta", 0.007, 0.007, 0.5, MADERA, segments=4, face_front=False, loc=(0, 0, 0.2),
                 parent=flecha)
    kit.cylinder("flecha_punta", 0.02, 0.0, 0.05, HOJA, segments=4, face_front=False, loc=(0, 0, 0.475),
                 parent=flecha)
    kit.prism("flecha_plumas", [(-0.022, -0.04), (0.022, -0.04), (0.012, 0.03), (-0.012, 0.03)], 0.004, PLUMA,
              loc=(0, 0, 0.0), parent=flecha)
    kit.orient(mano_r, z_dir=(-0.85, -0.45, -0.15), y_hint=(0.0, 1.0, 0.0))

    # Carcaj a la espalda, colgado del torso (se mueve con él), con plumas asomando
    carcaj = kit.cylinder("carcaj", 0.045, 0.04, 0.24, CUERO, segments=6, loc=(0.09, 0.15, 0.17),
                          rot=(-18, 0, -20), parent=torso)
    for i, (dx, dz) in enumerate([(-0.015, 0.0), (0.015, 0.01), (0.0, -0.01)]):
        kit.prism(f"carcaj_pluma_{i}", [(-0.016, 0.0), (0.016, 0.0), (0.0, 0.05)], 0.004, PLUMA,
                  loc=(dx, 0.0, 0.13 + dz), parent=carcaj)
    kit.box("carcaj_correa", (0.3, 0.012, 0.022), CUERO, loc=(0.0, -0.115, 0.13), rot=(0, 35, 0), parent=torso)


if __name__ == "__main__":
    variante = ("arco" if "arquero" in sys.argv else "mago" if "mago" in sys.argv
                else "sin_escudo" if "sin_escudo" in sys.argv else "espada")
    prefijo = {"arco": "arquero_v1", "mago": "mago_v1", "sin_escudo": "sin_escudo_v1"}.get(variante, "v1")
    piv = construir(variante)
    root = piv["Esqueleto"]
    print("TRIANGULOS", kit.tri_count(root))
    SUELO = kit.material("suelo", "#5E6857", rough=0.95)
    kit.cylinder("suelo", 0.9, 0.9, 0.04, SUELO, segments=16, face_front=False, loc=(0, 0, -0.02))
    kit.setup_preview(res=640, samples=24, sun=3.8, ambient=1.0)
    for sufijo, az, el, ortho in [("frente", 280, 14, 2.0), ("juego", 225, 35, 2.1), ("cara", 270, 8, 1.0)]:
        nombre = f"{prefijo}_{sufijo}"
        objetivo = (0, -0.1, 0.62) if sufijo == "cara" else (-0.15, 0, 0.45)
        cam = kit.camera(f"cam_{nombre}", az, el, target=objetivo, ortho=ortho)
        kit.render(cam, str(PREVIEWS / f"{nombre}.png"))
    print("RENDER OK")
