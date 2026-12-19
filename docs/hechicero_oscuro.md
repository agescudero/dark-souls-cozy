# Ficha: el hechicero oscuro (v1)

Encapuchado siniestro de túnica azul noche con runas doradas, el rostro en negro absoluto, que flota y lleva un
bastón retorcido con una llama violeta que ilumina lo que tiene cerca. Personaje de paseo (sin combate todavía).
Referencia: `juego/tasks/sacerdote-curandero-oscuro/recursos/hechicero_oscuro_ref.png`. Tarea:
`juego/tasks/sacerdote-curandero-oscuro/SPEC.md`.

- Modelo: `arte/personajes/hechicero_oscuro/hechicero_oscuro_v1.py` (raíz `HechiceroOscuro`). Vistas:
  `blender --background --python arte/personajes/hechicero_oscuro/hechicero_oscuro_v1.py` →
  `arte/previews/hechicero_oscuro/` (`hechicero_oscuro_frente|juego|cara|espalda.png`, `hoja_clips.png`; en el juego,
  `juego/07_hechicero_oscuro.png`).
- Animado: `blender --background --python arte/personajes/caballero/animaciones_v3.py -- personaje hechicero_oscuro`
  → `arte/exportados/hechicero_oscuro/hechicero_oscuro_v1_animado.glb` (`reposo`, `caminar`, `correr`), copiado a
  `juego/arte/hechicero_oscuro/`.
- Holguras: `comprobar_choques.py -- personaje hechicero_oscuro reposo caminar correr` (añade bastón–capucha,
  bastón–suelo y túnica–suelo).
- En el juego: `juego/escenas/hechicero_oscuro.tscn` (`Deambulante`, escala 1,12, cilindro de 1,1 × 0,28 m,
  `prob_correr` 0,1, más el nodo `LuzLlama`), nodo `Corte/HechiceroOscuro` en (8,6, 0, 15), `radio_paseo` 1 m.

## Diseño

| Pieza | Cómo es |
|---|---|
| Flotar | Sin piernas ni pies. `animaciones_v3` hornea la raíz 6 cm por encima del suelo con un vaivén de ±2 cm (un ciclo por clip), sin zancada y con los brazos al 40 %. |
| Túnica | Faldón azul noche hasta ~3 cm del suelo (16 cadenas de 3 huesos, 14 pliegues), con una banda central más clara de filos dorados y 22 estrellitas de cuatro puntas, todo con la misma piel. |
| Runas | Alfabeto propio: cada runa son 2–4 trazos sobre una rejilla de 3 × 3, elegidos de forma fija a partir de su número (sale igual siempre). 9 en la banda del faldón, 2 en el pecho y 12 pequeñas en el ribete de la esclavina. |
| Esclavina | En seis picos (a ±30°, ±90° y ±150°), con ribete dorado y dos emblemas: rombo de oro con un ojo cerrado. |
| Broche | Disco de oro con una gema azul pálido que brilla; debajo, un medallón de estrella. |
| Capucha | Honda, con ribete dorado alrededor del hueco y un adorno en la frente. Dentro, una esfera negra con material `oscuro_vacio`: el importador (`arte/importar_personaje.gd`) importa todo material `*_vacio` sin luz y negro, así que se lee negro desde cualquier ángulo. La punta cae hacia atrás con muelles (`rig_capucha`). |
| Mangas y guantes | Mangas anchas (`kit.manga`, 6 cadenas) con puño dorado; guantes azul oscuro. |
| Bastón | Tres hebras de madera oscura en hélice, ≈ 1,2 veces su altura, colgado del pivote `baston` (casi vertical en reposo: `MEDIDAS["bast_reposo"]`). Arriba, cinco garras de oro abiertas como una flor. |
| Llama | Núcleo pálido y cinco lenguas violetas con muelles (`rig_llama`, «gravedad» negativa: se estiran hacia arriba y ondean al moverse). Cuelga del pivote `llama`. |
| Luz | `LuzLlama` (`juego/scripts/personajes/luz_llama.gd`): `OmniLight3D` violeta `#9B4DFF`, alcance 2,5 m, sin sombras, energía 1,2 ± 0,3 con ruido. Cada fotograma se coloca sobre el nodo `llama` del modelo. En pausa no se procesa y se queda quieta. |

## Medidas

- 11.446 triángulos (común: 10.200–12.000; `DETALLE = 3.0`, borlas y anillos dorados). El bastón se agarra desplazado hacia fuera y adelante (`AGARRE`, `AGARRE_MANO`) para no atravesar la manga.
- Holguras (cm; reposo / caminar / correr): manos–cabeza/tronco 1,0 / 1,0 / 1,3; mangas–manos 3,0 / 1,7 / 1,5;
  bastón–capucha 6,7 / 6,7 / 6,4; bastón–suelo 5,0 / 4,5 / 1,6; túnica–suelo 3,8 / 2,8 / 0,1. En la carrera el clip
  baja el cuerpo ~5 cm y el bajo casi roza: no bajar más la túnica sin subir el vuelo.
- En el juego se ve casi negro con la luz del atardecer: el azul noche (`#141B33`) es muy oscuro a propósito; el oro
  y la llama dibujan la silueta.
- Paleta: `docs/biblia_arte.md`, «Paleta de la corte».
