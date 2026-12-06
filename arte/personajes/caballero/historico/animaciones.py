"""Animaciones del caballero, por código.

Cada animación es una lista de poses clave. Una pose dice cuánto se gira o se
desplaza cada pivote respecto a la postura de reposo (grados y metros).
Blender interpola entre claves. Todas se exportan al .glb como animaciones
con nombre, que el motor importa como clips.

Uso:
    python animaciones.py                 # graba todo y exporta el .glb
    python animaciones.py render caminar  # además renderiza esas animaciones
"""
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
import bpy  # noqa: E402
from mathutils import Vector  # noqa: E402

import kit  # noqa: E402
from caballero_v2 import construir  # noqa: E402

OUT = Path(__file__).parent / "out"
FRAMES = OUT / "anim"
FPS = 24

P = construir()
ORDEN = list(P.values())
REPOSO = {o.name: (o.location.copy(), o.rotation_euler.copy(), o.scale.copy()) for o in ORDEN}
sc = bpy.context.scene
sc.render.fps = FPS

# Nombres cortos de pivotes
RAIZ, T, C = "Caballero", "torso", "cabeza"
PR, PL, R, L, MR, ML = "pierna_R", "pierna_L", "hombro_R", "hombro_L", "mano_R", "mano_L"
CP = "capa"


def rot(x=0.0, y=0.0, z=0.0):
    return {"rot": (x, y, z)}


def loc(x=0.0, y=0.0, z=0.0):
    return {"loc": (x, y, z)}


def aplicar(pose):
    for o in ORDEN:
        l0, r0, s0 = REPOSO[o.name]
        p = pose.get(o.name, {})
        dr = p.get("rot", (0, 0, 0))
        dl = p.get("loc", (0, 0, 0))
        ds = p.get("scale", (1, 1, 1))
        o.location = l0 + Vector(dl)
        o.rotation_euler = (r0.x + math.radians(dr[0]), r0.y + math.radians(dr[1]),
                            r0.z + math.radians(dr[2]))
        o.scale = (s0.x * ds[0], s0.y * ds[1], s0.z * ds[2])


def min_z():
    bpy.context.view_layer.update()
    m = 1e9
    for o in P[RAIZ].children_recursive:
        if o.type == "MESH":
            mw = o.matrix_world
            for v in o.data.vertices:
                m = min(m, (mw @ v.co).z)
    return m


def clave(frame, pose, suelo=False, elevar=0.0):
    sc.frame_set(frame)
    aplicar(pose)
    if suelo:  # apoya el personaje justo sobre el suelo (para caídas)
        P[RAIZ].location.z += -min_z() + elevar
    for o in ORDEN:
        for path in ("location", "rotation_euler", "scale"):
            o.keyframe_insert(path, frame=frame)


# --- Definición de animaciones ---------------------------------------------
# nombre: (fotogramas, bucle, cámara (azimut, elevación, escala, objetivo), claves)

def caminar():
    a = {PR: rot(-22), PL: rot(22), R: rot(10), L: rot(-8), T: rot(4, 0, -5), C: rot(-3, 0, 5),
         RAIZ: loc(0, 0, -0.016), CP: rot(10, 0, 3)}
    medio = {T: {"rot": (4, 0, 0), "loc": (0, 0, 0.01)}, C: rot(-3), CP: rot(5)}
    b = {PR: rot(22), PL: rot(-22), R: rot(-8), L: rot(10), T: rot(4, 0, 5), C: rot(-3, 0, -5),
         RAIZ: loc(0, 0, -0.016), CP: rot(10, 0, -3)}
    return [(1, a, {}), (7, medio, {}), (13, b, {}), (19, medio, {}), (25, a, {})]


def correr():
    a = {PR: rot(-45), PL: rot(40), R: rot(30), L: rot(-25), T: rot(14, 0, -8), C: rot(-10, 0, 6),
         RAIZ: loc(0, 0, -0.05), CP: rot(32, 0, 6)}
    vuelo = {T: {"rot": (14, 0, 0), "loc": (0, 0, 0.01)}, C: rot(-10), RAIZ: loc(0, 0, 0.05),
             CP: rot(42)}
    b = {PR: rot(40), PL: rot(-45), R: rot(-25), L: rot(30), T: rot(14, 0, 8), C: rot(-10, 0, -6),
         RAIZ: loc(0, 0, -0.05), CP: rot(32, 0, -6)}
    return [(1, a, {}), (5, vuelo, {}), (9, b, {}), (13, vuelo, {}), (17, a, {})]


def saltar():
    return [
        (1, {}, {}),
        (6, {RAIZ: {"scale": (1.1, 1.1, 0.86)}, T: rot(12), R: rot(25), L: rot(25), C: rot(-6)}, {}),
        (9, {RAIZ: {"loc": (0, 0, 0.06), "scale": (0.92, 0.92, 1.12)}, T: rot(-4), R: rot(-35),
             L: rot(-35), PR: rot(12), PL: rot(12), CP: rot(-6)}, {}),
        (14, {RAIZ: loc(0, 0, 0.30), PR: rot(-25), PL: rot(20), R: rot(-45), L: rot(-45),
              CP: rot(-8)}, {}),
        (18, {RAIZ: loc(0, 0, 0.36), PR: rot(-15), PL: rot(10), R: rot(-40, 20), L: rot(-40, -20),
              CP: rot(15)}, {}),
        (23, {RAIZ: loc(0, 0, 0.18), R: rot(-20, 30), L: rot(-20, -30), T: rot(6), CP: rot(38)}, {}),
        (26, {RAIZ: {"scale": (1.14, 1.14, 0.84)}, T: rot(14), R: rot(15), L: rot(15),
              PR: rot(-10), PL: rot(10), CP: rot(12)}, {}),
        (30, {RAIZ: {"scale": (0.96, 0.96, 1.05)}, T: rot(2)}, {}),
        (36, {}, {}),
    ]


def atacar():
    return [
        (1, {}, {}),
        # Preparación: espada atrás por encima del hombro, torso girado
        (7, {R: rot(-60), MR: rot(-60), T: rot(-8, 0, -25), C: rot(-4, 0, 12), L: rot(15),
             PR: rot(15), PL: rot(-12), RAIZ: loc(0, 0.02, 0)}, {}),
        # Tajo: zancada adelante y la hoja cae
        (10, {R: rot(-15), MR: rot(75), T: rot(14, 0, 20), C: rot(6, 0, -10), L: rot(-10),
              PR: rot(-30), PL: rot(20), RAIZ: loc(0, -0.08, -0.01), CP: rot(25, 0, -8)}, {}),
        (12, {R: rot(5), MR: rot(100), T: rot(16, 0, 28), C: rot(8, 0, -14), L: rot(-12),
              PR: rot(-30), PL: rot(22), RAIZ: loc(0, -0.09, -0.012), CP: rot(30, 0, -10)}, {}),
        (18, {R: rot(0), MR: rot(90), T: rot(12, 0, 22), C: rot(6, 0, -10), L: rot(-8),
              PR: rot(-25), PL: rot(18), RAIZ: loc(0, -0.09, -0.01), CP: rot(12)}, {}),
        (26, {}, {}),
    ]


def defender():
    guardia = {L: rot(-65, 0, -35), ML: rot(60), T: rot(12, 0, 12), R: rot(22), C: rot(8),
               PL: rot(-18), PR: rot(18), RAIZ: {"scale": (1.05, 1.05, 0.92)}, CP: rot(4)}
    golpe = {L: rot(-48, 0, -28), ML: rot(46), T: rot(-6, 0, 6), R: rot(28), C: rot(-6),
             PL: rot(-14), PR: rot(22), RAIZ: {"loc": (0, 0.07, 0), "scale": (1.08, 1.08, 0.9)},
             CP: rot(-8)}
    tras = dict(guardia)
    tras[RAIZ] = {"loc": (0, 0.06, 0), "scale": (1.05, 1.05, 0.92)}
    tras[CP] = rot(8)
    return [(1, {}, {}), (6, guardia, {}), (12, guardia, {}), (14, golpe, {}), (18, tras, {}),
            (24, tras, {}), (30, {}, {})]


def recibir_dano():
    return [
        (1, {}, {}),
        (3, {T: rot(-22, 0, 8), C: rot(-18), R: rot(25, 25), L: rot(25, -25), PR: rot(12),
             RAIZ: {"loc": (0, 0.05, 0), "scale": (0.95, 0.95, 1.05)}}, {}),
        (6, {T: rot(-26, 0, 10), C: rot(-20), R: rot(30, 30), L: rot(30, -30), PR: rot(18),
             PL: rot(-8), RAIZ: loc(0, 0.09, 0), CP: rot(14)}, {}),
        (11, {T: rot(-8, 0, 3), C: rot(-5), R: rot(8, 8), L: rot(8, -8), PR: rot(5),
              RAIZ: loc(0, 0.1, 0)}, {}),
        (18, {}, {}),
    ]


def caer_bocabajo():
    brazos = {R: rot(-70, 75), L: rot(-70, -75), PR: rot(0, 8), PL: rot(0, -8), MR: rot(60), CP: rot(-14)}
    tendido = {**brazos, RAIZ: {"rot": (88, 0, 0), "loc": (0, -0.07, 0)}, T: rot(2), C: rot(-6, 0, 70)}
    return [
        (1, {}, {}),
        (3, {T: rot(-22, 0, 8), C: rot(-18), R: rot(25, 25), L: rot(25, -25), RAIZ: loc(0, 0.04, 0)}, {}),
        (7, {T: rot(12, 0, -6), C: rot(12), R: rot(35), L: rot(35), PR: rot(-10), PL: rot(15),
             RAIZ: loc(0, 0.02, 0)}, {}),
        (12, {RAIZ: {"rot": (15, 0, 0)}, T: rot(14), C: rot(6), R: rot(-20, 40), L: rot(-20, -40),
              PL: rot(10)}, {}),
        (18, {RAIZ: {"rot": (48, 0, 0), "loc": (0, -0.03, 0)}, T: rot(10), C: rot(-12),
              R: rot(-50, 60), L: rot(-50, -60), MR: rot(30), CP: rot(30)}, {}),
        (22, {**brazos, RAIZ: {"rot": (86, 0, 0), "loc": (0, -0.06, 0)}, T: rot(4), C: rot(-20)},
         {"suelo": True}),
        (25, {**brazos, RAIZ: {"rot": (78, 0, 0), "loc": (0, -0.065, 0)}, C: rot(-14, 0, 40),
              CP: rot(-4)},
         {"suelo": True, "elevar": 0.03}),
        (29, tendido, {"suelo": True}),
        (40, tendido, {"suelo": True}),
    ]


def reposo():
    inspira = {T: {"rot": (-1.5, 0, 0), "loc": (0, 0, 0.008)}, R: rot(-3), L: rot(-3), C: rot(-2)}
    return [(1, {}, {}), (25, inspira, {}), (49, {}, {})]


ANIMS = {
    # nombre: (fotogramas, bucle, (azimut, elevación, escala, objetivo), función)
    "reposo": (48, True, (250, 20, 1.6, (0, 0, 0.5)), reposo),
    "caminar": (24, True, (195, 10, 1.6, (0, 0, 0.5)), caminar),
    "correr": (16, True, (195, 10, 1.6, (0, 0, 0.5)), correr),
    "saltar": (36, False, (235, 18, 2.0, (0, 0, 0.7)), saltar),
    "atacar": (26, False, (225, 22, 1.9, (0, -0.05, 0.5)), atacar),
    "defender": (30, False, (290, 18, 1.7, (0, 0, 0.5)), defender),
    "recibir_dano": (18, False, (235, 20, 1.7, (0, 0.05, 0.5)), recibir_dano),
    "caer_bocabajo": (40, False, (215, 32, 2.2, (0, -0.4, 0.35)), caer_bocabajo),
}


def grabar(nombre):
    for o in ORDEN:
        ad = o.animation_data_create()
        ad.action = bpy.data.actions.new(f"{nombre}|{o.name}")
    for f, pose, kw in ANIMS[nombre][3]():
        clave(f, pose, **kw)


def archivar(nombre):
    """Pasa la animación activa a una pista NLA con su nombre (= clip en el .glb)."""
    for o in ORDEN:
        ad = o.animation_data
        act, slot = ad.action, getattr(ad, "action_slot", None)
        pista = ad.nla_tracks.new()
        pista.name = nombre
        tira = pista.strips.new(nombre, 1, act)
        if slot is not None and hasattr(tira, "action_slot") and tira.action_slot is None:
            tira.action_slot = slot
        ad.action = None
    aplicar({})


def renderizar(nombre):
    n, bucle, (az, el, escala, objetivo), _ = ANIMS[nombre]
    cam = kit.camera(f"cam_{nombre}", az, el, target=objetivo, ortho=escala)
    carpeta = FRAMES / nombre
    carpeta.mkdir(parents=True, exist_ok=True)
    for f in range(1, n + 1):
        sc.frame_set(f)
        kit.render(cam, str(carpeta / f"{f:03d}.png"))


if __name__ == "__main__":
    # Funciona igual con "python animaciones.py render x" que con
    # "blender --background --python animaciones.py -- render x"
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else sys.argv[1:]
    a_renderizar = args[1:] if args and args[0] == "render" else []
    if a_renderizar:
        kit.cylinder("suelo", 0.9, 0.9, 0.04, kit.material("suelo", "#5E6857", rough=0.95),
                     segments=16, face_front=False, loc=(0, -0.2, -0.02))
        kit.setup_preview(res=360, samples=10, sun=3.8, ambient=1.0)
    for nombre in ANIMS:
        grabar(nombre)
        if nombre in a_renderizar:
            renderizar(nombre)
        archivar(nombre)

    bpy.context.view_layer.update()
    for ob in sc.objects:
        ob.select_set(False)
    for ob in [P[RAIZ], *P[RAIZ].children_recursive]:
        ob.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(OUT / "caballero_v2_animado.glb"), export_format="GLB",
                              use_selection=True, export_animations=True,
                              export_animation_mode="NLA_TRACKS", export_anim_slide_to_zero=True)
    print("EXPORT OK")
