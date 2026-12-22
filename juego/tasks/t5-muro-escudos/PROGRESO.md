# t5-muro-escudos — Progreso

## Pasos
- [x] `FormacionMuro` y su unitaria.
- [x] `MuroEscudos` en el tramo 5 y ganchos en esqueleto, arquero, director y sonidos.
- [x] Senda alta corregida y rellano de su final.
- [x] Guiones `t5_muro_estocada`, `t5_muro_fuego`, `t5_muro_senda`.
- [x] Tronco de 3 m con su cuña y guion `t5_muro_tronco` (traída `main` con `troncos-rodantes`).
- [x] Batería completa: 5 fallos en `funda`, `t3_sombrero` y `esperanza_enemigos`, que pasan al repetirlos solos.
- [x] Arranque +0,5 s (medido antes del tronco). Fps a 1080p junto al muro: 141–144 (una primera medida dio 54–74).
- [x] GIF y hojas en `recursos/` (avance, estocada, fuego, tronco, senda).

## Conocimiento
Actualizadas: mecánicas `enemigos` (e índice), `proyectiles`, `camara_y_fijado`; estructura `personajes`,
`escenario_tramos`, `pruebas`; mecánica `troncos_rodantes`; `juego/pruebas/LEEME.md`, `juego/audio/LEEME.md` y `docs/niveles/tutorial_05_prompt.md`.
`tutorial_05_nivel.json` no se ha tocado: no cambian posiciones del beat ⑬.

## Decisiones técnicas
- El tope de la línea solo cuenta escudos en guardia y en su sitio (`tope_holgura` 0,6 m): así la estocada abre hueco.
- Los arqueros tiran por turnos solo con el muro roto; pegado a la línea ya se está a menos de 3 m.
- Los guiones de fuego y estocada colocan al piloto y eligen el momento (entre salvas); la comprobación de la guardia
  rota de la estocada se hace sin vecinos ni flechas, y la victoria completa, con todo.

- El tronco gana tres cosas sin cambiar el campo de los troncos: `largo` y `lado` en `CunaTronco`,
  `revienta_en_escudos` en `TroncoRodante`.
- Con los tres en guardia no se les puede rodear; tras el tronco hay que llegar en los 2 s de guardia rota.

## Problemas abiertos
- CA5: a menos de ≈ 5 m de los arqueros hay menos de 1 s entre los ojos y el impacto.
- `t5_muro_estocada` tarda 88 s (el SPEC pedía ≤ 1 min) y la batería completa, ≈ 18 min (presupuesto: 10).
- Para Álvaro, al probarlo: la estocada deja poco margen. Entre salvas y con los otros dos escudos atacando, los tajos
  de después se pierden a menudo (1 s de guardia rota y 1,5 m de empujón). No se ha cambiado ningún valor de combate.
- El remate de los guiones se hace con el piloto invulnerable tras el primer golpe, rodeando los escudos: no mide la dificultad.
- A z = 30 el muro queda en la esquina superior derecha de la pantalla, con los arqueros casi en el borde.

## Última sesión
2026-12-22: implementada entera. Falta que Álvaro la pruebe (CA14).
