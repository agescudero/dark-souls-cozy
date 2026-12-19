"""Capitán de la guardia v2 (tarea mejora-modelos-realeza: de 18.800 a ~15.000 triángulos, mismo diseño) — v1 (tarea `capitan`, ver juego/tasks/capitan/SPEC.md y docs/capitan.md).

El caballero v3 (mismo muñeco, mismas medidas, misma espada y armadura) con uniforme de oficial:
- capa de paño ocre mate con forro granate (segunda banda con los mismos pesos del rig_capa);
- pluma ocre mayor (×1,2 de grosor, ×1,1 de largo) con 4 mechones;
- corona de laurel dorada en el yelmo;
- charreteras con flecos, banda granate cruzada, 3 medallas, broches, cordón de honor y borlas (todo rígido);
- escudo granate con una torre almenada dorada en lugar de la estrella.

Uso:
  blender --background --python arte/personajes/capitan/capitan_v2.py            # triángulos + vistas
  blender --background --python arte/personajes/caballero/animaciones_v3.py -- personaje capitan   # .glb animado
"""
import math
import sys
from pathlib import Path

AQUI = Path(__file__).resolve().parent
PROYECTO = AQUI.parents[2]  # carpeta Gaming_Develop
sys.path[:0] = [str(AQUI), str(PROYECTO / "arte" / "personajes" / "caballero"), str(PROYECTO / "arte" / "kit")]
import bmesh  # noqa: E402
import bpy  # noqa: E402
from mathutils import Vector  # noqa: E402

import caballero_v3  # noqa: E402
import kit  # noqa: E402

PREVIEWS = PROYECTO / "arte" / "previews" / "capitan" / "v2"
RAIZ = "Capitan"
PIVOTES = [RAIZ] + caballero_v3.PIVOTES[1:]
RIGS = caballero_v3.RIGS

# Paleta del capitán (docs/biblia_arte.md). Nombres propios: el juego tiñe algunos materiales por su nombre.
OCRE_HEX = "#A88437"
OCRE_OSC_HEX = "#6E5424"
GRANATE_HEX = "#5C1A1F"

# Pluma mayor: grosor, largo y mechones (lateral, z, grosor relativo, primer aro)
PLUMA_GROSOR = 1.2
PLUMA_LARGO = 1.1
PLUMA_MECHONES = ((0.05, -0.01, 0.6, 2), (0.085, -0.05, 0.42, 4))

# Laurel (marco de la cabeza): aro sobre el cráneo (esfera de 0,25 m en (0, 0,01, 0,22)), abierto por delante
CRANEO_C = Vector((0, 0.01, 0.22))
CRANEO_R = 0.25
LAUREL_Z = 0.34
LAUREL_HUECO = 38  # grados a cada lado del frente sin hojas (no tapa la visera)
LAUREL_HOJAS = 11  # por lado

# Charreteras (marco del hombro): desplazamiento hacia fuera, inclinación hacia fuera (°), flecos y su largo (m)
CHARRETERA_X = 0.08
CHARRETERA_RX, CHARRETERA_RY = 0.078, 0.07  # semiejes de la placa ovalada (cubre la mitad de fuera del hombro)
CHARRETERA_INC = 8
CHARRETERA_FLECOS = 8
CHARRETERA_FLECO = 0.05

BANDA_GROSOR = 0.011

DETALLE_CUERPO = 2.0  # kit.DETALLE con el que se construye el cuerpo heredado del caballero (él usa 3,0)

# Escudo: estrella del caballero en (0,05, -0,134, 0,08) de mano_L; la torre va en el mismo sitio
ESCUDO_LOC = (0.05, -0.134, 0.08)


def _malla(nombre, verts, caras, mat, parent):
    bm = bmesh.new()
    vs = [bm.verts.new(v) for v in verts]
    for c in caras:
        bm.faces.new([vs[i] for i in c])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return kit._obj(nombre, bm, mat, parent=parent)


def _borrar(nombres):
    for n in nombres:
        o = bpy.data.objects.get(n)
        if o is None:
            continue
        datos = o.data
        bpy.data.objects.remove(o, do_unlink=True)
        if isinstance(datos, bpy.types.Armature):
            bpy.data.armatures.remove(datos)
        elif isinstance(datos, bpy.types.Mesh):
            bpy.data.meshes.remove(datos)


def _capa(capa_piv, ocre, granate):
    """La tela del caballero, en paño ocre; y un forro granate: copia de la malla 4 mm hacia el cuerpo, con los
    mismos pesos (la piel se copia con los grupos de vértices y el modificador)."""
    tela = bpy.data.objects["capa_tela"]
    tela.data.materials[0] = ocre
    forro = tela.copy()
    forro.data = tela.data.copy()
    forro.name = forro.data.name = "capa_forro"
    bpy.context.scene.collection.objects.link(forro)
    forro.data.materials[0] = granate
    # Hacia el cuerpo = hacia el eje del torso, que en el marco de la capa está en (0, -0,18)
    for v in forro.data.vertices:
        d = Vector((v.co.x, v.co.y + 0.18, 0))
        if d.length > 1e-6:
            v.co -= d.normalized() * 0.004
    forro.parent = capa_piv
    for m in forro.modifiers:
        if m.type == "ARMATURE":
            m.object = tela.modifiers[0].object
    return forro


def _laurel(cabeza, oro):
    """Corona de laurel: aro fino alrededor del cráneo, abierto por delante, con hojas en rombo que apuntan al frente,
    alternando arriba y abajo. Todo en dos mallas (aro y hojas)."""
    rz = math.sqrt(CRANEO_R ** 2 - (LAUREL_Z - CRANEO_C.z) ** 2) + 0.006

    def punto(phi_g, z, r):
        a = math.radians(phi_g)
        return Vector((r * math.sin(a), CRANEO_C.y - r * math.cos(a), z))

    ruta = [punto(a, LAUREL_Z, rz) for a in range(LAUREL_HUECO, 360 - LAUREL_HUECO + 1, 18)]
    kit.tube("laurel_aro", ruta, [0.0065] * len(ruta), oro, sides=3, parent=cabeza)

    verts, caras = [], []
    L, W, G = 0.056, 0.022, 0.005
    for s in (1, -1):
        for k in range(LAUREL_HOJAS):
            phi = s * (LAUREL_HUECO + 4 + (176 - LAUREL_HUECO) * k / (LAUREL_HOJAS - 1))
            arriba = 1 if k % 2 == 0 else -1
            z = LAUREL_Z + 0.014 * arriba
            r = math.sqrt(max(CRANEO_R ** 2 - (z - CRANEO_C.z) ** 2, 0.01)) + 0.012
            c = punto(phi, z, r)
            n = (c - CRANEO_C).normalized()
            a = math.radians(phi)
            t = Vector((math.cos(a), math.sin(a), 0)) * (-s)  # tangente hacia el frente
            t = (t - n * t.dot(n)).normalized()
            sube = n.cross(t)
            if sube.z < 0:
                sube = -sube
            inc = math.radians(28) * arriba
            t = (t * math.cos(inc) + sube * math.sin(inc)).normalized()
            w = n.cross(t).normalized()
            base = len(verts)
            for capa_n in (G / 2, -G / 2):
                o = n * capa_n
                verts += [c + t * L / 2 + o, c + w * W / 2 + o, c - t * L / 2 + o, c - w * W / 2 + o]
            caras += [[base, base + 1, base + 2, base + 3], [base + 7, base + 6, base + 5, base + 4]]
            for i in range(4):
                j = (i + 1) % 4
                caras.append([base + i, base + 4 + i, base + 4 + j, base + j])
    _malla("laurel_hojas", verts, caras, oro, cabeza)


def _charretera(hombro, s, oro):
    """Charretera sobre la hombrera (s = -1 derecha, +1 izquierda): placa ovalada algo inclinada hacia fuera y una
    fila de flecos que cuelga por fuera y por detrás. Cuelga de un pivote fijo dentro del hombro."""
    lado = "R" if s < 0 else "L"
    # Bien hacia fuera: la cabeza (0,25 m de radio) tapa los hombros desde arriba; así asoman y ensanchan la silueta
    piv = kit.empty(f"charretera_{lado}", loc=(CHARRETERA_X * s, 0.0, 0.066), rot=(0, CHARRETERA_INC * s, 0),
                    parent=hombro)
    kit.cylinder(f"charretera_placa_{lado}", CHARRETERA_RY, CHARRETERA_RY, 0.014, oro, segments=8, face_front=False,
                 scale=(CHARRETERA_RX / CHARRETERA_RY, 1.0, 1.0), parent=piv)
    kit.cylinder(f"charretera_boton_{lado}", 0.02, 0.016, 0.012, oro, segments=6, face_front=False,
                 loc=(0, 0, 0.012), parent=piv)
    for k in range(CHARRETERA_FLECOS):
        th = math.radians(-45 + 155 * k / (CHARRETERA_FLECOS - 1))  # de fuera-delante a detrás
        x, y = s * (CHARRETERA_RX - 0.008) * math.cos(th), (CHARRETERA_RY - 0.008) * math.sin(th)
        kit.cylinder(f"charretera_fleco_{lado}_{k}", 0.007, 0.007, CHARRETERA_FLECO, oro, segments=4,
                     face_front=False, loc=(x, y, -CHARRETERA_FLECO / 2 - 0.005), parent=piv)


def _uniforme(torso, oro, granate):
    """Banda cruzada, medallas, broche, cordón de honor y borlas (marco del torso; coraza de 0,30 × 0,22 × 0,22 con
    el centro a 0,11 y el peto delante, a y = -0,126)."""
    # Banda del hombro derecho (-X) a la cadera izquierda (+X), por delante, en tres tramos: sobre el peto (que
    # sobresale hasta y = -0,126) y, a los lados, pegada al ribete y a la coraza (y = -0,118 / -0,11). Gruesa hacia
    # Fina (BANDA_GROSOR): el pomo de la espada se apoya en el costado del pecho (atacar_3, lanzar) y una banda
    # gruesa hacia dentro lo atravesaba.
    a, b = Vector((-0.13, 0, 0.20)), Vector((0.12, 0, 0.03))  # del hombro derecho a la cadera izquierda
    d = b - a
    ang = math.degrees(math.atan2(-d.z, d.x))
    for nombre, x0, x1, frente in (("banda", -0.088, 0.088, -0.131), ("banda_der", -0.13, -0.088, -0.122),
                                   ("banda_izq", 0.088, 0.12, -0.122)):
        p0, p1 = a + d * ((x0 - a.x) / d.x), a + d * ((x1 - a.x) / d.x)
        m = (p0 + p1) / 2
        kit.box(nombre, ((p1 - p0).length + 0.004, BANDA_GROSOR, 0.05), granate,
                loc=(m.x, frente + BANDA_GROSOR / 2, m.z), rot=(0, ang, 0), parent=torso)
    # Medallas en el lado izquierdo del pecho: disco de oro con su cinta granate encima
    for i, x in enumerate((0.032, 0.064, 0.096)):
        kit.box(f"medalla_cinta_{i}", (0.02, 0.006, 0.026), granate, loc=(x, -0.133, 0.172), parent=torso)
        kit.cylinder(f"medalla_{i}", 0.0125, 0.0125, 0.006, oro, segments=6, face_front=False,
                     loc=(x, -0.137, 0.148), rot=(90, 0, 0), parent=torso)
    # Broches: sujetan la banda en el hombro derecho y hacen pareja en el izquierdo. Del izquierdo cuelga el cordón,
    # bajo las medallas (en el lado derecho lo atravesaba el pomo de la espada en saltar, lanzar y rodar)
    for s in (-1, 1):
        kit.cylinder(f"broche_{s}", 0.022, 0.022, 0.008, oro, segments=6, face_front=False,
                     loc=(0.105 * s, -0.135, 0.19), rot=(90, 0, 0), parent=torso)
        kit.sphere(f"broche_gema_{s}", 0.009, granate, u=5, v=3, loc=(0.105 * s, -0.141, 0.19), parent=torso)
    ruta = kit.suavizar([(0.105, -0.133, 0.18), (0.127, -0.131, 0.14), (0.116, -0.131, 0.106),
                         (0.078, -0.131, 0.094), (0.042, -0.131, 0.104), (0.026, -0.132, 0.128)], 2)
    kit.tube("cordon", ruta, [0.0045] * len(ruta), oro, sides=4, parent=torso)  # pegado: el escudo cae sobre él
    # Borlas colgando del cinturón, en los costados delanteros
    for s in (-1, 1):
        x, y = 0.12 * s, -0.132
        kit.cylinder(f"borla_cuerda_{s}", 0.004, 0.004, 0.025, oro, segments=4, face_front=False,
                     loc=(x, y, -0.03), parent=torso)
        kit.sphere(f"borla_nudo_{s}", 0.011, oro, u=5, v=3, loc=(x, y, -0.045), parent=torso)
        kit.cylinder(f"borla_{s}", 0.02, 0.008, 0.04, oro, segments=6, face_front=False,
                     loc=(x, y, -0.072), parent=torso)


def _escudo(mano_l, oro, granate, negro):
    """Campo granate y torre almenada de oro (en vez de la estrella)."""
    bpy.data.objects["escudo_campo"].data.materials[0] = granate
    _borrar(["escudo_estrella"])
    x0, y0, z0 = ESCUDO_LOC
    E = 1.25
    piezas = {
        "torre_cuerpo": [(-0.055, -0.11), (0.055, -0.11), (0.055, 0.05), (-0.055, 0.05)],
        "torre_adarve": [(-0.075, 0.05), (0.075, 0.05), (0.075, 0.08), (-0.075, 0.08)],
    }
    for k, x in enumerate((-0.058, 0.0, 0.058)):
        piezas[f"torre_almena_{k}"] = [(x - 0.017, 0.08), (x + 0.017, 0.08), (x + 0.017, 0.115), (x - 0.017, 0.115)]
    for nombre, pts in piezas.items():
        kit.prism(f"escudo_{nombre}", [(px * E, pz * E) for px, pz in pts], 0.01, oro,
                  loc=(x0, y0, z0), parent=mano_l)
    puerta = [(-0.022, -0.11), (0.022, -0.11), (0.022, -0.05), (0.0, -0.03), (-0.022, -0.05)]
    kit.prism("escudo_torre_puerta", [(px * E, pz * E) for px, pz in puerta], 0.004, negro,
              loc=(x0, y0 - 0.006, z0), parent=mano_l)
    ventana = [(-0.009, 0.0), (0.009, 0.0), (0.009, 0.028), (0.0, 0.036), (-0.009, 0.028)]
    kit.prism("escudo_torre_ventana", [(px * E, pz * E) for px, pz in ventana], 0.004, negro,
              loc=(x0, y0 - 0.006, z0), parent=mano_l)


def construir():
    """Construye el capitán en una escena vacía y devuelve pivotes y esqueletos por nombre."""
    detalle = caballero_v3.DETALLE
    caballero_v3.DETALLE = DETALLE_CUERPO  # el cuerpo del caballero con menos lados que él: el capitán es «realeza» (16.000)
    try:
        caballero_v3.construir()
    finally:
        caballero_v3.DETALLE = detalle
    O = bpy.data.objects
    O["Caballero"].name = RAIZ
    oro = kit.material("oro", "#C8962E", rough=0.35, metal=0.55)
    negro = kit.material("rendija", "#0E0F11", rough=1.0)
    ocre = kit.material("capitan_ocre", OCRE_HEX, rough=0.85)
    ocre_osc = kit.material("capitan_ocre_oscuro", OCRE_OSC_HEX, rough=0.9)
    granate = kit.material("capitan_granate", GRANATE_HEX, rough=0.85)

    _capa(O["capa"], ocre, granate)
    _borrar(["porta_penacho", "penacho", "mechon_-1", "mechon_1", "rig_penacho"])
    caballero_v3.penacho(O["cabeza"], ocre, ocre_osc, grosor=PLUMA_GROSOR, largo=PLUMA_LARGO,
                         mechones=PLUMA_MECHONES, lados_mechon=4)
    _laurel(O["cabeza"], oro)
    _charretera(O["hombro_R"], -1, oro)
    _charretera(O["hombro_L"], 1, oro)
    _uniforme(O["torso"], oro, granate)
    _escudo(O["mano_L"], oro, granate, negro)

    bpy.context.view_layer.update()
    return {n: O[n] for n in PIVOTES + RIGS}


# Piezas nuevas (para comprobar_choques.py): las que no tiene el caballero
def piezas_nuevas():
    pref = ("laurel_", "charretera_", "banda", "medalla", "broche", "cordon", "borla")
    return [o for o in bpy.data.objects if o.type == "MESH" and o.name.startswith(pref)]


if __name__ == "__main__":
    piv = construir()
    root = piv[RAIZ]
    print("TRIANGULOS", kit.tri_count(root))
    PREVIEWS.mkdir(parents=True, exist_ok=True)
    SUELO = kit.material("suelo", "#5E6857", rough=0.95)
    sin_comparar = "solo" in sys.argv
    kit.cylinder("suelo", 0.9, 0.9, 0.04, SUELO, segments=16, face_front=False, loc=(0, 0, -0.02))
    kit.setup_preview(res=640, samples=24, sun=3.8, ambient=1.0)
    for nombre, az, el, ortho in [("capitan_frente", 280, 14, 2.0), ("capitan_juego", 225, 35, 2.1),
                                  ("capitan_espalda", 100, 20, 2.0), ("capitan_cerca", 250, 22, 1.25)]:
        objetivo = (-0.05, 0, 0.62) if nombre == "capitan_cerca" else (-0.15, 0, 0.45)
        cam = kit.camera(f"cam_{nombre}", az, el, target=objetivo, ortho=ortho)
        kit.render(cam, str(PREVIEWS / f"{nombre}.png"))
    if not sin_comparar:
        # Comparativa: el caballero (su .glb estático) a la derecha del capitán, en la vista de juego
        antes = set(bpy.data.objects)
        bpy.ops.import_scene.gltf(filepath=str(PROYECTO / "arte" / "exportados" / "caballero" / "caballero_v3.glb"))
        nuevos = [o for o in bpy.data.objects if o not in antes]
        for o in nuevos:
            if o.parent is None:
                o.location.x += 1.25
                o.location.y -= 1.25
        kit.cylinder("suelo2", 0.9, 0.9, 0.04, SUELO, segments=16, face_front=False, loc=(1.25, -1.25, -0.02))
        cam = kit.camera("cam_comparativa", 225, 35, target=(0.45, -0.62, 0.45), ortho=3.2)
        bpy.context.scene.render.resolution_x = 960
        kit.render(cam, str(PREVIEWS / "comparativa_caballero.png"))
    print("RENDER OK")
