"""Caballero v2 — cambios pedidos por el director de arte (Álvaro):

- Espada más larga y ancha, inclinada para leerse desde la cámara de juego.
- Penacho largo que cae hacia atrás.
- Yelmo redondeado con visera en pico (referencia: yelmo cerrado con visera de proa).
- Escudo exagerado. Cabeza más grande.
- Paleta oscura según la ilustración de referencia: acero oscuro, oro, capa roja, escudo azul con estrella.
"""
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
import bpy  # noqa: E402
from mathutils import Vector  # noqa: E402

import kit  # noqa: E402

OUT = Path(__file__).parent / "out"
OUT.mkdir(exist_ok=True)
PIVOTES = ["Caballero", "torso", "cabeza", "pierna_R", "pierna_L", "hombro_R", "hombro_L", "mano_R", "mano_L", "capa"]


def construir():
    """Construye el caballero en una escena vacía y devuelve sus pivotes por nombre."""
    kit.reset()

    # --- Paleta v2 -------------------------------------------------------------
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
    SUELO = kit.material("suelo", "#5E6857", rough=0.95)

    root = kit.empty("Caballero")

    # --- Piernas ---------------------------------------------------------------
    for lado, x in (("R", -0.075), ("L", 0.075)):
        p = kit.empty(f"pierna_{lado}", loc=(x, 0, 0.20), parent=root)
        kit.cylinder(f"muslo_{lado}", 0.05, 0.05, 0.10, ACERO_NEGRO, loc=(0, 0, -0.05), parent=p)
        kit.sphere(f"rodillera_{lado}", 0.036, ACERO, loc=(0, -0.035, -0.10), parent=p)
        kit.cylinder(f"greba_{lado}", 0.048, 0.048, 0.07, ACERO_OSC, loc=(0, 0, -0.135), parent=p)
        kit.box(f"escarpe_{lado}", (0.10, 0.16, 0.06), ACERO_OSC, bevel=0.015,
                loc=(0, -0.02, -0.17), parent=p)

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

    # Capa: placa curva por detrás, abriéndose hacia abajo
    capa = [kit.beak_row(-0.12, 0.26, 0.0, 70, n=4, center_deg=180),
            kit.beak_row(0.05, 0.215, 0.0, 72, n=4, center_deg=180),
            kit.beak_row(0.21, 0.185, 0.0, 75, n=4, center_deg=180)]
    # La capa cuelga de su propio pivote (nuca) para poder ondear en las animaciones
    capa_piv = kit.empty("capa", loc=(0, 0.18, 0.21), parent=torso)
    capa = [[(x, y - 0.18, z - 0.21) for x, y, z in fila] for fila in capa]
    kit.band("capa_tela", capa, 0.015, ROJO, parent=capa_piv)

    # --- Cabeza: yelmo cerrado con visera en pico -------------------------------
    cabeza = kit.empty("cabeza", loc=(0, 0, 0.22), parent=torso)
    kit.cylinder("gola", 0.23, 0.19, 0.07, ACERO_OSC, segments=12, loc=(0, 0, 0.035), parent=cabeza)
    kit.cylinder("gola_ribete", 0.235, 0.235, 0.018, ORO, segments=12, loc=(0, 0, 0.009), parent=cabeza)
    kit.sphere("craneo", 0.25, ACERO, u=12, v=8, loc=(0, 0.01, 0.22), parent=cabeza)

    # Fondo negro de la rendija (se ve entre las dos mitades de la visera)
    kit.band("rendija", [kit.beak_row(0.18, 0.252, 0.065, 82), kit.beak_row(0.22, 0.252, 0.065, 82)],
             0.004, NEGRO, parent=cabeza)
    # Visera superior e inferior: la proa sobresale más a la altura de la rendija
    kit.band("visera_sup", [kit.beak_row(0.215, 0.256, 0.10, 82),
                            kit.beak_row(0.25, 0.254, 0.06, 80),
                            kit.beak_row(0.285, 0.247, 0.015, 76)], 0.012, ACERO, parent=cabeza)
    kit.band("visera_inf", [kit.beak_row(0.06, 0.198, 0.03, 70),
                            kit.beak_row(0.12, 0.235, 0.075, 78),
                            kit.beak_row(0.185, 0.2535, 0.11, 82)], 0.012, ACERO, parent=cabeza)

    # Bisagras laterales de la visera
    for s in (-1, 1):
        a = math.radians(86 * s)
        kit.cylinder(f"bisagra_{s}", 0.026, 0.026, 0.02, ORO, face_front=False,
                     loc=(0.258 * math.sin(a), -0.258 * math.cos(a), 0.20), rot=(0, 90, 0), parent=cabeza)

    # Respiraderos verticales en la visera inferior y remaches en su borde
    fila = [Vector(p) for p in kit.beak_row(0.12, 0.235, 0.075, 78)]
    for i in (1, 2, 3, 4):
        a, b = fila[i], fila[i + 1]
        m = (a + b) / 2
        radial = Vector((m.x, m.y, 0)).normalized()
        m = m + radial * 0.002
        ang = math.degrees(math.atan2(b.y - a.y, b.x - a.x))
        kit.box(f"respiradero_{i}", (0.012, 0.01, 0.04), NEGRO, loc=(m.x, m.y, 0.125),
                rot=(0, 0, ang), parent=cabeza)
    fila_rem = [Vector(p) for p in kit.beak_row(0.075, 0.207, 0.041, 72)]
    for i in (1, 2, 4, 5):
        p = fila_rem[i]
        radial = Vector((p.x, p.y, 0)).normalized()
        q = p + radial * 0.004
        kit.sphere(f"remache_{i}", 0.011, ORO, u=6, v=4, loc=(q.x, q.y, q.z), parent=cabeza)

    # Penacho largo cayendo hacia atrás, con dos mechones laterales más oscuros
    kit.cylinder("porta_penacho", 0.022, 0.018, 0.05, ORO, loc=(0, 0.03, 0.475), rot=(-20, 0, 0), parent=cabeza)
    ruta = [(0, 0.04, 0.50), (0, 0.07, 0.57), (0, 0.13, 0.62), (0, 0.21, 0.63), (0, 0.28, 0.60),
            (0, 0.33, 0.53), (0, 0.355, 0.44), (0, 0.36, 0.35), (0, 0.35, 0.28)]
    radios = [0.035, 0.07, 0.09, 0.095, 0.09, 0.08, 0.065, 0.045, 0.014]
    kit.tube("penacho", ruta, radios, ROJO, sides=7, squash=(0.8, 1.0), parent=cabeza)
    for s in (-1, 1):
        ruta_m = [(0.05 * s, y * 0.95, z - 0.01) for _, y, z in ruta[1:-1]]
        kit.tube(f"mechon_{s}", ruta_m, [r * 0.6 for r in radios[1:-1]], ROJO_OSC, sides=6,
                 squash=(0.8, 1.0), parent=cabeza)

    # --- Brazos ----------------------------------------------------------------
    hombros = {}
    for lado, s, alza in (("R", -1, -40), ("L", 1, -35)):
        h = kit.empty(f"hombro_{lado}", loc=(0.17 * s, 0, 0.20), rot=(alza, 0, 0), parent=torso)
        kit.sphere(f"hombrera_{lado}", 0.09, ACERO, loc=(0.01 * s, 0, 0), scale=(1.1, 1, 0.8), parent=h)
        kit.cylinder(f"hombrera_ribete_{lado}", 0.1, 0.1, 0.016, ORO, segments=10, face_front=False,
                     loc=(0.01 * s, 0, -0.035), parent=h)
        kit.cylinder(f"brazo_{lado}", 0.042, 0.042, 0.11, ACERO_NEGRO, loc=(0.02 * s, 0, -0.08), parent=h)
        kit.cylinder(f"puno_ribete_{lado}", 0.05, 0.05, 0.02, ORO, loc=(0.02 * s, 0, -0.125), parent=h)
        kit.box(f"guantelete_{lado}", (0.085, 0.085, 0.08), ACERO_OSC, bevel=0.018,
                loc=(0.02 * s, 0, -0.165), parent=h)
        hombros[lado] = h

    # --- Espada exagerada (mano derecha) ---------------------------------------
    mano_r = kit.empty("mano_R", loc=(-0.02, 0, -0.165), parent=hombros["R"])
    kit.cylinder("empunadura", 0.018, 0.018, 0.09, CUERO_OSC, face_front=False, parent=mano_r)
    kit.sphere("pomo", 0.027, ORO, loc=(0, 0, -0.06), parent=mano_r)
    kit.box("guarda", (0.20, 0.035, 0.03), ORO, bevel=0.008, loc=(0, 0, 0.06), parent=mano_r)
    for s in (-1, 1):
        kit.sphere(f"guarda_punta_{s}", 0.022, ORO, loc=(0.10 * s, 0, 0.065), parent=mano_r)
    kit.prism("hoja", [(-0.0375, 0.075), (0.0375, 0.075), (0.0375, 0.62), (0.0, 0.70), (-0.0375, 0.62)],
              0.016, HOJA, parent=mano_r)
    kit.box("acanaladura", (0.014, 0.0175, 0.42), HOJA_OSC, loc=(0, 0, 0.33), parent=mano_r)
    # Hoja hacia arriba, abierta hacia fuera y un poco adelantada; cara plana hacia el frente
    kit.orient(mano_r, z_dir=(-0.40, -0.05, 0.92), y_hint=(0.3, 1.0, 0.0))

    # --- Escudo exagerado (mano izquierda) -------------------------------------
    mano_l = kit.empty("mano_L", loc=(0.02, 0, -0.165), parent=hombros["L"])
    contorno = [(-0.18, 0.18), (0.18, 0.18), (0.18, 0.03), (0.15, -0.10), (0.085, -0.19),
                (0.0, -0.24), (-0.085, -0.19), (-0.15, -0.10), (-0.18, 0.03)]
    kit.prism("escudo_borde", contorno, 0.03, ORO, loc=(0.04, -0.10, 0.02), parent=mano_l)
    kit.prism("escudo_campo", [(x * 0.86, z * 0.86 - 0.008) for x, z in contorno], 0.012, AZUL,
              loc=(0.04, -0.121, 0.02), parent=mano_l)
    estrella = []
    for i in range(16):
        a = math.radians(90 - i * 22.5)
        r = 0.12 if i % 4 == 0 else (0.06 if i % 4 == 2 else 0.028)
        estrella.append((r * math.cos(a), r * math.sin(a)))
    kit.prism("escudo_estrella", estrella, 0.01, ORO, loc=(0.04, -0.132, 0.02), parent=mano_l)
    # Escudo de frente, ligeramente girado hacia fuera
    kit.orient(mano_l, z_dir=(0, 0, 1), y_hint=(-0.35, 1.0, 0.0))

    return {n: bpy.data.objects[n] for n in PIVOTES}


if __name__ == "__main__":
    piv = construir()
    root = piv["Caballero"]
    SUELO = kit.material("suelo", "#5E6857", rough=0.95)
    # --- Exportar ----------------------------------------------------------------
    bpy.context.view_layer.update()
    for ob in bpy.context.scene.objects:
        ob.select_set(False)
    for ob in [root, *root.children_recursive]:
        ob.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(OUT / "caballero_v2.glb"), export_format="GLB",
                              use_selection=True)
    print("TRIANGULOS", kit.tri_count(root))

    # --- Previsualización ------------------------------------------------------
    kit.cylinder("suelo", 0.7, 0.7, 0.04, SUELO, segments=14, face_front=False, loc=(0, 0, -0.02))
    kit.setup_preview(res=800, samples=32, sun=3.8, ambient=1.0)
    vistas = [
        ("v2_1_referencia", 285, 12, 1.65),
        ("v2_2_juego_espada", 225, 35, 1.8),
        ("v2_3_juego_escudo", 315, 35, 1.8),
        ("v2_4_perfil", 0, 4, 1.65),
        ("v2_5_perfil_espada", 180, 4, 1.65),
        ("v2_6_espalda", 45, 25, 1.8),
    ]
    for nombre, az, el, ortho in vistas:
        cam = kit.camera(f"cam_{nombre}", az, el, target=(0, 0, 0.50), ortho=ortho)
        kit.render(cam, str(OUT / f"{nombre}.png"))
    print("RENDER OK")
