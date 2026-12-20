# Progreso — t3-atmosfera

## Pasos
- [x] 1. Datos: `MapaCamaraAtmosfera` + unitaria `prueba_mapa_camara_atmosfera` (validada rompiendo losa, raíz y brasero con sombra)
- [x] 2. Piedra: `DecoradoCamara._monumental()` (muros, contrafuertes, 5 grabados, media columna, pila, círculo); misma colisión; `_pretil()` aislado
- [x] 3. Luz: `AtmosferaCamara` (haz de luna con sombra, braseros, antorcha, pila y resplandor de la escalinata)
- [x] 4. Paso del tiempo: `VegetacionCamara` (sobre la base nueva `Vegetacion`, sacada de `VegetacionRuinas`)
- [x] 5. Partículas y sonido; pila apagada con su llama; `BraserosCamara.bajar()` al caer el jefe
- [x] 6. Medir (tutorial_rendimiento, ampliado con la cámara de la llama y `--solo_t3`)
- [x] 7. Fotos (primera tanda) en `arte/previews/tutorial_03/`
- [x] 8. Actualizar el conocimiento
- [x] 10. Ampliación (petición de Álvaro tras ver las fotos): pasillo y escalinata vestidos (piedra del kit en el tramo llano, raíces, hiedra, musgo, sillares, polvo, chispas, luciérnagas, GoteoPasillo mudo). t3_atmosfera 45/0; fps ≥ 109 en la medida aislada.
- [x] 9. `pruebas.bat cambios` en verde (0 fallos, 973 s)

## Archivos nuevos
- `juego/scripts/escenario/mapa_camara_atmosfera.gd`, `atmosfera_camara.gd`, `vegetacion.gd`, `vegetacion_camara.gd`
- `juego/pruebas/unitarias/prueba_mapa_camara_atmosfera.gd`, `juego/pruebas/guiones/t3_atmosfera.gd`

## Conocimiento
- Fichas leídas: acabado_visual, escenario_tramos, escenario_objetos, escenario_niveles, sonido (ver SPEC).
- Fichas actualizadas: escenario_tramos, pruebas (estructura); acabado_visual, sonido, mundo_continuo, tutorial, INDICE (mecánicas); estructura/INDICE; juego/pruebas/LEEME.md; docs/niveles/tutorial_03_audio.md y §6 del prompt

## Decisiones técnicas tomadas al implementar
- Proyecto importado en el worktree con `--import` (exit 0); cada `class_name` nuevo pide otro `--import` para que la caché de clases lo conozca.
- **No se toca `combate_mago_negro.gd`** (la tarea paralela `t3-derrota-sombrero` reescribe `_al_derrotar`). La pila sigue a la visibilidad de `LlamaPila` (que ya gestiona el combate) y la derrota se engancha desde `AtmosferaCamara.vincular()` a la señal `mago.derrotado`.
- `AtmosferaCamara` crea `LlamaPila`, `LuzPila` y `LuzBrasero1…4`/`LuzAntorcha` (antes los creaba `DecoradoCamara._fuegos()`, que ahora solo pone el mástil de la antorcha). Se añade antes del combate en `TramoCamara._ready`.
- Sin niebla local nueva: `AtmosferaRuinas` ya deja la volumétrica en 0,006 a la altura de la cámara (≥ 8,5 m).
- `VegetacionRuinas` y `VegetacionCamara` extienden `Vegetacion` (tubo, mata, multimesh, materiales, mallas).
- **Lección (fuga al cerrar):** `VegetacionCamara` tipaba `get_parent() as TramoCamara` mientras `TramoCamara` la crea: ciclo entre scripts → 126 objetos fugados. Se tipa contra la base `Tramo`.
- Los grabados de G1/G2 de la muestra caen 0,2 m distintos de los del JSON; los datos de hiedra y la prueba usan la unión.
- **Rendimiento:** la primera medida completa dio 54 fps en el umbral y 48 en la sala (con el brasero P3 con sombra); sin esa sombra, todo ≥ 60 fps (fase 1: 66; sala: 70; umbral: 82). Es el primer recorte del SPEC (el segundo, niebla y partículas, no hizo falta); la luna conserva su sombra.
- `BraserosCamara.bajar(s, fracción)` + `bajo`; `reiniciar()` lo deshace.

## Problemas abiertos
- Pretiles (1 m, sur y este) y muros del pasillo siguen en caja: pieza `kit-drazgo-pretil` pendiente (decisión de Álvaro).

## Última sesión
2026-12-20 — pasos 1–5 y primera tanda de fotos hechos; `t3_atmosfera` (44 bien) y `t2_atmosfera` en verde. Falta medir fps, fichas y `pruebas.bat cambios`.
