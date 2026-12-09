"""Hechicero v1 — vestimenta alternativa del protagonista (túnica de mago) y bastón.

Petición de Álvaro: «una skin de hechicero, inspirándote ligeramente en la imagen (recursos/mago.png). Capa roja
granate en lugar de azul, el sombrero gris oscuro, los ojos angulosos y amenazantes en lugar de redondos, los
pantalones lisos en azul cobalto».

Es un arquetipo genérico de mago (sombrero puntiagudo, rostro en sombra con ojos que brillan, abrigo largo,
bastón), no la copia de ningún personaje: sin bufanda a rayas, sin colgantes de cuentas, sombrero y bastón propios.

No es un modelo aparte: son piezas extra colgadas de los MISMOS pivotes del caballero (mismas animaciones).
Nombres:  mago_*   piezas de la túnica (se ven con la vestimenta «túnica de mago»)
          baston   pivote del bastón, hijo de mano_R; sus piezas se llaman baston_*
El juego enseña u oculta piezas según el equipo (juego/scripts/equipo.gd). La capa es la del caballero: el juego
la tiñe de granate cuando se lleva la túnica.

Uso:  blender --background --python arte/personajes/caballero/hechicero_v1.py     # vistas previas
      ... hechicero_v1.py -- enemigo    # las mismas, como mago_enemigo (arte/previews/mago_enemigo/)

Desde la tarea mago-v2, el protagonista lleva la v2 (hechicero_v2.py) y esta v1 es el futuro enemigo «mago_enemigo»
(animaciones_v3.py -- personaje mago_enemigo).
"""
import math
import sys
from pathlib import Path

AQUI = Path(__file__).resolve().parent
PROYECTO = AQUI.parents[2]
sys.path[:0] = [str(AQUI), str(PROYECTO / "arte" / "kit")]
import bpy  # noqa: E402

import kit  # noqa: E402

PREVIEWS = PROYECTO / "arte" / "previews" / "hechicero"
GRANATE_HEX = "#6B1A24"  # el juego tiñe la capa con este color

# Medidas del sombrero (marco del pivote «cabeza»), compartidas con comprobar_choques.py.
# v1.1 (petición de Álvaro): cabeza más pequeña, sombrero más grande y ala caída y flexible, que deje ver solo
# la cara (no los costados ni el cogote). El ala es corta y algo levantada delante y larga y caída a los lados y
# detrás; cuelga de unos muelles (rig_ala) que la hacen ondear con el movimiento, como el fieltro.
ALA_Z = 0.35  # altura del arranque del ala (centro del pivote «sombrero»)
ALA_RI = 0.2  # radio interior del ala (queda bajo la copa)
ALA_R = 0.42  # radio exterior máximo (detrás)
CARA_R = 0.2
CARA_C = (0.0, 0.01, 0.2)
ESCALA_COPA = 1.2
ALA_GROSOR = 0.022
ALA_PUNTOS = 24  # puntos por vuelta
ALA_AROS = 7
ALA_CADENAS = 8  # muelles radiales del ala (2 huesos cada uno)
# v1.3: los faldones del abrigo (de la cintura a media pierna) cuelgan de muelles (rig_faldon) y ondean al andar.
FALDON_Z = (0.025, -0.115)  # de dónde a dónde baja (marco del pivote «torso»)
FALDON_R = (0.2, 0.235)  # radio arriba y abajo (se abre en campana)
FALDON_PUNTOS = 24
FALDON_AROS = 5
FALDON_CADENAS = 10  # muelles verticales alrededor (2 huesos cada uno)


def faldon_punto(phi, t):
    """Punto de la cara de fuera del faldón (marco de «torso»); t = 0 en la cintura, 1 en el bajo."""
    r = FALDON_R[0] + (FALDON_R[1] - FALDON_R[0]) * t ** 1.3
    z = FALDON_Z[0] + (FALDON_Z[1] - FALDON_Z[0]) * t
    return (r * math.sin(phi), 0.005 - r * math.cos(phi), z)


def _ala_w(phi):
    """0 delante, 1 detrás (phi = ángulo desde el frente -Y, hacia su izquierda +X)."""
    return ((1 - math.cos(phi)) / 2) ** 0.5


def ala_radio(phi):
    """Radio exterior del ala en esa dirección: corto delante (se ve la cara), largo detrás."""
    return 0.31 + (ALA_R - 0.31) * _ala_w(phi)


def ala_punto(phi, t):
    """Punto de la cara de arriba del ala (marco del pivote «sombrero»). t = 0 en el arranque, 1 en el borde."""
    w = _ala_w(phi)
    r = ALA_RI + (ala_radio(phi) - ALA_RI) * t
    caida = -0.015 + 0.2 * w  # delante se levanta un pelo; detrás cae casi 20 cm
    z = -caida * t ** 1.6 + 0.008 * math.sin(3 * phi) * t  # ondulación leve: fieltro, no plato
    return (r * math.sin(phi), -r * math.cos(phi), z)


def anadir_hechicero():
    """Añade las piezas del hechicero al caballero ya construido (llamar después de caballero_v3.construir())."""
    O = bpy.data.objects
    GRANATE = kit.material("granate", GRANATE_HEX, rough=0.85)
    GRANATE_OSC = kit.material("granate_oscuro", "#45101A", rough=0.9)
    GRIS = kit.material("sombrero_gris", "#3A3B40", rough=0.9)
    GRIS_OSC = kit.material("sombrero_gris_osc", "#26262A", rough=0.95)
    CAMISA = kit.material("camisa_pizarra", "#4A5058", rough=0.9)
    COBALTO = kit.material("cobalto", "#1F4FA8", rough=0.85)
    BOTA = kit.material("bota", "#5A3E28", rough=0.85)
    BOTA_OSC = kit.material("bota_oscura", "#3A281A", rough=0.9)
    GUANTE = kit.material("guante", "#2B211C", rough=0.9)
    LATON = kit.material("laton", "#B98A3A", rough=0.4, metal=0.5)
    SOMBRA = kit.material("rostro_sombra", "#121016", rough=1.0)
    OJO = kit.material("ojo_brasa", "#FFB63A", rough=0.5, emit=6.0)
    MADERA = kit.material("madera_baston", "#4E3220", rough=0.8)
    CRISTAL = kit.material("cristal_fuego", "#FF6A2A", rough=0.2, emit=4.0)

    # --- Piernas: pantalón liso cobalto y botas -------------------------------
    for lado in ("R", "L"):
        p = O[f"pierna_{lado}"]
        kit.cylinder(f"mago_pantalon_{lado}", 0.056, 0.05, 0.12, COBALTO, loc=(0, 0, -0.06), parent=p)
        kit.cylinder(f"mago_bota_cana_{lado}", 0.054, 0.054, 0.05, BOTA, loc=(0, 0, -0.13), parent=p)
        kit.cylinder(f"mago_bota_vuelta_{lado}", 0.058, 0.058, 0.014, BOTA_OSC, loc=(0, 0, -0.108), parent=p)
        kit.box(f"mago_bota_{lado}", (0.10, 0.165, 0.065), BOTA, bevel=0.02, loc=(0, -0.022, -0.168), parent=p)

    # --- Torso: abrigo largo granate abierto por delante, camisa pizarra, fajín ----
    t = O["torso"]
    kit.cylinder("mago_abrigo", 0.2, 0.165, 0.235, GRANATE, segments=10, loc=(0, 0.005, 0.1125), parent=t)
    _faldon(t, GRANATE)
    kit.prism("mago_camisa", [(-0.05, 0.21), (0.05, 0.21), (0.068, -0.025), (-0.068, -0.025)], 0.012, CAMISA,
              loc=(0, -0.183, 0), parent=t)
    for s in (-1, 1):  # ribetes de latón a los lados de la abertura
        kit.box(f"mago_ribete_{s}", (0.012, 0.012, 0.25), LATON, loc=(0.064 * s, -0.19, 0.1),
                rot=(0, -4 * s, 0), parent=t)
    kit.cylinder("mago_fajin", 0.192, 0.192, 0.045, GRANATE_OSC, segments=10, loc=(0, 0.005, 0.0), parent=t)
    kit.box("mago_hebilla", (0.045, 0.02, 0.05), LATON, bevel=0.006, loc=(0, -0.195, 0.0), parent=t)
    kit.box("mago_zurron", (0.07, 0.05, 0.08), BOTA, bevel=0.012, loc=(0.17, -0.06, 0.0), rot=(0, 0, 20),
            parent=t)

    # --- Brazos: hombros, mangas acampanadas con puño de latón, guantes ----------
    for lado, s in (("R", -1), ("L", 1)):
        h = O[f"hombro_{lado}"]
        kit.sphere(f"mago_hombro_{lado}", 0.078, GRANATE, loc=(0.01 * s, 0, 0), scale=(1.1, 1, 0.85), parent=h)
        kit.cylinder(f"mago_manga_{lado}", 0.064, 0.046, 0.13, GRANATE, loc=(0.02 * s, 0, -0.08), parent=h)
        kit.cylinder(f"mago_puno_{lado}", 0.066, 0.066, 0.016, LATON, segments=8, loc=(0.02 * s, 0, -0.143),
                     parent=h)
        kit.box(f"mago_guante_{lado}", (0.075, 0.075, 0.07), GUANTE, bevel=0.018, loc=(0.02 * s, 0, -0.17),
                parent=h)

    # --- Cabeza: rostro en sombra, ojos angulosos de brasa, cuello alto, sombrero ---
    c = O["cabeza"]
    kit.cylinder("mago_cuello", 0.2, 0.235, 0.09, GRANATE, segments=10, loc=(0, 0.01, 0.04), parent=c)
    kit.sphere("mago_cara", CARA_R, SOMBRA, u=8, v=6, loc=CARA_C, parent=c)  # en sombra: no hace falta más
    for s in (-1, 1):
        # Rombo inclinado: la esquina interior baja y la exterior sube (mirada de enfado), sin pupila redonda.
        forma = [(-0.036, -0.01), (-0.017, -0.026), (0.038, 0.003), (0.034, 0.031)]
        if s < 0:
            forma = [(-x, z) for x, z in reversed(forma)]
        kit.prism(f"mago_ojo_{s}", forma, 0.02, OJO, loc=(0.064 * s, -0.183, 0.205), rot=(0, 0, 20 * s),
                  parent=c)
    # El sombrero cuelga de su propio pivote (centro del ala): las animaciones lo aplastan un poco cuando
    # rozaría el suelo (voltereta, caída), como un sombrero de fieltro.
    som = kit.empty("sombrero", loc=(0, 0.01, ALA_Z), parent=c)
    _ala(som, GRIS)
    _copa(som, GRIS)
    E = ESCALA_COPA
    kit.cylinder("mago_cinta", 0.198 * E, 0.19 * E, 0.045 * E, GRIS_OSC, segments=10, loc=(0, 0.002, 0.035 * E),
                 parent=som)
    kit.box("mago_cinta_hebilla", (0.05, 0.015, 0.045 * E), LATON, bevel=0.005, loc=(0, -0.195 * E, 0.035 * E),
            parent=som)

    baston(O["mano_R"], MADERA, LATON, CRISTAL)
    bpy.context.view_layer.update()


def baston(mano, madera, laton, cristal):
    """Bastón (mano derecha): vara de madera con remate en garfio y un cristal de fuego. Lo comparte la v2
    (hechicero_v2.py: el bastón no cambia).
    Su pivote cuelga de mano_R con un giro fijo: con la mano en la pose de reposo (la de la espada, hacia fuera y
    abajo), el bastón queda casi vertical e inclinado hacia fuera, lejos del ala del sombrero."""
    b = kit.empty("baston", parent=mano)
    kit.orient(b, z_dir=(-0.42, -0.1, 1.0), y_hint=(0.0, 1.0, 0.0))
    kit.cylinder("baston_vara", 0.017, 0.02, 0.8, madera, segments=6, face_front=False, loc=(0, 0, 0.26), parent=b)
    kit.cylinder("baston_contera", 0.022, 0.012, 0.04, laton, segments=6, face_front=False, loc=(0, 0, -0.16),
                 parent=b)
    kit.cylinder("baston_anillo", 0.026, 0.026, 0.02, laton, segments=6, face_front=False, loc=(0, 0, 0.6),
                 parent=b)
    garfio = [(0, 0, 0.64), (0, 0, 0.7), (0.025, 0, 0.75), (0.07, 0, 0.765), (0.1, 0, 0.74), (0.095, 0, 0.7)]
    kit.tube("baston_garfio", garfio, [0.02, 0.02, 0.019, 0.017, 0.015, 0.011], madera, sides=6, parent=b)
    kit.sphere("baston_cristal", 0.04, cristal, u=6, v=4, loc=(0.04, 0, 0.705), scale=(1, 1, 1.3), parent=b)


COPA_RUTA = [(0, 0, 0.01), (0, 0.01, 0.11), (0, 0.03, 0.21), (0, 0.08, 0.29), (0, 0.15, 0.34), (0, 0.21, 0.35)]
COPA_RADIOS = (0.2, 0.16, 0.115, 0.07, 0.035, 0.01)
COPA_JUNTAS = (0, 2, 3, 4, 5)  # puntos de COPA_RUTA donde empiezan y acaban los 4 huesos de rig_copa


def _copa(som, mat):
    """Copa del sombrero: tubo de fieltro con piel sobre una cadena de 4 huesos (rig_copa) de la base a la punta,
    que se simula con muelles (más blanda hacia la punta): se cimbrea y cabecea con el movimiento."""
    E = ESCALA_COPA
    sub = 2
    ruta = kit.suavizar([(x * E, y * E, z * E) for x, y, z in COPA_RUTA], sub=sub)
    radios = kit.interpolar([r * E for r in COPA_RADIOS], sub=sub)
    juntas = [ruta[j * sub] for j in COPA_JUNTAS]
    rig, _ = kit.armadura("rig_copa", {"copa": juntas}, parent=som)
    copa = kit.tube("mago_copa", ruta, radios, mat, sides=10, parent=som)
    nb = len(juntas) - 1
    tramos = [j * sub for j in COPA_JUNTAS]

    def s_de(aro):  # posición a lo largo de la cadena (0..nb) del aro «aro» de la ruta
        for j in range(nb):
            if tramos[j] <= aro <= tramos[j + 1]:
                return j + (aro - tramos[j]) / (tramos[j + 1] - tramos[j])
        return nb
    kit.piel(copa, rig, [{f"copa_{i}": w for i, w in kit.tienda(s_de(v // copa["lados"]), nb).items()}
                         for v in range(len(copa.data.vertices))])


def _ala(som, mat):
    """Ala caída del sombrero, con piel sobre ALA_CADENAS muelles radiales (rig_ala) que la hacen ondear."""
    aros = []
    for r in range(ALA_AROS):
        t = r / (ALA_AROS - 1)
        aros.append([ala_punto(2 * math.pi * c / ALA_PUNTOS, t) for c in range(ALA_PUNTOS)])
    cadenas = {}
    for k in range(ALA_CADENAS):
        phi = 2 * math.pi * k / ALA_CADENAS
        cadenas[f"ala{k}"] = [ala_punto(phi, t) for t in (0.0, 0.5, 1.0)]
    rig, _ = kit.armadura("rig_ala", cadenas, parent=som)
    ala = kit.anillo("mago_ala", aros, ALA_GROSOR, mat, parent=som)
    pesos = []
    for v in range(len(ala.data.vertices)):
        r, c = divmod(v // 2, ALA_PUNTOS)
        t = r / (ALA_AROS - 1)
        u = c / ALA_PUNTOS * ALA_CADENAS  # posición entre cadenas (circular)
        k0 = int(u) % ALA_CADENAS
        f = u - int(u)
        d = {}
        for k, wk in ((k0, 1 - f), ((k0 + 1) % ALA_CADENAS, f)):
            if wk <= 0:
                continue
            for i, wb in kit.tienda(t * 2, 2).items():
                d[f"ala{k}_{i}"] = d.get(f"ala{k}_{i}", 0) + wk * wb
        pesos.append(d)
    kit.piel(ala, rig, pesos)


def _faldon(t, mat):
    """Faldones del abrigo: campana con piel sobre FALDON_CADENAS muelles verticales (rig_faldon), como el ala."""
    aros = [[faldon_punto(2 * math.pi * c / FALDON_PUNTOS, r / (FALDON_AROS - 1)) for c in range(FALDON_PUNTOS)]
            for r in range(FALDON_AROS)]
    cadenas = {f"faldon{k}": [faldon_punto(2 * math.pi * k / FALDON_CADENAS, s) for s in (0.0, 0.5, 1.0)]
               for k in range(FALDON_CADENAS)}
    rig, _ = kit.armadura("rig_faldon", cadenas, parent=t)
    fal = kit.anillo("mago_faldon", aros, 0.014, mat, radial=True, parent=t)
    pesos = []
    for v in range(len(fal.data.vertices)):
        r, c = divmod(v // 2, FALDON_PUNTOS)
        tt = r / (FALDON_AROS - 1)
        u = c / FALDON_PUNTOS * FALDON_CADENAS
        k0, f = int(u) % FALDON_CADENAS, u - int(u)
        d = {}
        for k, wk in ((k0, 1 - f), ((k0 + 1) % FALDON_CADENAS, f)):
            if wk <= 0:
                continue
            for i, wb in kit.tienda(tt * 2, 2).items():
                d[f"faldon{k}_{i}"] = d.get(f"faldon{k}_{i}", 0) + wk * wb
        pesos.append(d)
    kit.piel(fal, rig, pesos)


def solo_mago(raiz):
    """Deja solo el mago v1 (para «mago_enemigo», tarea mago-v2; se llama justo antes de exportar): borra las mallas
    que no son del mago (coraza, yelmo, penacho, espada, escudo...) y el esqueleto del penacho. La capa del caballero
    se queda, ya en granate (en el juego la teñía AparienciaJugador)."""
    for o in list(raiz.children_recursive):
        if o.type == "MESH" and not (es_del_hechicero(o.name) or es_del_baston(o.name) or o.name == "capa_tela"):
            bpy.data.objects.remove(o, do_unlink=True)
    if "rig_penacho" in bpy.data.objects:
        bpy.data.objects.remove(bpy.data.objects["rig_penacho"], do_unlink=True)
    bpy.data.objects["capa_tela"].data.materials[0] = kit.material("granate", GRANATE_HEX, rough=0.85)


def es_del_hechicero(nombre):
    return nombre.startswith("mago_")


def es_del_baston(nombre):
    return nombre == "baston" or nombre.startswith("baston_")


if __name__ == "__main__":
    import caballero_v3
    piv = caballero_v3.construir()
    anadir_hechicero()
    root = piv["Caballero"]
    ESPADA = {"empunadura", "pomo", "guarda", "guarda_punta_-1", "guarda_punta_1", "hoja", "acanaladura"}
    # Vista previa con la vestimenta de mago: se ocultan coraza, yelmo, penacho, espada y escudo.
    visibles = 0
    for o in root.children_recursive:
        if o.type != "MESH":
            continue
        mago = es_del_hechicero(o.name) or o.name.startswith("baston_") or o.name == "capa_tela"
        o.hide_render = not mago
        if mago:
            visibles += sum(len(p.vertices) - 2 for p in o.data.polygons)
    bpy.data.objects["capa_tela"].data.materials[0] = kit.material("granate", GRANATE_HEX)
    print("TRIANGULOS_HECHICERO", visibles)
    enemigo = "enemigo" in sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else False
    carpeta = PROYECTO / "arte" / "previews" / "mago_enemigo" if enemigo else PREVIEWS
    carpeta.mkdir(parents=True, exist_ok=True)
    SUELO = kit.material("suelo", "#5E6857", rough=0.95)
    kit.cylinder("suelo", 0.9, 0.9, 0.04, SUELO, segments=16, face_front=False, loc=(0, 0, -0.02))
    kit.setup_preview(res=640, samples=24, sun=3.8, ambient=1.0)
    for nombre, az, el, ortho, obj in [("v1_frente", 280, 14, 2.2, (-0.15, 0, 0.5)),
                                       ("v1_juego", 225, 35, 2.3, (-0.15, 0, 0.5)),
                                       ("v1_cara", 270, 6, 1.0, (0, -0.1, 0.65)),
                                       ("v1_espalda", 100, 14, 2.2, (-0.1, 0, 0.5))]:
        cam = kit.camera(f"cam_{nombre}", az, el, target=obj, ortho=ortho)
        kit.render(cam, str(carpeta / f"{nombre[3:] if enemigo else nombre}.png"))
    print("RENDER OK")
