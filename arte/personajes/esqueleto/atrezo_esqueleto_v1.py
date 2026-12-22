"""Atrezo del esqueleto (tarea clips-esqueleto-descenso): lo que deja en el suelo para tener las manos libres y el cuerno.

Nodos del .glb:
- «espada_clavada» y «escudo_apoyado»: colocados respecto al ORIGEN DEL ESQUELETO (se instancian con su misma
  transformación). Valen para «jugar_tabas*», «tocar_cuerno» y «empujar».
- «cuerno»: origen en el punto de agarre; en la mano va como hijo de «mano_R» con transformación identidad (así lo
  anima «tocar_cuerno»). La misma pieza sirve para colgarla del poste.

Las mallas de la espada y el escudo son las mismas del esqueleto (esqueleto_v1._espada / _escudo).

Uso:  blender --background --python arte/personajes/esqueleto/atrezo_esqueleto_v1.py     # exporta el .glb
"""
import math
import sys
from pathlib import Path

AQUI = Path(__file__).resolve().parent
PROYECTO = AQUI.parents[2]
sys.path[:0] = [str(AQUI), str(PROYECTO / "arte" / "kit")]
import bpy  # noqa: E402

import esqueleto_v1 as E  # noqa: E402
import kit  # noqa: E402

SITIO_ESPADA = (-0.50, 0.14)  # a su derecha y un poco atrás
SITIO_ESCUDO = (0.52, 0.14)  # a su izquierda


def montar():
    """Crea las tres piezas en la escena actual y devuelve {nombre: nodo raíz}."""
    anterior = kit.DETALLE
    kit.DETALLE = E.DETALLE
    try:
        return _montar()
    finally:
        kit.DETALLE = anterior


def _montar():
    mat = kit.material
    BRONCE = mat("bronce", "#7D6A3A", rough=0.6, metal=0.35)
    CUENCA = mat("cuenca", "#0E0F11", rough=1.0)
    AZUL = mat("azul_gastado", "#3A5068", rough=0.8)
    CUERO = mat("cuero_viejo", "#4E3420", rough=0.9)
    HOJA = mat("hoja_oxidada", "#8F8B82", rough=0.6, metal=0.4)
    HOJA_OSC = mat("acanaladura_oxidada", "#6E5A48", rough=0.8, metal=0.2)
    PIEDRA = mat("piedra_atrezo", "#6E6C66", rough=0.95)
    ASTA = mat("asta", "#8C7552", rough=0.7)

    # Espada: hoja hacia abajo, hundida 10 cm y algo vencida.
    espada = kit.empty("espada_clavada", loc=(*SITIO_ESPADA, 0))
    giro = kit.empty("espada_giro", loc=(0, 0, 0.74), rot=(180 + 7, -9, 0), parent=espada)
    E._espada(giro, CUERO, BRONCE, HOJA, HOJA_OSC, CUENCA)

    # Escudo: recostado en una piedra, con el canto de abajo en el suelo.
    escudo = kit.empty("escudo_apoyado", loc=(*SITIO_ESCUDO, 0), rot=(0, 0, 18))
    giro_e = kit.empty("escudo_giro", rot=(-32, 0, 0), parent=escudo)
    base = kit.empty("escudo_base", loc=(-0.05, 0.10, 0.222), parent=giro_e)
    E._escudo(base, BRONCE, AZUL, CUENCA, CUERO)
    kit.sphere("escudo_piedra", 0.1, PIEDRA, u=7, v=5, loc=(0.0, 0.2, 0.05), scale=(1.2, 0.9, 0.95), parent=escudo)

    # Cuerno: la boquilla en +Z, el pabellón hacia -Z curvándose hacia +Y.
    cuerno = kit.empty("cuerno")
    ruta = [(0, 0, 0.085), (0, 0, 0.04), (0, 0.004, -0.02), (0, 0.022, -0.078), (0, 0.058, -0.122),
            (0, 0.108, -0.146)]
    kit.tube("cuerno_asta", ruta, [0.012, 0.017, 0.027, 0.038, 0.050, 0.064], ASTA, sides=8, estable=True,
             parent=cuerno)
    kit.tube("cuerno_boquilla", [(0, 0, 0.118), (0, 0, 0.082)], [0.017, 0.013], BRONCE, sides=8, parent=cuerno)
    kit.tube("cuerno_boca", [(0, 0.098, -0.142), (0, 0.124, -0.153)], [0.064, 0.073], BRONCE, sides=8,
             parent=cuerno)
    kit.tube("cuerno_hueco", [(0, 0.12, -0.151), (0, 0.127, -0.1545)], [0.052, 0.052], CUENCA, sides=8,
             parent=cuerno)
    kit.tube("cuerno_aro", [(0, 0.001, -0.002), (0, 0.006, -0.028)], [0.029, 0.031], BRONCE, sides=8,
             parent=cuerno)
    bpy.context.view_layer.update()
    return {"espada_clavada": espada, "escudo_apoyado": escudo, "cuerno": cuerno}


def exportar():
    kit.reset()
    piezas = montar()
    for ob in bpy.context.scene.objects:
        ob.select_set(False)
    for raiz in piezas.values():
        for ob in [raiz, *raiz.children_recursive]:
            ob.select_set(True)
    print("TRIANGULOS", {n: kit.tri_count(r) for n, r in piezas.items()})
    E.OUT.mkdir(parents=True, exist_ok=True)
    bpy.ops.export_scene.gltf(filepath=str(E.OUT / "atrezo_esqueleto_v1.glb"), export_format="GLB",
                              use_selection=True, export_animations=False)


if __name__ == "__main__":
    exportar()
