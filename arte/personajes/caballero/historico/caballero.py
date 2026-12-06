"""Caballero v1 — protagonista cabezón con gran yelmo, espada y escudo.

Construido por piezas rígidas colgadas de pivotes (cadera, torso, cabeza,
hombros, manos). Esos pivotes serán los huesos del esqueleto: así se anima
sin pintar pesos, rotando piezas, como un muñeco articulado.
"""
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
import bpy  # noqa: E402

import kit  # noqa: E402

OUT = Path(__file__).parent / "out"
OUT.mkdir(exist_ok=True)

kit.reset()

# --- Paleta (biblia de arte: estos son los únicos colores del personaje) ---
ACERO = kit.material("acero", "#9AA3AD", rough=0.5, metal=0.35)
ACERO_OSC = kit.material("acero_oscuro", "#4E555E", rough=0.55, metal=0.3)
LATON = kit.material("laton", "#C9A44C", rough=0.45, metal=0.4)
CUERO = kit.material("cuero", "#6B4A2F", rough=0.85)
CUERO_OSC = kit.material("cuero_oscuro", "#3E2A1C", rough=0.9)
TABARDO = kit.material("tabardo", "#8E2F2F", rough=0.9)
PENACHO = kit.material("penacho", "#B03A30", rough=0.9)
CAMPO = kit.material("campo_escudo", "#2F4A6B", rough=0.8)
NEGRO = kit.material("rendija", "#121214", rough=1.0)
HOJA = kit.material("hoja", "#D5DADF", rough=0.3, metal=0.5)
SUELO = kit.material("suelo", "#6F7A63", rough=0.95)

root = kit.empty("Caballero")

# --- Piernas ---------------------------------------------------------------
for lado, x in (("R", -0.075), ("L", 0.075)):
    cadera = kit.empty(f"pierna_{lado}", loc=(x, 0, 0.19), parent=root)
    kit.cylinder(f"muslo_{lado}", 0.05, 0.05, 0.12, ACERO_OSC, loc=(0, 0, -0.06), parent=cadera)
    kit.box(f"bota_{lado}", (0.10, 0.15, 0.07), CUERO_OSC, bevel=0.015,
            loc=(0, -0.015, -0.155), parent=cadera)

# --- Torso -----------------------------------------------------------------
torso = kit.empty("torso", loc=(0, 0, 0.19), parent=root)
kit.box("peto", (0.30, 0.22, 0.24), ACERO, bevel=0.035, loc=(0, 0, 0.12), parent=torso)
kit.box("tabardo_delante", (0.19, 0.02, 0.24), TABARDO, loc=(0, -0.112, 0.08), parent=torso)
kit.box("tabardo_detras", (0.19, 0.02, 0.24), TABARDO, loc=(0, 0.112, 0.08), parent=torso)
kit.box("cinturon", (0.32, 0.25, 0.04), CUERO, loc=(0, 0, 0.04), parent=torso)
kit.box("hebilla", (0.05, 0.02, 0.045), LATON, loc=(0, -0.128, 0.04), parent=torso)

# --- Cabeza: gran yelmo ----------------------------------------------------
cabeza = kit.empty("cabeza", loc=(0, 0, 0.24), parent=torso)
R_YELMO, SEG = 0.20, 8
apotema = R_YELMO * math.cos(math.pi / SEG)
kit.cylinder("yelmo", R_YELMO, R_YELMO, 0.33, ACERO, segments=SEG, loc=(0, 0, 0.165), parent=cabeza)
kit.cylinder("yelmo_techo", R_YELMO, 0.11, 0.06, ACERO, segments=SEG, loc=(0, 0, 0.36), parent=cabeza)
kit.cylinder("banda_frente", R_YELMO + 0.006, R_YELMO + 0.006, 0.028, LATON, segments=SEG,
             loc=(0, 0, 0.215), parent=cabeza)

# Rendija de visión: recorre las tres caras frontales del octógono
for i, phi in enumerate((225, 270, 315)):
    a = math.radians(phi)
    r = apotema - 0.006
    kit.box(f"rendija_{i}", (0.135, 0.02, 0.028), NEGRO,
            loc=(r * math.cos(a), r * math.sin(a), 0.17), rot=(0, 0, phi - 270), parent=cabeza)

# Refuerzo vertical en cruz y agujeros de respiración
kit.box("refuerzo", (0.035, 0.02, 0.30), LATON, loc=(0, -apotema - 0.002, 0.16), parent=cabeza)
phi = math.radians(315)
nx, ny = math.cos(phi), math.sin(phi)
tx, ty = -math.sin(phi), math.cos(phi)
for fila, z in enumerate((0.07, 0.10, 0.13)):
    for col, off in enumerate((-0.025, 0.025)):
        r = apotema - 0.007
        kit.box(f"respiradero_{fila}{col}", (0.018, 0.02, 0.016), NEGRO,
                loc=(r * nx + off * tx, r * ny + off * ty, z), rot=(0, 0, 315 - 270), parent=cabeza)

kit.cylinder("porta_penacho", 0.022, 0.018, 0.04, LATON, loc=(0, 0.01, 0.40), parent=cabeza)
kit.sphere("penacho", 0.06, PENACHO, loc=(0, 0.04, 0.45), rot=(18, 0, 0),
           scale=(0.55, 1.5, 1.0), parent=cabeza)

# --- Brazos ----------------------------------------------------------------
hombros = {}
for lado, s in (("R", -1), ("L", 1)):
    h = kit.empty(f"hombro_{lado}", loc=(0.17 * s, 0, 0.22), parent=torso)
    kit.sphere(f"hombrera_{lado}", 0.085, ACERO, loc=(0.01 * s, 0, 0), scale=(1, 1, 0.75), parent=h)
    kit.cylinder(f"brazo_{lado}", 0.042, 0.042, 0.12, ACERO_OSC, loc=(0.02 * s, 0, -0.08), parent=h)
    kit.sphere(f"guantelete_{lado}", 0.048, ACERO_OSC, loc=(0.02 * s, 0, -0.155), parent=h)
    hombros[lado] = h

# --- Espada (mano derecha) -------------------------------------------------
mano_r = kit.empty("mano_R", loc=(-0.02, 0, -0.155), rot=(15, -22, 0), parent=hombros["R"])
kit.cylinder("empunadura", 0.016, 0.016, 0.08, CUERO_OSC, parent=mano_r)
kit.sphere("pomo", 0.022, LATON, loc=(0, 0, -0.05), parent=mano_r)
kit.box("guarda", (0.13, 0.03, 0.025), LATON, loc=(0, 0, 0.05), parent=mano_r)
kit.prism("hoja", [(-0.024, 0.06), (0.024, 0.06), (0.024, 0.40), (0.0, 0.46), (-0.024, 0.40)],
          0.012, HOJA, parent=mano_r)

# --- Escudo (mano izquierda) -----------------------------------------------
mano_l = kit.empty("mano_L", loc=(0.02, 0, -0.155), rot=(0, 0, 30), parent=hombros["L"])
contorno = [(-0.13, 0.15), (0.13, 0.15), (0.13, 0.02), (0.105, -0.08), (0.06, -0.15),
            (0.0, -0.19), (-0.06, -0.15), (-0.105, -0.08), (-0.13, 0.02)]
kit.prism("escudo_borde", contorno, 0.025, LATON, loc=(0.04, -0.035, 0.03), parent=mano_l)
campo = [(x * 0.84, z * 0.84 - 0.01) for x, z in contorno]
kit.prism("escudo_campo", campo, 0.01, CAMPO, loc=(0.04, -0.052, 0.03), parent=mano_l)
kit.cylinder("escudo_sol", 0.04, 0.04, 0.008, LATON, segments=8, face_front=False,
             loc=(0.04, -0.06, 0.05), rot=(90, 0, 0), parent=mano_l)

# --- Exportar para el motor (solo el personaje) ----------------------------
bpy.context.view_layer.update()
for ob in bpy.context.scene.objects:
    ob.select_set(False)
for ob in [root, *root.children_recursive]:
    ob.select_set(True)
bpy.ops.export_scene.gltf(filepath=str(OUT / "caballero_v1.glb"), export_format="GLB",
                          use_selection=True)
print("TRIANGULOS", kit.tri_count(root))

# --- Previsualización ------------------------------------------------------
kit.cylinder("suelo", 0.55, 0.55, 0.04, SUELO, segments=12, face_front=False, loc=(0, 0, -0.02))
kit.setup_preview(res=800, samples=32)
vistas = [
    ("1_juego", 225, 35, 1.45),
    ("2_frente", 270, 0, 1.25),
    ("3_lateral", 0, 0, 1.25),
    ("4_espalda", 45, 25, 1.45),
]
for nombre, az, el, ortho in vistas:
    cam = kit.camera(f"cam_{nombre}", az, el, target=(0, 0, 0.42), ortho=ortho)
    kit.render(cam, str(OUT / f"{nombre}.png"))
print("RENDER OK")
