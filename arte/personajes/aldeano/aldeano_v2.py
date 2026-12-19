"""Aldeano v2 — los vecinos del poblado (tarea mejorar-aldeanos). Sustituyó al antiguo aldeano_v1 (retirado).

Petición de Álvaro: diseños a la altura de la realeza, el curandero, el sacerdote y los Rumes; distinguibles unos de
otros; MISMA ESPECIE que la realeza (cabeza ≈ 50 % de la altura, extremidades cortas, rostro humano estándar con
pinceladas, pelo en tiras); estética de juguete de madera con piel de madera, ropas de tela, cordeles y remiendos.
Segunda versión tras su revisión: «acabados muy pobres y muy poligonales». Ahora el cuerpo se construye como el de los
Rumes: torso redondeado, falda con pliegues y muelles (kit.faldon), mangas con pliegues y muelles (kit.manga), manos
con dedos, botas redondeadas y pelo en tiras.

Mismo muñeco articulado que el caballero (pivotes con los mismos nombres salvo la raíz, «Aldeano»). Un tipo nuevo es una
entrada en VARIANTES y, si hace falta, una función de tocado (TOCADOS) o de utensilio (UTENSILIOS).
Muelles (horneados por animaciones_v3.py): rig_faldon, rig_manga_R/L, rig_pelo (los que llevan tiras), rig_barba.

Uso:  blender --background --python arte/personajes/aldeano/aldeano_v2.py -- granjero    (o cualquier tipo)
      blender --background --python arte/personajes/caballero/animaciones_v3.py -- personaje aldeano_granjero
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
CARA_S = (0.86, 0.92, 1.07)  # el elipsoide del rostro estándar (como la realeza)
BASE = ["Aldeano", "torso", "cabeza", "pierna_R", "pierna_L", "hombro_R", "hombro_L", "mano_R", "mano_L"]
BLANCO = "#E9E6DF"
FALDON_CADENAS = 16

# Cada tipo: talla (ancho del torso, largo y vuelo de la falda, escala general), colores de ropa y rasgos. Los colores
# son los de Blender; en el juego, «ropa» se tiñe por vecino (color_ropa) y la piel pasa a ser madera (Maderas).
# «tiras»: pelo en tiras (n, grados desde el frente donde empieza, altura donde acaba a un lado y detrás).
# «cejas»: grosor de las cejas (0 = sin cejas: las pinceladas del rostro ya las insinúan).
VARIANTES = {
    "granjero": {"ancho": 1.0, "falda": 1.0, "ropa": "#8A6A44", "ropa2": "#5C4630", "parche": "#5E7A5A", "parche2": "#9C5A3A",
                 "pelo": "#4A3626", "tocado": "sombrero_paja", "utensilio": "azada", "espalda": "zurron", "cejas": 1.0,
                 "tiras": (12, 88, 0.15, 0.12)},
    "herrero": {"ancho": 1.22, "aros": 9, "falda": 0.85, "ropa": "#6E7480", "ropa2": "#3E4048", "parche": "#8A6A44", "parche2": "#5A3A2A",
                "pelo": "#2E2622", "tocado": "calvo", "utensilio": "mazo", "cejas": 1.4, "barba": "cuadrada", "delantal": "cuero"},
    "lenador": {"ancho": 1.12, "falda": 0.9, "ropa": "#7A4A3A", "ropa2": "#3A2E28", "parche": "#6E7480", "parche2": "#B59A6A",
                "pelo": "#5A3A24", "tocado": "gorro_lana", "utensilio": "hacha", "cejas": 1.3, "barba": "larga",
                "tiras": (10, 88, 0.15, 0.13)},
    "panadera": {"ancho": 1.12, "falda": 1.35, "vuelo": 1.2, "ropa": "#B8806A", "ropa2": "#6A4A3A", "parche": "#6E8A6A",
                 "parche2": "#C9B27A", "pelo": "#6A4A30", "tocado": "cofia", "utensilio": "pala", "cejas": 0.5, "delantal": "lino"},
    "pescador": {"ancho": 0.9, "falda": 1.0, "ropa": "#4E6A78", "ropa2": "#2E3E48", "parche": "#9C7A4A", "parche2": "#B59A6A",
                 "pelo": "#6A6A64", "tocado": "sombrero_flexible", "utensilio": "cana", "cejas": 1.0, "botas_altas": True,
                 "chaleco": True, "tiras": (10, 88, 0.16, 0.12)},
    "pastora": {"ancho": 0.9, "aros": 11, "falda": 1.3, "vuelo": 1.05, "ropa": "#7A8A5E", "ropa2": "#4A5238", "parche": "#9C5A3A",
                "parche2": "#C9B27A", "pelo": "#5A3A24", "tocado": "panuelo", "utensilio": "cayado", "cejas": 0.45,
                "panuelo": "#A8503C", "bufanda": True},
    "anciana": {"ancho": 0.98, "falda": 1.45, "vuelo": 1.1, "ropa": "#6A5A7A", "ropa2": "#3E3448", "parche": "#9C8A6A",
                "parche2": "#7A5A4A", "pelo": BLANCO, "tocado": "mono", "utensilio": "baston", "cejas": 0.6, "chal": "#8A7A6A",
                "escala": 0.95},
    "nino": {"ancho": 0.95, "aros": 9, "falda": 0.55, "ropa": "#6A8AA8", "ropa2": "#4A3A2A", "parche": "#B8806A", "parche2": "#7A9A5A",
             "pelo": "#8A5A30", "tocado": "revuelto", "utensilio": "", "cejas": 0.0, "escala": 0.74, "tirantes": True,
             "tiras": (16, 88, 0.2, 0.17)},
    "nina": {"ancho": 0.92, "falda": 1.1, "vuelo": 1.25, "ropa": "#C9806A", "ropa2": "#6A3A3A", "parche": "#E9D9A0",
             "parche2": "#6A8AA8", "pelo": "#2E2622", "tocado": "coletas", "utensilio": "flor", "cejas": 0.0, "escala": 0.74,
             "delantal": "lino_corto", "tiras": (14, 88, 0.13, 0.1)},
    "mercader": {"ancho": 1.3, "aros": 5, "falda": 1.1, "ropa": "#8A3E50", "ropa2": "#4A2A38", "parche": "#C9B27A", "parche2": "#6E8A6A",
                 "pelo": "#2E2622", "tocado": "sombrero_pluma", "utensilio": "bolsa", "espalda": "fardo", "cejas": 1.0,
                 "bigote": True, "chaleco": True, "tiras": (12, 88, 0.13, 0.1)},
    "tabernera": {"ancho": 1.15, "falda": 1.3, "vuelo": 1.15, "ropa": "#6A8A6E", "ropa2": "#3E5A44", "parche": "#C9B27A",
                  "parche2": "#9C5A3A", "pelo": "#8A4A2A", "tocado": "recogido", "utensilio": "jarra", "cejas": 0.5,
                  "delantal": "lino"},
    "guardia": {"ancho": 1.1, "falda": 0.8, "ropa": "#5A6E8A", "ropa2": "#2E3A4E", "parche": "#9C5A3A", "parche2": "#B59A6A",
                "pelo": "#3E3028", "tocado": "casco", "utensilio": "lanza", "cejas": 1.0, "tabardo": True, "bigote": True,
                "tiras": (10, 88, 0.15, 0.12)},
}


CLIPS = ("reposo", "caminar", "correr")  # los que exporta animaciones_v3.py (de momento; los propios, en clips_aldeano.py)


def _clave(variante):
    variante = (variante or "").removeprefix("aldeano_")
    return variante if variante in VARIANTES else "granjero"


# Utensilios largos: su pivote se llama «baston» y animaciones_v3 lo orienta con la clave BAST (no sigue al brazo). Inclinación
# de reposo en grados (+ = la punta de arriba hacia delante).
LARGOS = {"azada": 12, "hacha": 12, "mazo": 10, "pala": 18, "cana": 40, "cayado": 4, "baston": 4, "lanza": 2}


def pivotes(variante=None):
    return list(BASE) + (["baston"] if VARIANTES[_clave(variante)].get("utensilio") in LARGOS else [])


def rigs(variante=None):
    v = VARIANTES[_clave(variante)]
    return (["rig_faldon", "rig_manga_R", "rig_manga_L"] + (["rig_pelo"] if v.get("tiras") else [])
            + (["rig_barba"] if v.get("barba") else []))


# Cadenas propias que simula animaciones_v3.cadenas(): la barba, como en el curandero.
MUELLES = {"rig_barba": {"pref": "barba", "rigidez": [0, 0.45, 0.12, 0.08], "amort": 0.1, "grav": 0.5,
                         "colision": "pelo", "arrastre": 0.4}}


def _zb(v):
    return max(-0.165, -0.065 - 0.075 * v["falda"])  # el bajo de la falda


def medidas(variante=None):
    """Medidas (marco de cada pivote) que leen las colisiones de los muelles en animaciones_v3."""
    v = VARIANTES[_clave(variante)]
    a, vu = v["ancho"], v.get("vuelo", 1.0)
    return {
        "cara_c": (0.0, -0.005, 0.21), "cara_r": 0.185, "cara_s": CARA_S, "pelo_r": 0.192,
        "bast_reposo": (0.0, -math.sin(math.radians(LARGOS.get(v.get("utensilio"), 0))), math.cos(math.radians(LARGOS.get(v.get("utensilio"), 0)))),
        "bast_plano": (0, 1, 0),
        "faldon_z": (0.02, _zb(v)), "faldon_r": (0.17 * a, 0.215 * a * vu),
        "tronco_r": (0.17 * a, 0.2 * a),
        "tronco_perfil": ((0.34, 0.14 * a), (0.27, 0.17 * a), (0.2, 0.18 * a), (0.1, 0.19 * a), (0.0, 0.2 * a),
                          (_zb(v), 0.215 * a * vu)),
        "pie": ((0, 0.03, -0.17), (0, -0.095, -0.17), 0.058),
    }


def _mats(v):
    M = {}
    M["ropa"] = kit.material("ropa", v["ropa"], rough=0.95)  # el juego la tiñe
    M["ropa2"] = kit.material("aldea_ropa_oscura", v["ropa2"], rough=0.95)
    M["lino"] = kit.material("aldea_lino", "#CDBF9C", rough=0.95)
    M["blanco"] = kit.material("aldea_lino_blanco", "#E6E0D0", rough=0.95)
    M["parche"] = kit.material("aldea_parche", v["parche"], rough=0.95)
    M["parche2"] = kit.material("aldea_parche2", v["parche2"], rough=0.95)
    M["cuero"] = kit.material("cuero", "#6A4A2E", rough=0.8)
    M["cuero_osc"] = kit.material("cuero_oscuro", "#3F2B1C", rough=0.85)
    M["cordel"] = kit.material("cordel", "#B59A6A", rough=0.9)
    M["piel"] = kit.material("piel", "#C08F6C", rough=0.85)
    M["sombra"] = kit.material("rostro_sombra", "#8C6548", rough=1.0)  # la piel ×0,7
    M["pelo"] = kit.material("pelo", v["pelo"], rough=0.9)
    M["paja"] = kit.material("paja", "#D2B26A", rough=0.95)
    M["paja2"] = kit.material("paja_oscura", "#A88A48", rough=0.95)
    M["madera"] = kit.material("madera_util", "#7A5A3A", rough=0.8)
    M["hierro"] = kit.material("hierro", "#5B5E63", rough=0.5, metal=0.5)
    M["tabardo"] = kit.material("aldea_tabardo", "#8A3A3A", rough=0.95)
    M["panuelo"] = kit.material("aldea_panuelo", v.get("panuelo", "#7A3A30"), rough=0.95)
    M["chal"] = kit.material("aldea_chal", v.get("chal", "#8A7A6A"), rough=0.95)
    M["pluma"] = kit.material("pluma", "#B8453A", rough=0.9)
    M["flor"] = kit.material("flor", "#E0B84A", rough=0.9)
    M["hoja"] = kit.material("hoja", "#6E8A4A", rough=0.9)
    return M


def _cordel(nombre, padre, z, rx, ry, mat, vueltas=24, nudo=True):
    """Cordel alrededor del torso (elipse), con nudo y dos cabos colgando por delante."""
    aro = [(rx * math.sin(2 * math.pi * k / vueltas), -ry * math.cos(2 * math.pi * k / vueltas), z) for k in range(vueltas + 1)]
    kit.tube(nombre, aro, [0.011] * len(aro), mat, sides=5, parent=padre)
    if nudo:
        kit.sphere(f"{nombre}_nudo", 0.018, mat, u=7, v=5, loc=(0.025, -ry - 0.004, z), parent=padre)
        for s in (1, -1):
            kit.tube(f"{nombre}_cabo_{s}", [(0.025 + 0.012 * s, -ry - 0.006, z), (0.025 + 0.02 * s, -ry - 0.012, z - 0.04),
                                            (0.025 + 0.028 * s, -ry - 0.01, z - 0.085)],
                     [0.007, 0.006, 0.004], mat, sides=4, parent=padre)


def _parche(nombre, padre, mat, borde, centro, tam, rot=(0, 0, 0)):
    """Remiendo de tela cosido: un trozo con el borde biselado y puntadas de cordel en el contorno."""
    kit.box(nombre, (tam[0], 0.012, tam[1]), mat, bevel=0.004, loc=centro, rot=rot, parent=padre)
    for k in range(5):
        dx = (-0.5 + (k + 0.5) / 5) * tam[0]
        for sg in (-1, 1):
            kit.box(f"{nombre}_p{k}_{sg}", (0.009, 0.016, 0.004), borde, loc=(centro[0] + dx, centro[1] - 0.002, centro[2] + sg * (tam[1] / 2 - 0.004)),
                    rot=rot, parent=padre)
    for k in range(3):
        dz = (-0.5 + (k + 0.5) / 3) * tam[1]
        for sg in (-1, 1):
            kit.box(f"{nombre}_r{k}_{sg}", (0.004, 0.016, 0.009), borde, loc=(centro[0] + sg * (tam[0] / 2 - 0.004), centro[1] - 0.002, centro[2] + dz),
                    rot=rot, parent=padre)


DETALLE = 3.0  # kit.DETALLE mientras se construye un aldeano (presupuesto común: 12.000 triángulos)


def construir(variante=None):
    anterior = kit.DETALLE
    kit.DETALLE = DETALLE
    try:
        return _construir(variante)
    finally:
        kit.DETALLE = anterior


def _construir(variante=None):
    key = _clave(variante)
    v = VARIANTES[key]
    kit.reset()
    M = _mats(v)
    med = medidas(key)
    a = v["ancho"]
    vuelo = v.get("vuelo", 1.0)
    niño = v.get("escala", 1.0) < 0.8

    root = kit.empty("Aldeano")
    _piernas(root, M, v, a)

    # --- Torso: pecho redondeado y falda con pliegues y muelles ---------------------------------------------
    t = kit.empty("torso", loc=(0, 0, 0.20), parent=root)
    kit.sphere("pecho", 1.0, M["ropa"], u=8, v=6, loc=(0, 0, 0.115), scale=(0.168 * a, 0.152 * a, 0.14), parent=t)
    kit.cylinder("cuello", 0.075, 0.085, 0.07, M["piel"], segments=10, loc=(0, 0, 0.27), parent=t)
    kit.faldon(t, med, M["ropa"], ribete=M["ropa2"], nombre="falda", pliegues=16, amplitud=0.006, cadenas=FALDON_CADENAS,
               aros=v.get("aros", 7))
    _delantal_y_parche(t, v, M, med, a)
    _cordel("cinturon", t, 0.0, 0.172 * a, 0.168 * a, M["cordel"])
    kit.prism("escote", [(-0.055, 0.2), (0.055, 0.2), (0.0, 0.13)], 0.012, M["lino"], loc=(0, -0.15 * a, 0.03), parent=t)
    for k in range(3):  # botones de madera
        kit.cylinder(f"boton_{k}", 0.011, 0.011, 0.01, M["madera"], segments=8, loc=(0, -0.152 * a, 0.18 - 0.045 * k), rot=(90, 0, 0), parent=t)
    _parche("parche_pecho", t, M["parche"], M["cordel"], (0.075 * a, -0.15 * a, 0.12), (0.07, 0.065), rot=(0, 0, -6))
    _prendas(t, v, M, a, vuelo, niño)

    # --- Brazos: hombro redondo, manga con pliegues y muelles, puño y mano con dedos ------------------------
    for lado, s, rr in (("R", -1, (-10, 8, 0)), ("L", 1, (-10, -8, 0))):
        h = kit.empty(f"hombro_{lado}", loc=(0.185 * a * s, 0, 0.20), rot=rr, parent=t)
        kit.sphere(f"hombro_tela_{lado}", 0.068, M["ropa"], u=8, v=6, loc=(0.012 * s, 0, 0), scale=(1.1, 1, 0.9), parent=h)
        kit.manga(h, lado, M["ropa"], 0.057, 0.068, 0.12, -0.02, radio_min=0.05, pliegues=6, amplitud=0.006, puntos=14)
        kit.cylinder(f"puno_{lado}", 0.06, 0.06, 0.024, M["lino"], segments=12, loc=(0.02 * s, 0, -0.139), parent=h)
        m = kit.empty(f"mano_{lado}", loc=(0.02 * s, 0, -0.165), parent=h)
        agarra = (lado == "R" and v.get("utensilio") not in ("", "bolsa", None)) or (lado == "L" and v.get("utensilio") == "bolsa")
        _mano(m, lado, s, M["piel"], agarra)
        if lado == "L":
            _parche("parche_manga", h, M["parche2"], M["cordel"], (0.085, -0.002, -0.075), (0.05, 0.055), rot=(0, -90, 0))

    # --- Cabeza: rostro humano estándar, cejas, pelo, tocado ------------------------------------------------
    c = kit.empty("cabeza", loc=(0, 0, 0.22), parent=t)
    C, R = med["cara_c"], med["cara_r"]
    kit.rostro(c, C, R, CARA_S, M["piel"], M["sombra"])
    if v["cejas"] > 0:
        for s in (-1, 1):
            ruta = [kit.en_cabeza(C, R, CARA_S, s * ang, C[2] + z, sobre=0.012 + e)
                    for ang, z, e in ((12, 0.045, 0.0), (26, 0.05, 0.006), (40, 0.042, 0.01), (50, 0.025, 0.008))]
            ruta = [(x + C[0], y + C[1], z) for x, y, z in ruta]
            g = 0.010 * v["cejas"]
            kit.tube(f"ceja_{s}", ruta, [g * 0.6, g * 1.3, g * 1.2, g * 0.5], M["pelo"], sides=8, squash=(1.0, 0.7), parent=c)
    if v.get("tiras"):
        n, ph0, b0, b1 = v["tiras"]
        kit.tiras_pelo(c, med, M["pelo"], n, ph0, lambda d, b0=b0, b1=b1: b1 + (b0 - b1) * (1 - d), abre=0.025, nombre="pelo",
                       arco=(78, 88, 98, 108), grosor=0.012)
    if v.get("barba"):
        largo = 0.05 if v["barba"] == "cuadrada" else 0.12
        kit.tiras_pelo(c, med, M["pelo"], 14, 78, lambda d, lg=largo: -0.02 - lg * 0.3 + lg * d ** 1.5, abre=0.05, nombre="barba",
                       arco=(110, 118, 126, 134), frente=True, rig="rig_barba", pref="barba", grosor=0.014)
    if v.get("barba") or v.get("bigote"):
        for s in (-1, 1):
            ruta = [kit.en_cabeza(C, R, CARA_S, s * ang, C[2] + z, sobre=0.01 + e)
                    for ang, z, e in ((3, -0.045, 0.004), (14, -0.058, 0.012), (24, -0.08, 0.02), (28, -0.1, 0.024))]
            ruta = [(x + C[0], y + C[1], z) for x, y, z in ruta]
            kit.tube(f"bigote_{s}", ruta, [0.012, 0.018, 0.015, 0.006], M["pelo"], sides=8, squash=(1.0, 0.75), parent=c)
    TOCADOS[v["tocado"]](c, M, med)

    OFICIOS[key](t, M, med, a)
    # --- Utensilio y cosas en la espalda --------------------------------------------------------------------
    if v.get("utensilio"):
        lado = "mano_L" if v["utensilio"] == "bolsa" else "mano_R"
        UTENSILIOS[v["utensilio"]](bpy.data.objects[lado], M)
    if v.get("espalda") == "zurron":
        kit.box("zurron", (0.11, 0.055, 0.09), M["cuero"], bevel=0.012, loc=(-0.05, 0.178 * a, 0.0), rot=(0, 0, 8), parent=t)
        kit.box("zurron_solapa", (0.115, 0.058, 0.035), M["cuero_osc"], bevel=0.008, loc=(-0.05, 0.178 * a, 0.04), rot=(0, 0, 8), parent=t)
    elif v.get("espalda") == "fardo":
        kit.sphere("fardo", 0.11, M["lino"], u=8, v=5, loc=(0, 0.2 * a, 0.1), scale=(1.1, 0.8, 1.0), parent=t)
        kit.tube("fardo_cuerda", [(-0.1, 0.19 * a, 0.2), (0, 0.3 * a, 0.12), (0.1, 0.19 * a, 0.0)], [0.01] * 3, M["cordel"], sides=5, parent=t)
        kit.box("fardo_manta", (0.16, 0.05, 0.05), M["parche"], bevel=0.01, loc=(0, 0.24 * a, 0.22), parent=t)
    if v.get("escala"):
        root.scale = (v["escala"],) * 3
    bpy.context.view_layer.update()
    return {n: bpy.data.objects[n] for n in pivotes(key) + rigs(key)}


def _piernas(root, M, v, a):
    alta = v.get("botas_altas")
    for lado, s in (("R", -1), ("L", 1)):
        p = kit.empty(f"pierna_{lado}", loc=(0.075 * a * s, 0, 0.20), parent=root)
        kit.cylinder(f"calza_{lado}", 0.054, 0.05, 0.11, M["ropa2"], segments=10, loc=(0, 0, -0.06), parent=p)
        kit.cylinder(f"bota_cana_{lado}", 0.062 if alta else 0.058, 0.066 if alta else 0.062, 0.1 if alta else 0.07, M["cuero"], segments=10,
                     loc=(0, 0, -0.115 if alta else -0.13), parent=p)
        kit.cylinder(f"bota_vuelta_{lado}", 0.07, 0.07, 0.014, M["cuero_osc"], segments=10, loc=(0, 0, -0.07 if alta else -0.095), parent=p)
        kit.cylinder(f"bota_ata_{lado}", 0.066, 0.066, 0.012, M["cordel"], segments=10, loc=(0, 0, -0.1 if alta else -0.115), parent=p)
        kit.sphere(f"bota_{lado}", 0.075, M["cuero"], u=7, v=5, loc=(0, -0.04, -0.14), scale=(0.9, 1.5, 0.62), parent=p)
        for vv in p.children[-1].data.vertices:  # suela plana
            vv.co.z = max(vv.co.z, -0.058)
        kit.box(f"suela_{lado}", (0.098, 0.16, 0.012), M["cuero_osc"], bevel=0.004, loc=(0, -0.045, -0.195), parent=p)


def _mano(p, lado, s, mat, cierra):
    """Mano «muñón» de madera tallada (la directriz de presupuesto solo da dedos a los Rumes): muñeca, palma achaflanada
    y un mitón de una pieza; el pulgar, un tocón. «cierra»: el mitón es un puño que rodea un mango que va por delante
    de la palma (y = -0,065)."""
    kit.cylinder(f"muneca_{lado}", 0.032, 0.036, 0.06, mat, segments=8, loc=(0, 0, 0.045), parent=p)
    kit.box(f"palma_{lado}", (0.092, 0.05, 0.08), mat, bevel=0.02, loc=(0, 0, -0.008), parent=p)
    if cierra:
        kit.box(f"puno_cerrado_{lado}", (0.072, 0.066, 0.058), mat, bevel=0.022, loc=(0, -0.058, -0.03), parent=p)
        kit.box(f"pulgar_{lado}", (0.034, 0.05, 0.032), mat, bevel=0.012, loc=(0.04, -0.082, 0.024), parent=p)
    else:
        kit.box(f"miton_{lado}", (0.084, 0.044, 0.072), mat, bevel=0.022, loc=(0, -0.004, -0.076), parent=p)
        kit.box(f"pulgar_{lado}", (0.034, 0.036, 0.05), mat, bevel=0.012, loc=(-0.058 * s, -0.012, -0.03), rot=(0, 0, 18 * s),
                parent=p)


def _delantal_y_parche(t, v, M, med, a):
    """Delantal y remiendo de la falda: piezas rígidas pegadas por delante, con la inclinación de la falda (los franjas de
    kit.faldon no siguen los pliegues y salían dentadas)."""
    za, zb = med["faldon_z"]
    ra, rb = med["faldon_r"]
    pend = math.degrees(math.atan2(rb - ra, za - zb))
    r_med = ra + (rb - ra) * 0.45
    d = v.get("delantal")
    if d in ("cuero", "lino", "lino_corto"):
        mat = M["cuero_osc"] if d == "cuero" else M["blanco"]
        alto = (za - zb) * (0.7 if d != "lino_corto" else 0.5)
        z0 = za - alto / 2 - 0.005
        kit.box("delantal", (0.2 * a, 0.012, alto), mat, bevel=0.005, loc=(0, -(ra + (rb - ra) * 0.4) - 0.012, z0), rot=(-pend, 0, 0), parent=t)
    kit.box("parche_falda_tela", (0.06, 0.012, 0.07), M["parche2"], bevel=0.004, loc=(0.1 * a, -r_med * 0.93 - 0.014, zb + (za - zb) * 0.35),
            rot=(-pend, 0, -35), parent=t)
    for k in range(4):  # puntadas del remiendo
        kit.box(f"parche_falda_p{k}", (0.012, 0.015, 0.004), M["cordel"], loc=(0.1 * a + (k - 1.5) * 0.013, -r_med * 0.93 - 0.016, zb + (za - zb) * 0.35 + 0.03),
                rot=(-pend, 0, -35), parent=t)


def _prendas(t, v, M, a, vuelo, niño):
    """Prendas sobre el pecho: delantales (cuero: peto), chalecos, tabardo, chal, tirantes, bufanda."""
    d = v.get("delantal")
    if d == "cuero":
        kit.box("delantal_peto", (0.16 * a, 0.014, 0.15), M["cuero_osc"], bevel=0.008, loc=(0, -0.155 * a, 0.13), rot=(-6, 0, 0), parent=t)
        kit.box("delantal_bolsillo", (0.08, 0.016, 0.05), M["cuero"], bevel=0.005, loc=(0.0, -0.162 * a, 0.09), parent=t)
        for s in (-1, 1):
            kit.tube(f"tirante_{s}", [(0.06 * a * s, -0.152 * a, 0.19), (0.085 * a * s, -0.12 * a, 0.25), (0.1 * a * s, -0.04 * a, 0.285)],
                     [0.009] * 3, M["cuero"], sides=4, parent=t)
    elif d in ("lino", "lino_corto"):
        kit.cylinder("delantal_lazo", 0.176 * a, 0.176 * a, 0.014, M["blanco"], segments=12, loc=(0, 0, 0.014), parent=t)
        kit.box("delantal_peto", (0.14 * a, 0.012, 0.11), M["blanco"], bevel=0.006, loc=(0, -0.152 * a, 0.09), rot=(-6, 0, 0), parent=t)
        if d == "lino":
            kit.box("delantal_bolsillo", (0.07, 0.016, 0.05), M["lino"], bevel=0.004, loc=(0.045 * a, -0.158 * a, 0.04), parent=t)
    if v.get("chaleco"):
        # bandolera de cuero cruzada sobre el pecho, con hebilla y un bolsillito (no un chaleco: las cajas se leían como huecos)
        kit.tube("bandolera", [(-0.12 * a, -0.1 * a, 0.27), (-0.06 * a, -0.15 * a, 0.19), (0.04 * a, -0.158 * a, 0.1), (0.13 * a, -0.115 * a, 0.0)],
                 [0.016] * 4, M["cuero"], sides=6, squash=(1.0, 0.45), parent=t)
        kit.box("bandolera_hebilla", (0.03, 0.012, 0.03), M["hierro"], bevel=0.004, loc=(-0.01 * a, -0.162 * a, 0.15), rot=(0, 25, 0), parent=t)
        kit.box("bandolera_bolsillo", (0.055, 0.03, 0.05), M["cuero_osc"], bevel=0.006, loc=(0.105 * a, -0.125 * a, 0.03), parent=t)
    if v.get("tabardo"):
        kit.box("tabardo_frente", (0.2 * a, 0.014, 0.26), M["tabardo"], bevel=0.007, loc=(0, -0.158 * a, 0.1), parent=t)
        kit.box("tabardo_espalda", (0.2 * a, 0.014, 0.26), M["tabardo"], bevel=0.007, loc=(0, 0.158 * a, 0.1), parent=t)
        kit.prism("tabardo_emblema", [(0.0, 0.065), (0.045, 0.0), (0.0, -0.065), (-0.045, 0.0)], 0.01, M["lino"], loc=(0, -0.168 * a, 0.12),
                  parent=t)
        kit.cylinder("tabardo_cinto", 0.176 * a, 0.176 * a, 0.03, M["cuero_osc"], segments=12, loc=(0, 0, 0.005), parent=t)
        kit.box("tabardo_hebilla", (0.04, 0.014, 0.034), M["hierro"], bevel=0.004, loc=(0, -0.18 * a, 0.005), parent=t)
        for s in (-1, 1):  # hombreras de cuero
            kit.sphere(f"hombrera_{s}", 0.062, M["cuero"], u=8, v=4, loc=(0.2 * a * s, 0, 0.222), scale=(1.1, 1.0, 0.45), parent=t)
    if v.get("chal"):
        kit.sphere("chal", 1.0, M["chal"], u=8, v=5, loc=(0, 0, 0.215), scale=(0.19 * a, 0.17 * a, 0.075), parent=t)
        kit.prism("chal_punta", [(-0.07, 0.0), (0.07, 0.0), (0.0, -0.09)], 0.014, M["chal"], loc=(0, -0.158 * a, 0.2), parent=t)
        kit.box("chal_flecos", (0.12, 0.012, 0.022), M["cordel"], loc=(0, -0.16 * a, 0.035), parent=t)
    if v.get("tirantes"):
        for s in (-1, 1):  # no suben más de la barbilla (z 0,24)
            kit.box(f"tirante_{s}", (0.024, 0.012, 0.15), M["ropa2"], loc=(0.058 * a * s, -0.152 * a, 0.14), parent=t)
            kit.cylinder(f"tirante_boton_{s}", 0.011, 0.011, 0.01, M["madera"], segments=8, loc=(0.058 * a * s, -0.16 * a, 0.075), rot=(90, 0, 0), parent=t)
    if v.get("bufanda"):
        kit.cylinder("bufanda", 0.2 * a, 0.19 * a, 0.065, M["panuelo"], segments=12, loc=(0, 0, 0.245), parent=t)
        kit.box("bufanda_cabo", (0.06, 0.03, 0.2), M["panuelo"], bevel=0.008, loc=(-0.09 * a, -0.16 * a, 0.17), rot=(0, 0, -8), parent=t)
        kit.box("bufanda_cabo2", (0.06, 0.03, 0.17), M["panuelo"], bevel=0.008, loc=(-0.06 * a, 0.16 * a, 0.15), parent=t)


# --- Detalle por oficio (tarea mejora-modelos-comunes): cosas colgadas del cinto y del cuerpo, rígidas sobre el torso ---

def _rf(med, z):
    """Radio de la falda a la altura z (marco del torso), con 1,2 cm de margen para que lo colgado no se meta en la tela."""
    za, zb = med["faldon_z"]
    ra, rb = med["faldon_r"]
    tt = min(max((za - z) / (za - zb), 0.0), 1.0)
    return ra + (rb - ra) * tt ** 1.2 + 0.012


def _en_falda(med, z, grados):
    """Punto junto a la falda a la altura z; grados desde el frente (positivo hacia su izquierda)."""
    r, g = _rf(med, z), math.radians(grados)
    return (r * math.sin(g), 0.005 - r * math.cos(g), z)


def _colgante(nombre, p, largo, mat, radio=0.006):
    """Cordel corto que cuelga de un punto del cinto."""
    kit.tube(nombre, [p, (p[0], p[1] - 0.004, p[2] - largo * 0.5), (p[0], p[1] - 0.006, p[2] - largo)], [radio] * 3, mat, sides=5,
             parent=bpy.data.objects["torso"])


def _x_granjero(t, M, med, a):
    for k in range(5):  # espigas de trigo en la cinta del sombrero: no, en el cinto (el sombrero ya va cargado)
        x, y, z = _en_falda(med, -0.005, -40 + 9 * k)
        kit.tube(f"espiga_{k}", [(x, y, z), (x * 1.02, y - 0.01, z - 0.04), (x * 1.04, y - 0.012, z - 0.085)], [0.004, 0.005, 0.003],
                 M["paja2"], sides=5, parent=t)
    p = _en_falda(med, -0.01, 62)
    kit.box("granjero_cuchillo_vaina", (0.026, 0.02, 0.1), M["cuero_osc"], bevel=0.006, loc=(p[0], p[1], p[2] - 0.05), rot=(0, 0, 62), parent=t)
    kit.sphere("granjero_cuchillo_mango", 0.014, M["madera"], u=6, v=4, loc=(p[0], p[1], p[2] + 0.012), parent=t)


def _x_herrero(t, M, med, a):
    for s in (-1, 1):  # las dos mitades de las tenazas
        x, y, z = _en_falda(med, -0.01, 26)
        kit.tube(f"tenaza_{s}", [(x + 0.006 * s, y, z), (x + 0.014 * s, y - 0.012, z - 0.07), (x + 0.03 * s, y - 0.016, z - 0.135)],
                 [0.008, 0.007, 0.007], M["hierro"], sides=5, parent=t)
    x, y, z = _en_falda(med, -0.01, -30)
    kit.cylinder("martillo_mango", 0.011, 0.011, 0.12, M["madera"], segments=8, loc=(x, y - 0.01, z - 0.07), parent=t)
    kit.box("martillo_cabeza", (0.06, 0.032, 0.036), M["hierro"], bevel=0.006, loc=(x, y - 0.01, z - 0.14), parent=t)
    for k, g in enumerate((125, 152)):  # bolsas de cuero atrás (a los lados las manos las rozan)
        bx, by, bz = _en_falda(med, -0.03, g)
        kit.box(f"herrero_bolsa_{k}", (0.05, 0.03, 0.06), M["cuero"], bevel=0.009, loc=(bx, by + 0.012, bz - 0.02), parent=t)
    for lado, s in (("R", -1), ("L", 1)):  # manguitos de cuero
        kit.cylinder(f"manguito_{lado}", 0.07, 0.072, 0.05, M["cuero"], segments=12, loc=(0.02 * s, 0, -0.118),
                     parent=bpy.data.objects[f"hombro_{lado}"])


def _x_lenador(t, M, med, a):
    x, y, z = _en_falda(med, -0.01, 30)
    kit.cylinder("hachuela_mango", 0.012, 0.012, 0.12, M["madera"], segments=8, loc=(x, y - 0.012, z - 0.06), parent=t)
    kit.box("hachuela_hoja", (0.05, 0.018, 0.05), M["hierro"], bevel=0.005, loc=(x + 0.02, y - 0.012, z - 0.12), parent=t)
    for k in range(3):  # leños atados a la espalda
        kit.cylinder(f"lena_{k}", 0.03, 0.03, 0.2, M["madera"], segments=8, loc=(-0.045 + 0.045 * k, 0.2 * a, 0.0 + 0.012 * (k % 2)),
                     rot=(0, 90 if k == 1 else 0, 0) if False else (0, 0, 0), parent=t)
    kit.tube("lena_atadura", [(-0.08, 0.2 * a, 0.09), (0.0, 0.22 * a, 0.09), (0.08, 0.2 * a, 0.09)], [0.007] * 3, M["cordel"], sides=5, parent=t)


def _x_panadera(t, M, med, a):
    x, y, z = _en_falda(med, -0.01, -28)
    kit.cylinder("rodillo", 0.014, 0.014, 0.11, M["madera"], segments=8, loc=(x, y - 0.02, z - 0.04), rot=(0, 90, 20), parent=t)
    for s in (-1, 1):
        kit.sphere(f"rodillo_mango_{s}", 0.012, M["madera"], u=6, v=4, loc=(x + 0.058 * s, y - 0.02 - 0.02 * s, z - 0.04), parent=t)
    for k in range(3):  # manchas de harina en el delantal
        kit.prism(f"harina_{k}", [(-0.018, -0.01), (0.016, -0.012), (0.01, 0.014), (-0.012, 0.012)], 0.004, M["blanco"],
                  loc=(0.05 * (k - 1), -0.158 * a, 0.01 - 0.03 * (k % 2)), parent=t)
    kit.box("panadera_paño", (0.05, 0.016, 0.1), M["parche"], bevel=0.006, loc=(0.09 * a, -0.178 * a, -0.05), parent=t)


def _x_pescador(t, M, med, a):
    x, y, z = _en_falda(med, -0.01, 32)
    kit.prism("pez", [(-0.045, 0.0), (-0.01, 0.022), (0.03, 0.01), (0.055, 0.03), (0.055, -0.03), (0.03, -0.01), (-0.01, -0.022)],
              0.016, M["hierro"], loc=(x, y - 0.014, z - 0.075), rot=(0, 0, 90), parent=t)
    kit.sphere("pez_ojo", 0.005, M["cuero_osc"], u=5, v=4, loc=(x - 0.01, y - 0.026, z - 0.045), parent=t)
    for k in range(3):  # red enrollada al hombro
        r = 0.09 + 0.012 * k
        aro = [(r * math.sin(2 * math.pi * i / 12), 0.17 * a + 0.03 * math.cos(2 * math.pi * i / 12), 0.12 + r * math.cos(2 * math.pi * i / 12) * 0.5)
               for i in range(13)]
        kit.tube(f"red_{k}", aro, [0.007] * len(aro), M["cordel"], sides=5, parent=t)


def _x_pastora(t, M, med, a):
    for k in range(3):  # cuerda enrollada en bandolera
        d = 0.012 * (k - 1)
        ruta = kit.suavizar([(-0.12 * a, -0.1 * a - d, 0.27), (-0.06 * a, -0.15 * a - d, 0.19), (0.04 * a, -0.158 * a - d, 0.1),
                             (0.13 * a, -0.115 * a - d, 0.0)], sub=3)
        kit.tube(f"cuerda_{k}", ruta, [0.008] * len(ruta), M["cordel"], sides=5, parent=t)
    x, y, z = _en_falda(med, -0.01, -35)
    _colgante("cencerro_cordel", (x, y, z), 0.04, M["cuero"])
    kit.cylinder("cencerro", 0.026, 0.034, 0.05, M["hierro"], segments=10, loc=(x, y - 0.006, z - 0.065), parent=t)
    kit.sphere("cencerro_badajo", 0.01, M["madera"], u=5, v=4, loc=(x, y - 0.006, z - 0.095), parent=t)
    for k in range(3):  # ramillete en el pecho
        kit.cylinder(f"ramillete_{k}", 0.017, 0.017, 0.008, M["flor"] if k != 1 else M["pluma"], segments=8,
                     loc=(-0.07 + 0.016 * k, -0.16 * a, 0.2 - 0.012 * (k % 2)), rot=(90, 0, 0), parent=t)
    kit.box("pastora_zurron", (0.07, 0.04, 0.06), M["cuero"], bevel=0.01, loc=(0.1 * a, -0.175 * a, -0.03), parent=t)


def _x_anciana(t, M, med, a):
    x, y, z = _en_falda(med, -0.01, 32)
    kit.sphere("ovillo", 0.036, M["pluma"], u=9, v=6, loc=(x, y - 0.03, z - 0.05), parent=t)
    for k in range(3):
        kit.tube(f"ovillo_hebra_{k}", [(x - 0.03, y - 0.03, z - 0.05 + 0.012 * k), (x, y - 0.066, z - 0.05 + 0.014 * k),
                                      (x + 0.03, y - 0.03, z - 0.05 + 0.012 * k)], [0.0035] * 3, M["cordel"], sides=4, parent=t)
    for s in (-1, 1):  # agujas de punto
        kit.tube(f"aguja_{s}", [(x + 0.012 * s, y - 0.045, z + 0.01), (x + 0.03 * s, y - 0.06, z - 0.12)], [0.004, 0.004], M["madera"],
                 sides=4, parent=t)
    kit.box("anciana_bolsillo", (0.06, 0.016, 0.07), M["parche"], bevel=0.006, loc=(-0.07 * a, -0.18 * a, -0.04), parent=t)


def _x_nino(t, M, med, a):
    x, y, z = _en_falda(med, 0.0, 30)
    for s in (-1, 1):  # tirachinas
        kit.tube(f"tirachinas_{s}", [(x, y, z), (x + 0.018 * s, y - 0.012, z - 0.04), (x + 0.03 * s, y - 0.014, z - 0.075)], [0.007] * 3,
                 M["madera"], sides=5, parent=t)
    kit.tube("tirachinas_mango", [(x, y, z), (x, y - 0.006, z + 0.05)], [0.008, 0.008], M["madera"], sides=5, parent=t)
    for k in range(4):  # piedras en el bolsillo
        kit.sphere(f"piedra_{k}", 0.012, M["hierro"], u=5, v=4, loc=(-0.08 + 0.018 * k, -0.2 * a, -0.02 + 0.006 * (k % 2)), parent=t)
    kit.box("nino_bolsillo", (0.09, 0.02, 0.05), M["ropa2"], bevel=0.007, loc=(-0.045, -0.2 * a, -0.04), parent=t)
    for s in (-1, 1):  # rodilleras remendadas
        _parche(f"rodillera_{s}", bpy.data.objects[f"pierna_{'R' if s < 0 else 'L'}"], M["parche"], M["cordel"], (0.0, -0.052, -0.098),
                (0.065, 0.06))


def _x_nina(t, M, med, a):
    for k in range(7):  # guirnalda de florecillas en el cuello
        ang = math.radians(-72 + 24 * k)
        p = (0.15 * a * math.sin(ang), -0.15 * a * math.cos(ang), 0.215)
        kit.cylinder(f"guirnalda_{k}", 0.018, 0.018, 0.008, M["flor"] if k % 2 else M["pluma"], segments=8, loc=p,
                     rot=(75, 0, -math.degrees(ang)), parent=t)
        kit.sphere(f"guirnalda_hoja_{k}", 0.009, M["hoja"], u=5, v=4, loc=(p[0], p[1] + 0.004, p[2] - 0.014), parent=t)
    x, y, z = _en_falda(med, 0.0, -30)
    kit.prism("lazo_a", [(0, 0), (0.04, 0.025), (0.04, -0.025)], 0.01, M["parche2"], loc=(x + 0.02, y - 0.01, z), parent=t)
    kit.prism("lazo_b", [(0, 0), (-0.04, 0.025), (-0.04, -0.025)], 0.01, M["parche2"], loc=(x - 0.02, y - 0.01, z), parent=t)
    kit.sphere("lazo_nudo", 0.013, M["parche2"], u=6, v=4, loc=(x, y - 0.012, z), parent=t)
    kit.box("nina_bolsillo", (0.06, 0.02, 0.06), M["parche"], bevel=0.007, loc=(0.08, -0.2 * a, -0.05), parent=t)


def _x_mercader(t, M, med, a):
    x, y, z = _en_falda(med, -0.01, -35)
    kit.sphere("monedero", 0.034, M["cuero"], u=8, v=5, loc=(x, y - 0.02, z - 0.045), scale=(1.0, 0.8, 1.15), parent=t)
    kit.cylinder("monedero_cierre", 0.014, 0.01, 0.014, M["cordel"], segments=8, loc=(x, y - 0.02, z - 0.008), parent=t)
    for k in range(3):  # monedas colgadas del cinto
        kit.cylinder(f"moneda_{k}", 0.016, 0.016, 0.005, M["flor"], segments=10, loc=(x + 0.045 + 0.02 * k, y - 0.006, z - 0.03 - 0.012 * k),
                     rot=(90, 0, 0), parent=t)
    p = _en_falda(med, -0.01, 40)
    kit.cylinder("pergamino", 0.016, 0.016, 0.12, M["lino"], segments=8, loc=(p[0], p[1] - 0.016, p[2] - 0.06), rot=(0, 0, 12), parent=t)
    kit.cylinder("pergamino_lazo", 0.019, 0.019, 0.012, M["pluma"], segments=8, loc=(p[0], p[1] - 0.016, p[2] - 0.03), rot=(0, 0, 12), parent=t)


def _x_tabernera(t, M, med, a):
    x, y, z = _en_falda(med, -0.01, -40)
    kit.tube("llavero_anillo", [(x + 0.02 * math.cos(2 * math.pi * i / 10), y - 0.008, z - 0.012 + 0.02 * math.sin(2 * math.pi * i / 10))
                                for i in range(11)], [0.003] * 11, M["hierro"], sides=4, parent=t)
    for k in range(3):
        kit.prism(f"llave_{k}", [(-0.006, 0.0), (0.006, 0.0), (0.006, -0.05), (0.014, -0.05), (0.014, -0.06), (-0.006, -0.06)], 0.006,
                  M["hierro"], loc=(x - 0.012 + 0.012 * k, y - 0.012, z - 0.03), parent=t)
    kit.box("trapo", (0.06, 0.014, 0.12), M["blanco"], bevel=0.006, loc=(0.1 * a, -0.19 * a, -0.04), rot=(0, 0, -8), parent=t)
    kit.box("trapo_raya", (0.062, 0.016, 0.014), M["parche"], loc=(0.1 * a, -0.19 * a, -0.075), rot=(0, 0, -8), parent=t)
    kit.sphere("tabernera_bolsa", 0.04, M["cuero"], u=8, v=5, loc=(-0.09 * a, -0.19 * a, -0.05), scale=(1.0, 0.7, 1.1), parent=t)


def _x_guardia(t, M, med, a):
    x, y, z = _en_falda(med, -0.01, -34)
    kit.cylinder("porra_mango", 0.012, 0.016, 0.1, M["madera"], segments=8, loc=(x, y - 0.014, z - 0.06), parent=t)
    kit.sphere("porra_cabeza", 0.022, M["madera"], u=7, v=5, loc=(x, y - 0.014, z - 0.12), parent=t)


OFICIOS = {"granjero": _x_granjero, "herrero": _x_herrero, "lenador": _x_lenador, "panadera": _x_panadera, "pescador": _x_pescador,
           "pastora": _x_pastora, "anciana": _x_anciana, "nino": _x_nino, "nina": _x_nina, "mercader": _x_mercader,
           "tabernera": _x_tabernera, "guardia": _x_guardia}


# --- Tocados (marco del pivote «cabeza»; la coronilla está a z ≈ 0,41 y las cejas a z ≈ 0,26) -----------------------

def _t_calvo(c, M, med):
    pass


def _t_sombrero_paja(c, M, med):
    """Sombrero de paja de ala ancha que deja ver la cara: ala por encima de las cejas, copa baja, cinta de cordel."""
    som = kit.empty("sombrero", loc=(0, 0, 0.345), rot=(-3, 0, 0), parent=c)
    kit.cylinder("paja_ala", 0.36, 0.3, 0.035, M["paja"], segments=22, face_front=False, parent=som)
    kit.cylinder("paja_ala_borde", 0.37, 0.37, 0.012, M["paja2"], segments=22, face_front=False, loc=(0, 0, -0.012), parent=som)
    kit.cylinder("paja_copa", 0.2, 0.17, 0.1, M["paja"], segments=18, face_front=False, loc=(0, 0, 0.06), parent=som)
    kit.sphere("paja_copa_tapa", 0.17, M["paja"], u=9, v=5, loc=(0, 0, 0.11), scale=(1, 1, 0.45), parent=som)
    kit.cylinder("paja_cinta", 0.205, 0.2, 0.03, M["cordel"], segments=18, face_front=False, loc=(0, 0, 0.025), parent=som)
    kit.sphere("paja_cinta_nudo", 0.02, M["cordel"], u=7, v=5, loc=(0.1, -0.2, 0.025), parent=som)


def _t_gorro_lana(c, M, med):
    kit.sphere("gorro_cima", 1.0, M["ropa2"], u=9, v=6, loc=(0, 0.0, 0.34), scale=(0.2, 0.21, 0.17), parent=c)
    kit.cylinder("gorro_vuelta", 0.212, 0.212, 0.055, M["ropa"], segments=16, loc=(0, 0, 0.3), parent=c)
    kit.sphere("gorro_pompon", 0.04, M["lino"], u=8, v=6, loc=(0, 0.02, 0.5), parent=c)


def _t_cofia(c, M, med):
    kit.cabellera("pelo_casquete", c, med, M["pelo"], nuca=120, patillas=100, flequillo=46, ancho_cara=60)
    kit.sphere("cofia_cima", 1.0, M["blanco"], u=9, v=6, loc=(0, 0.015, 0.345), scale=(0.205, 0.215, 0.14), parent=c)
    kit.cylinder("cofia_volante", 0.222, 0.215, 0.028, M["blanco"], segments=16, loc=(0, 0.01, 0.305), parent=c)
    kit.cylinder("cofia_volante2", 0.235, 0.228, 0.016, M["blanco"], segments=16, loc=(0, 0.01, 0.295), parent=c)
    kit.prism("cofia_lazo", [(-0.05, 0.0), (0.05, 0.0), (0.0, -0.06)], 0.02, M["parche"], loc=(0, 0.2, 0.33), rot=(90, 0, 0), parent=c)
    kit.sphere("mono_panadera", 0.07, M["pelo"], u=10, v=7, loc=(0, 0.2, 0.2), parent=c)


def _t_sombrero_flexible(c, M, med):
    som = kit.empty("sombrero", loc=(0, 0, 0.335), rot=(-6, 0, 4), parent=c)
    kit.cylinder("flex_ala", 0.31, 0.25, 0.03, M["ropa2"], segments=20, face_front=False, parent=som)
    kit.cylinder("flex_copa", 0.19, 0.13, 0.16, M["ropa2"], segments=16, face_front=False, loc=(0, 0, 0.09), parent=som)
    kit.sphere("flex_copa_tapa", 0.13, M["ropa2"], u=8, v=5, loc=(0, 0, 0.17), scale=(1, 1, 0.5), parent=som)
    kit.cylinder("flex_cinta", 0.192, 0.185, 0.03, M["cordel"], segments=16, face_front=False, loc=(0, 0, 0.03), parent=som)
    for k in range(2):  # anzuelos prendidos en la cinta
        kit.tube(f"anzuelo_{k}", [(0.05 + 0.03 * k, -0.19, 0.06), (0.05 + 0.03 * k, -0.2, 0.03), (0.06 + 0.03 * k, -0.2, 0.015)], [0.004] * 3,
                 M["hierro"], sides=4, parent=som)


def _t_panuelo(c, M, med):
    kit.cabellera("panuelo_cabeza", c, med, M["panuelo"], nuca=125, patillas=100, flequillo=44, ancho_cara=58)
    kit.prism("panuelo_nudo", [(-0.05, 0.0), (0.05, 0.0), (0.0, -0.1)], 0.03, M["panuelo"], loc=(0, 0.2, 0.22), rot=(-20, 0, 0), parent=c)
    for s in (-1, 1):  # mechones que asoman por delante
        kit.tube(f"mechon_{s}", [(0.15 * s, -0.12, 0.3), (0.175 * s, -0.08, 0.22), (0.18 * s, -0.04, 0.13)], [0.014, 0.018, 0.008],
                 M["pelo"], sides=6, parent=c)
    kit.tube("trenza_pastora", [(0.0, 0.17, 0.3), (0.02, 0.21, 0.2), (-0.01, 0.22, 0.1), (0.01, 0.2, 0.0)], [0.035, 0.04, 0.034, 0.016],
             M["pelo"], sides=7, parent=c)
    kit.sphere("trenza_lazo", 0.022, M["panuelo"], u=6, v=4, loc=(0.01, 0.2, 0.01), parent=c)


def _t_mono(c, M, med):
    kit.cabellera("pelo_casquete", c, med, M["pelo"], nuca=122, patillas=100, flequillo=48, ancho_cara=62)
    kit.sphere("mono", 0.09, M["pelo"], u=10, v=7, loc=(0, 0.1, 0.375), parent=c)
    kit.tube("mono_trenza", [(0.0, 0.1, 0.43), (0.0, 0.14, 0.4), (0.0, 0.15, 0.35)], [0.03, 0.035, 0.02], M["pelo"], sides=7, parent=c)
    for s in (-1, 1):  # horquillas de madera
        kit.cylinder(f"horquilla_{s}", 0.007, 0.006, 0.08, M["madera"], segments=5, loc=(0.035 * s, 0.17, 0.4), rot=(0, 0, 25 * s), parent=c)


def _t_revuelto(c, M, med):
    """Pelo corto de corte a tazón: casquete y tiras (ver VARIANTES)."""
    kit.cabellera("pelo_casquete", c, med, M["pelo"], nuca=118, patillas=98, flequillo=38, ancho_cara=60)


def _t_coletas(c, M, med):
    kit.cabellera("pelo_casquete", c, med, M["pelo"], nuca=120, patillas=102, flequillo=44, ancho_cara=60)
    for s in (-1, 1):  # coletas trenzadas: tubo con abultamientos, atadas con un lazo
        kit.tube(f"coleta_{s}", [(0.175 * s, 0.03, 0.27), (0.23 * s, 0.05, 0.22), (0.26 * s, 0.06, 0.16), (0.27 * s, 0.06, 0.1), (0.27 * s, 0.055, 0.05)],
                 [0.035, 0.04, 0.034, 0.038, 0.014], M["pelo"], sides=7, parent=c)
        kit.box(f"coleta_lazo_{s}", (0.05, 0.04, 0.03), M["parche2"], bevel=0.008, loc=(0.2 * s, 0.04, 0.26), rot=(0, 0, 25 * s), parent=c)
        kit.sphere(f"coleta_lazo2_{s}", 0.02, M["parche2"], u=6, v=4, loc=(0.27 * s, 0.058, 0.1), parent=c)


def _t_sombrero_pluma(c, M, med):
    som = kit.empty("sombrero", loc=(0, 0, 0.34), rot=(-4, 0, -6), parent=c)
    kit.cylinder("mer_ala", 0.34, 0.27, 0.03, M["ropa2"], segments=22, face_front=False, parent=som)
    kit.cylinder("mer_copa", 0.2, 0.15, 0.13, M["ropa2"], segments=16, face_front=False, loc=(0, 0, 0.08), parent=som)
    kit.sphere("mer_copa_tapa", 0.15, M["ropa2"], u=8, v=5, loc=(0, 0, 0.145), scale=(1, 1, 0.45), parent=som)
    kit.cylinder("mer_cinta", 0.202, 0.2, 0.03, M["parche"], segments=16, face_front=False, loc=(0, 0, 0.03), parent=som)
    kit.tube("pluma", [(0.12, -0.12, 0.05), (0.19, -0.04, 0.17), (0.22, 0.08, 0.26), (0.2, 0.18, 0.27)], [0.008, 0.026, 0.03, 0.006], M["pluma"],
             sides=6, squash=(1.0, 0.35), parent=som)


def _t_recogido(c, M, med):
    kit.cabellera("pelo_casquete", c, med, M["pelo"], nuca=122, patillas=102, flequillo=44, ancho_cara=60)
    kit.cylinder("cinta", 0.2, 0.2, 0.03, M["blanco"], segments=16, loc=(0, 0.02, 0.325), rot=(-8, 0, 0), parent=c)
    kit.sphere("mono_taberna", 0.09, M["pelo"], u=10, v=7, loc=(0, 0.13, 0.36), parent=c)
    kit.tube("trenza_taberna", [(0.0, 0.17, 0.3), (0.0, 0.2, 0.2), (0.02, 0.21, 0.08)], [0.04, 0.038, 0.02], M["pelo"], sides=7, parent=c)
    kit.prism("lazo_taberna", [(-0.05, 0.0), (0.05, 0.0), (0.0, -0.06)], 0.02, M["parche2"], loc=(0, 0.215, 0.16), rot=(90, 0, 0), parent=c)


def _t_casco(c, M, med):
    """Gorra acolchada de guardia: calota de cuero reforzada con tiras de hierro, visera corta y remaches. Nada de cresta."""
    kit.sphere("gorra", 1.0, M["cuero"], u=10, v=6, loc=(0, 0.01, 0.33), scale=(0.205, 0.215, 0.145), parent=c)
    kit.cylinder("gorra_aro", 0.212, 0.212, 0.04, M["cuero_osc"], segments=18, loc=(0, 0.01, 0.285), parent=c)
    for k in range(3):  # refuerzos de hierro desde el aro hasta la corona
        ang = math.radians(-60 + 60 * k)
        kit.tube(f"gorra_refuerzo_{k}", [(0.2 * math.sin(ang), 0.01 - 0.21 * math.cos(ang), 0.305), (0.13 * math.sin(ang), 0.01 - 0.14 * math.cos(ang), 0.4),
                                        (0.0, 0.01, 0.47)], [0.007] * 3, M["hierro"], sides=5, parent=c)
    for k in range(7):  # remaches del aro
        ang = math.radians(-100 + 33 * k)
        kit.sphere(f"gorra_remache_{k}", 0.009, M["hierro"], u=5, v=4, loc=(0.214 * math.sin(ang), 0.01 - 0.224 * math.cos(ang), 0.285), parent=c)
    kit.box("gorra_visera", (0.2, 0.06, 0.012), M["cuero_osc"], bevel=0.005, loc=(0, -0.215, 0.285), rot=(10, 0, 0), parent=c)
    kit.sphere("gorra_boton", 0.022, M["hierro"], u=6, v=4, loc=(0, 0.01, 0.468), parent=c)


TOCADOS = {
    "calvo": _t_calvo, "sombrero_paja": _t_sombrero_paja, "gorro_lana": _t_gorro_lana, "cofia": _t_cofia,
    "sombrero_flexible": _t_sombrero_flexible, "panuelo": _t_panuelo, "mono": _t_mono, "revuelto": _t_revuelto,
    "coletas": _t_coletas, "sombrero_pluma": _t_sombrero_pluma, "recogido": _t_recogido, "casco": _t_casco,
}


# --- Utensilios (marco de la mano). El puño rodea un mango que pasa por delante de la palma (y = -0,065), así que el mango
# queda delante del antebrazo y no lo atraviesa; el pivote deshace la inclinación del hombro para que el mango salga recto.

GRIP_Y = -0.065


def _pivote(nombre, mano):
    return kit.empty("baston", loc=(0, GRIP_Y, 0), rot=(10, 0, 0), parent=mano)  # siempre «baston»: animaciones_v3 lo orienta con BAST


def _vara(pv, M, nombre, largo, z0, mat, radio=0.014):
    kit.cylinder(f"{nombre}_mango", radio, radio, largo, mat, segments=8, loc=(0, 0, z0 + largo / 2), parent=pv)
    kit.cylinder(f"{nombre}_agarre", radio * 1.5, radio * 1.5, 0.04, M["cordel"], segments=8, loc=(0, 0, 0.0), parent=pv)


def _u_azada(mano, M):
    pv = _pivote("azada", mano)
    _vara(pv, M, "azada", 0.62, -0.23, M["madera"])
    kit.box("azada_hoja", (0.09, 0.035, 0.1), M["hierro"], bevel=0.006, loc=(0, -0.055, -0.205), rot=(25, 0, 0), parent=pv)
    kit.box("azada_cuello", (0.03, 0.05, 0.03), M["hierro"], bevel=0.005, loc=(0, -0.02, -0.17), parent=pv)


def _u_mazo(mano, M):
    pv = _pivote("mazo", mano)
    _vara(pv, M, "mazo", 0.3, -0.22, M["madera"], 0.015)
    kit.box("mazo_cabeza", (0.1, 0.065, 0.065), M["hierro"], bevel=0.01, loc=(0, 0, -0.22), parent=pv)
    kit.box("mazo_cara", (0.11, 0.07, 0.012), M["hierro"], bevel=0.005, loc=(0, 0, -0.255), parent=pv)


def _u_hacha(mano, M):
    pv = _pivote("hacha", mano)
    _vara(pv, M, "hacha", 0.42, -0.3, M["madera"])
    kit.box("hacha_cuerpo", (0.05, 0.05, 0.06), M["hierro"], bevel=0.006, loc=(0, 0, -0.27), parent=pv)
    kit.prism("hacha_filo", [(-0.04, 0.0), (0.04, 0.0), (0.0, 0.11)], 0.018, M["hierro"], loc=(0, -0.04, -0.27), rot=(0, 90, 0), parent=pv)


def _u_pala(mano, M):
    pv = _pivote("pala", mano)
    _vara(pv, M, "pala", 0.6, -0.25, M["madera"], 0.013)
    kit.box("pala_tabla", (0.13, 0.012, 0.13), M["madera"], bevel=0.005, loc=(0, -0.0, -0.31), parent=pv)
    kit.sphere("pan", 0.04, M["paja2"], u=8, v=6, loc=(0, -0.03, -0.3), scale=(1.4, 1, 0.8), parent=pv)


def _u_cana(mano, M):
    pv = _pivote("cana", mano)
    pv.rotation_euler[0] = math.radians(-20)
    _vara(pv, M, "cana", 0.8, -0.1, M["madera"], 0.009)
    kit.tube("sedal", [(0, 0, 0.7), (0, -0.05, 0.55), (0, -0.04, 0.3)], [0.003] * 3, M["cordel"], sides=3, parent=pv)
    kit.sphere("flotador", 0.016, M["pluma"], u=7, v=5, loc=(0, -0.04, 0.3), parent=pv)


def _u_cayado(mano, M):
    pv = _pivote("cayado", mano)
    _vara(pv, M, "cayado", 0.75, -0.22, M["madera"])
    kit.tube("cayado_gancho", [(0, 0, 0.53), (0, 0, 0.6), (0, -0.05, 0.64), (0, -0.09, 0.6), (0, -0.095, 0.56)], [0.016, 0.016, 0.014, 0.012, 0.01],
             M["madera"], sides=7, parent=pv)


def _u_baston(mano, M):
    pv = _pivote("baston", mano)
    _vara(pv, M, "baston", 0.42, -0.2, M["madera"], 0.017)
    kit.tube("baston_puno", [(0, 0, 0.22), (0, 0, 0.27), (0, -0.04, 0.3), (0, -0.07, 0.27)], [0.02, 0.02, 0.018, 0.016], M["madera"], sides=7, parent=pv)


def _u_flor(mano, M):
    pv = kit.empty("flor", loc=(0, GRIP_Y, 0), rot=(10, 0, 0), parent=mano)
    kit.cylinder("flor_tallo", 0.006, 0.006, 0.16, M["hoja"], segments=6, loc=(0, 0, 0.07), parent=pv)
    for k in range(5):  # pétalos
        ang = 2 * math.pi * k / 5
        kit.sphere(f"petalo_{k}", 0.015, M["flor"], u=6, v=4, loc=(0.022 * math.cos(ang), 0.022 * math.sin(ang), 0.16), scale=(1, 1, 0.5), parent=pv)
    kit.sphere("flor_centro", 0.014, M["cuero"], u=6, v=4, loc=(0, 0, 0.162), parent=pv)
    kit.sphere("flor_hoja", 0.02, M["hoja"], u=6, v=4, loc=(0.02, 0, 0.06), scale=(1.4, 0.5, 0.4), parent=pv)


def _u_bolsa(mano, M):
    pv = kit.empty("bolsa", loc=(0, GRIP_Y, 0), parent=mano)
    kit.sphere("bolsa_cuerpo", 0.06, M["cuero"], u=7, v=5, loc=(0, 0, -0.09), scale=(1, 1, 1.15), parent=pv)
    kit.cylinder("bolsa_cuello", 0.02, 0.03, 0.03, M["cuero_osc"], segments=8, loc=(0, 0, -0.02), parent=pv)
    kit.tube("bolsa_cordel", [(0.03, 0, 0.0), (0, 0.015, -0.005), (-0.03, 0, 0.0)], [0.006] * 3, M["cordel"], sides=4, parent=pv)


def _u_jarra(mano, M):
    pv = kit.empty("jarra", loc=(0, GRIP_Y + 0.01, 0.01), parent=mano)
    kit.cylinder("jarra_cuerpo", 0.04, 0.045, 0.09, M["madera"], segments=12, loc=(0, 0, 0.02), parent=pv)
    kit.cylinder("jarra_aro", 0.047, 0.047, 0.012, M["hierro"], segments=12, loc=(0, 0, 0.0), parent=pv)
    kit.cylinder("jarra_espuma", 0.04, 0.04, 0.02, M["blanco"], segments=12, loc=(0, 0, 0.075), parent=pv)
    kit.tube("jarra_asa", [(-0.04, 0, 0.05), (-0.075, 0, 0.045), (-0.075, 0, 0.0), (-0.045, 0, -0.01)], [0.008] * 4, M["madera"], sides=5, parent=pv)


def _u_lanza(mano, M):
    pv = _pivote("lanza", mano)
    _vara(pv, M, "lanza", 1.0, -0.25, M["madera"], 0.014)
    kit.prism("lanza_punta", [(-0.025, 0.0), (0.025, 0.0), (0.0, 0.11)], 0.012, M["hierro"], loc=(0, 0, 0.74), parent=pv)
    kit.cylinder("lanza_casquillo", 0.018, 0.014, 0.03, M["hierro"], segments=8, loc=(0, 0, 0.73), parent=pv)
    kit.box("lanza_trapo", (0.01, 0.1, 0.06), M["tabardo"], bevel=0.003, loc=(0, 0.06, 0.68), parent=pv)


UTENSILIOS = {
    "azada": _u_azada, "mazo": _u_mazo, "hacha": _u_hacha, "pala": _u_pala, "cana": _u_cana, "cayado": _u_cayado,
    "baston": _u_baston, "flor": _u_flor, "bolsa": _u_bolsa, "jarra": _u_jarra, "lanza": _u_lanza,
}


def vistas(variante):
    piv = construir(variante)
    print("TRIANGULOS", variante, kit.tri_count(piv["Aldeano"]))
    PREVIEWS.mkdir(parents=True, exist_ok=True)
    suelo = kit.material("suelo", "#5E6857", rough=0.95)
    kit.cylinder("suelo", 0.9, 0.9, 0.04, suelo, segments=16, face_front=False, loc=(0, 0, -0.02))
    kit.setup_preview(res=640, samples=24, sun=3.8, ambient=1.0)
    for sufijo, az, el, ortho, obj in [("frente", 270, 10, 1.3, (0, 0, 0.45)), ("juego", 225, 35, 1.4, (0, 0, 0.43)),
                                       ("cara", 270, 4, 0.9, (0, -0.1, 0.6)), ("espalda", 90, 14, 1.3, (0, 0, 0.45))]:
        cam = kit.camera(f"cam_{sufijo}", az, el, target=obj, ortho=ortho)
        kit.render(cam, str(PREVIEWS / f"{variante}_v2_{sufijo}.png"))


if __name__ == "__main__":
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    if args and args[0] == "contar":  # triángulos de los 12 tipos (y, con «detalle», el desglose del primero)
        for nombre in VARIANTES:
            piv = construir(nombre)
            print("CUENTA", nombre, kit.tri_count(piv["Aldeano"]))
            if "detalle" in args:
                mallas = sorted(((sum(len(p.vertices) - 2 for p in o.data.polygons), o.name)
                                 for o in piv["Aldeano"].children_recursive if o.type == "MESH"), reverse=True)
                print("   ", ", ".join(f"{n} {c}" for c, n in mallas[:24]))
        sys.exit(0)
    vistas(args[0] if args else "granjero")
    print("RENDER OK")
