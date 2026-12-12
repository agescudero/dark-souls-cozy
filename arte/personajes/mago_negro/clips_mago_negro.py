"""Clips del mago negro (tarea diseno-mago-negro). Los usa animaciones_v3.py -- personaje mago_negro.

anims(A) devuelve la tabla de clips (mismo formato que ANIMS) y tras_claves(A, nombre) retoca un clip ya con sus claves
y antes de los muelles. «A» es el módulo animaciones_v3 (sus ayudas rot, loc, br, bast y los nombres de los pivotes).

Dos formas de moverse con el mismo modelo, todo horneado (el juego solo cambia de clip):
  andando   reposo, caminar, correr, reir
  volando   elevarse → flotar*, lanzar, conjuro_grande, recibir_dano, aturdido → posarse, o derrota
Volando, las piernas se recogen dentro de la túnica (escala de sus pivotes) y el cuerpo va a ALTO metros.
24 fps, en el sitio. Nada por encima del hombro ni por detrás de la cabeza.
"""
import math

from mathutils import Euler, Matrix, Quaternion, Vector

ALTO = 0.20  # m de vuelo
PIERNA = 0.05  # escala de las piernas recogidas
# Escala del cuerpo ya tragado por el sombrero. No más pequeña: el sombrero compensa la escala de su padre (×1/RESTO) y,
# si encoge muy deprisa, entre dos fotogramas el producto no da 1 y el sombrero se hincha (con 0,02, un 15 %).
RESTO = 0.08
ANDANDO = ("reposo", "caminar", "correr", "reir")
# Viento relativo de los clips propios (m/s², marco del mundo; ver VIENTO en animaciones_v3)
VIENTO = {"flotar": (0, 0.5, 0), "flotar_avanzar": (0, 4.5, 0), "flotar_atras": (0, -3.0, 0),
          "flotar_der": (3.0, 0, 0), "flotar_izq": (-3.0, 0, 0)}

# Fotogramas para el motor (docs/mago_negro.md)
F_LANZAR, F_CONJURO = 12, 36
IMPACTOS = (6, 14, 22, 32)
F_TRAGA, F_CAE, F_GOLPE, F_QUIETO, F_FIN = 40, 54, 66, 76, 84


def anims(A):
    rot, loc, br, bast = A.rot, A.loc, A.br, A.bast
    RAIZ, T, C, PR, PL, R, L, ML = A.RAIZ, A.T, A.C, A.PR, A.PL, A.R, A.L, A.ML

    def junta(**k):
        return {a: b for a, b in k.items()}

    def piernas(e, alto=None):
        s = {"scale": (e, e, e if alto is None else alto)}
        return {PR: dict(s), PL: dict(s)}

    def vuelo(z=ALTO, t=(9, 0, 0), c=(-7, 0, 0), der=(-0.6, -0.3, -0.75), izq=(0.7, -0.45, -0.6), mano=(0, 0, 0),
              x=0.0, y=0.0, gira=(0, 0, 0), **mas):
        """Pose en el aire. t, c, gira: giros (grados) de torso, cabeza y raíz; der, izq: dirección de los brazos."""
        p = {**piernas(PIERNA), RAIZ: {"loc": (x, y, z), "rot": gira}, T: rot(*t), C: rot(*c), ML: rot(*mano)}
        if der:
            p["BR"] = br(*der)
        if izq:
            p["BL"] = br(*izq)
        p.update(mas)
        return p
    V = vuelo()

    # --- Andando ------------------------------------------------------------------------------------
    BRAZOS = junta(BR=br(-0.5, -0.32, -0.82), BL=br(0.5, -0.12, -0.86))
    PIE = {**BRAZOS}

    def reposo():
        aspira = {**PIE, T: {"rot": (-2, 0, 0), "loc": (0, 0, 0.007)}, C: rot(-1)}
        reojo = {**PIE, T: {"rot": (1, 0, 3), "loc": (0, 0, 0.002)}, C: rot(1, 4, 20)}
        reojo2 = {**PIE, T: {"rot": (0, 0, 3), "loc": (0, 0, 0.005)}, C: rot(0, 5, 22)}
        return [(1, PIE, {}), (13, aspira, {}), (23, reojo, {}), (33, reojo2, {}), (39, PIE, {}), (49, PIE, {})]

    def caminar():
        def paso(s):  # s = +1: pie derecho delante; el bastón se planta con él
            delante, atras = (PR, PL) if s > 0 else (PL, PR)
            return {delante: rot(-26), atras: rot(34), T: rot(5, 4 * s, -5 * s), C: rot(-4, -5 * s, 5 * s),
                    RAIZ: loc(0, 0, -0.012), "BR": br(-0.5, -0.45 if s > 0 else -0.15, -0.82),
                    "BL": br(0.5, 0.12 if s > 0 else -0.35, -0.86),
                    "BAST": bast((-0.4, 0.1 if s > 0 else -0.28, 1), (0, -1, 0), "torso")}
        pasa = {**PIE, T: {"rot": (5, 0, 0), "loc": (0, 0, 0.014)}, C: rot(-4), RAIZ: loc(0, 0, 0.012)}
        return [(1, paso(1), {"suelo": True, "elevar": 0.003}), (7, pasa, {}), (13, paso(-1), {"suelo": True, "elevar": 0.003}), (19, pasa, {}),
                (25, paso(1), {"suelo": True, "elevar": 0.003})]

    def correr():
        def paso(s):
            delante, atras = (PR, PL) if s > 0 else (PL, PR)
            return {delante: rot(-12), atras: rot(64), T: rot(9, 5 * s, -8 * s), C: rot(-8, -6 * s, 7 * s),
                    RAIZ: loc(0, 0, -0.02), "BR": br(-0.62, -0.1 - 0.2 * s, -0.72),
                    "BL": br(0.95, -0.1 + 0.25 * s, -0.3 + 0.1 * s)}
        pasa = {T: {"rot": (9, 0, 0), "loc": (0, 0, 0.01)}, C: rot(-8), RAIZ: loc(0, 0, 0.05),
                "BR": br(-0.62, -0.1, -0.72), "BL": br(0.95, -0.1, -0.2)}
        return [(1, paso(1), {"suelo": True, "elevar": 0.003}), (5, pasa, {}), (9, paso(-1), {"suelo": True, "elevar": 0.003}), (13, pasa, {}),
                (17, paso(1), {"suelo": True, "elevar": 0.003})]

    def reir():
        manos = {"BL": br(0.12, -0.95, -0.5), "BR": br(-0.5, -0.4, -0.8)}
        claves = [(1, PIE, {}), (5, {**manos, T: rot(-3), C: rot(-5)}, {})]
        for k, f in enumerate(range(8, 29, 3)):  # carcajadas: hombros y torso suben y bajan de golpe
            arriba = k % 2 == 0
            z = 0.02 if arriba else 0.0
            claves.append((f, {**manos, T: {"rot": (-8 if arriba else -2, 2 if k % 4 < 2 else -2, 0), "loc": (0, 0, z / 2)},
                               C: rot(-9 if arriba else -3, 4 if k % 4 < 2 else -4), R: {"loc": (0, 0, z)},
                               L: {"loc": (0, 0, z)}}, {}))
        return claves + [(36, PIE, {})]

    # --- Vuelo ----------------------------------------------------------------------------------------
    def elevarse():
        agacha = {**piernas(1, 0.8), RAIZ: loc(0, 0, -0.034), T: rot(8), C: rot(2), "BR": br(-0.45, -0.5, -0.75),
                  "BL": br(0.45, -0.6, -0.75)}
        despega = {**vuelo(0.07, (2, 0, 0), (-9, 0, 0), (-0.85, -0.25, -0.5), (0.9, -0.3, -0.35)), **piernas(0.45)}
        arriba = vuelo(0.235, (-4, 0, 0), (-8, 0, 0), (-0.85, -0.3, -0.4), (0.95, -0.35, -0.2), (0, 0, 0))
        return [(1, PIE, {}), (6, agacha, {}), (8, agacha, {}), (14, despega, {}), (22, arriba, {}), (30, V, {})]

    def posarse():
        baja = {**vuelo(0.08, (5, 0, 0), (-6, 0, 0), (-0.75, -0.3, -0.6), (0.8, -0.35, -0.5)), **piernas(0.5)}
        toca = {**piernas(1, 0.82), RAIZ: loc(0, 0, -0.036), T: rot(8), C: rot(2), "BR": br(-0.5, -0.45, -0.75),
                "BL": br(0.5, -0.5, -0.75)}
        return [(1, V, {}), (9, baja, {}), (13, toca, {}), (16, toca, {}), (24, PIE, {})]

    def flotar():  # vaivén irregular: sube deprisa, se queda, baja; los dedos de la izquierda, inquietos
        return [(1, V, {}),
                (9, vuelo(0.222, (7, 3, 2), (-7, -2, 0), izq=(0.72, -0.5, -0.5), mano=(14, 0, 10)), {}),
                (17, vuelo(0.228, (7, 4, 3), (-6, -4, -4), izq=(0.7, -0.5, -0.55), mano=(-12, 6, -8)), {}),
                (27, vuelo(0.182, (11, -1, 0), (-9, 2, 4), izq=(0.68, -0.4, -0.65), mano=(10, -6, 8)), {}),
                (37, vuelo(0.172, (11, -4, -2), (-8, 4, 2), izq=(0.7, -0.45, -0.62), mano=(-8, 0, -10)), {}),
                (49, V, {})]

    def _vuela(t, c, der, izq, gira=(0, 0, 0)):
        def f():
            a = vuelo(0.19, t, c, der, izq, gira=gira)
            b = vuelo(0.215, tuple(x * 1.12 for x in t), c, der, tuple(i + d for i, d in zip(izq, (0.04, 0.05, 0.08))),
                      (8, 0, 6), gira=gira)
            return [(1, a, {}), (13, b, {}), (25, a, {})]
        return f
    avanzar = _vuela((18, 0, 0), (-23, 0, 0), (-0.6, 0.25, -0.75), (0.75, 0.2, -0.6), (4, 0, 0))
    atras = _vuela((-5, 0, 0), (3, 0, 0), (-0.6, -0.65, -0.5), (0.65, -0.75, -0.4), (-3, 0, 0))
    der = _vuela((8, -11, 0), (-7, 8, 0), (-0.65, -0.3, -0.7), (0.85, -0.4, -0.35), (0, -4, 0))
    izq = _vuela((8, 11, 0), (-7, -8, 0), (-0.8, -0.3, -0.45), (0.65, -0.4, -0.65), (0, 4, 0))

    # --- Combate ----------------------------------------------------------------------------------------
    def lanzar():
        recoge = vuelo(0.21, (3, 0, -20), (-4, 0, 14), (-0.6, -0.45, -0.65), (0.75, 0.3, -0.6), (20, 0, 0))
        empuja = vuelo(0.19, (17, 0, 16), (-12, 0, -12), (-0.75, 0.2, -0.6), (0.72, -0.92, -0.38), (-40, 0, 0), y=-0.05)
        sigue = vuelo(0.185, (15, 0, 14), (-11, 0, -10), (-0.75, 0.15, -0.6), (0.72, -0.92, -0.44), (-36, 0, 0), y=-0.045)
        return [(1, V, {}), (8, recoge, {}), (F_LANZAR, empuja, {}), (16, sigue, {}), (28, V, {})]

    def conjuro_grande():
        alza = vuelo(0.28, (-5, 0, 0), (-5, 0, 0), (-0.35, -0.85, -0.35), (0.4, -0.9, -0.3), (-30, 0, 0),
                     BAST=bast((-0.22, -0.12, 1), (0, -1, 0)))
        claves = [(1, V, {}), (8, vuelo(0.21, (12, 0, 0), (-6, 0, 0), (-0.5, -0.5, -0.7), (0.5, -0.6, -0.65)), {}),
                  (16, alza, {})]
        for k, f in enumerate(range(19, 35, 3)):  # carga: tiembla cada vez más
            a = (0.8 + 0.5 * k) * (1 if k % 2 else -1)
            claves.append((f, vuelo(0.282 + 0.002 * k, (-5 - 0.8 * k, a, a), (-5, -a, 0), (-0.35, -0.85, -0.35),
                                    (0.4 - 0.02 * k, -0.9, -0.3), (-30, 0, 2 * a),
                                    BAST=bast((-0.22 + 0.006 * a, -0.12, 1), (0, -1, 0))), {}))
        suelta = vuelo(0.2, (22, 0, 0), (-16, 0, 0), (-0.65, -0.85, -0.3), (0.75, -0.75, -0.15), (-40, 0, 0), y=-0.08,
                       BAST=bast((-0.2, -0.75, 1), (0, 0, 1)))
        abierto = vuelo(0.15, (12, 5, 0), (2, -4, 0), (-0.8, -0.25, -0.6), (0.85, -0.2, -0.55), (10, 0, 0))
        jadea = vuelo(0.14, (16, 4, 0), (3, -3, 0), (-0.75, -0.25, -0.65), (0.8, -0.2, -0.62), (10, 0, 0))
        return claves + [(F_CONJURO, suelta, {}), (40, suelta, {}), (46, abierto, {}), (52, jadea, {}), (60, V, {})]

    def recibir_dano():
        golpe = vuelo(0.21, (-20, 0, 9), (-10, 8, -6), (-0.85, -0.45, -0.3), (0.9, -0.45, -0.2), y=0.06)
        lejos = vuelo(0.17, (-15, -5, 5), (-6, 10, -4), (-0.85, -0.4, -0.4), (0.9, -0.4, -0.3), y=0.09)
        return [(1, V, {}), (3, golpe, {}), (6, lejos, {}), (12, vuelo(0.18, (13, 2, 0), (-9, -5, 0), y=0.03), {}), (18, V, {})]

    def aturdido():
        claves = []
        for k in range(9):
            a = 2 * math.pi * k / 8
            claves.append((1 + 6 * k, vuelo(0.10 + 0.012 * math.sin(a), (13 + 2 * math.cos(a), 6 + 3 * math.sin(a), 0),
                                            (2 + 8 * math.cos(a), -4 + 9 * math.sin(a), 0), (-0.55, -0.35, -0.85),
                                            (0.6, -0.35 + 0.08 * math.sin(a), -0.85), (10, 0, 0),
                                            BAST=bast((-0.6, -0.2, 1), (0, -1, 0), "torso")), {}))
        return claves

    def derrota():
        golpes = [(6, vuelo(0.2, (-16, 8, 12), (-8, 8, -8), (-0.9, -0.4, -0.2), (0.9, -0.4, -0.4), x=0.03, y=0.04)),
                  (14, vuelo(0.22, (16, -14, -14), (-8, -8, 10), (-0.8, -0.5, -0.5), (0.95, -0.35, -0.15), x=-0.05)),
                  (22, vuelo(0.24, (-20, 12, 16), (-8, 10, -10), (-0.95, -0.4, -0.15), (0.85, -0.5, -0.3), x=0.05, y=0.06)),
                  (IMPACTOS[3], vuelo(0.27, (-24, 0, 0), (-8, 0, 0), (-0.95, -0.45, -0.1), (0.95, -0.45, -0.1), y=0.02))]
        claves = [(1, V, {})]
        for f, p in golpes:
            p["BAST"] = bast((-0.75, -0.2, 1), (0, -1, 0))  # erguido en el marco del cuerpo: no barre el suelo
            claves.append((f - 2, vuelo(0.19, (6, 0, 0), (-7, 0, 0), BAST=p["BAST"]), {}) if f > 6 else (4, V, {}))
            claves.append((f, p, {}))
        tenso = vuelo(0.27, (-10, 0, 0), (-8, 0, 0), (-0.9, -0.45, -0.25), (0.9, -0.45, -0.25))

        def traga(f, s, cabeza, sube, giro):
            p = vuelo(0.27, (-10, 0, giro), (-8, 0, 0), (-0.7, -0.45, -0.6), (0.7, -0.45, -0.6))
            p[T] = {"rot": (-10, 0, giro), "loc": (0, 0, sube), "scale": (s, s, s)}
            p[C] = {"rot": (-8, 0, 0), "scale": (cabeza / s,) * 3}
            for n in (PR, PL):
                p[n] = {"scale": (0.001,) * 3, "loc": (0, 0, min(sube, 0.1))}
            return (f, p, {})
        claves += [(F_TRAGA, tenso, {}), traga(45, 0.7, 0.92, 0.1, -170)]
        # Una clave por fotograma y encogiendo siempre en la misma proporción (menos de ×1,5 por fotograma): es lo que
        # permite al sombrero compensar la escala sin hincharse entre claves. La cabeza aguanta un poco más que el cuerpo.
        for f in range(46, F_CAE + 1):
            k = (f - 45) / (F_CAE - 45)
            kc = max(f - 47, 0) / (F_CAE - 47)
            giro = -170 - 202 * (1 - (1 - k) ** 2)
            claves.append(traga(f, 0.7 * (RESTO / 0.7) ** k, 0.92 * (RESTO / 0.92) ** kc, 0.1 + 0.43 * k, giro))
        for f, sube in ((F_GOLPE, -0.4), (F_FIN, -0.4)):
            claves.append(traga(f, RESTO, RESTO, sube, -372))
        return claves

    CAM = (250, 14, 2.1, (-0.05, 0, 0.6))
    LADO = (200, 12, 2.1, (0, -0.1, 0.6))
    return {  # nombre: (fotogramas, bucle, cámara, función, exportar). «reposo», el último: su pose es la del .glb
        "caminar": (24, True, CAM, caminar, True),
        "correr": (16, True, CAM, correr, True),
        "reir": (36, False, CAM, reir, True),
        "elevarse": (30, False, CAM, elevarse, True),
        "flotar": (48, True, CAM, flotar, True),
        "flotar_avanzar": (24, True, LADO, avanzar, True),
        "flotar_atras": (24, True, LADO, atras, True),
        "flotar_der": (24, True, (270, 12, 2.1, (0, 0, 0.6)), der, True),
        "flotar_izq": (24, True, (270, 12, 2.1, (0, 0, 0.6)), izq, True),
        "lanzar": (28, False, LADO, lanzar, True),
        "conjuro_grande": (60, False, CAM, conjuro_grande, True),
        "recibir_dano": (18, False, LADO, recibir_dano, True),
        "aturdido": (48, True, CAM, aturdido, True),
        "posarse": (24, False, CAM, posarse, True),
        "derrota": (84, False, CAM, derrota, True),
        "reposo": (48, True, CAM, reposo, True),
    }


# --- La derrota: el sombrero y el bastón se sueltan del cuerpo ------------------------------------------------

def _clavar(A, ob, f, M):
    """Deja el pivote ob en la matriz de mundo M en el fotograma f, aunque su padre encoja (con clave)."""
    local = ob.parent.matrix_world.inverted() @ M
    t, q, s = local.decompose()
    ob.location, ob.scale = t, s
    if ob.name in A.QUAT:
        if q.dot(ob.rotation_quaternion) < 0:  # mismo signo que la clave anterior: si no, gira por el lado largo
            q = -q
        ob.rotation_quaternion = q
        ob.keyframe_insert("rotation_quaternion", frame=f)
    else:
        ob.rotation_euler = q.to_euler("XYZ", ob.rotation_euler)
        ob.keyframe_insert("rotation_euler", frame=f)
    ob.keyframe_insert("location", frame=f)
    ob.keyframe_insert("scale", frame=f)


def _suelo_sombrero(A, som, q):
    """Altura del pivote para que el sombrero, girado q, apoye en el suelo su punto más bajo."""
    zs = []
    inv = som.matrix_world.inverted()
    for o in som.children_recursive:
        if o.type == "MESH":
            M = q.to_matrix().to_4x4() @ inv @ o.matrix_world
            zs += [(M @ v.co).z for v in o.data.vertices]
    return -min(zs)


def tras_claves(A, nombre):
    if nombre != "derrota":
        return
    sc, som, bas = A.sc, A.P["sombrero"], A.P["baston"]
    sc.frame_set(F_TRAGA)
    S0 = som.matrix_world.copy()
    p0, q0 = S0.to_translation(), S0.to_quaternion()
    sc.frame_set(IMPACTOS[3])
    B0 = bas.matrix_world.copy()
    b0, bq0 = B0.to_translation(), B0.to_quaternion()
    q_fin = Euler([math.radians(a) for a in (9, 17, 28)]).to_quaternion()
    z_fin = _suelo_sombrero(A, som, q_fin) + 0.01
    p_fin = Vector((0.03, -0.04, z_fin))

    def sombrero(f):
        if f <= F_CAE:  # se queda en el aire, tiembla y gira un poco mientras se traga el cuerpo
            k = (f - F_TRAGA) / (F_CAE - F_TRAGA)
            tiembla = 0.008 * k * math.sin(f * 2.4)
            return p0 + Vector((tiembla, 0, 0.05 * math.sin(k * math.pi / 2))), \
                Quaternion((0, 0, 1), math.radians(10 * k)) @ q0
        p1, q1 = sombrero(F_CAE)
        if f <= F_GOLPE:  # cae
            k = (f - F_CAE) / (F_GOLPE - F_CAE)
            p = p1.lerp(p_fin, k)
            p.z = p1.z + (p_fin.z + 0.06 - p1.z) * k * k
            return p, q1.slerp(Euler((math.radians(-4), math.radians(-12), math.radians(24))).to_quaternion(), k)
        if f <= F_QUIETO:  # un rebote y se vence hacia el otro lado
            k = (f - F_GOLPE) / (F_QUIETO - F_GOLPE)
            p = p_fin.copy()
            p.z += 0.06 * (1 - k) + 0.13 * 4 * k * (1 - k) * (1 - 0.35 * k)
            q = Euler((math.radians(-4), math.radians(-12), math.radians(24))).to_quaternion()
            return p, q.slerp(q_fin, k * k * (3 - 2 * k))
        return p_fin.copy(), q_fin.copy()

    def baston(f):  # se le escapa en el último impacto, da tumbos y el sombrero se lo traga también
        k = (f - IMPACTOS[3]) / (F_CAE - IMPACTOS[3])
        fuera = b0 + Vector((-0.16, -0.05, 0)) * min(k * 2, 1) + Vector((0, 0, 0.10 * math.sin(min(k * 1.6, 1) * math.pi)))
        q = Quaternion((0, 1, 0), math.radians(-70 * k)) @ bq0
        e = max((k - 0.55) / 0.45, 0.0)
        return fuera.lerp(p0 + Vector((0, 0, 0.05)), e ** 2), q, max(1 - e ** 1.5, 0.01)

    for f in range(IMPACTOS[3], F_FIN + 1):
        sc.frame_set(f)
        if f >= F_TRAGA:
            p, q = sombrero(f)
            if f > F_CAE:  # lo que queda del cuerpo (8 cm) cae dentro de la copa
                _clavar(A, A.P[A.T], f, Matrix.LocRotScale(p + q @ Vector((0, 0, 0.1)), q0, Vector((RESTO,) * 3)))
                A.bpy.context.view_layer.update()
            _clavar(A, som, f, Matrix.LocRotScale(p, q, Vector((1, 1, 1))))
        p, q, s = baston(min(f, F_CAE))
        if f > F_CAE:
            p = som.matrix_world.to_translation() + Vector((0, 0, 0.05))
        _clavar(A, bas, f, Matrix.LocRotScale(p, q, Vector((s, s, s))))


def tras_hornear(A, nombre):
    """Con la derrota ya horneada, saca el sombrero del último fotograma como .glb rígido (sombrero_caido_v1.glb): los
    restos que deja. Mismo sitio, giro y forma de tela, para que el juego cambie uno por otro sin que se note."""
    if nombre != "derrota" or not A.EXPORTAR:
        return
    bpy, som = A.bpy, A.P["sombrero"]
    A.sc.frame_set(F_FIN)
    dg = bpy.context.evaluated_depsgraph_get()
    raiz = bpy.data.objects.new("SombreroCaido", None)
    piv = bpy.data.objects.new("sombrero_caido", None)
    piv.parent, piv.matrix_basis = raiz, som.matrix_world.copy()
    nuevos = [raiz, piv]
    for o in [o for o in som.children_recursive if o.type == "MESH"]:
        malla = bpy.data.meshes.new_from_object(o.evaluated_get(dg), depsgraph=dg)
        c = bpy.data.objects.new("caido_" + o.name.removeprefix("negro_"), malla)
        c.parent, c.matrix_basis = piv, som.matrix_world.inverted() @ o.matrix_world
        nuevos.append(c)
    for o in nuevos:
        A.sc.collection.objects.link(o)
    bpy.context.view_layer.update()
    for o in A.sc.objects:
        o.select_set(o in nuevos)
    bpy.ops.export_scene.gltf(filepath=str(A.OUT / "sombrero_caido_v1.glb"), export_format="GLB", use_selection=True,
                              export_animations=False)
    for o in nuevos:
        bpy.data.objects.remove(o, do_unlink=True)
