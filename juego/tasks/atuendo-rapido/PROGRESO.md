# Progreso — atuendo-rapido

## Pasos
- [x] 1. Clases puras (ATUENDOS, RuletaAtuendos, VidaPorEquipo) + unitarias (validadas rompiéndolas)
- [x] 2. equipar() con regla única de vida + dano_oculto (guion equipo ajustado: 2/3 → 3/4)
- [x] 3. Controles: atuendo_*, rueda_* contextual, fijado solo stick; Fijador.rueda, CamaraIso, Jugador._unhandled_input
- [x] 4. CambioAtuendo + Estado.ATUENDO + sonido atuendo_cambio
- [x] 5. IconosEntrada {atuendo}, icono cruceta_lr.svg, chuleta
- [x] 6. Guiones atuendo_rapido (35 ✓) y tutorial_atuendo (6 ✓), cobertura.txt
- [x] 7. Conocimiento actualizado (fichas de mecánicas y estructura, índices, LEEME de pruebas)
- [x] 8. Verificación final hecha (ver Problemas abiertos)

## Decisiones técnicas
- `dano_oculto` se borra dentro de `VidaPorEquipo` cuando vida >= max_antes (no hay que tocar curarse/memorial).
- Pre-brillo (`Efectos.brillo`) en las piezas viejas + `Efectos.destello` en el intercambio (0,12 s).
- `Estado.ATUENDO` cuenta como `en_recuperacion()` (expuesto, como curarse).
- CA8 se prueba con guion propio `tutorial_atuendo`.

## Problemas abiertos
- `esperanza_enemigos` es intermitente (pasó 0 de 8 fallos con la rama completa y falló en otras tandas); memorial, muestra_mago_devolver, trono y t3_recorrido cayeron solo bajo la carga de la batería paralela y pasan sueltos. No se encontró causa propia.
  (probablemente `apagado`, l. ~220) sigue vivo y hiere al caballero al recoger la llamita. Bisección: con las lecturas de entrada nuevas de
  Jugador desactivadas falló 1 de 8 (no concluyente). Sospechosos aún sin descartar: Controles (acciones nuevas), CamaraIso, sonidos.
  Hay que seguir la bisección (8 tiradas por variante, `bash /tmp/loop.sh` equivalente) o ver si el flake ya existía en `main`.
- `t3_recorrido` cayó una vez con el cierre brusco conocido (-1073741819); suelto pasa.
- Falta: marcar criterios de aceptación en el SPEC, estado `implementada`, CA13 lo valida Álvaro jugando. Chuleta más larga que el ancho de pantalla (ya desbordaba).

## Última sesión
2026-12-20 — límite de uso alcanzado en la bisección de `esperanza_enemigos`.
