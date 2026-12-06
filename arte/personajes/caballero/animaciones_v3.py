"""Animaciones del caballero v3, por código.

Novedades respecto a v2:
- Poses por dirección: en vez de girar el hombro N grados, se dice "el brazo apunta aquí",
  "la hoja apunta allí con el plano hacia arriba", "el escudo mira al frente". Las direcciones
  van en el espacio del personaje (-Y delante, -X su derecha, +Z arriba) o del mundo.
- Combo de 5 ataques como clips encadenables (más un clip de vista previa del combo entero).
- Defensa nueva, voltereta.
- Movimiento secundario: la capa y el penacho se simulan con muelles (inercia, gravedad,
  colisión simple con el cuerpo) y el resultado se hornea en sus huesos fotograma a fotograma.

Uso:
    blender --background --python animaciones_v3.py                 # graba todo y exporta el .glb
    blender --background --python animaciones_v3.py -- render combo # además renderiza fotogramas
"""
import math
import sys
from pathlib import Path

AQUI = Path(__file__).resolve().parent
PROYECTO = AQUI.parents[2]  # carpeta Gaming_Develop
sys.path[:0] = [str(AQUI), str(PROYECTO / "arte" / "kit")]
import bpy  # noqa: E402
from mathutils import Euler, Matrix, Quaternion, Vector  # noqa: E402

import kit  # noqa: E402
from caballero_v3 import PIVOTES, construir  # noqa: E402

OUT = PROYECTO / "arte" / "exportados" / "caballero"
FRAMES = PROYECTO / "arte" / "previews" / "caballero" / "fotogramas"  # ignorado por git
FPS = 24

TODO = construir()
P = {n: TODO[n] for n in PIVOTES}
RIG_PEN, RIG_CAPA = TODO["rig_penacho"], TODO["rig_capa"]
ORDEN = list(P.values())
sc = bpy.context.scene
sc.render.fps = FPS

RAIZ, T, C = "Caballero", "torso", "cabeza"
PR, PL, R, L, MR, ML = "pierna_R", "pierna_L", "hombro_R", "hombro_L", "mano_R", "mano_L"
CP = "capa"
QUAT = [R, L, MR, ML]
for n in QUAT:
    P[n].rotation_mode = "QUATERNION"
bpy.context.view_layer.update()
REPOSO = {o.name: (o.location.copy(), o.rotation_euler.copy(), o.rotation_quaternion.copy(),
                   o.scale.copy()) for o in ORDEN}
BRAZO_LOCAL = {R: Vector((-0.02, 0, -0.165)).normalized(), L: Vector((0.02, 0, -0.165)).normalized()}


# --- Ayudas para escribir poses ---------------------------------------------

def rot(x=0.0, y=0.0, z=0.0):
    return {"rot": (x, y, z)}


def loc(x=0.0, y=0.0, z=0.0):
    return {"loc": (x, y, z)}


def br(x, y, z, marco=None):
    """Dirección del brazo (hombro → mano)."""
    return {"dir": (x, y, z), "marco": marco}


def esp(hoja, plano, marco=None):
    """Dirección de la hoja y hacia dónde mira una de sus caras planas."""
    return {"hoja": hoja, "plano": plano, "marco": marco}


def esc(normal, arriba=(0, 0, 1), marco=None):
    """Hacia dónde mira la cara del escudo y hacia dónde apunta su borde superior."""
    return {"normal": normal, "arriba": arriba, "marco": marco}


def q_de(ob):
    return ob.matrix_world.to_3x3().normalized().to_quaternion()


def al_mundo(v, marco):
    v = Vector(v).normalized()
    return v if marco == "mundo" else q_de(P[RAIZ]) @ v


def aplicar(pose):
    for o in ORDEN:
        l0, r0, q0, s0 = REPOSO[o.name]
        p = pose.get(o.name, {})
        dr = p.get("rot", (0, 0, 0))
        dl = p.get("loc", (0, 0, 0))
        ds = p.get("scale", (1, 1, 1))
        e = Euler([math.radians(a) for a in dr])
        o.location = l0 + Vector(dl)
        if o.name in QUAT:
            o.rotation_quaternion = q0 @ e.to_quaternion()
        else:
            o.rotation_euler = (r0.x + e.x, r0.y + e.y, r0.z + e.z)
        o.scale = (s0.x * ds[0], s0.y * ds[1], s0.z * ds[2])


def dirigir_brazo(n, spec):
    bpy.context.view_layer.update()
    d = al_mundo(spec["dir"], spec.get("marco"))
    d_t = q_de(P[T]).inverted() @ d
    q_rep = REPOSO[n][2]
    a_t = q_rep @ BRAZO_LOCAL[n]
    P[n].rotation_quaternion = a_t.rotation_difference(d_t) @ q_rep


def orientar_mano(n, y_axis, z_axis, fijar="z"):
    """Orienta la mano para que sus ejes locales Y y Z apunten donde se pide (en mundo)."""
    bpy.context.view_layer.update()
    if fijar == "z":
        z = z_axis.normalized()
        y = (y_axis - y_axis.dot(z) * z).normalized()
    else:
        y = y_axis.normalized()
        z = (z_axis - z_axis.dot(y) * y).normalized()
    x = y.cross(z)
    M = Matrix((x, y, z)).transposed()
    P[n].rotation_quaternion = q_de(P[n].parent).inverted() @ M.to_quaternion()


def min_z():
    """Altura mínima del cuerpo (sin contar espada ni escudo, que pueden rozar el suelo)."""
    bpy.context.view_layer.update()
    armas = set(P[MR].children_recursive) | set(P[ML].children_recursive)
    m = 1e9
    for o in P[RAIZ].children_recursive:
        if o.type == "MESH" and o not in armas:
            mw = o.matrix_world
            for v in o.data.vertices:
                m = min(m, (mw @ v.co).z)
    return m


ULTIMO_Q = {}


def clave(frame, pose, suelo=False, elevar=0.0):
    sc.frame_set(frame)
    aplicar(pose)
    if "BR" in pose:
        dirigir_brazo(R, pose["BR"])
    if "BL" in pose:
        dirigir_brazo(L, pose["BL"])
    if "ESP" in pose:
        s = pose["ESP"]
        orientar_mano(MR, al_mundo(s["plano"], s.get("marco")), al_mundo(s["hoja"], s.get("marco")), "z")
    if "ESC" in pose:
        s = pose["ESC"]
        orientar_mano(ML, -al_mundo(s["normal"], s.get("marco")), al_mundo(s["arriba"], s.get("marco")), "y")
    if suelo:
        P[RAIZ].location.z += -min_z() + elevar
    for n in QUAT:  # evita saltos de signo en la interpolación de cuaterniones
        q = P[n].rotation_quaternion.copy()
        if n in ULTIMO_Q and q.dot(ULTIMO_Q[n]) < 0:
            q = Quaternion((-q.w, -q.x, -q.y, -q.z))
            P[n].rotation_quaternion = q
        ULTIMO_Q[n] = q
    for o in ORDEN:
        o.keyframe_insert("location", frame=frame)
        o.keyframe_insert("scale", frame=frame)
        o.keyframe_insert("rotation_quaternion" if o.name in QUAT else "rotation_euler", frame=frame)


# --- Movimiento secundario: cadenas con muelles ------------------------------

class Cadena:
    """Simula una cadena de huesos con inercia, gravedad y rigidez hacia su forma de reposo."""

    def __init__(self, arm, nombres, rigidez, amort=0.12, grav=0.5, colision=None):
        self.arm = arm
        self.huesos = [arm.data.bones[n] for n in nombres]
        self.rest = [b.head_local.copy() for b in self.huesos] + [self.huesos[-1].tail_local.copy()]
        self.k, self.amort, self.grav, self.colision = rigidez, amort, grav, colision
        self.ultimo = {}

    def objetivos(self):
        A = self.arm.matrix_world
        return [A @ p for p in self.rest]

    def reset(self):
        self.T = self.objetivos()
        self.x = [p.copy() for p in self.T]
        self.xp = [p.copy() for p in self.T]

    def paso(self, sub=4):
        T1 = self.objetivos()
        dt = 1.0 / (FPS * sub)
        g = Vector((0, 0, -9.8 * self.grav * dt * dt))
        for s in range(1, sub + 1):
            Ts = [a.lerp(b, s / sub) for a, b in zip(self.T, T1)]
            for j in range(1, len(self.x)):
                v = (self.x[j] - self.xp[j]) * (1 - self.amort)
                self.xp[j] = self.x[j].copy()
                self.x[j] = self.x[j] + v + g + (Ts[j] - self.x[j]) * self.k[j]
            self.x[0] = Ts[0].copy()
            for _ in range(3):
                for j in range(1, len(self.x)):
                    L = (Ts[j] - Ts[j - 1]).length
                    d = self.x[j] - self.x[j - 1]
                    if d.length > 1e-9:
                        self.x[j] = self.x[j - 1] + d.normalized() * L
                if self.colision:
                    self.colision(self.x)
        self.T = T1

    def hornear(self, frame):
        A = self.arm.matrix_world
        P_padre = None
        for i, b in enumerate(self.huesos):
            B = b.matrix_local
            P0 = B.copy() if i == 0 else P_padre @ (self.huesos[i - 1].matrix_local.inverted() @ B)
            W0 = A @ P0
            y = (W0.to_3x3() @ Vector((0, 1, 0))).normalized()
            d = (self.x[i + 1] - self.x[i]).normalized()
            q0 = W0.to_3x3().normalized().to_quaternion()
            ql = q0.inverted() @ y.rotation_difference(d) @ q0
            if b.name in self.ultimo and ql.dot(self.ultimo[b.name]) < 0:
                ql = Quaternion((-ql.w, -ql.x, -ql.y, -ql.z))
            self.ultimo[b.name] = ql
            pb = self.arm.pose.bones[b.name]
            pb.rotation_mode = "QUATERNION"
            pb.rotation_quaternion = ql
            pb.keyframe_insert("rotation_quaternion", frame=frame)
            P_padre = P0 @ ql.to_matrix().to_4x4()


def colision_capa(x):
    M = P[T].matrix_world
    Mi = M.inverted()
    for j in range(1, len(x)):
        p = Mi @ x[j]
        rmin = 0.17 + 0.04 * min(max((0.05 - p.z) / 0.15, 0), 1)
        r = math.hypot(p.x, p.y)
        if r < rmin:
            f = rmin / max(r, 1e-6)
            p.x, p.y = p.x * f, p.y * f
            x[j] = M @ p


def colision_penacho(x):
    centro = P[C].matrix_world @ Vector((0, 0.01, 0.22))
    for j in range(1, len(x)):
        d = x[j] - centro
        if d.length < 0.30:
            x[j] = centro + d.normalized() * 0.30


def cadenas():
    lista = [Cadena(RIG_PEN, [f"pluma_{i}" for i in range(6)],
                    [0, 0.30, 0.22, 0.16, 0.12, 0.09, 0.07], amort=0.10, grav=0.5,
                    colision=colision_penacho)]
    for k, f in ((0, 0.9), (1, 1.0), (2, 1.1)):
        lista.append(Cadena(RIG_CAPA, [f"capa{k}_{i}" for i in range(3)],
                            [0, 0.22 * f, 0.15 * f, 0.10 * f], amort=0.12, grav=0.6,
                            colision=colision_capa))
    return lista


def hornear_secundario(n_frames, bucle):
    cs = cadenas()
    sc.frame_set(1)
    for c in cs:
        c.reset()
    if bucle:
        for ciclo in range(3):
            for f in range(1, n_frames + 1):
                sc.frame_set(f)
                for c in cs:
                    c.paso()
                    if ciclo == 2:
                        c.hornear(f)
        sc.frame_set(1)
        for c in cs:  # cierra el bucle con el estado inicial del último ciclo
            c.paso()
            c.hornear(n_frames + 1)
    else:
        for _ in range(8):
            for c in cs:
                c.paso()
        for f in range(1, n_frames + 1):
            sc.frame_set(f)
            for c in cs:
                c.paso()
                c.hornear(f)


# --- Animaciones ------------------------------------------------------------

def reposo():
    inspira = {T: {"rot": (-1.5, 0, 0), "loc": (0, 0, 0.008)}, R: rot(-3), L: rot(-3), C: rot(-2)}
    return [(1, {}, {}), (25, inspira, {}), (49, {}, {})]


def caminar():
    hoja = esp((-0.85, -0.40, -0.04), (0, 1, 0))
    a = {PR: rot(-22), PL: rot(22), R: rot(10), L: rot(-8), T: rot(4, 0, -5), C: rot(-3, 0, 5),
         RAIZ: loc(0, 0, -0.016), "ESP": hoja}
    medio = {T: {"rot": (4, 0, 0), "loc": (0, 0, 0.01)}, C: rot(-3), "ESP": hoja}
    b = {PR: rot(22), PL: rot(-22), R: rot(-8), L: rot(10), T: rot(4, 0, 5), C: rot(-3, 0, -5),
         RAIZ: loc(0, 0, -0.016), "ESP": hoja}
    return [(1, a, {}), (7, medio, {}), (13, b, {}), (19, medio, {}), (25, a, {})]


def correr():
    a = {PR: rot(-45), PL: rot(40), R: rot(30), L: rot(-25), T: rot(14, 0, -8), C: rot(-10, 0, 6),
         RAIZ: loc(0, 0, -0.05), CP: rot(15), "ESP": esp((-0.6, 0.75, 0.12), (0, 0, 1)), "ESC": esc((0.85, -0.5, 0))}
    vuelo = {T: {"rot": (14, 0, 0), "loc": (0, 0, 0.01)}, C: rot(-10), RAIZ: loc(0, 0, 0.05), CP: rot(15),
             "ESP": esp((-0.62, 0.72, 0.16), (0, 0, 1)), "ESC": esc((0.85, -0.5, 0))}
    b = {PR: rot(40), PL: rot(-45), R: rot(-25), L: rot(30), T: rot(14, 0, 8), C: rot(-10, 0, -6),
         RAIZ: loc(0, 0, -0.05), CP: rot(15), "ESP": esp((-0.6, 0.75, 0.08), (0, 0, 1)), "ESC": esc((0.85, -0.5, 0))}
    return [(1, a, {}), (5, vuelo, {}), (9, b, {}), (13, vuelo, {}), (17, a, {})]


ESCUDO_FUERA = {"BL": br(0.75, -0.25, -0.45), "ESC": esc((0.85, -0.5, 0.0))}


def saltar():
    return [
        (1, {}, {}),
        (6, {RAIZ: {"scale": (1.1, 1.1, 0.86)}, T: rot(12), R: rot(25), L: rot(25), C: rot(-6),
             "ESP": esp((-0.85, 0.25, 0.05), (0, 1, 0)), **ESCUDO_FUERA}, {}),
        (9, {RAIZ: {"loc": (0, 0, 0.06), "scale": (0.92, 0.92, 1.12)}, T: rot(-4), R: rot(-35),
             L: rot(-35), PR: rot(12), PL: rot(12), "ESP": esp((-0.8, -0.1, 0.4), (0, 1, 0)), **ESCUDO_FUERA}, {}),
        (14, {RAIZ: loc(0, 0, 0.30), PR: rot(-25), PL: rot(20), R: rot(-45), L: rot(-45),
              "ESP": esp((-0.75, -0.1, 0.5), (0, 1, 0)), **ESCUDO_FUERA}, {}),
        (18, {RAIZ: loc(0, 0, 0.36), PR: rot(-15), PL: rot(10), R: rot(-40, 20), L: rot(-40, -20),
              "ESP": esp((-0.8, 0.0, 0.45), (0, 1, 0)), **ESCUDO_FUERA}, {}),
        (23, {RAIZ: loc(0, 0, 0.18), R: rot(-20, 30), L: rot(-20, -30), T: rot(6),
              "ESP": esp((-0.85, 0.1, 0.3), (0, 1, 0)), **ESCUDO_FUERA}, {}),
        (26, {RAIZ: {"scale": (1.14, 1.14, 0.84)}, T: rot(14), R: rot(15), L: rot(15),
              PR: rot(-10), PL: rot(10), "ESP": esp((-0.85, 0.3, 0.05), (0, 1, 0)), **ESCUDO_FUERA}, {}),
        (30, {RAIZ: {"scale": (0.96, 0.96, 1.05)}, T: rot(2), "ESP": esp((-0.85, -0.2, -0.05), (0, 1, 0)), **ESCUDO_FUERA}, {}),
        (36, {}, {}),
    ]


# Cada ataque: (claves, fotograma de preparación, fotograma de impacto, fin de la ventana de encadenado)
PLANO = (0, 0, 1)  # hoja de canto en tajos horizontales
# Durante los ataques el escudo se abre al costado, paralelo al cuerpo, lejos del yelmo
ESCUDO_ATAQUE = {"BL": br(0.7, 0.1, -0.7), "ESC": esc((0.95, -0.3, 0.0))}


def atacar_1():  # estocada
    claves = [
        (1, {}, {}),
        (4, {"BR": br(-0.35, 0.55, -0.75), "ESP": esp((0.0, -1, 0.08), PLANO), T: rot(-4, 0, -22),
             C: rot(0, 0, 14), PR: rot(12), PL: rot(-14), **ESCUDO_ATAQUE, RAIZ: loc(0, 0.03, 0)}, {}),
        (7, {"BR": br(-0.08, -1, 0.05), "ESP": esp((0.02, -1, 0.0), PLANO), T: rot(14, 0, 16),
             C: rot(4, 0, -10), PR: rot(-28), PL: rot(22), **ESCUDO_ATAQUE, RAIZ: {"loc": (0, -0.12, -0.015), "scale": (0.97, 0.97, 1.02)}}, {}),
        (10, {"BR": br(-0.1, -0.98, 0.0), "ESP": esp((0.0, -1, -0.05), PLANO), T: rot(12, 0, 14),
              C: rot(4, 0, -8), PR: rot(-26), PL: rot(20), **ESCUDO_ATAQUE, RAIZ: loc(0, -0.12, -0.012)}, {}),
        (16, {}, {}),
    ]
    return claves, 4, 7, 10


def _tajo(hacia_derecha, fuerza=1.0):
    """Tajo horizontal a la altura del pecho. hacia_derecha=True: de su izquierda a su derecha.

    La hoja siempre pasa por delante del cuerpo (la cabeza es enorme: nada de molinetes por detrás).
    """
    s = 1 if hacia_derecha else -1   # lado de salida: +1 = su izquierda (+X), -1 = su derecha
    f = fuerza
    escudo = ESCUDO_ATAQUE
    ini = {"BR": br(0.55 * s, -0.8, -0.12), "ESP": esp((0.85 * s, -0.35, 0.1), PLANO),
           T: rot(-2, 0, 30 * s * f), C: rot(0, 0, -15 * s), PR: rot(12), PL: rot(-12),
           RAIZ: loc(0, 0.02, 0), **escudo}
    medio = {"BR": br(-0.05 * s, -1, 0.0), "ESP": esp((-0.3 * s, -1, 0.0), PLANO), T: rot(8, 0, 0),
             C: rot(2), PR: rot(-16 * f), PL: rot(14 * f), RAIZ: loc(0, -0.05 * f, -0.01), **escudo}
    atras = 0.25 if s == 1 else -0.1   # al acabar en su derecha la hoja puede irse atrás; en la izquierda no
    fin = {"BR": br(-0.85 * s, -0.5, -0.05), "ESP": esp((-0.9 * s, atras, -0.05), PLANO),
           T: rot(12, 0, -32 * s * f), C: rot(4, 0, 16 * s), PR: rot(-24 * f), PL: rot(19 * f),
           RAIZ: loc(0, -0.08 * f, -0.012), **escudo}
    sigue = {**fin, "BR": br(-0.86 * s, -0.4, -0.08), "ESP": esp((-0.82 * s, atras + 0.2, -0.1), PLANO),
             T: rot(12, 0, -36 * s * f)}
    vuelta = {"BR": br(-0.2, -0.9, -0.35), "ESP": esp((-0.3, -1, -0.15), PLANO), T: rot(6, 0, 0),
              PR: rot(-8), PL: rot(8), RAIZ: loc(0, -0.04, -0.005), **escudo}
    return ini, medio, fin, sigue, vuelta


def atacar_2():  # tajo izquierda → derecha
    ini, medio, fin, sigue, _ = _tajo(True)
    return [(1, {}, {}), (5, ini, {}), (8, medio, {}), (10, fin, {}), (12, sigue, {}), (18, {}, {})], 5, 9, 12


def atacar_3():  # tajo derecha → izquierda (acaba en su izquierda: vuelve al reposo por delante)
    ini, medio, fin, sigue, vuelta = _tajo(False)
    return [(1, {}, {}), (4, ini, {}), (7, medio, {}), (9, fin, {}), (11, sigue, {}), (14, vuelta, {}),
            (18, {}, {})], 4, 8, 11


def atacar_4():  # tajo izquierda → derecha, más fuerte
    ini, medio, fin, sigue, _ = _tajo(True, fuerza=1.25)
    return [(1, {}, {}), (5, ini, {}), (8, medio, {}), (10, fin, {}), (13, sigue, {}), (20, {}, {})], 5, 9, 13


def atacar_5():  # golpe final descendente
    lado = (1, 0, 0)  # hoja de canto en el golpe vertical
    claves = [
        (1, {}, {}),
        (7, {"BR": br(-0.75, 0.1, 0.65), "ESP": esp((0.1, 0.45, 0.88), lado), T: rot(-12, 0, -8),
             C: rot(-8), RAIZ: {"loc": (0, 0.04, 0.05), "scale": (0.95, 0.95, 1.07)}, PR: rot(8),
             PL: rot(-10), **ESCUDO_ATAQUE}, {}),
        (10, {"BR": br(-0.6, -0.45, 0.65), "ESP": esp((-0.05, -0.4, 0.92), lado), T: rot(4),
              RAIZ: loc(0, -0.04, 0.03), **ESCUDO_ATAQUE}, {}),
        (11, {"BR": br(-0.3, -0.85, -0.45), "ESP": esp((-0.1, -0.95, -0.28), lado), T: rot(24),
              C: rot(10), RAIZ: {"loc": (0, -0.12, -0.02), "scale": (1.1, 1.1, 0.86)}, PR: rot(-30),
              PL: rot(24), **ESCUDO_ATAQUE}, {}),
        (16, {"BR": br(-0.3, -0.85, -0.45), "ESP": esp((-0.1, -0.95, -0.28), lado), T: rot(20),
              C: rot(8), RAIZ: {"loc": (0, -0.12, -0.015), "scale": (1.05, 1.05, 0.94)}, PR: rot(-28),
              PL: rot(22), **ESCUDO_ATAQUE}, {}),
        (28, {}, {}),
    ]
    return claves, 7, 11, 16


ATAQUES = [atacar_1, atacar_2, atacar_3, atacar_4, atacar_5]


def combo():
    """Vista previa: los 5 ataques encadenados como lo haría el motor al pulsar a tiempo."""
    resultado, desfase, prev_fin = [], 0, None
    for i, fn in enumerate(ATAQUES):
        claves, prep, _impacto, fin = fn()
        if i == 0:
            elegidas = [k for k in claves if k[0] <= fin]
        else:
            desfase = prev_fin + 3 - prep
            ultimo = i == len(ATAQUES) - 1
            elegidas = [k for k in claves if k[0] >= prep and (ultimo or k[0] <= fin)]
        resultado += [(f + desfase, pose, kw) for f, pose, kw in elegidas]
        prev_fin = fin + desfase
    return resultado


def defender():
    """Bloqueo lateral: se ladea ofreciendo el flanco del escudo, agacha la cabeza,
    contrapesa con la espada hacia el otro lado y queda listo para contraatacar.

    Las direcciones van en marco "mundo" (= el frente original del personaje), porque
    el cuerpo gira y el escudo debe seguir mirando hacia el golpe.
    """
    M = "mundo"
    guardia = {
        RAIZ: {"rot": (0, 0, -35), "loc": (0.02, 0.03, 0), "scale": (1.05, 1.05, 0.88)},
        T: rot(6, -10, -25), C: rot(16, -8, 0),
        PL: rot(-20, -6, 0), PR: rot(22, 8, 0),
        # Escudo adelantado en el flanco izquierdo, lejos de la cara
        "BL": br(0.05, -0.85, -0.45, M), "ESC": esc((0.12, -1, 0.05), (0, 0, 1), M),
        # Espada recogida atrás a la derecha, con la punta hacia el rival: lista para la estocada
        "BR": br(-0.85, 0.3, -0.45, M), "ESP": esp((-0.25, -1, 0.15), (0, 0, 1), M),
    }
    golpe = {**guardia,
             RAIZ: {"rot": (0, 0, -40), "loc": (0.0, 0.08, 0), "scale": (1.07, 1.07, 0.85)},
             T: rot(2, -14, -28), C: rot(20, -10, 0),
             "BL": br(0.08, -0.78, -0.5, M)}
    tras = {**guardia, RAIZ: {"rot": (0, 0, -35), "loc": (0.0, 0.07, 0), "scale": (1.05, 1.05, 0.88)}}
    return [(1, {}, {}), (5, guardia, {}), (12, guardia, {}), (14, golpe, {}), (18, tras, {}),
            (24, tras, {}), (30, {}, {})]


def _suave(t):
    t = min(max(t, 0.0), 1.0)
    return t * t * (3 - 2 * t)


def rodar():
    """Voltereta hacia delante en el sitio; el centro del cuerpo no se desplaza y rueda sobre el suelo."""
    claves = []
    # Direcciones de reposo reales (en espacio del personaje) para mezclar sin saltos
    bpy.context.view_layer.update()
    qr = q_de(P[RAIZ]).inverted()
    rep = {
        "BR": tuple(qr @ (q_de(P[R]) @ BRAZO_LOCAL[R])), "BL": tuple(qr @ (q_de(P[L]) @ BRAZO_LOCAL[L])),
        "hoja": tuple(qr @ (q_de(P[MR]) @ Vector((0, 0, 1)))),
        "plano": tuple(qr @ (q_de(P[MR]) @ Vector((0, 1, 0)))),
        "normal": tuple(qr @ (q_de(P[ML]) @ Vector((0, -1, 0)))),
        "arriba": tuple(qr @ (q_de(P[ML]) @ Vector((0, 0, 1)))),
    }
    for f in range(1, 23):
        if f <= 3:
            th = 20 * (f - 1) / 2
        elif f <= 15:
            th = 20 + 340 * _suave((f - 3) / 12)
        else:
            th = 360
        k = _suave((f - 1) / 2.5) if f <= 14 else 1 - _suave((f - 14) / 5)
        rad = math.radians(th)

        def mezcla(a, b):
            return tuple(x + (y - x) * k for x, y in zip(a, b))

        pose = {
            RAIZ: {"rot": (th, 0, 0), "loc": (0, 0.42 * math.sin(rad), 0),
                   "scale": mezcla((1, 1, 1), (1.06, 1.06, 0.82))},
            T: rot(*mezcla((0, 0, 0), (25, 0, 0))), C: rot(*mezcla((0, 0, 0), (20, 0, 0))),
            PR: rot(*mezcla((0, 0, 0), (-50, 0, 0))), PL: rot(*mezcla((0, 0, 0), (-45, 0, 0))),
        }
        if k > 0.02:
            pose["BR"] = br(*mezcla(rep["BR"], (-0.25, -0.55, -0.8)))
            pose["BL"] = br(*mezcla(rep["BL"], (0.3, -0.55, -0.8)))
            pose["ESP"] = esp(mezcla(rep["hoja"], (-1.0, 0.1, 0.0)), mezcla(rep["plano"], (0, 0, 1)))
            pose["ESC"] = esc(mezcla(rep["normal"], (1, 0, 0)), mezcla(rep["arriba"], (0, 0, 1)))
        claves.append((f, pose, {"suelo": True}))
    return claves


def recibir_dano():
    return [
        (1, {}, {}),
        (3, {T: rot(-22, 0, 8), C: rot(-18), R: rot(25, 25), L: rot(25, -25), PR: rot(12),
             RAIZ: {"loc": (0, 0.05, 0), "scale": (0.95, 0.95, 1.05)}}, {}),
        (6, {T: rot(-26, 0, 10), C: rot(-20), R: rot(30, 30), L: rot(30, -30), PR: rot(18),
             PL: rot(-8), RAIZ: loc(0, 0.09, 0)}, {}),
        (11, {T: rot(-8, 0, 3), C: rot(-5), R: rot(8, 8), L: rot(8, -8), PR: rot(5),
              RAIZ: loc(0, 0.1, 0)}, {}),
        (18, {}, {}),
    ]


def caer_bocabajo():
    en_suelo = {"BR": br(-0.95, -0.3, 0, "mundo"), "ESP": esp((-0.75, -0.65, 0), (0, 0, 1), "mundo"),
                "BL": br(0.75, 0.6, -0.25, "mundo"), "ESC": esc((0.15, 0, -1), (1, 0.6, 0), "mundo"),
                PR: rot(0, 8), PL: rot(0, -8)}
    tendido = {**en_suelo, RAIZ: {"rot": (88, 0, 0), "loc": (0, -0.07, 0)}, T: rot(2), C: rot(-6, 0, -70)}
    return [
        (1, {}, {}),
        (3, {T: rot(-22, 0, 8), C: rot(-18), R: rot(25, 25), L: rot(25, -25), RAIZ: loc(0, 0.04, 0)}, {}),
        (7, {T: rot(12, 0, -6), C: rot(12), R: rot(35), L: rot(35), PR: rot(-10), PL: rot(15),
             RAIZ: loc(0, 0.02, 0)}, {}),
        (12, {RAIZ: {"rot": (15, 0, 0)}, T: rot(14), C: rot(6), R: rot(-20, 40),
              "BL": br(0.8, -0.2, -0.4), "ESC": esc((0.95, -0.3, 0.0)), PL: rot(10)}, {}),
        (18, {RAIZ: {"rot": (48, 0, 0), "loc": (0, -0.03, 0)}, T: rot(10), C: rot(-12),
              R: rot(-50, 60), "BL": br(0.9, -0.25, -0.1), "ESC": esc((0.4, -0.2, -0.9))}, {}),
        (22, {**en_suelo, RAIZ: {"rot": (86, 0, 0), "loc": (0, -0.06, 0)}, T: rot(4), C: rot(-20)},
         {"suelo": True}),
        (25, {**en_suelo, RAIZ: {"rot": (78, 0, 0), "loc": (0, -0.065, 0)}, C: rot(-14, 0, -40)},
         {"suelo": True, "elevar": 0.03}),
        (29, tendido, {"suelo": True}),
        (40, tendido, {"suelo": True}),
    ]


def _solo_claves(fn):
    return lambda: fn()[0]


CAM = (250, 18, 2.0, (-0.15, 0, 0.45))
ANIMS = {
    # nombre: (fotogramas, bucle, cámara (azimut, elevación, escala, objetivo), función, exportar)
    "reposo": (48, True, CAM, reposo, True),
    "caminar": (24, True, (272, 14, 2.0, (-0.15, 0, 0.45)), caminar, True),
    "correr": (16, True, (272, 14, 2.0, (-0.15, 0, 0.45)), correr, True),
    "saltar": (36, False, (235, 18, 2.3, (-0.1, 0, 0.65)), saltar, True),
    "atacar_1_estocada": (16, False, CAM, _solo_claves(atacar_1), True),
    "atacar_2_tajo_izq_der": (18, False, CAM, _solo_claves(atacar_2), True),
    "atacar_3_tajo_der_izq": (18, False, CAM, _solo_claves(atacar_3), True),
    "atacar_4_tajo_izq_der": (20, False, CAM, _solo_claves(atacar_4), True),
    "atacar_5_golpe_final": (28, False, CAM, _solo_claves(atacar_5), True),
    "combo": (None, False, (232, 26, 2.6, (-0.1, -0.15, 0.45)), combo, False),
    "defender": (30, False, (272, 14, 2.0, (-0.1, 0, 0.45)), defender, True),
    "rodar": (22, False, (200, 18, 2.2, (0, 0, 0.4)), rodar, True),
    "recibir_dano": (18, False, (235, 20, 2.0, (-0.1, 0.05, 0.45)), recibir_dano, True),
    "caer_bocabajo": (40, False, (215, 32, 2.4, (0, -0.4, 0.35)), caer_bocabajo, True),
}


def grabar(nombre):
    ULTIMO_Q.clear()
    for o in ORDEN + [RIG_PEN, RIG_CAPA]:
        ad = o.animation_data_create()
        ad.action = bpy.data.actions.new(f"{nombre}|{o.name}")
    claves = ANIMS[nombre][3]()
    for f, pose, kw in claves:
        clave(f, pose, **kw)
    n, bucle = ANIMS[nombre][0], ANIMS[nombre][1]
    n = n or max(f for f, _, _ in claves)
    hornear_secundario(n, bucle)
    return n


def archivar(nombre, exportar):
    for o in ORDEN + [RIG_PEN, RIG_CAPA]:
        ad = o.animation_data
        act, slot = ad.action, getattr(ad, "action_slot", None)
        if exportar:
            pista = ad.nla_tracks.new()
            pista.name = nombre
            tira = pista.strips.new(nombre, 1, act)
            if slot is not None and hasattr(tira, "action_slot") and tira.action_slot is None:
                tira.action_slot = slot
        ad.action = None
    for o in [RIG_PEN, RIG_CAPA]:
        for pb in o.pose.bones:
            pb.rotation_quaternion = (1, 0, 0, 0)
    aplicar({})


def renderizar(nombre, n, res):
    _, _, (az, el, escala, objetivo), _, _ = ANIMS[nombre]
    cam = kit.camera(f"cam_{nombre}", az, el, target=objetivo, ortho=escala)
    carpeta = FRAMES / nombre
    carpeta.mkdir(parents=True, exist_ok=True)
    sc.render.resolution_x = sc.render.resolution_y = res
    for f in range(1, n + 1):
        sc.frame_set(f)
        kit.render(cam, str(carpeta / f"{f:03d}.png"))


if __name__ == "__main__":
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else sys.argv[1:]
    a_renderizar = args[1:] if args and args[0] == "render" else []
    if a_renderizar:
        kit.cylinder("suelo", 1.1, 1.1, 0.04, kit.material("suelo", "#5E6857", rough=0.95),
                     segments=18, face_front=False, loc=(0, -0.2, -0.02))
        kit.setup_preview(res=320, samples=10, sun=3.8, ambient=1.0)
    for nombre, (_, _, _, _, exportar) in ANIMS.items():
        n = grabar(nombre)
        if nombre in a_renderizar:
            renderizar(nombre, n, 480 if nombre == "combo" else 320)
        archivar(nombre, exportar)
        print("OK", nombre, n)

    bpy.context.view_layer.update()
    for ob in sc.objects:
        ob.select_set(False)
    for ob in [P[RAIZ], *P[RAIZ].children_recursive]:
        ob.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(OUT / "caballero_v3_animado.glb"), export_format="GLB",
                              use_selection=True, export_animations=True,
                              export_animation_mode="NLA_TRACKS", export_anim_slide_to_zero=True)
    print("EXPORT OK")
