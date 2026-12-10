"""Armas rotas v1 — fragmentos de la espada y el escudo del caballero v3 (tarea mejora-tutorial).

Petición de Álvaro: «Espadas y escudos rotos en la hoguera: no se ve bien qué son, deberían ser similares a la espada
y escudo del personaje, pero fragmentados. Tomamos solo el que está completo, así el jugador entiende qué hacer.»

Se construye el caballero con su propio script (caballero_v3.construir: la fuente de verdad son los scripts), se
quedan solo la espada (todo lo que cuelga de mano_R) y el escudo (de mano_L), se funden y se parten con planos
(bisect con relleno del corte), dos planos por corte para que el borde quede quebrado.

Fragmentos (cada uno, un objeto con su nombre, tumbado en el suelo: cara plana hacia arriba, el punto más bajo en
z = 0 y el origen en el centro de su huella):
  espada_empunadura  pomo, empuñadura, guarda y el primer tercio de hoja
  espada_trozo       un trozo de hoja del medio
  espada_punta       la punta
  escudo_mitad       algo más de la mitad del escudo, con media estrella, borde astillado
  escudo_trozo       un pico del escudo
Materiales, los del caballero (el juego los apaga como a los cuerpos).

Uso:  blender --background --python arte/escenario/armas_rotas/armas_rotas_v1.py      # .glb y hoja de vistas
"""
import math
import sys
from pathlib import Path

AQUI = Path(__file__).resolve().parent
PROYECTO = AQUI.parents[2]
sys.path[:0] = [str(PROYECTO / "arte" / "personajes" / "caballero"), str(PROYECTO / "arte" / "kit")]
import bmesh  # noqa: E402
import bpy  # noqa: E402
from mathutils import Matrix, Vector  # noqa: E402

import caballero_v3  # noqa: E402
import kit  # noqa: E402

PREVIEWS = PROYECTO / "arte" / "previews" / "armas_rotas"
EXPORTADOS = PROYECTO / "arte" / "exportados" / "armas_rotas"

# Cortes en el marco de la mano: (punto, normal). Se queda lo que hay por el lado negativo de la normal de todos. La
# espada se parte con un solo plano inclinado por corte (dos dejarían un pico, que parece una daga entera).
# Espada: hoja a lo largo de +Z (de 0,09 a 0,88 m), plana en el plano XZ.
CORTES = {
    "espada_empunadura": [((0.0, 0.0, 0.34), (0.8, 0.0, 1.0))],
    "espada_trozo": [((0.0, 0.0, 0.40), (-0.8, 0.0, -1.0)),
                     ((0.0, 0.0, 0.56), (-0.7, 0.0, 1.0))],
    "espada_punta": [((0.0, 0.0, 0.64), (0.8, 0.0, -1.0))],
    # Escudo: plano en XZ del marco de la mano, centrado en x = 0,05.
    "escudo_mitad": [((0.10, 0.0, 0.06), (1.0, 0.0, 0.5)), ((0.08, 0.0, -0.06), (1.0, 0.0, -0.6))],
    "escudo_trozo": [((0.13, 0.0, 0.0), (-1.0, 0.0, -0.3)), ((0.12, 0.0, -0.05), (-1.0, 0.0, 0.5)),
                     ((0.0, 0.0, -0.02), (0.0, 0.0, 1.0))],
}
PIEZAS = {"espada": "mano_R", "escudo": "mano_L"}


def fundir(mano):
    """Copia fundida de todas las mallas que cuelgan de la mano, en el marco de la mano."""
    inv = mano.matrix_world.inverted()
    bm = bmesh.new()
    mats = []
    for o in mano.children_recursive:
        if o.type != "MESH":
            continue
        me = o.data.copy()
        me.transform(inv @ o.matrix_world)
        base = len(mats)
        for m in me.materials:
            mats.append(m)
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
    return bm, mats


def partir(bm, cortes):
    """Lo que queda de bm tras los cortes, con los huecos tapados."""
    bm = bm.copy()
    for punto, normal in cortes:
        geo = bm.verts[:] + bm.edges[:] + bm.faces[:]
        r = bmesh.ops.bisect_plane(bm, geom=geo, plane_co=Vector(punto), plane_no=Vector(normal).normalized(),
                                   clear_outer=True)
        bordes = [e for e in r["geom_cut"] if isinstance(e, bmesh.types.BMEdge)]
        if bordes:
            bmesh.ops.holes_fill(bm, edges=bordes, sides=0)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    return bm


def objeto(nombre, bm, mats):
    me = bpy.data.meshes.new(nombre)
    bm.to_mesh(me)
    bm.free()
    for m in mats:
        me.materials.append(m)
    o = bpy.data.objects.new(nombre, me)
    bpy.context.scene.collection.objects.link(o)
    # tumbado: la cara plana (normal Y en el marco de la mano) hacia arriba
    me.transform(Matrix.Rotation(math.radians(-90), 4, "X"))
    vs = [v.co for v in me.vertices]
    cx = (min(v.x for v in vs) + max(v.x for v in vs)) / 2
    cy = (min(v.y for v in vs) + max(v.y for v in vs)) / 2
    me.transform(Matrix.Translation((-cx, -cy, -min(v.z for v in vs))))
    for p in me.polygons:
        p.use_smooth = False
    return o


def construir():
    pivotes = caballero_v3.construir()
    fragmentos = []
    for arma, mano in PIEZAS.items():
        bm, mats = fundir(pivotes[mano])
        for nombre, cortes in CORTES.items():
            if nombre.startswith(arma):
                fragmentos.append(objeto(nombre, partir(bm, cortes), mats))
        bm.free()
    # fuera el caballero: solo quedan los fragmentos
    for o in list(bpy.data.objects):
        if o not in fragmentos:
            bpy.data.objects.remove(o, do_unlink=True)
    return fragmentos


def exportar(fragmentos):
    EXPORTADOS.mkdir(parents=True, exist_ok=True)
    for o in bpy.context.scene.objects:
        o.select_set(False)
    for o in fragmentos:
        o.select_set(True)
    ruta = EXPORTADOS / "armas_rotas_v1.glb"
    bpy.ops.export_scene.gltf(filepath=str(ruta), export_format="GLB", use_selection=True, export_animations=False)
    print("EXPORT OK", ruta.name)


if __name__ == "__main__":
    PREVIEWS.mkdir(parents=True, exist_ok=True)
    fragmentos = construir()
    tris = 0
    for o in fragmentos:
        o.data.calc_loop_triangles()
        tris += len(o.data.loop_triangles)
    print("TRIANGULOS", tris)
    exportar(fragmentos)
    # hoja de vistas: en fila, separados
    for i, o in enumerate(fragmentos):
        o.location = (-0.9 + i * 0.42, 0, 0)
    SUELO = kit.material("suelo", "#5A554C", rough=0.95)
    kit.box("suelo", (2.6, 1.4, 0.02), SUELO, loc=(0, 0, -0.01))
    kit.setup_preview(res=900, samples=24, sun=3.6, ambient=1.0)
    for sufijo, az, el, ortho in [("arriba", 270, 89, 2.4), ("juego", 225, 40, 2.4)]:
        cam = kit.camera(f"cam_{sufijo}", az, el, target=(0, 0, 0.0), ortho=ortho)
        kit.render(cam, str(PREVIEWS / f"armas_rotas_{sufijo}.png"))
    print("RENDER OK")
