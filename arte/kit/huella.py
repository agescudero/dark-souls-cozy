"""Huella de un modelo: hash de todos sus vértices (en el mundo), pesos de piel y huesos.

Sirve para comprobar que una refactorización no cambia un modelo (p. ej., al pasar piezas al kit). Construye cada
variante con el `construir()` de su script y saca una línea por variante:  HUELLA <variante> <objetos> <hash>.

Uso:  blender --background --python arte/kit/huella.py -- <carpeta>/<modulo> <variante> [<variante>...]
      blender --background --python arte/kit/huella.py -- realeza/realeza_v1 rey rey_oscuro reina reina_oscura
"""
import hashlib
import importlib
import sys
from pathlib import Path

AQUI = Path(__file__).resolve().parent
PROYECTO = AQUI.parents[1]
sys.path.insert(0, str(AQUI))
import bpy  # noqa: E402


def huella():
    h = hashlib.sha256()
    obs = sorted(bpy.data.objects, key=lambda o: o.name)
    for o in obs:
        h.update(o.name.encode())
        h.update(str(o.parent.name if o.parent else "").encode())
        if o.type == "MESH":
            mw = o.matrix_world
            grupos = {g.index: g.name for g in o.vertex_groups}
            for v in o.data.vertices:
                p = mw @ v.co
                h.update(f"{p.x:.5f},{p.y:.5f},{p.z:.5f}".encode())
                for g in sorted(v.groups, key=lambda g: grupos[g.group]):
                    h.update(f"{grupos[g.group]}={g.weight:.5f}".encode())
            # Solo el número de caras: el orden de índices de las esferas de Blender cambia de una ejecución a otra
            # aunque los vértices salgan idénticos.
            h.update(f"caras={len(o.data.polygons)}".encode())
            h.update(",".join(f"{m.name}{tuple(round(c, 4) for c in m.diffuse_color)}"
                              for m in o.data.materials if m).encode())
        elif o.type == "ARMATURE":
            for b in o.data.bones:
                hl, tl = b.head_local, b.tail_local
                h.update(f"{b.name}:{hl.x:.5f},{hl.y:.5f},{hl.z:.5f}>{tl.x:.5f},{tl.y:.5f},{tl.z:.5f}".encode())
    return len(obs), h.hexdigest()[:16]


if __name__ == "__main__":
    args = sys.argv[sys.argv.index("--") + 1:]
    ruta, variantes = args[0], args[1:]
    carpeta, modulo = ruta.rsplit("/", 1)
    sys.path.insert(0, str(PROYECTO / "arte" / "personajes" / carpeta))
    mod = importlib.import_module(modulo)
    for v in variantes or [None]:
        mod.construir(v) if v else mod.construir()
        bpy.context.view_layer.update()
        n, hx = huella()
        print("HUELLA", v, n, hx)
