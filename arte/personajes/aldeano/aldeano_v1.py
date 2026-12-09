"""Aldeano v1 — vecinos de la aldea. Petición de Álvaro:

«Llevarán ropas sencillas. Con la cara cubierta por grandes sombreros o bufandas para que el modelado sea más
sencillo. No atacarán ni se defenderán.»

- MISMO muñeco articulado y mismas medidas que el caballero (pivotes con los mismos nombres salvo la raíz,
  «Aldeano», y sin capa), así que usa sus animaciones y añade dos clips propios (animaciones_v3.py):
  «reverencia» (inclina la cabeza con la mano derecha en el corazón) y «asustarse» (se cubre la cara con los
  brazos y se ladea).
- Variantes: "sombrero" (sombrero de paja enorme que tapa los ojos) y "bufanda" (pañuelo a la cabeza y bufanda
  hasta la nariz; solo asoman los ojos).
- La tela principal usa el material «ropa»: el juego la tiñe para que cada vecino sea distinto.
- Presupuesto de personaje secundario: < 1.500 triángulos.

Uso:  blender --background --python arte/personajes/aldeano/aldeano_v1.py -- sombrero   (o bufanda)
      blender --background --python arte/personajes/caballero/animaciones_v3.py -- personaje aldeano_sombrero
"""
import math
import sys
from pathlib import Path

AQUI = Path(__file__).resolve().parent
PROYECTO = AQUI.parents[2]
sys.path[:0] = [str(AQUI), str(PROYECTO / "arte" / "kit")]
import bpy  # noqa: E402

import kit  # noqa: E402

PREVIEWS = PROYECTO / "arte" / "previews" / "aldeano"
PIVOTES = ["Aldeano", "torso", "cabeza", "pierna_R", "pierna_L", "hombro_R", "hombro_L", "mano_R", "mano_L"]
RIGS = []
# Rostro (marco del pivote «cabeza»): esfera que comprueban las holguras de «asustarse».
CARA_R = 0.2
CARA_C = (0.0, 0.0, 0.22)


def construir(variante="sombrero"):
    kit.reset()
    ROPA = kit.material("ropa", "#8A6A44", rough=0.95)  # el juego la tiñe
    ROPA_OSC = kit.material("ropa_oscura", "#4E3B2A", rough=0.95)
    LINO = kit.material("lino", "#CDBF9C", rough=0.95)
    PIEL = kit.material("piel", "#C08F6C", rough=0.85)
    CUERDA = kit.material("cuerda", "#9C8355", rough=0.9)
    ZAPATO = kit.material("zapato", "#3A2A1E", rough=0.9)
    SOMBRA = kit.material("rostro_sombra", "#1A1514", rough=1.0)
    PAJA = kit.material("paja", "#D2B26A", rough=0.95)
    PAJA_OSC = kit.material("paja_oscura", "#A88A48", rough=0.95)

    root = kit.empty("Aldeano")
    # --- Piernas: calzas y zapatos de cuero -----------------------------------------------------------
    for lado, x in (("R", -0.075), ("L", 0.075)):
        p = kit.empty(f"pierna_{lado}", loc=(x, 0, 0.20), parent=root)
        kit.cylinder(f"calza_{lado}", 0.05, 0.047, 0.15, ROPA_OSC, loc=(0, 0, -0.08), parent=p)
        kit.box(f"zapato_{lado}", (0.09, 0.15, 0.055), ZAPATO, bevel=0.02, loc=(0, -0.02, -0.172), parent=p)

    # --- Torso: blusón largo con cinturón de cuerda -----------------------------------------------------
    torso = kit.empty("torso", loc=(0, 0, 0.20), parent=root)
    kit.cylinder("bluson_falda", 0.2, 0.165, 0.11, ROPA, segments=10, loc=(0, 0, -0.045), parent=torso)
    kit.cylinder("bluson", 0.165, 0.15, 0.22, ROPA, segments=10, loc=(0, 0, 0.11), parent=torso)
    kit.cylinder("cinturon", 0.172, 0.172, 0.03, CUERDA, segments=10, loc=(0, 0, 0.01), parent=torso)
    if variante != "bufanda":
        kit.box("cinturon_cabo", (0.022, 0.022, 0.09), CUERDA, loc=(0.07, -0.17, -0.035), rot=(0, 12, 0),
                parent=torso)
    kit.prism("escote", [(-0.05, 0.21), (0.05, 0.21), (0.0, 0.13)], 0.012, LINO, loc=(0, -0.152, 0), parent=torso)
    if variante == "bufanda":
        kit.box("delantal", (0.18, 0.012, 0.15), LINO, bevel=0.01, loc=(-0.01, -0.19, -0.05), rot=(-8, 0, 0),
                parent=torso)
    else:
        kit.box("zurron", (0.1, 0.05, 0.08), ROPA_OSC, bevel=0.012, loc=(-0.05, 0.175, -0.0), rot=(0, 0, 8),
                parent=torso)

    # --- Brazos: mangas y manos desnudas --------------------------------------------------------------
    for lado, s, rr in (("R", -1, (-12, 10, 0)), ("L", 1, (-12, -10, 0))):
        h = kit.empty(f"hombro_{lado}", loc=(0.165 * s, 0, 0.20), rot=rr, parent=torso)
        kit.sphere(f"hombro_tela_{lado}", 0.07, ROPA, loc=(0.01 * s, 0, 0), scale=(1.1, 1, 0.85), parent=h)
        kit.cylinder(f"manga_{lado}", 0.048, 0.055, 0.12, ROPA, segments=8, loc=(0.02 * s, 0, -0.075), parent=h)
        kit.cylinder(f"puno_{lado}", 0.044, 0.044, 0.02, LINO, segments=8, loc=(0.02 * s, 0, -0.135), parent=h)
        m = kit.empty(f"mano_{lado}", loc=(0.02 * s, 0, -0.165), parent=h)
        kit.box(f"mano_piel_{lado}", (0.065, 0.06, 0.065), PIEL, bevel=0.016, parent=m)

    # --- Cabeza -----------------------------------------------------------------------------------------
    cabeza = kit.empty("cabeza", loc=(0, 0, 0.22), parent=torso)
    if variante == "bufanda":
        # Pañuelo a la cabeza y bufanda hasta la nariz: solo asoma una franja de rostro con los ojos.
        PANUELO = kit.material("panuelo", "#7A3A30", rough=0.95)
        kit.sphere("panuelo", CARA_R + 0.008, PANUELO, u=12, v=8, loc=CARA_C, parent=cabeza)
        kit.box("franja_rostro", (0.19, 0.06, 0.07), PIEL, bevel=0.02, loc=(0, -0.183, 0.29), parent=cabeza)
        for s in (-1, 1):
            kit.box(f"ojo_{s}", (0.026, 0.012, 0.03), SOMBRA, loc=(0.048 * s, -0.214, 0.29), parent=cabeza)
        kit.cylinder("bufanda", 0.225, 0.218, 0.16, LINO, segments=10, loc=(0, -0.005, 0.175), parent=cabeza)
        kit.cylinder("bufanda_vuelta", 0.23, 0.23, 0.03, ROPA_OSC, segments=10, loc=(0, -0.005, 0.12), parent=cabeza)
        kit.box("bufanda_cabo", (0.07, 0.03, 0.17), LINO, bevel=0.01, loc=(-0.1, 0.13, 0.06), rot=(10, 0, -15),
                parent=cabeza)
        kit.prism("panuelo_nudo", [(-0.04, 0.0), (0.04, 0.0), (0.0, -0.08)], 0.03, PANUELO, loc=(0, 0.2, 0.2),
                  rot=(-20, 0, 0), parent=cabeza)
    else:
        # Cabeza rapada bajo un sombrero de paja cónico que tapa hasta la nariz; asoma la barbilla.
        kit.sphere("craneo", CARA_R, PIEL, u=12, v=8, loc=CARA_C, parent=cabeza)
        kit.box("sombra_ojos", (0.22, 0.05, 0.06), SOMBRA, bevel=0.015, loc=(0, -0.165, 0.27), parent=cabeza)
        kit.box("panuelo_cuello", (0.3, 0.26, 0.05), LINO, bevel=0.02, loc=(0, 0, 0.04), parent=cabeza)
        ruta = [(0, 0, 0.0), (0, 0, 0.12), (0, 0, 0.2)]
        som = kit.empty("sombrero_paja", loc=(0, 0.0, 0.32), rot=(-6, 0, 0), parent=cabeza)
        kit.cylinder("paja_ala", 0.4, 0.2, 0.09, PAJA, segments=14, face_front=False, loc=(0, 0, 0.0), parent=som)
        kit.cylinder("paja_copa", 0.2, 0.03, 0.16, PAJA, segments=12, face_front=False, loc=(0, 0, 0.12), parent=som)
        kit.cylinder("paja_cinta", 0.205, 0.18, 0.035, PAJA_OSC, segments=12, face_front=False, loc=(0, 0, 0.055),
                     parent=som)
        del ruta
    bpy.context.view_layer.update()
    return {n: bpy.data.objects[n] for n in PIVOTES + RIGS}


if __name__ == "__main__":
    variante = "bufanda" if "bufanda" in sys.argv else "sombrero"
    piv = construir(variante)
    print("TRIANGULOS", kit.tri_count(piv["Aldeano"]))
    PREVIEWS.mkdir(parents=True, exist_ok=True)
    SUELO = kit.material("suelo", "#5E6857", rough=0.95)
    kit.cylinder("suelo", 0.9, 0.9, 0.04, SUELO, segments=16, face_front=False, loc=(0, 0, -0.02))
    kit.setup_preview(res=640, samples=24, sun=3.8, ambient=1.0)
    for sufijo, az, el, ortho in [("frente", 280, 14, 2.0), ("juego", 225, 35, 2.1)]:
        cam = kit.camera(f"cam_{sufijo}", az, el, target=(-0.15, 0, 0.45), ortho=ortho)
        kit.render(cam, str(PREVIEWS / f"{variante}_v1_{sufijo}.png"))
    print("RENDER OK")
