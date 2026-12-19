"""Hechicero v2 — la túnica de mago del protagonista (tarea mago-v2).

Petición de Álvaro: basarse en su imagen de referencia (juego/tasks/mago-v2/recursos/mago_v2_ref.png) para un mago
menos tenebroso que el v1: sombrero granate de ala muy ancha con la punta doblada que deja la cara en sombra total,
capa granate larga con cuello alto, túnica negra cruzada al tobillo, cinturón con zurrón y colgante, botas negras.
Ropa flexible y natural. El bastón es el de la v1 (hechicero_v1.baston), sin cambios.

Como la v1, no es un modelo aparte: piezas «mago_*» colgadas de los MISMOS pivotes del caballero (mismas animaciones);
el juego enseña las de la vestimenta puesta (AparienciaJugador: todo lo «mago_*» es de la túnica). La v1 queda como
futuro enemigo (animaciones_v3.py -- personaje mago_enemigo).

Tela con muelles (la simula y hornea animaciones_v3.py):
  rig_ala          ala del sombrero (ALA_CADENAS cadenas radiales de 2 huesos)
  rig_copa         copa doblada (cadena de 5 huesos: firme en la base, blanda hacia la punta)
  rig_mago_capa    capa larga abierta por delante (9 cadenas de 3 huesos), con su forro
  rig_faldon       faldón al tobillo (16 cadenas de 3 huesos) con abertura delantera desde la rodilla
  rig_manga_R/L    mangas anchas (kit.manga: 6 cadenas de 2 huesos)
  rig_cinto        caída del cinturón (1 cadena de 3 huesos)
  rig_colgante     abalorio con borla (1 cadena de 2 huesos)

Uso:  blender --background --python arte/personajes/caballero/hechicero_v2.py     # vistas y comparativa v1/v2
"""
import math
import sys
from pathlib import Path

AQUI = Path(__file__).resolve().parent
PROYECTO = AQUI.parents[2]
sys.path[:0] = [str(AQUI), str(PROYECTO / "arte" / "kit")]
import bpy  # noqa: E402

import kit  # noqa: E402
from hechicero_v1 import baston  # noqa: E402

PREVIEWS = PROYECTO / "arte" / "previews" / "hechicero"

# --- Sombrero (marco del pivote «cabeza»; lo leen animaciones_v3 y comprobar_choques) -------------
CARA_R = 0.2
CARA_C = (0.0, 0.01, 0.2)
ALA_Z = 0.35  # arranque del ala (centro del pivote «sombrero»)
ALA_RI = 0.2
ALA_DELANTE, ALA_DETRAS = 0.40, 0.46  # radio exterior (v1: 0,31 y 0,42)
ALA_GROSOR = 0.022
ALA_PUNTOS = 48  # presupuesto 20.000 (antes 24 × 7): ala con más malla
ALA_AROS = 12
ALA_CADENAS = 10
ESCALA_COPA = 1.2
# Copa: sube y en el último tercio se dobla hacia atrás y a su izquierda (+X) y se enrosca (unos 120° de giro).
COPA_RUTA = [(0, 0, 0.01), (0, 0.005, 0.1), (0, 0.015, 0.19), (0, 0.03, 0.27), (0.015, 0.06, 0.34),
             (0.05, 0.1, 0.39), (0.1, 0.12, 0.395), (0.13, 0.1, 0.36), (0.125, 0.07, 0.33)]
COPA_RADIOS = (0.2, 0.17, 0.14, 0.11, 0.08, 0.055, 0.035, 0.02, 0.008)
COPA_JUNTAS = (0, 2, 3, 4, 6, 8)  # puntos de COPA_RUTA donde empiezan y acaban los 5 huesos de rig_copa
COPA_HUESOS = len(COPA_JUNTAS) - 1
COPA_RIGIDEZ = [0, 0.45, 0.25, 0.14, 0.09, 0.06]
COPA_ALTO = 0.4 * ESCALA_COPA  # para comprobar_choques: cono que la envuelve (con su punta doblada)
COPA_BASE = 0.2 * ESCALA_COPA

# --- Cuerpo (marco del pivote «torso», a 0,20 m del suelo) ------------------------------------------
FALDON_Z = (0.02, -0.16)  # de la cintura al bajo: a 4 cm del suelo
FALDON_R = (0.205, 0.27)
FALDON_CADENAS = 16
FALDON_HUESOS = 3
FALDON_PLIEGUES = 9
FALDON_COLS_POR_PLIEGUE = 6  # columnas de malla por cada pliegue (antes 3)
FALDON_AROS = 12  # filas de malla del faldón (antes 6)
FALDON_RODILLA = 0.4  # t (0 cintura, 1 bajo) donde empieza la abertura delantera
FALDON_ABRE = 24  # grados a cada lado del frente que abre en el bajo
CAIDA = 0.11  # largo de la caída del cinturón
CAPA_Z = (-0.14, 0.27)  # del bajo (a 6 cm del suelo) a los hombros
# radio de la capa por alturas (z, r): ceñida al cuello y abierta por fuera de los hombros y de las mangas (con el
# brazo en reposo, la manga llega a ≈ 0,29 m del eje; con radios menores, la capa atravesaba los brazos)
CAPA_PERFIL = ((0.27, 0.235), (0.22, 0.305), (0.12, 0.345), (0.0, 0.355), (-0.14, 0.385))
# Los huesos de la capa van por DENTRO de la tela (a este margen del radio del perfil): al doblarse contra el suelo,
# la tela que queda por fuera del hueso sube; si quedaba por dentro (los valles de las ondas), bajaba y atravesaba el
# suelo. Las colisiones de animaciones_v3 descuentan este margen.
CAPA_HUESOS_DENTRO = 0.045
CAPA_ABRE = 80  # medio ángulo de la capa desde la espalda: los bordes quedan tras los brazos (con 128 rozaban las manos)
CAPA_CADENAS = 9  # (el SPEC decía 7: entre cadena y cadena quedaban 20 cm de tela y el brazo se colaba)
# Bastón en reposo (marco del torso, para animaciones_v3): más abierto que con la v1, porque el ala es más ancha
# (a 0,43 m del eje y a ≈ 0,4 m por encima de la mano): así la vara pasa por fuera.
BAST_REPOSO = (-0.62, -0.12, 1)
CUELLO = (0.22, 0.30, 0.235, 62)  # (más alto, la nuca entraba en él al echar la cabeza atrás)  # z de abajo y de arriba, radio, grados abiertos a cada lado del frente

MUELLES = {
    # capa: blanda (más que la del caballero), con el viento relativo de cada clip
    "rig_mago_capa": {"pref": "mcapa", "rigidez": [0, 0.08, 0.045, 0.03], "amort": 0.07, "grav": 0.6,
                      "colision": "capa_mago", "arrastre": 0.8, "iteraciones": 6, "cierre": True},
    "rig_cinto": {"pref": "cinto", "rigidez": [0, 0.2, 0.1, 0.06], "amort": 0.1, "grav": 0.6, "colision": "faldon",
                  "arrastre": 0.5},
    "rig_colgante": {"pref": "colg", "rigidez": [0, 0.12, 0.06], "amort": 0.12, "grav": 0.7, "colision": "faldon",
                     "arrastre": 0.4},
}


def medidas():
    """Lo que leen las colisiones de animaciones_v3 (como medidas() de la realeza)."""
    return {
        "faldon_z": FALDON_Z,
        "faldon_r": FALDON_R,
        "faldon_abre": (FALDON_RODILLA, FALDON_ABRE),
        "pierna_r": 0.115,  # cápsula de la pierna para el faldón (con margen: la tela entre cadenas no choca)
        "pie": ((0, -0.02, -0.17), (0, -0.1, -0.17), 0.08),  # cápsula del pie (punta de la bota)
        "suelo_faldon": 0.065,  # altura mínima de las juntas del faldón (margen para la tela entre ellas)
        "suelo_capa": 0.05,  # ídem para la capa (más el margen de CAPA_HUESOS_DENTRO cuando el torso se invierte)
        # perfil (z, radio) que no atraviesa la capa: hombros, tronco y el faldón (con su vuelo)
        "capa_perfil": ((0.3, 0.17), (0.25, 0.235), (0.18, 0.24), (0.05, 0.225), (-0.05, 0.25), (-0.16, 0.29)),
    }


def _ala_w(phi):
    """0 delante, 1 detrás (phi = ángulo desde el frente -Y, hacia su izquierda +X)."""
    return ((1 - math.cos(phi)) / 2) ** 0.5


def ala_radio(phi):
    return ALA_DELANTE + (ALA_DETRAS - ALA_DELANTE) * _ala_w(phi)


def ala_punto(phi, t):
    """Punto de la cara de arriba del ala (marco del pivote «sombrero»). t = 0 en el arranque, 1 en el borde. Cae
    delante lo justo para tapar la frente y más a los lados y detrás; ondulación suave de fieltro."""
    w = _ala_w(phi)
    r = ALA_RI + (ala_radio(phi) - ALA_RI) * t
    caida = 0.07 + 0.1 * w
    z = -caida * t ** 1.7 + 0.01 * math.sin(3 * phi + 0.4) * t
    return (r * math.sin(phi), -r * math.cos(phi), z)


def faldon_abre(tt):
    """Medio ángulo (rad) de la abertura delantera del faldón a la altura tt (0 por encima de la rodilla)."""
    if tt <= FALDON_RODILLA:
        return 0.0
    return math.radians(FALDON_ABRE) * ((tt - FALDON_RODILLA) / (1 - FALDON_RODILLA)) ** 1.2


def faldon_punto(phi, tt, extra=0.0):
    """Punto de la cara de fuera del faldón (marco del torso). phi desde el frente, hacia su izquierda."""
    (za, zb), (ra, rb) = FALDON_Z, FALDON_R
    r = ra + (rb - ra) * tt ** 1.2 + extra + 0.012 * tt ** 1.5 * math.cos(FALDON_PLIEGUES * phi)
    return (r * math.sin(phi), 0.005 - r * math.cos(phi), za + (zb - za) * tt)


def capa_radio(z):
    """Radio de la capa a la altura z del torso (CAPA_PERFIL, de arriba abajo)."""
    if z >= CAPA_PERFIL[0][0]:
        return CAPA_PERFIL[0][1]
    for (z0, r0), (z1, r1) in zip(CAPA_PERFIL, CAPA_PERFIL[1:]):
        if z1 <= z <= z0:
            return r0 + (r1 - r0) * (z0 - z) / (z0 - z1)
    return CAPA_PERFIL[-1][1]


DETALLE = 3.0  # kit.DETALLE mientras se añade la túnica (presupuesto de 20.000 triángulos)


def anadir_hechicero():
    """Añade las piezas de la v2 al caballero ya construido (llamar después de caballero_v3.construir())."""
    anterior = kit.DETALLE
    kit.DETALLE = DETALLE
    try:
        _anadir_hechicero()
    finally:
        kit.DETALLE = anterior


def _anadir_hechicero():
    O = bpy.data.objects
    GRANATE = kit.material("mago_granate", "#7E1C27", rough=0.85)
    FORRO = kit.material("mago_granate_forro", "#4A1018", rough=0.9)
    CINTA = kit.material("mago_cinta", "#2A1F22", rough=0.9)
    NEGRO = kit.material("mago_negro", "#1C1B20", rough=0.9)
    RIBETE = kit.material("mago_ribete", "#2E2C33", rough=0.85)
    CUERO = kit.material("mago_cuero", "#221E1E", rough=0.7)
    GUANTE = kit.material("mago_guante", "#18171B", rough=0.85)
    PLATA = kit.material("mago_plata", "#A9ADB3", rough=0.35, metal=0.6)
    VACIO = kit.material("mago_vacio", "#000000", rough=1.0)
    # el bastón, el de la v1 (mismos materiales)
    MADERA = kit.material("madera_baston", "#4E3220", rough=0.8)
    LATON = kit.material("laton", "#B98A3A", rough=0.4, metal=0.5)
    CRISTAL = kit.material("cristal_fuego", "#FF6A2A", rough=0.2, emit=4.0)

    # --- Piernas: pantalón y botas negras -----------------------------------------------------------
    for lado in ("R", "L"):
        p = O[f"pierna_{lado}"]
        kit.cylinder(f"mago_pantalon_{lado}", 0.056, 0.05, 0.12, NEGRO, loc=(0, 0, -0.06), parent=p)
        kit.cylinder(f"mago_bota_cana_{lado}", 0.054, 0.054, 0.06, CUERO, loc=(0, 0, -0.125), parent=p)
        kit.box(f"mago_bota_{lado}", (0.10, 0.165, 0.065), CUERO, bevel=0.02, loc=(0, -0.022, -0.168), parent=p)
        kit.cylinder(f"mago_bota_puno_{lado}", 0.056, 0.054, 0.022, CUERO, face_front=False, loc=(0, 0, -0.098), parent=p)
        for k, z in enumerate((-0.132, -0.152)):
            kit.cylinder(f"mago_bota_correa{k}_{lado}", 0.0545, 0.0545, 0.01, PLATA, face_front=False, loc=(0, 0, z), parent=p)
        kit.box(f"mago_bota_puntera_{lado}", (0.07, 0.04, 0.05), CUERO, bevel=0.015, loc=(0, -0.085, -0.17), parent=p)

    # --- Torso: túnica negra cruzada, faldón con abertura, cinturón, zurrón, colgante -----------------
    t = O["torso"]
    kit.cylinder("mago_tunica", 0.175, 0.19, 0.25, NEGRO, segments=12, loc=(0, 0.005, 0.125), parent=t)
    for s, dz in ((-1, 0.0), (1, 0.004)):  # solapas del cuello en V: la izquierda (+X) monta sobre la derecha
        sol = kit.box(f"mago_solapa_{s}", (0.035, 0.012, 0.2), RIBETE, loc=(0.045 * s, -0.177 - 0.004 * (s + 1), 0.15 + dz),
                      rot=(0, 22 * s, 0), parent=t)
        for k in range(5):  # lamas de plata bordadas en la solapa
            kit.box(f"mago_solapa_lama{k}_{s}", (0.026, 0.006, 0.016), PLATA, bevel=0.003,
                    loc=(0, -0.008, -0.08 + 0.04 * k), parent=sol)
    _faldon(t, NEGRO)
    kit.cylinder("mago_cinturon", 0.208, 0.208, 0.035, CUERO, segments=14, loc=(0, 0.005, 0.02), parent=t)
    for k, a in enumerate((-165, -140, -115, 115, 140, 165, 40, -45)):  # placas de plata del cinturón
        ar = math.radians(a)
        kit.box(f"mago_cinto_lama{k}", (0.045, 0.01, 0.03), PLATA, bevel=0.004,
                loc=(0.213 * math.sin(ar), 0.005 - 0.213 * math.cos(ar), 0.02), rot=(0, 0, a), parent=t)
    kit.box("mago_hebilla", (0.045, 0.014, 0.04), PLATA, bevel=0.006, loc=(0, -0.21, 0.02), parent=t)
    kit.box("mago_hebilla_hueco", (0.025, 0.016, 0.02), CUERO, loc=(0, -0.211, 0.02), parent=t)
    _caida(t, CUERO)
    piv = kit.empty("mago_zurron_piv", loc=(0.2, -0.1, -0.03), rot=(0, 0, 28), parent=t)
    kit.box("mago_zurron", (0.08, 0.05, 0.085), CUERO, bevel=0.014, parent=piv)
    kit.box("mago_zurron_solapa", (0.084, 0.012, 0.045), CUERO, bevel=0.006, loc=(0, -0.028, 0.025), rot=(8, 0, 0),
            parent=piv)
    kit.box("mago_zurron_cierre", (0.012, 0.006, 0.014), PLATA, loc=(0, -0.036, 0.008), parent=piv)
    _colgante(t, PLATA, NEGRO)

    # --- Capa granate con forro, abierta por delante, y cuello alto ----------------------------------
    _capa(t, GRANATE, FORRO)
    z0, z1, rc, abre = CUELLO
    filas = [kit.beak_row(z, rc + 0.02 * (z - z0) / (z1 - z0), 0.0, 180 - abre, n=14, center_deg=180)
             for z in (z0 + (z1 - z0) * i / 4 for i in range(5))]
    kit.band("mago_cuello", [[(x, y + 0.01, z) for x, y, z in f] for f in filas], 0.014, GRANATE, parent=t)

    # --- Brazos: hombros, mangas anchas, guantes negros ------------------------------------------------
    for lado, s in (("R", -1), ("L", 1)):
        h = O[f"hombro_{lado}"]
        kit.sphere(f"mago_hombro_{lado}", 0.064, NEGRO, u=6, v=5, loc=(0.01 * s, 0, 0), scale=(1.1, 1, 0.85), parent=h)
        for k, (z, rr) in enumerate(((-0.02, 0.066), (-0.045, 0.062))):  # hombrera de láminas de tela rígida y plata
            kit.cylinder(f"mago_hombrera_lama{k}_{lado}", rr, rr, 0.012, PLATA if k == 0 else RIBETE, face_front=False,
                         loc=(0.01 * s, 0, z), parent=h)
        kit.manga(h, lado, NEGRO, 0.068, 0.098, 0.14, -0.01, radio_min=0.062, pliegues=8, amplitud=0.007, puntos=36)
        O[f"manga_{lado}"].name = f"mago_manga_{lado}"  # el juego reconoce la túnica por el prefijo
        kit.box(f"mago_guante_{lado}", (0.072, 0.072, 0.068), GUANTE, bevel=0.018, loc=(0.02 * s, 0, -0.17),
                parent=h)

    # --- Cabeza: hueco negro (sin ojos) bajo el sombrero ---------------------------------------------
    c = O["cabeza"]
    kit.sphere("mago_cara", CARA_R, VACIO, u=7, v=5, loc=CARA_C, parent=c)
    som = kit.empty("sombrero", loc=(0, 0.01, ALA_Z), parent=c)
    _ala(som, GRANATE)
    _copa(som, GRANATE)
    E = ESCALA_COPA
    kit.cylinder("mago_cinta", 0.206 * E, 0.198 * E, 0.04 * E, CINTA, segments=12, loc=(0, 0.002, 0.03 * E),
                 parent=som)
    kit.box("mago_cinta_hebilla", (0.04, 0.012, 0.036 * E), PLATA, bevel=0.005, loc=(0.09, -0.21, 0.03 * E),
            rot=(0, 0, -25), parent=som)
    for k in range(12):  # runas de plata alrededor de la cinta
        a = k * 30.0
        if abs(a - 23) < 20 or abs(a - 360 - 23) < 20:
            continue
        ar = math.radians(a)
        kit.box(f"mago_cinta_lama{k}", (0.04, 0.006, 0.03 * E), PLATA, bevel=0.004,
                loc=(0.208 * E * math.sin(ar), 0.002 - 0.208 * E * math.cos(ar), 0.03 * E), rot=(0, 0, a), parent=som)

    baston(O["mano_R"], MADERA, LATON, CRISTAL)
    # en las vistas quietas, orientado como en los clips (BAST_REPOSO, marco del torso), no como en la v1
    from mathutils import Matrix, Vector
    bpy.context.view_layer.update()
    b = O["baston"]
    z = Vector(BAST_REPOSO).normalized()
    y = Vector((0, -1, 0))
    y = (y - y.dot(z) * z).normalized()
    giro = O["torso"].matrix_world.to_3x3() @ Matrix((y.cross(z), y, z)).transposed()
    b.matrix_world = Matrix.Translation(b.matrix_world.translation) @ giro.to_4x4()
    bpy.context.view_layer.update()


def _copa(som, mat):
    """Copa del sombrero: tubo de fieltro con piel sobre una cadena de COPA_HUESOS huesos (rig_copa); la forma
    doblada es la de reposo de los muelles: se cimbrea y cabecea, y vuelve a doblarse."""
    E = ESCALA_COPA
    sub = 3  # (antes 2: presupuesto 20.000)
    ruta = kit.suavizar([(x * E, y * E, z * E) for x, y, z in COPA_RUTA], sub=sub)
    radios = kit.interpolar([r * E for r in COPA_RADIOS], sub=sub)
    juntas = [ruta[j * sub] for j in COPA_JUNTAS]
    rig, _ = kit.armadura("rig_copa", {"copa": juntas}, parent=som)
    copa = kit.tube("mago_copa", ruta, radios, mat, sides=18, parent=som)
    nb = len(juntas) - 1
    tramos = [j * sub for j in COPA_JUNTAS]

    def s_de(aro):
        for j in range(nb):
            if tramos[j] <= aro <= tramos[j + 1]:
                return j + (aro - tramos[j]) / (tramos[j + 1] - tramos[j])
        return nb
    kit.piel(copa, rig, [{f"copa_{i}": w for i, w in kit.tienda(s_de(v // copa["lados"]), nb).items()}
                         for v in range(len(copa.data.vertices))])


def _ala(som, mat):
    """Ala ancha y caída, con piel sobre ALA_CADENAS muelles radiales (rig_ala)."""
    aros = [[ala_punto(2 * math.pi * c / ALA_PUNTOS, r / (ALA_AROS - 1)) for c in range(ALA_PUNTOS)]
            for r in range(ALA_AROS)]
    cadenas = {f"ala{k}": [ala_punto(2 * math.pi * k / ALA_CADENAS, t) for t in (0.0, 0.5, 1.0)]
               for k in range(ALA_CADENAS)}
    rig, _ = kit.armadura("rig_ala", cadenas, parent=som)
    ala = kit.anillo("mago_ala", aros, ALA_GROSOR, mat, parent=som)
    pesos = []
    for v in range(len(ala.data.vertices)):
        r, c = divmod(v // 2, ALA_PUNTOS)
        t = r / (ALA_AROS - 1)
        u = c / ALA_PUNTOS * ALA_CADENAS
        k0, f = int(u) % ALA_CADENAS, u - int(u)
        d = {}
        for k, wk in ((k0, 1 - f), ((k0 + 1) % ALA_CADENAS, f)):
            if wk <= 0:
                continue
            for i, wb in kit.tienda(t * 2, 2).items():
                d[f"ala{k}_{i}"] = d.get(f"ala{k}_{i}", 0) + wk * wb
        pesos.append(d)
    kit.piel(ala, rig, pesos)


def _faldon(t, mat):
    """Faldón al tobillo con abertura delantera desde la rodilla: una banda que da la vuelta empezando y acabando en
    el frente. Por encima de la rodilla sus dos bordes coinciden (parece cerrado); por debajo se separan
    faldon_abre(t) a cada lado y las piernas salen entre ellos. 16 cadenas de 3 huesos (rig_faldon), centradas en
    (k + 0,5)·360/16: ninguna cae justo en el frente. Por debajo de la rodilla, cada borde sigue solo a la cadena de
    su lado (si mezclara las dos, la abertura se cerraría); por encima, a las dos (si no, se abriría una raja)."""
    NC, AROS, COLS = FALDON_CADENAS, FALDON_AROS, FALDON_COLS_POR_PLIEGUE * FALDON_PLIEGUES + 1
    ts = [r / (AROS - 1) for r in range(AROS)]

    def fila(tt):
        a = faldon_abre(tt)
        return [faldon_punto(a + (2 * math.pi - 2 * a) * c / (COLS - 1), tt) for c in range(COLS)]
    filas = [fila(tt) for tt in reversed(ts)]  # de abajo arriba (kit.band)
    cad = {}
    for k in range(NC):
        phi = 2 * math.pi * (k + 0.5) / NC
        cad[f"faldon{k}"] = [faldon_punto(phi, s) for s in (0.0, 1 / 3, 2 / 3, 1.0)]
    rig, _ = kit.armadura("rig_faldon", cad, parent=t)
    fal = kit.band("mago_faldon", filas, 0.012, mat, parent=t)
    fal["cols"], fal["filas"] = COLS, AROS  # para comprobar_choques (tela–piernas)
    pesos = []
    R = AROS
    for v in range(len(fal.data.vertices)):
        rem = v % (R * COLS)
        r, c = divmod(rem, COLS)
        tt = ts[R - 1 - r]
        a = faldon_abre(tt)
        phi = a + (2 * math.pi - 2 * a) * c / (COLS - 1)
        u = phi / (2 * math.pi) * NC - 0.5  # posición entre cadenas (la k está en u = k)
        cierre = min(max((FALDON_RODILLA + 0.05 - tt) / 0.1, 0.0), 1.0)  # 1 arriba (bordes unidos), 0 abajo
        if u < 0 or u > NC - 1:  # tramo del frente, entre la última cadena y la primera
            uu = u + NC if u < 0 else u
            f = uu - (NC - 1)
            mezcla = {NC - 1: 1 - f, 0: f}
            solo = {0: 1.0} if u < 0 else {NC - 1: 1.0}
            pares = {k: cierre * mezcla.get(k, 0) + (1 - cierre) * solo.get(k, 0) for k in (0, NC - 1)}
        else:
            k0 = int(u)
            f = u - k0
            pares = {k0: 1 - f, min(k0 + 1, NC - 1): f}
        d = {}
        for k, wk in pares.items():
            if wk <= 0:
                continue
            for i, wb in kit.tienda(tt * 3, 3).items():
                d[f"faldon{k}_{i}"] = d.get(f"faldon{k}_{i}", 0) + wk * wb
        pesos.append(d)
    kit.piel(fal, rig, pesos)


def _caida(t, mat):
    """Caída larga del cinturón por delante, algo a su izquierda, sobre el faldón; 1 cadena de 3 huesos. Baja
    CAIDA m (el SPEC decía ≈ 25 cm, pero el faldón entero mide 18: unos dos tercios de él)."""
    phi = math.radians(16)
    filas, eje = [], []
    for k in range(5):  # de abajo arriba
        z_t = (4 - k) / 4 * CAIDA / (FALDON_Z[0] - FALDON_Z[1])
        x, y, z = faldon_punto(phi, z_t, extra=0.022)
        filas.append([(x - 0.019 * math.cos(phi), y - 0.019 * math.sin(phi), z),
                      (x + 0.019 * math.cos(phi), y + 0.019 * math.sin(phi), z)])
        eje.append((x, y, z))
    rig, _ = kit.armadura("rig_cinto", {"cinto0": [eje[4], eje[3], eje[1], eje[0]]}, parent=t)
    tira = kit.band("mago_caida", filas, 0.006, mat, parent=t)
    pesos = []
    for v in range(len(tira.data.vertices)):
        r = (v % 10) // 2
        s = (4 - r) / 4 * 3
        pesos.append({f"cinto0_{i}": w for i, w in kit.tienda(s, 3).items()})
    kit.piel(tira, rig, pesos)
    x, y, z = eje[0]
    punta = kit.box("mago_caida_punta", (0.04, 0.008, 0.014), kit.material("mago_plata", "#A9ADB3"),
                    loc=(x, y - 0.002, z + 0.004), rot=(0, 0, math.degrees(phi)), parent=t)
    kit.piel(punta, rig, [{"cinto0_2": 1.0}] * len(punta.data.vertices))


def _colgante(t, plata, negro):
    """Abalorio de plata con borla negra colgado del cinturón, a su derecha (-X); 1 cadena de 2 huesos."""
    phi = math.radians(-28)
    x0, y0, z0 = faldon_punto(phi, 0.0, extra=0.012)
    arriba = (x0 * 1.02, y0 * 1.02, z0 - 0.01)
    medio = (x0 * 1.06, y0 * 1.06, z0 - 0.07)
    abajo = (x0 * 1.08, y0 * 1.08, z0 - 0.12)
    rig, _ = kit.armadura("rig_colgante", {"colg0": [arriba, medio, abajo]}, parent=t)
    cordon = kit.tube("mago_colgante_cordon", [arriba, medio], [0.003, 0.003], negro, sides=4, parent=t)
    bola = kit.sphere("mago_colgante", 0.016, plata, u=6, v=4, loc=medio, parent=t)
    borla = kit.cylinder("mago_colgante_borla", 0.006, 0.016, 0.045, negro, segments=6,
                         loc=(medio[0] * 1.01, medio[1] * 1.01, medio[2] - 0.035), parent=t)
    kit.piel(cordon, rig, [{"colg0_0": 1.0}] * len(cordon.data.vertices))
    kit.piel(bola, rig, [{"colg0_0": 0.3, "colg0_1": 0.7}] * len(bola.data.vertices))
    kit.piel(borla, rig, [{"colg0_1": 1.0}] * len(borla.data.vertices))


def _capa(t, mat, forro):
    """Capa larga: cuelga de los hombros, envuelve los costados y queda abierta por delante; bajo a ≈ 6 cm del
    suelo, con 6–8 ondas grandes. CAPA_CADENAS cadenas de 3 huesos (rig_mago_capa, huesos mcapa<k>_<i>). Forro: la misma malla
    4 mm hacia dentro, con los mismos pesos (como el del capitán)."""
    piv = kit.empty("mago_capa", loc=(0, 0.0, 0.0), parent=t)
    FILAS, N = 13, 16  # (antes 7 y 8: presupuesto 20.000) filas de abajo arriba; 2N+1 columnas de un borde al otro por la espalda
    zb, za = CAPA_Z
    filas = []
    for i in range(FILAS):
        tt = i / (FILAS - 1)  # 0 abajo, 1 arriba
        z = zb + (za - zb) * tt
        r = capa_radio(z)
        abre = CAPA_ABRE - 8 * tt
        fila = []
        for k in range(-N, N + 1):
            ang = math.radians(180 + abre * k / N)
            onda = 0.022 * (1 - tt) ** 1.3 * math.cos(math.pi * k / N)  # ondas grandes, más marcadas abajo (con N = 8 era 7πk/N, que se solapa con πk/N: esa es la forma de siempre)
            rr = r + onda
            fila.append((rr * math.sin(ang), 0.02 - rr * math.cos(ang), z))
        filas.append(fila)
    C = 2 * N + 1
    NC = CAPA_CADENAS
    def dentro_de(p):
        x, y, z = p
        rr = math.hypot(x, y - 0.02)
        f = (capa_radio(z) - CAPA_HUESOS_DENTRO) / max(rr, 1e-6)
        return (x * f, 0.02 + (y - 0.02) * f, z)
    cad = {f"mcapa{k}": [dentro_de(filas[r][round(k * (C - 1) / (NC - 1))]) for r in (FILAS - 1, 2 * (FILAS - 1) // 3, (FILAS - 1) // 3, 0)]
           for k in range(NC)}
    rig, _ = kit.armadura("rig_mago_capa", cad, parent=piv)
    tela = kit.band("mago_capa_tela", filas, 0.014, mat, parent=piv)
    dentro = [[(x * (1 - 0.018 / max(math.hypot(x, y - 0.02), 1e-6)),
                0.02 + (y - 0.02) * (1 - 0.018 / max(math.hypot(x, y - 0.02), 1e-6)), z) for x, y, z in f]
              for f in filas]
    forro_m = kit.band("mago_capa_forro", dentro, 0.004, forro, parent=piv)
    for malla in (tela, forro_m):
        pesos = []
        for v in range(len(malla.data.vertices)):
            rem = v % (FILAS * C)
            r, col = divmod(rem, C)
            s = (FILAS - 1 - r) / (FILAS - 1) * 3  # 0 arriba, 3 abajo
            u = col / ((C - 1) / (NC - 1))
            d = {}
            for k in range(NC):
                wc = max(0.0, 1 - abs(u - k))
                if wc <= 0:
                    continue
                for i, wb in kit.tienda(s, 3).items():
                    d[f"mcapa{k}_{i}"] = d.get(f"mcapa{k}_{i}", 0) + wc * wb
            pesos.append(d)
        kit.piel(malla, rig, pesos)


def es_del_hechicero(nombre):
    return nombre.startswith("mago_")


def visibles_con_tunica(raiz):
    """Mallas que se ven con la túnica: las de la v2 y el bastón."""
    return [o for o in raiz.children_recursive
            if o.type == "MESH" and (es_del_hechicero(o.name) or o.name.startswith("baston_"))]


if __name__ == "__main__":
    import caballero_v3
    piv = caballero_v3.construir()
    anadir_hechicero()
    root = piv["Caballero"]
    vis = visibles_con_tunica(root)
    for o in root.children_recursive:
        if o.type == "MESH":
            o.hide_render = o not in vis
    print("TRIANGULOS_HECHICERO_V2", sum(sum(len(p.vertices) - 2 for p in o.data.polygons) for o in vis))
    PREVIEWS.mkdir(parents=True, exist_ok=True)
    SUELO = kit.material("suelo", "#5E6857", rough=0.95)
    kit.cylinder("suelo", 0.9, 0.9, 0.04, SUELO, segments=16, face_front=False, loc=(0, 0, -0.02))
    kit.setup_preview(res=640, samples=24, sun=3.8, ambient=1.0)
    for nombre, az, el, ortho, obj in [("v2_frente", 270, 10, 2.3, (0, 0, 0.55)),
                                       ("v2_juego", 225, 35, 2.4, (0, 0, 0.55)),
                                       ("v2_cara", 270, 6, 1.1, (0, -0.1, 0.65)),
                                       ("v2_espalda", 90, 12, 2.3, (0, 0, 0.55))]:
        cam = kit.camera(f"cam_{nombre}", az, el, target=obj, ortho=ortho)
        kit.render(cam, str(PREVIEWS / f"{nombre}.png"))
    print("RENDER OK")
