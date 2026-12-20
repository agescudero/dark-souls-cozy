# Progreso — fijar-blancos

## Pasos
- [x] 1. Capas.CRISTALES, Golpe.TIPO_BOLA, grupo fijables y se_puede_fijar() en Enemigo — archivos: capas.gd, project.godot, golpe.gd, enemigo.gd
- [x] 2. Refactor del contrato: Fijador (Node3D, a_tiro por grupo, marcar_fijado, altura_marca), Jugador.fijado, BolaFuego._objetivo — pruebas: guiones existentes
- [x] 3. CristalDrazgo (escena y script), sonidos `cristal_zumbido`/`cristal_rompe`, Efectos.chispas_cobalto
- [x] 4. Escena de muestra, ruta de Arranque y guion `fijar_cristal` (31 comprobaciones) — validado rompiendo: sin grupo fijables, HERIDO a la espada, sin parpadear, sin CRISTALES en GOLPEABLES
- [x] 5. Conocimiento (fichas) y cobertura.txt
- [x] 6. Verificación final: `pruebas.bat cambios` en verde salvo dos guiones que cayeron con la carga y pasan solos (`t2_foso_cinematica`, cierre -1073741819 del renderizado ficticio; `tutorial_combate1`); capturas en `recursos/`

## Conocimiento
- Fichas leídas: camara_y_fijado, proyectiles, combate_ataque, jugador, combate, escenario_objetos, nucleo, pruebas, escenas.
- Fichas actualizadas o creadas: mecanicas/cristal_drazgo (nueva, en el índice), camara_y_fijado, proyectiles, combate_ataque, sonido; estructura/jugador, combate, escenario_objetos, escenas, nucleo, pruebas.

## Decisiones técnicas tomadas al implementar
- La espada recibe `Golpe.BLOQUEADO` (reusa `_rebotar`), no un `&"rebote"` nuevo.
- Capa nueva `Capas.CRISTALES` (128).
- El «parpadeo» sin fijar lo dispara `BolaFuego` con un método opcional del contrato, `eco_explosion()`, a los fijables a ≤ 6 m que no ha alcanzado (el SPEC decía que `parpadear()` lo usaba «la explosión que no llega» sin decir cómo).
- `Fijador.objetivo` tiene getter que devuelve null si el nodo se ha borrado y setter que llama a `marcar_fijado`; sin eso, un cristal liberado dejaba la cámara y el jugador con una referencia muerta (17.000 errores).
- **Hallazgo de diseño:** pegado al plinto (< ~0,9 m de su cara) la bola nace dentro del plinto o choca con él y su explosión no llega al cristal alto, así que la afirmación de §⑧ «desde cualquier punto de la sala» no se cumple en ese anillo. La muestra lo resuelve con un muro invisible de capa LIMITES (la bola lo atraviesa) a 0,9 m; el nivel del tutorial 04 (F6) debe poner lo mismo.
- Columna de la muestra: bajo el cristal (centrada), como en §3 del prompt.
- Esqueleto opcional de la muestra: no se añadió.

## Problemas abiertos
- Falta que Álvaro valide el aspecto jugando (CA9).

## Última sesión
2026-12-20 — guion verde y validado; falta `pruebas.bat cambios` y la captura.
