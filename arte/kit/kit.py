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


def material(name, hexcolor, rough=0.75, metal=0.0):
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
    m.diffuse_color = (*srgb(hexcolor), 1.0)
    _MATS[name] = m
    return m


def _obj(name, bm, mat, loc=(0, 0, 0), rot=(0, 0, 0), scale=(1, 1, 1), parent=None):
    me = bpy.data.meshes.new(name)
    bm.normal_update()
    bm.to_mesh(me)
    bm.free()
    for p in me.polygons:
        p.use_smooth = False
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
        bmesh.ops.bevel(bm, geom=list(bm.edges), offset=bevel, segments=1,
                        affect="EDGES", clamp_overlap=True)
    return _obj(name, bm, mat, **kw)


def cylinder(name, r1, r2, depth, mat, segments=8, face_front=True, **kw):
    """Cilindro/cono low-poly. face_front deja una cara plana mirando a -Y (el frente)."""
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
    bmesh.ops.create_uvsphere(bm, u_segments=u, v_segments=v, radius=r)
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


def tube(name, path, radii, mat, sides=6, squash=(1.0, 1.0), **kw):
    """Tubo low-poly que sigue una curva (penachos, colas, cuernos, raíces)."""
    bm = bmesh.new()
    P = [Vector(p) for p in path]
    rings = []
    for i, p in enumerate(P):
        t = (P[min(i + 1, len(P) - 1)] - P[max(i - 1, 0)]).normalized()
        ref = Vector((1, 0, 0)) if abs(t.x) < 0.9 else Vector((0, 0, 1))
        n1 = (ref - ref.dot(t) * t).normalized()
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
    return _obj(name, bm, mat, **kw)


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
