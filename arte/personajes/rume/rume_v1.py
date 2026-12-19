"""Los Rumes v1 — molde de la raza (tarea diseno-rumes): un solo script y una tabla de variantes.

Humanoides antiguos que viven bajo tierra, mitad elfo (altos, orejas largas, ropa suave y bordada, magia de la naturaleza),
mitad enano (anchos, manazas, barba, nariz gruesa). Juguetes de madera: cara, orejas y manos llevan veta en el juego.
Todos llevan bordada la llama de la diosa (hilo crema, sin brillo) y alguna seta que brilla en verde azulado.

Un Rume nuevo es una entrada más en VARIANTES. Cada pieza es una función que lee de ahí sus medidas.

Pivotes con los nombres del caballero (salvo la raíz, «Rume») pero en OTRO sitio: piernas, torso y brazos más largos. Los
brazos conservan la dirección de los del caballero, para que sirvan sus clips.
Elementos con muelles (horneados por animaciones_v3.py):
  rig_faldon       túnica; la sobretúnica, la estola y los bordados de abajo llevan su misma piel
  rig_manga_R/L    mangas
  rig_pelo         melena en tiras
  rig_barba        mechones de la barba
  rig_trenzas      las dos trenzas
Pivote para el motor: «baston» (el cayado; animaciones_v3 lo reorienta en cada clave).

Uso:  blender --background --python arte/personajes/rume/rume_v1.py [-- anciano]          # vistas
      blender --background --python arte/personajes/rume/rume_v1.py -- comparativa        # junto a otros personajes (o «trio»: los tres Rumes)
"""
import math
import sys
from pathlib import Path

AQUI = Path(__file__).resolve().parent
PROYECTO = AQUI.parents[2]
sys.path[:0] = [str(AQUI), str(PROYECTO / "arte" / "kit")]
import bpy  # noqa: E402
from mathutils import Vector  # noqa: E402

import kit  # noqa: E402

PREVIEWS = PROYECTO / "arte" / "previews" / "rume"
CARA_S = (0.86, 0.92, 1.07)  # el elipsoide del rostro estándar
FALDON_CADENAS = 16
PLIEGUES = 12
AMPLITUD = 0.013
CAYADO_DIR = (-0.1, -0.05, 1)
CLIPS = ("reposo", "caminar", "correr", "saludar", "hablar", "magia")  # los que haya en clips_rume.py para cada variante
MUELLES = {  # (cada variante, solo los esqueletos que lleva)
    "rig_barba": {"pref": "barba", "rigidez": [0, 0.5, 0.16, 0.1], "amort": 0.1, "grav": 0.4, "colision": "barba", "arrastre": 0.35},
    "rig_trenzas": {"pref": "trenza", "rigidez": [0, 0.5, 0.18, 0.12], "amort": 0.1, "grav": 0.4, "colision": "barba", "arrastre": 0.35},
}

VARIANTES = {
    "anciano": {
        "cadera": 0.32,  # altura de los pivotes de las piernas y del torso
        "encorvado": 5.0,
        "cabeza": (0.0, -0.035, 0.5),  # pivote (marco del torso)
        "cara_z": 0.29,  # centro de la cara sobre ese pivote
        "cara_r": 0.223,
        "hombro": (0.262, 0.0, 0.45),
        "brazo": 0.3,
        "mano": 1.12,
        # perfil del tronco (z, radio x, radio y), de la cintura al cuello; por debajo, el faldón
        "tronco": ((0.16, 0.2, 0.2), (0.27, 0.235, 0.212), (0.38, 0.25, 0.205), (0.46, 0.215, 0.175),
                   (0.515, 0.12, 0.115)),
        "faldon_z": (0.16, -0.285),
        "faldon_r": (0.2, 0.325),
        "hombrera": 0.1, "boca": 0.122, "oreja": 0.2,
        "nariz": 1.2,
        "piel": "#B59A63", "sombra": "#7F6C45",
        "pelo": ("rume_pelo_viejo", "#C9CDB8"),
        "tunica": "musgo", "manga": "musgo_osc", "pierna_x": 0.1, "pliegues": 12,
        "peinado": "largo", "barba": "larga", "ropa": "tunica_larga", "cayado": True,
    },
    "mujer": {
        "cadera": 0.31, "encorvado": 0.0, "cabeza": (0.0, -0.012, 0.485), "cara_z": 0.288, "cara_r": 0.215,
        "hombro": (0.232, 0.0, 0.43), "brazo": 0.29, "mano": 1.0,
        "tronco": ((0.17, 0.172, 0.168), (0.27, 0.198, 0.185), (0.37, 0.22, 0.185), (0.45, 0.19, 0.155), (0.505, 0.1, 0.1)),
        "faldon_z": (0.17, -0.275), "faldon_r": (0.172, 0.335),
        "hombrera": 0.084, "boca": 0.118, "oreja": 0.22, "nariz": 1.0,
        "piel": "#CDB582", "sombra": "#8F7F5B", "pelo": ("rume_pelo", "#5B3F2A"),
        "tunica": "crema", "manga": "crema", "pierna_x": 0.085, "pliegues": 12,
        "peinado": "trenzas", "barba": None, "ropa": "vestido", "cayado": False,
    },
    "artesano": {
        "cadera": 0.27, "encorvado": 0.0, "cabeza": (0.0, -0.02, 0.405), "cara_z": 0.256, "cara_r": 0.21,
        "hombro": (0.288, 0.0, 0.37), "brazo": 0.285, "mano": 1.25,
        "tronco": ((0.1, 0.235, 0.225), (0.2, 0.262, 0.238), (0.3, 0.272, 0.222), (0.385, 0.225, 0.18), (0.435, 0.12, 0.115)),
        "faldon_z": (0.1, -0.115), "faldon_r": (0.235, 0.305),
        "hombrera": 0.118, "boca": 0.118, "oreja": 0.16, "nariz": 1.3,
        "piel": "#B9784A", "sombra": "#815434", "pelo": ("rume_pelo", "#5B3F2A"),
        "tunica": "liquen", "manga": "crema", "pierna_x": 0.12, "pliegues": 12,
        "peinado": "mono", "barba": "corta", "ropa": "tunica_corta", "cayado": False,
    },
}


def _clave(variante):
    return (variante or "anciano").removeprefix("rume_")


def pivotes(variante=None):
    return ["Rume", "torso", "cabeza", "pierna_R", "pierna_L", "hombro_R", "hombro_L", "mano_R", "mano_L"]


def rigs(variante=None):
    v = VARIANTES[_clave(variante)]
    return (["rig_faldon", "rig_manga_R", "rig_manga_L"] + (["rig_pelo"] if v["peinado"] != "mono" else [])
            + (["rig_trenzas"] if v["peinado"] == "trenzas" else []) + (["rig_barba"] if v["barba"] else []))


def medidas(variante=None):
    """Medidas (marco de cada pivote) que leen las colisiones de los muelles en animaciones_v3 y las piezas del kit."""
    v = VARIANTES[_clave(variante)]
    return {
        "cara_c": (0.0, -0.005, v["cara_z"]), "cara_r": v["cara_r"], "cara_s": CARA_S, "pelo_r": v["cara_r"] + 0.008,
        "faldon_z": v["faldon_z"], "faldon_r": v["faldon_r"],
        "zancada": 1.0,  # los clips son propios: giros de las piernas tal cual
        "pierna": ((0, -0.02, -0.75 * v["cadera"]), 0.085),
        "pie": ((0, 0.02, 0.05 - v["cadera"]), (0, -0.12, 0.05 - v["cadera"]), 0.085),
        # perfil que no atraviesan melena, barba y trenzas: de arriba abajo, la media de la elipse del tronco y el faldón
        "tronco_perfil": tuple((z, (a + b) / 2 + 0.01) for z, a, b in reversed(v["tronco"])) + ((v["faldon_z"][1], v["faldon_r"][1]),),
        "barba_grosor": 0.034, "barba_brazo": (0.08, 0.15),  # (radio del brazo con su manga, en el hombro y en la mano)
        "bast_reposo": CAYADO_DIR, "bast_plano": (0, 1, 0),
    }


def _placa(nombre, filas, grosor, mat, padre):
    """Como kit.band (filas de puntos de abajo arriba), pero sin la cara de atrás, que va pegada a la ropa y no se ve:
    la cara de fuera y el canto. Vértices: la rejilla y luego otra igual hacia dentro (solo se usa su borde)."""
    import bmesh
    bm = bmesh.new()
    R, C = len(filas), len(filas[0])
    f = [[bm.verts.new(p) for p in fila] for fila in filas]

    def dentro(p):
        h = Vector((p[0], p[1], 0.0))
        return Vector(p) - h.normalized() * grosor
    d = [[bm.verts.new(dentro(p)) for p in fila] for fila in filas]
    for i in range(R - 1):
        for j in range(C - 1):
            bm.faces.new([f[i][j], f[i][j + 1], f[i + 1][j + 1], f[i + 1][j]])
    for j in range(C - 1):
        bm.faces.new([d[0][j], d[0][j + 1], f[0][j + 1], f[0][j]])
        bm.faces.new([f[-1][j], f[-1][j + 1], d[-1][j + 1], d[-1][j]])
    for i in range(R - 1):
        bm.faces.new([d[i][0], f[i][0], f[i + 1][0], d[i + 1][0]])
        bm.faces.new([f[i][-1], d[i][-1], d[i + 1][-1], f[i + 1][-1]])
    return kit._obj(nombre, bm, mat, parent=padre)


# --- La ropa como superficie: punto (phi desde el frente, positivo a su izquierda; z en el marco del torso) ------------

class Ropa:
    """El tronco (elipses) y, por debajo de la cintura, el faldón con sus pliegues. Todo lo que va encima (sobretúnica,
    estola, ribetes, bordados) se coloca con punto() y toma los pesos de pesos(): se mueve con la tela."""

    def __init__(self, v, torso):
        self.v, self.t = v, torso
        self.za, self.zb = v["faldon_z"]
        self.rig = None

    def radios(self, z):
        p = self.v["tronco"]
        for (z0, a0, b0), (z1, a1, b1) in zip(p, p[1:]):
            if z <= z1:
                f = min(max((z - z0) / (z1 - z0), 0.0), 1.0)
                f = f * f * (3 - 2 * f) * 0.4 + f * 0.6
                return a0 + (a1 - a0) * f, b0 + (b1 - b0) * f
        return p[-1][1:]

    def punto(self, phi, z, sobre=0.0):
        if z >= self.za:
            rx, ry = self.radios(z)
            return Vector(((rx + sobre) * math.sin(phi), 0.005 - (ry + sobre) * math.cos(phi), z))
        tt = (self.za - z) / (self.za - self.zb)
        ra, rb = self.v["faldon_r"]
        r = ra + (rb - ra) * tt ** 1.2 + sobre + AMPLITUD * tt ** 1.5 * math.cos(PLIEGUES * phi)
        return Vector((r * math.sin(phi), 0.005 - r * math.cos(phi), z))

    def peso(self, phi, z):
        return kit.faldon_peso(phi, min(max((self.za - z) / (self.za - self.zb), 0.0), 1.0), FALDON_CADENAS)

    def panel(self, nombre, mat, phis, zs, sobre, grosor=0.008):
        """Pieza de tela pegada a la ropa: filas a las alturas «zs» (de abajo arriba) entre los ángulos «phis» (radianes;
        o una función de z que los da). Toda por encima o toda por debajo de la cintura."""
        filas = [[tuple(self.punto(ph, z, sobre)) for ph in (phis(z) if callable(phis) else phis)] for z in zs]
        ob = _placa(nombre, filas, grosor, mat, self.t)
        if max(zs) <= self.za + 1e-6:
            angulos = [(ph, z) for z in zs for ph in (phis(z) if callable(phis) else phis)]
            kit.piel(ob, self.rig, [self.peso(*angulos[i % len(angulos)]) for i in range(len(ob.data.vertices))])
        return ob

    def hilo(self, nombre, mat, trazo, sobre, grueso=0.0065, afina=False):
        """Bordado en relieve: un cordón que sigue el trazo [(phi, z)...] sobre la tela. Sección en caballete (lo de
        abajo va cosido a la tela y no se ve)."""
        import bmesh
        fino = [tuple(p) for p in kit.suavizar([(a, z, 0) for a, z in trazo], 2)]
        n = len(fino)
        P = [self.punto(a, z, sobre) for a, z, _ in fino]
        bm = bmesh.new()
        aros = []
        for i, p in enumerate(P):
            g = grueso * ((1 - 0.7 * i / (n - 1)) if afina else 1.0)
            t = (P[min(i + 1, n - 1)] - P[max(i - 1, 0)]).normalized()
            fuera = Vector((p.x, p.y, 0)).normalized()
            lado = t.cross(fuera).normalized()
            aros.append([bm.verts.new(q) for q in (p - lado * g - fuera * 0.004, p + fuera * g, p + lado * g - fuera * 0.004)])
        for a, b in zip(aros, aros[1:]):
            for k in (0, 1):
                fc = bm.faces.new([a[k], a[k + 1], b[k + 1], b[k]])
                fc.normal_update()
                if fc.normal.dot(Vector((a[1].co.x, a[1].co.y, 0))) < 0:
                    fc.normal_flip()
        ob = kit._obj(nombre, bm, mat, parent=self.t)
        if max(z for _, z, _ in fino) <= self.za + 1e-6:
            kit.piel(ob, self.rig, [self.peso(*fino[i // 3][:2]) for i in range(len(ob.data.vertices))])
        return ob

    def llama(self, nombre, mat, phi, z, alto, sobre):
        """La llama de la diosa, rellena a hilo: gota de punta vencida, con una lengua a cada lado."""
        r = abs(self.punto(0, z).y)
        for k, (dx, dz, esc, lado) in enumerate(((0, 0, 1.0, 1), (-0.3, -0.05, 0.55, -1), (0.32, -0.08, 0.5, 1))):
            filas = [(0.0, 0.1), (0.2, 0.25), (0.42, 0.23), (0.66, 0.13), (1.0, 0.012)]
            h = alto * esc
            zs = [z + dz * alto + f * h for f, _ in filas]

            def phis(zz, h=h, z0=zs[0], dx=dx, lado=lado):
                f = (zz - z0) / h
                w = next((a[1] + (b[1] - a[1]) * (f - a[0]) / (b[0] - a[0]) for a, b in zip(filas, filas[1:])
                          if f <= b[0] + 1e-6), 0.012)
                c = dx * alto + lado * h * 0.12 * math.sin(f * 3.4)
                return [phi + (c + s * w * h) / r for s in (-1, 0, 1)]
            self.panel(f"{nombre}_{k}", mat, phis, zs, sobre + 0.002 * (k == 0), grosor=0.005)


# --- Piezas -------------------------------------------------------------------------------------------------------------

def _seta(nombre, padre, pie, eje, alto, radio, m, rig=None, peso=None):
    """Seta: pie, sombrero redondo de borde y motas luminosos (la cámara la mira desde arriba: con la luz solo en las
    láminas no se vería) y láminas que también brillan. «pie» y «eje», en el marco del padre."""
    import bmesh
    eje = Vector(eje).normalized()
    cima = Vector(pie) + eje * alto
    piezas = [kit.tube(nombre + "_pie", [Vector(pie) - eje * 0.008, cima], [radio * 0.32, radio * 0.24], m["seta"], sides=4,
                       parent=padre)]
    q = eje.to_track_quat("Z", "X")
    n = 9 if radio > 0.03 else 7

    def casco(suf, mat, aros, cierre=None, fondo=False):
        bm = bmesh.new()
        vs = [[bm.verts.new(cima + q @ Vector((radio * r * math.cos(2 * math.pi * k / n),
                                              radio * r * math.sin(2 * math.pi * k / n), radio * z)))
               for k in range(n)] for r, z in aros]
        for a, b in zip(vs, vs[1:]):
            for k in range(n):
                bm.faces.new([a[k], a[(k + 1) % n], b[(k + 1) % n], b[k]])
        if cierre is not None:
            tapa = bm.verts.new(cima + eje * radio * cierre)
            for k in range(n):
                bm.faces.new([vs[-1][k], vs[-1][(k + 1) % n], tapa])
        if fondo:
            bm.faces.new(list(reversed(vs[0])))
        piezas.append(kit._obj(nombre + suf, bm, mat, parent=padre))
    casco("_luz", m["seta_luz"], ((0.94, -0.06), (1.0, 0.04), (0.93, 0.3)), fondo=True)
    casco("_sombrero", m["seta"], ((0.93, 0.3), (0.62, 0.66)), cierre=0.84)
    bm = bmesh.new()  # motas: piramidillas sobre el sombrero
    for k in range(4):
        a = 2 * math.pi * k / 4 + 0.6
        e = Vector((math.cos(a), math.sin(a), 0.9)).normalized()
        c0 = Vector((0.66 * math.cos(a), 0.66 * math.sin(a), 0.62))
        u = e.orthogonal().normalized()
        w = e.cross(u)
        base = [bm.verts.new(cima + q @ (radio * (c0 + 0.17 * (u * math.cos(b) + w * math.sin(b)))))
                for b in (0, math.pi / 2, math.pi, 3 * math.pi / 2)]
        punta = bm.verts.new(cima + q @ (radio * (c0 + e * 0.12)))
        for i in range(4):
            bm.faces.new([base[i], base[(i + 1) % 4], punta])
    piezas.append(kit._obj(nombre + "_motas", bm, m["seta_luz"], parent=padre))
    if rig is not None:
        for ob in piezas:
            kit.piel(ob, rig, [peso] * len(ob.data.vertices))
    return piezas


def _piernas(v, root, m):
    corta = v["ropa"] == "tunica_corta"  # enseña las botas enteras
    for lado, s in (("R", -1), ("L", 1)):
        p = kit.empty(f"pierna_{lado}", loc=(v["pierna_x"] * s, 0, v["cadera"]), parent=root)
        z = -v["cadera"]
        if corta:
            kit.cylinder(f"pantalon_{lado}", 0.088, 0.09, 0.14, m["musgo_osc"], segments=6, loc=(0, 0, -0.06), parent=p)
            kit.cylinder(f"bota_cana_{lado}", 0.078, 0.092, 0.11, m["cuero"], segments=6, loc=(0, 0, z + 0.1), parent=p)
            kit.cylinder(f"bota_vuelta_{lado}", 0.1, 0.104, 0.034, m["hilo_cobre"], segments=6, loc=(0, 0, z + 0.152), parent=p)
        else:
            kit.cylinder(f"pantalon_{lado}", 0.07, 0.062, -z - 0.08, m["musgo_osc"], segments=6, loc=(0, 0, (z + 0.08) / 2), parent=p)
        g = 1.18 if corta else 1.0
        kit.sphere(f"bota_{lado}", 0.075 * g, m["cuero"], u=6 if corta else 5, v=4, loc=(0, -0.045, z + 0.045 * g),
                   scale=(0.85, 1.45, 0.6), parent=p)
        for vv in p.children[-1].data.vertices:  # suela plana
            vv.co.z = max(vv.co.z, -0.075 * g)


def _tunica(v, t, ropa, M, m, bajo="hilo_cobre", pecho=46, filas=4):
    """El faldón y lo que se ve del tronco («pecho»: grados a cada lado del frente; 180, entero)."""
    fal, ropa.rig = kit.faldon(t, M, m[v["tunica"]], nombre="tunica_faldon", pliegues=PLIEGUES, amplitud=AMPLITUD,
                               cadenas=FALDON_CADENAS)
    _borrar_tapado(fal, 62 if pecho < 180 else 360)
    n = 7 if pecho < 180 else 25
    g = [math.radians(-pecho + 2 * pecho * k / (n - 1)) for k in range(n)]
    alto = v["tronco"][-1][0]
    ropa.panel("tunica_pecho", m[v["tunica"]], g, [ropa.za + (alto - 0.012 - ropa.za) * k / filas for k in range(filas + 1)], 0.002)
    # bajo: ribete de cobre
    vuelta = [2 * math.pi * k / 36 for k in range(37)]
    ropa.panel("tunica_bajo", m[bajo], vuelta, [ropa.zb + 0.001, ropa.zb + 0.026], 0.006, 0.014)
    return fal


def _borrar_tapado(fal, visible):
    """Quita del faldón las caras que nunca se ven: las de dentro de la campana (menos el bajo) y las que tapa la sobretúnica (más allá de «visible» grados).
    Los vértices se quedan: comprobar_choques.py mide la tela con ellos."""
    import bmesh
    bm = bmesh.new()
    bm.from_mesh(fal.data)
    n, aros = fal["puntos"], fal["aros"]
    fuera = []
    for f in bm.faces:
        idx = [v.index for v in f.verts]
        aro = max(i // 2 // n for i in idx)
        por_dentro = all(i % 2 for i in idx)
        angulos = [abs((i // 2 % n + n / 2) % n - n / 2) / n * 360 for i in idx]
        if (por_dentro and aro < aros - 1) or (min(angulos) > visible and aro < aros - 2) or aro == 0:
            fuera.append(f)
    bmesh.ops.delete(bm, geom=fuera, context="FACES_ONLY")
    bm.to_mesh(fal.data)
    bm.free()


def _sobretunica(v, t, ropa, m):
    """Abierta por delante, de los hombros a media pierna: deja ver la túnica y la estola."""
    g = math.radians
    bajo = ropa.zb + 0.085

    def phis(z, n=21):
        a = g(30) if z > ropa.za else g(30 + 22 * (ropa.za - z) / (ropa.za - ropa.zb))
        return [a + (2 * math.pi - 2 * a) * k / (n - 1) for k in range(n)]
    abajo = [bajo + (ropa.za - bajo) * k / 4 for k in range(5)]
    arriba = [ropa.za, 0.26, 0.36, 0.44, 0.49]
    ropa.panel("sobre_falda", m["musgo_osc"], lambda z: phis(z, 29), abajo, 0.016, 0.012)
    ropa.panel("sobre_cuerpo", m["musgo_osc"], phis, arriba, 0.016, 0.012)
    ropa.panel("sobre_bajo", m["hilo_cobre"], lambda z: phis(z, 29), [bajo - 0.004, bajo + 0.02], 0.022, 0.016)
    for s in (-1, 1):  # cantos de delante, ribeteados de arriba abajo
        def canto(z, s=s):
            a = phis(z)[0]
            return sorted([s * (a - 0.02), s * (a + 0.07)])
        ropa.panel(f"sobre_canto_falda_{s}", m["hilo_cobre"], canto, abajo, 0.022, 0.014)
        ropa.panel(f"sobre_canto_cuerpo_{s}", m["hilo_cobre"], canto, arriba, 0.022, 0.014)


def _raiz_bordada(ropa, nombre, mat, phi, z0, z1, sobre, ancho, ramas):
    """Bordado de raíz: un tronco ondulado que sube de z0 a z1 y ramas que salen a un lado y a otro."""
    def eje(f):
        return phi + ancho * 0.16 * math.sin(f * 7.0), z0 + (z1 - z0) * f
    ropa.hilo(f"{nombre}_eje", mat, [eje(k / 4) for k in range(5)], sobre, 0.009, afina=True)
    for k in range(ramas):
        f = 0.12 + 0.7 * k / max(ramas - 1, 1)
        s = 1 if k % 2 else -1
        a, z = eje(f)
        largo = ancho * (1 - 0.45 * f)
        dz = (z1 - z0) * 0.2
        ropa.hilo(f"{nombre}_rama_{k}", mat, [(a, z), (a + s * largo * 0.5, z + dz * 0.25), (a + s * largo * 0.9, z + dz * 0.8),
                                              (a + s * largo * 0.75, z + dz * 1.25)], sobre, 0.0075, afina=True)


def _estola(v, t, ropa, m):
    """Dos caídas crema a los lados del pecho, hasta las espinillas, con raíces bordadas y la llama de la diosa abajo."""
    fin = ropa.zb + 0.06
    for s in (-1, 1):
        def ancho(z, s=s, w=0.042):
            r = abs(ropa.punto(0, z).y)
            c = s * 0.058 / r
            return sorted([c - w / r, c, c + w / r])
        ropa.panel(f"estola_falda_{s}", m["crema"], ancho, [fin + (ropa.za - fin) * k / 5 for k in range(6)], 0.012, 0.008)
        ropa.panel(f"estola_pecho_{s}", m["crema"], ancho, [ropa.za, 0.25, 0.34, 0.42, 0.48], 0.012, 0.008)
        r = abs(ropa.punto(0, fin).y)
        c = s * 0.058 / r
        ropa.panel(f"estola_remate_{s}", m["musgo_osc"], lambda z, f=ancho: f(z), [fin - 0.002, fin + 0.06, fin + 0.12], 0.016, 0.008)
        ropa.llama(f"llama_estola_{s}", m["hilo_crema"], c, fin + 0.018, 0.092, 0.021)
        for k, z in enumerate((fin - 0.004, fin + 0.122)):
            ropa.panel(f"estola_galon_{s}_{k}", m["hilo_cobre"], ancho, [z, z + 0.014], 0.021, 0.01)
        _raiz_bordada(ropa, f"estola_raiz_{s}", m["hilo_cobre"], s * 0.058 / 0.27, fin + 0.145, ropa.za - 0.03, 0.016, 0.12, 4)


def _espalda(ropa, m):
    """En la espalda (se ve mucho con esta cámara), por debajo de la melena: la llama grande entre dos raíces que trepan."""
    fin = ropa.zb + 0.125
    for k, a in enumerate((-0.62, 0.62)):
        _raiz_bordada(ropa, f"espalda_raiz_{k}", m["hilo_cobre"], math.pi + a, fin, ropa.za - 0.03, 0.022, 0.26, 5)
    ropa.llama("llama_espalda", m["hilo_crema"], math.pi, fin + 0.03, 0.22, 0.02)


def _cinturon(t, ropa, m, bolsa=True):
    n = 24
    filas = []
    for dz in (-0.026, 0.028):
        filas.append([tuple(ropa.punto(2 * math.pi * k / n, ropa.za) + Vector((math.sin(2 * math.pi * k / n) * 0.032,
                                                                             -math.cos(2 * math.pi * k / n) * 0.032, dz)))
                      for k in range(n + 1)])
    _placa("cinturon", filas, 0.025, m["cuero"], t)
    y = ropa.punto(0, ropa.za).y - 0.034
    kit.cylinder("hebilla", 0.04, 0.04, 0.014, m["cobre"], segments=8, loc=(0, y, ropa.za), rot=(90, 0, 0), parent=t)
    largo = 0.085
    if bolsa:  # a su izquierda
        p = ropa.punto(math.radians(62), ropa.za, 0.06)
        kit.sphere("bolsa", 0.05, m["cuero"], u=5, v=4, loc=(p.x, p.y, ropa.za - largo * 0.7), scale=(1, 0.8, 1.1), parent=t)
        kit.cylinder("bolsa_boca", 0.022, 0.032, 0.02, m["cobre"], segments=7, loc=(p.x, p.y, ropa.za - 0.008), parent=t)


def _brazos(v, t, m):
    remangado = v["ropa"] == "tunica_corta"
    hx, hy, hz = v["hombro"]
    largo = v["brazo"]
    for lado, s, rr in (("R", -1, (-10, 12, 0)), ("L", 1, (-10, -12, 0))):
        h = kit.empty(f"hombro_{lado}", loc=(hx * s, hy, hz), rot=rr, parent=t)
        kit.sphere(f"hombrera_{lado}", v["hombrera"], m[v["manga"]], u=5, v=4, loc=(0.002 * s, 0, -0.012), scale=(1.0, 1.0, 0.95), parent=h)
        z0, baja = 0.02, largo - 0.049
        ra, rb, amp, pl = 0.8 * v["hombrera"], v["boca"], 0.008, 4
        if remangado:
            baja, ra, amp = 0.135, 0.9 * v["hombrera"], 0.003
            kit.cylinder(f"antebrazo_{lado}", 0.058, 0.066, 0.17, m["piel"], segments=6, loc=(0.11 * largo * s, 0, -largo + 0.11), parent=h)
        manga = kit.manga(h, lado, m[v["manga"]], ra, rb, baja, z0, radio_min=0.078, pliegues=pl, amplitud=amp, puntos=12)
        rig = manga.parent
        _sin_reverso(manga)
        # puño: galón ancho de cobre en la boca, con la misma piel que el último aro de la manga
        n, cx = 12, 0.02 * s

        def punto(phi, tt, sobre):
            r = ra + (rb - ra) * tt ** 1.3 + amp * tt ** 1.5 * math.cos(pl * phi) + sobre
            return (cx + r * math.sin(phi), -r * math.cos(phi), z0 - baja * tt)
        for nom, mat, tts, so in ((("puno", m["crema"], (0.7, 1.03), 0.014),) if remangado else
                                      (("puno", m["hilo_cobre"], (0.86, 1.015), 0.006),
                                       ("puno_cinta", m["musgo" if v["manga"] == "crema" else "crema"], (0.66, 0.75), 0.005))):
            # (anillo: el aro se centra en el origen; se construye sin desplazar y se mueve)
            ob = kit.anillo(f"{nom}_{lado}", [[(punto(2 * math.pi * k / n, tt, so)[0] - cx, *punto(2 * math.pi * k / n, tt, so)[1:])
                                              for k in range(n)] for tt in tts], 0.014, mat, radial=True, loc=(cx, 0, 0), parent=h)
            pesos = []
            for i in range(len(ob.data.vertices)):
                r, c = divmod(i // 2, n)
                u = c / n * 6
                k0, f = int(u) % 6, u - int(u)
                d = {}
                for k, wk in ((k0, 1 - f), ((k0 + 1) % 6, f)):
                    for b, w in kit.tienda(min(tts[r], 1.0) * 2, 2).items():
                        d[f"manga{lado}{k}_{b}"] = d.get(f"manga{lado}{k}_{b}", 0) + wk * w
                pesos.append(d)
            kit.piel(ob, rig, pesos)
            _sin_reverso(ob)
        # la mano, en la misma dirección que la del caballero: (0,02, 0, -0,165) alargado
        mano = kit.empty(f"mano_{lado}", loc=(0.12 * largo * s, 0, -largo), parent=h)
        _mano(mano, lado, s, v["mano"], m["piel"], v["cayado"] and lado == "R")


def _borrar(ob, si):
    """Borra las caras cuyo centro (marco de la malla) cumple la condición."""
    import bmesh
    bm = bmesh.new()
    bm.from_mesh(ob.data)
    bmesh.ops.delete(bm, geom=[f for f in bm.faces if si(f.calc_center_median())], context="FACES")
    bm.to_mesh(ob.data)
    bm.free()


def _sin_reverso(ob):
    """Borra las caras de dentro de un kit.anillo radial o de kit.tiras_pelo (índice impar = por dentro). Los materiales se
    exportan a doble cara: por dentro se sigue viendo tela."""
    import bmesh
    bm = bmesh.new()
    bm.from_mesh(ob.data)
    bmesh.ops.delete(bm, geom=[f for f in bm.faces if all(v.index % 2 for v in f.verts)], context="FACES_ONLY")
    bm.to_mesh(ob.data)
    bm.free()


def _mano(p, lado, s, e, mat, cierra):
    """Manaza de madera: palma redondeada y cuatro dedos gruesos. «cierra»: sobre el cayado."""
    kit.cylinder(f"muneca_{lado}", 0.036 * e, 0.04 * e, 0.07, mat, segments=6, loc=(0, 0, 0.05), parent=p)
    kit.sphere(f"palma_{lado}", 0.056 * e, mat, u=6, v=5, loc=(0, 0, -0.004), scale=(1.0, 0.78, 0.95), parent=p)
    for k in range(3):
        x = (k - 1) * 0.034 * e
        if cierra:
            ruta = [(x, -0.022, -0.034), (x, -0.07, -0.038), (x * 0.95, -0.09, -0.004), (x * 0.9, -0.066, 0.026)]
        else:  # relajados, algo doblados
            ruta = [(x, -0.008, -0.036), (x * 1.12, -0.018, -0.072), (x * 1.15, -0.04, -0.098), (x * 1.05, -0.064, -0.104)]
        kit.tube(f"dedo_{lado}_{k}", [tuple(c * e for c in q) for q in ruta], [0.02 * e, 0.0205 * e, 0.02 * e, 0.013 * e], mat,
                 sides=6, estable=True, parent=p)
    if cierra:
        ruta = [(0.034, -0.012, 0.0), (0.068, -0.044, 0.01), (0.048, -0.084, 0.018), (0.012, -0.096, 0.022)]
    else:
        ruta = [(-0.036 * s, -0.016, 0.0), (-0.066 * s, -0.036, -0.02), (-0.066 * s, -0.056, -0.046)]
    kit.tube(f"pulgar_{lado}", [tuple(c * e for c in q) for q in ruta], [0.021 * e, 0.021 * e, 0.018 * e, 0.012 * e][:len(ruta)],
             mat, sides=6, estable=True, parent=p)


def _cabeza(v, t, M, m):
    c = kit.empty("cabeza", loc=v["cabeza"], parent=t)
    C, R = Vector(M["cara_c"]), v["cara_r"]
    kit.cylinder("cuello", 0.085, 0.07, 0.12, m["piel"], segments=8, loc=(0, 0, 0.03), parent=c)
    kit.rostro(c, tuple(C), R, CARA_S, m["piel"], m["sombra"], barbilla=False)
    _borrar(bpy.data.objects["cara"], lambda p: p.y > 0.02 and p.z < 0.03)  # la nuca, siempre bajo la melena o el cuello
    # nariz tallada: puente ancho y punta gruesa y redonda, entre las dos sombras
    e = v["nariz"]
    yf = C.y - R * CARA_S[1]
    kit.tube("nariz", [(0, yf + 0.014, C.z + 0.052), (0, yf - 0.006, C.z + 0.026), (0, yf - 0.02 * e, C.z - 0.004),
                       (0, yf - 0.022 * e, C.z - 0.034)], [0.014, 0.021 * e, 0.026 * e, 0.022 * e], m["piel"], sides=7, parent=c)
    kit.sphere("nariz_punta", 0.036 * e, m["piel"], u=6, v=4, loc=(0, yf - 0.026 * e, C.z - 0.04), scale=(1.08, 0.95, 0.9), parent=c)
    for s in (-1, 1):
        kit.sphere(f"nariz_ala_{s}", 0.021 * e, m["piel"], u=5, v=4, loc=(0.031 * e * s, yf - 0.002, C.z - 0.05), parent=c)
    for s in (-1, 1):
        _oreja(c, C, R, s, v["oreja"], m)
    return c


def _oreja(c, C, R, s, largo, m):
    """Larga y picuda: hacia fuera, hacia arriba y algo hacia atrás; con el hueco pintado en la madera oscura."""
    base = Vector((s * (R * CARA_S[0] - 0.016), C.y + 0.016, C.z + 0.004))
    d = Vector((s * 0.83, 0.3, 0.42)).normalized()
    arriba = Vector((0, 0, 1))
    ruta = [base, base + d * largo * 0.2 + arriba * 0.006, base + d * largo * 0.48 + arriba * 0.008, base + d * largo * 0.78,
            base + d * largo * 1.08 + arriba * 0.016]
    # sección plana: ancha hacia arriba y abajo, fina de delante atrás
    radios = [0.034, 0.05, 0.044, 0.024, 0.002]
    _hoja(f"oreja_{s}", ruta, radios, 0.3, m["piel"], c)
    frente = Vector((0.1 * s, -1, 0.1)).normalized()
    _hoja(f"oreja_hueco_{s}", [p + frente * (0.3 * r + 0.0005) for p, r in zip(ruta[1:], radios[1:])],
          [0.024, 0.026, 0.013, 0.001], 0.16, m["sombra"], c)
    if s < 0:  # aro de cobre en la derecha
        p = ruta[1] - arriba * 0.052
        kit.tube("aro", [p + Vector((0.016 * math.sin(a), 0, -0.018 * math.cos(a))) for a in
                         [2 * math.pi * k / 8 for k in range(10)]], [0.005] * 10, m["cobre"], sides=4, estable=True, parent=c)


def _hoja(nombre, ruta, radios, plano, mat, padre):
    """Tubo aplastado de delante atrás (orejas): la sección es alta (z) y fina (y)."""
    import bmesh
    n = 8
    bm = bmesh.new()
    P = [Vector(p) for p in ruta]
    aros = []
    for i, p in enumerate(P):
        t = (P[min(i + 1, len(P) - 1)] - P[max(i - 1, 0)]).normalized()
        alto = (Vector((0, 0, 1)) - t * t.z).normalized()
        fino = t.cross(alto)
        aros.append([bm.verts.new(p + radios[i] * (math.sin(2 * math.pi * k / n) * alto + plano * math.cos(2 * math.pi * k / n) * fino))
                     for k in range(n)])
    for a, b in zip(aros, aros[1:]):
        for k in range(n):
            bm.faces.new([a[k], a[(k + 1) % n], b[(k + 1) % n], b[k]])
    bm.faces.new(aros[0])
    bm.faces.new(aros[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return kit._obj(nombre, bm, mat, parent=padre)


def _pelo_anciano(c, M, m):
    """Coronilla despejada; la melena nace de una franja alrededor y cae por la espalda. Diadema de cobre y cejas."""
    C, R = Vector(M["cara_c"]), M["cara_r"]
    _sin_reverso(kit.tiras_pelo(c, M, m["pelo"], 15, 74, lambda d: -0.17 + 0.13 * d ** 2, abre=0.085, nombre="melena",
                   arco=(52, 68, 86, 102), grosor=0.014))
    z = 0.118
    rr = R * math.sqrt(1 - (z / (R * CARA_S[2])) ** 2) + 0.008
    vuelta = [math.radians(-84 + 168 * k / 12) for k in range(13)]  # por detrás la tapa la melena
    kit.tube("diadema", [(rr * CARA_S[0] * math.sin(a), C.y - rr * CARA_S[1] * math.cos(a), C.z + z) for a in vuelta],
             [0.0105] * 13, m["cobre"], sides=4, squash=(1, 1), estable=True, parent=c)
    yf = C.y - rr * CARA_S[1] - 0.004
    kit.prism("diadema_hoja", [(0, 0.062), (0.018, 0.026), (0.012, -0.012), (0, -0.022), (-0.012, -0.012), (-0.018, 0.026)], 0.012,
              m["cobre"], loc=(0, yf + 0.004, C.z + z), rot=(-28, 0, 0), parent=c)


def _cejas(c, M, m, e=1.0, sube=0.0):
    C, R = Vector(M["cara_c"]), M["cara_r"]
    for s in (-1, 1):  # cejas pobladas, caídas hacia las sienes
        ruta = [kit.en_cabeza(tuple(C), R, CARA_S, s * a, C.z + dz, so) for a, dz, so in
                ((9, 0.046 + sube, 0.012), (24, 0.06, 0.018), (40, 0.052, 0.02), (54, 0.026, 0.026))]
        kit.tube(f"ceja_{s}", [(x + C.x, y + C.y, zz) for x, y, zz in ruta], [0.012 * e, 0.018 * e, 0.016 * e, 0.004], m["pelo"], sides=6,
                 squash=(1, 0.8), estable=True, parent=c)


def _cadenas_pelo(c, rig_nombre, pref, cad, tiras):
    """Esqueleto de muelles para mechones: «cad» {<pref><k>: 4 puntos} y «tiras» [(malla de kit.tube, k, ruta)]. Da la piel a
    las tiras y devuelve (rig, pesos(p, k)): los pesos de un punto suelto sobre la cadena k, para colgar adornos."""
    rig, _ = kit.armadura(rig_nombre, cad, parent=c)

    def pesos(p, k):
        pts = [Vector(q) for q in cad[f"{pref}{k}"]]
        mejor = (1e9, 0.0)
        for i, (a, b) in enumerate(zip(pts, pts[1:])):
            f = min(max((p - a).dot(b - a) / (b - a).length_squared, 0.0), 1.0)
            d = (a + (b - a) * f - p).length
            if d < mejor[0]:
                mejor = (d, i + f)
        return {f"{pref}{k}_{i}": w for i, w in kit.tienda(mejor[1], 3).items()}
    for ob, k, ruta in tiras:
        lados = ob["lados"]
        kit.piel(ob, rig, [pesos(Vector(ruta[min(i // lados, len(ruta) - 1)]), k) for i in range(len(ob.data.vertices))])
    return rig, pesos


def _bigote(c, M, m):
    C, R = Vector(M["cara_c"]), M["cara_r"]
    yf = C.y - R * CARA_S[1]
    for s in (-1, 1):
        ruta = kit.suavizar([(0.008 * s, yf - 0.016, C.z - 0.084), (0.055 * s, yf - 0.03, C.z - 0.1),
                             (0.1 * s, yf - 0.006, C.z - 0.135), (0.13 * s, yf + 0.004, C.z - 0.18)], 2)
        kit.tube(f"bigote_{s}", ruta, [0.018, 0.025, 0.028, 0.026, 0.021, 0.013, 0.003], m["pelo"], sides=4, estable=True, parent=c)


def _barba_corta(c, M, v, m):
    """Corta, ancha y cuadrada: mechones gruesos cortados a la misma altura."""
    C, R = Vector(M["cara_c"]), M["cara_r"]
    cad, tiras = {}, []
    n = 13
    for k in range(n):
        u = -1 + 2 * k / (n - 1)
        capa = 0.012 if k % 2 else 0.0
        zi = -0.078 + 0.08 * abs(u) ** 1.6
        p0 = Vector(kit.en_cabeza(tuple(C), R, CARA_S, 84 * u, C.z + zi, 0.004)) + Vector((C.x, C.y, 0))
        y = -0.278 - v["cabeza"][1] + 0.075 * abs(u) ** 2.5 - capa
        fin = C.z - 0.365 + 0.05 * abs(u) ** 3 + (0.012 if k % 2 else 0)
        ruta = [p0, Vector((p0.x * 1.02, min(p0.y - 0.03, y + 0.05), C.z - 0.16)), Vector((0.175 * u, y, C.z - 0.25)),
                Vector((0.165 * u, y - 0.006, fin))]
        todos = kit.suavizar(ruta, 2)
        fina = [todos[i] for i in (0, 1, 2, 4, 6)]
        ob = kit.tube(f"barba_{k}", fina, [0.026, 0.034, 0.037, 0.036, 0.024], m["pelo"], sides=4, squash=(1.0, 0.72), estable=True,
                      parent=c)
        cad[f"barba{k}"] = [tuple(ruta[0]), tuple(ruta[1]), tuple(ruta[2]), tuple(ruta[3])]
        tiras.append((ob, k, fina))
    _bigote(c, M, m)
    rig, pesos = _cadenas_pelo(c, "rig_barba", "barba", cad, tiras)
    for k in (3, 9):  # dos mechones con su anillo
        p = Vector(tiras[k][2][-1]) + Vector((0, 0, 0.055))
        aro = [(p.x + 0.044 * math.sin(a), p.y - 0.036 * math.cos(a), p.z) for a in [2 * math.pi * i / 8 for i in range(10)]]
        ob = kit.tube(f"barba_anillo_{k}", aro, [0.011] * 10, m["cobre"], sides=4, estable=True, parent=c)
        kit.piel(ob, rig, [pesos(p, k)] * len(ob.data.vertices))


def _pelo_mono(c, M, m):
    """Pelo corto, tirante hacia un moño alto atravesado por un punzón de cobre."""
    C, R = Vector(M["cara_c"]), M["cara_r"]
    kit.cabellera("casquete", c, M, m["pelo"], nuca=122, patillas=96, flequillo=44, ancho_cara=64)
    sx, sy, sz = M["cara_s"]
    cima = C + Vector((0, 0.075, M["pelo_r"] * sz * 0.96))
    for k, ph in enumerate((-62, -38, -13, 13, 38, 62, 100, 130, 160, 200, 230, 260)):  # mechones peinados hacia el moño
        a = math.radians(ph)
        th0 = math.radians(46 if abs(ph) < 64 else 112)
        ruta = []
        for i in range(4):
            f = i / 3
            d = Vector((math.sin(th0) * math.sin(a), -math.sin(th0) * math.cos(a), math.cos(th0))).lerp(
                Vector((0, 0.36, 0.93)), f).normalized()
            q = (M["pelo_r"] + 0.004)
            ruta.append(C + Vector((d.x * sx, d.y * sy, d.z * sz)) * q)
        kit.tube(f"mechon_{k}", ruta, [0.016, 0.034, 0.03, 0.02], m["pelo"], sides=4, squash=(1.0, 0.5), parent=c)
    kit.sphere("mono", 0.068, m["pelo"], u=6, v=4, loc=cima + Vector((0, 0.01, 0.03)), scale=(1, 1, 0.85), parent=c)
    kit.tube("mono_cinta", [cima + Vector((0.05 * math.sin(a), 0.01 + 0.05 * math.cos(a), -0.012)) for a in
                            [2 * math.pi * k / 10 for k in range(12)]], [0.012] * 12, m["cobre"], sides=4, estable=True, parent=c)
    kit.tube("mono_punzon", [cima + Vector((-0.13, -0.01, 0.0)), cima + Vector((0.1, 0.02, 0.055)), cima + Vector((0.13, 0.024, 0.065))],
             [0.004, 0.009, 0.014], m["cobre"], sides=4, parent=c)


def _pelo_trenzas(c, v, M, m):
    """Raya en medio, melena corta a la nuca y dos trenzas enormes que caen por delante de los hombros hasta la cintura."""
    C, R = Vector(M["cara_c"]), M["pelo_r"]
    sx, sy, sz = M["cara_s"]
    kit.cabellera("casquete", c, M, m["pelo"], nuca=125, patillas=100, flequillo=40, ancho_cara=62)
    _borrar(bpy.data.objects["casquete"], lambda p: p.y > 0.03 and p.z < 0.15)  # lo tapan las tiras
    _sin_reverso(kit.tiras_pelo(c, M, m["pelo"], 11, 106, lambda d: 0.045 + 0.02 * d, abre=0.0, nombre="melena",
                                arco=(22, 52, 82, 108), grosor=0.014))
    for s in (-1, 1):
        for k, (th1, ph1, g) in enumerate(((48, 22, 0.03), (62, 46, 0.034), (58, 78, 0.034))):  # de la raya a la oreja
            ruta = []
            for th, ph in ((8 + 6 * k, 10 + 35 * k), (th1 * 0.62, ph1 * 0.8 + 14), (th1, ph1 + 18), (88, 76 + 6 * k)):
                a, b = math.radians(th), math.radians(ph)
                ruta.append(C + Vector((s * math.sin(a) * math.sin(b) * sx, -math.sin(a) * math.cos(b) * sy, math.cos(a) * sz))
                            * (R + 0.012))
            todos = kit.suavizar(ruta, 2)
            elegidos = (0, 2, 3, 4, 6)
            kit.tube(f"flequillo_{s}_{k}", [todos[i] for i in elegidos],
                     [kit.interpolar([g * 0.5, g, g, g * 0.75], 2)[i] for i in elegidos], m["pelo"], sides=4,
                     squash=(1.0, 0.5), estable=True, parent=c)
    # trenzas: gajos alternos, montados unos sobre otros
    cad, piezas, tiras = {}, [], []
    for i, s in enumerate((-1, 1)):
        y_pecho = -0.262 - v["cabeza"][1]
        eje = [Vector((s * 0.178, C.y - 0.03, C.z - 0.03)), Vector((s * 0.2, C.y - 0.105, C.z - 0.16)),
               Vector((s * 0.155, y_pecho + 0.02, C.z - 0.31)), Vector((s * 0.125, y_pecho, C.z - 0.6))]
        cad[f"trenza{i}"] = [tuple(p) for p in eje]
        fina = kit.suavizar(eje, 5)
        n = len(fina)
        for h in (0, 1):  # dos cabos gruesos, retorcidos uno sobre otro
            ruta, radios = [], []
            for j, p in enumerate(fina):
                f, a = j / (n - 1), s * (j * 1.02 + math.pi * h)
                g = 0.047 * (1 - 0.3 * f)
                ruta.append(p + Vector((g * 0.74 * math.cos(a), g * 0.62 * math.sin(a), 0)))
                radios.append(g)
            tiras.append((kit.tube(f"trenza_{i}_{h}", ruta, radios, m["pelo"], sides=4, estable=True, parent=c), i, fina))
        fin = eje[-1]
        for nom, dz, rr in (("a", 0.012, 0.05), ("b", 0.33, 0.072)):
            q = fin + Vector((0, 0, dz)) if nom == "a" else fina[int(len(fina) * 0.36)]
            aro = [(q.x + rr * math.sin(a), q.y - rr * 0.85 * math.cos(a), q.z) for a in [2 * math.pi * k / 8 for k in range(10)]]
            piezas.append((kit.tube(f"trenza_anillo_{i}_{nom}", aro, [0.014] * 10, m["cobre"], sides=3, estable=True, parent=c), i, q))
        piezas.append((kit.tube(f"trenza_punta_{i}", [fin + Vector((0, 0, 0.01)), fin - Vector((0, 0, 0.03)), fin - Vector((0, 0, 0.085))],
                                [0.036, 0.042, 0.004], m["pelo"], sides=4, parent=c), i, fin))
    rig, pesos = _cadenas_pelo(c, "rig_trenzas", "trenza", cad, tiras)
    for ob, i, p in piezas:
        kit.piel(ob, rig, [pesos(Vector(p), i)] * len(ob.data.vertices))
    p = fina[int(len(fina) * 0.6)] + Vector((0.015, -0.066, 0))  # una seta en la trenza izquierda
    _seta("trenza_seta", c, p, (0.35, -0.8, 0.5), 0.03, 0.03, m, rig, pesos(p, 1))
    for k, (ph, th, alto, r) in enumerate(((58, 46, 0.035, 0.036), (40, 52, 0.028, 0.026), (74, 56, 0.026, 0.022))):  # corro sobre la sien
        a, b = math.radians(th), math.radians(ph)
        d = Vector((math.sin(a) * math.sin(b) * sx, -math.sin(a) * math.cos(b) * sy, math.cos(a) * sz))
        _seta(f"sien_seta_{k}", c, C + d * (R + 0.012), d + Vector((0, 0, 0.3)), alto, r, m)


def _vestido(v, t, ropa, M, m):
    """Vestido crema: paño central musgo con la llama, faja ancha con lazo detrás y capelina corta de líquen."""
    _tunica(v, t, ropa, M, m, bajo="musgo", pecho=180, filas=2)
    g = math.radians

    def pano(z, w=0.088):
        r = abs(ropa.punto(0, z).y)
        return [w * k / r * (1 + 0.5 * (ropa.za - z)) for k in (-1, -0.5, 0, 0.5, 1)]
    fin = ropa.zb + 0.028
    zs = [fin + (ropa.za - fin) * k / 4 for k in range(5)]
    ropa.panel("pano", m["musgo"], pano, zs, 0.013)
    for s in (-1, 1):
        ropa.panel(f"pano_canto_{s}", m["hilo_cobre"], lambda z, s=s: sorted([pano(z)[4] * s, pano(z)[4] * s * 1.13]), zs, 0.018, 0.012)
    ropa.llama("llama_pano", m["hilo_crema"], 0, fin + 0.05, 0.17, 0.018)
    for k, a in enumerate((-0.95, 0.95, -2.0, 2.0)):  # raíces que trepan desde el bajo
        _raiz_bordada(ropa, f"vestido_raiz_{k}", m["hilo_cobre"], a, ropa.zb + 0.03, ropa.zb + 0.29, 0.008, 0.26, 3)
    vuelta = [2 * math.pi * k / 16 for k in range(17)]
    ropa.panel("faja", m["liquen"], vuelta, [ropa.za + 0.0005, ropa.za + 0.05, ropa.za + 0.1], 0.012, 0.012)
    for k, dz in enumerate((-0.002, 0.096)):
        ropa.panel(f"faja_cordon_{k}", m["hilo_cobre"], [2 * math.pi * j / 16 for j in range(17)], [ropa.za + dz + 0.0025, ropa.za + dz + 0.014], 0.018, 0.01)
    p = ropa.punto(0, ropa.za + 0.05, 0.02)
    kit.cylinder("faja_broche", 0.036, 0.036, 0.016, m["cobre"], segments=8, loc=p, rot=(90, 0, 0), parent=t)
    q = ropa.punto(math.pi, ropa.za + 0.05, 0.03)
    for s in (-1, 1):  # lazo
        kit.sphere(f"lazo_{s}", 0.055, m["liquen"], u=5, v=4, loc=q + Vector((0.052 * s, 0.006, 0.012)), scale=(1.1, 0.45, 0.72), parent=t)
        ropa.panel(f"lazo_caida_{s}", m["liquen"], lambda z, s=s: sorted([math.pi + s * (0.03 + 0.5 * (ropa.za - z)), math.pi + s * (0.22 + 0.6 * (ropa.za - z))]),
                   [ropa.za - 0.19, ropa.za - 0.1, ropa.za], 0.016)
    kit.sphere("lazo_nudo", 0.026, m["liquen"], u=5, v=4, loc=q + Vector((0, 0.01, 0.01)), parent=t)
    # capelina: campana corta sobre los hombros (cerrada), con ribete y raíces
    alto = v["tronco"][-1][0]
    perfil = ((0.088, alto + 0.012), (0.15, alto - 0.02), (0.235, alto - 0.07), (0.298, alto - 0.145))
    n = 18

    def capa(phi, f, sobre=0.0):
        j = min(int(f * 3), 2)
        (r0, z0), (r1, z1) = perfil[j], perfil[j + 1]
        u = f * 3 - j
        rr = r0 + (r1 - r0) * u + sobre
        return Vector((rr * math.sin(phi), 0.005 - rr * 0.84 * math.cos(phi), z0 + (z1 - z0) * u))
    _placa("capelina", [[capa(2 * math.pi * k / n, f) for k in range(n + 1)] for f in (1, 2 / 3, 1 / 3, 0)], 0.01, m["liquen"], t)
    _placa("capelina_ribete", [[capa(2 * math.pi * k / n, f, 0.007) for k in range(n + 1)] for f in (1.0, 0.86)], 0.014, m["hilo_cobre"], t)
    kit.cylinder("cuello_vestido", 0.098, 0.088, 0.04, m["hilo_cobre"], segments=8, loc=(0, 0.003, alto + 0.016), parent=t)


def _cesta(t, ropa, m):
    """Cesta de setas, colgada de la faja por delante, a su izquierda."""
    p = ropa.punto(math.radians(50), ropa.za - 0.06, 0.085)
    kit.cylinder("cesta", 0.052, 0.072, 0.085, m["raiz"], segments=7, loc=p, parent=t)
    for k, dz in enumerate((-0.012, 0.04)):
        kit.tube(f"cesta_aro_{k}", [p + Vector(((0.064 + 0.1 * dz) * 1.08 * math.sin(a), (0.064 + 0.1 * dz) * 1.08 * math.cos(a), dz))
                                    for a in [2 * math.pi * i / 8 for i in range(10)]], [0.01] * 10, m["hilo_cobre"], sides=3,
                 estable=True, parent=t)
    q = ropa.punto(math.radians(50), ropa.za + 0.05, 0.02)
    kit.tube("cesta_asa", [q, (q + p) / 2 + Vector((0.012, -0.012, 0.05)), p + Vector((0, 0, 0.03))], [0.009] * 3, m["cuero"], sides=4, parent=t)
    for k, (dx, dy, r) in enumerate(((0.0, -0.028, 0.038), (0.034, 0.014, 0.033), (-0.032, 0.018, 0.034))):
        _seta(f"cesta_seta_{k}", t, p + Vector((dx, dy, 0.025)), (dx * 8, dy * 8, 1), 0.03, r, m)


def _ropa_artesano(v, t, ropa, M, m):
    """Túnica corta de líquen y delantal de cuero con peto, bolsillo y la llama bordada."""
    _tunica(v, t, ropa, M, m, pecho=180)
    g = math.radians
    alto = v["tronco"][-1][0]

    def falda(z):
        return [g(50) * k for k in (-1, -0.5, 0, 0.5, 1)]

    def peto(z):
        return [g(50 - 26 * (z - ropa.za) / (alto - 0.09 - ropa.za)) * k for k in (-1, -0.5, 0, 0.5, 1)]
    zf = [ropa.zb + 0.03 + (ropa.za - ropa.zb - 0.03) * k / 3 for k in range(4)]
    zp = [ropa.za + (alto - 0.09 - ropa.za) * k / 3 for k in range(4)]
    ropa.panel("delantal_falda", m["cuero"], falda, zf, 0.016, 0.012)
    ropa.panel("delantal_peto", m["cuero"], peto, zp, 0.016, 0.012)
    ropa.panel("delantal_bajo", m["hilo_cobre"], falda, [zf[0] - 0.001, zf[0] + 0.018], 0.021, 0.012)
    for s in (-1, 1):  # tirantes cruzados a la espalda
        a = peto(zp[-1])[4]
        ruta = [ropa.punto(s * a * 0.8, zp[-1] - 0.015, 0.02), ropa.punto(s * 0.75, alto - 0.03, 0.02), ropa.punto(s * 1.6, alto - 0.014, 0.03),
                ropa.punto(math.pi - s * 0.45, alto - 0.07, 0.02), ropa.punto(math.pi, alto - 0.15, 0.022),
                ropa.punto(math.pi + s * 0.6, ropa.za + 0.04, 0.02)]
        kit.tube(f"tirante_{s}", kit.suavizar(ruta, 2), [0.021] * 11, m["cuero"], sides=4, squash=(1, 0.5), estable=True, parent=t)
        kit.sphere(f"remache_{s}", 0.018, m["cobre"], u=5, v=3, loc=ruta[0] + Vector((0, -0.008, 0)), parent=t)
    kit.cylinder("cuello_tunica", 0.128, 0.098, 0.05, m["hilo_cobre"], segments=8, loc=(0, 0.003, alto + 0.008), parent=t)
    ropa.llama("llama_delantal", m["hilo_crema"], 0, ropa.zb + 0.065, 0.12, 0.021)
    for s in (-1, 1):
        _raiz_bordada(ropa, f"delantal_raiz_{s}", m["hilo_cobre"], s * 0.55, ropa.zb + 0.055, ropa.za - 0.03, 0.019, 0.18, 4)
    for k, a in enumerate((2.45, math.pi, -2.45)):  # detrás, raíces en la falda de la túnica
        _raiz_bordada(ropa, f"tunica_raiz_{k}", m["hilo_cobre"], a, ropa.zb + 0.03, ropa.za - 0.03, 0.006, 0.24, 4)


def _maza(t, ropa, m):
    """Maza de tallista colgada del cinturón, detrás a su derecha (fuera del alcance del brazo)."""
    p = ropa.punto(math.radians(-128), ropa.za, 0.06)
    piv = kit.empty("maza", loc=p, rot=(0, 14, 0), parent=t)
    piv.scale = (1.3, 1.3, 1.3)
    kit.cylinder("maza_mango", 0.015, 0.013, 0.2, m["raiz"], segments=6, loc=(0, 0, -0.04), parent=piv)
    kit.cylinder("maza_cabeza", 0.062, 0.05, 0.1, m["seta"], segments=6, loc=(0, 0, 0.085), parent=piv)
    kit.cylinder("maza_aro", 0.06, 0.058, 0.022, m["cobre"], segments=6, loc=(0, 0, 0.085), parent=piv)


def _barba_larga(c, M, v, m):
    """Enorme: mechones gruesos que nacen de oreja a oreja, se juntan en dos anillos de cobre y acaban en la cintura.
    Cada mechón, una cadena de 3 huesos (rig_barba: barba<k>_0..2); el primero, firme."""
    C, R = Vector(M["cara_c"]), M["cara_r"]
    z_cabeza = v["cabeza"][2]
    cad, tiras = {}, []
    n = 13
    for k in range(n):
        u = -1 + 2 * k / (n - 1)  # -1 su derecha, 1 su izquierda
        capa = 0.012 if k % 2 else 0.0
        a = 80 * u
        zi = -0.078 + 0.07 * abs(u) ** 1.6
        p0 = Vector(kit.en_cabeza(tuple(C), R, CARA_S, a, C.z + zi, 0.004))
        p0 = Vector((p0.x + C.x, p0.y + C.y, p0.z))
        largo = 1 - 0.34 * abs(u) ** 1.5
        z_fin = C.z - 0.1 - 0.49 * largo
        # por delante del pecho (y del sitio donde va la estola): y en el marco de la cabeza
        y_pecho = -0.262 - v["cabeza"][1]
        p1 = Vector((p0.x * 0.98 + 0.03 * u, min(p0.y - 0.035, -0.12), C.z - 0.16 - 0.02 * (1 - abs(u))))
        p2 = Vector((0.125 * u, y_pecho + 0.03 * abs(u) - capa, C.z - 0.29))
        p3 = Vector((0.046 * u, y_pecho - 0.012 + 0.012 * abs(u) - capa, C.z - 0.42))
        p4 = Vector((0.04 * u, y_pecho - 0.004 - capa, z_fin))
        ruta = [p0, p1, p2, p3, p4] if largo > 0.78 else [p0, p1, p2, (p2 + p4) / 2 + Vector((0, -0.006, 0)), p4]
        todos = kit.suavizar(ruta, 2)
        elegidos = (0, 1, 2, 4, 6, 8)
        fina = [todos[i] for i in elegidos]
        g = 0.034 - 0.006 * abs(u)
        radios = [kit.interpolar([g * 0.75, g * 1.12, g * 1.05, g * 0.72, 0.004], 2)[i] for i in elegidos]
        ob = kit.tube(f"barba_{k}", fina, radios, m["pelo"], sides=4, squash=(1.0, 0.72), estable=True, parent=c)
        cad[f"barba{k}"] = [tuple(ruta[0]), tuple(ruta[1]), tuple(ruta[2 if largo <= 0.78 else 3]), tuple(ruta[4])]
        tiras.append((ob, k, fina))
    _bigote(c, M, m)
    rig, pesos = _cadenas_pelo(c, "rig_barba", "barba", cad, tiras)
    centro = n // 2
    for j, (dz, rx) in enumerate(((-0.385, 0.066), (-0.465, 0.046))):  # anillos: abrazan todos los mechones
        y = -0.272 - v["cabeza"][1]
        aro = [(rx * math.sin(a), y - rx * 0.62 * math.cos(a), C.z + dz) for a in [2 * math.pi * k / 12 for k in range(14)]]
        ob = kit.tube(f"barba_anillo_{j}", aro, [0.013] * 14, m["cobre"], sides=4, estable=True, parent=c)
        kit.piel(ob, rig, [pesos(Vector((0, y, C.z + dz)), centro)] * len(ob.data.vertices))
    p = Vector((0.07, -0.278 - v["cabeza"][1], C.z - 0.31))  # una seta crecida entre los mechones
    _seta("barba_seta", c, p, (0.45, -0.75, 0.5), 0.045, 0.03, m, rig, pesos(p, centro + 2))



def _cayado(v, m):
    """Raíz gruesa y retorcida, más alta que él: arriba se abre en tres raíces que abrazan un corro de setas."""
    b = kit.empty("baston", parent=bpy.data.objects["mano_R"])
    kit.orient(b, z_dir=CAYADO_DIR, y_hint=(0.0, 1.0, 0.0))
    cy = -0.052  # la vara pasa por dentro del puño
    z0, z1, n = -0.45, 0.9, 14
    ruta, radios = [], []
    for i in range(n + 1):
        f = i / n
        z = z0 + (z1 - z0) * f
        onda = min(abs(z) / 0.16, 1.0) * (0.35 + 0.65 * f)
        ruta.append((0.026 * onda * math.sin(f * 9.5), cy + 0.02 * onda * math.cos(f * 7.1), z))
        radios.append(0.017 + 0.013 * f + (0.006 if i in (3, 8, 11) else 0))
    kit.tube("cayado_vara", ruta, radios, m["raiz"], sides=6, estable=True, parent=b)
    hebra = [(ruta[i][0] + 0.03 * math.cos(i * 1.05), ruta[i][1] + 0.03 * math.sin(i * 1.05), ruta[i][2]) for i in range(7, n + 1)]
    kit.tube("cayado_hebra", hebra, [0.004] + [0.011] * (len(hebra) - 2) + [0.007], m["raiz"], sides=4, estable=True, parent=b)
    x, y, z = ruta[-1]
    for k in range(3):
        a = 2 * math.pi * k / 3 + 0.9
        ca, sa = math.cos(a), math.sin(a)
        alto = (0.2, 0.16, 0.18)[k]
        rama = kit.suavizar([(x, y, z - 0.03), (x + 0.07 * ca, y + 0.07 * sa, z + 0.04), (x + 0.1 * ca, y + 0.1 * sa, z + alto * 0.65),
                             (x + 0.065 * ca, y + 0.065 * sa, z + alto), (x + 0.04 * ca, y + 0.04 * sa, z + alto * 0.84)], 2)
        kit.tube(f"cayado_rama_{k}", rama, kit.interpolar([0.026, 0.02, 0.015, 0.01, 0.005], 2), m["raiz"], sides=4, estable=True, parent=b)
    for k, (dx, dy, eje, alto, r) in enumerate(((0, 0, (0.05, -0.1, 1), 0.085, 0.056), (0.03, -0.034, (0.5, -0.6, 1), 0.055, 0.034),
                                                (-0.034, -0.018, (-0.6, -0.3, 1), 0.05, 0.03))):
        _seta(f"cayado_seta_{k}", b, (x + dx, y + dy, z + 0.01), eje, alto, r, m)
    kit.tube("cayado_cordon", [(0.03 * math.sin(a), cy - 0.03 * math.cos(a), 0.12 + 0.0024 * i) for i, a in
                               enumerate(2 * math.pi * k / 7 for k in range(10))], [0.008] * 10, m["cuero"], sides=4, estable=True, parent=b)


DETALLE = 3.0  # kit.DETALLE mientras se construye un Rume (presupuesto común: 12.000 triángulos)


def construir(variante=None):
    anterior = kit.DETALLE
    kit.DETALLE = DETALLE
    try:
        return _construir(variante)
    finally:
        kit.DETALLE = anterior


def _construir(variante=None):
    kit.reset()
    v = VARIANTES[_clave(variante)]
    M = medidas(variante)
    mat = kit.material
    m = {
        "piel": mat("piel_rume", v["piel"], rough=0.6), "sombra": mat("rostro_sombra", v["sombra"], rough=0.9),
        "musgo": mat("rume_musgo", "#4C5A34", rough=0.9), "musgo_osc": mat("rume_musgo_osc", "#3D4B2D", rough=0.9),
        "liquen": mat("rume_liquen", "#7C8A63", rough=0.9),
        "crema": mat("rume_crema", "#CFC3A0", rough=0.9), "hilo_cobre": mat("rume_hilo_cobre", "#B0703C", rough=0.8),
        "hilo_crema": mat("rume_hilo_crema", "#E6DCBC", rough=0.85), "cobre": mat("rume_cobre", "#A8622F", rough=0.35, metal=0.65),
        "cuero": mat("rume_cuero", "#4A3424", rough=0.85), "pelo": mat(*v["pelo"], rough=0.9),
        "raiz": mat("rume_raiz", "#54402C", rough=0.9), "seta": mat("rume_seta", "#E9D9B4", rough=0.7),
        "seta_luz": mat("rume_seta_luz", "#5FE0B8", rough=0.4, emit=2.0),
    }
    root = kit.empty("Rume")
    _piernas(v, root, m)
    t = kit.empty("torso", loc=(0, 0, v["cadera"]), rot=(v["encorvado"], 0, 0), parent=root)
    ropa = Ropa(v, t)
    if v["ropa"] == "tunica_larga":
        _tunica(v, t, ropa, M, m)
        _sobretunica(v, t, ropa, m)
        _estola(v, t, ropa, m)
        _espalda(ropa, m)
        _cinturon(t, ropa, m)
    elif v["ropa"] == "vestido":
        _vestido(v, t, ropa, M, m)
        _cesta(t, ropa, m)
    else:
        _ropa_artesano(v, t, ropa, M, m)
        _cinturon(t, ropa, m)
        _maza(t, ropa, m)
    _brazos(v, t, m)
    c = _cabeza(v, t, M, m)
    {"largo": lambda: _pelo_anciano(c, M, m), "mono": lambda: _pelo_mono(c, M, m),
     "trenzas": lambda: _pelo_trenzas(c, v, M, m)}[v["peinado"]]()
    _cejas(c, M, m, *((0.55, 0.018) if v["ropa"] == "vestido" else ()))
    if v["barba"]:
        (_barba_larga if v["barba"] == "larga" else _barba_corta)(c, M, v, m)
    if v["ropa"] != "vestido":  # dos setas en el hombro izquierdo (el cayado va a la derecha)
        p, e = Vector(v["hombro"]), v["hombrera"] / 0.1  # (del torso, no del hombro: al levantar el brazo se tumbarían)
        _seta("hombro_seta_0", t, p + Vector((0.016, 0.03, 0.076 * e)), (0.15, 0.2, 1), 0.045, 0.04, m)
        _seta("hombro_seta_1", t, p + Vector((0.062 * e, 0.012, 0.056 * e)), (0.7, 0.1, 1), 0.03, 0.025, m)
    if v["cayado"]:
        _cayado(v, m)
    _raices_botas(v, root, m)
    _hojas(v, t, m)
    if v["ropa"] != "tunica_larga":  # el anciano ya lleva estola
        _collar_tejido(v, t, m)
        _cuentas_bajo(ropa, t, m)
    bpy.context.view_layer.update()
    return {n: bpy.data.objects[n] for n in pivotes(variante) + rigs(variante)}


# --- Detalle añadido (tarea mejora-modelos-comunes): raíces en las botas, hojas, collar tejido y cuentas en el bajo --------

def _raices_botas(v, root, m):
    """Raíces finas que trepan por las botas desde la puntera (misma geometría que la bota: elipsoide de la función _piernas)."""
    corta = v["ropa"] == "tunica_corta"
    g = 1.18 if corta else 1.0
    z = -v["cadera"]
    centro = Vector((0.0, -0.045, z + 0.045 * g))
    radios = Vector((0.064 * g, 0.109 * g, 0.045 * g))
    for lado, s in (("R", -1), ("L", 1)):
        p = bpy.data.objects[f"pierna_{lado}"]
        for k in range(3):
            az0 = math.radians(s * (20 + 24 * k))
            ruta = []
            for i in range(7):
                f = i / 6
                az, el = az0 + s * 0.35 * f + 0.12 * math.sin(f * 7 + k), math.radians(10 + 70 * f)
                ruta.append(tuple(centro + Vector((radios.x * math.cos(el) * math.sin(az), -radios.y * math.cos(el) * math.cos(az),
                                                  radios.z * math.sin(el))) * 1.07))
            kit.tube(f"raiz_bota_{lado}_{k}", ruta, [0.011 - 0.006 * i / 6 for i in range(7)], m["raiz"], sides=5, estable=True, parent=p)


HOJA_CONTORNO = [(0.0, 0.0), (0.02, 0.022), (0.026, 0.052), (0.0, 0.09), (-0.026, 0.052), (-0.02, 0.022)]


def _hojas(v, t, m):
    """Dos racimos de hojas de musgo y liquen sobre el hombro (el otro lleva las setas) y una ristra junto al cinturón."""
    hx, hy, hz = v["hombro"]
    e = v["hombrera"] / 0.1
    lado = 1 if v["ropa"] == "vestido" else -1  # las setas van en el hombro izquierdo; las hojas, en el contrario
    for k, (dx, dy, dz, giro, incl) in enumerate(((0.0, 0.03, 0.082, 0, 20), (0.034, 0.0, 0.07, -50, 35), (-0.03, 0.01, 0.072, 55, 30))):
        kit.prism(f"hoja_hombro_{k}", HOJA_CONTORNO, 0.006, m["liquen"] if k % 2 else m["musgo"],
                  loc=(hx * lado + dx * e * lado, hy + dy, hz + dz * e), rot=(incl, 0, giro), parent=t)
    for k in range(4):
        a = math.radians(-28 - 15 * k)
        kit.prism(f"hoja_cintura_{k}", HOJA_CONTORNO, 0.006, m["musgo_osc"] if k % 2 else m["liquen"],
                  loc=(0.2 * math.sin(a), -0.2 * math.cos(a) + 0.03, v["faldon_z"][0] - 0.07), rot=(70, 0, math.degrees(a)), parent=t)


def _collar_tejido(v, t, m):
    """Collar de cordón tejido alrededor del cuello, con volumen (un tubo grueso sobre el borde del tronco)."""
    z, rx, ry = v["tronco"][-1]
    n = 30
    ruta = [((rx + 0.014) * math.sin(2 * math.pi * k / n), -(ry + 0.014) * math.cos(2 * math.pi * k / n), z - 0.012) for k in range(n + 1)]
    kit.tube("collar_tejido", ruta, [0.012 + 0.002 * math.sin(k * 1.7) for k in range(n + 1)], m["hilo_crema"], sides=6, estable=True, parent=t)


def _cuentas_bajo(ropa, t, m):
    """Cuentas de madera colgando del bajo, un poco por encima del ribete."""
    n = 18
    for k in range(n):
        phi = 2 * math.pi * (k + 0.5) / n
        p = ropa.punto(phi, ropa.zb + 0.05, 0.012)
        kit.sphere(f"cuenta_bajo_{k}", 0.013, m["cobre"] if k % 3 == 0 else m["seta"], u=6, v=4, loc=(p.x, p.y, p.z), parent=t)


# --- Vistas -------------------------------------------------------------------------------------------------------------

def _alto(piv):
    """(alto total, alto de la cabeza de la barbilla a lo más alto), sin el cayado."""
    bpy.context.view_layer.update()
    cayado = set(bpy.data.objects["baston"].children_recursive) if "baston" in bpy.data.objects else set()
    zs = [(o.matrix_world @ v.co).z for o in piv["Rume"].children_recursive if o.type == "MESH" and o not in cayado
          and not o.name.startswith(("oreja", "diadema")) for v in o.data.vertices]
    cara = bpy.data.objects["cara"]
    return max(zs), max(zs) - min((cara.matrix_world @ v.co).z for v in cara.data.vertices), min(zs)


def vistas(nombre):
    piv = construir(nombre)
    alto, cabeza, bajo = _alto(piv)
    print(f"TRIANGULOS rume_{nombre}", kit.tri_count(piv["Rume"]))
    print(f"ALTO {alto:.3f}  CABEZA {cabeza:.3f} ({100 * cabeza / alto:.0f} %)  BAJO {bajo:.3f}")
    if "detalle" in sys.argv:
        mallas = [(sum(len(p.vertices) - 2 for p in o.data.polygons), o.name) for o in piv["Rume"].children_recursive if o.type == "MESH"]
        print("  ", ", ".join(f"{n} {c}" for c, n in sorted(mallas, reverse=True)[:40]))
    kit.cylinder("suelo", 1.0, 1.0, 0.04, kit.material("suelo", "#5E6857", rough=0.95), segments=16, face_front=False, loc=(0, 0, -0.02))
    kit.setup_preview(res=720, samples=24, sun=3.8, ambient=1.0)
    for suf, az, el, ortho, obj in [("frente", 270, 8, 1.95, (-0.05, 0, 0.78)), ("juego", 225, 35, 2.1, (0, 0, 0.7)),
                                    ("cara", 285, 6, 0.95, (0, -0.1, 1.0)), ("espalda", 70, 18, 1.95, (0, 0, 0.75))]:
        kit.render(kit.camera(f"cam_{suf}", az, el, target=obj, ortho=ortho), str(PREVIEWS / f"{nombre}_{suf}.png"))
    print("RENDER OK")


def trio():
    """Los tres juntos: cada uno se construye, se funde en mallas sueltas y se aparta."""
    import tempfile
    rutas = []
    for n in VARIANTES:
        construir(n)
        ruta = Path(tempfile.gettempdir()) / f"rume_{n}.glb"
        bpy.ops.export_scene.gltf(filepath=str(ruta), export_animations=False)
        rutas.append(ruta)
    kit.reset()
    for x, ruta in zip((-1.0, 0.0, 1.0), rutas):
        antes = set(bpy.data.objects)
        bpy.ops.import_scene.gltf(filepath=str(ruta))
        grupo = kit.empty(f"grupo_{x}", loc=(x, 0, 0))
        for o in [o for o in bpy.data.objects if o not in antes and o != grupo]:
            o.hide_render = o.name.startswith("Icosphere")
            if o.parent is None:
                o.parent = grupo
    kit.box("suelo", (14, 14, 0.04), kit.material("suelo", "#5E6857", rough=0.95), loc=(0, 0, -0.02))
    kit.setup_preview(res=1300, samples=24, sun=3.8, ambient=1.0)
    bpy.context.scene.render.resolution_y = 760
    for suf, az, el in (("frente", 270, 12), ("juego", 270, 35), ("espalda", 90, 25)):
        kit.render(kit.camera(f"cam_{suf}", az, el, target=(0, 0, 0.7), ortho=3.3, dist=8), str(PREVIEWS / f"los_tres_{suf}.png"))
    print("RENDER OK")


def comparativa():
    """El anciano entre el caballero, el rey y el mago negro, desde la cámara del juego."""
    construir("anciano")
    exp = PROYECTO / "arte" / "exportados"
    for x, ruta, fuera in [(-1.1, "caballero/caballero_v3_animado.glb", ("mago_", "baston_", "funda")),
                           (1.1, "rey/rey_v1_animado.glb", ()), (2.1, "mago_negro/mago_negro_v1_animado.glb", ())]:
        antes = set(bpy.data.objects)
        bpy.ops.import_scene.gltf(filepath=str(exp / ruta))
        nuevos = [o for o in bpy.data.objects if o not in antes]
        grupo = kit.empty(f"grupo_{x}", loc=(x, 0, 0))
        for o in nuevos:
            if o.type == "MESH" and o.name.startswith(("Icosphere", *fuera)):
                o.hide_render = True
            if o.parent is None:
                o.parent = grupo
    bpy.context.scene.frame_set(1)
    kit.box("suelo", (14, 14, 0.04), kit.material("suelo", "#5E6857", rough=0.95), loc=(0.5, 0, -0.02))
    kit.setup_preview(res=1200, samples=24, sun=3.8, ambient=1.0)
    bpy.context.scene.render.resolution_y = 620
    kit.render(kit.camera("cam_comp", 270, 35, target=(0.5, 0, 0.6), ortho=4.4, dist=8), str(PREVIEWS / "comparativa.png"))
    print("RENDER OK")


if __name__ == "__main__":
    PREVIEWS.mkdir(parents=True, exist_ok=True)
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    if "contar" in args:  # triángulos de los tres (y, con «detalle», el desglose)
        for n in VARIANTES:
            piv = construir(n)
            print("CUENTA", n, kit.tri_count(piv["Rume"]))
            if "detalle" in args:
                mallas = sorted(((sum(len(p.vertices) - 2 for p in o.data.polygons), o.name)
                                 for o in piv["Rume"].children_recursive if o.type == "MESH"), reverse=True)
                print("   ", ", ".join(f"{k} {c}" for c, k in mallas[:30]))
    elif "comparativa" in args:
        comparativa()
    elif "trio" in args:
        trio()
    else:
        for n in [a for a in args if a in VARIANTES] or list(VARIANTES):
            vistas(n)
