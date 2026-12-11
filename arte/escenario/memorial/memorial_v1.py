"""Memorial v1 — túmulo de un caballero caído (tarea mecanica-memorial).

Petición de Álvaro: «Cuando vuelve, hay una lápida hecha con el escudo y la espada, sobre un montón de piedras a modo
de pequeño túmulo.» Señales de lugar seguro (decididas con él): un candil cálido, una cinta del color de la capa del
caído atada a la espada.

Piezas (cada una, un objeto del .glb; origen en el suelo, en el centro de la base; frente = -Y en Blender):
  memorial_piedras   montón de piedras low-poly suavizadas, más alto en el centro-detrás
  memorial_espada    la espada del caballero v3, clavada vertical entre las piedras de detrás (cruz a ≈ 0,68 m)
  memorial_escudo    el escudo del caballero v3, apoyado contra las piedras delante de la espada, inclinado ≈ 15°
  memorial_cinta     jirón de tela atado bajo la cruz (blanco: el juego lo tiñe por override con el color de la capa)
  memorial_candil    candil de hierro con su cristal (la luz la pone el juego en el vacío «luz_candil»)
La espada y el escudo salen de caballero_v3.construir() (fuente de verdad: los scripts), fundidos como en
armas_rotas_v1.py.

Uso:  blender --background --python arte/escenario/memorial/memorial_v1.py      # .glb y hoja de vistas
"""
import math
import random
import sys
from pathlib import Path

AQUI = Path(__file__).resolve().parent
PROYECTO = AQUI.parents[2]
sys.path[:0] = [str(PROYECTO / "arte" / "personajes" / "caballero"), str(PROYECTO / "arte" / "kit"),
                str(PROYECTO / "arte" / "escenario" / "armas_rotas")]
import bmesh  # noqa: E402
import bpy  # noqa: E402
from mathutils import Matrix, Vector  # noqa: E402

import caballero_v3  # noqa: E402
import kit  # noqa: E402
from armas_rotas_v1 import fundir  # noqa: E402

PREVIEWS = PROYECTO / "arte" / "previews" / "memorial"
EXPORTADOS = PROYECTO / "arte" / "exportados" / "memorial"

# Montón: elipse de la base (semiejes x, y), centrada un poco hacia atrás.
CENTRO_Y = 0.06
CRUZ_Z = 0.68  # altura de la guarda de la espada
ESPADA_Y = 0.10  # dónde se clava (detrás del centro)
SEMILLA = 7

# Piedras: (ángulo en la elipse en grados o None = centro, radio relativo de la elipse, z, tamaño, aplastado)
PIEDRAS = [
    # base: un corro
    *[(a, 1.0, 0.07, 0.15 + 0.03 * ((i * 37) % 3) / 2, 0.62) for i, a in enumerate(range(0, 360, 40))],
    # segunda fila, más adentro
    *[(a, 0.55, 0.2, 0.13, 0.7) for a in (20, 92, 164, 236, 308)],
    # remate, junto a la espada
    (60, 0.2, 0.33, 0.11, 0.75),
    (220, 0.22, 0.32, 0.1, 0.75),
]
SEMIEJES = (0.44, 0.3)


def unir(nombre, objetos):
    """Funde varios objetos en uno (con sus materiales) y borra los originales."""
    bm = bmesh.new()
    mats = []
    for o in objetos:
        me = o.data.copy()
        me.transform(o.matrix_world)
        base = len(mats)
        mats.extend(me.materials)
        tmp = bmesh.new()
        tmp.from_mesh(me)
        for f in tmp.faces:
            f.material_index += base
        me2 = bpy.data.meshes.new("tmp")
        tmp.to_mesh(me2)
        tmp.free()
        bm.from_mesh(me2)
        bpy.data.meshes.remove(me2)
        bpy.data.meshes.remove(me)
    for o in objetos:
        bpy.data.objects.remove(o, do_unlink=True)
    return objeto(nombre, bm, mats)


def objeto(nombre, bm, mats):
    me = bpy.data.meshes.new(nombre)
    bm.to_mesh(me)
    bm.free()
    for m in mats:
        me.materials.append(m)
    o = bpy.data.objects.new(nombre, me)
    bpy.context.scene.collection.objects.link(o)
    return o


def piedras():
    rng = random.Random(SEMILLA)
    PIEDRA = kit.material("memorial_piedra", "#5B5D63", rough=0.95)
    objs = []
    for i, (a, rel, z, r, aplastado) in enumerate(PIEDRAS):
        ang = math.radians(a + rng.uniform(-8, 8))
        x = math.cos(ang) * SEMIEJES[0] * rel
        y = CENTRO_Y + math.sin(ang) * SEMIEJES[1] * rel
        # Esfera de 6 × 5 (48 triángulos), sin los lados de más que kit.sphere pone según el radio: con 16 piedras,
        # el montón se queda en ≈ 770 triángulos y sigue redondo con el sombreado suave.
        bm = bmesh.new()
        bmesh.ops.create_uvsphere(bm, u_segments=6, v_segments=5, radius=r)
        o = kit._obj(f"piedra_{i}", bm, PIEDRA, loc=(x, y, z),
                     scale=(rng.uniform(0.9, 1.25), rng.uniform(0.85, 1.1), aplastado))
        o.rotation_euler = (rng.uniform(-0.2, 0.2), rng.uniform(-0.2, 0.2), rng.uniform(0, math.tau))
        for v in o.data.vertices:  # irregular: cada vértice un poco hacia dentro o hacia fuera
            v.co *= rng.uniform(0.86, 1.1)
        objs.append(o)
    bpy.context.view_layer.update()
    o = unir("memorial_piedras", objs)
    bajo = min(v.co.z for v in o.data.vertices)
    for v in o.data.vertices:
        v.co.z = max(v.co.z, 0.0)  # nada por debajo del suelo
    print("piedras: z mínima antes de recortar", round(bajo, 3))
    for p in o.data.polygons:
        p.use_smooth = True
    return o


def arma(nombre, mano, matriz):
    bm, mats = fundir(mano)
    o = objeto(nombre, bm, mats)
    o.data.transform(matriz)
    return o


def espada(mano):
    # Hoja hacia abajo (180° sobre Y): la guarda (z = 0,075 en el marco de la mano) a CRUZ_Z.
    m = Matrix.Translation((0.0, ESPADA_Y, CRUZ_Z + 0.075)) @ Matrix.Rotation(math.pi, 4, "Y")
    return arma("memorial_espada", mano, m)


def escudo(mano):
    # Cara (-Y en el marco de la mano) al frente, borde de arriba echado ≈ 15° hacia atrás; luego se apoya en el suelo,
    # centrado en x y con la espalda contra las piedras de delante.
    o = arma("memorial_escudo", mano, Matrix.Rotation(math.radians(-15), 4, "X"))
    vs = [v.co for v in o.data.vertices]
    cx = (min(v.x for v in vs) + max(v.x for v in vs)) / 2
    o.data.transform(Matrix.Translation((-cx, -0.17 - max(v.y for v in vs), 0.01 - min(v.z for v in vs))))
    return o


def cinta():
    """Jirón atado a un brazo de la guarda, colgando: dos tiras que se abren un poco, una más larga."""
    TELA = kit.material("memorial_cinta", "#E8E4DA", rough=0.9)
    x, z = 0.085, CRUZ_Z
    nudo = kit.box("cinta_nudo", (0.03, 0.05, 0.05), TELA, loc=(x, ESPADA_Y, z))
    tiras = [
        kit.prism("cinta_tira_0", [(-0.016, 0.0), (0.016, 0.0), (0.05, -0.26), (0.018, -0.26)], 0.006, TELA,
                  loc=(x, ESPADA_Y - 0.028, z - 0.01), rot=(0, 0, 8)),
        kit.prism("cinta_tira_1", [(-0.016, 0.0), (0.016, 0.0), (0.012, -0.19), (-0.02, -0.19)], 0.006, TELA,
                  loc=(x - 0.006, ESPADA_Y - 0.02, z - 0.01), rot=(0, 0, -6)),
    ]
    bpy.context.view_layer.update()
    return unir("memorial_cinta", [nudo, *tiras])


def candil():
    HIERRO = kit.material("memorial_hierro", "#2B2A2E", rough=0.6, metal=0.7)
    CRISTAL = kit.material("memorial_cristal", "#F2B45A", rough=0.3, emit=2.0)
    x, y = 0.36, CENTRO_Y - 0.2
    z0 = 0.17  # apoyado sobre las piedras del corro
    partes = [
        kit.box("candil_base", (0.075, 0.075, 0.018), HIERRO, bevel=0.004, loc=(x, y, z0 + 0.009)),
        kit.box("candil_cristal", (0.055, 0.055, 0.07), CRISTAL, loc=(x, y, z0 + 0.053)),
        kit.cylinder("candil_tejado", 0.05, 0.012, 0.035, HIERRO, segments=4, loc=(x, y, z0 + 0.105),
                     rot=(0, 0, 45)),
    ]
    for sx in (-1, 1):
        for sy in (-1, 1):
            partes.append(kit.box(f"candil_poste_{sx}_{sy}", (0.008, 0.008, 0.075), HIERRO,
                                  loc=(x + 0.03 * sx, y + 0.03 * sy, z0 + 0.053)))
    bpy.context.view_layer.update()
    o = unir("memorial_candil", partes)
    luz = kit.empty("luz_candil", loc=(x, y, z0 + 0.06))
    return o, luz


def construir():
    pivotes = caballero_v3.construir()
    piezas = [espada(pivotes["mano_R"]), escudo(pivotes["mano_L"])]
    for o in list(bpy.data.objects):
        if o not in piezas:
            bpy.data.objects.remove(o, do_unlink=True)
    piezas.append(piedras())
    piezas.append(cinta())
    c, luz = candil()
    piezas.append(c)
    raiz = kit.empty("Memorial")
    for o in piezas + [luz]:
        o.parent = raiz
    return raiz, piezas


def exportar(raiz):
    EXPORTADOS.mkdir(parents=True, exist_ok=True)
    for o in bpy.context.scene.objects:
        o.select_set(False)
    for o in [raiz, *raiz.children_recursive]:
        o.select_set(True)
    ruta = EXPORTADOS / "memorial_v1.glb"
    bpy.ops.export_scene.gltf(filepath=str(ruta), export_format="GLB", use_selection=True, export_animations=False)
    print("EXPORT OK", ruta.name)


if __name__ == "__main__":
    PREVIEWS.mkdir(parents=True, exist_ok=True)
    raiz, piezas = construir()
    tris = 0
    for o in piezas:
        o.data.calc_loop_triangles()
        n = len(o.data.loop_triangles)
        print("TRIANGULOS", o.name, n)
        tris += n
    print("TRIANGULOS TOTAL", tris)
    alto = max((o.matrix_world @ v.co).z for o in piezas for v in o.data.vertices)
    print("ALTO", round(alto, 3))
    exportar(raiz)
    SUELO = kit.material("suelo", "#4E5247", rough=0.95)
    kit.box("suelo", (3.0, 3.0, 0.02), SUELO, loc=(0, 0, -0.01))
    kit.setup_preview(res=700, samples=24, sun=3.4, ambient=1.0)
    for sufijo, az, el, ortho in [("frente", 270, 8, 1.5), ("tres_cuartos", 235, 25, 1.5), ("lado", 180, 8, 1.5),
                                  ("juego", 225, 40, 2.6)]:
        cam = kit.camera(f"cam_{sufijo}", az, el, target=(0, 0, 0.3), ortho=ortho)
        kit.render(cam, str(PREVIEWS / f"memorial_{sufijo}.png"))
    print("RENDER OK")
