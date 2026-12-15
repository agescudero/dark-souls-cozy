# Progreso — t2-arqueros

## Pasos
- [x] 1. `PlanDisparos` y su unitaria — `plan_disparos.gd`, `prueba_plan_disparos.gd` — validada rompiendo las tres funciones.
- [x] 2. `Flecha` (inofensiva, permanente) y `Arquero` (`usar_mitad`, `disparar_a`, `tirar`, adelanto) — `flecha.gd`, `arquero.gd` — guiones `arquero`, `zonas`, `sigilo` en verde.
- [x] 3. `DirectorDisparos` (salva, turnos, línea tapada, señales) — `director_disparos.gd`.
- [x] 4. `EstadoJuego` (3 indicadores) y texto `t2_rodar` — `estado_juego.gd`, `textos.csv`, `prueba_estado_juego`.
- [x] 5. `TramoRuinasArqueros` ⑧⑨ (presagio, A0, S1) — `tramo_ruinas_arqueros.gd`, `mapa_ruinas.gd`, `tramo_ruinas.gd`, `TramoRuinasCombates.crear()` — guion `t2_presagio`.
- [x] 6. ⑪ umbral y ⑫ salvas, G1, zoom — guion `t2_salvas`.
- [x] 7. ⑬ galería: turnos, línea tapada, G2 — guion `t2_galeria`; los guiones sin enemigos apagan también los arqueros.
- [x] 8. Muerte y CP4 — dentro de `t2_salvas`.
- [x] 9. Conocimiento y `cobertura.txt`; `pruebas.bat cambios` en verde (0 fallos, 507 s: cayó a completa por tocar `nucleo/`).

## Conocimiento
- Fichas leídas: mecánicas enemigos, proyectiles, movimiento, tutorial; estructura personajes, combate, escenario_tramos, pruebas, nucleo; `docs/niveles/tutorial_02_prompt.md`.
- Fichas actualizadas: las anteriores más los dos `INDICE.md`, `juego/pruebas/LEEME.md` y el prompt del nivel (§5.3, ⑪, ⑫, ⑬, §7).

## Decisiones técnicas tomadas al implementar
- Un `class_name` nuevo necesita `godot --headless --path juego --import` antes de que compile en otro script.
- La línea de tiro del director se traza a 0,5 m del suelo: la cápsula de un esqueleto mide < 1 m.
- `director.salvas` se reinicia a 0 en cada `activar()`.
- La cámara lenta dura `t_vuelo / 0,35` s reales (tope 4 s), calculado al soltar la primera flecha.
- Las frases de los comentarios de los tres guiones `t2_*` sin enemigos se acortaron al añadir `arqueros.apagar()`.

## Problemas abiertos
- Legibilidad (lo valida Álvaro, CA14): con la cámara isométrica, desde el pie de la escalinata A1–A3 quedan fuera de pantalla (≈ 13 m al noroeste y 5 m más arriba); en el presagio, el bosque tapa el paso y no se ve a A0.

## Última sesión
2026-12-15 — todo implementado y verificado; falta `/game-commit t2-arqueros`.
