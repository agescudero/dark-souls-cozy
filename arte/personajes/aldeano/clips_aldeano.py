"""Clips de los aldeanos (tarea mejorar-aldeanos). Los usa animaciones_v3.py -- personaje aldeano_<tipo>.

anims(A) devuelve la tabla de clips (mismo formato que ANIMS; «A» es el módulo animaciones_v3). 24 fps, en el sitio.
Cada tipo exporta: base (reposo, caminar, correr), reacciones, sociales, descanso, SUS clips de oficio (OFICIO) y, los niños, los
de juego. recibir_dano y caer_bocabajo van los últimos (regla de arte_reglas.md).

Direcciones del brazo (br): x = hacia fuera (la derecha del personaje, a −x), y = −1 es hacia delante, z = −1 hacia abajo.
Las piernas giran hacia delante con x negativo. La herramienta cuelga de la mano derecha: sigue al brazo y a «mano_R».
"""
import math

F_GOLPE = {"azadonar": 18, "talar": 20, "martillar": 14}  # fotograma del golpe (sonido y partículas de la lógica)
VIENTO = {}
PI2 = 2 * math.pi

# Clips de oficio de cada tipo y clips de juego de los niños
OFICIO = {
    "granjero": ("azadonar", "sembrar", "regar"),
    "lenador": ("talar", "apilar"),
    "panadera": ("amasar", "hornear", "ofrecer"),
    "herrero": ("martillar", "fuelle", "templar"),
    "pescador": ("lanzar", "pescar", "tirar"),
    "pastora": ("apoyarse", "llamar"),
    "anciana": ("tejer",),
    "nino": ("corretear", "saltar", "dar_vueltas"),
    "nina": ("saltar", "dar_vueltas", "comba"),
    "mercader": ("pregonar", "contar"),
    "tabernera": ("servir", "barrer", "limpiar"),
    "guardia": ("vigilar", "firmes"),
}
LARGOS = {"azadonar": 36, "sembrar": 48, "regar": 60, "talar": 40, "apilar": 48, "amasar": 48, "hornear": 48, "ofrecer": 40,
          "martillar": 32, "fuelle": 48, "templar": 48, "lanzar": 36, "pescar": 96, "tirar": 36, "apoyarse": 72, "llamar": 40,
          "tejer": 72, "corretear": 16, "saltar": 24, "dar_vueltas": 40, "comba": 32, "pregonar": 48, "contar": 60, "servir": 48,
          "barrer": 48, "limpiar": 48, "vigilar": 96, "firmes": 30}
BUCLES = {"azadonar", "sembrar", "regar", "talar", "apilar", "amasar", "martillar", "fuelle", "pescar", "apoyarse", "tejer",
          "corretear", "dar_vueltas", "comba", "pregonar", "contar", "barrer", "limpiar", "vigilar"}
COMUNES = {  # nombre: (fotogramas, bucle)
    "saludar": (36, False), "asombro": (30, False), "reverencia": (40, False), "asustarse": (36, False),
    "hablar": (72, True), "escuchar": (48, True), "reir": (36, False), "senalar": (30, False),
    "sentarse": (24, False), "sentado": (60, True), "levantarse": (24, False), "estirarse": (40, False),
    "bostezar": (36, False), "comer": (60, True),
}
COMER_MANO = {"granjero", "lenador", "herrero", "pescador", "pastora", "anciana", "mercader", "tabernera", "guardia",
              "panadera", "nino", "nina"}


def anims(A):
    rot, br, RAIZ, T, C, PR, PL, R, L = A.rot, A.br, A.RAIZ, A.T, A.C, A.PR, A.PL, A.R, A.L
    tipo = A.PERSONAJE.removeprefix("aldeano_")
    nino = tipo in ("nino", "nina")
    herr = A.TELA.VARIANTES[tipo].get("utensilio")  # lo que lleva en la mano derecha
    # Inclinación de reposo del utensilio largo (grados; + = la punta de arriba hacia delante). El utensilio no sigue al
    # brazo: se orienta en el marco del personaje (clave BAST), así no atraviesa el pecho ni la cara cuando el brazo se mueve.
    U_REPOSO = A.TELA.LARGOS.get(herr)
    ALZADA, GOLPEA = 95, -35  # herramienta de cabeza pesada: la cabeza arriba (casi invertida) y la cabeza hacia delante y abajo
    cam = (250, 16, 2.2, (0.0, 0.0, 0.5))
    frente = (290, 14, 2.2, (0.0, 0.0, 0.5))

    # --- Ayudas ---------------------------------------------------------------------------------------------------
    def d_r(fwd=0.0, out=0.12, up=-0.99):  # brazo derecho
        return br(-out, -fwd, up)

    def d_l(fwd=0.0, out=0.12, up=-0.99):  # brazo izquierdo
        return br(out, -fwd, up)

    def esp_u(grados):
        a = math.radians(grados)
        return A.bast((0, -math.sin(a), math.cos(a)), (0, 1, 0))

    def K(t=None, c=None, r=None, l=None, pr=None, pl=None, mr=None, ml=None, z=0.0, y=0.0, x=0.0, giro=0.0, tz=0.0, u=None):
        """Una pose. t/c: giro (x inclina hacia delante, z gira) del torso/cabeza; r/l: dirección del brazo; pr/pl: pierna;
        mr/ml: giro de la mano; z/y/x: desplazamiento de la raíz; giro: giro de todo el cuerpo; tz: sube el torso."""
        p = {}
        if t is not None:
            p[T] = {"rot": t if isinstance(t, tuple) else (t, 0, 0), "loc": (0, 0, tz)} if tz else rot(*(t if isinstance(t, tuple) else (t, 0, 0)))
        elif tz:
            p[T] = {"loc": (0, 0, tz)}
        if c is not None:
            p[C] = rot(*(c if isinstance(c, tuple) else (c, 0, 0)))
        if r is not None:
            p["BR"] = r
        if l is not None:
            p["BL"] = l
        if pr is not None:
            p[PR] = rot(pr)
        if pl is not None:
            p[PL] = rot(pl)
        if mr is not None:
            p["mano_R"] = rot(*mr)
        if ml is not None:
            p["mano_L"] = rot(*ml)
        if u is not None and U_REPOSO is not None:
            p["BAST"] = esp_u(u)
        if z or y or x or giro:
            p[RAIZ] = {"loc": (x, y, z), "rot": (0, 0, giro)}
        return p

    def ciclo(n, paso, fn):
        """Bucle: pose cada «paso» fotogramas, de la fase 0 a la 1 (el último, n+1, es igual que el primero)."""
        fs = list(range(1, n + 1, paso)) + [n + 1]
        return [(f, fn(min((f - 1) / n, 1.0)), {}) for f in fs]

    def S(p, k=1.0, fase=0.0):
        return math.sin(PI2 * (k * p + fase))

    def Cn(p, k=1.0, fase=0.0):
        return math.cos(PI2 * (k * p + fase))

    REP = K()
    SENT = dict(pr=-82, pl=-82, y=0.05)  # sentado: las piernas, hacia delante (el banco está a la altura de la cadera)

    # --- Reposo, uno por tipo --------------------------------------------------------------------------------------
    def reposo():
        if tipo == "guardia":  # firme: casi no se mueve, mira a un lado y a otro
            return [(1, REP, {}), (25, K(t=-0.8, c=(0, 0, 6), tz=0.004), {}), (49, REP, {})]
        if tipo == "anciana":  # se mece y asiente despacio
            return [(1, K(t=(2, 0, 0)), {}), (17, K(t=(0, 0, 2), c=(4, 0, -3)), {}), (33, K(t=(2.5, 0, -2), c=(2, 0, 3)), {}),
                    (49, K(t=(2, 0, 0)), {})]
        if nino:  # inquieto: se balancea y mira alrededor
            return [(1, REP, {}), (9, K(t=(0, 0, 3), c=(0, 0, 14), pr=5, pl=-3), {}), (21, K(t=(0, 0, -3), c=(3, 0, -12), pr=-3, pl=5), {}),
                    (35, K(t=(-1, 0, 0), c=(-4, 0, 6), tz=0.01), {}), (49, REP, {})]
        if tipo == "herrero":  # hincha el pecho, se frota una mano
            return [(1, REP, {}), (17, K(t=-2.5, tz=0.009, r=d_r(0.3, 0.2, -0.9), c=(3, 0, 0)), {}),
                    (33, K(t=0.5, c=(5, 0, -4)), {}), (49, REP, {})]
        return [(1, REP, {}), (25, K(t=-1.5, tz=0.008, c=(-2, 0, 2), r=d_r(0, 0.14, -0.99)), {}), (49, REP, {})]

    # --- Reacciones --------------------------------------------------------------------------------------------------
    def reverencia():  # (el que ya había: se inclina con una mano al pecho)
        pecho = d_r(0.55, 0.1, -0.3)
        return [(1, REP, {}), (8, K(t=(8, 0, 0), r=pecho, c=(4, 0, 0)), {}), (16, K(t=(30, 0, 0), r=pecho, c=(18, 0, 0), y=0.01), {}),
                (28, K(t=(30, 0, 0), r=pecho, c=(18, 0, 0), y=0.01), {}), (35, K(t=(8, 0, 0), r=pecho), {}), (40, REP, {})]

    def asustarse():  # se echa atrás, brazos al pecho, y tiembla
        enc = dict(r=d_r(0.7, 0.15, 0.1), l=d_l(0.7, 0.15, 0.1))
        return [(1, REP, {}), (5, K(t=(-14, 0, 0), c=(-12, 0, 0), y=0.05, pr=8, **enc), {}),
                (9, K(t=(-18, 0, 2), c=(-14, 0, 0), y=0.06, pr=8, **enc), {}), (13, K(t=(-17, 0, -2), c=(-14, 0, 0), y=0.06, pr=8, **enc), {}),
                (17, K(t=(-18, 0, 2), c=(-14, 0, 0), y=0.06, pr=8, **enc), {}), (23, K(t=(-17, 0, -2), c=(-13, 0, 0), y=0.06, pr=8, **enc), {}),
                (36, REP, {})]

    def saludar():  # mano en alto, la mueve
        alta = lambda s: d_r(0.1, 0.5 + 0.12 * s, 0.85)  # noqa: E731
        return [(1, REP, {}), (8, K(r=alta(0), c=(0, 0, -6), t=(0, 0, -3)), {}), (13, K(r=alta(1), c=(0, 0, -6), t=(0, 0, -3)), {}),
                (18, K(r=alta(-1), c=(0, 0, -6), t=(0, 0, -3)), {}), (23, K(r=alta(1), c=(0, 0, -6), t=(0, 0, -3)), {}),
                (28, K(r=alta(0), c=(0, 0, -4)), {}), (36, REP, {})]

    def asombro():  # curiosidad: ladea la cabeza y se inclina un poco
        return [(1, REP, {}), (9, K(t=(5, 0, 0), c=(-4, 0, 6), pr=-3), {}), (17, K(t=(6, 0, 0), c=(-6, 14, 8), pr=-3), {}),
                (24, K(t=(3, 0, 0), c=(-2, 8, 4)), {}), (30, REP, {})]

    def senalar():  # brazo estirado hacia delante, un golpecito
        s = d_r(0.95, 0.12, 0.0)
        return [(1, REP, {}), (8, K(r=s, t=(2, 0, -6), c=(0, 0, -8)), {}), (12, K(r=d_r(1.0, 0.1, 0.05), t=(3, 0, -7), c=(0, 0, -9)), {}),
                (20, K(r=s, t=(2, 0, -6), c=(0, 0, -8)), {}), (30, REP, {})]

    # --- Sociales ------------------------------------------------------------------------------------------------------
    def hablar():
        def p(q):
            return K(t=(S(q, 2) * 1.5, 0, S(q, 1) * 3), c=(S(q, 3) * 3, 0, S(q, 1) * 6),
                     r=d_r(0.5 + 0.35 * S(q, 2), 0.3 + 0.1 * S(q, 3), -0.5 + 0.35 * Cn(q, 2)),
                     l=d_l(0.3 + 0.25 * S(q, 3, 0.2), 0.3, -0.7 + 0.2 * S(q, 2, 0.3)))
        return ciclo(72, 6, p)

    def escuchar():  # asiente, de vez en cuando
        def p(q):
            return K(t=(1.0 * S(q), 0, 0), c=(max(0.0, S(q, 2)) * 9 - 2, 0, 3 * S(q)), r=d_r(0.1, 0.13), l=d_l(0.1, 0.13))
        return ciclo(48, 4, p)

    def reir():  # los hombros botan y echa la cabeza atrás
        def p(q):
            b = abs(S(q, 4.5)) * (1 - q)
            return K(t=(-4 - 4 * b, 0, 0), c=(-8 - 5 * b, 0, 0), tz=0.012 * b, r=d_r(0.5, 0.3, -0.3), l=d_l(0.4, 0.2, -0.4))
        fs = [(1, REP, {})] + [(f, p((f - 1) / 36), {}) for f in range(4, 32, 3)] + [(36, REP, {})]
        return fs

    # --- Descanso --------------------------------------------------------------------------------------------------------
    def sentarse():
        return [(1, REP, {}), (8, K(t=(8, 0, 0), pr=-10, pl=-10, y=0.03, z=-0.01), {}), (16, K(t=(10, 0, 0), **{**SENT, "pr": -60, "pl": -60}), {}),
                (24, K(t=(3, 0, 0), r=d_r(0.55, 0.12, -0.8), l=d_l(0.55, 0.12, -0.8), **SENT), {})]

    def sentado():
        def p(q):
            return K(t=(3 + 0.8 * S(q), 0, 0), c=(S(q, 1) * 2, 0, S(q, 1) * 8), r=d_r(0.55, 0.12, -0.8), l=d_l(0.55, 0.12, -0.8), **SENT)
        return ciclo(60, 5, p)

    def levantarse():
        return [(1, K(t=(3, 0, 0), r=d_r(0.55, 0.12, -0.8), l=d_l(0.55, 0.12, -0.8), **SENT), {}),
                (8, K(t=(18, 0, 0), **{**SENT, "pr": -60, "pl": -60}), {}), (16, K(t=(8, 0, 0), pr=-10, pl=-10, y=0.02), {}), (24, REP, {})]

    def estirarse():  # brazos arriba, el torso hacia atrás
        arr = dict(r=d_r(0.1, 0.35, 0.95), l=d_l(0.1, 0.35, 0.95))
        return [(1, REP, {}), (12, K(t=(-10, 0, 0), c=(-12, 0, 0), tz=0.01, **arr), {}), (26, K(t=(-11, 0, 0), c=(-13, 0, 0), tz=0.012, **arr), {}),
                (34, K(t=(3, 0, 0), c=(2, 0, 0)), {}), (40, REP, {})]

    def bostezar():
        boca = dict(r=d_r(0.7, 0.05, 0.3))
        return [(1, REP, {}), (10, K(t=(-4, 0, 0), c=(-12, 0, 0), **boca), {}), (24, K(t=(-5, 0, 0), c=(-14, 0, 0), **boca), {}),
                (36, REP, {})]

    def comer():  # lleva la mano a la boca, una y otra vez
        def p(q):
            k = 0.5 - 0.5 * Cn(q, 3)
            return K(r=d_r(0.4 + 0.45 * k, 0.1, -0.7 + 0.95 * k), c=(3 + 4 * k, 0, 0), t=(1, 0, 0), l=d_l(0.35, 0.12, -0.75))
        return ciclo(60, 4, p)

    # --- Oficios ---------------------------------------------------------------------------------------------------------
    def azadonar():  # alza, golpea la tierra en F18, tira de vuelta
        arriba = K(r=d_r(0.3, 0.1, 0.9), l=d_l(0.5, 0.15, -0.4), t=(-8, 0, 0), c=(-4, 0, 0), u=ALZADA)
        golpe = K(r=d_r(0.95, 0.1, -0.35), l=d_l(0.8, 0.12, -0.45), t=(32, 0, 0), c=(14, 0, 0), y=-0.03, u=GOLPEA)
        return [(1, arriba, {}), (13, {**arriba, **K(r=d_r(0.25, 0.1, 0.95), t=(-10, 0, 0))}, {}), (18, golpe, {}),
                (24, {**golpe, **K(t=(28, 0, 0), r=d_r(0.9, 0.1, -0.4))}, {}), (30, K(r=d_r(0.5, 0.1, 0.4), l=d_l(0.5, 0.15, -0.4), t=(8, 0, 0), u=10), {}),
                (37, arriba, {})]

    def sembrar():  # mano a la bolsa de la cadera y esparce la semilla en arco
        def p(q):
            k = 0.5 - 0.5 * Cn(q)
            return K(t=(14 + 4 * k, 0, 10 * S(q, 2)), c=(10, 0, 0), l=d_l(0.5 * k + 0.1, 0.5 * k + 0.12, -0.9 + 0.5 * k),
                     r=d_r(0.2 + 0.2 * k, 0.15, -0.9), pr=-6 * S(q, 1), pl=6 * S(q, 1), y=0.02)
        return ciclo(48, 4, p)

    def regar():  # inclina el cacharro hacia delante, vuelve
        def p(q):
            k = 0.5 - 0.5 * Cn(q)
            return K(r=d_r(0.7, 0.2, -0.1 - 0.15 * k), u=12 + 50 * k, l=d_l(0.3, 0.2, -0.6), t=(6, 0, 0), c=(8, 0, 4 * S(q)))
        return ciclo(60, 5, p)

    def talar():  # el hacha sube y cae en F20
        alto = K(r=d_r(0.1, 0.3, 0.95), l=d_l(0.35, 0.2, 0.7), t=(-16, 0, 4), c=(-6, 0, 0), u=ALZADA)
        golpe = K(r=d_r(0.9, 0.15, -0.45), l=d_l(0.85, 0.15, -0.5), t=(34, 0, -2), c=(14, 0, 0), y=-0.04, u=GOLPEA)
        return [(1, K(r=d_r(0.6, 0.15, 0.35), l=d_l(0.4, 0.2, 0.2), t=(2, 0, 0)), {}), (9, alto, {}), (14, {**alto, **K(t=(-18, 0, 4))}, {}),
                (F_GOLPE["talar"], golpe, {}), (26, {**golpe, **K(t=(30, 0, -2))}, {}), (34, K(r=d_r(0.6, 0.15, 0.2), l=d_l(0.4, 0.2, 0.1), t=(8, 0, 0)), {}),
                (41, K(r=d_r(0.6, 0.15, 0.35), l=d_l(0.4, 0.2, 0.2), t=(2, 0, 0)), {})]

    def apilar():  # se agacha, recoge un tronco y lo lleva al montón
        def p(q):
            k = max(0.0, S(q))
            return K(t=(34 * k, 0, 0), c=(10 * k, 0, 0), tz=-0.02 * k, r=d_r(0.5 + 0.4 * k, 0.15, -0.5 - 0.3 * k),
                     l=d_l(0.5 + 0.4 * k, 0.15, -0.5 - 0.3 * k), pr=-14 * k, pl=-14 * k)
        return ciclo(48, 4, p)

    def amasar():  # empuja la masa con las dos manos, alternando
        def p(q):
            return K(t=(18 + 5 * S(q, 2), 0, 4 * S(q)), c=(10, 0, 0), r=d_r(0.7 + 0.25 * S(q, 2), 0.1, -0.55 - 0.1 * S(q, 2)),
                     l=d_l(0.7 - 0.25 * S(q, 2), 0.1, -0.55 + 0.1 * S(q, 2)))
        return ciclo(48, 4, p)

    def hornear():  # se inclina hacia el horno con la pala y la saca
        def p(q):
            k = max(0.0, S(q * 0.5)) ** 0.7
            return K(t=(10 + 14 * k, 0, 0), c=(6 + 8 * k, 0, 0), r=d_r(0.5 + 0.45 * k, 0.1, -0.5), l=d_l(0.5 + 0.35 * k, 0.12, -0.55), y=-0.03 * k, u=18 - 98 * k)
        fs = [(f, p((f - 1) / 48), {}) for f in range(1, 49, 4)]
        return fs + [(49, REP, {})]

    def ofrecer():  # tiende el pan con las dos manos y una pequeña reverencia
        of = K(r=d_r(0.8, 0.1, -0.2), l=d_l(0.8, 0.1, -0.2), t=(10, 0, 0), c=(6, 0, 0), ml=(-20, 0, 0), u=-35)
        return [(1, REP, {}), (10, of, {}), (30, {**of, **K(t=(11, 0, 0))}, {}), (40, REP, {})]

    def martillar():  # mazo arriba y abajo, golpe en F14; con la izquierda sujeta la pieza
        alto = K(r=d_r(0.2, 0.25, 0.95), l=d_l(0.9, 0.1, -0.4), t=(-6, 0, 3), c=(-2, 0, 0), u=ALZADA)
        golpe = K(r=d_r(0.95, 0.1, -0.45), l=d_l(0.95, 0.1, -0.4), t=(24, 0, -2), c=(14, 0, 0), y=-0.02, u=GOLPEA)
        return [(1, K(r=d_r(0.6, 0.12, 0.2), l=d_l(0.9, 0.1, -0.4), t=(4, 0, 0)), {}), (7, alto, {}), (F_GOLPE["martillar"], golpe, {}),
                (19, {**golpe, **K(r=d_r(0.8, 0.1, -0.2))}, {}), (26, alto, {}), (33, K(r=d_r(0.6, 0.12, 0.2), l=d_l(0.9, 0.1, -0.4), t=(4, 0, 0)), {})]

    def fuelle():  # las dos manos suben y bajan alternando, el cuerpo sigue
        def p(q):
            return K(t=(8 + 3 * S(q, 2), 0, 0), c=(6, 0, 0), r=d_r(0.45, 0.3, -0.4 + 0.45 * S(q)), l=d_l(0.45, 0.3, -0.4 - 0.45 * S(q)))
        return ciclo(48, 4, p)

    def templar():  # remueve una pieza en el agua, en círculos
        def p(q):
            return K(t=(14, 0, 0), c=(12, 0, 0), r=d_r(0.7 + 0.12 * Cn(q), 0.12 + 0.12 * S(q), -0.55), l=d_l(0.4, 0.15, -0.7), u=-10)
        return ciclo(48, 4, p)

    def lanzar():  # echa la caña atrás y la lanza hacia delante
        atras = K(r=d_r(-0.2, 0.2, 0.9), l=d_l(0.3, 0.2, 0.2), t=(-10, 0, 8), c=(-6, 0, 0), u=-15)
        fuera = K(r=d_r(0.9, 0.1, 0.3), l=d_l(0.5, 0.15, -0.3), t=(10, 0, -6), c=(2, 0, 0), y=-0.02, u=75)
        return [(1, K(r=d_r(0.5, 0.1, 0.2), t=(2, 0, 0)), {}), (10, atras, {}), (18, atras, {}), (22, fuera, {}), (30, {**fuera, **K(u=60)}, {}),
                (36, K(r=d_r(0.5, 0.1, 0.2), t=(2, 0, 0)), {})]

    def pescar():  # espera: el pulso, la cabeza ladeada, un cabeceo
        def p(q):
            b = max(0.0, S(q, 3)) ** 3
            return K(r=d_r(0.55 + 0.04 * S(q, 6), 0.12, 0.05 + 0.05 * b), t=(5 + 0.8 * S(q, 1), 0, 0), c=(8 + 4 * b, 0, 5 * S(q, 1)), u=60 + 4 * b,
                     l=d_l(0.2, 0.15, -0.8))
        return ciclo(96, 6, p)

    def tirar():  # tira del sedal: se echa atrás con la caña en alto
        tira = K(r=d_r(0.35, 0.1, 0.8), l=d_l(0.55, 0.12, 0.3), t=(-14, 0, 0), c=(-4, 0, 0), y=0.03, u=10)
        return [(1, K(r=d_r(0.55, 0.12, 0.05), t=(5, 0, 0)), {}), (9, tira, {}), (14, {**tira, **K(t=(-16, 0, 0))}, {}), (24, tira, {}),
                (36, K(r=d_r(0.55, 0.12, 0.05), t=(5, 0, 0)), {})]

    def apoyarse():  # apoyada en el cayado: peso a un lado, cabeza que gira despacio
        def p(q):
            return K(t=(2, 0, 4 * S(q, 1)), c=(3, 0, 18 * S(q, 1, 0.1)), r=d_r(0.55, 0.18, 0.15), l=d_l(0.1, 0.2, -0.8), pr=-3, pl=4, tz=0.004 * S(q, 2))
        return ciclo(72, 6, p)

    def llamar():  # mano de bocina en la boca, cabeza atrás, y llama
        hace = K(l=d_l(0.75, 0.1, 0.45), r=d_r(0.55, 0.12, 0.1), t=(-5, 0, 0), c=(-14, 0, 0))
        return [(1, REP, {}), (9, hace, {}), (15, {**hace, **K(c=(-18, 0, 0), t=(-7, 0, 0))}, {}), (21, hace, {}), (27, {**hace, **K(c=(-18, 0, 0), t=(-7, 0, 0))}, {}),
                (33, hace, {}), (40, REP, {})]

    def tejer():  # sentada: las manos en el regazo, las agujas cruzándose, la cabeza baja
        def p(q):
            return K(t=(8, 0, 0), c=(18, 0, 4 * S(q, 1)), r=d_r(0.7 + 0.08 * S(q, 4), 0.1, -0.65 + 0.06 * Cn(q, 4)),
                     l=d_l(0.7 - 0.08 * S(q, 4), 0.1, -0.65 - 0.06 * Cn(q, 4)), **SENT)
        return ciclo(72, 6, p)

    def pregonar():  # pregona: brazo en alto abierto, pecho fuera
        def p(q):
            k = max(0.0, S(q, 1))
            return K(t=(-6 - 3 * k, 0, 5 * S(q, 1)), c=(-6, 0, 10 * S(q, 1)), l=d_l(0.2, 0.6 + 0.1 * k, 0.5 + 0.3 * k), r=d_r(0.3, 0.2, -0.6), tz=0.008 * k)
        return ciclo(48, 4, p)

    def contar():  # monedas entre las manos, a la altura del pecho
        def p(q):
            return K(t=(8, 0, 0), c=(16, 0, 6 * S(q, 1)), r=d_r(0.7, 0.05, -0.35 + 0.08 * S(q, 5)), l=d_l(0.7, 0.05, -0.35 - 0.08 * S(q, 5)))
        return ciclo(60, 5, p)

    def servir():  # echa la jarra hacia delante y la inclina
        s = K(r=d_r(0.85, 0.1, -0.05), t=(10, 0, -4), c=(4, 0, 0), mr=(-30, 0, 0), l=d_l(0.3, 0.2, -0.6))
        return [(1, REP, {}), (10, s, {}), (20, {**s, **K(mr=(-60, 0, 0))}, {}), (32, {**s, **K(mr=(-60, 0, 0))}, {}), (40, s, {}), (48, REP, {})]

    def barrer():  # dos manos a un lado de la escoba, barre de un lado a otro
        def p(q):
            return K(t=(12, 0, 10 * S(q)), c=(14, 0, -6 * S(q)), r=d_r(0.75, 0.1 + 0.15 * S(q), -0.45), l=d_l(0.65, 0.1 + 0.15 * S(q), -0.5), y=0.0)
        return ciclo(48, 4, p)

    def limpiar():  # frota la mesa con la mano en círculos
        def p(q):
            return K(t=(20, 0, 3 * S(q)), c=(12, 0, 0), r=d_r(0.8 + 0.1 * S(q), 0.12 + 0.1 * Cn(q), -0.5), l=d_l(0.3, 0.2, -0.7))
        return ciclo(48, 4, p)

    def vigilar():  # firme, la lanza al lado, la cabeza barre el entorno
        def p(q):
            return K(t=(-1, 0, 2 * S(q)), c=(0, 0, 35 * S(q, 1)), r=d_r(0.15, 0.14, -0.3), l=d_l(0.0, 0.3, -0.8), tz=0.004)
        return ciclo(96, 6, p)

    def firmes():  # de golpe, el pecho fuera, los brazos tiesos
        f = K(t=(-4, 0, 0), c=(-2, 0, 0), tz=0.012, r=d_r(0.1, 0.1, -0.5), l=d_l(0.0, 0.08, -0.99), pr=1, pl=1)
        return [(1, REP, {}), (4, K(t=(-6, 0, 0), tz=0.02, r=d_r(0.1, 0.1, -0.4), l=d_l(0.0, 0.08, -0.99)), {}), (9, f, {}), (30, f, {})]

    # --- Niños ---------------------------------------------------------------------------------------------------------
    def corretear():  # carrera con saltitos y los brazos sueltos
        def p(q):
            s = S(q)
            return K(t=(8, 0, 4 * s), c=(-2, 0, -4 * s), pr=-38 * s, pl=38 * s, r=br(-0.35, -0.55 * s, -0.8), l=br(0.35, 0.55 * s, -0.8),
                     z=0.05 * abs(S(q, 2)) ** 0.7)
        return ciclo(16, 2, p)

    def saltar():  # se agacha, salta con los brazos arriba, cae
        return [(1, REP, {}), (6, K(t=(18, 0, 0), pr=-20, pl=-20, z=-0.04, r=d_r(-0.3, 0.2, -0.8), l=d_l(-0.3, 0.2, -0.8)), {}),
                (11, K(t=(-6, 0, 0), z=0.2, r=d_r(0.2, 0.45, 0.8), l=d_l(0.2, 0.45, 0.8), pr=8, pl=8), {}),
                (16, K(t=(-3, 0, 0), z=0.12, r=d_r(0.2, 0.5, 0.6), l=d_l(0.2, 0.5, 0.6)), {}),
                (20, K(t=(14, 0, 0), pr=-18, pl=-18, z=-0.03, r=d_r(0.1, 0.3, -0.7), l=d_l(0.1, 0.3, -0.7)), {}), (24, REP, {})]

    def dar_vueltas():  # gira con los brazos abiertos
        def p(q):
            return K(t=(0, 0, 0), c=(0, 0, 0), r=br(-0.99, 0, 0.1 + 0.1 * S(q, 2)), l=br(0.99, 0, 0.1 - 0.1 * S(q, 2)), giro=360 * q, z=0.02 * abs(S(q, 4)))
        return ciclo(40, 4, p)

    def comba():  # salta una cuerda imaginaria, los brazos dan vueltas
        def p(q):
            s = S(q, 2)
            return K(r=br(-0.4, -0.3 + 0.3 * Cn(q, 2), -0.8 + 0.5 * s), l=br(0.4, -0.3 + 0.3 * Cn(q, 2), -0.8 + 0.5 * s), z=0.09 * max(0.0, -Cn(q, 2)) ** 0.8,
                     pr=-6 * max(0.0, -Cn(q, 2)), pl=-6 * max(0.0, -Cn(q, 2)), t=(3, 0, 0))
        return ciclo(32, 2, p)

    todos = {"saludar": saludar, "asombro": asombro, "reverencia": reverencia, "asustarse": asustarse, "hablar": hablar,
             "escuchar": escuchar, "reir": reir, "senalar": senalar, "sentarse": sentarse, "sentado": sentado, "levantarse": levantarse,
             "estirarse": estirarse, "bostezar": bostezar, "comer": comer}
    def con_u(fn):  # (el utensilio largo en reposo lo pone animaciones_v3 con bast_reposo de medidas())
        return fn

    locales = dict(locals())
    oficio = {n: v for n, v in locales.items() if n in LARGOS and callable(v)}
    tabla = {"reposo": (48, True, cam, con_u(reposo), True), "caminar": (24, True, (272, 14, 2.0, (0, 0, 0.5)), con_u(A.caminar), True),
             "correr": (16, True, (272, 14, 2.0, (0, 0, 0.5)), con_u(A.correr), True)}
    for n, f in todos.items():
        n_f, bucle = COMUNES[n]
        if nino and n in ("sentarse", "sentado", "levantarse"):
            continue  # los niños no se sientan en el banco: están demasiado bajos
        tabla[n] = (n_f, bucle, frente, con_u(f), True)
    for n in OFICIO[tipo]:
        tabla[n] = (LARGOS[n], n in BUCLES, frente, con_u(oficio[n]), True)
    # los dos últimos, por regla (arte_reglas.md)
    tabla["recibir_dano"] = (18, False, (235, 20, 2.0, (-0.1, 0.05, 0.45)), con_u(A.recibir_dano), True)
    tabla["caer_bocabajo"] = (40, False, (215, 32, 2.4, (0, -0.4, 0.35)), con_u(A.caer_bocabajo), True)
    return tabla


def tras_claves(A, nombre):
    """Nada que retocar (animaciones_v3 lo llama en todos los módulos de clips propios)."""


def tras_hornear(A, nombre):
    """Nada que retocar."""
