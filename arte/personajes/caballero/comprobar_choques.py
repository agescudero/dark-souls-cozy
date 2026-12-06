"""Comprueba, fotograma a fotograma, que el escudo y la espada no atraviesan la cabeza ni el cuerpo.

Uso: python comprobar_choques.py defender [otra_animacion ...]
     blender --background --python comprobar_choques.py -- defender
"""
import sys
from pathlib import Path

AQUI = Path(__file__).resolve().parent
PROYECTO = AQUI.parents[2]  # carpeta Gaming_Develop
sys.path[:0] = [str(AQUI), str(PROYECTO / "arte" / "kit")]
import bpy  # noqa: E402
from mathutils import Vector  # noqa: E402

import animaciones_v3 as A  # noqa: E402

E = 1.25
CONTORNO = [(x * E, z * E) for x, z in [(-0.18, 0.18), (0.18, 0.18), (0.18, 0.03), (0.15, -0.10),
                                        (0.085, -0.19), (0.0, -0.24), (-0.085, -0.19),
                                        (-0.15, -0.10), (-0.18, 0.03)]]
GROSOR = 0.034 / 2


def dentro(x, z, poly):
    c = False
    j = len(poly) - 1
    for i in range(len(poly)):
        xi, zi = poly[i]
        xj, zj = poly[j]
        if (zi > z) != (zj > z) and x < (xj - xi) * (z - zi) / (zj - zi + 1e-12) + xi:
            c = not c
        j = i
    return c


def vertices_mundo(objs):
    out = []
    for o in objs:
        mw = o.matrix_world
        out += [mw @ v.co for v in o.data.vertices]
    return out


cabeza_mallas = [o for o in A.P[A.C].children_recursive
                 if o.type == "MESH" and not o.name.startswith(("penacho", "mechon"))]
cuerpo_mallas = [o for o in A.P[A.T].children_recursive
                 if o.type == "MESH" and o not in A.P[A.MR].children_recursive
                 and o not in A.P[A.ML].children_recursive and o.name != "capa_tela"]
escudo = bpy.data.objects["escudo_borde"]
hoja = bpy.data.objects["hoja"]
torso_caja = bpy.data.objects["coraza"]

ARGS = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else sys.argv[1:]
for nombre in ARGS:
    n = A.grabar(nombre)
    peor_escudo, peor_hoja = (1e9, None), (1e9, None)
    for f in range(1, n + 1):
        A.sc.frame_set(f)
        bpy.context.view_layer.update()
        # Escudo frente a la cabeza: holgura entre la cara trasera del escudo y el yelmo
        inv = escudo.matrix_world.inverted()
        for p in vertices_mundo(cabeza_mallas):
            q = inv @ p
            if dentro(q.x, q.z, CONTORNO) and q.y > -0.10:
                h = q.y - GROSOR  # el cuerpo queda en +Y local; negativo = atraviesa
                if h < peor_escudo[0]:
                    peor_escudo = (h, f)
        # Hoja frente a la cabeza y la coraza
        centro = A.P[A.C].matrix_world @ Vector((0, 0.01, 0.22))
        inv_t = torso_caja.matrix_world.inverted()
        for p in vertices_mundo([hoja]):
            d = (p - centro).length - 0.26
            q = inv_t @ p
            caja = max(abs(q.x) - 0.15, abs(q.y) - 0.11, abs(q.z) - 0.11)
            h = min(d, caja)
            if h < peor_hoja[0]:
                peor_hoja = (h, f)
    print(f"{nombre}: holgura mínima escudo–yelmo = {peor_escudo[0] * 100:.1f} cm "
          f"(fotograma {peor_escudo[1]}); hoja–cuerpo = {peor_hoja[0] * 100:.1f} cm (fotograma {peor_hoja[1]})")
    A.archivar(nombre, False)
