# Progreso — pulido-tutorial

## Pasos
- [x] 1. Telas: sombreador `lona.gdshader` (trama + costuras + manchas), tiendas y estandarte — archivos: `arte/shaders/lona.gdshader`, `scripts/escenario/decorado_tutorial.gd` — pruebas: `tutorial_decorado` (`_telas`, fotos con `--capturas`)
- [x] 2. Aviso «Fija al enemigo con {fijar}» en secuencia con «Atacar» — `iconos_entrada.gd`, `ui/iconos/xbox/r3.svg`, `generar_iconos.gd`, `estado_juego.gd` (`fijar_visto`), `tutorial_combate.gd`, `interfaz.gd`, `textos.csv` — pruebas: `prueba_iconos`, `prueba_estado_juego`, `tutorial_combate1`
- [x] 3. Aviso del parry estable — `secuencia_ruinas.gd` — pruebas: `tutorial_ruinas`
- [x] 4. Plaza: cerco desde las tres salidas — `esqueleto.gd` (`ACORRALAR`), `mapa_ruinas.gd` (`PLAZA_SALIDAS`), `tramo_ruinas_combates.gd` — pruebas: `prueba_mapa_ruinas`, `t2_emboscada`, `t2_muerte_plaza`
- [x] 5. Mago herido flotando — `mago_negro.gd` (`_encajar`) — pruebas: `muestra_mago_vuelo`
- [x] 6. (Añadido de Álvaro) mensaje «Siempre queda un rayo de esperanza» al revivir en un memorial — `estado_juego.gd` (`checkpoint_es_memorial`), `memorial.gd`, `jugador.gd`, `textos.csv` — pruebas: `prueba_estado_juego`, `memorial`
- [x] 7. Conocimiento actualizado — fichas de mecánicas y estructura, `LEEME.md`
- [x] 8. Verificación final: `pruebas.bat cambios` (completa) en verde salvo `tutorial_combate1`, que el aviso de fijar volvió frágil (el esqueleto atacaba durante la espera); corregido apagando `ataca` en ese tramo y repasado en verde (43 bien)

## Conocimiento
- Fichas leídas: vida_muerte_reaparicion, memorial, curacion_y_esperanza, tutorial, enemigos, camara_y_fijado, `juego/pruebas/LEEME.md`.
- Fichas actualizadas: `mecanicas/tutorial`, `enemigos`, `jefe_mago_negro`, `acabado_visual`, `vida_muerte_reaparicion`, `interfaz_y_controles`; `estructura/arte`, `escenario_tramos`, `personajes`, `nucleo`, `pruebas`.

## Decisiones técnicas tomadas al implementar
- Mago: la reacción solo entra mientras flota (`_bucle_libre`; no en el corro ni aturdido/derrotado) y los golpes durante el clip no lo reinician (más simple que el límite de 0,3 s del SPEC).
- Lona: la textura `tejido.png` es casi blanca (0,74–1), así que el sombreador la estira; trama a 1,4 m (lona) y 0,9 m (paño) por textura para que se lea a la cámara del juego; costuras cada 0,7 m en las tiendas.
- Icono `r3.svg` generado por `generar_iconos.gd`.
- Cada prueba nueva se validó rompiendo el código (aviso de fijar siempre oculto, parry atado a ATAQUE, cerco a 2,3 m/s, mago sin reacción, mensaje de esperanza apagado): todas fallaron y se restauró.
- `muestra_mago_vuelo`: tras el clip el mago puede seguir en `lanzar` (no solo `flotar`), la comprobación lo admite.

## Problemas abiertos
- CA8 (validación a mano de Álvaro).
- `muerte-souls` debe conservar el mensaje del rayo de esperanza al pasar a memoriales.

## Última sesión
2026-12-20 — todo implementado y verificado; falta CA8 (Álvaro) y `/game-commit pulido-tutorial`.
