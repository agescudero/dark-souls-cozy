# Progreso — sacerdote-curandero-oscuro

## Pasos
- [x] 1. Kit de tela — archivos: `arte/kit/kit.py` (nuevas `cabellera`, `tiras_pelo`, `pesos_banda`, `faldon`, `manga`,
  `capa_larga`, sacadas tal cual de `realeza_v1.py` y parametrizadas: `M["cara_s"]`, `cadenas`),
  `arte/personajes/realeza/realeza_v1.py` (las llama del kit), `arte/kit/huella.py` (nuevo) — pruebas: huella de las 4
  variantes antes y después, idéntica (ver abajo); validada rompiendo (pliegues del manto 12 → 13: cambia el hash).
- [x] 2. Sacerdote — archivos: `arte/personajes/sacerdote/sacerdote_v1.py`, `arte/exportados/sacerdote/`,
  `juego/arte/sacerdote/` (+ `.import` con `importar_personaje.gd`), `juego/escenas/sacerdote.tscn`, nodo
  `Corte/Sacerdote` en `demo.tscn` (7, 0, 4,6; `radio_paseo` 1,5), `juego/pruebas/guiones/trono.gd` (función `_corte`,
  constante `CORTE`; foto `corte`) — pruebas: guion `trono` en verde; validado rompiendo la escala (1,0) y la capa
  (quitando `collision_layer = Capas.NEUTRALES` de `Deambulante._ready`). La comprobación de clips no se ha validado
  rompiendo todavía.
  - Triángulos: 6.408. Holguras (cm), todas ≥ 0: manos–cabeza/tronco 0,4 / 0,4 / 0,7; tela–piernas 5,3 / 5,2 / 4,0;
    mangas–manos 2,5 / 1,3 / 0,3 (reposo / caminar / correr).
  - Vistas: `arte/previews/sacerdote/` (`sacerdote_frente|juego|cara|espalda.png`, `hoja_clips.png`,
    `juego/06_corte.png`).
- [x] 3. Curandero — archivos: `arte/personajes/curandero/curandero_v1.py`, `arte/exportados/curandero/`,
  `juego/arte/curandero/` (+ `.import`), `juego/escenas/curandero.tscn` (escala 1,00, cilindro 0,95 × 0,30 m), nodo
  `Corte/Curandero` en (10,2, 0, 4,6), `&"Curandero": 1.00` en `CORTE` de `trono.gd` (visto fallar antes de crear la
  escena) — pruebas: guion `trono` en verde.
  - Triángulos: 6.736. Para bajar de 8.136: barriga 9×7, 16 tiras de barba, 13 de herradura, hombros 8×6 (bajo la
    capa) y 4 tallos por ramillete. Barba con `arco` (110, 118, 126, 134): nace en las mejillas, no a la altura de
    los ojos.
  - Holguras (cm), todas ≥ 0: manos–cabeza/tronco 0,1 / 0,1 / 0,2 (mano izquierda–cinturón); tela–piernas
    6,0 / 6,0 / 4,9; mangas–manos 2,9 / 2,8 / 2,1. Zurrón, frascos y barba cuentan como «tronco» (la barba, en su
    forma de reposo: `arbol_mundo` no deforma).
- [x] 4. Hechicero oscuro — archivos: `arte/personajes/hechicero_oscuro/hechicero_oscuro_v1.py`, `arte/exportados/
  hechicero_oscuro/`, `juego/arte/hechicero_oscuro/` (+ `.import`), `juego/scripts/personajes/luz_llama.gd`
  (`LuzLlama`), `juego/escenas/hechicero_oscuro.tscn`, nodo `Corte/HechiceroOscuro` en (8,6, 0, 15);
  `importar_personaje.gd` (materiales `*_vacio` sin luz); `animaciones_v3.py` (`MEDIDAS["bast_reposo"]`);
  `comprobar_choques.py` (bastón–capucha, bastón–suelo, túnica–suelo; mangas–manos también sin piernas).
  Pruebas: `trono` (luz pegada a la llama, parpadeo, quieta en pausa, hueco sin luz; cada una vista fallar) y
  `prueba_escenario.modelos_con_acabado` acepta `*_vacio` solo si está sin luz (vista fallar).
  - 6.848 triángulos. Holguras en `docs/hechicero_oscuro.md`, todas ≥ 0.
  - Para que el puño no rozara la túnica, hombros a ±0,17 m; para que el bajo no tocara el suelo al correr (el clip
    baja el cuerpo ~5 cm), bajo a −0,20 del torso.
- [x] 5. Cierre: fichas `docs/sacerdote.md`, `docs/curandero.md`, `docs/hechicero_oscuro.md`; «Paleta de la corte»
  en `docs/biblia_arte.md`; `juego/README.md`; `CLAUDE.md`; tabla de `juego/pruebas/LEEME.md`; batería completa en
  verde (103 s). CA marcados en el SPEC; CA2–CA5 quedan para Álvaro.

## Decisiones técnicas tomadas al implementar
- Herramienta `arte/kit/huella.py`: hash de vértices en el mundo, pesos de piel, huesos, nº de caras y materiales (con
  su color). No hashea el orden de índices de las caras: el de las esferas de Blender cambia de una ejecución a otra
  aunque los vértices salgan idénticos (comprobado). Por lo mismo, los `.glb` no salen idénticos en bytes. Se
  comparan por contenido: vértices ordenados y curvas de animación. Esa comparación es un script temporal; si hace
  falta otra vez, rehacerlo.
- Huella de la realeza (antes = después de los pasos 1–3):
  `rey 84 e60aa745c84d5a45`, `rey_oscuro 139 c44e67d1da917fae`, `reina 90 052414d186d16563`,
  `reina_oscura 90 bcf4e6a97d1c6e96`. La animación de la reina, idéntica tras generalizar `animaciones_v3.py`
  (4.771 curvas comparadas). Las holguras del rey coinciden con `docs/realeza.md`.
- `animaciones_v3.py`:
  - `REALEZA`/`REALEZA_SI` pasan a `TELA`/`TELA_SI` (realeza + `CORTE`);
  - los scripts de la corte dan `pivotes()`, `medidas()`, `construir()`, `CLIPS` y `MUELLES` (cadenas propias:
    `pref`, `rigidez`, `amort`, `grav`, `arrastre` y `colision` por nombre);
  - `MEDIDAS["tronco_perfil"]`: radio del tronco por alturas (esclavinas, barrigas);
  - variable de entorno `ESCALA` para el zoom del render.
- `kit.faldon` admite `franjas` (bandas con la misma piel; la estola) y devuelve `(malla, rig)`; `kit.faldon_peso()`.
  `kit.tiras_pelo` admite `arco`, `frente` (barba), `rig`, `pref` y `grosor`. `kit.capa_larga` admite `z_bajo`, `alto`,
  `radio` y `abre`.
- Sacerdote:
  - tiara con el borde a z = 0,224 de la cabeza: tapa las cejas y deja ver la nariz y la barbilla;
  - el hombro, una esfera pequeña bajo la esclavina (una grande asomaba como una bola);
  - ínfulas rectas por la nuca y apoyadas en la esclavina hasta su borde (siguiendo el elipsoide se metían bajo la
    cabeza y la colisión las sacaba de lado);
  - la nuca se ve calva por detrás, bajo la tiara: lo valida Álvaro.
- Las rutas que se pasan a Godot desde Git Bash tienen que ir en formato `C:/...`. `pruebas.bat` no se puede lanzar
  con `cmd //c` desde Git Bash: se llama directamente a `herramientas/godot/Godot_v4.7.2-stable_win64_console.exe
  --headless --path juego -s res://pruebas/ejecutar.gd -- <guion>`.

## Revisión de Álvaro (2026-12-08)
- Hechicero oscuro y curandero: aprobados (CA3, CA4).
- Sacerdote: no le gustó: no se sabía qué era, la tiara parecía una cáscara de huevo, la «boca» daba cara de pasmado y
  el rojo no era oscuro. Cambios:
  - tiara de terciopelo granate, cónica, con tres coronas gruesas en escalones;
  - `kit.rostro(barbilla=False)`: sin la pincelada de la barbilla, que era la «boca»;
  - rojos vino oscuros; la esclavina y las ínfulas dejan el marfil.

  Probé una franja de sombra bajo el borde de la tiara: parecía un antifaz y la quité. 7.084 triángulos; holguras
  iguales a las de antes. Guion `trono` en verde.
- Báculo (propuesta mía, aceptada): vara de oro con el rombo del reino en la mano izquierda. Para que nada lo
  atraviese:
  - `animaciones_v3` orienta el bastón respecto a su mano (`BASTON.parent`), no siempre la derecha;
  - manga izquierda casi recta; esclavina algo más estrecha (borde a 25,8 cm);
  - vara a 7,8 cm de la mano.

  El roce de la manga derecha con su puño (tres intentos) venía de estrecharla sin necesidad: se le devolvió la
  campana. 7.482 triángulos (tope 7.500). Pendiente: que Álvaro lo vuelva a ver.

## Problemas abiertos
- Ninguno técnico. Para reimportar un `.glb` sin cambiar su contenido (p. ej. al tocar el importador) hay que borrar su
  `.scn` y su `.md5` de `juego/.godot/imported/`: tocar el archivo no basta.
- Mientras tanto, otra sesión trabaja en el tutorial: en una pasada, `tutorial_recorrido.gd` no compilaba (a medio
  editar por ella); en la batería completa posterior, todo verde.

## Última sesión
2026-12-08 — tarea terminada; SPEC en `implementada`. Siguiente: `/game-commit sacerdote-curandero-oscuro`, y después
`/game-implement mago-v2`.
