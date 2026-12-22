"""Clips propios del esqueleto de espada para «El Descenso de los Caídos» (tarea clips-esqueleto-descenso).

animaciones_v3.py -- personaje esqueleto los añade a ANIMS (antes de «rodar») con «filas(A)»; «A» son sus ayudas de
pose (br, esp, esc, rot, loc…). Los fotogramas marcados (F_…) los copia cada script del juego que use el clip
(docs/esqueleto.md).

En los clips de SIN_ARMAS el esqueleto tiene las manos vacías: el juego oculta las armas de las manos y enseña el
atrezo (atrezo_esqueleto_v1.glb). En los renders lo hace «preparar_render».
"""
import bpy
from mathutils import Vector

F_LANZAR_TABAS = 14   # «jugar_tabas_lanzar»: las tabas salen de la mano
F_PROTESTA = 8        # «jugar_tabas_protestar»: el chasquido
F_SOPLIDO = 9         # «tocar_cuerno»: empieza a sonar
F_SOLTAR_TRONCO = 14  # «empujar»: el tronco echa a rodar
F_GOLPE_ESCUDO = 7    # «golpear_escudo»: hoja contra escudo
F_GOLPE_SUELO = 8     # «golpear_suelo»: la punta toca el suelo

SIN_ARMAS = ("jugar_tabas", "jugar_tabas_lanzar", "jugar_tabas_protestar", "tocar_cuerno", "empujar")

TRONCO_DIST = 0.45  # del origen del esqueleto al eje del tronco (m), hacia delante
TRONCO_RADIO = 0.25


def filas(A):
    """{nombre: fila de ANIMS}. Cámaras: inclinación de la cámara del juego y el azimut relativo al frente con que se
    ve cada gesto en el nivel (270 = de frente; 315 = 45° por su izquierda; 225 = 45° por su derecha)."""
    br, esp, esc, rot, loc = A.br, A.esp, A.esc, A.rot, A.loc
    RAIZ, T, C, PR, PL = A.RAIZ, A.T, A.C, A.PR, A.PL
    EL = 35.264

    def cam(az, escala=1.9, objetivo=(0.0, -0.1, 0.4)):
        return (az, EL, escala, objetivo)

    # --- Tabas -----------------------------------------------------------------------------------------------------
    # Sentado en el suelo, piernas adelante y abiertas (no hay rodillas: decisión de Álvaro en lugar de las cuclillas).
    SENT = {RAIZ: loc(0, 0.02, -0.135), PR: rot(-90, 0, -68), PL: rot(-90, 0, 68), T: rot(-7), C: rot(19),
            "BR": br(-0.4, -0.68, -0.62), "BL": br(0.5, -0.45, -0.74)}

    def base(**k):
        return {**SENT, **{{"R": "BR", "L": "BL", "PR": PR, "PL": PL, "T": T, "C": C}[n]: v for n, v in k.items()}}

    def jugar_tabas():
        respira = base(T={"rot": (-5, 0, 0), "loc": (0, 0, 0.006)}, C=rot(17, 0, 0))
        mira = base(T=rot(-3, 0, -6), C=rot(23, 0, -14), R=br(-0.05, -0.8, -0.6))
        return [(1, SENT, {}), (13, respira, {}), (25, mira, {}), (37, base(C=rot(18, 0, 8)), {}), (49, SENT, {})]

    def jugar_tabas_lanzar():
        recoge = base(T=rot(20, 0, -6), C=rot(14, 0, -8), R=br(-0.1, -0.62, -0.78))
        junta = base(T=rot(4, 0, -14), C=rot(2, 0, 6), R=br(-0.55, -0.8, -0.2))
        agita_a = base(T=rot(3, 0, -12), C=rot(0, 0, 8), R=br(-0.62, -0.74, -0.02))
        agita_b = base(T=rot(3, 0, -16), C=rot(0, 0, 4), R=br(-0.5, -0.86, -0.12))
        atras = base(T=rot(3, 0, -22), C=rot(2, 0, 10), R=br(-0.85, -0.15, -0.3))
        suelta = base(T=rot(18, 0, 8), C=rot(8, 0, -4), R=br(0.05, -0.97, -0.22))
        asoma = base(T=rot(23, 0, 4), C=rot(18, 0, -4), R=br(-0.1, -0.85, -0.5))
        return [(1, SENT, {}), (5, recoge, {}), (7, junta, {}), (8, agita_a, {}), (9, agita_b, {}), (10, agita_a, {}),
                (11, atras, {}), (F_LANZAR_TABAS, suelta, {}), (18, asoma, {}), (23, asoma, {}), (24, base(T=rot(19), C=rot(13), R=br(-0.45, -0.75, -0.5)), {}), (26, base(T=rot(14), C=rot(7), R=br(-0.55, -0.68, -0.6)), {}), (30, SENT, {})]

    def jugar_tabas_protestar():
        # El que protesta está de espaldas a la cámara: se vuelve hacia su izquierda y se le ve de perfil.
        brazos = {"R": br(-0.25, -0.95, -0.12), "L": br(0.55, 0.82, -0.12)}  # abiertos en el torso girado
        queja = base(T=rot(-4, 0, 62), C=rot(-20, 0, 30), **brazos)
        niega_a = base(T=rot(-3, 0, 62), C=rot(-15, 8, 44), **brazos)
        niega_b = base(T=rot(-3, 0, 62), C=rot(-15, -8, 16), **brazos)
        senala = base(T=rot(8, 0, 40), C=rot(10, 0, 10), R=br(0.45, -0.78, -0.45), L=br(0.82, 0.3, -0.5))
        alza = base(T=rot(0, 0, 50), C=rot(-4, 0, 30), R=br(-0.3, -0.95, 0.0))
        palmada = base(T={"rot": (14, 0, 36), "loc": (0, 0, -0.012)}, C=rot(12, 0, 10), R=br(0.0, -0.65, -0.76))
        return [(1, SENT, {}), (5, queja, {}), (F_PROTESTA, niega_a, {}), (11, niega_b, {}), (14, queja, {}),
                (18, senala, {}), (21, alza, {}), (23, palmada, {}), (25, palmada, {}), (30, SENT, {})]

    # --- Cuerno ----------------------------------------------------------------------------------------------------
    def tocar_cuerno():
        # La mano derecha delante de la barbilla; la boquilla (mano +Z) sube y entra en la mandíbula.
        toma = {"BR": br(-0.38, -0.86, -0.34), "ESP": esp((0.1, 0.25, 1.0), (0, -1, 0.1)), "BL": br(0.5, -0.2, -0.85),
                T: rot(2), C: rot(2)}
        # Ajustado para que la mano libre la gola y la boquilla llegue a la mandíbula: el torso se gira y la cabeza
        # se queda mirando al frente.
        boca = {"BR": br(0.448, -0.845, 0.267), "ESP": esp((0.775, 0.757, 0.802), (0, -1, 0.4)),
                "BL": br(0.7, -0.2, -0.68), T: rot(0.7, 0, 37.5), C: rot(7.5, 0, -37.5), PR: rot(8), PL: rot(-8),
                RAIZ: loc(0, 0, 0.01)}
        sopla = {**boca, T: {"rot": (0.7, 0, 37.5), "scale": (1.04, 1.05, 1.0)}, "BL": br(0.85, -0.1, -0.52)}
        aguanta = {**sopla, T: {"rot": (-0.5, 0, 37.5), "scale": (1.02, 1.02, 1.0)}, C: rot(5, 0, -37.5)}
        return [(1, toma, {}), (6, boca, {}), (F_SOPLIDO - 1, boca, {}), (F_SOPLIDO + 1, sopla, {}), (15, aguanta, {}),
                (17, boca, {}), (20, toma, {})]

    # --- Empujar el tronco -----------------------------------------------------------------------------------------
    def empujar():
        brazos = lambda x, y, z: {"BR": br(x, y, z), "BL": br(-x, y, z)}
        # Apoyado: las manos en lo alto del tronco y la cabeza echada atrás, por encima de él (ajustado por búsqueda)
        apoya = {RAIZ: loc(0, 0.029, 0.015), T: rot(25.2), C: rot(-37.7), PR: rot(15.3), PL: rot(-13.5),
                 **brazos(0.007, -0.308, -0.41)}
        previo = {RAIZ: loc(0, 0.03, 0.005), T: rot(10), C: rot(-18), PR: rot(8), PL: rot(-6), **brazos(0.02, -0.8, -0.4)}
        carga = {**apoya, T: {"rot": (24.5, 0, 0), "scale": (1.04, 1.02, 0.97)}, PR: rot(19), PL: rot(-16)}
        suelta = {**apoya, T: {"rot": (25.2, 0, 0), "scale": (0.98, 0.98, 1.03)}}
        sigue = {RAIZ: loc(0, -0.09, 0.012), T: rot(36), C: rot(-34), PR: rot(32), PL: rot(-8), **brazos(0.03, -0.9, -0.25)}
        recoge = {RAIZ: loc(0, -0.04, 0.018), T: rot(10), C: rot(-4), PR: rot(12), PL: rot(-6), **brazos(-0.3, -0.55, -0.78)}
        return [(1, {}, {}), (4, previo, {}), (7, apoya, {}), (11, carga, {}), (F_SOLTAR_TRONCO, suelta, {}),
                (17, sigue, {}), (21, recoge, {}), (24, {}, {})]

    # --- Golpear el escudo ------------------------------------------------------------------------------------------
    def golpear_escudo():
        g = A._pose_guardia()
        M = "mundo"
        # El escudo se vuelve un poco hacia la espada y la hoja le pega por fuera: ajustado para que se vea casi
        # entera desde la cámara del juego.
        frente = {"BL": br(0.242, -0.876, -0.374, M), "ESC": esc((0.213, -0.453, 0.05), (0, 0, 1), M)}
        abre = {**g, **frente, T: rot(3, -6, -28), C: rot(10, -4, 6), "BR": br(-0.95, -0.25, 0.1, M),
                "ESP": esp((-0.1, -0.75, 0.65), (0.5, -0.6, 0.6), M)}
        golpe = {**g, **frente, T: rot(9, -6, -3.6), C: rot(13, -4, -2), "BR": br(-0.583, -0.855, 0.24, M),
                 "ESP": esp((0.73, -0.537, -0.058), (0.5, -0.6, 0.6), M)}
        rebota = {**golpe, T: rot(7, -6, -12), "ESP": esp((0.55, -0.75, 0.25), (0.5, -0.6, 0.6), M)}
        sale = {**g, **frente, "BR": br(-0.8, -0.55, -0.15, M), "ESP": esp((-0.1, -0.95, 0.25), (0, 0, 1), M)}
        return [(1, g, {}), (4, abre, {}), (F_GOLPE_ESCUDO, golpe, {}), (9, rebota, {}), (11, sale, {}), (13, g, {})]

    # --- Golpear el suelo -------------------------------------------------------------------------------------------
    def golpear_suelo():
        alza = {T: rot(-6, 0, -8), C: rot(-3), "BR": br(-0.55, -0.82, -0.12), "ESP": esp((-0.1, -0.55, 0.83), (1, 0, 0))}
        golpe = {RAIZ: loc(0, -0.01, -0.02), T: rot(20.2, 0, 6), C: rot(2), PR: rot(10), PL: rot(-8),
                 "BR": br(-0.35, -1.377, -0.756), "ESP": esp((-0.15, -1.0, -0.303), (1, 0, 0))}
        rebota = {**golpe, T: rot(15, 0, 4), "ESP": esp((-0.15, -1.0, -0.16), (1, 0, 0))}
        vuelve = {T: rot(5), "BR": br(-0.6, -0.7, -0.4), "ESP": esp((-0.62, -0.78, 0.06), (0, 0, 1))}
        return [(1, {}, {}), (4, alza, {}), (6, alza, {}), (F_GOLPE_SUELO, golpe, {}), (10, rebota, {}),
                (11, vuelve, {}), (13, {}, {})]

    return {
        "jugar_tabas": (48, True, cam(275), jugar_tabas, True),
        "jugar_tabas_lanzar": (30, False, cam(275), jugar_tabas_lanzar, True),
        "jugar_tabas_protestar": (30, False, cam(95), jugar_tabas_protestar, True),
        "tocar_cuerno": (20, False, cam(315, 1.7, (0, -0.1, 0.5)), tocar_cuerno, True),
        "empujar": (24, False, cam(225, 2.1, (0, -0.3, 0.4)), empujar, True),
        # Bucle de 12 (la clave 13 es la 1): tres seguidos sin salto, también la capa.
        "golpear_escudo": (12, True, cam(315), golpear_escudo, True),
        "golpear_suelo": (13, False, cam(270, 2.2, (0, -0.35, 0.4)), golpear_suelo, True),
    }


# --- Renders ---------------------------------------------------------------------------------------------------------
_atrezo = None
_tronco = None
_tabas = []


def _visible(obs, si):
    for o in obs:
        if o.type == "MESH":
            o.hide_render = not si


def preparar_render(A, nombre):
    """Lo que en el juego pone el código: armas de las manos o en el suelo, cuerno, y sustitutos de tronco y tabas."""
    global _atrezo, _tronco
    import atrezo_esqueleto_v1 as AT
    import kit
    if _atrezo is None:
        _atrezo = AT.montar()
        _atrezo["cuerno"].parent = A.P[A.MR]  # transformación identidad: como lo colgará el juego
        madera = kit.material("sustituto_madera", "#6B4A2E", rough=0.9)
        _tronco = kit.cylinder("sustituto_tronco", TRONCO_RADIO, TRONCO_RADIO, 2.0, madera, segments=14,
                               face_front=False, loc=(0, -TRONCO_DIST, TRONCO_RADIO), rot=(0, 90, 0))
        hueso = kit.material("sustituto_taba", "#E6DCC0", rough=0.8)
        for k, (x, y) in enumerate(((-0.04, -0.30), (0.05, -0.36), (0.0, -0.42))):
            _tabas.append(kit.box(f"sustituto_taba_{k}", (0.045, 0.028, 0.025), hueso, bevel=0.008,
                                  loc=(x, y, 0.013), rot=(0, 0, 40 * k)))
    sin = nombre in SIN_ARMAS
    cuerno = _atrezo["cuerno"].children_recursive
    armas = [o for o in [*A.P[A.MR].children_recursive, *A.P[A.ML].children_recursive] if o not in cuerno]
    _visible(armas, not sin)
    for n in ("espada_clavada", "escudo_apoyado"):
        _visible(_atrezo[n].children_recursive, sin)
    _visible(cuerno, nombre == "tocar_cuerno")
    _visible([_tronco], nombre == "empujar")
    _visible(_tabas, nombre.startswith("jugar_tabas"))


def mover_sustitutos(nombre, f):
    """El tronco está quieto hasta soltar; después rueda 5 m/s (alejándose)."""
    if nombre != "empujar":
        return
    d = max(0, f - F_SOLTAR_TRONCO) / 24 * 5.0
    _tronco.location = (0, -TRONCO_DIST - d, TRONCO_RADIO)
    _tronco.rotation_euler = (d / TRONCO_RADIO, 1.5707963, 0)
