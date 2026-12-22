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
import os
import sys
from pathlib import Path

AQUI = Path(__file__).resolve().parent
PROYECTO = AQUI.parents[2]  # carpeta Gaming_Develop
sys.path[:0] = [str(AQUI), str(PROYECTO / "arte" / "kit")]
import bpy  # noqa: E402
from mathutils import Euler, Matrix, Quaternion, Vector  # noqa: E402

import kit  # noqa: E402
# Personaje: el caballero por defecto; «-- personaje esqueleto» anima al esqueleto (mismo muñeco articulado).
ARGS = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
PERSONAJE = "caballero"
if ARGS[:1] == ["personaje"]:
    PERSONAJE, ARGS = ARGS[1], ARGS[2:]
TELA = None
HECH = None  # módulo del hechicero: hechicero_v2 (protagonista) o hechicero_v1 (mago_enemigo); ver más abajo
RUMES = ("rume_anciano", "rume_mujer", "rume_artesano")  # una raza, un solo script (rume_v1.py) con variantes
ALDEANOS_V2 = tuple("aldeano_" + t for t in ("granjero", "herrero", "lenador", "panadera", "pescador", "pastora", "anciana", "nino", "nina", "mercader", "tabernera", "guardia"))  # aldeano_v2.py con variantes
CORTE = ("sacerdote", "curandero", "hechicero_oscuro", "mago_negro", *RUMES, *ALDEANOS_V2)  # la corte de la sala del trono (ropa larga, como la realeza)
if PERSONAJE in ("esqueleto", "arquero", "esqueleto_sin_escudo", "esqueleto_mago"):
    sys.path.insert(0, str(PROYECTO / "arte" / "personajes" / "esqueleto"))
    from esqueleto_v1 import PIVOTES  # noqa: E402
    from esqueleto_v1 import construir as _construir_esqueleto  # noqa: E402
    VARIANTE = {"arquero": "arco", "esqueleto_sin_escudo": "sin_escudo", "esqueleto_mago": "mago"}.get(PERSONAJE,
                                                                                                    "espada")

    def construir():
        return _construir_esqueleto(VARIANTE)
    ARCHIVO = f"{PERSONAJE}_v1_animado.glb"
elif PERSONAJE.startswith(("rey", "reina")) or PERSONAJE in CORTE:
    # Personajes «de tela» (ropa larga con muelles): la realeza y la corte (tarea sacerdote-curandero-oscuro). Su
    # script da pivotes(), medidas() (lo que leen las colisiones), construir(), CLIPS y, si los tiene, MUELLES
    # (cadenas propias: ver cadenas()). Las medidas pueden pedir «zancada» (giro de las piernas; 0,45 por defecto),
    # «brazos» (balanceo de los brazos) y «flota» (alto y vaivén, sin pies).
    import importlib
    _carpeta = "realeza" if PERSONAJE.startswith(("rey", "reina")) else "rume" if PERSONAJE in RUMES else "aldeano" if PERSONAJE in ALDEANOS_V2 else PERSONAJE
    sys.path.insert(0, str(PROYECTO / "arte" / "personajes" / _carpeta))
    # tarea mejora-modelos-realeza: la realeza va por la v2; con ARTE_V1=1 se construye la v1 (para comparar holguras)
    _v = 1 if os.environ.get("ARTE_V1") or _carpeta not in ("realeza", "sacerdote", "curandero") else 2
    TELA = importlib.import_module("aldeano_v2" if PERSONAJE in ALDEANOS_V2 else f"{_carpeta}_v{_v}")
    PIVOTES = TELA.pivotes(PERSONAJE)
    MEDIDAS = TELA.medidas(PERSONAJE)

    def construir():
        return TELA.construir(PERSONAJE)
    ARCHIVO = f"{PERSONAJE}_v{_v}_animado.glb"
    if hasattr(TELA, "ALA_CADENAS"):  # ropa larga Y sombrero (mago negro): las medidas del sombrero también son suyas
        HECH = TELA
elif PERSONAJE == "capitan":  # el caballero con uniforme de capitán; todos sus clips (tarea capitan)
    sys.path.insert(0, str(PROYECTO / "arte" / "personajes" / "capitan"))
    import importlib  # tarea mejora-modelos-realeza: v2 (ARTE_V1=1 construye la v1, para comparar holguras)
    _vc = 1 if os.environ.get("ARTE_V1") else 2
    _cap = importlib.import_module(f"capitan_v{_vc}")
    PIVOTES, construir = _cap.PIVOTES, _cap.construir
    ARCHIVO = f"capitan_v{_vc}_animado.glb"
elif PERSONAJE == "mago_enemigo":
    # El mago v1 (tarea mago-v2): el caballero con la túnica v1 y SIN lo que no es del mago (coraza, yelmo, penacho,
    # espada, escudo). Queda para una futura tarea de enemigo; no va al juego todavía. Los 20 clips del protagonista.
    # Las mallas del caballero se borran justo antes de exportar (solo_mago), no al construir: los clips apoyan el
    # cuerpo en el suelo con ellas (min_z) y así la animación sale idéntica a la del protagonista.
    from caballero_v3 import PIVOTES as _PIV  # noqa: E402
    from caballero_v3 import construir as _construir_caballero  # noqa: E402
    import hechicero_v1 as HECH  # noqa: E402
    PIVOTES = ["MagoEnemigo"] + list(_PIV[1:])

    def construir():
        piezas = _construir_caballero()
        HECH.anadir_hechicero()
        piezas[_PIV[0]].name = "MagoEnemigo"
        piezas["MagoEnemigo"] = piezas.pop(_PIV[0])
        return piezas
    ARCHIVO = "mago_enemigo_v1_animado.glb"
else:
    from caballero_v3 import PIVOTES  # noqa: E402
    from caballero_v3 import construir as _construir_caballero  # noqa: E402
    import hechicero_v2 as HECH  # noqa: E402  (tarea mago-v2: la túnica nueva)

    def construir():
        # El protagonista lleva TODAS sus piezas (coraza y túnica, espada y bastón, escudo): el juego
        # enseña las del equipo puesto. Así todas las animaciones sirven para cualquier combinación.
        piezas = _construir_caballero()
        HECH.anadir_hechicero()
        import fundas  # tarea guardar-armas: copias de las armas a la espalda (el juego las enseña al guardarlas)
        fundas.anadir_fundas()
        return piezas
    ARCHIVO = "caballero_v3_animado.glb"

if TELA is None:  # medidas de la túnica del hechicero (v2: faldón, pie, capa), o ninguna
    MEDIDAS = HECH.medidas() if HECH is not None and hasattr(HECH, "medidas") else {}
OUT = PROYECTO / "arte" / "exportados" / PERSONAJE
FRAMES = PROYECTO / "arte" / "previews" / PERSONAJE / "fotogramas"  # ignorado por git
FPS = 24

TODO = construir()
P = {n: TODO[n] for n in PIVOTES}
if "baston" in bpy.data.objects:  # el bastón del hechicero gira por su cuenta respecto a la mano (ver clave)
    P["baston"] = bpy.data.objects["baston"]
if "sombrero" in bpy.data.objects:  # se aplasta si rozaría el suelo (ver clave)
    P["sombrero"] = bpy.data.objects["sombrero"]
RIG_PEN, RIG_CAPA = TODO.get("rig_penacho"), TODO.get("rig_capa")  # el esqueleto no tiene penacho
RIG_ALA = bpy.data.objects.get("rig_ala")  # ala flexible del sombrero del hechicero
RIG_COPA = bpy.data.objects.get("rig_copa")  # y su copa, que se cimbrea
RIG_FAL = bpy.data.objects.get("rig_faldon")  # y los faldones de su abrigo
RIG_PELO = bpy.data.objects.get("rig_pelo")  # melena de la realeza
RIG_MANGAS = [r for r in (bpy.data.objects.get("rig_manga_R"), bpy.data.objects.get("rig_manga_L")) if r]  # realeza
RIGS_ACT = [r for r in (RIG_PEN, RIG_CAPA, RIG_ALA, RIG_COPA, RIG_FAL, RIG_PELO, *RIG_MANGAS) if r is not None]
TELA_SI = PERSONAJE.startswith(("rey", "reina")) or PERSONAJE in CORTE
MUELLES_EXTRA = [(bpy.data.objects[r], spec) for r, spec in getattr(TELA if TELA_SI else HECH, "MUELLES", {}).items()
                 if r in bpy.data.objects]  # (no todas las variantes de los Rumes llevan barba o trenzas)
RIGS_ACT += [r for r, _ in MUELLES_EXTRA]
# Viento relativo de cada clip (m/s², marco del mundo): las animaciones van en el sitio, así que al andar o correr
# la tela no notaría el avance. Se simula como un empuje del aire hacia atrás (+Y), con rachas suaves.
VIENTO = {"caminar": (0, 2.2, 0), "correr": (0, 4.5, 0), "esprintar": (0, 6.5, 0), "ataque_carrera": (0, 4.5, 0),
          "caminar_atras": (0, -1.2, 0),
          "paso_der": (1.3, 0, 0), "paso_izq": (-1.3, 0, 0), "saltar": (0, 0.8, 1.0)}
VIENTO_BASE = Vector((0, 0, 0))
VIENTO_ACT = Vector((0, 0, 0))


def rachas(f, n):
    """Viento del fotograma f: el del clip con dos rachas por ciclo (periódico: no rompe el bucle)."""
    VIENTO_ACT[:] = VIENTO_BASE * (1 + 0.3 * math.sin(4 * math.pi * f / n))
ORDEN = list(P.values())
sc = bpy.context.scene
sc.render.fps = FPS

RAIZ, T, C = PIVOTES[0], "torso", "cabeza"
PR, PL, R, L, MR, ML = "pierna_R", "pierna_L", "hombro_R", "hombro_L", "mano_R", "mano_L"
CP = "capa"
QUAT = [R, L, MR, ML] + (["baston"] if "baston" in P else [])
for n in QUAT:
    P[n].rotation_mode = "QUATERNION"
bpy.context.view_layer.update()
REPOSO = {o.name: (o.location.copy(), o.rotation_euler.copy(), o.rotation_quaternion.copy(),
                   o.scale.copy()) for o in ORDEN}
BRAZO_LOCAL = {R: Vector((-0.02, 0, -0.165)).normalized(), L: Vector((0.02, 0, -0.165)).normalized()}
# Bastón: la mano comparte animación con la espada, pero el bastón no debe seguir los giros de muñeca de la espada
# (con ellos atravesaba el sombrero y el suelo). Su pivote se reorienta en cada clave: por defecto va erguido en
# el marco del torso, un poco hacia fuera; un clip puede pedir otra dirección con la clave «BAST», y algunos
# clips compartidos tienen la suya en BAST_CLIP.
BASTON = P.get("baston")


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


def bast(direccion, plano=(0, -1, 0), marco=None):
    """Hacia dónde apunta el bastón (de la mano al cristal) y su eje Y local (el garfio mira hacia Y×dir).
    marco: None = personaje, "mundo" o "torso"."""
    return {"dir": direccion, "plano": plano, "marco": marco}


BAST_REPOSO = bast((-0.5, -0.12, 1), (0, -1, 0), "torso")
if HECH is not None and hasattr(HECH, "BAST_REPOSO"):  # v2: el ala es más ancha, el bastón va más abierto
    BAST_REPOSO = bast(HECH.BAST_REPOSO, (0, -1, 0), "torso")
if TELA_SI and "bast_reposo" in MEDIDAS:  # bastón largo (hechicero oscuro, báculo del sacerdote): casi vertical
    BAST_REPOSO = bast(MEDIDAS["bast_reposo"], MEDIDAS.get("bast_plano", (0, -1, 0)), "torso")
BAST_CLIP = {
    # Voltereta: el bastón paralelo al eje del giro (hacia su derecha), así nunca se clava en el suelo.
    # (solo durante el giro: fotogramas 3–13; al empezar y al acabar va erguido como siempre).
    "rodar": (bast((-1, 0, 0.04), (0, -1, 0), "mundo"), 3, 13),
}
CLIP_ACTUAL = None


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
        if o.type == "MESH" and o not in armas and not o.name.startswith(("mago_", "funda_")):
            mw = o.matrix_world
            for v in o.data.vertices:
                m = min(m, (mw @ v.co).z)
    return m


ULTIMO_Q = {}


def aplastar_sombrero(margen=0.04):  # holgada: el ala flexible se dobla con sus muelles después
    """Encoge el sombrero del hechicero (escala uniforme desde el centro del ala) lo justo para que no
    atraviese el suelo. Escala mínima 0,6; en casi todos los clips se queda en 1."""
    som = P["sombrero"]
    som.scale = (1, 1, 1)
    piezas = [o for o in som.children_recursive if o.type == "MESH"]

    def hondo():
        bpy.context.view_layer.update()
        return min((o.matrix_world @ v.co).z for o in piezas for v in o.data.vertices)
    if hondo() >= margen:
        return
    lo, hi = 0.6, 1.0
    for _ in range(12):
        m = (lo + hi) / 2
        som.scale = (m, m, m)
        lo, hi = (m, hi) if hondo() >= margen else (lo, m)
    som.scale = (lo, lo, lo)


# La realeza lleva ropa larga: da pasos más cortos (con la zancada del caballero, al correr la punta del zapato subía
# hasta la cintura y atravesaba la falda). Factor sobre el giro de las piernas en todas sus claves.
ZANCADA_REALEZA = 0.45


def clave(frame, pose, suelo=False, elevar=0.0):
    sc.frame_set(frame)
    aplicar(pose)
    if TELA_SI:
        zancada = MEDIDAS.get("zancada", ZANCADA_REALEZA)
        for n in ("pierna_R", "pierna_L"):
            if n in QUAT:
                P[n].rotation_quaternion = Quaternion().slerp(P[n].rotation_quaternion, zancada)
            else:
                P[n].rotation_euler = [a * zancada for a in P[n].rotation_euler]
    if "BR" in pose:
        dirigir_brazo(R, pose["BR"])
    if "BL" in pose:
        dirigir_brazo(L, pose["BL"])
    if TELA_SI and "brazos" in MEDIDAS:  # brazos que se balancean menos (el hechicero oscuro se desliza)
        for n in (R, L):
            P[n].rotation_quaternion = REPOSO[n][2].slerp(P[n].rotation_quaternion, MEDIDAS["brazos"])
    if "ESP" in pose:
        s = pose["ESP"]
        orientar_mano(MR, al_mundo(s["plano"], s.get("marco")), al_mundo(s["hoja"], s.get("marco")), "z")
    if "ESC" in pose:
        s = pose["ESC"]
        orientar_mano(ML, -al_mundo(s["normal"], s.get("marco")), al_mundo(s["arriba"], s.get("marco")), "y")
    if BASTON is not None:
        s = pose.get("BAST")
        if s is None and CLIP_ACTUAL in BAST_CLIP:
            spec, f0, f1 = BAST_CLIP[CLIP_ACTUAL]
            s = spec if f0 <= frame <= f1 else None
        s = s or BAST_REPOSO
        bpy.context.view_layer.update()
        if s.get("marco") == "torso":
            q = q_de(P[T])
            z, y = q @ Vector(s["dir"]).normalized(), q @ Vector(s["plano"]).normalized()
        else:
            z, y = al_mundo(s["dir"], s.get("marco")), al_mundo(s["plano"], s.get("marco"))
        y = (y - y.dot(z) * z).normalized()
        deseado = Matrix((y.cross(z), y, z)).transposed()
        BASTON.rotation_quaternion = q_de(BASTON.parent).inverted() @ deseado.to_quaternion()  # su mano (der. o izq.)
    if suelo:
        P[RAIZ].location.z += -min_z() + elevar
    if "sombrero" in P:
        aplastar_sombrero()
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

    def __init__(self, arm, nombres, rigidez, amort=0.12, grav=0.5, colision=None, arrastre=1.0, iteraciones=3,
                 cierre=False):
        self.arm = arm
        # iteraciones de largos + colisión por subpaso; «cierre»: un último ajuste de largos tras la colisión. Al
        # hornear solo cuenta la dirección de cada hueso con su largo de reposo: si la colisión acorta un tramo (la
        # capa contra el suelo), el hueso siguiente salía de más y atravesaba el suelo (túnica v2).
        self.iteraciones, self.cierre = iteraciones, cierre
        self.arrastre = arrastre  # cuánto le afecta el viento relativo (VIENTO_ACT)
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
        g = (Vector((0, 0, -9.8 * self.grav)) + VIENTO_ACT * self.arrastre) * dt * dt
        for s in range(1, sub + 1):
            Ts = [a.lerp(b, s / sub) for a, b in zip(self.T, T1)]
            for j in range(1, len(self.x)):
                v = (self.x[j] - self.xp[j]) * (1 - self.amort)
                self.xp[j] = self.x[j].copy()
                self.x[j] = self.x[j] + v + g + (Ts[j] - self.x[j]) * self.k[j]
            self.x[0] = Ts[0].copy()
            for _ in range(self.iteraciones):
                for j in range(1, len(self.x)):
                    L = (Ts[j] - Ts[j - 1]).length
                    d = self.x[j] - self.x[j - 1]
                    if d.length > 1e-9:
                        self.x[j] = self.x[j - 1] + d.normalized() * L
                if self.colision:
                    self.colision(self.x)
            if self.cierre:
                for j in range(1, len(self.x)):
                    L = (Ts[j] - Ts[j - 1]).length
                    d = self.x[j] - self.x[j - 1]
                    if d.length > 1e-9:
                        self.x[j] = self.x[j - 1] + d.normalized() * L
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


def radio_tronco(z):
    """Radio (marco del torso) que no atraviesan capa y melena a la altura z: el del caballero o, en la realeza,
    el de sus medidas (de arriba, a 20 cm, a abajo, a -15 cm: incluye los faldones)."""
    if TELA_SI and "tronco_perfil" in MEDIDAS:  # perfil por alturas (de arriba abajo): esclavinas, barrigas...
        perfil = MEDIDAS["tronco_perfil"]
        if z >= perfil[0][0]:
            return perfil[0][1]
        for (z0, r0), (z1, r1) in zip(perfil, perfil[1:]):
            if z1 <= z <= z0:
                return r0 + (r1 - r0) * (z0 - z) / (z0 - z1)
        return perfil[-1][1]
    if TELA_SI:
        ra, rb = MEDIDAS["tronco_r"]
        return ra + (rb - ra) * min(max((0.2 - z) / 0.35, 0), 1)
    return 0.17 + 0.04 * min(max((0.05 - z) / 0.15, 0), 1)


def colision_capa(x):
    M = P[T].matrix_world
    Mi = M.inverted()
    for j in range(1, len(x)):
        p = Mi @ x[j]
        rmin = radio_tronco(p.z)
        r = math.hypot(p.x, p.y)
        if r < rmin:
            f = rmin / max(r, 1e-6)
            p.x, p.y = p.x * f, p.y * f
            x[j] = M @ p
        tope_fundas(x, j, M, TOPE_CAPA)
        if x[j].z < 0.02:  # tampoco atraviesa el suelo
            x[j].z = 0.02


# Capa contenida (tarea guardar-armas): en los clips con las armas a la espalda, la capa no pasa por detrás de ellas.
# Tope en el marco del torso (y = hacia atrás) para las juntas de la capa: la espada (la pieza más cercana a la
# espalda) está a ≈ 0,245 m con la coraza; con la túnica, el bastón a ≈ 0,375 (las juntas de su capa van 4,5 cm por
# dentro de la tela). Ver fundas.py.
CLIPS_CAPA_CONTENIDA = ("reposo_libre", "caminar_libre", "correr_libre", "esprintar_libre",
                        "respetos", "arrodillarse", "hurgar", "incorporarse")  # y los del memorial
TOPE_CAPA, TOPE_CAPA_MAGO = 0.205, 0.315


def tope_fundas(x, j, M, ymax):
    if CLIP_ACTUAL not in CLIPS_CAPA_CONTENIDA or PERSONAJE != "caballero":
        return
    p = M.inverted() @ x[j]
    if p.y > ymax:
        p.y = ymax
        x[j] = M @ p


# Altura mínima de las juntas de los faldones: la realeza los lleva hasta casi el suelo y, a 2 cm, el bajo se
# veía hundido (en el juego, además, dentro de la alfombra).
SUELO_FALDON = 0.04 if TELA_SI else 0.02


def colision_faldon(x):
    """Los faldones no se meten en el tronco (cilindro de 19 cm) ni en las piernas (cápsulas), ni bajo el suelo."""
    M = P[T].matrix_world
    Mi = M.inverted()
    piernas = []  # cápsulas (a, b, radio)
    for lado in ("R", "L"):
        Pm = P[f"pierna_{lado}"].matrix_world
        if TELA_SI:  # pierna y, aparte, el pie hasta la punta del zapato (medidas de realeza_v1)
            fin, rp = MEDIDAS.get("pierna", ((0, -0.02, -0.15), 0.09))  # (los Rumes las tienen más largas)
            piernas.append((Pm @ Vector((0, 0, 0.02)), Pm @ Vector(fin), rp))
        else:  # (la túnica v2 pide más margen: la tela entre cadenas no choca)
            piernas.append((Pm @ Vector((0, 0, 0.02)), Pm @ Vector((0, -0.02, -0.17)), MEDIDAS.get("pierna_r", 0.085)))
        if MEDIDAS.get("pie"):  # (el hechicero oscuro flota: no tiene pies)
            a, b, rp = MEDIDAS["pie"]
            piernas.append((Pm @ Vector(a), Pm @ Vector(b), rp))
    for j in range(1, len(x)):
        p = Mi @ x[j]
        if "faldon_z" in MEDIDAS:  # (la realeza, la corte y la túnica v2 del hechicero)
            # Ropa larga: no se hunde hacia dentro de su forma de reposo (al 92 %). Al correr el torso se inclina y,
            # sin esto, la tela de delante caía hacia el cuerpo y se arrugaba bajo el cinturón.
            (za, zb), (ra, rb) = MEDIDAS["faldon_z"], MEDIDAS["faldon_r"]
            tt = min(max((za - p.z) / (za - zb), 0.0), 1.0)
            fmin = 0.92 if CLIP_ACTUAL in MEDIDAS.get("faldon_min_salvo", (CLIP_ACTUAL,)) else MEDIDAS["faldon_min"]
            rmin = (ra + (rb - ra) * tt ** 1.2) * fmin
            dy = p.y - 0.005
            r = math.hypot(p.x, dy)
            if r < rmin:
                f = rmin / max(r, 1e-6)
                p.x, p.y = p.x * f, 0.005 + dy * f
                x[j] = M @ p
        else:
            r = math.hypot(p.x, p.y)
            if p.z > -0.04 and r < 0.19:
                f = 0.19 / max(r, 1e-6)
                p.x, p.y = p.x * f, p.y * f
                x[j] = M @ p
        for a, b, rc in piernas:
            ab = b - a
            s = min(max((x[j] - a).dot(ab) / ab.length_squared, 0), 1)
            q = a + ab * s
            d = x[j] - q
            if d.length < rc:
                x[j] = q + (d.normalized() if d.length > 1e-6 else Vector((0, 1, 0))) * rc
        if x[j].z < MEDIDAS.get("suelo_faldon", SUELO_FALDON):
            x[j].z = MEDIDAS.get("suelo_faldon", SUELO_FALDON)


def colision_penacho(x):
    centro = P[C].matrix_world @ Vector((0, 0.01, 0.22))
    for j in range(1, len(x)):
        d = x[j] - centro
        if d.length < 0.30:
            x[j] = centro + d.normalized() * 0.30
        if x[j].z < 0.03:  # ahora que es blanda, en la voltereta se apoyaría bajo el suelo
            x[j].z = 0.03


def colision_pelo(x):
    """El pelo no se mete en la cabeza (el elipsoide del rostro, con margen) ni en el tronco, ni bajo el suelo."""
    M = P[C].matrix_world
    Mi = M.inverted()
    c = Vector(MEDIDAS["cara_c"])
    s = Vector(MEDIDAS["cara_s"])
    radio = MEDIDAS["pelo_r"] + 0.012
    for j in range(1, len(x)):
        q = (Mi @ x[j] - c)
        q = Vector((q.x / s.x, q.y / s.y, q.z / s.z))  # al espacio en que la cabeza es una esfera
        if q.length < radio:
            q = q.normalized() * radio
            x[j] = M @ (c + Vector((q.x * s.x, q.y * s.y, q.z * s.z)))
    colision_capa(x)


def colision_barba(x):
    """Barbas y trenzas gruesas de los Rumes: como el pelo, pero con el grosor del mechón (MEDIDAS["barba_grosor"]) y
    apartándose de los brazos (un cono del hombro a la mano), que al saludar pasan por delante del pecho."""
    colision_pelo(x)
    M = P[T].matrix_world
    Mi = M.inverted()
    for j in range(2, len(x)):  # (la junta 1 sale de la barbilla: ahí manda la cara)
        for h, m in ((R, MR), (L, ML)):
            a, b = P[h].matrix_world.translation, P[m].matrix_world.translation
            ab = b - a
            s = min(max((x[j] - a).dot(ab) / ab.length_squared, 0), 1.25)
            d = x[j] - (a + ab * s)
            rc = MEDIDAS["barba_brazo"][0] + (MEDIDAS["barba_brazo"][1] - MEDIDAS["barba_brazo"][0]) * s
            if d.length < rc:
                x[j] = a + ab * s + d.normalized() * rc
        p = Mi @ x[j]
        rmin = radio_tronco(p.z) + MEDIDAS["barba_grosor"]
        r = math.hypot(p.x, p.y)
        if r < rmin:
            f = rmin / max(r, 1e-6)
            x[j] = M @ Vector((p.x * f, p.y * f, p.z))


def colision_manga(rig):
    """Colisión de una manga de tela (realeza): no se acerca al eje del brazo más de rig["radio_min"] (así no se
    mete en la mano). El rig cuelga del hombro, en su mismo marco; el eje va por x = rig["eje_x"]."""
    cx, rmin = rig["eje_x"], rig["radio_min"]

    def colision(x):
        M = rig.matrix_world
        Mi = M.inverted()
        for j in range(1, len(x)):
            p = Mi @ x[j]
            dx, dy = p.x - cx, p.y
            r = math.hypot(dx, dy)
            if r < rmin:
                f = rmin / max(r, 1e-6)
                x[j] = M @ Vector((cx + dx * f, dy * f, p.z))
            if HECH is not None and hasattr(HECH, "CARA_C"):  # mangas del hechicero: tampoco entran en la cara
                c = P[C].matrix_world @ Vector(HECH.CARA_C)
                d = x[j] - c
                if d.length < HECH.CARA_R + 0.03:
                    x[j] = c + d.normalized() * (HECH.CARA_R + 0.03)
    return colision


def _num_cadenas(rig, pref):
    """Cuántas cadenas «<pref><k>_<i>» tiene un rig."""
    return len({b.name.rsplit("_", 1)[0] for b in rig.data.bones if b.name.startswith(pref)})


def colision_ala(x):
    """El ala no se mete en la cabeza (esfera del rostro con margen) ni sube por encima de su arranque."""
    suelo = getattr(HECH, "ALA_SUELO", None)
    for j in range(1, len(x)) if suelo is not None else ():  # el mago negro: su sombrero acaba en el suelo
        x[j].z = max(x[j].z, suelo)
    if P[C].matrix_world.to_scale().x < 0.8:  # ...y la cabeza ha encogido dentro de él: ya no empuja
        return
    centro = P[C].matrix_world @ Vector(HECH.CARA_C)
    for j in range(1, len(x)):
        d = x[j] - centro
        if d.length < HECH.CARA_R + 0.05:
            x[j] = centro + d.normalized() * (HECH.CARA_R + 0.05)


def colision_copa(x):
    """La copa, como el ala, no entra en la cabeza; y su punta blanda no atraviesa el suelo (voltereta, caída)."""
    colision_ala(x)
    for j in range(1, len(x)):  # las juntas van por el eje del tubo: el fieltro tiene unos centímetros alrededor
        if x[j].z < 0.08:
            x[j].z = 0.08


def colision_capa_mago(x):
    """Capa de la túnica v2: no se mete en el tronco ni el faldón (perfil MEDIDAS["capa_perfil"]), ni en los brazos
    con sus mangas, ni en las piernas, ni en la cabeza (voltereta), ni bajo el suelo."""
    M = P[T].matrix_world
    Mi = M.inverted()
    dentro = getattr(HECH, "CAPA_HUESOS_DENTRO", 0.0)  # las juntas van por dentro de la tela: se descuenta
    perfil = [(z, r - dentro + 0.012) for z, r in MEDIDAS["capa_perfil"]]
    # boca abajo (voltereta), la tela que va por fuera de los huesos queda por debajo de ellos: más margen al suelo
    suelo = MEDIDAS["suelo_capa"] + 1.3 * dentro * max(0.0, -(M.to_3x3() @ Vector((0, 0, 1))).z)
    capsulas = []  # (a, b, radio) en el mundo
    for lado in ("R", "L"):
        H_ = P[f"hombro_{lado}"].matrix_world
        capsulas.append((H_ @ Vector((0, 0, 0.0)), H_ @ Vector((0.02 if lado == "L" else -0.02, 0, -0.2)), 0.165 - dentro))
        Pm = P[f"pierna_{lado}"].matrix_world
        capsulas.append((Pm @ Vector((0, 0, 0.02)), Pm @ Vector((0, -0.02, -0.17)), 0.09))
    cabeza = (P[C].matrix_world @ Vector(HECH.CARA_C), HECH.CARA_R + 0.03)
    for j in range(1, len(x)):
        p = Mi @ x[j]
        rmin = perfil[0][1] if p.z >= perfil[0][0] else perfil[-1][1]
        for (z0, r0), (z1, r1) in zip(perfil, perfil[1:]):
            if z1 <= p.z <= z0:
                rmin = r0 + (r1 - r0) * (z0 - p.z) / (z0 - z1)
        dy = p.y - 0.02
        r = math.hypot(p.x, dy)
        if r < rmin:
            f = rmin / max(r, 1e-6)
            p.x, p.y = p.x * f, 0.02 + dy * f
            x[j] = M @ p
        for a, b, rc in capsulas:
            ab = b - a
            s_ = min(max((x[j] - a).dot(ab) / ab.length_squared, 0), 1)
            q = a + ab * s_
            d = x[j] - q
            if d.length < rc:
                x[j] = q + (d.normalized() if d.length > 1e-6 else Vector((0, 1, 0))) * rc
        d = x[j] - cabeza[0]
        if d.length < cabeza[1]:
            x[j] = cabeza[0] + d.normalized() * cabeza[1]
        tope_fundas(x, j, M, TOPE_CAPA_MAGO)
        if x[j].z < suelo:
            x[j].z = suelo


def cadenas():
    lista = []
    if RIG_ALA is not None:
        for k in range(HECH.ALA_CADENAS):
            lista.append(Cadena(RIG_ALA, [f"ala{k}_{i}" for i in range(2)], [0, 0.35, 0.2], amort=0.14,
                                grav=0.35, colision=colision_ala))
    if RIG_COPA is not None:  # fieltro: firme en la base, blanda hacia la punta
        nh = getattr(HECH, "COPA_HUESOS", 4)
        lista.append(Cadena(RIG_COPA, [f"copa_{i}" for i in range(nh)],
                            getattr(HECH, "COPA_RIGIDEZ", [0, 0.45, 0.22, 0.12, 0.07]), amort=0.09,
                            grav=0.3, colision=colision_copa))
    if RIG_PEN is not None:
        # v3.1: pluma más blanda (antes 0,30 → 0,07; ahora 0,15 → 0,04): la base aguanta, la punta se deja llevar.
        lista.append(Cadena(RIG_PEN, [f"pluma_{i}" for i in range(6)],
                            [0, 0.15, 0.10, 0.07, 0.055, 0.045, 0.04], amort=0.075, grav=0.35,
                            colision=colision_penacho, arrastre=0.35))
    if RIG_CAPA is not None and TELA_SI:  # capa del rey: más cadenas y más suelta (×0,7)
        n = _num_cadenas(RIG_CAPA, "capa")
        for k in range(n):
            f = 0.7 * (0.9 + 0.2 * k / (n - 1))
            lista.append(Cadena(RIG_CAPA, [f"capa{k}_{i}" for i in range(3)],
                                [0, 0.09 * f, 0.05 * f, 0.03 * f], amort=0.07, grav=0.6,
                                colision=colision_capa))
    for k, f in ((0, 0.9), (1, 1.0), (2, 1.1)) if RIG_CAPA is not None and not TELA_SI else ():
        lista.append(Cadena(RIG_CAPA, [f"capa{k}_{i}" for i in range(3)],
                            [0, 0.09 * f, 0.05 * f, 0.03 * f], amort=0.07, grav=0.6,
                            colision=colision_capa))
    # pelo: una cadena por tira (kit.tiras_pelo). El primer hueso, de la raíz a donde deja el cráneo, firme; lo que
    # cuelga, blando. Cada tira un poco distinta (f), para que no se muevan como una sola lámina.
    tiras = len({b.name.rsplit("_", 1)[0] for b in RIG_PELO.data.bones}) if RIG_PELO is not None else 0
    for k in range(tiras):
        f = 0.85 + 0.3 * ((k * 7) % 5) / 4
        lista.append(Cadena(RIG_PELO, [f"pelo{k}_{i}" for i in range(3)], [0, 0.4, 0.11 * f, 0.07 * f], amort=0.09,
                            grav=0.55, colision=colision_pelo, arrastre=0.5))
    if RIG_FAL is not None and TELA_SI:  # realeza (mejora-realeza): 3 huesos por cadena, más blandos
        for k in range(_num_cadenas(RIG_FAL, "faldon")):
            lista.append(Cadena(RIG_FAL, [f"faldon{k}_{i}" for i in range(3)], [0, 0.35, 0.07, 0.04], amort=0.11,
                                grav=0.6, colision=colision_faldon, arrastre=0.5))
    elif RIG_FAL is not None and getattr(HECH, "FALDON_HUESOS", 2) == 3:  # túnica v2: al tobillo, con abertura
        nc = _num_cadenas(RIG_FAL, "faldon")
        for k in range(nc):
            borde = k in (0, nc - 1)  # las dos cadenas de la abertura, algo más firmes: no aletean tanto
            lista.append(Cadena(RIG_FAL, [f"faldon{k}_{i}" for i in range(3)],
                                [0, 0.38, 0.12, 0.08] if borde else [0, 0.32, 0.08, 0.05], amort=0.11,
                                grav=0.6, colision=colision_faldon, arrastre=0.5, iteraciones=6, cierre=True))
    elif RIG_FAL is not None:  # hechicero v1: tal cual
        for k in range(_num_cadenas(RIG_FAL, "faldon")):
            lista.append(Cadena(RIG_FAL, [f"faldon{k}_{i}" for i in range(2)], [0, 0.2, 0.12], amort=0.12,
                                grav=0.6, colision=colision_faldon, arrastre=0.5))
    for rig in RIG_MANGAS:  # mangas de tela de la realeza
        lado = rig.name[-1]
        for k in range(_num_cadenas(rig, f"manga{lado}")):
            lista.append(Cadena(rig, [f"manga{lado}{k}_{i}" for i in range(2)], [0, 0.15, 0.08], amort=0.1,
                                grav=0.5, colision=colision_manga(rig), arrastre=0.4))
    for rig, spec in MUELLES_EXTRA:  # cadenas propias de un personaje de la corte (MUELLES de su script)
        # spec: pref (huesos «<pref><k>_<i>»), rigidez (una por junta), y opcionales amort, grav (negativa: tira hacia
        # arriba, como una llama), arrastre y colision (nombre: «pelo» → colision_pelo, «capa» → colision_capa...)
        col = globals()[f"colision_{spec['colision']}"] if spec.get("colision") else None
        nh = len(spec["rigidez"]) - 1
        for k in range(_num_cadenas(rig, spec["pref"])):
            lista.append(Cadena(rig, [f"{spec['pref']}{k}_{i}" for i in range(nh)], spec["rigidez"],
                                amort=spec.get("amort", 0.1), grav=spec.get("grav", 0.5), colision=col,
                                arrastre=spec.get("arrastre", 0.5), iteraciones=spec.get("iteraciones", 3),
                                cierre=spec.get("cierre", False)))
    return lista


def flotar(n, ultimo):
    """Sin pies (hechicero oscuro): el cuerpo va MEDIDAS["flota"][0] m más alto y sube y baja ±[1] m, un ciclo por
    clip (si el clip es un bucle, el vaivén también). Se hornea en la raíz fotograma a fotograma sobre lo que ya
    traía el clip (el pequeño bote del paso)."""
    alto, amp = MEDIDAS["flota"]
    zs = []
    for f in range(1, ultimo + 1):
        sc.frame_set(f)
        zs.append(P[RAIZ].location.z)
    for f, z in zip(range(1, ultimo + 1), zs):
        P[RAIZ].location.z = z + alto + amp * math.sin(2 * math.pi * (f - 1) / n)
        P[RAIZ].keyframe_insert("location", index=2, frame=f)


def hornear_secundario(n_frames, bucle):
    cs = cadenas()
    sc.frame_set(1)
    for c in cs:
        c.reset()
    if bucle:
        for ciclo in range(3):
            for f in range(1, n_frames + 1):
                sc.frame_set(f)
                rachas(f, n_frames)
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


def esprintar():
    """Carrera (tarea correr): más inclinado que «correr», zancada más larga y alta, brazos con más vaivén (nunca por
    encima del hombro). Espada baja arrastrada atrás y escudo al costado, como en «correr». Ciclo de 12 fotogramas
    (0,5 s, dos zancadas), con la misma pierna delante al empezar que «caminar» y «correr» (la mezcla no las cruza)."""
    hoja_a = esp((-0.5, 0.85, 0.14), (0, 0, 1))
    hoja_b = esp((-0.5, 0.85, 0.10), (0, 0, 1))
    escudo = esc((0.85, -0.5, 0))
    a = {PR: rot(-46), PL: rot(48), R: rot(38), L: rot(-32), T: rot(22, 0, -6), C: rot(-17, 0, 5),
         RAIZ: loc(0, 0, -0.06), CP: rot(22), "ESP": hoja_a, "ESC": escudo}
    vuelo = {T: {"rot": (22, 0, 0), "loc": (0, 0, 0.012)}, C: rot(-17), RAIZ: loc(0, 0, 0.07), CP: rot(22),
             "ESP": esp((-0.52, 0.83, 0.18), (0, 0, 1)), "ESC": escudo}
    b = {PR: rot(48), PL: rot(-46), R: rot(-32), L: rot(16), T: rot(22, 0, 6), C: rot(-17, 0, -5),
         RAIZ: loc(0, 0, -0.06), CP: rot(22), "ESP": hoja_b, "ESC": escudo}
    return [(1, a, {}), (4, vuelo, {}), (7, b, {}), (10, vuelo, {}), (13, a, {})]


def ataque_carrera():
    """Estocada en carrera (tarea correr): viene con la inercia de la carrera, recoge la espada a la altura del pecho
    (1–3), se lanza con el brazo de la espada estirado AL FRENTE y a la altura del pecho y el escudo hacia atrás, por
    detrás del costado y paralelo al cuerpo (4–6; impacto en el 6), mantiene la estocada mientras se desliza (7–10) y
    vuelve al reposo (11–20). Nada por encima del hombro; el escudo nunca hacia la cara."""
    escudo_atras = {"BL": br(0.5, 0.7, -0.55), "ESC": esc((0.9, 0.35, 0.0))}
    viene = {PR: rot(-18), PL: rot(20), R: rot(20), T: rot(18, 0, -4), C: rot(-12, 0, 4), RAIZ: loc(0, 0, -0.03),
             CP: rot(20), "ESP": esp((-0.5, 0.85, 0.12), (0, 0, 1)), "ESC": esc((0.85, -0.5, 0))}
    recoge = {"BR": br(-0.35, 0.55, -0.75), "ESP": esp((0.0, -1, 0.06), PLANO), T: rot(10, 0, -20),
              C: rot(-6, 0, 12), PR: rot(-18), PL: rot(16), RAIZ: loc(0, 0.02, -0.02), CP: rot(18), **ESCUDO_ATAQUE}
    estocada = {"BR": br(-0.06, -1, 0.04), "ESP": esp((0.02, -1, 0.0), PLANO), T: rot(20, 0, 12),
                C: rot(-8, 0, -8), PR: rot(-30), PL: rot(28), CP: rot(16), **escudo_atras,
                RAIZ: {"loc": (0, -0.14, -0.03), "scale": (0.97, 0.97, 1.02)}}
    desliza = {"BR": br(-0.08, -1, 0.0), "ESP": esp((0.0, -1, -0.03), PLANO), T: rot(15, 0, 7),
               C: rot(-6, 0, -4), PR: rot(-22), PL: rot(20), CP: rot(12), **escudo_atras, RAIZ: loc(0, -0.13, -0.035)}
    vuelve = {"BR": br(-0.3, -0.6, -0.6), "ESP": esp((-0.15, -0.9, -0.12), PLANO), T: rot(8, 0, 4), C: rot(-2),
              PR: rot(-12), PL: rot(10), **ESCUDO_ATAQUE, RAIZ: loc(0, -0.05, -0.01)}
    return [(1, viene, {}), (3, recoge, {}), (6, estocada, {}), (10, desliza, {}), (14, vuelve, {}), (20, {}, {})]


def caminar_atras():
    """Marcha atrás (con un enemigo fijado): zancada más corta, peso atrás y la cabeza baja."""
    hoja = esp((-0.85, -0.40, -0.04), (0, 1, 0))
    a = {PR: rot(18), PL: rot(-16), R: rot(-6), L: rot(6), T: rot(-3, 0, -4), C: rot(4, 0, 4),
         RAIZ: loc(0, 0, -0.014), "ESP": hoja}
    medio = {T: {"rot": (-3, 0, 0), "loc": (0, 0, 0.008)}, C: rot(4), "ESP": hoja}
    b = {PR: rot(-16), PL: rot(18), R: rot(6), L: rot(-6), T: rot(-3, 0, 4), C: rot(4, 0, -4),
         RAIZ: loc(0, 0, -0.014), "ESP": hoja}
    return [(1, a, {}), (7, medio, {}), (13, b, {}), (19, medio, {}), (25, a, {})]


def _paso_lateral(s):
    """Paso lateral en chassé (con un enemigo fijado): la pierna de delante se abre hacia el lado de la marcha,
    la otra se junta con un saltito. Dos chassés por ciclo de 24 fotogramas. s = +1: hacia su derecha; -1: izquierda.

    Sin rodillas, un paso lateral normal apenas avanza: el saltito cubre más suelo y patina menos.
    Piernas: girar +Y lleva el pie hacia su derecha (-X).
    """
    lider, sigue = (PR, PL) if s > 0 else (PL, PR)
    hoja = esp((-0.85, -0.40, -0.04), (0, 1, 0))
    junto = {lider: rot(0, 3 * s, 0), sigue: rot(0, 2 * s, 0), T: rot(2, -2 * s, 0), C: rot(-2, 3 * s, 0),
             RAIZ: {"scale": (1.04, 1.04, 0.94)}, "ESP": hoja}
    abre = {lider: rot(0, 38 * s, 0), sigue: rot(0, -22 * s, 0), T: rot(2, -9 * s, 0), C: rot(-2, 7 * s, 0),
            RAIZ: {"rot": (0, -4 * s, 0)},
            R: rot(0, 6 * s, 0), L: rot(0, 6 * s, 0), "ESP": hoja}
    cierra = {lider: rot(0, 8 * s, 0), sigue: rot(0, 10 * s, 0), T: rot(2, -4 * s, 0), C: rot(-2, 4 * s, 0),
              RAIZ: {"rot": (0, 3 * s, 0), "scale": (0.97, 0.97, 1.05)}, "ESP": hoja}
    claves = []
    for base in (0, 12):
        claves += [(base + 1, junto, {"suelo": True}), (base + 5, abre, {"suelo": True}),
                   (base + 9, cierra, {"suelo": True, "elevar": 0.05})]
    return claves + [(25, junto, {"suelo": True})]


def paso_der():
    return _paso_lateral(+1)


def paso_izq():
    return _paso_lateral(-1)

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


# Al volver al reposo desde un golpe con la hoja abajo y adelante, la muñeca gira por el camino corto y la punta
# pasaba por el suelo (hasta −18 cm). Esta clave intermedia endereza la hoja antes de dejarla caer al reposo.
VUELTA_HOJA_ALTA = {"BR": br(-0.35, -0.7, -0.55), "ESP": esp((-0.45, -0.85, 0.12), (1, 0, 0)), T: rot(10),
                    C: rot(4), PR: rot(-10), PL: rot(8), RAIZ: loc(0, -0.05, -0.008), **ESCUDO_ATAQUE}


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
        (22, VUELTA_HOJA_ALTA, {}),
        (28, {}, {}),
    ]
    return claves, 7, 11, 16


ATAQUES = [atacar_1, atacar_2, atacar_3, atacar_4, atacar_5]

# Ataque en caída: fotograma en que la espada queda alzada (el motor congela aquí el clip mientras cae), en que
# empieza a bajar (al tocar suelo el motor salta aquí) y del impacto. Ver jugador.gd (CAIDA_*).
CAIDA_ALZADA, CAIDA_BAJA, CAIDA_IMPACTO = 8, 9, 12


def ataque_caida():
    """Ataque en caída tras un salto desde alto: en el aire alza la espada hacia el cielo y, al tocar el suelo,
    asesta un mandoble vertical hacia abajo con un aterrizaje pesado.

    La cabeza es enorme: la espada sube por el costado derecho (no por delante de la cara ni por encima del yelmo)
    y baja por delante. Fotogramas: 1–8 alzar (en el aire), 8 alzada (el motor la mantiene hasta el suelo),
    9–12 mandoble (12 = impacto), 12–18 aguanta agachado, 18–28 se levanta.
    """
    lado = (1, 0, 0)  # hoja de canto en el golpe vertical
    vuelo = {PR: rot(-30), PL: rot(22)}  # piernas recogidas mientras cae
    alza = {"BR": br(-0.8, 0.05, 0.6), "ESP": esp((-0.08, 0.25, 1.0), lado), T: rot(-14, 0, -6), C: rot(-6),
            RAIZ: {"scale": (0.96, 0.96, 1.05)}, **vuelo, **ESCUDO_ATAQUE}
    tope = {**alza, "BR": br(-0.78, 0.1, 0.62), "ESP": esp((-0.06, 0.3, 1.0), lado), T: rot(-16, 0, -6)}
    baja = {"BR": br(-0.6, -0.5, 0.6), "ESP": esp((-0.05, -0.45, 0.9), lado), T: rot(4), C: rot(2),
            PR: rot(-14), PL: rot(10), RAIZ: loc(0, -0.03, 0.02), **ESCUDO_ATAQUE}
    golpe = {"BR": br(-0.3, -0.85, -0.45), "ESP": esp((-0.1, -0.95, -0.28), lado), T: rot(28), C: rot(12),
             RAIZ: {"loc": (0, -0.12, -0.03), "scale": (1.14, 1.14, 0.84)}, PR: rot(-32), PL: rot(26),
             **ESCUDO_ATAQUE}
    aguanta = {**golpe, T: rot(24), C: rot(10), RAIZ: {"loc": (0, -0.12, -0.02), "scale": (1.08, 1.08, 0.9)}}
    return [(1, {}, {}), (5, alza, {}), (CAIDA_ALZADA, tope, {}), (CAIDA_BAJA + 1, baja, {}),
            (CAIDA_IMPACTO, golpe, {}), (18, aguanta, {}), (23, VUELTA_HOJA_ALTA, {}), (28, {}, {})]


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


def _pose_guardia():
    """Escudo en alto SIN recibir golpe, pensada para mezclarse en el motor con la marcha.

    A diferencia de defender(), la raíz no gira: el giro lateral lo hace el torso. Así el motor puede
    tomar el torso (brazos, escudo, espada, cabeza) de esta pose y las piernas del ciclo de caminar,
    y el caballero avanza con el escudo en alto.
    """
    M = "mundo"
    return {
        RAIZ: {"loc": (0.0, 0.0, -0.012), "scale": (1.03, 1.03, 0.95)},
        T: rot(6, -6, -40), C: rot(12, -4, 8),
        PL: rot(-14, -4, 0), PR: rot(16, 6, 0),
        "BL": br(0.12, -0.85, -0.45, M), "ESC": esc((0.12, -1, 0.05), (0, 0, 1), M),
        "BR": br(-0.85, 0.3, -0.45, M), "ESP": esp((-0.25, -1, 0.15), (0, 0, 1), M),
    }


def guardia():
    """Bucle de guardia: escudo en alto con una respiración leve."""
    g = _pose_guardia()
    resp = {**g, T: {"rot": (5, -6, -40), "loc": (0, 0, 0.006)}}
    return [(1, g, {}), (13, resp, {}), (25, g, {})]


def bloquear():
    """Reacción al parar un golpe con el escudo: retrocede un poco, se encoge y vuelve a la guardia."""
    M = "mundo"
    g = _pose_guardia()
    golpe = {**g, RAIZ: {"loc": (0.0, 0.07, -0.02), "scale": (1.07, 1.07, 0.88)},
             T: rot(0, -10, -44), C: rot(18, -6, 8), "BL": br(0.15, -0.78, -0.5, M)}
    tras = {**g, RAIZ: {"loc": (0.0, 0.05, -0.015), "scale": (1.04, 1.04, 0.93)}}
    return [(1, g, {}), (3, golpe, {}), (7, tras, {}), (14, g, {})]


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


EN_SUELO = {"BR": br(-0.95, -0.3, 0, "mundo"), "ESP": esp((-0.75, -0.65, 0), (0, 0, 1), "mundo"),
            "BL": br(0.75, 0.6, -0.25, "mundo"), "ESC": esc((0.15, 0, -1), (1, 0.6, 0), "mundo"),
            "BAST": bast((-1, -0.3, 0.06), (0, 0, 1), "mundo"), PR: rot(0, 8), PL: rot(0, -8)}
TENDIDO = {**EN_SUELO, RAIZ: {"rot": (88, 0, 0), "loc": (0, -0.07, 0)}, T: rot(2), C: rot(-6, 0, -70)}


def caer_bocabajo():
    en_suelo, tendido = EN_SUELO, TENDIDO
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



def disparar():
    """Arquero: se pone de perfil (hombro izquierdo hacia el blanco), tensa a la altura del pecho y suelta.

    La raíz gira para el perfil y las direcciones van en marco "mundo" (el frente original = el blanco),
    como en defender(). El motor oculta la flecha de la mano al soltarla (fotograma 15) y lanza una de verdad.
    """
    M = "mundo"
    perfil = {RAIZ: {"rot": (0, 0, -45)}, T: rot(4, 0, -25), C: rot(-4, 0, 60), PR: rot(14, 0, 0), PL: rot(-12, 0, 0),
              "BL": br(0.1, -1, -0.25, M), "ESC": esc((0, -1, 0), (0.35, 0, 1), M)}
    flecha = esp((0.1, -1, 0.12), (0, 0, 1), M)
    cargar = {**perfil, "BR": br(0.2, -0.95, -0.2, M), "ESP": flecha}
    tensar = {**perfil, "BR": br(0.25, 0.35, -0.9, M), "ESP": flecha, T: rot(2, 0, -28)}
    soltar = {**perfil, "BR": br(-0.35, 0.6, -0.7, M), "ESP": esp((-0.3, 0.2, -0.9), (0, 1, 0), M),
              T: rot(-2, 0, -22)}
    return [(1, {}, {}), (6, cargar, {}), (12, tensar, {}), (14, tensar, {}), (15, soltar, {}),
            (19, soltar, {}), (24, {}, {})]


# Pose «recoge» de `lanzar` (fotograma 6): también es la pose final de `mirar_baston`, para que el disparo salga sin salto.
RECOGE_LANZAR = {T: rot(2, 0, 14), C: rot(4, 0, -8), PR: rot(10), PL: rot(-8), RAIZ: loc(0, 0, -0.01),
                 "BR": br(-0.75, 0.25, -0.62), "BAST": bast((-0.25, 0.35, 1), (0, 1, 0)),
                 "BL": br(0.6, -0.35, -0.72)}
# Fotograma de `mirar_baston` en que el cristal queda delante de la cara (el código lo enciende ahí).
F_MIRAR_BASTON = 8


def mirar_baston():
    """Hechicero, primer fuego: sube el bastón por delante del pecho hasta tener el cristal ante la cara (fotograma 8),
    lo mira con la cabeza inclinada (8–15, con un balanceo leve) y lo baja a la pose «recoge» de `lanzar`, de modo
    que el disparo enlaza sin salto. Por debajo del ala del sombrero, nunca por encima del hombro."""
    mira = {T: rot(-3, 0, 0), C: rot(14, 0, 0), RAIZ: loc(0, 0, -0.01),
            "BR": br(-0.12, -0.94, 0.14), "BAST": bast((0.3, -0.84, 0.44), (0, 0, 1)),
            "BL": br(0.6, -0.35, -0.72)}
    ladea = {**mira, T: rot(-2, 0, 3), C: rot(11, 0, -5), "BR": br(-0.1, -0.95, 0.12),
             "BAST": bast((0.34, -0.82, 0.42), (0, 0, 1))}
    return [(1, {}, {}), (F_MIRAR_BASTON, mira, {}), (12, ladea, {}), (15, mira, {}), (22, RECOGE_LANZAR, {})]


def lanzar():
    """Hechicero: lanza una bola de fuego con el bastón. Recoge el bastón junto a la cadera, empuja hacia
    delante a la altura del pecho (nada por encima del hombro: el ala del sombrero es ancha) y vuelve.
    El motor suelta la bola de fuego en el fotograma 9, desde el cristal del bastón.
    """
    recoge = RECOGE_LANZAR
    lanza = {T: rot(10, 0, -12), C: rot(-6, 0, 8), PR: rot(-16), PL: rot(14), RAIZ: loc(0, 0, -0.02),
             "BR": br(-0.25, -0.95, -0.28), "BAST": bast((-0.05, -1, 0.42), (0, 0, 1)),
             "BL": br(0.7, 0.2, -0.68)}
    sigue = {**lanza, T: rot(8, 0, -10), "BR": br(-0.3, -0.9, -0.35), "BAST": bast((-0.08, -1, 0.3), (0, 0, 1))}
    return [(1, {}, {}), (6, recoge, {}), (9, lanza, {}), (14, sigue, {}), (24, {}, {})]

def conjurar():
    """Esqueleto mago: junta las manos ante el pecho y las empuja hacia delante, a la altura del hombro (nunca
    por encima: la calavera es enorme). El motor suelta la bola de fuego en el fotograma 12, entre las manos."""
    junta = {T: rot(-6, 0, 0), C: rot(-5), RAIZ: loc(0, 0.02, 0), PR: rot(6), PL: rot(-6),
             "BR": br(0.3, -0.93, -0.22), "BL": br(-0.3, -0.93, -0.22)}
    carga = {**junta, T: {"rot": (-8, 0, 0), "loc": (0, 0, 0.01)}, "BR": br(0.33, -0.91, -0.25),
             "BL": br(-0.33, -0.91, -0.25)}
    empuja = {T: rot(12, 0, 0), C: rot(6), RAIZ: loc(0, -0.03, 0), PR: rot(-14), PL: rot(12),
              "BR": br(0.12, -1, -0.08), "BL": br(-0.12, -1, -0.08)}
    return [(1, {}, {}), (6, junta, {}), (10, carga, {}), (12, empuja, {}), (17, empuja, {}), (24, {}, {})]


def curar():
    """Curarse con esperanza (tarea curar-tutorial-esperanza-menus): un gesto de recogimiento. Se inclina un poco con la
    cabeza gacha y los brazos bajan y se abren (1–6); en el 8 (cuando el motor cura) el pecho se abre, la cabeza se alza
    un poco y el cuerpo sube unos centímetros; aguanta (10) y vuelve al reposo (17) para enlazar con la marcha.
    La espada queda baja y hacia fuera, casi horizontal, como al andar (hacia atrás, al pasar del reposo, la punta
    atravesaba el suelo); el escudo, al costado y paralelo al cuerpo (nunca hacia la cara). Nada por encima del hombro."""
    hoja = esp((-0.85, -0.3, -0.05), (0, 1, 0))
    escudo = esc((0.95, -0.3, 0.0))
    recoge = {T: rot(10), C: rot(10), RAIZ: loc(0, 0, -0.02), PR: rot(-4), PL: rot(4),
              "BR": br(-0.35, -0.12, -0.93), "BL": br(0.35, -0.12, -0.93), "ESP": hoja, "ESC": escudo}
    abre = {T: {"rot": (-6, 0, 0), "loc": (0, 0, 0.01)}, C: rot(-6), RAIZ: loc(0, 0, 0.03),
            "BR": br(-0.5, -0.08, -0.86), "BL": br(0.5, -0.08, -0.86), "ESP": hoja, "ESC": escudo}
    aguanta = {**abre, T: {"rot": (-4, 0, 0), "loc": (0, 0, 0.008)}, RAIZ: loc(0, 0, 0.02)}
    return [(1, {}, {}), (6, recoge, {}), (8, abre, {}), (10, aguanta, {}), (17, {}, {})]


# --- Guardar las armas a la espalda (tarea guardar-armas; colocación en fundas.py) --------------------------------
# El juego solo toma de «sacar» y «guardar» los brazos (hombros, manos, bastón): las piernas y el torso siguen con la
# marcha. Las armas de la mano no se ven antes del fotograma de cambio (sacar) o después (guardar), pero existen y se
# miden: mientras tanto van «aparcadas» con la hoja hacia atrás, como al correr (nunca hacia el suelo).
CAMBIO_SACAR, CAMBIO_GUARDAR = 4, 6  # = EstadoFunda.CAMBIO_SACAR / CAMBIO_GUARDAR (juego/scripts/personajes)
HOJA_APARCADA = esp((-0.6, 0.75, 0.12), (0, 0, 1))
ESCUDO_APARCADO = esc((0.85, -0.5, 0))
# Brazos sueltos (armas guardadas): caídos a los costados, algo separados del faldón; manos con el puño cerrado.
BRAZOS_LIBRES = {"BR": br(-0.3, 0.04, -0.95), "BL": br(0.3, 0.04, -0.95), "ESP": HOJA_APARCADA,
                 "ESC": ESCUDO_APARCADO}
# Manos a la espalda, donde están las armas: la derecha baja a la cadera derecha (la empuñadura), la izquierda va
# detrás de la cintura (el borde de abajo del escudo). Con estos brazos tan cortos no llegan del todo: en el
# fotograma de cambio el arma pasa de la espalda a la mano. Nada por encima del hombro.
MANOS_ESPALDA = {"BR": br(-0.45, 0.5, -0.74), "BL": br(0.4, 0.55, -0.73), "ESP": HOJA_APARCADA,
                 "ESC": esc((0.55, 0.83, 0.0)), "BAST": bast((-0.55, 0.3, 0.78), (0, -1, 0), "torso")}
# Saliendo: la espada viene de atrás hacia fuera y delante, baja; el escudo, de la espalda al costado.
SALIENDO = {"BR": br(-0.75, 0.15, -0.64), "BL": br(0.7, 0.2, -0.68), "ESP": esp((-0.85, 0.3, -0.05), (0, 0, 1)),
            "ESC": esc((0.95, 0.25, 0.0))}


def sacar():
    """Sacar las armas (8 fotogramas, cambio en el 4): los brazos van a la espalda (1–4), cogen las armas y las traen
    por fuera hasta el reposo armado (5–8)."""
    return [(1, BRAZOS_LIBRES, {}), (3, MANOS_ESPALDA, {}), (CAMBIO_SACAR, MANOS_ESPALDA, {}), (6, SALIENDO, {}),
            (8, {}, {})]


def guardar():
    """Guardar las armas (10 fotogramas, cambio en el 6): espada y escudo van por fuera hacia atrás (1–5), se dejan en
    la espalda (6) y los brazos caen sueltos a los costados (7–10). Más pausado que sacar."""
    return [(1, {}, {}), (4, SALIENDO, {}), (CAMBIO_GUARDAR, MANOS_ESPALDA, {}), (7, MANOS_ESPALDA, {}),
            (10, BRAZOS_LIBRES, {})]


def _libre(base, vaiven, atras=0.0):
    """Marcha con las armas guardadas: las piernas, el torso y la cabeza de «base» (misma duración y misma pierna
    delante: la mezcla con la armada no cruza los pies) y los brazos sueltos que se balancean ±vaiven por delante y
    por detrás (nunca hacia la cara); «atras», los dos un poco hacia atrás (esprintar). La capa va contenida."""
    claves = base()
    giros = [abs(p.get(PR, {}).get("rot", (0, 0, 0))[0]) for _, p, _ in claves]
    maximo = max(giros) or 1.0
    out = []
    for f, pose, kw in claves:
        p = {k: v for k, v in pose.items() if k not in (R, L, "BR", "BL", "ESP", "ESC")}
        s = -pose.get(PR, {}).get("rot", (0, 0, 0))[0] / maximo  # +1: pierna derecha delante → brazo derecho atrás
        y_r, y_l = 0.04 + atras + vaiven * s, 0.04 + atras - vaiven * s
        out.append((f, {**p, **BRAZOS_LIBRES, "BR": br(-0.3, y_r, -0.95), "BL": br(0.3, y_l, -0.95)}, kw))
    return out


# --- Memorial (tarea mecanica-memorial): presentar respetos, arrodillarse, hurgar e incorporarse ---------------------
# Siempre con las armas a la espalda (el juego las guarda antes: Funda), sobre la base de brazos sueltos. El muñeco no
# tiene rodillas: «de rodillas» son las dos piernas plegadas hacia atrás, casi horizontales bajo el cuerpo, y el cuerpo
# hundido hasta apoyarlas (clave con «suelo»); la capa y la cabezota las tapan. Nada por encima del hombro.
CLIPS_MEMORIAL = ("respetos", "arrodillarse", "hurgar", "incorporarse")
PECHO = br(0.3, -0.85, -0.5)  # mano derecha al pecho, por delante de la coraza (no al cuello: la cabeza es enorme)
RODILLAS = {PR: rot(82, 0, 4), PL: rot(82, 0, -4), T: rot(14), C: rot(18), CP: rot(-6),
            "BR": br(-0.22, -0.42, -0.88), "BL": br(0.22, -0.42, -0.88)}


def respetos():
    """De pie, ante el caído: el peso se asienta (1–6), la cabeza baja despacio (6–14), la mano derecha sube al pecho
    (10–16), aguanta (16–30) y se suelta un poco (30–36), con la cabeza aún gacha: enlaza con «arrodillarse»."""
    asienta = {**BRAZOS_LIBRES, RAIZ: loc(0, 0, -0.008), T: rot(2)}
    baja = {**asienta, T: rot(5), C: rot(10), "BR": br(0.15, -0.6, -0.78)}
    mano = {**asienta, T: rot(6), C: rot(10), "BR": PECHO}
    aguanta = {**mano, T: {"rot": (6, 0, 0), "loc": (0, 0, -0.004)}, C: rot(11)}
    aparta = {**aguanta, "BR": br(0.25, -0.82, -0.52)}  # la mano sale hacia delante antes de bajar (la gola está ahí)
    suelta = {**asienta, T: rot(6), C: rot(17), "BR": br(-0.1, -0.35, -0.93)}
    return [(1, BRAZOS_LIBRES, {}), (6, asienta, {}), (11, baja, {}), (16, mano, {}), (30, aguanta, {}),
            (32, aparta, {}), (36, suelta, {})]


def arrodillarse():
    """De la pose final de «respetos» a de rodillas: las piernas se van plegando hacia atrás, la derecha antes, y el
    cuerpo baja a la vez sin que los pies se hundan (claves pegadas al suelo: una pierna rígida solo pasa por la
    vertical con la cadera a su altura de pie); se asienta (24) con el torso adelante, la cabeza gacha y las manos
    colgando por delante."""
    inicio = {**BRAZOS_LIBRES, RAIZ: loc(0, 0, -0.008), T: rot(6), C: rot(17), "BR": br(-0.1, -0.35, -0.93)}
    piernas = [(4, 18, 4), (8, 36, 14), (12, 54, 32), (16, 72, 54), (20, 80, 72)]
    claves = [(1, inicio, {})]
    for f, d, i in piernas:
        k = (f - 1) / 23
        claves.append((f, {**BRAZOS_LIBRES, PR: rot(d, 0, 4 * k), PL: rot(i, 0, -4 * k), T: rot(6 + 8 * k),
                           C: rot(17 + k), CP: rot(-6 * k), "BR": br(-0.1 - 0.12 * k, -0.35 - 0.07 * k, -0.9),
                           "BL": br(0.22 * k, -0.42 * k, -0.9)}, {"suelo": True}))
    claves.append((24, {**BRAZOS_LIBRES, **RODILLAS}, {"suelo": True}))
    return claves


def hurgar():
    """De rodillas, rebusca en el cuerpo: las manos se alternan hacia delante y abajo, rozando el suelo, con un leve
    balanceo del torso y la cabeza gacha. Bucle de 24 (empieza y acaba en la pose de «arrodillarse»)."""
    base = {**BRAZOS_LIBRES, **RODILLAS}
    # La mano que rebusca va por fuera de la gola (la cabeza, gacha, queda justo encima del brazo).
    a = {**base, T: rot(20, 0, -4), C: rot(12, 0, 4), "BR": br(-0.4, -0.72, -0.56), "BL": br(0.24, -0.38, -0.89)}
    b = {**base, T: rot(20, 0, 4), C: rot(12, 0, -4), "BR": br(-0.24, -0.38, -0.89), "BL": br(0.4, -0.72, -0.56)}
    return [(1, base, {"suelo": True}), (7, a, {"suelo": True}), (13, base, {"suelo": True}),
            (19, b, {"suelo": True}), (25, base, {"suelo": True})]


def incorporarse():
    """De rodillas al reposo con los brazos sueltos: las piernas vuelven bajo el cuerpo (la izquierda se queda algo
    atrás) mientras se alza, con claves pegadas al suelo, y se planta (18)."""
    claves = [(1, {**BRAZOS_LIBRES, **RODILLAS}, {"suelo": True})]
    for f, d, i in [(4, 62, 74), (7, 40, 60), (10, 18, 40), (13, 0, 18)]:
        k = (f - 1) / 12
        claves.append((f, {**BRAZOS_LIBRES, PR: rot(d, 0, 4 * (1 - k)), PL: rot(i, 0, -4 * (1 - k)),
                           T: rot(14 - 8 * k), C: rot(18 - 12 * k), CP: rot(-6 * (1 - k)),
                           "BR": br(-0.22 - 0.08 * k, -0.42 + 0.46 * k, -0.9), "BL": br(0.22 + 0.08 * k, -0.42 + 0.46 * k, -0.9)},
                       {"suelo": True}))
    claves.append((18, BRAZOS_LIBRES, {}))
    return claves




# --- Despertar (tarea animacion-despertar): del suelo a la hoguera, malherido y sin armas -------------------------
# Cuatro clips encadenados: «despertar» (tendido → apoyado en los brazos), «levantarse_dificil» (→ de pie, encorvado),
# «cojear» (bucle: la pierna izquierda herida) y «lamentar» (mira a los caídos, niega y vuelve al reposo sin armas).
# La espada y el escudo van aparcados (en el juego no se ven: empieza sin armas). Mano izquierda al hombro derecho.
HOMBRO = br(-0.75, -0.5, -0.5)  # la mano izquierda cruza el pecho y se agarra el hombro derecho (más arriba se mete en la gola)
SUELTO_R = {"BR": br(-0.3, 0.04, -0.95), "ESP": HOJA_APARCADA, "ESC": ESCUDO_APARCADO}  # derecha colgando
CON_HOMBRO = {**SUELTO_R, "BL": HOMBRO}
CAB = 3  # cabeza algo gacha: con más, la gola se mete en la mano
APOYO = {"BR": br(-0.35, -0.1, -0.93, "mundo"), "BL": br(0.35, -0.1, -0.93, "mundo"), "ESP": HOJA_APARCADA,
         "ESC": ESCUDO_APARCADO, PR: rot(0, 8), PL: rot(0, -8)}
ALTO = {**APOYO, RAIZ: {"rot": (68, 0, 0), "loc": (0, -0.07, 0)}, T: rot(-16), C: rot(-34, 0, 6)}


def despertar():
    """Tendido bocabajo (último fotograma de «caer_bocabajo») → respira (1–24), gira y alza la cabeza (24–50) y se
    apoya en los brazos levantando el pecho (50–96)."""
    respira = {**TENDIDO, T: rot(5), C: rot(-6, 0, -68)}
    cabeza = {**TENDIDO, RAIZ: {"rot": (86, 0, 0), "loc": (0, -0.07, 0)}, T: rot(-4), C: rot(-24, 0, -34)}
    sube = {**APOYO, RAIZ: {"rot": (78, 0, 0), "loc": (0, -0.07, 0)}, T: rot(-10), C: rot(-30, 0, -10)}
    s = {"suelo": True}
    return [(1, TENDIDO, s), (12, respira, s), (24, TENDIDO, s), (36, cabeza, s), (50, cabeza, s),
            (66, sube, s), (82, ALTO, s), (96, ALTO, s)]


def levantarse_dificil():
    """De apoyado en los brazos a de pie, encorvado, con la mano izquierda ya en el hombro derecho: cuatro apoyos
    (1–20), de rodillas (20–44), un descanso jadeando (44–56), un pie plantado (56–72) y arriba (72–96)."""
    cuatro = {**ALTO, RAIZ: {"rot": (52, 0, 0), "loc": (0, -0.05, 0)}, T: rot(-8), C: rot(-22), PR: rot(58, 0, 4),
              PL: rot(66, 0, -4)}
    rodillas = {**BRAZOS_LIBRES, **RODILLAS, "BR": br(-0.3, -0.55, -0.78), "BL": br(0.3, -0.55, -0.78), T: rot(18),
                C: rot(26)}
    jadea = {**rodillas, T: rot(22), C: rot(30)}
    jadea2 = {**rodillas, T: rot(17), C: rot(20)}
    pie = {**BRAZOS_LIBRES, PR: rot(40, 0, 2), PL: rot(82, 0, -4), T: rot(24), C: rot(18), "BR": br(-0.3, -0.45, -0.8),
           "BL": br(0.25, -0.5, -0.82)}
    medio = {**BRAZOS_LIBRES, PR: rot(14, 0, 1), PL: rot(56, 0, -2), T: rot(22, 0, -4), C: rot(14),
             "BR": br(-0.3, -0.2, -0.93), "BL": br(0.15, -0.55, -0.78)}
    arriba = {**CON_HOMBRO, PR: rot(0), PL: rot(8, 0, -2), T: rot(14, 0, -6), C: rot(CAB, 0, 4)}
    s = {"suelo": True}
    return [(1, ALTO, s), (20, cuatro, s), (34, rodillas, s), (44, rodillas, s), (50, jadea, s), (56, jadea2, s),
            (66, pie, s), (80, medio, s), (96, arriba, s)]


def cojear():
    """Bucle de 36: camina encorvado, hacia la hoguera, con la mano izquierda en el hombro derecho. Cojea de la
    izquierda: paso corto con esa pierna y se hunde sobre ella; la derecha da el paso largo."""
    base = {**CON_HOMBRO, C: rot(CAB, 0, 4)}
    a = {**base, PR: rot(-16), PL: rot(12), T: rot(12, 9, -9), RAIZ: {"rot": (0, 7, 0), "loc": (0, 0, -0.016)},
         "BR": br(-0.3, 0.2, -0.93)}
    m1 = {**base, T: {"rot": (13, 3, -4), "loc": (0, 0, 0.004)}, RAIZ: {"rot": (0, 2, 0), "loc": (0, 0, -0.008)},
          "BR": br(-0.3, 0.06, -0.95)}
    b = {**base, PR: rot(10), PL: rot(-8), T: rot(12, -6, 6), RAIZ: {"rot": (0, -3, 0), "loc": (0, 0, 0.0)},
         "BR": br(-0.3, -0.1, -0.95)}
    m2 = {**base, T: {"rot": (13, -2, 2), "loc": (0, 0, 0.004)}, RAIZ: {"rot": (0, 0, 0), "loc": (0, 0, -0.008)},
          "BR": br(-0.3, 0.06, -0.95)}
    s = {"suelo": True}  # los pies siempre a ras: el balanceo no los hunde
    return [(1, a, s), (10, m1, s), (19, b, s), (28, m2, s), (37, a, s)]


def lamentar():
    """De pie, quieto y encorvado, la mano en el hombro: gira la cabeza hacia los caídos (a su izquierda), la deja
    ahí, niega dos veces despacio, baja la mano y acaba en la pose de «reposo» (fotograma 1), la normal sin armas."""
    quieto = {**CON_HOMBRO, T: rot(12, 0, -4), C: rot(CAB, 0, 4), PL: rot(6)}
    mira = {**quieto, T: rot(12, 0, -2), C: rot(8, 0, 52)}
    n_der = {**quieto, T: rot(11), C: rot(12, 0, 16)}
    n_izq = {**quieto, T: rot(11), C: rot(12, 0, -16)}
    suelta = {**BRAZOS_LIBRES, T: rot(6), C: rot(10), "BR": br(-0.3, 0.0, -0.95), "BL": br(0.26, -0.2, -0.93)}
    return [(1, quieto, {}), (14, mira, {}), (28, mira, {}), (36, n_der, {}), (44, n_izq, {}), (52, n_der, {}),
            (58, {**quieto, C: rot(12, 0, 0)}, {}), (66, suelta, {}), (72, {}, {})]  # acaba en el reposo armado (sin armas): sin salto al devolver el control


def _solo_claves(fn):
    return lambda: fn()[0]


CAM = (250, 18, 2.0, (-0.15, 0, 0.45))
ANIMS = {
    # nombre: (fotogramas, bucle, cámara (azimut, elevación, escala, objetivo), función, exportar)
    "reposo": (48, True, CAM, reposo, True),
    "caminar": (24, True, (272, 14, 2.0, (-0.15, 0, 0.45)), caminar, True),
    "correr": (16, True, (272, 14, 2.0, (-0.15, 0, 0.45)), correr, True),
    "esprintar": (12, True, (272, 14, 2.0, (-0.15, 0, 0.45)), esprintar, PERSONAJE == "caballero"),
    "caminar_atras": (24, True, (272, 14, 2.0, (-0.15, 0, 0.45)), caminar_atras, True),
    "paso_der": (24, True, (270, 8, 1.5, (0, 0, 0.35)), paso_der, True),
    "paso_izq": (24, True, (270, 8, 1.5, (0, 0, 0.35)), paso_izq, True),
    "saltar": (36, False, (235, 18, 2.3, (-0.1, 0, 0.65)), saltar, True),
    "atacar_1_estocada": (16, False, CAM, _solo_claves(atacar_1), True),
    "atacar_2_tajo_izq_der": (18, False, CAM, _solo_claves(atacar_2), True),
    "atacar_3_tajo_der_izq": (18, False, CAM, _solo_claves(atacar_3), True),
    "atacar_4_tajo_izq_der": (20, False, CAM, _solo_claves(atacar_4), True),
    "atacar_5_golpe_final": (28, False, CAM, _solo_claves(atacar_5), True),
    "combo": (None, False, (232, 26, 2.6, (-0.1, -0.15, 0.45)), combo, False),
    "defender": (30, False, (272, 14, 2.0, (-0.1, 0, 0.45)), defender, True),
    "guardia": (24, True, (272, 14, 2.0, (-0.1, 0, 0.45)), guardia, True),
    "bloquear": (14, False, (272, 14, 2.0, (-0.1, 0, 0.45)), bloquear, True),
    "disparar": (24, False, (195, 12, 1.9, (0, -0.15, 0.45)), disparar, PERSONAJE == "arquero"),
    "conjurar": (24, False, (305, 12, 1.5, (0, -0.15, 0.45)), conjurar, PERSONAJE == "esqueleto_mago"),
    "lanzar": (24, False, (185, 10, 2.4, (0, -0.25, 0.5)), lanzar, PERSONAJE in ("caballero", "capitan", "mago_enemigo")),
    "mirar_baston": (22, False, (185, 10, 2.4, (0, -0.25, 0.5)), mirar_baston, PERSONAJE == "caballero"),
    "ataque_caida": (28, False, (195, 8, 2.4, (0, -0.2, 0.55)), ataque_caida, PERSONAJE in ("caballero", "capitan", "mago_enemigo")),
    "ataque_carrera": (20, False, (250, 12, 2.4, (0, -0.25, 0.45)), ataque_carrera, PERSONAJE == "caballero"),
    "curar": (17, False, (250, 12, 2.0, (-0.1, 0, 0.45)), curar, PERSONAJE == "caballero"),
    "sacar": (8, False, (135, 14, 2.0, (0, 0.1, 0.45)), sacar, PERSONAJE == "caballero"),
    "guardar": (10, False, (135, 14, 2.0, (0, 0.1, 0.45)), guardar, PERSONAJE == "caballero"),
    "reposo_libre": (48, True, (135, 14, 2.0, (0, 0.1, 0.45)), lambda: _libre(reposo, 0.0),
                     PERSONAJE == "caballero"),
    "caminar_libre": (24, True, (150, 14, 2.0, (0, 0.1, 0.45)), lambda: _libre(caminar, 0.25),
                      PERSONAJE == "caballero"),
    "correr_libre": (16, True, (150, 14, 2.0, (0, 0.1, 0.45)), lambda: _libre(correr, 0.45),
                     PERSONAJE == "caballero"),
    "esprintar_libre": (12, True, (150, 14, 2.0, (0, 0.1, 0.45)), lambda: _libre(esprintar, 0.5, 0.2),
                        PERSONAJE == "caballero"),
    # Memorial (tarea mecanica-memorial): solo el protagonista, con las armas a la espalda. Van ANTES de los tres
    # últimos: el estado en que queda la escena tras el último clip es la pose de reposo del .glb, con la que Godot
    # rellena las pistas que un clip no anima (la mano derecha en «lanzar»: si cambia, la bola sale del suelo).
    "respetos": (36, False, (235, 14, 2.0, (0, 0, 0.45)), respetos, PERSONAJE == "caballero"),
    "arrodillarse": (24, False, (235, 14, 2.0, (0, 0, 0.4)), arrodillarse, PERSONAJE == "caballero"),
    "hurgar": (24, True, (235, 14, 2.0, (0, 0, 0.35)), hurgar, PERSONAJE == "caballero"),
    "incorporarse": (18, False, (235, 14, 2.0, (0, 0, 0.4)), incorporarse, PERSONAJE == "caballero"),
    # Despertar (tarea animacion-despertar): también antes de los tres últimos (ver arriba).
    "despertar": (96, False, (215, 32, 2.4, (0, -0.4, 0.35)), despertar, PERSONAJE == "caballero"),
    "levantarse_dificil": (96, False, (215, 24, 2.4, (0, -0.2, 0.4)), levantarse_dificil, PERSONAJE == "caballero"),
    "cojear": (36, True, (215, 14, 2.0, (0, 0, 0.45)), cojear, PERSONAJE == "caballero"),
    "lamentar": (72, False, (215, 14, 2.0, (0, 0, 0.45)), lamentar, PERSONAJE == "caballero"),
    "rodar": (22, False, (200, 18, 2.2, (0, 0, 0.4)), rodar, True),
    "recibir_dano": (18, False, (235, 20, 2.0, (-0.1, 0.05, 0.45)), recibir_dano, True),
    "caer_bocabajo": (40, False, (215, 32, 2.4, (0, -0.4, 0.35)), caer_bocabajo, True),  # el último (ver arriba)
}


if PERSONAJE == "mago_negro" or PERSONAJE in RUMES or PERSONAJE in ALDEANOS_V2:  # sus clips son propios: clips_<carpeta>.py, junto a su modelo
    import types  # noqa: E402
    CLIPS_PROPIOS = importlib.import_module(f"clips_{_carpeta}")
    AYUDAS = types.SimpleNamespace(**globals(), EXPORTAR=__name__ == "__main__")  # (no al medir holguras)
    ANIMS = AYUDAS.ANIMS = CLIPS_PROPIOS.anims(AYUDAS)
    VIENTO.update(CLIPS_PROPIOS.VIENTO)
else:
    CLIPS_PROPIOS = None

CLIPS_ESQ = None
if PERSONAJE in ("esqueleto", "esqueleto_sin_escudo"):  # clips del descenso (clips_esqueleto.py), antes de los tres últimos
    import types  # noqa: E402
    import clips_esqueleto as CLIPS_ESQ  # noqa: E402
    _filas = list(ANIMS.items())
    _i = [k for k, _ in _filas].index("rodar")
    _filas[_i:_i] = CLIPS_ESQ.filas(types.SimpleNamespace(**globals())).items()
    ANIMS = dict(_filas)


def grabar(nombre):
    global CLIP_ACTUAL
    CLIP_ACTUAL = nombre
    VIENTO_BASE[:] = VIENTO.get(nombre.removesuffix("_libre"), (0, 0, 0))  # la marcha libre, el de su par
    VIENTO_ACT[:] = VIENTO_BASE
    ULTIMO_Q.clear()
    for o in ORDEN + RIGS_ACT:
        ad = o.animation_data_create()
        ad.action = bpy.data.actions.new(f"{nombre}|{o.name}")
    claves = ANIMS[nombre][3]()
    for f, pose, kw in claves:
        clave(f, pose, **kw)
    n, bucle = ANIMS[nombre][0], ANIMS[nombre][1]
    n = n or max(f for f, _, _ in claves)
    if TELA_SI and "flota" in MEDIDAS:
        flotar(n, max(f for f, _, _ in claves))
    if CLIPS_PROPIOS is not None:
        CLIPS_PROPIOS.tras_claves(AYUDAS, nombre)
    hornear_secundario(n, bucle)
    if CLIPS_PROPIOS is not None:
        CLIPS_PROPIOS.tras_hornear(AYUDAS, nombre)
    return n


def archivar(nombre, exportar):
    for o in ORDEN + RIGS_ACT:
        ad = o.animation_data
        act, slot = ad.action, getattr(ad, "action_slot", None)
        if exportar:
            pista = ad.nla_tracks.new()
            pista.name = nombre
            tira = pista.strips.new(nombre, 1, act)
            if slot is not None and hasattr(tira, "action_slot") and tira.action_slot is None:
                tira.action_slot = slot
        ad.action = None
    for o in RIGS_ACT:
        for pb in o.pose.bones:
            pb.rotation_quaternion = (1, 0, 0, 0)
    aplicar({})


MAGO_RENDER = False  # el render es con la túnica («-- render mago ...»)


def _armas_en_espalda(nombre, f):
    """Dónde se ven las armas en el fotograma f de un clip (solo en los renders; en el juego lo decide Funda)."""
    if nombre == "sacar":
        return f < CAMBIO_SACAR
    if nombre == "guardar":
        return f >= CAMBIO_GUARDAR
    return nombre.endswith("_libre") or nombre in CLIPS_MEMORIAL or nombre in CLIPS_DESPERTAR  # (el despertar, sin armas)


def _ver_armas(espalda):
    """Renders: enseña las armas de la espalda o las de la mano (las de la vestimenta del render)."""
    import fundas
    O = bpy.data.objects
    if "fundas" not in O:
        return
    O["fundas"].location = fundas.FUNDAS_TUNICA if MAGO_RENDER else Vector()
    if MAGO_RENDER:
        mano = [o for o in BASTON.children if o.type == "MESH"]
    else:
        mano = [o for o in P[MR].children if o.type == "MESH"] + \
               [o for o in P[ML].children if o.type == "MESH" and o.name.startswith("escudo_")]
    nombres = {o.name for o in mano}
    for o in mano:
        o.hide_render = espalda
    for o in O["fundas"].children_recursive:
        if o.type == "MESH":
            o.hide_render = not (espalda and o.name[6:] in nombres)


CLIPS_DESPERTAR = ("despertar", "levantarse_dificil", "cojear", "lamentar")  # sin armas: en el juego no se ven


def _sin_armas():
    """Renders del despertar: ni las armas de la mano ni las de la espalda (el caballero empieza desarmado)."""
    _ver_armas(True)
    if "fundas" in bpy.data.objects:
        for o in bpy.data.objects["fundas"].children_recursive:
            if o.type == "MESH":
                o.hide_render = True


def renderizar(nombre, n, res):
    _, _, (az, el, escala, objetivo), _, _ = ANIMS[nombre]
    az = float(os.environ.get("AZIMUT", az))  # para ver un clip desde otro lado (p. ej. AZIMUT=180: de perfil)
    el = float(os.environ.get("ELEV", el))  # elevación de la cámara
    escala = float(os.environ.get("ESCALA", escala))  # zoom (menos = más cerca; los clips usan 1,5–2,6)
    res = int(os.environ.get("RES", res))
    cam = kit.camera(f"cam_{nombre}", az, el, target=objetivo, ortho=escala)
    carpeta = FRAMES / nombre
    carpeta.mkdir(parents=True, exist_ok=True)
    sc.render.resolution_x = sc.render.resolution_y = res
    if nombre in CLIPS_DESPERTAR:
        _sin_armas()
    if CLIPS_ESQ is not None:
        CLIPS_ESQ.preparar_render(sys.modules[__name__], nombre)
    for f in range(1, n + 1, int(os.environ.get("PASO", 1))):  # PASO=8: un fotograma de cada 8
        sc.frame_set(f)
        if CLIPS_ESQ is not None:
            CLIPS_ESQ.mover_sustitutos(nombre, f)
        if nombre in ("sacar", "guardar") or nombre.endswith("_libre") or nombre in CLIPS_MEMORIAL:
            _ver_armas(_armas_en_espalda(nombre, f))
        kit.render(cam, str(carpeta / f"{f:03d}.png"))


if __name__ == "__main__":
    a_renderizar = ARGS[1:] if ARGS and ARGS[0] == "render" else []
    if "mago" in a_renderizar:  # vista previa con la vestimenta de hechicero (solo afecta al render)
        a_renderizar.remove("mago")
        MAGO_RENDER = True
        for o in P[RAIZ].children_recursive:
            if o.type == "MESH":
                o.hide_render = not (o.name.startswith(("mago_", "baston_"))
                                     or (o.name == "capa_tela" and "mago_capa_tela" not in bpy.data.objects))
    elif PERSONAJE == "caballero":
        for o in P[RAIZ].children_recursive:
            if o.type == "MESH" and o.name.startswith(("mago_", "baston_", "funda_")):
                o.hide_render = True
    if a_renderizar:
        kit.cylinder("suelo", 1.1, 1.1, 0.04, kit.material("suelo", "#5E6857", rough=0.95),
                     segments=18, face_front=False, loc=(0, -0.2, -0.02))
        kit.setup_preview(res=320, samples=10, sun=3.8, ambient=1.0)
    SOLO = [x for x in os.environ.get("SOLO", "").split(",") if x]  # iterar: solo estos clips y sin exportar
    for nombre, (_, _, _, _, exportar) in ANIMS.items():
        if TELA_SI and CLIPS_PROPIOS is None and nombre not in TELA.CLIPS:
            continue  # la realeza (de momento) solo se pasea
        if SOLO and nombre not in SOLO:
            continue
        n = grabar(nombre)
        if nombre in a_renderizar:
            renderizar(nombre, n, 480 if nombre == "combo" else 320)
        archivar(nombre, exportar)
        print("OK", nombre, n)

    if SOLO:
        print("SOLO: sin exportar")
        sys.exit(0)
    if PERSONAJE == "mago_enemigo":
        HECH.solo_mago(P[RAIZ])
    bpy.context.view_layer.update()
    for ob in sc.objects:
        ob.select_set(False)
    for ob in [P[RAIZ], *P[RAIZ].children_recursive]:
        ob.select_set(True)
    # El exportador tira las pistas que no cambian en todo el clip, aunque su valor no sea el de reposo: en los de
    # vuelo del mago negro se perdía la escala de las piernas recogidas y salían las botas. Se conservan solo en los que
    # tienen clips propios (él y los Rumes).
    bpy.ops.export_scene.gltf(filepath=str(OUT / ARCHIVO), export_format="GLB",
                              export_optimize_animation_keep_anim_object=CLIPS_PROPIOS is not None or CLIPS_ESQ is not None,
                              use_selection=True, export_animations=True,
                              export_animation_mode="NLA_TRACKS", export_anim_slide_to_zero=True)
    print("EXPORT OK")
