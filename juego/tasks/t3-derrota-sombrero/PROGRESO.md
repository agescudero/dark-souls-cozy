# Progreso — t3-derrota-sombrero

## Pasos
- [x] 1. Textos e indicadores — archivos: `datos/textos.csv`, `scripts/nucleo/estado_juego.gd`, `pruebas/unitarias/prueba_estado_juego.gd` — pruebas: `prueba_estado_juego` (validada rompiendo `reiniciar_partida`)
- [x] 2. Cámara y cámara lenta — `scripts/escenario/derrota_mago.gd` (nuevo), `camara_iso.gd` (`forzar_nivel`/`soltar_nivel`), `combate_mago_negro.gd` (`_al_derrotar` delega) — `t3_derrota`
- [x] 3. Farolillo, llamitas, pila y braseros — `combate_mago_negro.gd` (`llama_a_la_pila`, `farolillo_global`), `mago_negro.gd` (señales `explosion_final`, `efecto_derrota`, `sombrero()`), `braseros_camara.gd` (`reiniciar(segundos)`) — `t3_derrota`
- [x] 4. Sombrero interactuable e inspección — `scripts/escenario/inspeccion_sombrero.gd` (nuevo) — `t3_sombrero`
- [x] 5. Sellos, bloqueo suave y salida — `sello_brasas.gd` (`apagar_al_centro`), `fin_provisional.gd` (`permitido`), `tramo_camara.gd`, `mapa_camara.gd` — `t3_sombrero`
- [x] 6. Recarga según indicadores — `combate_mago_negro.gd` (`_recargar_vencido`), `derrota_mago.gd` (`al_recargar`, `al_morir_caballero`) — `t3_recarga`
- [x] 7. Guiones `t3_derrota`, `t3_sombrero`, `t3_recarga` (+ `_vencer_al_mago` en `piloto_camara.gd`) y filas de `cobertura.txt`. Validados rompiendo a propósito: no anotar `vencido`, no llevar la llama a la pila, no volver la cámara, sin `BrilloUsable`, sin `permitido`, `obtener_y_equipar` en vez de `obtener`, sin apagar la entrada, sin abrir la entrada al morir, sin conceder la túnica al recargar: todos hacen fallar su guion.
- [x] 8. GIF de la derrota — `recursos/derrota.gif` (80 fotogramas, con `--capturas` de `t3_derrota` y un `Gif.java` del scratchpad)
- [x] 9. Actualizar el conocimiento (fichas de mecánica y estructura, `pruebas.md`, `LEEME.md`, prompt del nivel)
- [x] 10. Verificación final — `pruebas.bat cambios` cayó a la batería completa (`piloto_camara.gd` es transversal): todo en verde salvo `tutorial_ruinas` y `tutorial_memorial` (adaptados: apagan el combate del jefe); repetidos junto a los `t3_*` afectados: TODO BIEN, 0 fallos

## Conocimiento
- Fichas leídas: las de la sección «Conocimiento» del SPEC (mecánicas jefe_mago_negro, equipo, objetos_y_oro, curacion_y_esperanza, memorial, camara_y_fijado, mundo_continuo; estructura escenario_tramos, escenario_niveles, nucleo, pruebas).
- Fichas actualizadas o creadas: `jefe_mago_negro`, `equipo`, `objetos_y_oro`, `curacion_y_esperanza`, `memorial`, `camara_y_fijado`, `mundo_continuo`; estructura `escenario_tramos` (archivos nuevos `derrota_mago.gd`, `inspeccion_sombrero.gd`; `FinProvisional`, `SelloBrasas`, `BraserosCamara`), `escenario_niveles` (`CamaraIso`), `nucleo` (`EstadoJuego`), `pruebas`; `juego/pruebas/LEEME.md`; `docs/niveles/tutorial_03_prompt.md` (§⑨ cámara y §11 farolillo decididos).

## Decisiones técnicas tomadas al implementar
- El worktree no tenía `juego/.godot/`: se importó con `--import` (ruta de Godot de la carpeta principal). Tras añadir clases nuevas (`class_name`) hay que reimportar (`--import`) para que Godot las registre.
- No hay Python en este PC: las ediciones y los parches se hacen con `Edit`/`sed`.
- **El «empujón» del bloqueo suave es un paso atrás guionizado** (`DerrotaMago._paso_atras`, 1,2 m con el control quitado ≤ 1,5 s) y no `Personaje.empujar()`: el empuje se suma a la marcha y no devuelve a quien mantiene el stick al norte (medido: retrocedía solo −0,2 m). Sigue siendo «aviso y empujón atrás»; el valor `paso_bloqueo` (1,2 m) sustituye al de 1 m del SPEC.
- **La entrada se abre al morir tras vencer** (`DerrotaMago.al_morir_caballero`) y en la recarga con el jefe vencido: con el sello de entrada ardiendo no se podría volver al sombrero desde el memorial de K (bloqueo definitivo). El SPEC decía «sellos ardiendo» en la recarga: arde solo la salida.
- Braseros a naranja en el fotograma 84 (el SPEC decía 66–84), con fundido de 1 s.
- La llama de la pila vuelve con `CombateMagoNegro.llama_a_la_pila()` (inverso de `llama_al_farolillo`); se emite `llama_encendida` (lo mide el piloto).
- Nuevo `CamaraIso.forzar_nivel()/soltar_nivel()`: impone el zoom `CERCA` en la caída sin tocar el nivel que eligió el jugador.
- La cámara lenta usa `Efectos.camara_lenta` (0,3× durante 0,6 s reales).
- Tras recargar con el jefe vencido, `combate.mago`, `combate.lacayos` y `combate.vuelo` se borran (`_recargar_vencido`).

## Problemas abiertos
- Pendiente: CA15, «lo valida Álvaro jugando». La derrota entera se ve en `recursos/derrota.gif`.

## Última sesión
2026-12-20 — todos los pasos hechos; falta el visto bueno de Álvaro jugando (CA15). Siguiente: `/game-commit t3-derrota-sombrero`.
