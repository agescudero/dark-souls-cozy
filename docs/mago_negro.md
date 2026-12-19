# Ficha: el mago negro (v2, minijefe recurrente)

Hechicero de sombrero enorme y cara de madera negra con dos ojos de brasa (Orko, black mage): travieso y siniestro. Anda
como un NPC más (escenarios, cinemáticas) y flota cuando pelea. Sustituye como diseño a la v1 (`docs/mago_enemigo.md`).
**Estado:** ya está en el juego como jefe suelto en una escena de muestra (`MagoNegro`, `muestra_mago_negro.tscn`; ver `ia/conocimiento/mecanicas/jefe_mago_negro.md`). El combate completo en la cámara de la llama es otra tarea. El porqué: `juego/tasks/diseno-mago-negro/SPEC.md`.

- Modelo: `arte/personajes/mago_negro/mago_negro_v1.py` (raíz `MagoNegro`, mallas `negro_*`). Vistas:
  `blender --background --python arte/personajes/mago_negro/mago_negro_v1.py` (`-- comparativa`: junto a los otros magos).
- Clips: `arte/personajes/mago_negro/clips_mago_negro.py`. Exportar: `animaciones_v3.py -- personaje mago_negro` →
  `arte/exportados/mago_negro/` (`mago_negro_v1_animado.glb` y `sombrero_caido_v1.glb`), copiados a `juego/arte/mago_negro/`.
- Vistas previas: `arte/previews/mago_negro/`. **Las de Blender no llevan veta ni trama:** para juzgar los materiales,
  `en_el_motor.png`, las hojas `hoja_*.png` y los `clips_*.gif`, sacados en Godot.

## Diseño

| Pieza | Cómo es |
|---|---|
| Cara | Bola de **ébano barnizado** con veta (los personajes son juguetes) y dos ojos de brasa rasgados. Sin boca. |
| Sombrero | Enorme, de ala ancha y punta vencida; ala y copa con muelles. Dos remiendos granates cosidos y un mordisco en el ala, delante a su izquierda. |
| Ropa | Túnica carbón de jirones con forro granate, bufanda granate con caídas, cinturón. **Trama basta** (arpillera). |
| Manos | Negras, con uñas de hueso para que se distingan de la túnica. |
| Bastón | Propio: madera retorcida con garras y una brasa dentro. |
| Detalles | Farolillo con esperanza robada (única luz blanca), amuletos de hueso en ala y cinturón, grimorio con correas. |

## Medidas

- Tamaño del caballero (mismos pivotes); gana 20 cm de altura al flotar. 15.816 triángulos (jefe: 15.300–18.000; tarea `mejora-modelos-comunes`: `DETALLE = 3.0`, runas de latón en la túnica, collar de huesecillos, engarces en el bastón, suelo del faldón `suelo_faldon` 0,065).
- Andando se ven las piernas; en vuelo, sus pivotes bajan a escala 0,05. Va todo en los clips: el juego no oculta nada.
- Holguras (`comprobar_choques.py -- personaje mago_negro <clips>`): todas ≥ 0 en los 16 clips. Las más justas: túnica–suelo
  0,0 cm (`posarse`), bastón–suelo 0,3 (`posarse`), tela–piernas 0,4 (`correr`), sombrero–suelo 0,4 (`derrota`),
  bastón–grimorio 0,5 (`derrota`), bastón–ala 0,6 (`caminar`), mano–bufanda 0,7 (`lanzar`).
- Visto a 45° desde la cámara del juego se ven los dos ojos, pero del más lejano solo un filo.

## Clips (24 fps, en el sitio)

| Clip | Fotogramas | Bucle |
|---|---|---|
| `reposo`, `caminar`, `correr` | 48, 24, 16 | sí |
| `reir` | 36 | no |
| `elevarse` (acaba en `flotar`), `posarse` (acaba en `reposo`) | 30, 24 | no |
| `flotar`, `flotar_avanzar`, `flotar_atras`, `flotar_der`, `flotar_izq` | 48, 24, 24, 24, 24 | sí |
| `lanzar`, `conjuro_grande`, `recibir_dano` (acaban en `flotar`) | 28, 60, 18 | no |
| `aturdido` | 48 | sí |
| `derrota` | 84 | no |

## La derrota

Cuatro impactos lo sacuden, suelta el bastón y el sombrero se traga el cuerpo y el bastón mientras giran; queda solo en
el aire, cae, rebota y se vence de lado. `sombrero_caido_v1.glb` es ese último fotograma como modelo rígido (mismo sitio
y giro): los restos con los que se interactúa.

## Para la tarea de la pelea

| Clip | Fotograma | Qué disparar |
|---|---|---|
| `lanzar` | 12 | Bola de fuego desde la mano izquierda |
| `conjuro_grande` | 16–34 / 36 | Carga en la brasa del bastón / suelta |
| `derrota` | 6, 14, 22, 32 | Rayo y explosión sobre el cuerpo |
| `derrota` | 54 | Última explosión: tapa que el cuerpo ya no está |
| `derrota` | 66 | Golpe del sombrero en el suelo |
| `derrota` | 84 | Cambiar por `sombrero_caido_v1.glb`, interactuable |

- La colisión sube con él al volar (el cuerpo entero está a 2,2 m): en las fases de vuelo no se le alcanza con la espada desde el suelo, solo devolviendo sus bolas (el tajo desde el suelo no llega, comprobado; el ataque en caída está por probar jugando); a ras de suelo (fase 1) sí se le pega.
- Si tras `derrota` se reutiliza el mismo muñeco, llamar a `reset_physics_interpolation()` al cambiar de clip. Godot
  interpola por separado la escala del cuerpo (×0,08) y la del sombrero (×12,5) y, en un salto, este sale gigante.
- Idea sin decidir: al derrotarlo, la esperanza del farolillo vuelve al caballero.
- Paleta: `docs/biblia_arte.md`, «Paleta del mago negro».
