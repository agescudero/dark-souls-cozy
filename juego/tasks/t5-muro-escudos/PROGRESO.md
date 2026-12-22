# t5-muro-escudos — Progreso

## Pasos
- [x] `FormacionMuro` y su unitaria.
- [x] `MuroEscudos` en el tramo 5 y ganchos en esqueleto, arquero, director y sonidos.
- [x] Senda alta corregida y rellano de su final.
- [x] Guiones `t5_muro_estocada`, `t5_muro_fuego`, `t5_muro_senda`.
- [ ] **Tronco con cuña (paso 7), guion `t5_muro_tronco` y CA8: esperan a que `troncos-rodantes` esté en `main`.**
- [x] Batería `cambios`: en verde lo de la tarea. Queda `tutorial_combate1` (aviso «Fija»), que falla igual sin estos cambios; `esperanza_enemigos` y `tutorial_ruinas` pasan al repetirlos.
- [x] Arranque +0,5 s (14,3 → 14,7 s en headless). Fps a 1080p junto al muro: 54–74 (sin muro, 123–169).
- [x] GIF y hojas en `recursos/` (avance, estocada, fuego, senda; falta el del tronco).

## Conocimiento
Actualizadas: mecánicas `enemigos` (e índice), `proyectiles`, `camara_y_fijado`; estructura `personajes`,
`escenario_tramos`, `pruebas`; `juego/pruebas/LEEME.md`, `juego/audio/LEEME.md` y `docs/niveles/tutorial_05_prompt.md`.
`tutorial_05_nivel.json` no se ha tocado: no cambian posiciones del beat ⑬.

## Decisiones técnicas
- El tope de la línea solo cuenta escudos en guardia y en su sitio (`tope_holgura` 0,6 m): así la estocada abre hueco.
- Los arqueros tiran por turnos solo con el muro roto; pegado a la línea ya se está a menos de 3 m.
- Los guiones de fuego y estocada colocan al piloto y eligen el momento (entre salvas); la comprobación de la guardia
  rota de la estocada se hace sin vecinos ni flechas, y la victoria completa, con todo.

## Problemas abiertos
- Para Álvaro, al probarlo: la estocada deja poco margen. Entre salvas y con los otros dos escudos atacando, los tajos
  de después se pierden a menudo (1 s de guardia rota y 1,5 m de empujón). No se ha cambiado ningún valor de combate.
- El remate de los guiones se hace con el piloto invulnerable tras el primer golpe, rodeando los escudos: no mide la dificultad.
- A z = 30 el muro queda en la esquina superior derecha de la pantalla, con los arqueros casi en el borde.
- `t5_recorrido` tarda 359 s (igual sin estos cambios): pesa en el presupuesto de la batería.

## Última sesión
2026-12-22: todo menos el tronco. El SPEC sigue «en curso».
