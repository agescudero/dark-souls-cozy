# Ficha: los Rumes (v1)

Raza de humanoides antiguos que viven bajo tierra: mitad elfo (altos, orejas largas, ropa suave y bordada, magia de la
naturaleza), mitad enano (anchos, manazas, barba, nariz gruesa). Son muñecos de madera, como todos. La estatua de la diosa
es obra suya: por eso llevan bordada su llama. Tarea: `juego/tasks/diseno-rumes/SPEC.md`.

- **Molde:** `arte/personajes/rume/rume_v1.py`. Un Rume nuevo es una entrada en `VARIANTES` (medidas, colores, peinado,
  barba, ropa) y, si hace falta, una función por pieza nueva. Hoy: `anciano`, `mujer` y `artesano`.
- **Vistas:** `blender --background --python arte/personajes/rume/rume_v1.py [-- anciano | trio | comparativa]` →
  `arte/previews/rume/`. En el juego: `arte/previews/rume/juego/` (guion `poblado_rume --capturas`).
- **Animados:** `animaciones_v3.py -- personaje rume_<variante>` → `arte/exportados/rume_<variante>/`, copiados a
  `juego/arte/rume/` (con `import_script/path`).
- **En el juego:** nodo `Rumes` de `demo.tscn`, en su poblado (zona `poblado_rume`; `PobladoRume`, tarea `poblado-rume`).

## Diseño

| Pieza | Cómo es |
|---|---|
| Proporción | Cabeza al 35-36 % de la altura (el artesano, 43 % contando el moño), torso largo, hombros anchos |
| Cara | Rostro estándar sin ojos, boca ni pincelada de barbilla, con nariz gruesa tallada (propia de la raza) |
| Orejas | Largas y picudas, hacia fuera, atrás y arriba; aro de cobre en la derecha |
| Manos | Manazas de madera con cuatro dedos gruesos |
| Ropa | Tela suave de trama fina (hilos a 8 mm), sin remiendos; ribetes y raíces bordadas en cobre |
| La llama | La de la diosa, en hilo crema **sin brillo** (el blanco que brilla es solo de la esperanza) |
| Setas | Brillan en verde azulado, crecidas en el propio personaje; solo el material, sin luces |

- **Anciano:** algo encorvado, coronilla despejada con diadema, barba hasta la cintura con dos anillos, sobretúnica, estola y
  un cayado de raíz más alto que él, con setas.
- **Mujer:** sin barba; dos trenzas enormes hasta la cintura, vestido con paño central, capelina, faja con lazo y cesta de setas.
- **Artesano:** el más bajo y ancho; barba cuadrada, moño con punzón, mangas remangadas, delantal de cuero y maza a la espalda.

## Medidas

| | Anciano | Mujer | Artesano |
|---|---|---|---|
| Altura (sin cayado) | 1,34 m | 1,34 m | 1,24 m |
| Triángulos (común: 10.200–12.000) | 11.102 | 11.256 | 11.514 |
| Madera | olivo viejo | olivo | tejo |
| Cápsula (alto × radio) | 1,3 × 0,30 m | 1,28 × 0,30 m | 1,18 × 0,30 m |

Tarea `mejora-modelos-comunes`: `DETALLE = 3.0` (wrapper `construir` → `_construir`), raíces en las botas, hojas de musgo y liquen en el hombro y la cintura, collar tejido y cuentas en el bajo (mujer y artesano). `rume_v1.py -- contar [detalle]` imprime los tres. Las caras que nunca se ven siguen borradas (`_borrar_tapado`, `_sin_reverso`, `_placa`).
Holguras: `comprobar_choques.py -- personaje rume_<variante> <clips>` (`medir_rume()`), todas ≥ 0; las más justas, 3 mm
(falda-botas al correr, barba-ropa al saludar). Paleta y maderas: `docs/biblia_arte.md`.

## Clips (`arte/personajes/rume/clips_rume.py`, 24 fps)

| Clip | Fotogramas | Bucle | Quién |
|---|---|---|---|
| `reposo` | 48 | sí | los tres, cada uno el suyo |
| `caminar` / `correr` | 24 / 16 | sí | anciano (0,5 y 1,07 m por ciclo: `Deambulante.zancadas`) |
| `saludar` | 40 | no | anciano: mano delante del pecho, junto a la barba, e inclinación |
| `hablar` | 72 | sí | anciano: gesticula con la izquierda abierta |
| `magia` | 60 | no | anciano: levanta el cayado y golpea el suelo en el **fotograma 18** (`F_GOLPE_MAGIA`), que es donde irán los brotes y la luz cuando haya efecto |

- Los tres gestos empiezan y acaban en la pose del fotograma 1 de `reposo`.
- El cayado se anima por la **contera** (`CONTERA`): se dice por dónde va la punta y la vara se orienta de ahí al puño,
  deslizándose dentro de él. Así se clava en el suelo de verdad.
