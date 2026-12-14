"""Boceto del lenguaje visual drazgo (tarea kit-drazgo): muro, columna (tres capiteles) y arco, con el caballero
al lado para la escala y un trozo de muro humano para comparar. Es una propuesta para que Álvaro dé el visto bueno:
NO es el kit (ese irá en arte/escenario/drazgo/).

    blender --background --python juego/tasks/kit-drazgo/recursos/boceto/boceto_v1.py
"""
import math
import random
import sys
from pathlib import Path

AQUI = Path(__file__).resolve().parent
PROYECTO = AQUI.parents[4]
sys.path.insert(0, str(PROYECTO / "arte" / "kit"))

import bmesh  # noqa: E402
import bpy  # noqa: E402
import numpy as np  # noqa: E402
from mathutils import Vector  # noqa: E402

import kit  # noqa: E402

M = {}
RNG = random.Random(7)


def materiales():
    M.clear()
    for n, c in (("verde", "#68715A"), ("verde_osc", "#555E4B"), ("ocre", "#8C7750"), ("ocre_claro", "#A8935F"),
                 ("junta", "#2B2F25"), ("humana", "#6E665C"), ("humana_cl", "#857C6F"), ("suelo", "#4C513F")):
        M[n] = kit.material("drazgo_" + n, c, rough=0.95)


def piedra():
    """Tono de un sillar: casi todos verdosos, alguno ocre."""
    return M[RNG.choice(("verde", "verde", "verde_osc", "ocre"))]


def sillar(tam, centro, mat=None, bisel=0.07, tosco=0.012, **kw):
    """Bloque con bisel de una sola cara (arista viva) y los vértices un poco movidos: piedra tallada, no caja."""
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.scale(bm, vec=Vector(tam), verts=bm.verts)
    for v in bm.verts:
        v.co += Vector([RNG.uniform(-tosco, tosco) for _ in range(3)])
    bmesh.ops.bevel(bm, geom=list(bm.edges), offset=min(bisel, min(tam) * 0.3), segments=1, affect="EDGES",
                    clamp_overlap=True)
    return kit._obj("sillar", bm, mat or piedra(), loc=centro, **kw)


def llama(centro, alto, grosor=0.07):
    """La llama de Elanda (tres lenguas), mirando a -Y. La misma silueta que en el peto y el pedestal de la estatua."""
    lengua = [(-0.14, 0.0), (0.14, 0.0), (0.3, 0.22), (0.22, 0.5), (0.0, 1.0), (-0.22, 0.5), (-0.3, 0.22)]
    for dx, e, giro in ((0, 1.0, 0), (-0.27, 0.62, -22), (0.27, 0.62, 22)):
        kit.prism("llama", [(x * alto * e, z * alto * e) for x, z in lengua], grosor * (1 if dx == 0 else 0.7),
                  M["ocre_claro"], loc=Vector(centro) + Vector((dx * alto, 0, 0)), rot=(0, giro, 0))


# --- Muro ------------------------------------------------------------------------------------------------------------
def muro(x0, largo, alto, y=0.0, fondo=1.0, con_llama=None):
    """Muro de x0 a x0 + largo: zócalo saliente, hiladas enormes y albardilla."""
    zocalo, alba = 0.25, 0.3
    hiladas = 2 if alto > 1.5 else 1
    h = (alto - zocalo - alba) / hiladas
    sillar((largo - 0.06, fondo - 0.2, alto - 0.1), (x0 + largo / 2, y, alto / 2 - 0.05), M["junta"], bisel=0.01, tosco=0)
    for nombre, z, hh, saliente, mat in ([("zocalo", 0, zocalo, 0.12, M["verde_osc"])]
                                         + [("hilada", zocalo + i * h, h, 0.0, None) for i in range(hiladas)]
                                         + [("alba", alto - alba, alba, 0.14, M["ocre"])]):
        x, i = x0, 0
        fila = round((z - zocalo) / h) if h > 0 else 0
        while x < x0 + largo - 0.01:
            a = RNG.uniform(1.5, 2.1) if nombre != "hilada" else (0.9 if (i == 0 and fila % 2) else RNG.uniform(1.4, 2.0))
            if x0 + largo - (x + a) < 0.7:
                a = x0 + largo - x
            sillar((a - 0.03, fondo + 2 * saliente, hh - 0.025), (x + a / 2, y, z + hh / 2), mat)
            x, i = x + a, i + 1
    if con_llama is not None:
        llama((x0 + con_llama, y - fondo / 2 - 0.02, zocalo + h * (hiladas - 1) + 0.15), h * 0.72)


# --- Columna ----------------------------------------------------------------------------------------------------------
def fuste(x, y, z0, z1, r0, r1, estrias=12, fondo=0.075):
    """Fuste estriado con éntasis: cada estría es un canal ancho entre dos filos."""
    perfil = ((0.0, 0.0), (0.09, 0.0), (0.24, 0.62), (0.5, 1.0), (0.76, 0.62), (0.91, 0.0))  # (fracción, hondo)
    bm = bmesh.new()
    aros = []
    for k in range(9):
        t = k / 8
        r = r0 + (r1 - r0) * t + 0.025 * math.sin(math.pi * t)
        aro = []
        for e in range(estrias):
            for f, d in perfil:
                a = math.tau * (e + f) / estrias
                rr = r - fondo * d
                aro.append(bm.verts.new((rr * math.cos(a), rr * math.sin(a), z0 + (z1 - z0) * t)))
        aros.append(aro)
    n = len(aros[0])
    for i in range(len(aros) - 1):
        for s in range(n):
            bm.faces.new([aros[i][s], aros[i][(s + 1) % n], aros[i + 1][(s + 1) % n], aros[i + 1][s]])
    bm.faces.new(list(reversed(aros[0])))
    bm.faces.new(aros[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return kit._obj("fuste", bm, M["verde"], loc=(x, y, 0))


def cuerno(pts, r0, mat):
    pts = kit.suavizar(pts, 2)
    n = len(pts)
    radios = [r0 * (1 - 0.93 * (i / (n - 1)) ** 1.4) for i in range(n)]
    return kit.tube("cuerno", pts, radios, mat, sides=6, estable=True)


def columna(x, y, capitel="A"):
    sillar((1.3, 1.3, 0.3), (x, y, 0.15), M["verde_osc"])
    kit.cylinder("basa", 0.62, 0.52, 0.22, M["ocre"], segments=12, loc=(x, y, 0.41))
    fuste(x, y, 0.5, 2.5, 0.52, 0.42)
    kit.cylinder("collarino", 0.5, 0.5, 0.12, M["ocre"], segments=12, loc=(x, y, 2.55))
    kit.cylinder("equino", 0.44, 0.64, 0.28, M["verde_osc"], segments=12, loc=(x, y, 2.74))
    sillar((1.25, 1.25, 0.34), (x, y, 3.05), M["ocre"])
    P = lambda dx, dy, z: Vector((x + dx, y + dy, z))
    for s in (-1, 1):
        if capitel == "A":  # de carnero: nacen arriba, caen por el costado y se enroscan hacia delante
            cuerno([P(s * 0.35, 0, 3.15), P(s * 0.78, 0, 3.28), P(s * 1.02, 0, 3.0), P(s * 0.98, 0, 2.62),
                    P(s * 0.76, -0.06, 2.46), P(s * 0.62, -0.14, 2.66), P(s * 0.74, -0.2, 2.82)], 0.2, M["ocre_claro"])
        elif capitel == "B":  # de toro: salen de los costados y suben abiertos
            cuerno([P(s * 0.45, 0, 2.98), P(s * 0.95, -0.02, 2.95), P(s * 1.25, -0.06, 3.2), P(s * 1.3, -0.1, 3.6),
                    P(s * 1.18, -0.12, 3.95)], 0.2, M["ocre_claro"])
        else:  # corona: cuatro cuernos cortos en las esquinas
            for t in (-1, 1):
                cuerno([P(s * 0.45, t * 0.45, 3.1), P(s * 0.72, t * 0.72, 3.18), P(s * 0.86, t * 0.86, 3.42),
                        P(s * 0.82, t * 0.82, 3.7)], 0.15, M["ocre_claro"])


# --- Arco ---------------------------------------------------------------------------------------------------------------
def dovela(contorno, fondo, x0, y, mat, bisel=0.06):
    """Prisma de un contorno (x, z) con los cantos biselados."""
    bm = bmesh.new()
    delante = [bm.verts.new((x, -fondo / 2, z)) for x, z in contorno]
    detras = [bm.verts.new((x, fondo / 2, z)) for x, z in contorno]
    bm.faces.new(delante)
    bm.faces.new(list(reversed(detras)))
    n = len(contorno)
    for i in range(n):
        bm.faces.new([delante[i], delante[(i + 1) % n], detras[(i + 1) % n], detras[i]])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bmesh.ops.bevel(bm, geom=list(bm.edges), offset=bisel, segments=1, affect="EDGES", clamp_overlap=True)
    return kit._obj("dovela", bm, mat, loc=(x0, y, 0))


def arco(x0, y=0.0):
    """Arco apuntado ciclópeo: luz de 4 m, arranque a 1,6 m, vértice a unos 4,8 m. Fondo 1,3 m (más que el muro)."""
    luz, arranque, radio, canto, fondo = 2.0, 1.6, 3.6, 0.8, 1.3
    cx = radio - luz  # centro del lado izquierdo, a la derecha del eje
    for s in (-1, 1):
        sillar((1.25, fondo + 0.3, 0.3), (x0 + s * (luz + 0.55), y, 0.15), M["verde_osc"])
        sillar((1.0, fondo, 0.72), (x0 + s * (luz + 0.5), y, 0.66), M["verde"])
        sillar((1.0, fondo, 0.42), (x0 + s * (luz + 0.5), y, 1.23), M["verde_osc"])
        sillar((1.2, fondo + 0.2, 0.18), (x0 + s * (luz + 0.5), y, 1.53), M["ocre"])  # imposta
    fin = math.degrees(math.acos(-cx / radio))  # ángulo del vértice (> 90)
    clave = fin + 11  # las dovelas llegan hasta aquí; el resto es la clave
    n = 4

    def pto(a, r, s):
        return (-s * (cx + r * math.cos(math.radians(a))), arranque + r * math.sin(math.radians(a)))

    for s in (1, -1):  # 1: lado izquierdo; -1: el derecho, en espejo
        for i in range(n):
            a0, a1 = 180 - (180 - clave) * i / n, 180 - (180 - clave) * (i + 1) / n
            am = (a0 + a1) / 2
            cont = [pto(a0 - 0.35, radio, s), pto(am, radio, s), pto(a1 + 0.35, radio, s),
                    pto(a1 + 0.35, radio + canto, s), pto(am, radio + canto, s), pto(a0 - 0.35, radio + canto, s)]
            dovela(cont, fondo - 0.02 * (i % 2), x0, y, M["ocre"] if i % 2 else M["verde"])
    am = (clave + fin) / 2
    cont = [pto(clave - 0.35, radio, 1), pto(am, radio, 1), pto(fin, radio, 1), pto(am, radio, -1),
            pto(clave - 0.35, radio, -1), pto(clave - 0.35, radio + canto + 0.2, -1),
            (0.0, arranque + math.sqrt((radio + canto + 0.2) ** 2 - cx ** 2) + 0.15),
            pto(clave - 0.35, radio + canto + 0.2, 1)]
    dovela(cont, fondo + 0.16, x0, y, M["verde_osc"], bisel=0.08)
    vertice = arranque + radio * math.sin(math.radians(fin))
    llama((x0, y - fondo / 2 - 0.12, vertice + 0.22), 0.72, 0.09)


# --- Contexto ------------------------------------------------------------------------------------------------------------
def suelo(x0, x1, y0, y1):
    """Losas de 2 × 2 m, para asentar las piezas."""
    x = x0
    while x < x1:
        y = y0
        while y < y1:
            sillar((1.97, 1.97, 0.2), (x + 1, y + 1, -0.1 - RNG.uniform(0, 0.015)), M["suelo"], bisel=0.04)
            y += 2
        x += 2


def muro_humano(x0, y):
    """El muro humano del vado (sillares pequeños, gris pardo), solo para comparar."""
    alto_h = 0.25
    for f in range(4):
        x = x0 - (0.25 if f % 2 else 0)
        while x < x0 + 2.2:
            a = max(x, x0)
            b = min(x + 0.55, x0 + 2.2)
            if b - a > 0.08:
                sillar((b - a - 0.015, 0.4, alto_h - 0.015), (a + (b - a) / 2, y, f * alto_h + alto_h / 2),
                       M["humana_cl" if f == 3 else "humana"], bisel=0.015, tosco=0.004)
            x += 0.55


def caballero(x, y, giro=0.0):
    antes = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=str(PROYECTO / "arte" / "exportados" / "caballero" / "caballero_v3.glb"))
    for o in set(bpy.data.objects) - antes:
        if o.parent is None:
            o.location = (x, y, 0)
            o.rotation_mode = "XYZ"
            o.rotation_euler = (0, 0, math.radians(giro))


def texto(t, pos, tam=0.55):
    cu = bpy.data.curves.new(t, "FONT")
    cu.body, cu.size, cu.align_x = t, tam, "CENTER"
    m = kit.material("rotulo", "#F2E9D0", rough=1.0, emit=1.0)
    cu.materials.append(m)
    ob = bpy.data.objects.new(t, cu)
    bpy.context.scene.collection.objects.link(ob)
    ob.location = pos
    ob.rotation_euler = (math.radians(90), 0, 0)
    return ob


# --- Vistas ----------------------------------------------------------------------------------------------------------
def luz(noche):
    """Luz neutra de taller, o una aproximación de la noche del tramo 2 (luna azul y ambiente frío)."""
    sol = bpy.data.objects["Sol"].data
    fondo = next(n for n in bpy.context.scene.world.node_tree.nodes if n.type == "BACKGROUND")
    sol.color = (0.50, 0.62, 1.0) if noche else (1.0, 0.93, 0.82)
    sol.energy = 2.2 if noche else 4.2
    fondo.inputs["Color"].default_value = (0.10, 0.14, 0.30, 1.0) if noche else (0.42, 0.48, 0.60, 1.0)
    fondo.inputs["Strength"].default_value = 0.8 if noche else 1.0


def foto(nombre, az, el, centro, orto, ancho, alto):
    sc = bpy.context.scene
    sc.render.resolution_x, sc.render.resolution_y = ancho, alto
    kit.render(kit.camera("cam_" + nombre, az, el, centro, dist=40, ortho=orto), str(AQUI / (nombre + ".png")))
    return AQUI / (nombre + ".png")


def componer(filas, salida, ancho=2000):
    """Apila filas de imágenes (misma altura en cada fila) sobre un fondo oscuro."""
    bandas = []
    for fila in filas:
        arrs = []
        for p in fila:
            img = bpy.data.images.load(str(p), check_existing=False)
            w, h = img.size
            a = np.array(img.pixels[:], dtype=np.float32).reshape(h, w, 4)
            fondo = np.array([0.085, 0.09, 0.105], dtype=np.float32)
            a[..., :3] = a[..., :3] * a[..., 3:] + fondo * (1 - a[..., 3:])
            a[..., 3] = 1
            arrs.append(a)
        banda = np.concatenate(arrs, axis=1)
        resto = ancho - banda.shape[1]
        if resto > 0:
            relleno = np.tile(np.array([0.085, 0.09, 0.105, 1], dtype=np.float32), (banda.shape[0], resto, 1))
            banda = np.concatenate([banda, relleno], axis=1)
        bandas.append(banda)
    todo = np.concatenate(list(reversed(bandas)), axis=0)  # las imágenes de Blender empiezan por abajo
    out = bpy.data.images.new("hoja", todo.shape[1], todo.shape[0], alpha=True)
    out.pixels = todo.ravel()
    out.filepath_raw, out.file_format = str(salida), "PNG"
    out.save()


def montar():
    """Conjunto: arco con muro alto a un lado y bajo al otro; tres columnas delante; el muro humano para comparar."""
    suelo(-10, 10, -7, 1)
    arco(0.0)
    muro(-8.6, 5.0, 2.5, con_llama=3.0)
    muro(3.6, 5.0, 1.0)
    columna(-6.0, -3.6, "A")
    columna(5.4, -3.6, "B")
    columna(8.4, -1.9, "C")
    muro_humano(-1.0, -6.2)
    caballero(0.4, -1.2, 25)
    caballero(-3.9, -3.4, 0)


def main():
    kit.reset()
    materiales()
    kit.setup_preview(res=800, samples=24, sun=4.2, ambient=1.0)
    montar()

    juego = [foto("juego_neutra", 315, 35.264, (0, -2.2, 1.7), 18.5, 2000, 1180)]
    luz(True)
    juego_noche = [foto("juego_noche", 315, 35.264, (0, -2.2, 1.7), 18.5, 2000, 1180)]
    luz(False)
    for o in bpy.context.scene.objects:  # la vista de frente, solo muro y arco
        medio = sum((o.matrix_world @ Vector(c) for c in o.bound_box), Vector()) / 8  # los cuernos tienen el origen en 0
        o.hide_render = o.type not in ("CAMERA", "LIGHT") and medio.y < -1.8
    frente = [foto("frente", 270, 4, (0, 0, 2.6), 18.0, 2000, 760)]

    # Detalle de los tres capiteles, con su letra.
    kit.reset()
    materiales()
    kit.setup_preview(res=800, samples=24, sun=4.2, ambient=1.0)
    for x, c, nombre in ((-3.4, "A", "A · carnero"), (0.0, "B", "B · toro"), (3.4, "C", "C · corona")):
        columna(x, 0, c)
        texto(nombre, (x, -1.2, -0.75), 0.42)
    capiteles = [foto("capiteles", 270, 14, (0, 0, 1.75), 10.6, 2000, 1120)]

    componer([juego, juego_noche, frente, capiteles], AQUI.parent / "boceto_hoja.png")
    print("TRIS", sum(len(p.vertices) - 2 for o in bpy.context.scene.objects if o.type == "MESH" for p in o.data.polygons))
    print("RENDER OK")


if __name__ == "__main__":
    main()
