"""Kit de modelado por código: piezas low-poly, paleta, cámaras y render.

Es la semilla de la "biblioteca de assets como código": cada modelo del juego
se construye combinando estas funciones, y todo vive en git.
"""
import math

import bmesh
import bpy
from mathutils import Matrix, Vector


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    _MATS.clear()
    return bpy.context.scene


def srgb(hexstr):
    h = hexstr.lstrip("#")
    out = []
    for i in (0, 2, 4):
        c = int(h[i:i + 2], 16) / 255
        out.append(c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4)
    return tuple(out)


def _principled(node_tree):
    bsdf = next((n for n in node_tree.nodes if n.type == "BSDF_PRINCIPLED"), None)
    if bsdf is None:
        node_tree.nodes.clear()
        out = node_tree.nodes.new("ShaderNodeOutputMaterial")
        bsdf = node_tree.nodes.new("ShaderNodeBsdfPrincipled")
        node_tree.links.new(bsdf.outputs["BSDF"], out.inputs["Surface"])
    return bsdf


_MATS = {}


def material(name, hexcolor, rough=0.75, metal=0.0, emit=0.0):
    """emit > 0: el material brilla con su propio color (ojos de no muertos, runas...)."""
    if name in _MATS:
        return _MATS[name]
    m = bpy.data.materials.new(name)
    try:
        m.use_nodes = True
    except Exception:
        pass
    bsdf = _principled(m.node_tree)
    bsdf.inputs["Base Color"].default_value = (*srgb(hexcolor), 1.0)
    bsdf.inputs["Roughness"].default_value = rough
    bsdf.inputs["Metallic"].default_value = metal
    if emit > 0:
        bsdf.inputs["Emission Color"].default_value = (*srgb(hexcolor), 1.0)
        bsdf.inputs["Emission Strength"].default_value = emit
    m.diffuse_color = (*srgb(hexcolor), 1.0)
    _MATS[name] = m
    return m


# --- Suavizado (v2, diciembre 2026) ---------------------------------------------------------------
# Antes todo era sombreado plano y con pocos lados: se veía anguloso. Ahora:
#  - las primitivas curvas (cilindros, esferas, tubos) grandes llevan DETALLE veces más lados; las diminutas
#    (remaches, pomos) se quedan como estaban: ahí no se nota y cuestan muchos triángulos;
#  - el sombreado es suave, salvo en las aristas más vivas que ARISTA_VIVA grados, que se quedan marcadas
#    (el canto de una caja o la tapa de un cilindro siguen nítidos; la superficie de una esfera, no).
DETALLE = 2.0
ARISTA_VIVA = 40.0


def lados(n, radio=1.0, minimo=3):
    """Lados reales de una primitiva curva pedida con «n» lados: ×1 hasta 2 cm de radio, ×DETALLE desde 10 cm."""
    f = 1.0 + (DETALLE - 1.0) * min(max((radio - 0.02) / 0.08, 0.0), 1.0)
    return max(minimo, int(round(n * f)))


def _suavizar_sombreado(bm):
    lim = math.radians(ARISTA_VIVA)
    for f in bm.faces:
        f.smooth = True
    for e in bm.edges:
        e.smooth = e.is_manifold and e.calc_face_angle(math.pi) <= lim


def _obj(name, bm, mat, loc=(0, 0, 0), rot=(0, 0, 0), scale=(1, 1, 1), parent=None):
    me = bpy.data.meshes.new(name)
    bm.normal_update()
    _suavizar_sombreado(bm)
    bm.to_mesh(me)
    bm.free()
    me.materials.append(mat)
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    ob.location = loc
    ob.rotation_euler = [math.radians(a) for a in rot]
    ob.scale = scale
    if parent is not None:
        ob.parent = parent
    return ob


def empty(name, loc=(0, 0, 0), rot=(0, 0, 0), parent=None):
    ob = bpy.data.objects.new(name, None)
    bpy.context.scene.collection.objects.link(ob)
    ob.location = loc
    ob.rotation_euler = [math.radians(a) for a in rot]
    if parent is not None:
        ob.parent = parent
    return ob


def box(name, size, mat, bevel=0.0, **kw):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.scale(bm, vec=Vector(size), verts=bm.verts)
    if bevel > 0:
        bmesh.ops.bevel(bm, geom=list(bm.edges), offset=bevel, segments=2,
                        affect="EDGES", clamp_overlap=True)
    return _obj(name, bm, mat, **kw)


def cylinder(name, r1, r2, depth, mat, segments=8, face_front=True, **kw):
    """Cilindro/cono low-poly. face_front deja una cara plana mirando a -Y (el frente)."""
    segments = lados(segments, max(r1, r2))
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=segments,
                          radius1=r1, radius2=r2, depth=depth)
    if face_front:
        v = max(bm.verts, key=lambda vv: vv.co.x ** 2 + vv.co.y ** 2).co
        a0 = math.degrees(math.atan2(v.y, v.x))
        step = 360 / segments
        delta = (270 + step / 2 - a0) % step
        bmesh.ops.rotate(bm, verts=bm.verts, cent=(0, 0, 0),
                         matrix=Matrix.Rotation(math.radians(delta), 3, "Z"))
    return _obj(name, bm, mat, **kw)


def sphere(name, r, mat, u=8, v=6, **kw):
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=lados(u, r), v_segments=lados(v, r), radius=r)
    return _obj(name, bm, mat, **kw)


def prism(name, pts, thickness, mat, **kw):
    """Extruye un contorno 2D convexo (x, z) a lo largo de Y. Útil para hojas, escudos, placas."""
    bm = bmesh.new()
    t = thickness / 2
    front = [bm.verts.new((x, -t, z)) for x, z in pts]
    back = [bm.verts.new((x, t, z)) for x, z in pts]
    bm.faces.new(front)
    bm.faces.new(list(reversed(back)))
    n = len(pts)
    for i in range(n):
        j = (i + 1) % n
        bm.faces.new([front[i], front[j], back[j], back[i]])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return _obj(name, bm, mat, **kw)


def beak_row(z, r, beak, span_deg, n=3, center_deg=0.0):
    """Fila de puntos de una banda curva alrededor del eje Z.

    center_deg=0 es el frente (-Y). `beak` adelanta el punto central:
    con beak > 0 la sección forma un pico (visera); con 0 sigue el círculo (capa).
    """
    pts = []
    for k in range(-n, n + 1):
        phi = math.radians(center_deg + span_deg * k / n)
        rr = r + beak * (1 - abs(k) / n)
        pts.append((rr * math.sin(phi), -rr * math.cos(phi), z))
    return pts


def band(name, rows, thickness, mat, **kw):
    """Placa curva con grosor a partir de filas de puntos exteriores (de abajo arriba)."""
    bm = bmesh.new()

    def inward(p):
        v = Vector((p[0], p[1], 0.0))
        if v.length < 1e-6:
            return Vector(p)
        return Vector(p) - v.normalized() * thickness

    outer = [[bm.verts.new(p) for p in row] for row in rows]
    inner = [[bm.verts.new(inward(p)) for p in row] for row in rows]
    R, C = len(rows), len(rows[0])
    for r in range(R - 1):
        for c in range(C - 1):
            bm.faces.new([outer[r][c], outer[r][c + 1], outer[r + 1][c + 1], outer[r + 1][c]])
            bm.faces.new([inner[r][c], inner[r + 1][c], inner[r + 1][c + 1], inner[r][c + 1]])
    for c in range(C - 1):
        bm.faces.new([outer[0][c], inner[0][c], inner[0][c + 1], outer[0][c + 1]])
        bm.faces.new([outer[-1][c], outer[-1][c + 1], inner[-1][c + 1], inner[-1][c]])
    for r in range(R - 1):
        bm.faces.new([outer[r][0], outer[r + 1][0], inner[r + 1][0], inner[r][0]])
        bm.faces.new([outer[r][-1], inner[r][-1], inner[r + 1][-1], outer[r + 1][-1]])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bmesh.ops.triangulate(bm, faces=bm.faces)
    return _obj(name, bm, mat, **kw)


def anillo(name, aros, grosor, mat, radial=False, **kw):
    """Placa en anillo cerrado (alas de sombrero, faldones) a partir de aros de puntos, del interior al exterior.

    Todos los aros tienen el mismo número de puntos y dan la vuelta completa (el último enlaza con el primero).
    El grosor se da hacia abajo (-Z), o hacia el eje Z si radial=True (faldones verticales). Vértices: aro r, punto c, cara de arriba y luego la de abajo
    (índice = (r * n + c) * 2 + abajo): sirve para calcular pesos de piel.
    """
    bm = bmesh.new()
    R, n = len(aros), len(aros[0])
    def dentro(p):
        if not radial:
            return (p[0], p[1], p[2] - grosor)
        r = max(math.hypot(p[0], p[1]), 1e-6)
        return (p[0] * (1 - grosor / r), p[1] * (1 - grosor / r), p[2])
    v = [[(bm.verts.new(p), bm.verts.new(dentro(p))) for p in aro] for aro in aros]
    for r in range(R - 1):
        for c in range(n):
            c2 = (c + 1) % n
            bm.faces.new([v[r][c][0], v[r + 1][c][0], v[r + 1][c2][0], v[r][c2][0]])
            bm.faces.new([v[r][c][1], v[r][c2][1], v[r + 1][c2][1], v[r + 1][c][1]])
    for r in (0, R - 1):
        for c in range(n):
            c2 = (c + 1) % n
            bm.faces.new([v[r][c][0], v[r][c2][0], v[r][c2][1], v[r][c][1]])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return _obj(name, bm, mat, **kw)


def tube(name, path, radii, mat, sides=6, squash=(1.0, 1.0), estable=False, **kw):
    """Tubo que sigue una curva (penachos, colas, cuernos, raíces). Los lados reales (lados(sides)) quedan en
    ob["lados"]: los vértices van por aros, así que el aro de un vértice es índice // ob["lados"].
    estable=True: la sección no gira sobre sí misma en las curvas cerradas (roscas, dobleces); sin él, donde la ruta se
    pone casi paralela al eje X la sección salta 90° y el tubo se retuerce."""
    sides = lados(sides, max(radii) * max(squash))
    bm = bmesh.new()
    P = [Vector(p) for p in path]
    rings = []
    for i, p in enumerate(P):
        t = (P[min(i + 1, len(P) - 1)] - P[max(i - 1, 0)]).normalized()
        ref = Vector((1, 0, 0)) if abs(t.x) < 0.9 else Vector((0, 0, 1))
        if estable and i > 0:
            ref = previo  # transporte paralelo: se parte de la sección anterior
        n1 = previo = (ref - ref.dot(t) * t).normalized()
        n2 = t.cross(n1)
        ring = []
        for s in range(sides):
            a = 2 * math.pi * s / sides
            off = radii[i] * (math.cos(a) * squash[0] * n1 + math.sin(a) * squash[1] * n2)
            ring.append(bm.verts.new(p + off))
        rings.append(ring)
    for i in range(len(rings) - 1):
        for s in range(sides):
            s2 = (s + 1) % sides
            bm.faces.new([rings[i][s], rings[i][s2], rings[i + 1][s2], rings[i + 1][s]])
    bm.faces.new(list(reversed(rings[0])))
    bm.faces.new(rings[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    ob = _obj(name, bm, mat, **kw)
    ob["lados"] = sides
    return ob


def orient(ob, z_dir, y_hint):
    """Gira un pivote para que su eje local Z apunte a z_dir (en mundo), conservando su posición."""
    bpy.context.view_layer.update()
    z = Vector(z_dir).normalized()
    y = Vector(y_hint)
    y = (y - y.dot(z) * z).normalized()
    x = y.cross(z)
    rot = Matrix((x, y, z)).transposed()
    pos = ob.matrix_world.translation.copy()
    ob.matrix_world = Matrix.Translation(pos) @ rot.to_4x4()


def suavizar(pts, sub=2):
    """Interpola una polilínea con Catmull-Rom (sub puntos por tramo)."""
    P = [Vector(p) for p in pts]
    out = []
    for i in range(len(P) - 1):
        p0, p1, p2, p3 = P[max(i - 1, 0)], P[i], P[i + 1], P[min(i + 2, len(P) - 1)]
        for k in range(sub):
            t = k / sub
            out.append(0.5 * ((2 * p1) + (-p0 + p2) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t
                              + (-p0 + 3 * p1 - 3 * p2 + p3) * t ** 3))
    out.append(P[-1])
    return out


def interpolar(vals, sub=2):
    out = []
    for i in range(len(vals) - 1):
        for k in range(sub):
            out.append(vals[i] + (vals[i + 1] - vals[i]) * k / sub)
    out.append(vals[-1])
    return out


def tienda(s, n):
    """Pesos 'en tienda' para un punto a distancia s (0..n) a lo largo de una cadena de n huesos."""
    d = {}
    for i in range(n):
        w = max(0.0, 1 - abs(s - (i + 0.5)))
        if w > 0:
            d[i] = w
    if not d:
        d[min(n - 1, max(0, int(s)))] = 1.0
    return d


def armadura(nombre, cadenas, parent=None):
    """Crea un esqueleto con cadenas de huesos conectados.

    cadenas: {prefijo: [p0, p1, ...]} en el espacio del padre. Devuelve (objeto, {prefijo: [huesos]}).
    """
    data = bpy.data.armatures.new(nombre)
    ob = bpy.data.objects.new(nombre, data)
    bpy.context.scene.collection.objects.link(ob)
    if parent is not None:
        ob.parent = parent
    vl = bpy.context.view_layer
    for o in vl.objects:
        o.select_set(False)
    vl.objects.active = ob
    ob.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    nombres = {}
    for pref, pts in cadenas.items():
        prev, lista = None, []
        for i in range(len(pts) - 1):
            b = data.edit_bones.new(f"{pref}_{i}")
            b.head = Vector(pts[i])
            b.tail = Vector(pts[i + 1])
            if prev is not None:
                b.parent = prev
                b.use_connect = True
            prev = b
            lista.append(b.name)
        nombres[pref] = lista
    bpy.ops.object.mode_set(mode="OBJECT")
    ob.select_set(False)
    return ob, nombres


def piel(mesh_ob, arm_ob, pesos):
    """Asocia una malla a un esqueleto con pesos calculados (lista por vértice de {hueso: peso})."""
    mesh_ob.parent = arm_ob
    mod = mesh_ob.modifiers.new("Armature", "ARMATURE")
    mod.object = arm_ob
    grupos = {}
    for i, d in enumerate(pesos):
        tot = sum(d.values()) or 1.0
        for b, w in d.items():
            if w <= 0:
                continue
            if b not in grupos:
                grupos[b] = mesh_ob.vertex_groups.new(name=b)
            grupos[b].add([i], w / tot, "REPLACE")


def tri_count(root):
    total = 0
    for ob in [root, *root.children_recursive]:
        if ob.type == "MESH":
            total += sum(len(p.vertices) - 2 for p in ob.data.polygons)
    return total


# --- Escena de previsualización -------------------------------------------

def setup_preview(res=800, samples=32, sun=3.2, ambient=0.9):
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"
    sc.cycles.device = "CPU"
    sc.cycles.samples = samples
    try:
        sc.cycles.use_denoising = True
    except Exception:
        pass
    sc.render.resolution_x = sc.render.resolution_y = res
    sc.render.film_transparent = True
    sc.render.image_settings.file_format = "PNG"
    sc.render.image_settings.color_mode = "RGBA"

    world = bpy.data.worlds.new("Mundo")
    sc.world = world
    try:
        world.use_nodes = True
    except Exception:
        pass
    nt = world.node_tree
    bg = next((n for n in nt.nodes if n.type == "BACKGROUND"), None)
    if bg is None:
        nt.nodes.clear()
        out = nt.nodes.new("ShaderNodeOutputWorld")
        bg = nt.nodes.new("ShaderNodeBackground")
        nt.links.new(bg.outputs["Background"], out.inputs["Surface"])
    bg.inputs["Color"].default_value = (0.42, 0.48, 0.60, 1.0)
    bg.inputs["Strength"].default_value = ambient

    sun_data = bpy.data.lights.new("Sol", "SUN")
    sun_data.energy = sun
    sun_data.color = (1.0, 0.93, 0.82)
    sun_data.angle = math.radians(4)
    sun = bpy.data.objects.new("Sol", sun_data)
    sc.collection.objects.link(sun)
    sun.rotation_euler = (math.radians(48), 0, math.radians(-40))


def camera(name, az, el, target, dist=4.0, ortho=1.3):
    cd = bpy.data.cameras.new(name)
    cd.type = "ORTHO"
    cd.ortho_scale = ortho
    cam = bpy.data.objects.new(name, cd)
    bpy.context.scene.collection.objects.link(cam)
    a, e = math.radians(az), math.radians(el)
    d = Vector((math.cos(e) * math.cos(a), math.cos(e) * math.sin(a), math.sin(e)))
    t = Vector(target)
    cam.location = t + d * dist
    cam.rotation_euler = (t - cam.location).to_track_quat("-Z", "Y").to_euler()
    return cam


def render(cam, path):
    sc = bpy.context.scene
    sc.camera = cam
    sc.render.filepath = path
    bpy.ops.render.render(write_still=True)


# --- Rostro estándar (docs/biblia_arte.md, «Rostros»): cara sin ojos ni boca, perfilada con pinceladas de sombra ---
# La cabeza es un elipsoide: esfera de radio «radio» y centro «centro» (marco del pivote de la cabeza) escalada por
# «escala» (x, y, z). Ángulos en grados desde el frente (-Y), positivos hacia la izquierda del personaje (+X).

def en_cabeza(centro, radio, escala, a, z, sobre=0.0):
    """Punto (marco de la cabeza, sin el x, y del centro) sobre el elipsoide a la altura z y al ángulo «a», «sobre» m
    por fuera."""
    sx, sy, sz = escala
    zz = (z - centro[2]) / sz
    r = math.sqrt(max(radio * radio - zz * zz, 1e-6))
    ra = math.radians(a)
    return ((r * sx + sobre) * math.sin(ra), -(r * sy + sobre) * math.cos(ra), z)


def placa_cabeza(nombre, centro, radio, escala, zs, angulos, grosor, mat, parent, sobre=0.004):
    """Placa curva pegada a la cabeza: filas a las alturas «zs» (de abajo arriba), puntos a los «angulos»."""
    filas = [[en_cabeza(centro, radio, escala, a, z, sobre) for a in angulos] for z in zs]
    return band(nombre, filas, grosor, mat, loc=(centro[0], centro[1], 0), parent=parent)


def pincelada(nombre, centro, radio, escala, trazo, ancho, perfil, mat, parent, sobre=0.004):
    """Sombra como una pincelada sobre la cabeza: sigue el «trazo» [(ángulo, z)...], con «ancho» m de grosor de
    pincel multiplicado en cada punto por «perfil» (fino al apoyar y al levantar el pincel). Tres puntos de través,
    el del centro algo más fuera: el trazo tiene cuerpo, no es una línea de rotulador."""
    rr = radio * escala[0]
    us = [(rr * math.radians(a), z) for a, z in trazo]
    filas = []
    for i, (u, z) in enumerate(us):
        (u0, z0), (u1, z1) = us[max(i - 1, 0)], us[min(i + 1, len(us) - 1)]
        l = math.hypot(u1 - u0, z1 - z0) or 1.0
        pu, pz = -(z1 - z0) / l, (u1 - u0) / l
        w = ancho * perfil[i] / 2
        filas.append([en_cabeza(centro, radio, escala, math.degrees((u + pu * w * f) / rr), z + pz * w * f,
                                sobre + (0.0015 if f == 0 else 0.0)) for f in (-1, 0, 1)])
    return band(nombre, filas, 0.006, mat, loc=(centro[0], centro[1], 0), parent=parent)


def rostro(cabeza, centro, radio, escala, piel, sombra, ojo=None, barbilla=True, ceno=False, ojos_baja=0.0):
    """El rostro estándar: elipsoide de piel y las sombras que lo perfilan, pintadas como pinceladas. Una L invertida
    a cada lado (bajo la ceja, de la sien hacia la nariz, y baja por el lado de la nariz; la nariz es la piel que
    queda entre las dos) y una más baja, casi recta, que marca la barbilla. Sin ojos ni boca.
    «sombra»: la piel oscurecida (≈ ×0,7; ×0,4 en corrompidos). «ojo»: material de unas rendijas que brillan dentro
    de la sombra (solo corrompidos o criaturas). «ceno»: la boca (la pincelada de la barbilla) se curva hacia abajo
    (amenazador) en vez de hacia arriba. «ojos_baja»: m que bajan las dos L de las cejas (el sacerdote, con la frente
    tapada por la tiara). «barbilla»: False quita la pincelada de la barbilla (con la frente
    tapada, sola, se lee como una boca). Medidas pensadas para un radio de ≈ 0,18–0,19 m."""
    cz = centro[2]
    sphere("cara", radio, piel, u=9, v=7, loc=centro, scale=escala, parent=cabeza)
    for s in (-1, 1):
        trazo = [(46, 0.024), (37, 0.03), (28, 0.033), (19, 0.031), (12.5, 0.024), (10.5, 0.008), (10.5, -0.012),
                 (11.5, -0.034), (13, -0.048)]
        perfil = [0.35, 0.8, 1.0, 0.95, 0.9, 0.78, 0.72, 0.6, 0.3]
        pincelada(f"sombra_ojo_{s}", centro, radio, escala, [(s * a, cz + z - ojos_baja) for a, z in trazo], 0.034, perfil,
                  sombra, cabeza)
        if ojo is not None:
            ao = [s * x for x in (18, 25, 32)]
            if s < 0:
                ao = list(reversed(ao))
            placa_cabeza(f"ojo_{s}", centro, radio, escala, (cz + 0.024, cz + 0.03, cz + 0.035), ao, 0.006, ojo,
                         cabeza, sobre=0.011)
    if not barbilla:
        return
    trazo = [(-18, -0.101), (-9, -0.104), (0, -0.105), (9, -0.104), (18, -0.101)]
    if ceno:  # espejo vertical respecto a la altura media (-0,103): de sonrisa a ceño
        trazo = [(a, -0.206 - z) for a, z in trazo]
    pincelada("sombra_barbilla", centro, radio, escala, [(a, cz + z) for a, z in trazo], 0.022,
              [0.3, 0.85, 1.0, 0.85, 0.3], sombra, cabeza)

# --- Tela y pelo con muelles (de la realeza; compartido con el sacerdote, el curandero y el hechicero oscuro) ---
# M: medidas del personaje (cara_c, cara_r, cara_s, pelo_r, faldon_z, faldon_r...; ver realeza_v1.medidas()).
# Los esqueletos y las cadenas los simula y hornea animaciones_v3.py (cadenas()).

def cabellera(nombre, c, M, mat, nuca=125, patillas=104, flequillo=50, ancho_cara=66):
    """Casquete de pelo con la cara al descubierto: elipsoide (marco de la cabeza) sin la ventana del rostro. Es la
    base: encima caen las tiras de _pelo. Ángulos en grados desde lo alto: hasta dónde baja detrás («nuca»), a los
    lados («patillas») y delante («flequillo», donde empieza la frente). «ancho_cara»: media anchura de la ventana,
    en grados desde el frente."""
    import bmesh
    C, R = M["cara_c"], M["pelo_r"]
    nu, nv = 16, 11  # (casi no se ve: lo tapan las tiras)
    bm = bmesh.new()
    vs = {}
    for i in range(nv + 1):
        th = math.radians(nuca * i / nv)
        for j in range(nu):
            ph = 2 * math.pi * j / nu
            vs[i, j] = bm.verts.new((R * math.sin(th) * math.sin(ph), -R * math.sin(th) * math.cos(ph),
                                     R * math.cos(th)))
    for i in range(nv):
        for j in range(nu):
            j2 = (j + 1) % nu
            th = nuca * (i + 0.5) / nv
            ph = math.degrees(2 * math.pi * (j + 0.5) / nu)
            desde_frente = min(ph, 360 - ph)
            limite = nuca if desde_frente > 110 else (patillas if desde_frente > ancho_cara else flequillo)
            if th > limite:
                continue
            bm.faces.new([vs[i, j], vs[i, j2], vs[i + 1, j2], vs[i + 1, j]])
    sueltos = [v for v in bm.verts if not v.link_faces]
    bmesh.ops.delete(bm, geom=sueltos, context="VERTS")
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    # que las normales miren hacia fuera (la malla es abierta: recalc puede dejarla del revés)
    for f in bm.faces:
        if f.normal.dot(f.calc_center_median()) < 0:
            f.normal_flip()
    return _obj(nombre, bm, mat, loc=C, scale=M["cara_s"], parent=c)


def tiras_pelo(c, M, mat, n, ph0, bajo, abre=0.03, nombre="pelo", arco=(38, 58, 78, 98), frente=False,
               rig="rig_pelo", pref="pelo", grosor=0.01, mechones=False):
    """El pelo en tiras finas, paralelas y pegadas unas a otras: nacen bajo la corona, bajan pegadas al cráneo
    (abultando un poco más abajo) y cuelgan. Van de un flanco de la cara (ángulo «ph0» desde el frente) al otro,
    por detrás; las de los flancos tapan parte de la cara.
    «bajo(d)»: altura (marco de la cabeza) donde acaba una tira, según d (0 justo detrás, 1 en el flanco).
    Cada tira tiene su cadena de 3 huesos (rig_pelo: pelo{k}_0..2): el primero, firme, va de la raíz a donde la
    tira deja el cráneo; los otros dos, por lo que cuelga. Así se mueven juntas pero no como una sola lámina.
    Todas van en una sola malla (una sola llamada de dibujo en el juego).
    «arco»: los 4 ángulos (grados desde lo alto de la cabeza) por los que la tira va pegada al cráneo antes de colgar.
    «frente»: las tiras van por delante (de -ph0 a ph0: una barba) en vez de por detrás. «rig»/«pref»: nombre del
    esqueleto y de sus huesos (<pref><k>_<i>), para tener varios juegos de tiras en un personaje.
    «mechones»: las tiras acaban en punta y cuelgan con una onda suave (pelo listo, no tiras de goma): tarea
    mejora-modelos-realeza."""
    import bmesh
    from mathutils import Vector
    C, R = M["cara_c"], M["pelo_r"]
    sx, sy, sz = M["cara_s"]
    paso = (2 * ph0 if frente else 360 - 2 * ph0) / (n - 1)
    bm = bmesh.new()
    pesos, cad = [], {}
    GROSOR = grosor
    for k in range(n):
        ph = (-ph0 if frente else ph0) + paso * k
        rp = math.radians(ph)
        ruido = ((k * 7) % 5) / 4 - 0.5  # -0,5..0,5, fijo por tira: nada de azar (el modelo sale igual siempre)
        capa = 0.006 if k % 2 else 0.0  # una sí, una no, algo más fuera: se solapan sin parpadear
        d = abs(ph) / ph0 if frente else abs(180 - ph) / (180 - ph0)
        zb = bajo(d) + 0.018 * ruido
        rad = Vector((math.sin(rp), -math.cos(rp), 0))
        tan = Vector((math.cos(rp), math.sin(rp), 0))
        # eje de la tira: 4 puntos sobre el cráneo y 3 colgando
        eje = []
        for th in arco:
            t = math.radians(th)
            sobre = 0.012 + 0.018 * (th - arco[0]) / (arco[-1] - arco[0]) + capa
            eje.append(Vector((C[0] + (R * math.sin(t) * sx + sobre) * rad.x,
                               C[1] + (R * math.sin(t) * sy + sobre) * rad.y, C[2] + R * math.cos(t) * sz)))
        sal = eje[-1]
        for j in (1, 2, 3):
            f = j / 3
            onda = tan * (0.006 * math.sin(k * 1.9 + j * 1.7) * f) if mechones else Vector((0.0, 0.0, 0.0))
            eje.append(Vector((sal.x, sal.y, sal.z + (zb - sal.z) * f)) + rad * abre * f ** 1.3 + onda)
        # anchura: lo que le toca de vuelta, con solape; más estrecha en la raíz y en la punta
        r_ecu = R * (sx + sy) / 2
        ancho = r_ecu * math.radians(paso) * 1.35
        perfil = [0.62, 0.8, 0.95, 1.0, 0.95, 0.7, 0.16] if mechones else [0.62, 0.8, 0.95, 1.0, 1.0, 0.9, 0.55]
        s_eje = [0, 1 / 3, 2 / 3, 1, 5 / 3, 7 / 3, 3]
        fuera, dentro = [], []
        for i, p in enumerate(eje):
            w = ancho * perfil[i] / 2
            fila_f, fila_d = [], []
            for lado in (-1, 1):
                q = p + tan * lado * w
                fila_f.append(bm.verts.new(q))
                fila_d.append(bm.verts.new(q - rad * GROSOR))
                for _ in range(2):
                    pesos.append({f"{pref}{k}_{b}": w_ for b, w_ in tienda(s_eje[i], 3).items()})
            fuera.append(fila_f)
            dentro.append(fila_d)
        # el orden de pesos tiene que ser el de creación de vértices: fuera izq, dentro izq, fuera der, dentro der
        for i in range(len(eje) - 1):
            bm.faces.new([fuera[i][0], fuera[i][1], fuera[i + 1][1], fuera[i + 1][0]])
            bm.faces.new([dentro[i][0], dentro[i + 1][0], dentro[i + 1][1], dentro[i][1]])
            bm.faces.new([fuera[i][0], fuera[i + 1][0], dentro[i + 1][0], dentro[i][0]])
            bm.faces.new([fuera[i][1], dentro[i][1], dentro[i + 1][1], fuera[i + 1][1]])
        for i in (0, len(eje) - 1):
            bm.faces.new([fuera[i][0], dentro[i][0], dentro[i][1], fuera[i][1]])
        mitad = eje[4] + (eje[5] - eje[4]) * 0.5
        cad[f"{pref}{k}"] = [tuple(eje[0]), tuple(eje[3]), tuple(mitad), tuple(eje[6])]
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bmesh.ops.triangulate(bm, faces=bm.faces)
    rig, _ = armadura(rig, cad, parent=c)
    tiras = _obj(f"{nombre}_tiras", bm, mat, parent=c)
    piel(tiras, rig, pesos)
    return tiras


def pesos_banda(malla, rig, pref, filas, columnas, cadenas=3):
    """Pesos de una banda (la capa) sobre «cadenas» cadenas de 3 huesos repartidas de lado a lado."""
    pesos = []
    for v in range(len(malla.data.vertices)):
        rem = v % (filas * columnas)
        r, col = rem // columnas, rem % columnas
        s = (filas - 1 - r) / (filas - 1) * 3  # 0 arriba, 3 abajo
        u = col / ((columnas - 1) / (cadenas - 1))
        d = {}
        for k in range(cadenas):
            wc = max(0.0, 1 - abs(u - k))
            if wc <= 0:
                continue
            for i, wb in tienda(s, 3).items():
                d[f"{pref}{k}_{i}"] = d.get(f"{pref}{k}_{i}", 0) + wc * wb
        pesos.append(d)
    piel(malla, rig, pesos)


def faldon(t, M, mat, ribete=None, harapos=False, nombre="faldon", pliegues=12, amplitud=0.012, cadenas=16,
           franjas=(), aros=7):
    """Falda / faldones: campana con piel sobre «cadenas» muelles verticales de 3 huesos (rig_faldon). El bajo
    tiene «pliegues» ondas (de 0 en la cintura a «amplitud» m en el bajo): quieta ya se lee como tela.
    «ribete»: material de una franja en el bajo (misma piel). «harapos»: bajo desigual, deshilachado.
    «franjas»: bandas verticales encima de la tela, con su misma piel (estola, banda bordada): tuplas
    (nombre, material, phi0, phi1, t0, t1), con phi en radianes desde el frente (-Y, positivo hacia su izquierda) y
    t de 0 (cintura) a 1 (bajo).
    En el objeto quedan «aros» y «puntos» (los usa comprobar_choques.py para medir la tela contra las piernas).
    Devuelve (malla, rig): para colgar de la tela otras piezas con piel (faldon_peso() da los pesos de un punto)."""
    (za, zb), (ra, rb) = M["faldon_z"], M["faldon_r"]
    PUNTOS, AROS, NC = 3 * pliegues, aros, cadenas

    def punto(phi, tt, extra=0.0):
        r = ra + (rb - ra) * tt ** 1.2 + extra + amplitud * tt ** 1.5 * math.cos(pliegues * phi)
        z = za + (zb - za) * tt
        if harapos and tt > 0.99:
            k = int(round(phi / (2 * math.pi) * PUNTOS))
            z += 0.03 * ((k * 5) % 3) / 2 * (1 if k % 2 else 0.4)
        return (r * math.sin(phi), 0.005 - r * math.cos(phi), z)

    def pesos_de(malla, aros_t):
        pesos = []
        for v in range(len(malla.data.vertices)):
            r, col = divmod(v // 2, PUNTOS)
            tt = aros_t[r]
            u = col / PUNTOS * NC
            k0, f = int(u) % NC, u - int(u)
            d = {}
            for k, wk in ((k0, 1 - f), ((k0 + 1) % NC, f)):
                if wk <= 0:
                    continue
                for i, wb in tienda(tt * 3, 3).items():
                    d[f"faldon{k}_{i}"] = d.get(f"faldon{k}_{i}", 0) + wk * wb
            pesos.append(d)
        return pesos

    ts = [r / (AROS - 1) for r in range(AROS)]
    aros = [[punto(2 * math.pi * col / PUNTOS, tt) for col in range(PUNTOS)] for tt in ts]
    cad = {f"faldon{k}": [punto(2 * math.pi * k / NC, s) for s in (0.0, 1 / 3, 2 / 3, 1.0)] for k in range(NC)}
    rig, _ = armadura("rig_faldon", cad, parent=t)
    fal = anillo(nombre, aros, 0.014, mat, radial=True, parent=t)
    fal["aros"], fal["puntos"] = AROS, PUNTOS
    piel(fal, rig, pesos_de(fal, ts))
    if ribete is not None:
        tr = [0.86, 1.0]
        aros_r = [[punto(2 * math.pi * col / PUNTOS, tt, 0.004) for col in range(PUNTOS)] for tt in tr]
        rib = anillo(nombre + "_ribete", aros_r, 0.02, ribete, radial=True, parent=t)
        piel(rib, rig, pesos_de(rib, tr))
    for nom, mat_f, phi0, phi1, t0, t1 in franjas:
        cols = [phi0 + (phi1 - phi0) * c / 3 for c in range(4)]
        filas_t = [t0 + (t1 - t0) * r / 6 for r in range(7)]
        filas = [[punto(ph, tt, 0.005) for ph in cols] for tt in filas_t]
        fr = band(nom, filas, 0.004, mat_f, parent=t)
        n = len(filas) * len(cols)
        piel(fr, rig, [faldon_peso(cols[(v % n) % len(cols)], filas_t[(v % n) // len(cols)], NC)
                       for v in range(len(fr.data.vertices))])
    return fal, rig


def faldon_peso(phi, tt, cadenas=16):
    """Pesos de piel de un punto del faldón (ángulo phi desde el frente, t de 0 en la cintura a 1 en el bajo)."""
    u = (phi % (2 * math.pi)) / (2 * math.pi) * cadenas
    k0, f = int(u) % cadenas, u - int(u)
    d = {}
    for k, wk in ((k0, 1 - f), ((k0 + 1) % cadenas, f)):
        if wk <= 0:
            continue
        for i, wb in tienda(tt * 3, 3).items():
            d[f"faldon{k}_{i}"] = d.get(f"faldon{k}_{i}", 0) + wk * wb
    return d


def manga(h, lado, mat, r_arriba, r_abajo, largo, z0, radio_min, pliegues=6, amplitud=0.006, puntos=18, aros=4):
    """Manga de tela con muelles (marco del hombro): campana de z0 a z0 - largo alrededor del eje del brazo
    (x = 0,02·s), con «pliegues» ondas en el bajo. 6 cadenas de 2 huesos (rig_manga_<lado>, huesos
    manga<lado><k>_<i>), colgadas del hombro: se balancea con el brazo. «radio_min»: lo que la tela no puede
    acercarse al eje del brazo (no se mete en la mano); lo lee la colisión de animaciones_v3."""
    PUNTOS, AROS, NC = puntos, aros, 6
    s = -1 if lado == "R" else 1
    cx = 0.02 * s

    def punto(phi, tt):
        r = r_arriba + (r_abajo - r_arriba) * tt ** 1.3 + amplitud * tt ** 1.5 * math.cos(pliegues * phi)
        return (r * math.sin(phi), -r * math.cos(phi), z0 - largo * tt)

    ts = [r / (AROS - 1) for r in range(AROS)]
    aros = [[punto(2 * math.pi * col / PUNTOS, tt) for col in range(PUNTOS)] for tt in ts]
    cad = {f"manga{lado}{k}": [tuple(a + b for a, b in zip(punto(2 * math.pi * k / NC, tt), (cx, 0, 0)))
                               for tt in (0.0, 0.5, 1.0)] for k in range(NC)}
    rig, _ = armadura(f"rig_manga_{lado}", cad, parent=h)
    rig["eje_x"], rig["radio_min"] = cx, radio_min
    malla = anillo(f"manga_{lado}", aros, 0.008, mat, radial=True, loc=(cx, 0, 0), parent=h)
    pesos = []
    for v in range(len(malla.data.vertices)):
        r, col = divmod(v // 2, PUNTOS)
        u = col / PUNTOS * NC
        k0, f = int(u) % NC, u - int(u)
        d = {}
        for k, wk in ((k0, 1 - f), ((k0 + 1) % NC, f)):
            if wk <= 0:
                continue
            for i, wb in tienda(ts[r] * 2, 2).items():
                d[f"manga{lado}{k}_{i}"] = d.get(f"manga{lado}{k}_{i}", 0) + wk * wb
        pesos.append(d)
    piel(malla, rig, pesos)
    return malla


def capa_larga(t, mat, ribete=None, harapos=False, cadenas=5, z_bajo=-0.17, alto=0.38, radio=0.3, abre=78):
    """Capa del rey (marco del torso): como la del caballero, pero larga hasta los tobillos y más ancha, para
    pasar por fuera de los faldones del manto. «cadenas» cadenas de 3 huesos (rig_capa), y ondas verticales
    (pliegues) que se abren hacia el bajo. «z_bajo», «alto»: dónde acaba y cuánto mide (marco del torso, desde su
    pivote a 0,21 m); «radio»: abajo; «abre»: grados a cada lado de la espalda."""
    capa_piv = empty("capa", loc=(0, 0.18, 0.21), parent=t)
    FILAS = 7
    filas = []
    for i in range(FILAS):
        tt = i / (FILAS - 1)  # 0 abajo, 1 arriba
        z = z_bajo + alto * tt
        r = radio - 0.06 * min(tt / 0.5, 1) - 0.035 * max(0, (tt - 0.5) / 0.5)
        fila = beak_row(z, r, 0.0, abre + 4 * tt, n=6, center_deg=180)
        onda = 0.008 * (1 - 0.6 * tt)  # pliegues: más marcados abajo
        fila = [(x * (1 + onda * math.cos(k * math.pi / 3) / r), y * (1 + onda * math.cos(k * math.pi / 3) / r), zz)
                for k, (x, y, zz) in enumerate(fila)]
        if harapos and i == 0:
            fila = [(x, y, zz + (0.045 if k % 2 else 0.0) + 0.02 * ((k * 5) % 3)) for k, (x, y, zz) in enumerate(fila)]
        filas.append([(x, y - 0.18, zz - 0.21) for x, y, zz in fila])
    Cn = len(filas[0])
    NC = cadenas
    cad = {f"capa{k}": [filas[r][k * (Cn - 1) // (NC - 1)] for r in (6, 4, 2, 0)] for k in range(NC)}
    rig, _ = armadura("rig_capa", cad, parent=capa_piv)
    tela = band("capa_tela", filas, 0.016, mat, parent=capa_piv)
    pesos_banda(tela, rig, "capa", FILAS, Cn, NC)
    if ribete is not None:  # franja en el bajo (misma piel)
        bajo = [[(x * 1.01, y * 1.01, z) for x, y, z in f] for f in (filas[0], filas[1])]
        bajo[1] = [(x, y, z0 + (z1 - z0) * 0.35) for (x, y, z1), (_, _, z0) in zip(bajo[1], filas[0])]
        rib = band("capa_ribete", bajo, 0.02, ribete, parent=capa_piv)
        pesos = []
        for v in range(len(rib.data.vertices)):
            col = v % Cn
            u = col / ((Cn - 1) / (NC - 1))
            d = {}
            for k in range(NC):
                wc = max(0.0, 1 - abs(u - k))
                if wc > 0:
                    d[f"capa{k}_2"] = wc
            pesos.append(d)
        piel(rib, rig, pesos)
