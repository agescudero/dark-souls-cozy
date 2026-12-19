# Ficha: el curandero (v2)

Anciano orondo de barba blanca frondosa, calvo con una herradura de pelo blanco, en pardos y grises oscuros, con
zurrón, frascos y ramilletes de hierbas. Manos libres. Personaje de paseo (sin combate). Tarea:
`juego/tasks/sacerdote-curandero-oscuro/SPEC.md`.

- Modelo: `arte/personajes/curandero/curandero_v2.py` (raíz `Curandero`). Vistas:
  `blender --background --python arte/personajes/curandero/curandero_v2.py` → `arte/previews/curandero/v2/`
  (`curandero_frente|juego|cara|espalda.png`, `hoja_clips.png`; en el juego, `juego/06_corte.png`).
- Animado: `blender --background --python arte/personajes/caballero/animaciones_v3.py -- personaje curandero` →
  `arte/exportados/curandero/curandero_v2_animado.glb` (`reposo`, `caminar`, `correr`), copiado a `juego/arte/curandero/`.
- Holguras: `comprobar_choques.py -- personaje curandero reposo caminar correr`.
- En el juego: `juego/escenas/curandero.tscn` (`Deambulante`, escala 1,00, cilindro de 0,95 × 0,30 m: es ancho),
  nodo `Corte/Curandero` en (10,2, 0, 4,6), `radio_paseo` 1,5 m.

## Diseño

| Pieza | Cómo es |
|---|---|
| Cuerpo | Barriga esférica (9 × 7) que asoma bajo la capa; piernas cortas con botas de cuero. |
| Túnica | Faldón pardo claro hasta media caña, con cinturón y hebilla. |
| Zurrón y frascos | Zurrón de cuero en la cadera izquierda; tres frascos en la derecha con poción que brilla un poco (verde, ámbar, roja). |
| Ramilletes | Tres manojos de 4 tallos de hierba seca colgados del cinturón. |
| Capa | `kit.capa_larga` parda (5 cadenas) que cierra en un cuello envolvente gris: tapa el cuello. |
| Cabeza | Rostro estándar. Calvo; herradura blanca de 13 tiras en punta (`kit.tiras_pelo(mechones=True)`, textura de hebras) que no llega a la coronilla; cejas pobladas y bigote rígidos. |
| Barba | 16 tiras en punta (mechones y hebras como el pelo de los reyes) desde las mejillas (`arco` 110–134°) hasta media barriga, con muelles propios (`rig_barba`). |

## Medidas

- **15.086 triángulos** (realeza: tope 16.000, suelo 13.600; v2 de `mejora-modelos-realeza`, antes 6.736): `DETALLE` 4, túnica con 26 pliegues, cinco frascos, ramilletes de 7 tallos, cuentas en el cinturón, puños de cuero en las mangas. Holguras iguales a la v1 (±0,2 cm).
- Holguras (cm; reposo / caminar / correr): manos–cabeza/tronco 0,1 / 0,1 / 0,2 (mano izquierda–cinturón);
  tela–piernas 6,0 / 6,0 / 4,9; mangas–manos 2,9 / 2,8 / 2,1. La barba, el zurrón y los frascos cuentan como tronco
  (la barba, en reposo: la medida no la deforma).
- Paleta: `docs/biblia_arte.md`, «Paleta de la corte».

## En el juego: muñeco de madera (tarea `juguetes`)

- La cara y las manos son de **haya** barnizada; las sombras, la misma haya ×0,7. Colores: `docs/biblia_arte.md`,
  «Maderas».
