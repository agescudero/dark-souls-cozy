# Ficha: el capitán de la guardia (v2)

El caballero v3 con uniforme de oficial. Mismo muñeco, mismas medidas, misma espada y armadura, y los mismos clips
que el protagonista. Tarea: `juego/tasks/capitan/SPEC.md`.

- Modelo: `arte/personajes/capitan/capitan_v2.py` (la v1 queda de referencia; llama a `caballero_v3.construir()` y después recolorea y añade
  piezas). Vistas: `blender --background --python arte/personajes/capitan/capitan_v1.py` (con `-- solo`, sin la
  comparativa).
- Animado: `blender --background --python arte/personajes/caballero/animaciones_v3.py -- personaje capitan` →
  `arte/exportados/capitan/capitan_v2_animado.glb`, copiado a `juego/arte/capitan/` (con `import_script/path` =
  `arte/importar_personaje.gd`, como todos los personajes).
- Vistas previas (v2: `arte/previews/capitan/v2/`; las de la v1, en `arte/previews/capitan/`): `capitan_frente|juego|espalda|cerca.png`, `comparativa_caballero.png`,
  hojas `hoja_correr_guardia.png`, `hoja_ataque_rodar.png`, `hoja_charreteras.png`; en el juego, `juego/05_capitan.png`
  (junto al caballero) y `juego/01_sala.png`.
- En el juego: `juego/escenas/capitan.tscn` (`Deambulante`, escala 1,08, cilindro de 1,03 × 0,26 m, capa `NEUTRALES`),
  nodo `Guardia/Capitan` de `demo.tscn`, en la sala del trono junto a la entrada (8,6, 0, 11,8), `radio_paseo` 2 m.
  Va en su propio nodo y no en `Realeza`: no es de la realeza, y el guion `trono` cuenta 4 en ese nodo.

## Diseño

| Pieza | Cómo es |
|---|---|
| Capa | La del caballero, en paño ocre mate (`capitan_ocre`), con forro granate: copia de la malla 4 mm hacia el cuerpo, con los mismos pesos del `rig_capa` (`capa_forro`). |
| Pluma | `caballero_v3.penacho()` con grosor ×1,2 y largo ×1,1, ocre; 4 mechones ocre oscuro (dos por lado, a distinta altura). Mismo `rig_penacho` y mismos muelles. |
| Laurel | Aro dorado de 3 lados a z = 0,34 del pivote de la cabeza, abierto 38° a cada lado del frente; 11 hojas en rombo por lado, apuntando al frente, una arriba y otra abajo (`laurel_aro`, `laurel_hojas`). |
| Charreteras | Pivote `charretera_R/L` dentro del hombro, 8 cm hacia fuera e inclinado 8°: placa ovalada de oro (7,8 × 7 cm), botón y 8 flecos de 5 cm por fuera y por detrás. Cubren la mitad de fuera de la hombrera: la cabeza tapa los hombros desde arriba y así asoman y ensanchan la silueta. |
| Banda | Granate, del hombro derecho a la cadera izquierda, en tres tramos (`banda`, `banda_der`, `banda_izq`): sobre el peto y, a los lados, pegada a la coraza. Fina (1,1 cm): el pomo de la espada se apoya en el costado del pecho. |
| Medallas | 3 discos de oro con cinta granate en el lado izquierdo del pecho. |
| Broches | Discos de oro con gema granate en las dos esquinas de arriba del peto. El derecho sujeta la banda. |
| Cordón | Tubo de oro colgado del broche izquierdo, bajo las medallas. En el SPEC salía de la derecha: allí lo atravesaba el pomo de la espada (saltar, lanzar, rodar). |
| Borlas | Dos, de oro, colgadas del cinturón por delante (x = ±0,12). Rígidas, como flecos y cordón. |
| Escudo | Campo granate; en lugar de la estrella, torre almenada de oro (cuerpo, adarve, 3 almenas) con puerta y ventana negras. |

Paleta propia (`docs/biblia_arte.md`): `capitan_ocre` `#A88437`, `capitan_ocre_oscuro` `#6E5424`, `capitan_granate`
`#5C1A1F`; el resto, la del caballero. Los nombres llevan el prefijo `capitan_` porque el juego tiñe algunos
materiales por su nombre (`granate`, el de la túnica del hechicero).

**Triángulos (v2, tarea `mejora-modelos-realeza`): 15.690** (realeza: tope 16.000, suelo 13.600). Con el caballero v3 rediseñado (`DETALLE` 3, 18.776 al sumar el uniforme) el capitán pasaba el tope: `capitan_v2.py` construye el cuerpo heredado con `DETALLE_CUERPO` = 2,0 (el uniforme, aparte). Las holguras del cuerpo (escudo–yelmo −0,4 cm al correr, hoja–suelo −7,9 cm en `caer_bocabajo`) son las del propio caballero. Antes (v1): 6.324.
El caballero sigue con 4.904: el penacho pasó a una función, `caballero_v3.penacho()`, y con sus valores por defecto
el caballero sale idéntico (mismo hash de todos los vértices).

## Clips

Los 20 del caballero (`docs/caballero.md`), incluidos `lanzar` y `ataque_caida`, con capa y pluma simuladas y
horneadas (mismo viento relativo). `combo`, `disparar`, `conjurar`, `reverencia` y `asustarse` no se exportan (como en
el caballero).

## Holguras

`blender --background --python arte/personajes/caballero/comprobar_choques.py -- personaje capitan <clips>` da las del
caballero (escudo–yelmo, hoja–cuerpo, hoja–suelo; el laurel cuenta como cabeza) y, además, una línea `[capitán]`:

- **abalorios–armas:** cuánto se mete un abalorio en un arma (o al revés), MÁS de lo que esa arma ya se mete en el
  cuerpo del caballero en ese fotograma;
- **charreteras–cabeza:** cuánto se mete la charretera en la cabeza (gola, cráneo, laurel) MÁS que su hombrera;
- **cordón–hombrera** (la izquierda);
- **abalorios–suelo:** cuánto baja un abalorio MÁS que el cuerpo del caballero.

Se mide así, en exceso, porque el caballero ya tiene cruces ocultos que nunca se midieron: el pomo se hunde unos 2 cm
en la coraza (incluso en reposo), las hombreras 3,5–5,7 cm en la gola y el cráneo, y en `caer_bocabajo` el cuerpo
entra 7,2 cm en el suelo. Con «≥ 0» a secas, ninguna pieza podría ir en el pecho ni en los hombros.

| Clip | abalorios–armas | charreteras–cabeza | cordón–hombrera | abalorios–suelo |
|---|---|---|---|---|
| `reposo` | 8,5 | -0,1 | 5,9 | 10,8 |
| `caminar` | 6,3 | -0,1 | 5,8 | 8,2 |
| `correr` | 0,5 | 0,0 | 5,8 | 2,4 |
| `caminar_atras` | 7,9 | -0,1 | 5,9 | 10,0 |
| `paso_der` | 5,9 | -1,1 | 5,8 | 6,5 |
| `paso_izq` | 7,7 | -0,2 | 5,8 | 6,5 |
| `saltar` | 4,0 | -2,3 | 5,2 | 6,2 |
| `atacar_1_estocada` | 4,8 | -0,9 | 5,6 | 6,0 |
| `atacar_2_tajo_izq_der` | 0,8 | -0,3 | 5,6 | 6,6 |
| `atacar_3_tajo_der_izq` | **-1,0** (pomo–banda) | -0,8 | 5,7 | 6,6 |
| `atacar_4_tajo_izq_der` | **-0,3** (pomo–banda) | -0,5 | 5,6 | 6,6 |
| `atacar_5_golpe_final` | 2,8 | -4,7 | 5,4 | 2,7 |
| `defender` | 3,2 | -1,8 | 5,9 | 6,2 |
| `guardia` | 3,7 | -3,1 | 6,2 | 6,4 |
| `bloquear` | 3,7 | -3,1 | 6,2 | 5,5 |
| `lanzar` | 0,3 | -0,9 | 5,6 | 6,3 |
| `ataque_caida` | 4,0 | -4,4 | 5,5 | 1,0 |
| `rodar` | **-1,1** (fleco–escudo) | -0,2 | 5,9 | 2,2 |
| `recibir_dano` | 6,3 | -2,8 | 5,4 | 10,8 |
| `caer_bocabajo` | **-0,3** (borla–escudo) | -4,9 | 5,6 | 1,7 |

(cm.) Lo que queda negativo:
- **Charreteras–cabeza** (hasta −4,9 cm): al subir el brazo, la charretera, que va encima de la hombrera, entra bajo el
  yelmo más que la hombrera redonda. Queda dentro del casco (no asoma por ningún lado); en las vistas no se nota.
- **Roces con las armas de 0,3–1,1 cm** en un fotograma de cada clip: el pomo con el tramo derecho de la banda
  (`atacar_3`, `atacar_4`), un fleco de la charretera izquierda con el borde del escudo en la voltereta y una borla
  con el escudo en la caída. **Álvaro los acepta (2026-12-08)**, igual que las charreteras bajo el yelmo.

## Pendiente


- IA, diálogo o combate del capitán: otra tarea. Clips propios (saludo, firmes): otra tarea.
- Flecos, borlas y cordón con muelles, si se ven de plástico (v1.1).
