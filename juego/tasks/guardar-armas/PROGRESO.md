# Progreso — guardar-armas

## Pasos
- [x] 1. Zona poblada — `nivel.gd` (`POBLADAS`, `es_poblada()`, `zona_poblada_en()`, grupo `nivel`),
  `nivel_tutorial.gd` (`zona_poblada_en()` → false, grupo `nivel`) — prueba: `prueba_escenario · zonas_pobladas`
  (rota quitando `trono`).
- [x] 2. `EstadoFunda` puro — `scripts/personajes/estado_funda.gd` — prueba: `prueba_funda.gd` (12 casos; cuatro
  roturas validadas: atacar con las armas guardadas que ataca, abajo en el aire, voltereta que no cancela, guardar sin
  armas).
- [x] 3. Modelo — `arte/personajes/caballero/fundas.py` (nuevo: grupo `fundas` bajo `torso` con `funda_espada`,
  `funda_escudo`, `funda_baston` y 15 copias `funda_*`, 720 triángulos que nunca se ven a la vez que los de la mano;
  vistas en `arte/previews/caballero/fundas/`), `animaciones_v3.py` (lo llama al construir el protagonista; `min_z`
  y los renders ignoran `funda_`), `comprobar_choques.py` (el cuerpo no incluye `funda_`), `importar_personaje.gd`
  (oculta `fundas`), `apariencia_jugador.gd` (clasifica las copias; `poner_en_espalda()`; desplaza `fundas` con la
  túnica). `.glb` reexportado, copiado e importado. El capitán no cambia: las fundas solo se añaden al protagonista.
- [x] 4. Mecánica sin clips — `controles.gd` (acción `guardar_armas`: ↓ y cruceta abajo), `funda.gd` (componente
  nuevo), `jugador.gd` (enganches: atacar, defender, fijar, guardia, ataque en caída, `_cambiar`, salto, reaparecer,
  equipar), `estado_funda.gd` (`cancelar()`; sin armas no queda guardado pendiente), `piloto.gd` (`_sacar_armas()`)
  — pruebas: guion nuevo `funda` (38 comprobaciones; roturas validadas: sin guardado automático, la pulsación que
  saca también ataca), `aldea` y `carrera` adaptados. Batería completa en verde.
- [x] 5. Clips `sacar` (8, cambio en el 4) y `guardar` (10, cambio en el 6) en `animaciones_v3.py` (poses
  `BRAZOS_LIBRES`, `MANOS_ESPALDA`, `SALIENDO`; renders con las armas de la espalda o de la mano según el fotograma);
  capa de brazos filtrada en `animador.gd` (`poner_brazos`, `soltar_brazos`); `funda.gd` la sincroniza. Holguras de las
  armas de la mano ≥ 0 y medida nueva de las copias de la espalda en `comprobar_choques.py` (`medir_fundas`); copias
  retrasadas 1,5 cm para no rozar la capa. Guion `funda`: clip de brazos y andar mientras se guardan (41 bien;
  rotura validada: sin clip de brazos).
- [x] 6. Clips `reposo_libre`, `caminar_libre`, `correr_libre`, `esprintar_libre` (`_libre()` en `animaciones_v3.py`: piernas
  de su par, brazos sueltos), capa contenida (`tope_fundas`, `TOPE_CAPA` 0,205, `TOPE_CAPA_MAGO` 0,315), marcha libre
  en `animador.gd` (`libre_obj`, fundido 0,2 s, sync). `comprobar_choques.py` solo mide las armas de la mano cuando se
  ven. Guion `funda`: peso de la marcha libre y fundido (rotura validada).
- [x] 7. Sonidos `guardar_armas` y `sacar_armas` (provisionales; `Sonidos.reproducido` para las pruebas; rotura
  validada), línea de ayuda, hojas y capturas, docs (`caballero.md`, `hechicero.md`, `arquitectura.md`, `README`,
  `LEEME` de pruebas y de audio, `CLAUDE.md`). Batería completa en verde (171 s).

## Decisiones técnicas tomadas al implementar
- `EstadoFunda.pedir()` devuelve `PASA` o `CONSUMIDA`: el jugador solo ataca o alza la guardia si la entrada pasa.
  La guardia tras sacar no necesita estado propio: `_estado_libre` ya la lee cada fotograma del botón mantenido, y
  basta con que `permite_guardia()` sea true en cuanto las armas están fuera.

- Las copias de la espalda se crean solo para el protagonista (en `animaciones_v3.construir`), no en
  `caballero_v3.construir`: así el capitán (que parte del caballero) no cambia y no hace falta su huella.
- No se agrupan las piezas de la espada y del escudo bajo pivotes propios en Blender (el SPEC decía «conviene»):
  `AparienciaJugador` las clasifica por colgar de `mano_R` / `mano_L`, y las copias se hacen igual sin agruparlas.
- La capa granate de la túnica es mucho más ancha (≈ 0,36 m en los riñones) que la roja (≈ 0,23 m): con la túnica,
  todo el grupo `fundas` se desplaza 11,5 cm hacia atrás (`fundas.FUNDAS_TUNICA`, aplicado en
  `AparienciaJugador.FUNDAS_TUNICA`).
- Con los brazos tan cortos, la mano no llega a la empuñadura de la espalda (≈ 0,36 m del hombro): en los clips la
  mano va hacia la cadera y, en el fotograma de cambio, el arma pasa de la espalda a la mano. Es el «truco» de los
  juegos cabezones.
- Aparecer de golpe (moverse > 1,5 m en un paso de física: reaparecer, el piloto, empezar el nivel) cuenta como
  «aparecer»: armas en la mano, o guardadas al instante dentro de una zona poblada.
- La túnica se quita la espada y el escudo (son de la coraza): con la túnica recién puesta no queda nada que guardar
  y la funda vuelve a «fuera»; el bastón que se pone después va a la mano. Entrar en una zona poblada sin armas no
  deja un guardado pendiente.
- En los guiones, pulsar una acción real (`_evento_real`) tiene que durar al menos un paso de física.

## Problemas abiertos
- (ninguno)

## Última sesión
2026-12-10 — todos los pasos hechos; SPEC `implementada`. Pendiente: visto bueno de Álvaro a los clips (CA7) y a la
desviación de CA8.

## Desviación a comentar con Álvaro
- En la voltereta (`rodar`) y al recibir un golpe (`recibir_dano`) con las armas guardadas, las copias de la espalda
  atraviesan el suelo unos fotogramas (hasta 8,5 cm con la coraza y 12,9 cm con la túnica al rodar; 4,5 / 7,7 cm al
  recibir el golpe). Rodar con un escudo a la espalda es imposible sin tocar el suelo. El SPEC solo aceptaba el cruce
  con la capa en esas acciones rápidas.

## Problema abierto: cierre brusco intermitente tras fusionar main (2026-12-10)
- Tras traer de `main` las fases 5 y 6 del tutorial, el guion `zonas` acaba a veces con «Segmentation fault» (código
  -1073741819) **después** de `quit`: las 13 comprobaciones pasan y `Sonidos.salir` completa todos sus pasos; muere en
  el apagado del motor, sin traza.
- Tiradas de 20 de `zonas` (`--headless`):
  | Variante | Fallos |
  |---|---|
  | `main` sin esta tarea | 0 / 20 |
  | rama fusionada | 6 / 20 (y 2 / 15 antes) |
  | sin el sonido de la funda | 6 / 20 |
  | sin zonas pobladas (no se guardan) | 1 / 20 |
  | guardado, pero `libre_obj` siempre 0 | 1 / 20 |
  | `Blend2 libre` con `sync = false` | 2 / 20 |
  | apagar los `AnimationMixer` antes de descargar | 3 / 20 |
- Conclusión provisional: lo dispara terminar la partida con la marcha libre activa (armas guardadas), pero no es una
  propiedad concreta de la mezcla. Parece un fallo del motor en el apagado. No afecta al jugar: ocurre tras `quit`.
  No se ha fusionado en `main` por esto: la batería quedaría intermitente.
- **Resuelto (2026-12-10, segunda sesión).** Con un guion mínimo (≈ 3 s por tirada) se vio que **no era de esta
  tarea**: `main` también caía (5 de 40; y 4 de 40 antes del tutorial). Es un fallo del renderizado ficticio de
  Godot 4.7.2 al apagarse (`--headless`; con ventana 0 de 40, con `--rendering-driver dummy` 3 de 40), que se ve en
  el visor de eventos de Windows en el ejecutable principal, casi siempre en el desplazamiento `0x547f2c`. Lo
  disparan pasar la escena como argumento (≈ 8 %) y tener una segunda copia de la escena: `zonas` instanciaba otra
  demo para leer el punto de inicio (30 %). Arreglos: la batería entra por el menú (0 de 60) y `zonas` lee el inicio
  del `SceneState` (0 de 40). Las variantes de la tabla anterior solo movían la suerte. Detalle en
  `juego/pruebas/LEEME.md`.
