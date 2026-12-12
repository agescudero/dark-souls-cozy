# Ficha: el mago enemigo (la túnica de mago v1)

Hasta la tarea `mago-v2` (diciembre 2026) era la vestimenta «túnica» del protagonista. Ahora el protagonista lleva la v2
(`docs/hechicero.md`) y la v1 queda como **mago enemigo**, exportado aparte con solo sus piezas:

- `blender --background --python arte/personajes/caballero/animaciones_v3.py -- personaje mago_enemigo` →
  `arte/exportados/mago_enemigo/mago_enemigo_v1_animado.glb` (raíz `MagoEnemigo`, los 20 clips del caballero).
- Lleva solo las piezas `mago_*`, el bastón y la capa del caballero ya en granate (`hechicero_v1.solo_mago()`; las
  piezas del caballero se borran al exportar, no antes: sin ellas cambiaba la colocación sobre el suelo).
- Vistas: `blender --background --python arte/personajes/caballero/hechicero_v1.py -- enemigo` →
  `arte/previews/mago_enemigo/` (`frente`, `juego`, `cara`, `espalda`).
- **Aún no está en el juego** (ni escena ni IA): queda listo para una tarea futura. Sus holguras son las de la tabla de
  abajo (`comprobar_choques.py -- personaje mago_enemigo`).

**Sustituido como diseño del mago negro enemigo por la v2: `docs/mago_negro.md`** (minijefe recurrente).

Lo que sigue es la ficha de la v1 tal como era.


- Script: `arte/personajes/caballero/hechicero_v1.py` (añade piezas al caballero ya construido).
- No es un modelo aparte: va dentro de `caballero_v3_animado.glb`, colgado de los mismos pivotes, así que usa
  las mismas 20 animaciones. El juego enseña u oculta piezas según el equipo (`juego/scripts/personajes/apariencia_jugador.gd`,
  `_aplicar_aspecto()`).
- Vistas: `arte/previews/hechicero/` (`v1_frente`, `v1_juego`, `v1_cara`, `v1_espalda`, `lanzar_hoja`, `rodar_hoja`, `en_juego`, `en_juego_v1_1`).

## Diseño

Arquetipo genérico de mago, solo ligeramente inspirado en la referencia de Álvaro (`juego/tareas/recursos/mago.png`):
sombrero puntiagudo gris oscuro de ala ancha con cinta y hebilla; rostro en sombra con **ojos angulosos de brasa**
(rombos inclinados, sin pupila redonda); cuello alto y abrigo granate abierto por delante sobre camisa pizarra;
fajín y ribetes de latón; mangas con puño de latón y guantes oscuros; **pantalón liso azul cobalto**; botas de cuero;
bastón de madera con remate en garfio y un cristal de fuego. Capa: la del caballero, que el juego tiñe de **granate**
(`#6B1A24`) con la túnica. No lleva los rasgos propios de la referencia (sombrero amarillo, bufanda y pantalón a rayas).

Triángulos de las piezas del hechicero (v1.3, con faldones): **4.108** (presupuesto del protagonista < 6.000 por vestimenta visible).

### v1.1 — sombrero más grande, cabeza más pequeña (diciembre 2026)

Petición de Álvaro: la cabeza se veía demasiado grande y el sombrero demasiado pequeño, con un ala plana «de plato».
Quería un sombrero algo mayor, una cabeza algo menor y un ala más caída y flexible, de modo que solo se viera la cara.
- Rostro más pequeño: esfera de 0,20 m (antes ocupaba casi todo el yelmo), con los ojos encogidos y acercados.
- Copa ×1,2. El ala es un anillo de 0,31 m de radio por delante y 0,42 m por detrás, y cae poco por delante
  (deja ver la cara) y mucho por los costados y la nuca, que quedan ocultos. Esa forma se define en
  `ala_radio()` y `ala_punto()` de `hechicero_v1.py`.
- **El ala es flexible**: es una malla con esqueleto (`rig_ala`, 8 cadenas sobre 7 aros de 24 puntos) que se mueve
  con muelles, igual que la capa. Se balancea al correr, saltar y rodar.
- **La copa también es flexible** (v1.2): es un tubo con piel sobre una cadena de 4 huesos (`rig_copa`) de la base a
  la punta. Es firme abajo y blanda arriba, así que se cimbrea y cabecea con el movimiento; antes parecía de
  plástico. La punta no entra en la cabeza ni atraviesa el suelo (`colision_copa` en `animaciones_v3.py`).
  Vista: `arte/previews/hechicero/copa_flexible_hoja.png`.

### v1.3 — faldones flexibles (diciembre 2026)

Petición de Álvaro: la túnica «funcionaría mejor con un poco más de flexibilidad». El abrigo rígido acaba ahora en la
cintura y de ahí cuelgan unos **faldones** en campana hasta media pierna (`mago_faldon`, de modo que asoman las botas).
Es una malla con piel sobre 10 muelles verticales de 2 huesos (`rig_faldon`, como el ala). Ondean con el viento relativo
de cada clip y no se meten en el tronco, las piernas ni el suelo (`colision_faldon` en `animaciones_v3.py`).
Vistas: `arte/previews/hechicero/faldon_hoja.png` (andar y correr de perfil) y `faldon_movimiento_hoja.png`.

## Piezas

| Pivote | Piezas (`mago_*`) |
|---|---|
| `pierna_R/L` | pantalón, caña y vuelta de bota, bota |
| `torso` | abrigo, camisa, ribetes, fajín, hebilla, zurrón |
| `hombro_R/L` | hombro, manga, puño, guante |
| `cabeza` | cuello, cara (esfera en sombra), ojos; pivote `sombrero` → ala (con `rig_ala`), copa (con `rig_copa`), cinta, hebilla |
| `mano_R` | pivote `baston` → vara, contera, anillo, garfio, cristal (`baston_*`) |

## Dos pivotes propios, animados aparte

- **`baston`**: la mano derecha comparte animación con la espada, pero el bastón no sigue los giros de muñeca de la
  espada (con ellos atravesaba el sombrero y el suelo). En cada clave se reorienta: por defecto erguido en el marco
  del torso e inclinado hacia fuera (`BAST_REPOSO` en `animaciones_v3.py`); un clip puede pedir otra dirección con la
  clave `"BAST"` (`lanzar`, `caer_bocabajo`) o tenerla en `BAST_CLIP` (en `rodar` va paralelo al eje del giro, así nunca
  se clava en el suelo).
- **`sombrero`**: se aplasta (escala uniforme desde el centro del ala, mínimo 0,6) lo justo para que quede a 2,5 cm del
  suelo. El margen (4 cm) es holgado porque después los muelles doblan el ala y la copa.
  Solo ocurre en `rodar` y `caer_bocabajo`. `min_z()` ignora las piezas `mago_*`, así que los clips del caballero no
  cambian.

## Clip propio: `lanzar` (24 fotogramas)

Recoge el bastón junto a la cadera (fotograma 6), lo empuja al frente a la altura del pecho (9, la bola sale del
cristal) y vuelve (14 → 24). Nada por encima del hombro: el ala del sombrero es ancha.

## Holguras (comprobar_choques.py, todos los fotogramas)

| Clip | bastón/mangas–rostro/sombrero | bastón–suelo | sombrero–suelo |
|---|---|---|---|
| reposo | 7,9 cm | 8,5 cm | 54,2 cm |
| caminar | 7,8 | 6,0 | 54,7 |
| correr | 7,4 | 4,0 | 52,1 |
| caminar_atras | 7,6 | 6,8 | 55,0 |
| paso_der / paso_izq | 6,8 / 6,3 | 4,3 / 8,5 | 51,7 / 52,1 |
| saltar | 5,3 | 6,5 | 49,2 |
| rodar | 4,6 | 5,7 | 0,6 |
| recibir_dano | 6,6 | 8,5 | 18,4 |
| caer_bocabajo | 3,3 | 5,3 | 0,1 |
| lanzar | 4,1 | 8,5 | 54,2 |

El rostro y el sombrero se miden con formas simples: esfera, ala en su forma de reposo y cono de la copa algo más grueso
que el real. Contra el suelo se mide la malla ya deformada por sus huesos.
No se miden: el ala contra la capa, ni las mangas contra el abrigo.
