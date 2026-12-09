# Ficha: el alto sacerdote (v1)

Pontífice del reino, de sotana rojo oscuro, con la cara medio tapada por una tiara de tres coronas. Personaje de
paseo (sin combate). Tarea: `juego/tasks/sacerdote-curandero-oscuro/SPEC.md`.

- Modelo: `arte/personajes/sacerdote/sacerdote_v1.py` (mismo muñeco que el caballero; raíz `Sacerdote`). Vistas:
  `blender --background --python arte/personajes/sacerdote/sacerdote_v1.py` → `arte/previews/sacerdote/`
  (`sacerdote_frente|juego|cara|espalda.png`, `hoja_clips.png`; en el juego, `juego/06_corte.png`).
- Animado: `blender --background --python arte/personajes/caballero/animaciones_v3.py -- personaje sacerdote` →
  `arte/exportados/sacerdote/sacerdote_v1_animado.glb` con `reposo`, `caminar` y `correr`; copiado a
  `juego/arte/sacerdote/` (con `import_script/path`).
- Holguras: `blender --background --python arte/personajes/caballero/comprobar_choques.py -- personaje sacerdote
  reposo caminar correr`.
- En el juego: `juego/escenas/sacerdote.tscn` (`Deambulante`, escala 1,10, cilindro de 1,05 × 0,26 m, capa
  `NEUTRALES`), nodo `Corte/Sacerdote` de `demo.tscn` en la sala del trono (7, 0, 4,6), `radio_paseo` 1,5 m.

## Diseño

| Pieza | Cómo es |
|---|---|
| Sotana | Faldón hasta el suelo (`kit.faldon`, 16 cadenas de 3 huesos) en rojo vino oscuro, con botones dorados y faja granate con caídas. |
| Estola | Dos franjas doradas en el propio faldón (misma piel: se mueven con la tela), con un rombo del reino abajo; arriba, rígida sobre el pecho. |
| Esclavina | Capelina roja, un punto más viva que la sotana, sobre los hombros, con ribete de oro (radio 25,8 cm en el borde: más ancha, la vara del báculo la atravesaba). El hombro es una esfera pequeña debajo. |
| Rombo del reino | Cadena y colgante de oro con gema en el pecho (emblema propio, no religioso de nuestro mundo). |
| Mangas | `kit.manga` con puño dorado; la izquierda (la del báculo), casi recta (boca de 6,2 cm; la derecha, acampanada, 8,8 cm); guantes marfil; anillo con gema en la mano derecha. |
| Tiara | Cono alto de terciopelo granate con tres coronas de oro gruesas que sobresalen en escalones (10, 8 y 6 florones; gemas rojas y perlas alternas) y un orbe con el rombo del reino arriba. Calada hasta las cejas (borde a z = 0,224 del pivote de la cabeza). La v1 era una colmena de marfil con aros finos y parecía una cáscara de huevo. |
| Cara | Rostro estándar **sin la pincelada de la barbilla** (`kit.rostro(..., barbilla=False)`): con la frente tapada, era lo único que quedaba y se leía como una boca de pasmado. Solo se insinúa la nariz. |
| Báculo | En la mano izquierda: vara de oro con tres nudos; arriba, orbe y el rombo del reino calado con una gema roja (pivote `baston`, hijo de `mano_L`; `animaciones_v3` lo orienta casi vertical en el marco del torso con `MEDIDAS["bast_reposo"]`). La vara pasa 7,8 cm por fuera del centro de la mano (por fuera de la manga y de la esclavina) y no llega al suelo: lo lleva, no se apoya. Es lo que lo hace reconocible a la distancia de la cámara. |
| Ínfulas | Dos cintas rojas con flecos de oro que bajan por la nuca y se apoyan en la esclavina hasta su borde; muelles propios (`rig_infulas`, 2 cadenas de 3 huesos). |

## Medidas

- 7.482 triángulos: por encima del objetivo de 7.000 y justo dentro del tope de 7.500 (coronas, florones y báculo). No queda margen para añadir nada sin quitar algo.
- Holguras (cm; reposo / caminar / correr): manos y báculo–cabeza/tronco 0,4 / 0,4 / 0,4; tela–piernas 5,3 / 5,2 / 4,0;
  mangas–manos y báculo 1,1 / 1,1 / 0,2.
- Paleta: `docs/biblia_arte.md`, «Paleta de la corte».

## En el juego: muñeco de madera (tarea `juguetes`)

- La cara y el cuello son de **cedro** barnizado (rojizo); las sombras, el mismo cedro ×0,7. Colores:
  `docs/biblia_arte.md`, «Maderas».
