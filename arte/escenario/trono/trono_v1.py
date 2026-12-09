"""Tronos v1 — el del rey y el de la reina, para el estrado de la sala del trono (tarea mejora-realeza).

Petición de Álvaro: «Los tronos son de ladrillo, deberían ser tronos de madera, propios de la realeza.» Elegido:
madera oscura tallada, filos y remates de oro, cojín y paño del respaldo de terciopelo del color de cada monarca
(rey azul real, reina cobalto). El del rey, algo más alto.

Piezas: patas con pie de bola dorado, asiento con filo de oro y cojín mullido, brazos con postes torneados y bola
dorada delante, respaldo alto (dos postes, travesaño, paño de terciopelo con marco dorado), dos pináculos con bola
dorada y un remate arriba: el rombo del emblema del rey o el perfil de corona gótica de la reina.

Convenciones: 1 unidad = 1 m; origen en el suelo, en el centro de la huella; frente = -Y (en Godot mira a +Z).
Huella 0,9 × 1,0 m (la de los bloques de piedra a los que sustituye).

Uso:  blender --background --python arte/escenario/trono/trono_v1.py            # vistas y .glb de los dos
      blender --background --python arte/escenario/trono/trono_v1.py -- reina   # solo uno
"""
import sys
from pathlib import Path

AQUI = Path(__file__).resolve().parent
PROYECTO = AQUI.parents[2]
sys.path[:0] = [str(PROYECTO / "arte" / "kit")]
import bpy  # noqa: E402

import kit  # noqa: E402

PREVIEWS = PROYECTO / "arte" / "previews" / "trono"
EXPORTADOS = PROYECTO / "arte" / "exportados" / "trono"
VARIANTES = ("rey", "reina")

ANCHO, FONDO = 0.9, 1.0


def medidas(variante):
    """Alturas sobre el suelo del estrado (m). Las usa también el guion de pruebas `trono` (asiento)."""
    rey = variante == "rey"
    return {"asiento": 0.36 if rey else 0.34,  # cara de arriba del asiento de madera (el cojín, encima)
            "respaldo": 1.6 if rey else 1.45,  # alto de los postes del respaldo (sin pináculos ni remate)
            "brazo": 0.6 if rey else 0.57}


def construir(variante="rey"):
    kit.reset()
    rey = variante == "rey"
    M = medidas(variante)
    MADERA = kit.material("madera_trono", "#2E1F17", rough=0.7)
    MADERA_OSC = kit.material("madera_trono_osc", "#3B2A1F", rough=0.65)
    ORO = kit.material("oro_trono", "#D2A23A", rough=0.3, metal=0.65)
    TERCIOPELO = kit.material("terciopelo", "#1F3F99" if rey else "#1F48C8", rough=0.95)

    raiz = kit.empty("Trono_rey" if rey else "Trono_reina")
    a, h_asiento, h_resp, h_brazo = ANCHO / 2, M["asiento"], M["respaldo"], M["brazo"]
    xp, yf, yb = a - 0.05, -FONDO / 2 + 0.06, FONDO / 2 - 0.08  # postes: x, frente, fondo

    # --- Patas con pie de bola dorado ------------------------------------------------------------------
    for s in (-1, 1):
        for y in (yf, yb):
            kit.box(f"pata_{s}_{y:+.1f}", (0.08, 0.08, h_asiento - 0.06), MADERA, bevel=0.01,
                    loc=(s * xp, y, 0.03 + (h_asiento - 0.06) / 2), parent=raiz)
            kit.sphere(f"pie_{s}_{y:+.1f}", 0.045, ORO, u=6, v=4, loc=(s * xp, y, 0.04), parent=raiz)

    # --- Asiento con filo de oro y cojín mullido -------------------------------------------------------
    kit.box("asiento", (ANCHO - 0.04, FONDO - 0.1, 0.08), MADERA_OSC, bevel=0.015,
            loc=(0, -0.02, h_asiento - 0.04), parent=raiz)
    kit.box("asiento_filo", (ANCHO - 0.02, 0.025, 0.03), ORO,
            loc=(0, -FONDO / 2 + 0.05, h_asiento - 0.05), parent=raiz)
    kit.box("cojin", (ANCHO - 0.24, FONDO - 0.34, 0.07), TERCIOPELO, bevel=0.03,
            loc=(0, -0.06, h_asiento + 0.03), parent=raiz)

    # --- Brazos: poste torneado delante, barra hasta el respaldo y bola dorada ------------------------
    for s in (-1, 1):
        x = s * xp
        kit.cylinder(f"brazo_poste_{s}", 0.03, 0.03, h_brazo - h_asiento, MADERA, segments=6,
                     loc=(x, yf, h_asiento + (h_brazo - h_asiento) / 2), parent=raiz)
        for k, z in enumerate((h_asiento + 0.06, h_asiento + 0.15)):  # anillos del torneado
            kit.cylinder(f"brazo_anillo_{s}_{k}", 0.04, 0.04, 0.025, MADERA_OSC, segments=6, loc=(x, yf, z),
                         parent=raiz)
        kit.box(f"brazo_{s}", (0.09, yb - yf + 0.08, 0.05), MADERA, bevel=0.015,
                loc=(x, (yf + yb) / 2, h_brazo + 0.02), parent=raiz)
        kit.box(f"brazo_filo_{s}", (0.095, yb - yf + 0.02, 0.012), ORO,
                loc=(x, (yf + yb) / 2, h_brazo + 0.05), parent=raiz)
        kit.sphere(f"brazo_bola_{s}", 0.04, ORO, u=6, v=4, loc=(x, yf - 0.02, h_brazo + 0.065), parent=raiz)

    # --- Respaldo: dos postes, travesaño, paño de terciopelo con marco de oro, pináculos y remate ---------
    for s in (-1, 1):
        kit.box(f"respaldo_poste_{s}", (0.09, 0.09, h_resp - h_asiento), MADERA, bevel=0.012,
                loc=(s * xp, yb, h_asiento + (h_resp - h_asiento) / 2), parent=raiz)
        # pináculo: pirámide de madera y bola de oro
        kit.cylinder(f"pinaculo_{s}", 0.06, 0.0, 0.14, MADERA_OSC, segments=4, face_front=False,
                     loc=(s * xp, yb, h_resp + 0.07), parent=raiz)
        kit.sphere(f"pinaculo_bola_{s}", 0.035, ORO, u=6, v=4, loc=(s * xp, yb, h_resp + 0.16), parent=raiz)
    alto_pano = h_resp - h_asiento - 0.28
    z_pano = h_asiento + 0.1 + alto_pano / 2
    kit.box("respaldo_tabla", (ANCHO - 0.16, 0.05, h_resp - h_asiento - 0.06), MADERA_OSC, bevel=0.01,
            loc=(0, yb + 0.01, h_asiento + (h_resp - h_asiento) / 2), parent=raiz)
    kit.box("respaldo_marco", (ANCHO - 0.3, 0.02, alto_pano + 0.05), ORO, bevel=0.005,
            loc=(0, yb - 0.022, z_pano), parent=raiz)
    kit.box("respaldo_pano", (ANCHO - 0.36, 0.02, alto_pano), TERCIOPELO, bevel=0.006,
            loc=(0, yb - 0.03, z_pano), parent=raiz)
    kit.box("travesano", (ANCHO + 0.02, 0.11, 0.07), MADERA, bevel=0.015, loc=(0, yb, h_resp - 0.035),
            parent=raiz)
    kit.box("travesano_filo", (ANCHO + 0.03, 0.115, 0.014), ORO, loc=(0, yb, h_resp - 0.075),
            parent=raiz)
    if rey:  # remate: arco apuntado de madera con el rombo del emblema
        kit.prism("remate", [(-0.22, 0.0), (0.22, 0.0), (0.12, 0.12), (0.0, 0.2), (-0.12, 0.12)], 0.05, MADERA,
                  loc=(0, yb, h_resp), parent=raiz)
        kit.prism("remate_rombo", [(0.0, 0.03), (0.055, 0.1), (0.0, 0.17), (-0.055, 0.1)], 0.02, ORO,
                  loc=(0, yb - 0.03, h_resp), parent=raiz)
    else:  # remate: corona gótica, la punta del centro la más alta
        kit.box("remate_aro", (0.4, 0.05, 0.05), MADERA, bevel=0.01, loc=(0, yb, h_resp + 0.025), parent=raiz)
        for k, (x, alto) in enumerate(((-0.16, 0.08), (-0.08, 0.12), (0.0, 0.17), (0.08, 0.12), (0.16, 0.08))):
            kit.prism(f"remate_punta_{k}", [(-0.03, 0.0), (0.03, 0.0), (0.0, alto)], 0.03, ORO,
                      loc=(x, yb, h_resp + 0.05), parent=raiz)
    bpy.context.view_layer.update()
    return raiz


def exportar(raiz, variante):
    EXPORTADOS.mkdir(parents=True, exist_ok=True)
    for o in bpy.context.view_layer.objects:
        o.select_set(o == raiz or o in raiz.children_recursive)
    ruta = EXPORTADOS / f"trono_{variante}_v1.glb"
    bpy.ops.export_scene.gltf(filepath=str(ruta), export_format="GLB", use_selection=True, export_animations=False)
    print("EXPORT OK", ruta.name)


if __name__ == "__main__":
    pedidas = [v for v in VARIANTES if v in sys.argv] or list(VARIANTES)
    PREVIEWS.mkdir(parents=True, exist_ok=True)
    for variante in pedidas:
        raiz = construir(variante)
        print("TRIANGULOS", variante, kit.tri_count(raiz))
        exportar(raiz, variante)
        SUELO = kit.material("suelo", "#6E6A62", rough=0.95)
        kit.cylinder("suelo", 1.2, 1.2, 0.04, SUELO, segments=16, face_front=False, loc=(0, 0, -0.02))
        kit.setup_preview(res=640, samples=24, sun=3.8, ambient=1.0)
        for sufijo, az, el, ortho in [("frente", 270, 10, 2.0), ("juego", 225, 35, 2.1), ("espalda", 60, 20, 2.0)]:
            cam = kit.camera(f"cam_{sufijo}", az, el, target=(0, 0, 0.85), ortho=ortho)
            kit.render(cam, str(PREVIEWS / f"trono_{variante}_{sufijo}.png"))
    print("RENDER OK")
