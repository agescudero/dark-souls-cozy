"""Caballero v3 — cambios pedidos por el director de arte (Álvaro):

- Espada y escudo más grandes.
- Reposo: la espada ya no va hacia arriba "como un cirio"; va hacia fuera y algo caída.
- Penacho y capa flexibles: son mallas con huesos (pesos calculados por código), no piezas rígidas.
  Su movimiento secundario se simula y se hornea en animaciones_v3.py.
"""
import math
import sys
from pathlib import Path

AQUI = Path(__file__).resolve().parent
PROYECTO = AQUI.parents[2]  # carpeta Gaming_Develop
sys.path[:0] = [str(AQUI), str(PROYECTO / "arte" / "kit")]
import bpy  # noqa: E402
from mathutils import Vector  # noqa: E402

import kit  # noqa: E402

OUT = PROYECTO / "arte" / "exportados" / "caballero"
PREVIEWS = PROYECTO / "arte" / "previews" / "caballero"
OUT.mkdir(parents=True, exist_ok=True)
PREVIEWS.mkdir(parents=True, exist_ok=True)
PIVOTES = ["Caballero", "torso", "cabeza", "pierna_R", "pierna_L", "hombro_R", "hombro_L",
           "mano_R", "mano_L", "capa"]
RIGS = ["rig_penacho", "rig_capa"]


DETALLE = 3.0  # lados de las curvas (kit.DETALLE) mientras se construye el caballero: presupuesto de 20.000 triángulos


def construir():
    """Construye el caballero en una escena vacía y devuelve pivotes y esqueletos por nombre."""
    anterior = kit.DETALLE
    kit.DETALLE = DETALLE
    try:
        return _construir()
    finally:
        kit.DETALLE = anterior


def _construir():
    kit.reset()

    ACERO = kit.material("acero", "#6A717C", rough=0.42, metal=0.45)
    ACERO_OSC = kit.material("acero_oscuro", "#3B4049", rough=0.45, metal=0.4)
    ACERO_NEGRO = kit.material("acero_negro", "#26292F", rough=0.5, metal=0.35)
    ORO = kit.material("oro", "#C8962E", rough=0.35, metal=0.55)
    ROJO = kit.material("rojo", "#A3211C", rough=0.85)
    ROJO_OSC = kit.material("rojo_oscuro", "#6E1512", rough=0.9)
    AZUL = kit.material("azul_escudo", "#2C5B91", rough=0.6)
    CUERO = kit.material("cuero", "#6A4122", rough=0.85)
    CUERO_OSC = kit.material("cuero_oscuro", "#33221A", rough=0.9)
    HOJA = kit.material("hoja", "#C9CED4", rough=0.25, metal=0.6)
    HOJA_OSC = kit.material("acanaladura", "#8A919A", rough=0.3, metal=0.6)
    NEGRO = kit.material("rendija", "#0E0F11", rough=1.0)

    root = kit.empty("Caballero")

    # --- Piernas ---------------------------------------------------------------
    for lado, x in (("R", -0.075), ("L", 0.075)):
        p = kit.empty(f"pierna_{lado}", loc=(x, 0, 0.20), parent=root)
        kit.cylinder(f"muslo_{lado}", 0.05, 0.05, 0.10, ACERO_NEGRO, loc=(0, 0, -0.05), parent=p)
        kit.sphere(f"rodillera_{lado}", 0.036, ACERO, loc=(0, -0.035, -0.10), parent=p)
        kit.cylinder(f"greba_{lado}", 0.048, 0.048, 0.07, ACERO_OSC, loc=(0, 0, -0.135), parent=p)
        kit.box(f"escarpe_{lado}", (0.10, 0.16, 0.06), ACERO_OSC, bevel=0.015,
                loc=(0, -0.02, -0.17), parent=p)
        # Presupuesto 20.000: muslera, rodillera con placa, greba con arista y escarpe de láminas con puntera
        kit.cylinder(f"muslera_{lado}", 0.056, 0.056, 0.028, ACERO_OSC, face_front=False, loc=(0, 0, -0.012), parent=p)
        kit.cylinder(f"muslo_aro_{lado}", 0.053, 0.053, 0.012, ORO, face_front=False, loc=(0, 0, -0.09), parent=p)
        kit.box(f"rodillera_placa_{lado}", (0.07, 0.03, 0.05), ACERO_OSC, bevel=0.012, loc=(0, -0.05, -0.10), parent=p)
        for k, z in enumerate((-0.118, -0.152)):
            kit.cylinder(f"greba_aro{k}_{lado}", 0.052, 0.052, 0.012, ACERO, face_front=False, loc=(0, 0, z), parent=p)
        kit.box(f"greba_arista_{lado}", (0.014, 0.02, 0.07), ACERO, bevel=0.005, loc=(0, -0.05, -0.135), parent=p)
        for k, y in enumerate((-0.05, -0.02, 0.01)):
            kit.box(f"escarpe_lama{k}_{lado}", (0.095, 0.03, 0.014), ACERO, bevel=0.005, loc=(0, y, -0.192), parent=p)
        kit.sphere(f"puntera_{lado}", 0.04, ACERO_OSC, loc=(0, -0.09, -0.17), scale=(1.1, 1.3, 0.7), parent=p)

    # --- Torso -----------------------------------------------------------------
    torso = kit.empty("torso", loc=(0, 0, 0.20), parent=root)
    kit.cylinder("faldon", 0.19, 0.155, 0.08, ACERO_OSC, loc=(0, 0, -0.04), parent=torso)
    kit.cylinder("faldon_ribete", 0.195, 0.195, 0.015, ORO, loc=(0, 0, -0.075), parent=torso)
    kit.box("coraza", (0.30, 0.22, 0.22), ACERO_OSC, bevel=0.04, loc=(0, 0, 0.11), parent=torso)
    peto = [(-0.12, 0.21), (0.12, 0.21), (0.12, 0.09), (0.07, 0.035), (0.0, 0.015),
            (-0.07, 0.035), (-0.12, 0.09)]
    kit.prism("peto_ribete", peto, 0.012, ORO, loc=(0, -0.112, 0), parent=torso)
    kit.prism("peto", [(x * 0.82, z * 0.82 + 0.025) for x, z in peto], 0.012, ACERO,
              loc=(0, -0.12, 0), parent=torso)
    kit.box("cinturon", (0.32, 0.245, 0.04), CUERO, loc=(0, 0, 0.0), parent=torso)
    kit.box("hebilla", (0.05, 0.02, 0.045), ORO, loc=(0, -0.128, 0.0), parent=torso)
    # Presupuesto 20.000: faldón de placas, gorguera, cresta del peto y bolsas
    for k in range(-4, 5):
        fi = math.radians(k * 17.0)
        r_f = 0.198
        kit.box(f"faldon_placa{k}", (0.07, 0.014, 0.085), ACERO, bevel=0.009,
                loc=(r_f * math.sin(fi), -r_f * math.cos(fi), -0.075), rot=(0, 0, math.degrees(fi)), parent=torso)
    for k in range(-4, 5):  # segunda hilera de placas, más larga y desfasada
        fi = math.radians(k * 17.0 + 8.5)
        kit.box(f"faldon_placa_baja{k}", (0.072, 0.014, 0.06), ACERO_OSC, bevel=0.009,
                loc=(0.2 * math.sin(fi), -0.2 * math.cos(fi), -0.11), rot=(0, 0, math.degrees(fi)), parent=torso)
    for k in range(-5, 5):  # tercera hilera, más corta
        fi = math.radians(k * 17.0 + 4.0)
        kit.box(f"faldon_placa_baja2{k}", (0.07, 0.013, 0.05), ACERO, bevel=0.008,
                loc=(0.203 * math.sin(fi), -0.203 * math.cos(fi), -0.135), rot=(0, 0, math.degrees(fi)), parent=torso)
    for k, (z, w) in enumerate(((0.175, 0.17), (0.14, 0.16), (0.105, 0.14), (0.07, 0.11))):  # lamas del peto
        kit.box(f"peto_lama{k}", (w, 0.012, 0.026), ACERO_OSC, bevel=0.005, loc=(0, -0.134, z), parent=torso)
    for k, z in enumerate((0.19, 0.15, 0.11, 0.07)):  # lamas del espaldar
        kit.box(f"espaldar_lama{k}", (0.23, 0.012, 0.03), ACERO_OSC, bevel=0.005, loc=(0, 0.131, z), parent=torso)
    for k in range(-5, 6):  # la espalda lleva también faldón
        fi = math.radians(180 + k * 17.0)
        kit.box(f"faldon_trasero{k}", (0.07, 0.014, 0.085), ACERO_OSC, bevel=0.009,
                loc=(0.198 * math.sin(fi), -0.198 * math.cos(fi), -0.08), rot=(0, 0, math.degrees(fi)), parent=torso)
    kit.box("espaldar", (0.25, 0.016, 0.19), ACERO, bevel=0.02, loc=(0, 0.115, 0.115), parent=torso)
    kit.box("espaldar_cresta", (0.016, 0.014, 0.17), ORO, bevel=0.005, loc=(0, 0.128, 0.115), parent=torso)
    kit.cylinder("gorguera", 0.175, 0.19, 0.03, ACERO, face_front=False, loc=(0, 0, 0.215), parent=torso)
    kit.box("peto_cresta", (0.016, 0.014, 0.17), ORO, bevel=0.005, loc=(0, -0.138, 0.115), parent=torso)
    for lado, s in (("R", -1), ("L", 1)):
        kit.box(f"bolsa_{lado}", (0.06, 0.04, 0.075), CUERO_OSC, bevel=0.012, loc=(0.12 * s, -0.13, -0.045), parent=torso)
        kit.box(f"bolsa_solapa_{lado}", (0.066, 0.044, 0.03), CUERO, bevel=0.01, loc=(0.12 * s, -0.132, -0.018), parent=torso)
        kit.sphere(f"bolsa_cierre_{lado}", 0.01, ORO, u=6, v=4, loc=(0.12 * s, -0.158, -0.03), parent=torso)
        kit.box(f"costado_placa_{lado}", (0.012, 0.15, 0.17), ACERO, bevel=0.006, loc=(0.152 * s, 0, 0.12), parent=torso)

    # --- Capa flexible: 7 filas x 9 columnas, 3 cadenas de 3 huesos ------------
    capa_piv = kit.empty("capa", loc=(0, 0.18, 0.21), parent=torso)
    FILAS = 13  # presupuesto 20.000: tela con más filas y columnas (antes 7 × 9); los huesos y pesos no cambian
    filas = []
    for i in range(FILAS):
        t = i / (FILAS - 1)                     # 0 abajo, 1 arriba
        z = -0.12 + 0.33 * t
        r = 0.26 - 0.045 * min(t / 0.515, 1) - 0.03 * max(0, (t - 0.515) / 0.485)
        span = 70 + 5 * t
        fila = kit.beak_row(z, r, 0.0, span, n=8, center_deg=180)
        filas.append([(x, y - 0.18, zz - 0.21) for x, y, zz in fila])
    C = len(filas[0])
    cadenas_capa = {}
    for k, c in enumerate((0, (C - 1) // 2, C - 1)):
        cadenas_capa[f"capa{k}"] = [filas[r][c] for r in (FILAS - 1, 2 * (FILAS - 1) // 3, (FILAS - 1) // 3, 0)]
    rig_capa, _ = kit.armadura("rig_capa", cadenas_capa, parent=capa_piv)
    tela = kit.band("capa_tela", filas, 0.015, ROJO, parent=capa_piv)
    pesos = []
    for v in range(len(tela.data.vertices)):
        rem = v % (FILAS * C)
        r, c = rem // C, rem % C
        s = (FILAS - 1 - r) / (FILAS - 1) * 3   # 0 en el cuello, 3 en el bajo
        u = c / ((C - 1) / 2)                   # 0..2 a lo ancho
        d = {}
        for k in range(3):
            wc = max(0.0, 1 - abs(u - k))
            if wc <= 0:
                continue
            for i, wb in kit.tienda(s, 3).items():
                d[f"capa{k}_{i}"] = d.get(f"capa{k}_{i}", 0) + wc * wb
        pesos.append(d)
    kit.piel(tela, rig_capa, pesos)

    # --- Cabeza: yelmo cerrado con visera en pico -------------------------------
    cabeza = kit.empty("cabeza", loc=(0, 0, 0.22), parent=torso)
    kit.cylinder("gola", 0.23, 0.19, 0.07, ACERO_OSC, segments=12, loc=(0, 0, 0.035), parent=cabeza)
    kit.cylinder("gola_ribete", 0.235, 0.235, 0.018, ORO, segments=12, loc=(0, 0, 0.009), parent=cabeza)
    kit.sphere("craneo", 0.25, ACERO, u=12, v=8, loc=(0, 0.01, 0.22), parent=cabeza)
    kit.band("rendija", [kit.beak_row(0.18, 0.252, 0.065, 82), kit.beak_row(0.22, 0.252, 0.065, 82)],
             0.004, NEGRO, parent=cabeza)
    kit.band("visera_sup", [kit.beak_row(0.215, 0.256, 0.10, 82),
                            kit.beak_row(0.25, 0.254, 0.06, 80),
                            kit.beak_row(0.285, 0.247, 0.015, 76)], 0.012, ACERO, parent=cabeza)
    kit.band("visera_inf", [kit.beak_row(0.06, 0.198, 0.03, 70),
                            kit.beak_row(0.12, 0.235, 0.075, 78),
                            kit.beak_row(0.185, 0.2535, 0.11, 82)], 0.012, ACERO, parent=cabeza)
    for s in (-1, 1):
        a = math.radians(86 * s)
        kit.cylinder(f"bisagra_{s}", 0.026, 0.026, 0.02, ORO, face_front=False,
                     loc=(0.258 * math.sin(a), -0.258 * math.cos(a), 0.20), rot=(0, 90, 0), parent=cabeza)
    fila = [Vector(p) for p in kit.beak_row(0.12, 0.235, 0.075, 78)]
    for i in (1, 2, 3, 4):
        a, b = fila[i], fila[i + 1]
        m = (a + b) / 2
        m = m + Vector((m.x, m.y, 0)).normalized() * 0.002
        ang = math.degrees(math.atan2(b.y - a.y, b.x - a.x))
        kit.box(f"respiradero_{i}", (0.012, 0.01, 0.04), NEGRO, loc=(m.x, m.y, 0.125),
                rot=(0, 0, ang), parent=cabeza)
    fila_rem = [Vector(p) for p in kit.beak_row(0.075, 0.207, 0.041, 72)]
    for i in (1, 2, 4, 5):
        p = fila_rem[i]
        q = p + Vector((p.x, p.y, 0)).normalized() * 0.004
        kit.sphere(f"remache_{i}", 0.011, ORO, u=6, v=4, loc=(q.x, q.y, q.z), parent=cabeza)

    # Presupuesto 20.000: corona de oro, orejeras, ribete de la visera y gola de láminas
    kit.cylinder("corona_yelmo", 0.2235, 0.2235, 0.016, ORO, segments=14, face_front=False, loc=(0, 0.01, 0.335), parent=cabeza)
    for s in (-1, 1):
        kit.box(f"orejera_{s}", (0.018, 0.075, 0.10), ACERO_OSC, bevel=0.006, loc=(0.245 * s, 0.0, 0.17), parent=cabeza)
    kit.band("visera_ribete", [kit.beak_row(0.2865, 0.248, 0.012, 72), kit.beak_row(0.30, 0.244, 0.006, 68)],
             0.01, ORO, parent=cabeza)
    for k, (z, rr) in enumerate(((0.27, 0.2478), (0.30, 0.2378))):  # aros de acero sobre el casco
        kit.cylinder(f"casco_lama{k}", rr, rr, 0.014, ACERO_OSC, segments=14, face_front=False, loc=(0, 0.01, z), parent=cabeza)
    for s in (-1, 1):
        for k, z in enumerate((0.20, 0.14)):
            kit.box(f"orejera_lama{k}_{s}", (0.016, 0.07, 0.04), ACERO, bevel=0.005, loc=(0.249 * s, 0.0, z), parent=cabeza)
    kit.cylinder("gola_lama1", 0.215, 0.2, 0.02, ACERO, segments=12, face_front=False, loc=(0, 0, 0.065), parent=cabeza)
    kit.cylinder("gola_lama2", 0.205, 0.19, 0.016, ACERO_OSC, segments=12, face_front=False, loc=(0, 0, 0.088), parent=cabeza)

    # --- Penacho flexible (función aparte: el capitán lo reutiliza más grande) -----
    penacho(cabeza, ROJO, ROJO_OSC, lados_mechon=8, lados_pluma=10)

    # --- Brazos (reposo relajado) ----------------------------------------------
    hombros = {}
    for lado, s, rot in (("R", -1, (-20, 14, 0)), ("L", 1, (-18, -24, 0))):
        h = kit.empty(f"hombro_{lado}", loc=(0.17 * s, 0, 0.20), rot=rot, parent=torso)
        kit.sphere(f"hombrera_{lado}", 0.09, ACERO, loc=(0.01 * s, 0, 0), scale=(1.1, 1, 0.8), parent=h)
        kit.cylinder(f"hombrera_ribete_{lado}", 0.1, 0.1, 0.016, ORO, segments=10, face_front=False,
                     loc=(0.01 * s, 0, -0.035), parent=h)
        kit.cylinder(f"brazo_{lado}", 0.042, 0.042, 0.11, ACERO_NEGRO, loc=(0.02 * s, 0, -0.08), parent=h)
        kit.cylinder(f"puno_ribete_{lado}", 0.05, 0.05, 0.02, ORO, loc=(0.02 * s, 0, -0.125), parent=h)
        kit.box(f"guantelete_{lado}", (0.085, 0.085, 0.08), ACERO_OSC, bevel=0.018,
                loc=(0.02 * s, 0, -0.165), parent=h)
        # Presupuesto 20.000: hombrera de láminas, brazal con aros y guantelete con placas (mano «muñón»)
        for k, (z, rr, mm) in enumerate(((-0.052, 0.106, ACERO), (-0.07, 0.098, ACERO_OSC), (-0.088, 0.09, ACERO))):
            kit.cylinder(f"hombrera_lama{k}_{lado}", rr, rr, 0.016, mm, face_front=False, loc=(0.01 * s, 0, z), parent=h)
        for k, z in enumerate((-0.058, -0.095)):
            kit.cylinder(f"brazal_aro{k}_{lado}", 0.046, 0.046, 0.012, ORO if k == 0 else ACERO, face_front=False,
                         loc=(0.02 * s, 0, z), parent=h)
        kit.cylinder(f"hombrera_lama3_{lado}", 0.082, 0.082, 0.016, ACERO_OSC, face_front=False, loc=(0.01 * s, 0, -0.106), parent=h)
        for k in range(3):
            kit.box(f"guantelete_placa{k}_{lado}", (0.022, 0.016, 0.034), ACERO, bevel=0.005,
                    loc=(0.02 * s + (k - 1) * 0.026, -0.046, -0.172), parent=h)
        kit.cylinder(f"guantelete_aro_{lado}", 0.05, 0.05, 0.014, ACERO, face_front=False, loc=(0.02 * s, 0, -0.14), parent=h)
        hombros[lado] = h

    # --- Espada aún más grande (mano derecha) ----------------------------------
    mano_r = kit.empty("mano_R", loc=(-0.02, 0, -0.165), parent=hombros["R"])
    kit.cylinder("empunadura", 0.02, 0.02, 0.11, CUERO_OSC, face_front=False, parent=mano_r)
    kit.sphere("pomo", 0.031, ORO, loc=(0, 0, -0.075), parent=mano_r)
    kit.box("guarda", (0.25, 0.04, 0.035), ORO, bevel=0.009, loc=(0, 0, 0.075), parent=mano_r)
    for s in (-1, 1):
        kit.sphere(f"guarda_punta_{s}", 0.026, ORO, loc=(0.125 * s, 0, 0.08), parent=mano_r)
    kit.prism("hoja", [(-0.0475, 0.09), (0.0475, 0.09), (0.0475, 0.78), (0.0, 0.88), (-0.0475, 0.78)],
              0.018, HOJA, parent=mano_r)
    kit.box("acanaladura", (0.018, 0.0195, 0.56), HOJA_OSC, loc=(0, 0, 0.42), parent=mano_r)
    # Presupuesto 20.000: empuñadura de cordel, nervio y filo de la hoja, guarda con centro y pomo con casquete
    for k in range(7):
        kit.cylinder(f"cordel{k}", 0.0235, 0.0235, 0.008, CUERO, segments=10, face_front=False,
                     loc=(0, 0, -0.045 + 0.015 * k), parent=mano_r)
    kit.sphere("guarda_centro", 0.03, ORO, loc=(0, 0, 0.075), scale=(1.0, 0.8, 1.0), parent=mano_r)
    kit.cylinder("pomo_aro", 0.027, 0.027, 0.012, ACERO_OSC, face_front=False, loc=(0, 0, -0.04), parent=mano_r)
    kit.sphere("pomo_remate", 0.014, ORO, loc=(0, 0, -0.1), parent=mano_r)
    kit.prism("hoja_nervio", [(-0.012, 0.1), (0.012, 0.1), (0.012, 0.76), (0.0, 0.85), (-0.012, 0.76)],
              0.024, HOJA, parent=mano_r)
    for s in (-1, 1):
        kit.prism(f"hoja_filo_{s}", [(0.0475 * s, 0.1), (0.036 * s, 0.1), (0.036 * s, 0.77), (0.0475 * s, 0.77)],
                  0.021, HOJA_OSC, parent=mano_r)
        kit.cylinder(f"guarda_quillon_{s}", 0.014, 0.011, 0.05, ORO, face_front=False,
                     loc=(0.1 * s, 0, 0.075), rot=(0, 90, 0), parent=mano_r)
    # Reposo: hoja hacia fuera, un poco adelantada y ligeramente caída; plano de la hoja al frente
    kit.orient(mano_r, z_dir=(-0.85, -0.45, -0.15), y_hint=(0.0, 1.0, 0.0))

    # --- Escudo aún más grande (mano izquierda) --------------------------------
    mano_l = kit.empty("mano_L", loc=(0.02, 0, -0.165), parent=hombros["L"])
    E = 1.25
    contorno = [(x * E, z * E) for x, z in [(-0.18, 0.18), (0.18, 0.18), (0.18, 0.03), (0.15, -0.10),
                                            (0.085, -0.19), (0.0, -0.24), (-0.085, -0.19),
                                            (-0.15, -0.10), (-0.18, 0.03)]]
    kit.prism("escudo_borde", contorno, 0.034, ORO, loc=(0.05, -0.10, 0.08), parent=mano_l)
    kit.prism("escudo_campo", [(x * 0.86, z * 0.86 - 0.01) for x, z in contorno], 0.012, AZUL,
              loc=(0.05, -0.123, 0.08), parent=mano_l)
    estrella = []
    for i in range(16):
        a = math.radians(90 - i * 22.5)
        r = (0.12 if i % 4 == 0 else (0.06 if i % 4 == 2 else 0.028)) * E
        estrella.append((r * math.cos(a), r * math.sin(a)))
    kit.prism("escudo_estrella", estrella, 0.01, ORO, loc=(0.05, -0.134, 0.08), parent=mano_l)
    # Presupuesto 20.000: umbo, lamas del borde y refuerzo del campo
    kit.sphere("escudo_umbo", 0.05, ACERO, loc=(0.05, -0.139, 0.08), scale=(1.0, 0.55, 1.0), parent=mano_l)
    kit.cylinder("escudo_umbo_aro", 0.062, 0.062, 0.012, ORO, face_front=False, loc=(0.05, -0.138, 0.08),
                 rot=(90, 0, 0), parent=mano_l)
    for k, (x, z) in enumerate(contorno):  # lamas de acero siguiendo el borde
        x2, z2 = contorno[(k + 1) % len(contorno)]
        largo = math.hypot(x2 - x, z2 - z)
        kit.box(f"escudo_lama{k}", (largo * 0.86, 0.012, 0.03), ACERO, bevel=0.005,
                loc=(0.05 + (x + x2) / 2 * 0.93, -0.133, 0.08 + (z + z2) / 2 * 0.93),
                rot=(0, -math.degrees(math.atan2(z2 - z, x2 - x)), 0), parent=mano_l)
    kit.box("escudo_refuerzo_v", (0.016, 0.01, 0.32), ACERO_OSC, bevel=0.004, loc=(0.05, -0.131, 0.065), parent=mano_l)
    kit.box("escudo_refuerzo_h", (0.32, 0.01, 0.016), ACERO_OSC, bevel=0.004, loc=(0.05, -0.131, 0.09), parent=mano_l)
    # Reposo: escudo al costado, mirando hacia fuera y al frente
    kit.orient(mano_l, z_dir=(0, 0, 1), y_hint=(-0.78, 0.62, 0.0))

    bpy.context.view_layer.update()
    return {n: bpy.data.objects[n] for n in PIVOTES + RIGS}


# Mechones del caballero: (desplazamiento lateral, desplazamiento en z, grosor relativo, primer aro del penacho)
MECHONES = ((0.05, -0.01, 0.6, 2), (0.09, -0.03, 0.42, 4))


def penacho(cabeza, mat, mat_mechon, grosor=1.0, largo=1.0, mechones=MECHONES, lados_mechon=6, lados_pluma=7):
    """Penacho flexible: tubo suavizado sobre una cadena de 6 huesos (rig_penacho), con mechones a los dos lados.

    «grosor» y «largo» escalan el tubo (el largo, desde la base); cada mechón se pone a los dos lados (±x). Con los
    valores por defecto sale el penacho del caballero; el capitán (capitan_v1.py) lo pide mayor y con más mechones."""
    oro = kit.material("oro", "#C8962E", rough=0.35, metal=0.55)
    kit.cylinder("porta_penacho", 0.022, 0.018, 0.05, oro, loc=(0, 0.03, 0.475), rot=(-20, 0, 0), parent=cabeza)
    ruta = [(0, 0.04, 0.50), (0, 0.07, 0.57), (0, 0.13, 0.62), (0, 0.21, 0.63), (0, 0.28, 0.60),
            (0, 0.33, 0.53), (0, 0.355, 0.44), (0, 0.36, 0.35), (0, 0.35, 0.28)]
    if largo != 1.0:
        base = Vector(ruta[0])
        ruta = [tuple(base + (Vector(p) - base) * largo) for p in ruta]
    radios = [r * grosor for r in (0.035, 0.07, 0.09, 0.095, 0.09, 0.08, 0.065, 0.045, 0.014)]
    P = kit.suavizar(ruta, 2)
    Rr = kit.interpolar(radios, 2)
    juntas = [0, 3, 5, 8, 11, 13, 16]

    def s_de(idx):
        for j in range(len(juntas) - 1):
            if juntas[j] <= idx <= juntas[j + 1]:
                return j + (idx - juntas[j]) / (juntas[j + 1] - juntas[j])
        return len(juntas) - 1

    rig_pen, _ = kit.armadura("rig_penacho", {"pluma": [P[j] for j in juntas]}, parent=cabeza)
    nb = len(juntas) - 1
    pen = kit.tube("penacho", P, Rr, mat, sides=lados_pluma, squash=(0.8, 1.0), parent=cabeza)
    kit.piel(pen, rig_pen, [{f"pluma_{i}": w for i, w in kit.tienda(s_de(v // pen["lados"]), nb).items()}
                            for v in range(len(pen.data.vertices))])
    for m, (dx, dz, g, i0) in enumerate(mechones):
        for s in (-1, 1):
            idxs = list(range(i0, 15))
            ruta_m = [(P[i].x + dx * s, P[i].y * 0.95, P[i].z + dz) for i in idxs]
            mech = kit.tube(f"mechon_{s}" if m == 0 else f"mechon{m}_{s}", ruta_m, [Rr[i] * g for i in idxs],
                            mat_mechon, sides=lados_mechon, squash=(0.8, 1.0), parent=cabeza)
            kit.piel(mech, rig_pen,
                     [{f"pluma_{i}": w for i, w in kit.tienda(s_de(v // mech["lados"] + i0), nb).items()}
                      for v in range(len(mech.data.vertices))])
    return rig_pen


if __name__ == "__main__":
    piv = construir()
    root = piv["Caballero"]
    print("TRIANGULOS", kit.tri_count(root))
    bpy.context.view_layer.update()
    for ob in bpy.context.scene.objects:
        ob.select_set(False)
    for ob in [root, *root.children_recursive]:
        ob.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(OUT / "caballero_v3.glb"), export_format="GLB",
                              use_selection=True)
    SUELO = kit.material("suelo", "#5E6857", rough=0.95)
    kit.cylinder("suelo", 0.9, 0.9, 0.04, SUELO, segments=16, face_front=False, loc=(0, 0, -0.02))
    kit.setup_preview(res=640, samples=24, sun=3.8, ambient=1.0)
    for nombre, az, el, ortho in [("v3_frente", 280, 14, 2.0), ("v3_juego", 225, 35, 2.1)]:
        cam = kit.camera(f"cam_{nombre}", az, el, target=(-0.15, 0, 0.45), ortho=ortho)
        kit.render(cam, str(PREVIEWS / f"{nombre}.png"))
    print("RENDER OK")
