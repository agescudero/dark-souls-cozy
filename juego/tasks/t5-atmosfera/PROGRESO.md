# Progreso — t5-atmosfera

## Pasos
- [x] 1. Dependencia (`t5-refugiado` en main, traída a la rama). Medida base **pendiente**: Baldur's Gate 3 abierto.
      `tutorial_rendimiento` mide ya un sitio por beat del tramo 5 (`--solo_t5`).
- [x] 2. Clips y leñeros — `esqueleto.gd`, `tramo_descenso_troncos.gd`, `muro_escudos.gd`, `ejercito.gd`,
      `mapa_descenso.gd`, `reglas_tronco.gd` — pruebas: `t5_troncos`, `t5_muro_estocada`, `t5_ejercito_espada`, `prueba_combate`.
- [x] 3. AtmosferaDescenso — `atmosfera_descenso.gd`, `mapa_descenso_atmosfera.gd`, braseros en `decorado_descenso.gd`,
      antorcha del kit — pruebas: `prueba_mapas_descenso`, `t5_recorrido` (verde). Sin romper aún: la segunda sombra.
- [x] 4. Suelo y bajada — `vegetacion_descenso.gd`, `piedrecillas.gd`, espuma — explanada aprobada («Me vale»)
      (`arte/previews/tutorial_05/atmosfera/b09_explanada*.png`). Faltan comprobaciones en `t5_recorrido`.
- [x] 5. Aspecto definitivo — `mallas_descenso.gd`, `_orilla()`, tronco, poste, zarzas, tablones
- [x] 6. Hondonadas y tejados — `poblado_lejos.gd`, `farol_lejano.gdshader` (`arte/previews/tutorial_05/atmosfera/poblado_cuatro_hondonadas.png`). Miradores movidos a (19,185.5), (31,113), (52,59), (62,1); anotarlo en el SPEC.
- [x] 7. Remate de ⑭
- [x] 8. Rendimiento, audio, fotos, pruebas
- [x] 9. Documentos y fichas

## Conocimiento
- Fichas leídas: acabado_visual, sonido, escenario_tramos.

## Decisiones técnicas tomadas al implementar
- Un tronco ya no golpea a quien está detrás de su arranque (`ReglasTronco.toca`, s < -0,25): con el leñero a 0,45 m
  su propio tronco le daba.

## Problemas abiertos
- Ninguno.

## Última sesión
2026-12-22 — pasos 2 y 3 hechos, 4 a la espera de Álvaro. Guion de fotos temporal en el scratchpad
(copiar a `pruebas/guiones/t5_tmp_fotos.gd` para usarlo y borrarlo después).

2026-12-23 — Hondonadas: miradores (19,185.5), (31,113), (52,59) y, para la cuarta, el encuadre del remate (foco (62,−6),
lejos): desde el camino a zoom normal solo se ve en parte (se aparta de la regla del SPEC; pendiente de que Álvaro lo
acepte). Fotos: `poblado_cuatro_hondonadas.png` y `poblado_4_encuadre_remate.png`. El humo de las casas apenas se ve.
El guion de fotos tiene `--remate` para ese encuadre.

2026-12-23 — Álvaro: el terraplén se veía «demasiado cuadrado». Esquinas del norte curvas (cambia lo pisable, contra el
«sin tocar colisiones» del SPEC; la del este solo 1 m de radio, porque en ella se aterriza desde `roca_pie_3`), cortes
`terraplen_curva_1..3` y peñascos en el canto de todos los cortes (`_canto`, `_canto_de_la_orilla`). Unitarias,
`t5_terraplen`, `t5_troncos`, `t5_recorrido` y `t5_limites` en verde. Falta su visto bueno (`terraplen_canto_redondeado.png`).

2026-12-23 — Paso 7 hecho (Álvaro: «sigue con el remate»): `remate_descenso.gd`, `FinProvisional.antes`; comprobaciones
`_poblado` y `_remate` en `t5_recorrido` (rotas sin la protección). Tira: `remate_14_tira.png`; vídeo en el scratchpad.
Terraplén y hondonadas: sin visto bueno explícito. `docs/niveles/tutorial_05_audio.md` escrito.

2026-12-23 — Pasos 8 y 9 hechos; SPEC `implementada`. Pendiente de Álvaro: probar en el juego (CA7 a ojo, terraplén,
hondonadas). Siguiente: `/game-commit t5-atmosfera`.
