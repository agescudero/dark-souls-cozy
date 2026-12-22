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


DETALLE = 3.5  # kit.DETALLE mientras se construye el esqueleto (presupuesto común: 12.000 triángulos)


def construir(variante="espada"):
    anterior = kit.DETALLE
    kit.DETALLE = DETALLE
    try:
        return _construir(variante)
    finally:
        kit.DETALLE = anterior


def _construir(variante="espada"):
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
            _pierna_hueso(p, HUESO, HUESO_OSC, CUERO)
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
    _costillas(torso, HUESO)
    kit.box("mancha_oxido", (0.06, 0.014, 0.045), OXIDO, loc=(0.06, -0.128, 0.06), rot=(0, 20, 0), parent=torso)
    kit.box("cinturon", (0.32, 0.245, 0.04), CUERO, loc=(0, 0, 0.0), parent=torso)
    kit.box("hebilla", (0.05, 0.02, 0.045), BRONCE, loc=(0, -0.128, 0.0), parent=torso)
    _cinturon(torso, CUERO, BRONCE, HUESO)

    # --- Capa raída: como la del caballero, más corta y con el bajo deshilachado -------------------
    capa_piv = kit.empty("capa", loc=(0, 0.18, 0.21), parent=torso)
    FILAS = 11
    filas = []
    for i in range(FILAS):
        t = i / (FILAS - 1)
        z = -0.08 + 0.29 * t
        r = 0.26 - 0.045 * min(t / 0.515, 1) - 0.03 * max(0, (t - 0.515) / 0.485)
        fila = kit.beak_row(z, r - 0.015, 0.0, 70 + 5 * t, n=8, center_deg=180)
        if i == 0:  # jirones: el bajo sube y baja de una columna a otra
            jir = [0.0, 0.05, 0.01, 0.07, 0.0, 0.06, 0.02, 0.05, 0.0]
            fila = [(x, y, zz + jir[c % len(jir)]) for c, (x, y, zz) in enumerate(fila)]
        filas.append([(x, y - 0.18, zz - 0.21) for x, y, zz in fila])
    C = len(filas[0])
    cadenas_capa = {}
    for k, c in enumerate((0, (C - 1) // 2, C - 1)):
        cadenas_capa[f"capa{k}"] = [filas[r][c] for r in (FILAS - 1, round(2 * (FILAS - 1) / 3), round((FILAS - 1) / 3), 0)]
    rig_capa, _ = kit.armadura("rig_capa", cadenas_capa, parent=capa_piv)
    tela = kit.band("capa_tela", filas, 0.015, TELA, parent=capa_piv)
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
    _craneo_detalle(cabeza, HUESO, HUESO_OSC, CUENCA)
    _tasas_y_gola(torso, cabeza, HIERRO_OSC, BRONCE)

    # --- Brazos: la hombrera derecha se perdió; ahí asoma el húmero -------------------------------
    hombros = {}
    for lado, s, rot in (("R", -1, (-20, 14, 0)), ("L", 1, (-18, -24, 0))):
        h = kit.empty(f"hombro_{lado}", loc=(0.17 * s, 0, 0.20), rot=rot, parent=torso)
        if lado == "L":
            kit.sphere(f"hombrera_{lado}", 0.09, HIERRO, u=8, v=5, loc=(0.01 * s, 0, 0),
                       scale=(1.1, 1, 0.75), rot=(0, 12, 0), parent=h)
            kit.cylinder(f"brazo_{lado}", 0.042, 0.042, 0.11, HIERRO_OSC, loc=(0.02 * s, 0, -0.08), parent=h)
            _hombro_laminado(h, lado, HIERRO_OSC, BRONCE)
        else:
            kit.sphere(f"cabeza_humero_{lado}", 0.04, HUESO, u=6, v=4, loc=(0.0, 0, -0.005), parent=h)
            kit.cylinder(f"humero_{lado}", 0.02, 0.018, 0.11, HUESO, segments=6, loc=(0.02 * s, 0, -0.08),
                         parent=h)
            _hueso_roto(h, HUESO, CUERO, s)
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
    _espada(mano_r, CUERO, BRONCE, HOJA, HOJA_OSC, CUENCA)
    kit.orient(mano_r, z_dir=(-0.85, -0.45, -0.15), y_hint=(0.0, 1.0, 0.0))

    # --- Escudo desconchado: le falta una esquina y el emblema; una grieta lo cruza --------------
    mano_l = kit.empty("mano_L", loc=(0.02, 0, -0.165), parent=hombros["L"])
    if variante == "sin_escudo":  # la mano izquierda va vacía (el guantelete ya cuelga del brazo)
        _daga_y_nudillos(torso, hombros["L"], mano_l, BRONCE, CUERO, HOJA, HIERRO_OSC)
        bpy.context.view_layer.update()
        return {n: bpy.data.objects[n] for n in PIVOTES + RIGS}
    _escudo(mano_l, BRONCE, AZUL, CUENCA, CUERO)
    kit.orient(mano_l, z_dir=(0, 0, 1), y_hint=(-0.78, 0.62, 0.0))

    bpy.context.view_layer.update()
    return {n: bpy.data.objects[n] for n in PIVOTES + RIGS}


def _espada(mano_r, cuero, bronce, hoja, hoja_osc, cuenca):
    """La espada oxidada, en el marco de «mano_r» (la comparte el atrezo: atrezo_esqueleto_v1.py)."""
    kit.cylinder("empunadura", 0.02, 0.02, 0.11, cuero, face_front=False, parent=mano_r)
    kit.sphere("pomo", 0.031, bronce, u=6, v=4, loc=(0, 0, -0.075), parent=mano_r)
    kit.box("guarda", (0.25, 0.04, 0.035), bronce, bevel=0.009, loc=(0, 0, 0.075), parent=mano_r)
    kit.prism("hoja", [(-0.0475, 0.09), (0.0475, 0.09), (0.0475, 0.74), (0.0, 0.86), (-0.0475, 0.70)],
              0.018, hoja, parent=mano_r)
    kit.box("acanaladura", (0.018, 0.0195, 0.5), hoja_osc, loc=(0, 0, 0.4), parent=mano_r)
    _espada_detalle(mano_r, cuero, bronce, hoja, cuenca)


def _escudo(mano_l, bronce, azul, cuenca, cuero):
    """El escudo desconchado, en el marco de «mano_l» (lo comparte el atrezo)."""
    E = 1.25
    contorno = [(x * E, z * E) for x, z in [(-0.18, 0.18), (0.08, 0.18), (0.18, 0.08), (0.15, -0.10),
                                            (0.085, -0.19), (0.0, -0.24), (-0.085, -0.19),
                                            (-0.15, -0.10), (-0.18, 0.03)]]
    kit.prism("escudo_borde", contorno, 0.034, bronce, loc=(0.05, -0.10, 0.08), parent=mano_l)
    kit.prism("escudo_campo", [(x * 0.86, z * 0.86 - 0.01) for x, z in contorno], 0.012, azul,
              loc=(0.05, -0.123, 0.08), parent=mano_l)
    kit.box("escudo_grieta", (0.012, 0.008, 0.24), cuenca, loc=(0.07, -0.131, 0.09), rot=(0, 28, 0),
            parent=mano_l)
    _escudo_detalle(mano_l, bronce, azul, cuenca, cuero)


# --- Detalle compartido (tarea mejora-modelos-comunes: presupuesto común de 12.000 triángulos) --------------------
# El cráneo es el mismo en las cuatro variantes (centro y radios de la esfera «craneo» en el marco de «cabeza»).
CRANEO_C = (0.0, 0.03, 0.27)
CRANEO_R = (0.215, 0.228, 0.198)


def _craneo_detalle(cabeza, hueso, hueso_osc, cuenca, craneo_c=CRANEO_C, craneo_r=CRANEO_R, dientes_y=-0.163):
    """Cráneo con relieve: dientes superiores e inferiores, pómulos, arco superciliar y suturas."""
    for i in range(7):  # dientes: la fila de arriba, algo más larga que la de abajo
        x = -0.06 + 0.02 * i
        kit.box(f"diente_sup_{i}", (0.0165, 0.012, 0.024), hueso, bevel=0.0025,
                loc=(x, dientes_y, 0.139), parent=cabeza)
        if 0 < i < 6:
            kit.box(f"diente_inf_{i}", (0.0155, 0.012, 0.02), hueso, bevel=0.0025,
                    loc=(x, dientes_y + 0.004, 0.106), parent=cabeza)
    for s in (-1, 1):  # pómulos
        kit.sphere(f"pomulo_{s}", 0.03, hueso, u=8, v=5, loc=(0.1 * s, -0.125, 0.205), scale=(1.0, 0.8, 0.7),
                   parent=cabeza)
    cx, cy, cz = craneo_c
    rx, ry, rz = craneo_r
    kit.tube("arco_superciliar", [(-0.11, -0.168, 0.318), (-0.055, -0.194, 0.322), (0.055, -0.194, 0.322),
                                  (0.11, -0.168, 0.318)], [0.009, 0.0125, 0.0125, 0.009], hueso, sides=6,
             parent=cabeza)

    def sutura(nombre, y_rel, desde, hasta, giro=0.0):
        s = math.sqrt(max(1 - (y_rel / ry) ** 2, 0.05))
        ruta = []
        for k in range(9):
            a = math.radians(desde + (hasta - desde) * k / 8)
            ruta.append((rx * s * math.sin(a) * 1.006, cy + y_rel + giro * math.sin(a), cz + rz * s * math.cos(a) * 1.006))
        kit.tube(nombre, ruta, [0.0032] * 9, hueso_osc, sides=4, parent=cabeza)
    sutura("sutura_coronal", -0.07, -70, 70, 0.012)
    sutura("sutura_lambdoidea", 0.1, -62, 62, -0.01)
    kit.tube("sutura_sagital", [(0.0, cy - 0.2 + 0.4 * k / 8, cz + rz * 1.006 * math.sqrt(max(1 - ((-0.2 + 0.4 * k / 8) / ry) ** 2, 0.05)))
                                for k in range(9)], [0.0032] * 9, hueso_osc, sides=4, parent=cabeza)


def _costillas(torso, hueso, x0=-0.085, x1=-0.005, y=-0.133, z0=0.092, paso=0.0175, n=5):
    """Costillas curvas que asoman por el boquete del peto, con el esternón."""
    for i in range(n):
        z = z0 + paso * i
        ruta = [(x0, y + 0.004, z + 0.004), (x0 * 0.6 + x1 * 0.4, y - 0.003, z), (x1, y - 0.001, z - 0.003)]
        kit.tube(f"costilla_curva_{i}", ruta, [0.0042, 0.0048, 0.0042], hueso, sides=6, parent=torso)
    kit.box("esternon", (0.01, 0.01, paso * n), hueso, bevel=0.002, loc=(x1 + 0.002, y - 0.002, z0 + paso * (n - 1) / 2),
            parent=torso)


def _tasas_y_gola(torso, cabeza, acero, bronce):
    """Escarcela de láminas bajo el faldón (cortas, para no estorbar a los muslos) y láminas de la gola."""
    for k in range(7):
        a = math.radians(-78 + 26 * k)
        r = 0.205
        kit.box(f"lama_faldon_{k}", (0.066, 0.01, 0.062), acero, bevel=0.009,
                loc=(r * math.sin(a), -r * math.cos(a), -0.105), rot=(8, 0, -math.degrees(a)), parent=torso)
    for k in range(8):
        a = math.radians(-105 + 30 * k)
        r = 0.2
        kit.box(f"lama_gola_{k}", (0.07, 0.01, 0.034), bronce if k % 2 else acero, bevel=0.007,
                loc=(r * math.sin(a), -r * math.cos(a), 0.012), rot=(-14, 0, -math.degrees(a)), parent=cabeza)


def _hombro_laminado(h, lado, acero, bronce):
    for k, (r, z) in enumerate(((0.052, -0.06), (0.05, -0.082), (0.048, -0.104))):
        kit.cylinder(f"lama_brazo_{lado}_{k}", r, r - 0.002, 0.018, bronce if k == 1 else acero, segments=10,
                     loc=(0.02 * (-1 if lado == "R" else 1), 0, z), parent=h)


def _hueso_roto(h, hueso, cuero, s):
    """Brazo derecho de hueso: cabeza del húmero, cúbito y ligaduras de cuero."""
    kit.tube(f"cubito_{s}", [(0.034 * s, 0.0, -0.045), (0.034 * s, 0.004, -0.1), (0.032 * s, 0.0, -0.14)],
             [0.008, 0.01, 0.007], hueso, sides=6, parent=h)
    for k, z in enumerate((-0.05, -0.1)):
        kit.cylinder(f"ligadura_{s}_{k}", 0.026, 0.026, 0.012, cuero, segments=8, loc=(0.02 * s, 0, z), parent=h)


def _pierna_hueso(p, hueso, hueso_osc, cuero):
    """Pierna derecha de hueso: cóndilos, peroné y ligaduras."""
    for k, (r, z) in enumerate(((0.026, -0.0), (0.024, -0.1))):
        kit.sphere(f"condilo_{k}", r, hueso, u=8, v=5, loc=(0, 0, z), parent=p)
    kit.tube("perone", [(0.025, 0.0, -0.1), (0.027, 0.004, -0.14), (0.024, 0.0, -0.17)], [0.007, 0.008, 0.006],
             hueso_osc, sides=5, parent=p)
    for k, z in enumerate((-0.04, -0.12)):
        kit.cylinder(f"ligadura_pierna_{k}", 0.026, 0.024, 0.012, cuero, segments=8, loc=(0, 0, z), parent=p)


def _cinturon(torso, cuero, bronce, hueso):
    """Dos bolsitas junto a la hebilla y un amuleto de hueso colgando."""
    for s in (-1, 1):
        kit.sphere(f"bolsa_{s}", 0.036, cuero, u=6, v=4, loc=(0.078 * s, -0.14, -0.035), scale=(1.0, 0.7, 1.2), parent=torso)
        kit.box(f"bolsa_tapa_{s}", (0.056, 0.014, 0.024), cuero, bevel=0.006, loc=(0.078 * s, -0.155, -0.012), parent=torso)
    kit.tube("amuleto_cordel", [(-0.03, -0.14, -0.02), (-0.03, -0.15, -0.06)], [0.003, 0.003], cuero, sides=4, parent=torso)
    kit.sphere("amuleto_hueso", 0.012, hueso, u=6, v=4, loc=(-0.03, -0.15, -0.068), scale=(1, 1, 1.4), parent=torso)
    kit.box("cinturon_refuerzo", (0.336, 0.26, 0.012), bronce, loc=(0, 0, 0.022), parent=torso)


def _escudo_detalle(mano_l, bronce, azul, cuenca, cuero):
    kit.sphere("escudo_embrazadura", 0.05, bronce, u=6, v=4, loc=(0.05, -0.138, 0.08), scale=(1.0, 0.5, 1.0), parent=mano_l)
    for k, (x, z, giro) in enumerate(((0.05, 0.19, 0), (0.05, -0.03, 0))):
        kit.box(f"escudo_lama_{k}", (0.3, 0.012, 0.03), bronce, bevel=0.008, loc=(x, -0.134, z), rot=(0, giro, 0),
                parent=mano_l)
    for k, x in enumerate((-0.04, 0.05, 0.14)):  # las tablas
        kit.box(f"escudo_tabla_{k}", (0.006, 0.008, 0.36), cuenca, loc=(x, -0.132, 0.08), parent=mano_l)
    kit.box("escudo_abolladura", (0.07, 0.008, 0.05), azul, bevel=0.01, loc=(0.1, -0.133, -0.1), rot=(0, 20, 0),
            parent=mano_l)


def _espada_detalle(mano_r, cuero, bronce, hoja, cuenca):
    for k in range(6):  # el cuero que cubre la empuñadura
        kit.cylinder(f"empunadura_vuelta_{k}", 0.0235, 0.0235, 0.011, cuero, segments=10, loc=(0, 0, -0.045 + 0.0165 * k),
                     parent=mano_r)
    for s in (-1, 1):
        kit.sphere(f"guarda_remate_{s}", 0.02, bronce, u=8, v=5, loc=(0.125 * s, 0, 0.075), parent=mano_r)
    for k, z in enumerate((0.3, 0.46, 0.6, 0.71)):  # mellas del filo
        kit.prism(f"hoja_mella_{k}", [(-0.012, -0.008), (0.012, -0.008), (0.0, 0.012)], 0.02, cuenca,
                  loc=(0.0475 * (1 if k % 2 else -1), 0, z), rot=(0, 0, 90 if k % 2 else -90), parent=mano_r)
    kit.box("guarda_ribete", (0.06, 0.044, 0.012), bronce, bevel=0.004, loc=(0, 0, 0.098), parent=mano_r)




def _daga_y_nudillos(torso, hombro_l, mano_l, bronce, cuero, hoja, acero):
    """Sin escudo: daga horizontal en la espalda baja y placas en los nudillos del guantelete vacío."""
    d = kit.empty("daga", loc=(0.0, 0.142, -0.005), rot=(0, 0, 90), parent=torso)
    kit.box("daga_vaina", (0.05, 0.026, 0.2), cuero, bevel=0.008, loc=(0, 0, 0.0), parent=d)
    kit.box("daga_boca", (0.056, 0.03, 0.022), bronce, bevel=0.005, loc=(0, 0, 0.11), parent=d)
    kit.cylinder("daga_empunadura", 0.014, 0.014, 0.08, cuero, segments=8, loc=(0, 0, 0.16), parent=d)
    kit.sphere("daga_pomo", 0.02, bronce, u=8, v=5, loc=(0, 0, 0.21), parent=d)
    kit.prism("daga_hoja", [(-0.018, 0.0), (0.018, 0.0), (0.0, -0.1)], 0.008, hoja, loc=(0, 0, -0.12), parent=d)
    for k in range(4):
        kit.box(f"nudillo_{k}", (0.018, 0.012, 0.02), acero, bevel=0.004, loc=(0.02 + 0.0 * k - 0.03 + 0.02 * k, -0.047, -0.2),
                parent=hombro_l)


def _tunica_detalle(torso, morado, morado_osc, ribete, cuerda, hueso):
    """Pliegues, jirones del bajo, borlas y cuentas de hueso de la túnica del mago."""
    for k in range(12):
        a = math.radians(30 * k + 8)
        r_alto, r_bajo = 0.178, 0.256
        kit.tube(f"tunica_pliegue_{k}", [(r_alto * math.sin(a), -r_alto * math.cos(a), 0.0),
                                         (0.215 * math.sin(a), -0.215 * math.cos(a), -0.09),
                                         (r_bajo * math.sin(a), -r_bajo * math.cos(a), -0.17)],
                 [0.006, 0.01, 0.009], morado, sides=5, parent=torso)
        b = math.radians(30 * k + 23)
        kit.prism(f"tunica_jiron_{k}", [(-0.026, 0.0), (0.026, 0.0), (0.012, -0.04 - 0.012 * (k % 3)), (-0.01, -0.03)],
                  0.012, morado_osc, loc=(0.255 * math.sin(b), -0.255 * math.cos(b), -0.17), rot=(0, 0, -math.degrees(b)),
                  parent=torso)
    for s, dz in ((1, 0.0), (-1, 0.03)):  # borlas del cordón
        kit.tube(f"borla_cordel_{s}", [(0.06 + 0.012 * s, -0.19, -0.05), (0.06 + 0.02 * s, -0.2, -0.1 - dz)],
                 [0.005, 0.005], cuerda, sides=5, parent=torso)
        kit.sphere(f"borla_{s}", 0.017, ribete, u=8, v=5, loc=(0.06 + 0.02 * s, -0.2, -0.115 - dz), scale=(1, 1, 1.3),
                   parent=torso)
    for k in range(9):  # cuentas de hueso en el bajo (las manos no llegan: en el cordón sobresalían de él)
        a = math.radians(-76 + 19 * k)
        kit.sphere(f"cuenta_{k}", 0.011, hueso, u=6, v=4,
                   loc=(0.262 * math.sin(a), -0.262 * math.cos(a), -0.172), parent=torso)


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
    _costillas(torso, HUESO, x0=-0.036, x1=0.0, y=-0.16, z0=0.1, paso=0.0175, n=5)  # el pecho asoma por la abertura
    _costillas(torso, HUESO, x0=0.036, x1=0.0, y=-0.16, z0=0.1, paso=0.0175, n=5)
    _tunica_detalle(torso, MORADO, MORADO_OSC, RIBETE, CUERDA, HUESO)
    kit.cylinder("cordon", 0.18, 0.18, 0.025, CUERDA, segments=10, loc=(0, 0, 0.0), parent=torso)
    kit.box("cordon_nudo", (0.03, 0.03, 0.09), CUERDA, loc=(0.06, -0.18, -0.04), rot=(0, 10, 0), parent=torso)
    # Esclavina corta a la espalda (lleva el muelle de la capa)
    capa_piv = kit.empty("capa", loc=(0, 0.17, 0.21), parent=torso)
    FILAS = 9
    filas = []
    for i in range(FILAS):
        t = i / (FILAS - 1)
        z = 0.02 + 0.19 * t
        r = 0.23 - 0.03 * t
        fila = kit.beak_row(z, r, 0.0, 70, n=8, center_deg=180)
        filas.append([(x, y - 0.17, zz - 0.21) for x, y, zz in fila])
    C = len(filas[0])
    cadenas_capa = {f"capa{k}": [filas[r][c] for r in (FILAS - 1, round(0.75 * (FILAS - 1)), round(0.5 * (FILAS - 1)), 0)]
                    for k, c in enumerate((0, (C - 1) // 2, C - 1))}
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
    _craneo_detalle(cabeza, HUESO, HUESO_OSC, CUENCA, craneo_c=(0.0, 0.03, 0.26), craneo_r=(0.205, 0.2173, 0.1886),
                    dientes_y=-0.155)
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
    for s in (0, -1):  # ribete de hueso a lo largo del borde de la capucha
        kit.tube(f"capucha_ribete_{s}", [fila[s] for fila in filas], [0.011] * len(filas), RIBETE, sides=6, parent=cabeza)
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
        for k in range(6):  # pliegues de la manga
            a = math.radians(60 * k + 20)
            kit.tube(f"manga_pliegue_{lado}_{k}", [(0.02 * s + 0.055 * math.sin(a), -0.055 * math.cos(a), -0.03),
                                                    (0.02 * s + 0.062 * math.sin(a), -0.062 * math.cos(a), -0.09),
                                                    (0.02 * s + 0.072 * math.sin(a), -0.072 * math.cos(a), -0.138)],
                     [0.006, 0.008, 0.007], MORADO, sides=5, parent=h)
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
    ruta = [(0.0, 0.11 * (z / L) ** 2, z) for z in [-L + 2 * L * i / 16 for i in range(17)]]
    radios = kit.interpolar([0.008, 0.012, 0.016, 0.019, 0.02, 0.019, 0.016, 0.012, 0.008], sub=2)
    kit.tube("arco", ruta, radios, MADERA, sides=8, parent=mano_l)
    for s in (-1, 1):  # muescas de la cuerda
        kit.sphere(f"arco_muesca_{s}", 0.011, CUERO, u=6, v=4, loc=(0.0, 0.11 + 0.003, L * s), parent=mano_l)
    for k in range(4):  # el cuero que forra el agarre
        kit.cylinder(f"arco_agarre_vuelta_{k}", 0.0285, 0.0285, 0.012, CUERO, segments=8, loc=(0, 0, -0.027 + 0.018 * k),
                     parent=mano_l)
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
    for k in range(6):  # el resto de las flechas: astas y plumas asomando del carcaj
        dx, dy = 0.022 * math.cos(k * 1.05), 0.022 * math.sin(k * 1.05)
        kit.tube(f"carcaj_asta_{k}", [(dx, dy, 0.08), (dx, dy, 0.15), (dx * 1.1, dy * 1.1, 0.2)], [0.0035, 0.0035, 0.0035], MADERA,
                 sides=5, parent=carcaj)
        for q in (-1, 1):
            kit.prism(f"carcaj_vana_{k}_{q}", [(0.0, 0.0), (0.014 * q, 0.01), (0.012 * q, 0.045), (0.0, 0.06)], 0.003, PLUMA,
                      loc=(dx, dy, 0.14), parent=carcaj)
    for k in range(7):  # láminas de cuero de la bandolera
        x = -0.12 + 0.24 * k / 6
        kit.box(f"correa_lama_{k}", (0.034, 0.016, 0.026), CUERO, bevel=0.006, loc=(x, -0.118, 0.13 - 0.7 * x),
                rot=(0, 35, 0), parent=torso)


if __name__ == "__main__":
    variante = ("arco" if "arquero" in sys.argv else "mago" if "mago" in sys.argv
                else "sin_escudo" if "sin_escudo" in sys.argv else "espada")
    prefijo = {"arco": "arquero_v1", "mago": "mago_v1", "sin_escudo": "sin_escudo_v1"}.get(variante, "v1")
    piv = construir(variante)
    root = piv["Esqueleto"]
    print("TRIANGULOS", kit.tri_count(root))
    if "detalle" in sys.argv:  # en qué se van los triángulos
        mallas = sorted(((sum(len(p.vertices) - 2 for p in o.data.polygons), o.name)
                         for o in root.children_recursive if o.type == "MESH"), reverse=True)
        print("  ", ", ".join(f"{n} {c}" for c, n in mallas[:30]))
    SUELO = kit.material("suelo", "#5E6857", rough=0.95)
    kit.cylinder("suelo", 0.9, 0.9, 0.04, SUELO, segments=16, face_front=False, loc=(0, 0, -0.02))
    kit.setup_preview(res=640, samples=24, sun=3.8, ambient=1.0)
    for sufijo, az, el, ortho in [("frente", 280, 14, 2.0), ("juego", 225, 35, 2.1), ("cara", 270, 8, 1.0)]:
        nombre = f"{prefijo}_{sufijo}"
        objetivo = (0, -0.1, 0.62) if sufijo == "cara" else (-0.15, 0, 0.45)
        cam = kit.camera(f"cam_{nombre}", az, el, target=objetivo, ortho=ortho)
        kit.render(cam, str(PREVIEWS / f"{nombre}.png"))
    print("RENDER OK")
