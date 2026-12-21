"""Kit de decorado de poblado (tarea kit-poblado): una función por pieza, exportada a arte/exportados/poblado/ y copiada
a juego/arte/poblado/. Cada pieza es UNA malla con UN material; el color (con algo de oclusión) va en el vértice.
El choque, el sombreador y la colocación los pone el juego (KitPoblado, ComposicionesPoblado).

Origen: centro de la planta, a ras de suelo. El frente mira a -Y (+Z en Godot); lo largo, por X.

    blender --background --python arte/escenario/poblado/poblado_v1.py                  # todas: .glb, medidas y hoja
    blender --background --python arte/escenario/poblado/poblado_v1.py -- barril carro  # solo esas (sin hoja)
    blender --background --python arte/escenario/poblado/poblado_v1.py -- hoja          # solo la hoja de vistas
"""
import math
import random
import shutil
import sys
from pathlib import Path

AQUI = Path(__file__).resolve().parent
PROYECTO = AQUI.parents[2]
sys.dont_write_bytecode = True
sys.path.insert(0, str(PROYECTO / "arte" / "kit"))

import bmesh  # noqa: E402
import bpy  # noqa: E402
import numpy as np  # noqa: E402
from mathutils import Euler, Matrix, Vector  # noqa: E402
from mathutils.bvhtree import BVHTree  # noqa: E402

import kit  # noqa: E402

EXPORTADOS = PROYECTO / "arte" / "exportados" / "poblado"
EN_JUEGO = PROYECTO / "juego" / "arte" / "poblado"
PREVIEWS = PROYECTO / "arte" / "previews" / "poblado"

# Paleta fría y apagada (sRGB). Nada pasa de 0,90 por canal: el blanco es de la esperanza.
PALETA = {
    "madera": "#6C5E4E", "madera_clara": "#8B7C65", "madera_osc": "#473D34", "corte": "#A59377",
    "hierro": "#474C55", "piedra": "#727882", "piedra_osc": "#565C67", "paja": "#9C8D60", "mimbre": "#7D6C50",
    "pizarra": "#59626F", "pizarra_osc": "#3F4752", "saco": "#867A64", "cuerda": "#97896C", "lana": "#A9A59A",
    "azul": "#4C6277", "granate": "#77504B", "hierba": "#56684A", "hierba_clara": "#74825A", "agua": "#35515E",
    "hueco": "#24262A",
}


# --- Formas ------------------------------------------------------------------------------------------------------------
class Pieza:
    """Caras sueltas con su color; al acabar se funden en una malla."""

    def __init__(self, semilla):
        self.caras = []  # ([Vector, ...], color)
        self.rng = random.Random(semilla)

    def cara(self, pts, color):
        self.caras.append(([Vector(p) for p in pts], color))

    def _matriz(self, pos, rot):
        return Matrix.Translation(Vector(pos)) @ Euler([math.radians(a) for a in rot]).to_matrix().to_4x4()

    def caja(self, tam, pos, color, rot=(0, 0, 0), tosco=0.0, arriba=1.0):
        """Caja centrada en pos. «arriba» estrecha la cara de arriba; «tosco» descoloca las esquinas (hecho a mano)."""
        x, y, z = (t / 2 for t in tam)
        m = self._matriz(pos, rot)
        v = []
        for k in (-1, 1):
            f = arriba if k > 0 else 1.0
            for j in (-1, 1):
                for i in (-1, 1):
                    ruido = Vector([self.rng.uniform(-tosco, tosco) for _ in range(3)])
                    v.append(m @ (Vector((i * x * f, j * y * f, k * z)) + ruido))
        for c in ((0, 2, 3, 1), (4, 5, 7, 6), (0, 1, 5, 4), (1, 3, 7, 5), (3, 2, 6, 7), (2, 0, 4, 6)):
            self.cara([v[i] for i in c], color)

    def torno(self, perfil, n, pos, color, rot=(0, 0, 0), tapa_abajo=True, tapa_arriba=True, color_tapa=None, fase=0.0):
        """Sólido de revolución: perfil = [(radio, z), ...] de abajo arriba."""
        m = self._matriz(pos, rot)
        aros = [[m @ Vector((r * math.cos(fase + math.tau * i / n), r * math.sin(fase + math.tau * i / n), z))
                 for i in range(n)] for r, z in perfil]
        for a, b in zip(aros, aros[1:]):
            for i in range(n):
                j = (i + 1) % n
                self.cara([a[i], a[j], b[j], b[i]], color)
        if tapa_abajo:
            self.cara(list(reversed(aros[0])), color_tapa or color)
        if tapa_arriba:
            self.cara(aros[-1], color_tapa or color)

    def cil(self, r, alto, n, pos, color, **kw):
        self.torno([(r, -alto / 2), (r, alto / 2)], n, pos, color, **kw)

    def palo(self, a, b, r, color, n=4, tapas=False, color_tapa=None):
        """Un palo de a a b."""
        a, b = Vector(a), Vector(b)
        rot = (b - a).to_track_quat("Z", "Y").to_euler()
        self.cil(r, (b - a).length, n, (a + b) / 2, color, rot=[math.degrees(g) for g in rot],
                 tapa_abajo=tapas, tapa_arriba=tapas, color_tapa=color_tapa)

    def pedrusco(self, r, pos, color, escala=(1, 1, 0.65)):
        bm = bmesh.new()
        bmesh.ops.create_icosphere(bm, subdivisions=1, radius=r)
        giro = Matrix.Rotation(self.rng.uniform(0, math.tau), 3, "Z")
        for v in bm.verts:
            v.co *= self.rng.uniform(0.75, 1.2)
            v.co = giro @ Vector((v.co.x * escala[0], v.co.y * escala[1], v.co.z * escala[2]))
        for f in bm.faces:
            self.cara([v.co + Vector(pos) for v in f.verts], color)
        bm.free()

    def malla(self, nombre):
        """Una sola malla con un solo material y el color × oclusión en cada esquina."""
        vs, fs = [], []
        for pts, _c in self.caras:
            fs.append(list(range(len(vs), len(vs) + len(pts))))
            vs += pts
        arbol = BVHTree.FromPolygons(vs, fs)
        rng = random.Random(5)
        rayos = []
        while len(rayos) < 48:
            d = Vector([rng.uniform(-1, 1) for _ in range(3)])
            if 0.1 < d.length < 1:
                rayos.append(d.normalized())
        me = bpy.data.meshes.new(nombre)
        me.from_pydata(vs, [], fs)
        me.update()
        col = me.color_attributes.new("Color", "FLOAT_COLOR", "CORNER")
        for poli, (pts, color) in zip(me.polygons, self.caras):
            n = poli.normal
            centro = Vector(poli.center)
            base = kit.srgb(PALETA[color])
            for li, p in zip(poli.loop_indices, pts):
                q = p.lerp(centro, 0.15) + n * 0.008  # un poco hacia dentro de la cara: la esquina pura se tapa sola
                tapa, peso = 0.0, 0.0
                for d in rayos:
                    k = d.dot(n)
                    if k < 0.05:
                        continue
                    peso += k
                    h = arbol.ray_cast(q, d, 0.3)[3]
                    if h is None and d.z < 0 and q.z / -d.z < 0.3:
                        h = q.z / -d.z  # el suelo también tapa
                    if h is not None:
                        tapa += k * (1 - h / 0.3)
                c = 0.55 + 0.45 * max(0.0, 1 - tapa / max(peso, 1e-6))
                col.data[li].color = (base[0] * c, base[1] * c, base[2] * c, 1)
        me.color_attributes.active_color = col
        me.materials.append(material())
        ob = bpy.data.objects.new(nombre, me)
        bpy.context.scene.collection.objects.link(ob)
        return ob


def material():
    """El único material del kit: blanco que multiplica el color del vértice (en el juego lo sustituye poblado.gdshader)."""
    m = bpy.data.materials.get("poblado")
    if m:
        return m
    m = bpy.data.materials.new("poblado")
    m.use_nodes = True
    nt = m.node_tree
    bsdf = kit._principled(nt)
    bsdf.inputs["Roughness"].default_value = 0.95
    attr = nt.nodes.new("ShaderNodeVertexColor")
    attr.layer_name = "Color"
    nt.links.new(attr.outputs["Color"], bsdf.inputs["Base Color"])
    return m


# --- Pequeñas (≤ 150) ---------------------------------------------------------------------------------------------------
def cesta(p):
    p.torno([(0.12, 0.0), (0.17, 0.16)], 8, (0, 0, 0), "mimbre", tapa_arriba=False)
    p.torno([(0.175, 0.13), (0.185, 0.17)], 8, (0, 0, 0), "cuerda", tapa_abajo=False, tapa_arriba=False)
    p.cil(0.16, 0.001, 8, (0, 0, 0.125), "hueco", tapa_abajo=False)
    for a, b in (((-0.17, 0, 0.16), (-0.1, 0, 0.27)), ((-0.1, 0, 0.27), (0.1, 0, 0.27)), ((0.1, 0, 0.27), (0.17, 0, 0.16))):
        p.palo(a, b, 0.014, "cuerda")
    p.pedrusco(0.07, (-0.05, 0.03, 0.14), "paja", (1, 1, 0.9))
    p.pedrusco(0.065, (0.07, -0.02, 0.14), "hierba_clara", (1, 1, 0.9))


def cantaro(p):
    """Cuello estrecho y asa: no es una vasija de las que se rompen (terracota, panzudas y sueltas)."""
    p.torno([(0.065, 0.0), (0.115, 0.07), (0.11, 0.15), (0.04, 0.22), (0.035, 0.26), (0.055, 0.29)], 8, (0, 0, 0),
            "pizarra", color_tapa="pizarra_osc")
    p.palo((0.04, 0, 0.27), (0.14, 0, 0.23), 0.018, "pizarra_osc")
    p.palo((0.14, 0, 0.23), (0.1, 0, 0.13), 0.018, "pizarra_osc")


def taburete(p):
    p.cil(0.14, 0.05, 8, (0, 0, 0.255), "madera", color_tapa="corte")
    for k in range(3):
        a = math.tau * k / 3 + 0.5
        p.palo((0.12 * math.cos(a), 0.12 * math.sin(a), 0), (0.075 * math.cos(a), 0.075 * math.sin(a), 0.24), 0.022,
               "madera_osc")


def herramientas(p):
    """Azada, pala y horca apoyadas en un travesaño."""
    for x in (-0.34, 0.34):
        p.caja((0.06, 0.06, 0.5), (x, 0.1, 0.25), "madera_osc")
    p.caja((0.8, 0.05, 0.05), (0, 0.1, 0.46), "madera_osc")
    for x, incl in ((-0.2, -0.03), (0.02, 0.02), (0.23, 0.04)):
        p.palo((x, -0.14, 0.06), (x + incl, 0.07, 0.66), 0.016, "madera_clara")
    p.caja((0.12, 0.03, 0.14), (-0.2, -0.15, 0.07), "hierro", rot=(-18, 0, 0), arriba=0.7)  # pala
    p.caja((0.13, 0.09, 0.03), (0.02, -0.16, 0.03), "hierro", rot=(12, 0, 4))  # azada
    p.caja((0.15, 0.03, 0.03), (0.234, -0.11, 0.14), "hierro")  # horca
    for x in (-0.06, 0.0, 0.06):
        p.palo((0.234 + x, -0.11, 0.14), (0.234 + x, -0.16, 0.0), 0.009, "hierro", n=3)


def haz_lena(p):
    for k, (y, z) in enumerate(((-0.07, 0.045), (0.02, 0.045), (0.1, 0.045), (-0.025, 0.115), (0.06, 0.115), (0.015, 0.18))):
        d = p.rng.uniform(-0.03, 0.03)
        p.palo((-0.27 + d, y, z), (0.27 + d, y + p.rng.uniform(-0.015, 0.015), z), 0.042, "madera" if k % 2 else "madera_osc",
               n=5, tapas=True, color_tapa="corte")
    for x in (-0.13, 0.13):
        p.caja((0.025, 0.24, 0.2), (x, 0.015, 0.1), "cuerda", arriba=0.55)


def piedras(p):
    for x, y, r in ((0, 0, 0.11), (0.16, 0.05, 0.065), (-0.13, 0.09, 0.075), (-0.09, -0.12, 0.05), (0.1, -0.13, 0.04)):
        p.pedrusco(r, (x, y, r * 0.35), "piedra" if r > 0.06 else "piedra_osc")


def mata(p):
    for k in range(16):
        a = math.tau * k / 16 + p.rng.uniform(-0.3, 0.3)
        d = Vector((math.cos(a), math.sin(a), 0))
        lado = Vector((-d.y, d.x, 0)) * 0.022
        pie = d * p.rng.uniform(0.0, 0.09)
        alto = p.rng.uniform(0.1, 0.22)
        punta = pie + d * p.rng.uniform(0.04, 0.12) + Vector((0, 0, alto))
        color = "hierba" if k % 3 else "hierba_clara"
        cara = [pie - lado, pie + lado, punta]
        p.cara(cara, color)
        p.cara(list(reversed(cara)), color)


# --- Medianas (≤ 500) ---------------------------------------------------------------------------------------------------
def barril(p):
    p.torno([(0.19, 0.0), (0.235, 0.13), (0.24, 0.25), (0.235, 0.37), (0.19, 0.5)], 10, (0, 0, 0), "madera",
            color_tapa="madera_clara")
    for z in (0.09, 0.39):
        p.torno([(0.232, z), (0.238, z + 0.04)], 10, (0, 0, 0), "hierro", tapa_abajo=False, tapa_arriba=False)
    p.cil(0.035, 0.02, 6, (0.05, -0.03, 0.505), "madera_osc")


def pila_lena(p):
    """Troncos vistos por el corte, con una estaca a cada lado."""
    for fila, n in enumerate((5, 4, 3)):
        for k in range(n):
            x = (k - (n - 1) / 2) * 0.22 + p.rng.uniform(-0.012, 0.012)
            z = 0.11 + fila * 0.18
            y = p.rng.uniform(-0.03, 0.03)
            p.cil(p.rng.uniform(0.095, 0.112), 0.46, 6, (x, y, z), "madera" if (k + fila) % 3 else "madera_osc",
                  rot=(90, 0, 0), color_tapa="corte", fase=p.rng.uniform(0, 1))
    for x in (-0.6, 0.6):
        p.caja((0.07, 0.07, 0.46), (x, 0, 0.23), "madera_osc", tosco=0.008)


def banco(p):
    """Asiento con la cara de arriba a 0,20; respaldo detrás de quien se sienta."""
    for y in (-0.085, 0.085):
        p.caja((1.1, 0.165, 0.06), (0, y, 0.17), "madera", tosco=0.006)
    for z in (0.29, 0.40):
        p.caja((1.1, 0.04, 0.09), (0, 0.19, z), "madera_clara", tosco=0.006)
    for x in (-0.46, 0.46):
        p.caja((0.07, 0.3, 0.14), (x, 0, 0.07), "madera_osc")
        p.caja((0.06, 0.05, 0.3), (x, 0.2, 0.3), "madera_osc")


def mesa(p):
    """Tablero 1,0 × 0,6 con la cara de arriba a 0,66."""
    for y in (-0.2, 0.0, 0.2):
        p.caja((1.0, 0.195, 0.05), (0, y, 0.635), "madera", tosco=0.005)
    for x in (-0.4, 0.4):
        for y in (-0.21, 0.21):
            p.caja((0.07, 0.07, 0.61), (x, y, 0.305), "madera_osc")
        p.caja((0.05, 0.42, 0.06), (x, 0, 0.2), "madera_osc")
    p.caja((0.8, 0.05, 0.06), (0, 0, 0.2), "madera_osc")
    p.torno([(0.06, 0.66), (0.09, 0.7)], 8, (-0.24, 0.02, 0), "madera_clara", tapa_arriba=False)
    p.cil(0.075, 0.001, 8, (-0.24, 0.02, 0.69), "hueco", tapa_abajo=False)
    p.torno([(0.04, 0.66), (0.045, 0.76), (0.03, 0.78)], 8, (0.22, -0.08, 0), "pizarra", color_tapa="pizarra_osc")


def _saco(p, pos, color, rot=(0, 0, 0), s=1.0):
    perfil = [(0.13, 0.0), (0.18, 0.08), (0.17, 0.2), (0.1, 0.31), (0.04, 0.35), (0.07, 0.4)]
    p.torno([(r * s, z * s) for r, z in perfil], 8, pos, color, rot=rot, color_tapa="cuerda", fase=p.rng.uniform(0, 1))


def sacos(p):
    _saco(p, (-0.17, 0.02, 0), "saco")
    _saco(p, (0.18, 0.05, 0), "cuerda", s=0.92)
    _saco(p, (-0.02, -0.14, 0.125), "saco", rot=(0, 78, -20), s=0.85)


def _poste_valla(p, x):
    p.caja((0.07, 0.07, 0.58), (x, 0, 0.29), "madera_osc", tosco=0.006)
    p.caja((0.07, 0.07, 0.04), (x, 0, 0.6), "madera", arriba=0.3)


def valla(p):
    """Un metro de cerca: largueros a 0,22 y 0,45."""
    for x in (-0.5, 0.5):
        _poste_valla(p, x)
    for z in (0.22, 0.45):
        p.caja((1.0, 0.04, 0.065), (0, 0, z), "madera", rot=(0, p.rng.uniform(-1.5, 1.5), 0), tosco=0.006)


def valla_rota(p):
    _poste_valla(p, -0.5)
    p.caja((0.07, 0.07, 0.34), (0.5, 0.03, 0.16), "madera_osc", rot=(-14, 9, 0), tosco=0.015)
    p.caja((0.62, 0.04, 0.065), (-0.2, 0, 0.45), "madera", rot=(0, 7, 0), tosco=0.012)
    p.caja((0.92, 0.04, 0.065), (-0.06, -0.03, 0.14), "madera", rot=(0, 13, 3), tosco=0.01)
    p.caja((0.4, 0.05, 0.035), (0.22, -0.2, 0.02), "madera", rot=(0, 0, 34), tosco=0.012)
    p.caja((0.24, 0.05, 0.03), (0.33, 0.17, 0.016), "madera_clara", rot=(0, 0, -20), tosco=0.012)


def poste(p):
    """Poste indicador con dos tablas en punta."""
    p.caja((0.09, 0.09, 1.3), (0, 0, 0.65), "madera_osc", tosco=0.008, arriba=0.8)
    for z, sentido, giro, color in ((1.12, 1, 8, "madera_clara"), (0.91, -1, -12, "madera")):
        g = math.radians(giro)
        forma = [(-0.12, -0.075), (0.26, -0.075), (0.36, 0.0), (0.26, 0.075), (-0.12, 0.075)]
        caras = [[Vector((sentido * x * math.cos(g), sentido * x * math.sin(g) + y, z + h)) for x, h in forma]
                 for y in (-0.075, -0.04)]
        delante, detras = caras
        if sentido < 0:
            delante, detras = detras, delante
        p.cara(delante, color)
        p.cara(list(reversed(detras)), color)
        for i in range(len(forma)):
            j = (i + 1) % len(forma)
            p.cara([delante[j], delante[i], detras[i], detras[j]], "madera_osc")
    for x, y, r in ((0.09, -0.05, 0.07), (-0.1, 0.02, 0.085), (0.0, 0.1, 0.06)):
        p.pedrusco(r, (x, y, 0.025), "piedra")


def abrevadero(p):
    for y in (-0.18, 0.18):
        p.caja((1.1, 0.05, 0.2), (0, y, 0.2), "madera", tosco=0.008)
    for x in (-0.53, 0.53):
        p.caja((0.05, 0.36, 0.22), (x, 0, 0.21), "madera_osc", tosco=0.008)
    p.caja((1.04, 0.32, 0.04), (0, 0, 0.11), "madera_osc")
    p.caja((1.0, 0.31, 0.02), (0, 0, 0.24), "agua")
    for x in (-0.38, 0.38):
        p.caja((0.1, 0.44, 0.1), (x, 0, 0.05), "piedra", tosco=0.012)


def tajo(p):
    p.torno([(0.32, 0.0), (0.27, 0.08), (0.27, 0.38)], 10, (0, 0, 0), "madera_osc", color_tapa="corte")
    p.cil(0.14, 0.006, 10, (0, 0, 0.381), "madera_clara")
    p.palo((0.02, -0.01, 0.44), (0.3, -0.06, 0.66), 0.022, "madera_clara", n=5, tapas=True)
    p.caja((0.11, 0.045, 0.15), (0.01, -0.005, 0.42), "hierro", rot=(0, -40, -10), arriba=0.6)
    for x, y, g in ((0.33, -0.2, 20), (-0.36, -0.08, -35), (0.12, -0.38, 70), (-0.2, 0.33, 10)):
        p.caja((0.11, 0.05, 0.025), (x, y, 0.014), "corte", rot=(0, 0, g), tosco=0.012)


# --- Grandes (≤ 1.500) --------------------------------------------------------------------------------------------------
def _rueda(p, x, y):
    n, r = 12, 0.31
    for k in range(n):
        a, b = math.tau * k / n, math.tau * (k + 1) / n
        m = (a + b) / 2
        p.caja((2 * r * math.sin(math.pi / n) + 0.02, 0.07, 0.06), (x + r * math.sin(m), y, r + 0.03 - r * math.cos(m)),
               "madera_osc", rot=(0, -math.degrees(m), 0))
    for k in range(6):
        a = math.tau * k / 6
        p.palo((x, y, r + 0.03), (x + (r - 0.02) * math.sin(a), y, r + 0.03 - (r - 0.02) * math.cos(a)), 0.02, "madera")
    p.cil(0.07, 0.12, 8, (x, y, r + 0.03), "hierro", rot=(90, 0, 0))


def carro(p):
    """Carro aparcado, con las varas en el suelo y media carga."""
    for k in range(5):
        p.caja((1.2, 0.135, 0.05), (0, -0.28 + k * 0.14, 0.42), "madera", tosco=0.007)
    for y in (-0.36, 0.36):
        for z in (0.53, 0.66):
            p.caja((1.22, 0.035, 0.09), (0, y, z), "madera_clara", tosco=0.008)
        for x in (-0.55, 0.0, 0.55):
            p.caja((0.06, 0.05, 0.32), (x, y, 0.56), "madera_osc")
    for z in (0.53, 0.66):
        p.caja((0.035, 0.72, 0.09), (-0.6, 0, z), "madera", tosco=0.008)
    p.palo((0, -0.48, 0.34), (0, 0.48, 0.34), 0.035, "madera_osc", n=6)
    for y in (-0.44, 0.44):
        _rueda(p, -0.08, y)
    for y in (-0.26, 0.26):
        p.palo((0.55, y, 0.42), (1.35, y, 0.04), 0.03, "madera_osc", n=5, tapas=True)
    p.caja((0.05, 0.6, 0.05), (1.22, 0, 0.11), "madera_osc")
    _saco(p, (-0.36, -0.14, 0.44), "saco")
    _saco(p, (-0.34, 0.17, 0.44), "cuerda", s=0.9)
    _saco(p, (0.0, 0.02, 0.53), "saco", rot=(0, 82, 25), s=0.85)
    p.caja((0.44, 0.56, 0.12), (0.3, 0, 0.5), "paja", tosco=0.035, arriba=0.75)


def _puesto(p, toldo):
    """Puesto de mercado vacío: mostrador de 1,8 × 0,55 × 0,7, cuatro palos y el toldo a rayas. El frente, -Y."""
    for k in range(3):
        p.caja((1.8, 0.04, 0.165), (0, -0.33, 0.09 + k * 0.17), "madera", tosco=0.008)
    p.caja((1.74, 0.64, 0.04), (0, 0, 0.02), "madera_osc")
    for x in (-0.87, 0.87):
        p.caja((0.05, 0.66, 0.5), (x, 0, 0.26), "madera_osc", tosco=0.006)
    for k in range(4):
        p.caja((1.9, 0.19, 0.05), (0, -0.285 + k * 0.19, 0.55), "madera_clara", tosco=0.008)
    for x in (-0.86, 0.86):
        p.caja((0.07, 0.07, 1.46), (x, 0.34, 0.73), "madera_osc", tosco=0.006)
        p.caja((0.06, 0.06, 1.3), (x, -0.36, 0.65), "madera_osc", tosco=0.006)
    ancho = 2.1 / 7
    for k in range(7):
        x = -1.05 + ancho * (k + 0.5)
        color = toldo if k % 2 == 0 else "lana"
        p.caja((ancho, 0.98, 0.035), (x, -0.02, 1.44), color, rot=(12, 0, 0))
        punta = [(x - ancho / 2, -0.5, 1.34), (x, -0.505, 1.23), (x + ancho / 2, -0.5, 1.34)]
        p.cara(punta, color)
        p.cara(list(reversed(punta)), color)
    p.palo((-0.92, 0.34, 1.47), (0.92, 0.34, 1.47), 0.022, "madera")
    p.palo((-0.92, -0.36, 1.32), (0.92, -0.36, 1.32), 0.022, "madera")


def puesto_a(p):
    _puesto(p, "granate")


def puesto_b(p):
    _puesto(p, "azul")


def telar(p):
    """Telar de pie con la labor a medias."""
    for x in (-0.56, 0.56):
        p.caja((0.09, 0.09, 1.25), (x, 0, 0.625), "madera_osc", tosco=0.008)
        p.caja((0.11, 0.5, 0.08), (x, 0, 0.04), "madera_osc", tosco=0.008)
        p.palo((x, 0.22, 0.06), (x, 0.02, 0.6), 0.028, "madera_osc")
    p.palo((-0.66, 0, 1.17), (0.66, 0, 1.17), 0.05, "madera", n=8, tapas=True, color_tapa="corte")
    p.palo((-0.66, 0, 0.27), (0.66, 0, 0.27), 0.06, "madera", n=8, tapas=True, color_tapa="corte")
    for k in range(19):
        x = -0.45 + k * 0.05
        p.palo((x, -0.04, 0.3), (x, -0.012, 1.15), 0.006, "lana", n=3)
    for k, color in enumerate(("azul", "azul", "lana", "granate", "azul", "lana")):
        p.caja((0.93, 0.025, 0.062), (0, -0.045, 0.355 + k * 0.062), color, tosco=0.003)
    p.caja((1.0, 0.035, 0.04), (0.0, -0.06, 0.78), "madera_clara", rot=(0, 3, 0))
    for k in range(6):
        x = -0.4 + k * 0.16
        p.palo((x, 0.06, 1.14), (x, 0.09, 0.5 + (k % 2) * 0.05), 0.005, "cuerda", n=3)
        p.cil(0.035, 0.07, 6, (x, 0.09, 0.47 + (k % 2) * 0.05), "piedra")
    p.torno([(0.09, 0.0), (0.13, 0.12)], 8, (0.3, -0.3, 0), "mimbre", tapa_arriba=False)
    for x, y, color in ((0.27, -0.3, "lana"), (0.34, -0.28, "granate"), (0.31, -0.34, "azul")):
        p.pedrusco(0.055, (x, y, 0.12), color, (1, 1, 0.9))


# nombre: (función, tope de triángulos)
PIEZAS = {
    "cesta": (cesta, 150), "cantaro": (cantaro, 150), "taburete": (taburete, 150), "herramientas": (herramientas, 150),
    "haz_lena": (haz_lena, 150), "piedras": (piedras, 150), "mata": (mata, 150),
    "barril": (barril, 500), "pila_lena": (pila_lena, 500), "banco": (banco, 500), "mesa": (mesa, 500),
    "sacos": (sacos, 500), "valla": (valla, 500), "valla_rota": (valla_rota, 500), "poste": (poste, 500),
    "abrevadero": (abrevadero, 500), "tajo": (tajo, 500),
    "carro": (carro, 1500), "puesto_a": (puesto_a, 1500), "puesto_b": (puesto_b, 1500), "telar": (telar, 1500),
}


# --- Salida -------------------------------------------------------------------------------------------------------------
def construir(nombre):
    kit.reset()
    p = Pieza(nombre)
    PIEZAS[nombre][0](p)
    return p.malla(nombre)


def medir(ob, nombre):
    """True si cabe en su presupuesto, no se hunde en el suelo y no tiene ningún color por encima de 0,90."""
    maximo = PIEZAS[nombre][1]
    tris = sum(len(p.vertices) - 2 for p in ob.data.polygons)
    mn = [min(v.co[i] for v in ob.data.vertices) for i in range(3)]
    mx = [max(v.co[i] for v in ob.data.vertices) for i in range(3)]
    claro = max(max(d.color[:3]) for d in ob.data.color_attributes["Color"].data)
    print(f"PIEZA {nombre:14s} {tris:5d} tris (máx {maximo})  x {mn[0]:5.2f}..{mx[0]:5.2f}  y {mn[1]:5.2f}..{mx[1]:5.2f}"
          f"  z {mn[2]:5.2f}..{mx[2]:5.2f}")
    return tris <= maximo and mn[2] > -0.04 and claro <= 0.90


def exportar(ob, nombre):
    EXPORTADOS.mkdir(parents=True, exist_ok=True)
    EN_JUEGO.mkdir(parents=True, exist_ok=True)
    bpy.context.view_layer.update()
    for o in bpy.context.view_layer.objects:
        o.select_set(o == ob)
    ruta = EXPORTADOS / f"poblado_{nombre}_v1.glb"
    bpy.ops.export_scene.gltf(filepath=str(ruta), export_format="GLB", use_selection=True, export_animations=False,
                              export_vertex_color="ACTIVE", export_all_vertex_colors=False)
    shutil.copyfile(ruta, EN_JUEGO / ruta.name)


def hoja():
    """Cada pieza en su casilla, con su nombre y sus triángulos, y el caballero para la escala."""
    PREVIEWS.mkdir(parents=True, exist_ok=True)
    casillas = []
    for nombre in ["caballero"] + list(PIEZAS):
        kit.reset()
        kit.setup_preview(res=800, samples=24, sun=3.6, ambient=1.0)
        antes = set(bpy.data.objects)
        ruta = (PROYECTO / "arte/exportados/caballero/caballero_v3.glb" if nombre == "caballero"
                else EXPORTADOS / f"poblado_{nombre}_v1.glb")
        bpy.ops.import_scene.gltf(filepath=str(ruta))
        nuevos = [o for o in set(bpy.data.objects) - antes if o.type == "MESH"]
        grande = nombre != "caballero" and PIEZAS[nombre][1] > 500
        orto = 2.9 if grande else 1.6
        tris = sum(len(p.vertices) - 2 for o in nuevos for p in o.data.polygons)
        texto = nombre if nombre == "caballero" else f"{nombre} · {tris}"
        cu = bpy.data.curves.new(texto, "FONT")
        cu.body, cu.size, cu.align_x = texto, orto * 0.07, "CENTER"
        cu.materials.append(kit.material("rotulo", "#C9C4B4", rough=1.0, emit=1.0))
        rotulo = bpy.data.objects.new(texto, cu)
        bpy.context.scene.collection.objects.link(rotulo)
        # el rótulo, siempre de cara a la cámara y al pie de la casilla
        az, el = 300.0, 30.0
        cam = kit.camera("cam", az, el, (0, 0, orto * 0.22), dist=30, ortho=orto)
        bpy.context.view_layer.update()
        rotulo.rotation_euler = cam.rotation_euler
        rotulo.location = cam.matrix_world @ Vector((0, -orto * 0.42, -28))
        bpy.context.scene.render.resolution_x = bpy.context.scene.render.resolution_y = 420
        destino = PREVIEWS / f"c_{nombre}.png"
        kit.render(cam, str(destino))
        casillas.append(destino)
    componer(casillas, PREVIEWS / "hoja_kit.png", 6, 420)
    for f in casillas:
        f.unlink()


def componer(rutas, salida, columnas, lado):
    fondo = np.array([0.085, 0.09, 0.105, 1], dtype=np.float32)
    filas = math.ceil(len(rutas) / columnas)
    todo = np.tile(fondo, (filas * lado, columnas * lado, 1))
    for i, ruta in enumerate(rutas):
        img = bpy.data.images.load(str(ruta), check_existing=False)
        a = np.array(img.pixels[:], dtype=np.float32).reshape(lado, lado, 4)
        bpy.data.images.remove(img)
        y = (filas - 1 - i // columnas) * lado  # las imágenes de Blender empiezan por abajo
        x = (i % columnas) * lado
        todo[y:y + lado, x:x + lado, :3] = a[..., :3] * a[..., 3:] + fondo[:3] * (1 - a[..., 3:])
    out = bpy.data.images.new("hoja", columnas * lado, filas * lado, alpha=True)
    out.pixels.foreach_set(todo.ravel())
    out.filepath_raw, out.file_format = str(salida), "PNG"
    out.save()


def main(args):
    pedidas = [a for a in args if a != "hoja"] or ([] if "hoja" in args else list(PIEZAS))
    mal = []
    for nombre in pedidas:
        ob = construir(nombre)
        if not medir(ob, nombre):
            mal.append(nombre)
        exportar(ob, nombre)
    if "hoja" in args or not args:
        hoja()
    print("MAL:", mal if mal else "ninguna")


if __name__ == "__main__":
    main(sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else [])
