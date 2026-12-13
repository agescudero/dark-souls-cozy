"""Clips de los Rumes (tarea diseno-rumes). Los usa animaciones_v3.py -- personaje rume_<variante>.

anims(A) devuelve la tabla de clips (mismo formato que ANIMS) y tras_claves(A, nombre) retoca un clip ya con sus claves y
antes de los muelles: apoya las botas en el suelo y lleva la contera del cayado por su sitio. «A» es el módulo animaciones_v3.

El cayado no sigue a la mano: se dice por dónde va la contera (CONTERA) y en cada fotograma la vara se orienta de la
contera al puño; lo que sobra o falta de largo se desliza dentro del puño cerrado. Así se clava de verdad en el suelo.
24 fps, en el sitio. Nada por encima del hombro ni por detrás de la cabeza.
"""
import math

from mathutils import Matrix, Vector

F_GOLPE_MAGIA = 18  # el cayado golpea el suelo: ahí irán los brotes y la luz (docs/rumes.md)
VIENTO = {}
CONTERA_LOCAL = Vector((0.0, -0.045, -0.45))  # la punta de abajo de la vara (marco del pivote «baston»)
ALTO_CONTERA = 0.006  # la vara va inclinada: el borde de la contera baja algo más que su eje
PX, PY = -0.35, -0.175  # donde descansa la contera
PASO = 0.0208  # m por fotograma: vel_caminar (0,5 m/s) del juego; con esto el cayado plantado no patina

# Camino de la contera: (fotograma, x, y, z sobre el suelo, forma de llegar: "s" suave, "l" lineal, "g" golpe)
QUIETA = [(1, PX, PY, 0, "l")]
CONTERA = {
    "reposo": QUIETA, "saludar": QUIETA, "hablar": QUIETA,
    # plantado del 13 al 25 (con el pie izquierdo delante), atrás a la velocidad del paso; luego pasa adelante por el aire
    "caminar": [(1, PX - 0.025, PY + 0.1, 0, "l"), (7, PX - 0.04, PY - 0.03, 0.035, "s"), (13, PX - 0.025, PY + 0.1 - 12 * PASO, 0, "s"),
                (25, PX - 0.025, PY + 0.1, 0, "l")],
    "magia": [(1, PX, PY, 0, "l"), (12, PX - 0.02, PY - 0.17, 0.18, "s"), (14, PX - 0.02, PY - 0.17, 0.18, "l"),
              (F_GOLPE_MAGIA, PX, PY - 0.1, 0, "g"), (46, PX, PY - 0.1, 0, "l"), (53, PX, PY - 0.05, 0.03, "s"),
              (60, PX, PY, 0, "s")],
}
BOTAS = {"caminar": lambda f: 0.0, "correr": lambda f: 0.045 * abs(math.sin(2 * math.pi * (f - 1) / 16)) ** 1.5}


def anims(A):
    rot, loc, br, esc, esp = A.rot, A.loc, A.br, A.esc, A.esp
    RAIZ, T, C, PR, PL, R, L = A.RAIZ, A.T, A.C, A.PR, A.PL, A.R, A.L
    cam = (250, 16, 2.2, (-0.08, 0, 0.72))
    frente = (290, 12, 2.2, (-0.08, 0, 0.72))

    PIE = {"BR": br(-0.4, -0.24, -0.88)} if A.PERSONAJE == "rume_anciano" else {}  # el puño, sobre la contera

    def reposo():
        if A.PERSONAJE == "rume_mujer":  # respira y ladea la cabeza, como quien escucha
            return [(1, {}, {}), (15, {T: {"rot": (-1.2, 0, 0), "loc": (0, 0, 0.006)}, R: rot(-2), L: rot(-2), C: rot(1, 3, 5)}, {}),
                    (31, {T: {"rot": (0, 0, 0), "loc": (0, 0, 0.001)}, C: rot(2, 4, 7)}, {}), (49, {}, {})]
        if A.PERSONAJE == "rume_artesano":  # hincha el pecho y se mira las manos
            return [(1, {}, {}), (17, {T: {"rot": (-2.5, 0, 0), "loc": (0, 0, 0.009)}, R: rot(-5), L: rot(-5), C: rot(3, 0, -4)}, {}),
                    (33, {T: {"rot": (0.5, 0, 0), "loc": (0, 0, 0.001)}, R: rot(-3), L: rot(-3), C: rot(5, 0, -5)}, {}), (49, {}, {})]
        return [(1, PIE, {}), (21, {**PIE, T: {"rot": (-1.5, 0, 0), "loc": (0, 0, 0.007)}, L: rot(-3), C: rot(-2, 0, 2)}, {}),
                (35, {**PIE, T: {"rot": (0.5, 0, 0), "loc": (0, 0, 0.002)}, L: rot(-1), C: rot(1.5, 0, 2)}, {}), (49, PIE, {})]

    if A.PERSONAJE != "rume_anciano":
        return {"reposo": (48, True, cam, reposo, True)}

    def caminar():
        def paso(s):  # s = +1: pie derecho delante (la mano del cayado, atrás)
            return {PR: rot(-21 * s), PL: rot(21 * s), T: rot(3, 1.2 * s, 4 * s), C: rot(-2, -1 * s, -3.5 * s),
                    "BR": br(-0.42, -0.2 if s > 0 else -0.42, -0.88), "BL": br(0.34, -0.42 if s > 0 else 0.12, -0.9)}

        def pasa(s):
            return {PR: rot(2 * s), PL: rot(-2 * s), T: {"rot": (3, -1.5 * s, 0), "loc": (0, 0, 0.004)}, C: rot(-1, 1 * s, 0),
                    "BR": br(-0.42, -0.31, -0.88), "BL": br(0.35, -0.15, -0.93)}
        return [(1, paso(1), {}), (7, pasa(1), {}), (13, paso(-1), {}), (19, pasa(-1), {}), (25, paso(1), {})]

    def correr():
        vara = A.bast((-0.12, -0.42, 1), (0, 1, 0))

        def paso(s):
            return {PR: rot(-15 if s > 0 else 30), PL: rot(30 if s > 0 else -15), T: rot(8, 2.5 * s, 5 * s), C: rot(-7, -2 * s, -4 * s),
                    "BR": br(-0.55, -0.42 - 0.08 * s, -0.75), "BL": br(0.42, -0.25 - 0.4 * s, -0.82), "BAST": vara}
        vuelo = {T: {"rot": (8, 0, 0), "loc": (0, 0, 0.01)}, C: rot(-7), "BR": br(-0.55, -0.42, -0.72), "BL": br(0.45, -0.25, -0.82),
                 "BAST": vara}
        return [(1, paso(1), {}), (5, vuelo, {}), (9, paso(-1), {}), (13, vuelo, {}), (17, paso(1), {})]

    PECHO = {**PIE, "BL": br(0.13, -0.94, -0.31), "ESC": esc((0.25, 1, 0), (0.75, 0, -0.65))}  # palma al pecho, dedos hacia dentro

    def saludar():
        sube = {**PIE, "BL": br(0.3, -0.85, -0.45), "ESC": esc((0.3, 1, 0.3), (0.5, 0.1, -0.2)), T: rot(0), C: rot(-1)}
        return [(1, PIE, {}), (7, sube, {}), (12, {**PECHO, T: rot(1), C: rot(1)}, {}), (20, {**PECHO, T: rot(8), C: rot(13)}, {}),
                (27, {**PECHO, T: rot(8.5), C: rot(14)}, {}), (33, {**sube, T: rot(3), C: rot(3)}, {}), (40, PIE, {})]

    def hablar():
        def mano(x, y, z, t, c):  # la izquierda abierta, palma arriba, al lado de la barba
            return {**PIE, "BL": br(x, y, z), "ESC": esc((0.25, -0.15, 1), (-0.25, 1, 0.25)), T: rot(*t), C: rot(*c)}
        return [(1, PIE, {}), (11, mano(0.5, -0.72, -0.5, (-1, 0, 2), (-1, 0, 4)), {}), (19, mano(0.42, -0.8, -0.36, (1, 0, 1), (6, 0, 3)), {}),
                (27, mano(0.6, -0.7, -0.46, (0, 0, 3), (-2, 0, 6)), {}), (37, mano(0.72, -0.6, -0.36, (-1, 0, 5), (2, 2, 7)), {}),
                (46, mano(0.5, -0.76, -0.44, (1, 0, 2), (7, 0, 3)), {}), (55, mano(0.55, -0.7, -0.52, (0, 0, 1), (-1, 0, 1)), {}),
                (73, PIE, {})]

    def magia():
        puno = esp((-0.1, -0.1, 1), (0, 1, 0))
        alza = {"BR": br(-0.32, -0.93, -0.16), "ESP": puno, "BL": br(0.4, -0.35, -0.85), T: rot(-5, 0, 2), C: rot(-5, 0, 2)}
        golpe = {"BR": br(-0.3, -0.62, -0.72), "ESP": puno, "BL": br(0.5, -0.8, -0.35), "ESC": esc((0.1, -0.45, 0.9), (-0.2, 1, 0.5)),
                 T: rot(6, 0, -2), C: rot(3, 0, -1)}
        canto = {**golpe, "BL": br(0.48, -0.84, -0.25), T: rot(2, 0, -2), C: rot(-3, 0, -1)}
        return [(1, PIE, {}), (12, alza, {}), (14, {**alza, T: rot(-6, 0, 2)}, {}), (F_GOLPE_MAGIA, golpe, {}), (25, canto, {}),
                (36, {**canto, T: rot(1, 0, -2), C: rot(-1, 0, -1)}, {}), (44, canto, {}), (60, PIE, {})]

    return {
        "reposo": (48, True, cam, reposo, True),
        "caminar": (24, True, cam, caminar, True),
        "correr": (16, True, cam, correr, True),
        "saludar": (40, False, frente, saludar, True),
        "hablar": (72, True, frente, hablar, True),
        "magia": (60, False, frente, magia, True),
    }


def _contera(claves, f):
    if f <= claves[0][0] or len(claves) == 1:
        return Vector(claves[0][1:4])
    for a, b in zip(claves, claves[1:]):
        if f <= b[0]:
            k = (f - a[0]) / (b[0] - a[0])
            k = {"s": k * k * (3 - 2 * k), "l": k, "g": k * k}[b[4]]
            return Vector(a[1:4]).lerp(Vector(b[1:4]), k)
    return Vector(claves[-1][1:4])


def tras_claves(A, nombre):
    """Por fotograma: 1) la raíz sube o baja para que la bota más baja toque el suelo; 2) el cayado, de la contera al puño."""
    n, bucle = A.ANIMS[nombre][0], A.ANIMS[nombre][1]
    ultimo = n + 1 if bucle else n
    sc, raiz = A.sc, A.P[A.RAIZ]
    if nombre in BOTAS:
        botas = [o for lado in "RL" for o in A.P[f"pierna_{lado}"].children_recursive if o.type == "MESH" and o.name.startswith("bota")]
        zs = []
        for f in range(1, ultimo + 1):
            sc.frame_set(f)
            zs.append(raiz.location.z - min((o.matrix_world @ v.co).z for o in botas for v in o.data.vertices) + 0.002 + BOTAS[nombre](f))
        for f, z in enumerate(zs, 1):
            raiz.location.z = z
            raiz.keyframe_insert("location", index=2, frame=f)
    if A.BASTON is None or nombre not in CONTERA:
        return
    vara, mano = A.BASTON, A.P[A.MR]
    claves, previa, desliza = [], None, []
    for f in range(1, ultimo + 1):
        sc.frame_set(f)
        H = mano.matrix_world
        punta = _contera(CONTERA[nombre], f) + Vector((0, 0, ALTO_CONTERA))
        atras = (H.to_3x3() @ Vector((0, 1, 0))).normalized()
        d = (H.translation - punta).normalized()
        for _ in range(6):  # la vara pasa por delante del pivote de la mano: se ajusta la dirección hasta que encaja
            y = (atras - atras.dot(d) * d).normalized()
            G = Matrix((y.cross(d), y, d)).transposed()
            d = (H.translation + G @ Vector((0, CONTERA_LOCAL.y, 0)) - punta).normalized()
        y = (atras - atras.dot(d) * d).normalized()
        G = Matrix((y.cross(d), y, d)).transposed()
        M = H.inverted() @ Matrix.LocRotScale(punta - G @ CONTERA_LOCAL, G.to_quaternion(), None)
        q = M.to_quaternion()
        if previa is not None and q.dot(previa) < 0:
            q.negate()
        previa = q
        claves.append((f, M.translation.copy(), q.copy()))
        desliza.append((H.inverted().to_3x3() @ d).normalized().dot(M.translation))
    for f, p, q in claves:
        vara.location, vara.rotation_quaternion = p, q
        vara.keyframe_insert("location", frame=f)
        vara.keyframe_insert("rotation_quaternion", frame=f)
    print(f"{nombre}: el cayado se desliza en el puño {(max(desliza) - min(desliza)) * 100:.1f} cm")


def tras_hornear(A, nombre):
    """Nada que retocar (animaciones_v3 la llama en todos los módulos de clips propios)."""
