# Ficha: el caballero (protagonista)

- Scripts: `arte/personajes/caballero/` (`caballero_v3.py`, `animaciones_v3.py`, `comprobar_choques.py`)
- Exportado: `arte/exportados/caballero/caballero_v3_animado.glb` (modelo + 33 clips; incluye también las piezas del hechicero, ver `docs/hechicero.md`)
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

**18.066 triángulos** (coraza, espada y escudo; categoría protagonista, tope 20.000, suelo 17.000: `docs/biblia_arte.md`). Antes: 4.904 (2.958 antes del suavizado). Tarea `mejora-modelos-triangulos`: `DETALLE = 3` mientras se construye; faldón de placas en tres hileras (delantero y trasero), espaldar, gorguera, lamas en el peto, bolsas, yelmo con corona, aros y orejeras, hombrera de 4 láminas, brazal con aros, guantelete con placas (mano «muñón»), muslera, rodillera con placa, greba con arista, escarpe de láminas con puntera, espada con cordel, nervio y filo, escudo con umbo, lamas y refuerzos, capa de 13 filas × 17 columnas, penacho de 10 lados con dos pares de mechones. Preferencia de Álvaro: lamas antes que remaches.

## Clips (24 fps, en el sitio)

| Clip | Fotogramas | Bucle | Notas |
|---|---|---|---|
| `reposo` | 48 | sí | respiración |
| `caminar` | 24 | sí | |
| `correr` | 16 | sí | espada arrastrada atrás, capa al viento |
| `esprintar` | 12 | sí | carrera (botón de esquivar mantenido; tarea `correr`): más inclinado (22°), zancada larga, espada baja atrás, escudo al costado; viento 6,5. Tercer punto de la mezcla de marcha. Solo el caballero (lo usa también la túnica). Escudo–yelmo 2,3 cm; con la túnica, tela–piernas −3,4 cm como en `correr` (excepción aceptada por Álvaro, 2026-12-09) |
| `saltar` | 36 | no | estirar y aplastar en el despegue y el aterrizaje |
| `atacar_1_estocada` | 16 | no | combo, golpe 1 |
| `atacar_2_tajo_izq_der` | 18 | no | combo, golpe 2 |
| `atacar_3_tajo_der_izq` | 18 | no | combo, golpe 3 |
| `atacar_4_tajo_izq_der` | 20 | no | combo, golpe 4 (más fuerte) |
| `atacar_5_golpe_final` | 28 | no | combo, golpe 5 (descendente, hoja rozando el suelo; desde dic. 2026 la vuelta al reposo endereza la hoja: antes la punta se hundía 18 cm en el suelo) |
| `defender` | 30 | no | bloqueo lateral completo (v3.1). **Ya no se usa en el juego**: lo sustituyen `guardia` + `bloquear` |
| `guardia` | 24 | sí | escudo en alto sin golpe; la raíz no gira (gira el torso) para que el motor mezcle el torso con la marcha |
| `bloquear` | 14 | no | reacción al parar un golpe; empieza y acaba en la pose de `guardia` |
| `caminar_atras` | 24 | sí | marcha atrás con enemigo fijado: zancada corta, peso atrás |
| `paso_der` / `paso_izq` | 24 | sí | paso lateral en chassé (dos por ciclo) con enemigo fijado; holgura escudo–yelmo ≥ 4,1 cm |
| `rodar` | 22 | no | voltereta adelante, rueda sobre el suelo |
| `recibir_dano` | 18 | no | también el **aturdido** (tarea `mejora-esqueletos`): el motor lo congela a los 0,25 s (≈ fotograma 6, el tambaleo más hondo) |
| `caer_bocabajo` | 40 | no | tendido desde el fotograma 29 |
| `lanzar` | 24 | no | hechicero: recoge el bastón y lo empuja al frente a la altura del pecho; la bola sale en el 9 |
| `ataque_carrera` | 20 | no | estocada en carrera: recoge la espada a la altura del pecho (1–3), la lanza al frente con el escudo hacia atrás (impacto en el 6, golpe del 5 al 8), se desliza hasta el 10 y vuelve al reposo; no se cancela antes del 16. Holguras todas ≥ 0 (escudo–capa 3,1 cm). Hojas: `arte/previews/caballero/ataque_carrera_hoja.png` y `correr_perfil.png` |
| `mirar_baston` | 22 | no | hechicero, primer fuego (tarea `clip-mirar-baston`; solo el caballero, con la túnica): el bastón sube hacia delante, casi horizontal (~25°), hasta tener el cristal ante el pecho y bajo el ala; la cabeza se inclina hacia él. **Cristal ante la cara en el 8** (`F_MIRAR_BASTON`: ahí el código lo enciende), mira hasta el 15 con balanceo leve y acaba en la pose «recoge» de `lanzar` (su fotograma 6), de modo que el motor enlaza saltando a `lanzar` desde el 6. Antes de `rodar` en `ANIMS`. Holguras con la túnica ≥ 1,3 cm (manga–cara). Hojas: `arte/previews/hechicero/mirar_baston_hoja.png` y `mirar_baston.gif` |
| `curar` | 17 | no | curarse con esperanza (tarea `curar-tutorial-esperanza-menus`): recogimiento con la cabeza gacha y los brazos que bajan y se abren (1–6), el pecho se abre y sube unos cm en el 8 (el motor cura ahí), aguanta (10) y vuelve al reposo (17). Espada baja hacia fuera, casi horizontal (hacia atrás atravesaba el suelo al salir del reposo); escudo al costado. Holguras ≥ 0: escudo–yelmo 2,6 cm, hoja–suelo 8,7 cm (la del reposo); con la túnica, bastón–rostro 6,3 cm, capa–mangas 1,7 cm. Hojas: `arte/previews/caballero/curar_hoja.png` y `curar_mago_hoja.png` |
| `sacar` | 8 | no | sacar las armas (tarea `guardar-armas`; el juego solo toma los brazos): las manos van a la espalda (1–3), en el **4** las armas pasan de la espalda a la mano y salen por fuera hasta el reposo armado (8). Nada por encima del hombro |
| `guardar` | 10 | no | guardar las armas: salen por fuera hacia atrás (1–5), en el **6** pasan a la espalda y los brazos caen sueltos (10) |
| `reposo_libre`, `caminar_libre`, `correr_libre`, `esprintar_libre` | 48, 24, 16, 12 | sí | marcha con las armas guardadas: las piernas, el torso y la cabeza de su par armado (misma duración y misma pierna delante) y los brazos sueltos que se balancean; la capa va **contenida** (no pasa por detrás de las armas: `TOPE_CAPA` 0,205 y `TOPE_CAPA_MAGO` 0,315 m en el marco del torso). Las armas de la mano siguen en el modelo, «aparcadas» con la hoja hacia atrás, pero no se ven |
| `ataque_caida` | 28 | no | ataque en caída: alza la espada al cielo por el costado derecho (1–8; el motor congela el 8 mientras cae), al tocar suelo salta al 9 y mandoble vertical (impacto en el 12), agachado hasta el 18, se levanta hasta el 28. Hoja de fotogramas: `arte/previews/caballero/ataque_caida_hoja.png` |
| `respetos` | 36 | no | memorial (tarea `mecanica-memorial`), con las armas a la espalda: se asienta (1–6), baja la cabeza (6–14), la mano derecha al pecho por delante de la coraza (16), aguanta hasta el 30 y la suelta hacia delante (la gola está ahí). Manos–cabeza 1,0 cm |
| `arrodillarse` | 24 | no | de pie a de rodillas: sin rodillas en el muñeco, las piernas se pliegan hacia atrás hasta casi horizontales bajo el cuerpo; claves cada 4 fotogramas pegadas al suelo (interpolar de una vez metía los pies 5 cm bajo el suelo). Cuerpo–suelo 0,2–0,8 cm |
| `hurgar` | 24 | sí | de rodillas, las manos se alternan hacia delante y abajo, por fuera de la gola, con balanceo del torso. Manos–cabeza 0,7 cm. El motor lo reinicia cada segundo (no lo deja en bucle) |
| `incorporarse` | 18 | no | de rodillas al reposo con los brazos sueltos (`reposo_libre`), claves pegadas al suelo. Hojas: `arte/previews/caballero/memorial_hoja.png` y `memorial_lado_hoja.png` |

Los cuatro del memorial van en `ANIMS` **antes** de `rodar`, `recibir_dano` y `caer_bocabajo`: el último clip horneado
fija la pose de reposo del `.glb`, con la que Godot rellena las pistas que un clip no anima (añadidos al final, la mano
derecha de `lanzar` cambiaba y la bola de fuego salía del suelo).

**Apoyos de la marcha (sonido de los pasos, tarea `pasos`).** En el juego, todos los clips de marcha se estiran a 1 s y
van sincronizados. Un pie apoya en la fase **0** (pose `a`, fotograma 1) y en la **0,5** (pose `b`) de `caminar`,
`correr`, `esprintar`, sus `*_libre` y `caminar_atras`. En el chassé (`paso_der` / `paso_izq`), la pierna de delante se
planta en 1/6 y 2/3 (`abre`) y la otra se junta en 0 y 0,5 (`junto`). Si se retoca un clip de marcha, hay que conservar
esas fases o cambiar `Animador.APOYOS_*`: el guion `pasos` comprueba que cada pisada cae con la pierna abierta.

### Aturdido (tarea `mejora-esqueletos`)

Si golpea de frente a un esqueleto con escudo mientras este prepara su tajo, el esqueleto le hace parry y el caballero
queda aturdido 1 s (estado `ATURDIDO` de `Jugador`, componente `Aturdimiento`): sin control (lo pulsado se descarta y no
sale al acabar), guardia baja, retrocede 0,3 m, `recibir_dano` congelado y estrellas doradas sobre el yelmo (las de los
enemigos, `Efectos.estrellas`). Un golpe lo termina (`HERIDO`). Sonido `aturdido`.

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
- v3.1 (diciembre 2026, «la pluma sigue pareciendo de plástico»): muelles de la pluma y la capa unas dos veces más
  blandos y con menos amortiguación. Como los clips van en el sitio, cada clip de desplazamiento sopla un **viento
  relativo** hacia atrás, con dos rachas por ciclo (`VIENTO` en `animaciones_v3.py`: correr 4,5 m/s², andar 2,2): al
  correr, la capa y la pluma se van hacia atrás. Ni la pluma ni la capa atraviesan el suelo en la voltereta.
  Vista: `arte/previews/caballero/tela_blanda_hoja.png`.
- v3.1: defensa lateral; todos los cruces escudo/espada con la cabeza corregidos (holguras ≥ 0).

## Armas guardadas a la espalda (tarea `guardar-armas`)

- **Colocación («cruz baja»)**, en `arte/personajes/caballero/fundas.py`: la espada casi horizontal en los riñones
  (22°, la punta a la izquierda y más alta), con la empuñadura en la cadera derecha; el escudo encima, centrado, con
  la estrella hacia atrás y por debajo del ala del yelmo; con la túnica, el bastón igual que la espada. Vistas:
  `arte/previews/caballero/fundas/hoja.png`.
- Son **copias** de las armas (`funda_<pieza>`) en pivotes vacíos bajo `torso` (`fundas` → `funda_espada`,
  `funda_escudo`, `funda_baston`). Solo las lleva el protagonista (`animaciones_v3.construir`), no el capitán. Godot
  las importa ocultas (`importar_personaje.gd`) y `AparienciaJugador` enseña unas u otras: nunca se ven a la vez que
  las de la mano, así que no cuentan en el presupuesto (720 triángulos).
- Con la túnica, la capa granate es más ancha: todo el grupo `fundas` va 11,5 cm más atrás (`FUNDAS_TUNICA`).
- Los brazos no llegan a la espalda: en `sacar` y `guardar` la mano va a la cadera y el arma cambia de sitio en el
  fotograma de cambio (4 y 6).
- Holguras (`comprobar_choques.py`, `medir_fundas`): copias contra la capa deformada, la cabeza o el sombrero, el
  cuerpo, las piernas y el suelo, con la coraza y con la túnica, en los fotogramas en que se ven. Peores: copias–capa
  1,1 cm (`sacar`), 1,2 cm (`esprintar_libre`). En la voltereta y al recibir un golpe con las armas guardadas, las
  copias atraviesan la capa (hasta 0,7 cm, aceptado: acciones rápidas) y el suelo (hasta 12,9 cm; pendiente de
  confirmar con Álvaro).
  Las armas de la mano solo se miden cuando se ven.

## Pendiente

- Rodillas y codos (el paso se lee poco de frente: piernas cortas y tapadas por cabeza y escudo).
- Capa y penacho repiten lo horneado; si en el juego hace falta que reaccionen al movimiento real (giros, frenazos),
  simularlos en el motor (Godot 4.7 tiene `SpringBoneSimulator3D`).
- Ampliar `comprobar_choques.py` a otros pares (escudo–cuerpo, hoja–escudo). Ya mide hoja–suelo: todo ≥ 0 salvo
  `caer_bocabajo` (−7,9 cm en el fotograma 7, la punta se hunde al desplomarse).
- Emblema del escudo propio del mundo del juego.
