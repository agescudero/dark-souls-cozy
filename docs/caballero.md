# Ficha: el caballero (protagonista)

- Scripts: `arte/personajes/caballero/` (`caballero_v3.py`, `animaciones_v3.py`, `comprobar_choques.py`)
- Exportado: `arte/exportados/caballero/caballero_v3_animado.glb` (modelo + 13 clips)
- Vistas previas: `arte/previews/caballero/`
- Referencias de Álvaro: `referencias/ref_*.png`

## Diseño

Caballero cabezón (cabeza ≈ 50 % de la altura) con yelmo cerrado redondo y **visera en pico** (rendija
horizontal, respiraderos, remaches y bisagras doradas), penacho rojo largo que cae hacia atrás, armadura de
acero oscuro con ribetes dorados, cinturón de cuero, capa roja. Espada y escudo **exagerados**: la espada mide
casi lo que el caballero; el escudo de lágrima es azul con borde y estrella dorados (la estrella es provisional:
el emblema definitivo debería salir del mundo del juego).

Reposo: espada hacia fuera, algo adelantada y ligeramente caída; escudo al costado mirando hacia fuera.

## Estructura

| Pivote | Contiene |
|---|---|
| `Caballero` | raíz, origen en los pies |
| `pierna_R`, `pierna_L` | muslo, rodillera, greba, escarpe (pieza única: sin rodilla) |
| `torso` | coraza, peto, faldón, cinturón |
| `capa` | `rig_capa` (3 cadenas × 3 huesos) + malla `capa_tela` |
| `cabeza` | yelmo, visera, gola, `rig_penacho` (6 huesos) + penacho y mechones |
| `hombro_R`, `hombro_L` | hombrera, brazo, guantelete (pieza única: sin codo) |
| `mano_R` | espada (hoja con acanaladura, guarda, pomo) |
| `mano_L` | escudo (borde, campo, estrella) |

2.958 triángulos.

## Clips (24 fps, en el sitio)

| Clip | Fotogramas | Bucle | Notas |
|---|---|---|---|
| `reposo` | 48 | sí | respiración |
| `caminar` | 24 | sí | |
| `correr` | 16 | sí | espada arrastrada atrás, capa al viento |
| `saltar` | 36 | no | estirar y aplastar en el despegue y el aterrizaje |
| `atacar_1_estocada` | 16 | no | combo, golpe 1 |
| `atacar_2_tajo_izq_der` | 18 | no | combo, golpe 2 |
| `atacar_3_tajo_der_izq` | 18 | no | combo, golpe 3 |
| `atacar_4_tajo_izq_der` | 20 | no | combo, golpe 4 (más fuerte) |
| `atacar_5_golpe_final` | 28 | no | combo, golpe 5 (descendente, hoja rozando el suelo) |
| `defender` | 30 | no | bloqueo lateral; guardia estable 5–24; acaba en pose de contraataque |
| `rodar` | 22 | no | voltereta adelante, rueda sobre el suelo |
| `recibir_dano` | 18 | no | |
| `caer_bocabajo` | 40 | no | tendido desde el fotograma 29 |

### Combo de 5 ataques

Cada ataque empieza y acaba en reposo (sirve suelto). Para encadenar: si se pulsa ataque entre el impacto y el
fin de la ventana, saltar al siguiente clip en su fotograma de preparación, con un fundido de 2–3 fotogramas.

| Clip | Preparación | Impacto | Fin de ventana | Duración |
|---|---|---|---|---|
| `atacar_1_estocada` | 4 | 7 | 10 | 16 |
| `atacar_2_tajo_izq_der` | 5 | 9 | 12 | 18 |
| `atacar_3_tajo_der_izq` | 4 | 8 | 11 | 18 |
| `atacar_4_tajo_izq_der` | 5 | 9 | 13 | 20 |
| `atacar_5_golpe_final` | 7 | 11 | 16 | 28 |

## Historia de versiones

- v1: primer modelo por código (yelmo octogonal, espada recta hacia arriba).
- v2: yelmo redondo con visera en pico, cabeza mayor, armas exageradas, paleta oscura. 8 animaciones.
- v3: armas aún mayores, reposo nuevo, capa y penacho flexibles, combo de 5, voltereta.
- v3.1: defensa lateral; todos los cruces escudo/espada con la cabeza corregidos (holguras ≥ 0).

## Pendiente

- Rodillas y codos (el paso se lee poco de frente: piernas cortas y tapadas por cabeza y escudo).
- Capa y penacho repiten lo horneado; si en el juego hace falta que reaccionen al movimiento real, simularlos en el motor.
- Ampliar `comprobar_choques.py` a otros pares (escudo–cuerpo, hoja–escudo).
- Emblema del escudo propio del mundo del juego.
