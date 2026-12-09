"""Armas guardadas a la espalda (tarea guardar-armas): «cruz baja».

Copias de la espada, el escudo y el bastón, ya colocadas en la espalda, en pivotes vacíos bajo «torso»:

    torso
    └─ fundas                 (el juego lo desplaza hacia atrás con la túnica: FUNDAS_TUNICA)
       ├─ funda_espada        espada casi horizontal en los riñones, empuñadura a la derecha
       ├─ funda_escudo        escudo encima (más lejos del cuerpo), con la estrella hacia atrás
       └─ funda_baston        bastón como la espada, con el cristal a la izquierda

Las copias se llaman «funda_<pieza>» (funda_hoja, funda_escudo_borde, funda_baston_vara...). El juego las importa
ocultas y solo las enseña con las armas guardadas, ocultando a la vez las de la mano: nunca se ven las dos, así que
no suman al presupuesto de triángulos visibles.

Convenciones de Blender: frente del personaje -Y (la espalda es +Y), su derecha -X, arriba +Z. Medidas en el marco
del torso (origen en la cintura, a 0,20 m del suelo).

    blender --background --python arte/personajes/caballero/fundas.py          # vistas de espalda (coraza y túnica)
"""
import math
import sys
from pathlib import Path

AQUI = Path(__file__).resolve().parent
PROYECTO = AQUI.parents[2]
sys.path[:0] = [str(AQUI), str(PROYECTO / "arte" / "kit")]
import bpy  # noqa: E402
from mathutils import Matrix, Vector  # noqa: E402

import kit  # noqa: E402

# Inclinación de la espada y el bastón (grados sobre la horizontal; la punta, a la izquierda y más alta). Ajustable.
INCLINACION = 22.0
# Colocación en el marco del torso (ajustable): dónde queda el centro de la empuñadura, el centro del escudo y el
# agarre del bastón. «y» es la distancia hacia atrás: la capa roja del caballero queda a ≈ 0,23 m en los riñones.
EMPUNADURA = Vector((-0.20, 0.28, -0.03))
ESCUDO = Vector((0.0, 0.35, 0.17))  # centro del campo; la cara de atrás, a ≈ 0,315
ESCUDO_INCLINACION = 8.0  # el borde de arriba un poco hacia atrás, lejos del yelmo
BASTON = Vector((-0.20, 0.27, -0.03))
# Con la túnica, la capa granate es más ancha (≈ 0,36 m en los riñones): todo el grupo se desplaza hacia atrás.
# El juego (AparienciaJugador) y comprobar_choques.py aplican este desplazamiento (marco del torso, metros).
FUNDAS_TUNICA = Vector((0.0, 0.115, 0.0))

PREVIEWS = PROYECTO / "arte" / "previews" / "caballero"


def _girar(z_dir, y_dir):
    z = Vector(z_dir).normalized()
    y = Vector(y_dir)
    y = (y - y.dot(z) * z).normalized()
    return Matrix((y.cross(z), y, z)).transposed()


def _copiar(origen, destino, piezas):
    """Copia «piezas» (hijas de «origen») bajo «destino», en la misma posición relativa. Devuelve las copias."""
    bpy.context.view_layer.update()
    inv = origen.matrix_world.inverted()
    copias = []
    for p in piezas:
        rel = inv @ p.matrix_world
        c = p.copy()  # comparte la malla y los modificadores (sombreado suave)
        c.name = "funda_" + p.name
        bpy.context.scene.collection.objects.link(c)
        c.parent = destino
        c.matrix_parent_inverse = Matrix.Identity(4)
        c.matrix_basis = rel
        copias.append(c)
    return copias


def _pivote(nombre, padre, loc, giro):
    piv = kit.empty(nombre, parent=padre)
    piv.matrix_parent_inverse = Matrix.Identity(4)
    piv.matrix_basis = Matrix.Translation(loc) @ giro.to_4x4()
    return piv


def anadir_fundas():
    """Añade el grupo «fundas» al protagonista ya construido (caballero_v3 + hechicero_v2). Devuelve las copias."""
    O = bpy.data.objects
    torso = O["torso"]
    grupo = kit.empty("fundas", parent=torso)
    a = math.radians(INCLINACION)
    eje = Vector((math.cos(a), 0.0, math.sin(a)))  # de la empuñadura a la punta: hacia la izquierda (+X) y arriba
    copias = []
    # Espada: en mano_R, la hoja va por +Z y su plano es XZ (el canto, ±Y). A la espalda, el plano de la hoja queda
    # de cara a la cámara de atrás: el Y de la espada, hacia atrás (+Y del torso).
    espada = [o for o in O["mano_R"].children if o.type == "MESH"]
    piv = _pivote("funda_espada", grupo, EMPUNADURA, _girar(eje, (0, 1, 0)))
    copias += _copiar(O["mano_R"], piv, espada)
    # Escudo: en mano_L, plano XZ con la estrella hacia -Y y el centro en (0,05, -0,117, 0,04). A la espalda, la
    # estrella mira hacia atrás (+Y del torso) y la punta de la lágrima abajo.
    escudo = [o for o in O["mano_L"].children if o.type == "MESH" and o.name.startswith("escudo_")]
    b = math.radians(ESCUDO_INCLINACION)
    giro = _girar((0, math.sin(b), math.cos(b)), (0, -math.cos(b), math.sin(b)))
    centro_local = Vector((0.05, -0.117, 0.04))
    piv = _pivote("funda_escudo", grupo, ESCUDO - giro @ centro_local, giro)
    copias += _copiar(O["mano_L"], piv, escudo)
    # Bastón: su pivote va por +Z (vara) con el garfio hacia +X; a la espalda, la vara por el eje y el garfio arriba.
    if "baston" in O:
        baston = [o for o in O["baston"].children if o.type == "MESH"]
        arriba = Vector((-math.sin(a), 0.0, math.cos(a)))
        piv = _pivote("funda_baston", grupo, BASTON, _girar(eje, arriba.cross(eje)))
        copias += _copiar(O["baston"], piv, baston)
    bpy.context.view_layer.update()
    return copias


def mostrar(raiz, tunica, guardadas, con_escudo=True, arma="espada"):
    """Deja visibles las mallas de una combinación (para las vistas): vestimenta, arma, escudo y dónde van."""
    import hechicero_v2 as HECH
    O = bpy.data.objects
    O["fundas"].location = FUNDAS_TUNICA if tunica else Vector()
    espada = {o.name for o in O["mano_R"].children if o.type == "MESH"}
    escudo = {o.name for o in O["mano_L"].children if o.type == "MESH" and o.name.startswith("escudo_")}
    baston = {o.name for o in O["baston"].children} if "baston" in O else set()
    armas = (espada if arma == "espada" else baston) | (escudo if con_escudo else set())
    for o in raiz.children_recursive:
        if o.type != "MESH":
            continue
        n = o.name
        if n.startswith("funda_"):
            ver = guardadas and n[6:] in armas
        elif n in espada or n in escudo or n in baston:
            ver = not guardadas and n in armas
        elif HECH.es_del_hechicero(n):
            ver = tunica
        else:
            ver = not tunica
        o.hide_render = not ver
        o.hide_viewport = not ver


if __name__ == "__main__":
    import caballero_v3
    import hechicero_v2
    piv = caballero_v3.construir()
    hechicero_v2.anadir_hechicero()
    copias = anadir_fundas()
    root = piv["Caballero"]
    print("COPIAS", len(copias), "TRIANGULOS_COPIAS", sum(sum(len(p.vertices) - 2 for p in c.data.polygons)
                                                          for c in copias))
    SUELO = kit.material("suelo", "#5E6857", rough=0.95)
    kit.cylinder("suelo", 0.9, 0.9, 0.04, SUELO, segments=16, face_front=False, loc=(0, 0, -0.02))
    kit.setup_preview(res=520, samples=20, sun=3.8, ambient=1.0)
    vistas = [("espalda", 90, 12, 2.0), ("tres_cuartos", 45, 30, 2.0), ("perfil", 180, 8, 2.0),
              ("juego", 135, 35, 2.1)]
    for nombre_combo, tunica, arma in (("coraza", False, "espada"), ("tunica", True, "baston"),
                                       ("tunica_espada", True, "espada")):
        mostrar(root, tunica, True, True, arma)
        for nombre, az, el, ortho in vistas:
            cam = kit.camera(f"cam_{nombre_combo}_{nombre}", az, el, target=(0, 0.1, 0.45), ortho=ortho)
            kit.render(cam, str(PREVIEWS / "fundas" / f"{nombre_combo}_{nombre}.png"))
    print("RENDER OK")
