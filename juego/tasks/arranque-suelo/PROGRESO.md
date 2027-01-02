# Progreso — arranque-suelo

## Pasos
- [x] 1–5. Huella, formato, firma, utilidad, suelo, límites, relieve y bosque — archivos: `horneado.gd`,
  `terreno_horneado.gd`, `constructor_terreno.gd`, `constructor_bosque.gd`, `campo_*`, `tramo*.gd`, `nivel_por_tramos.gd`,
  `utilidades/hornear_terreno.gd`, `hornear.bat`, `datos/horneado/` — pruebas: `prueba_horneado.gd`
- [x] 6. Reserva, LFS, `cobertura.txt`, `game-commit.md`, deuda retirada de `prueba_salud`
- [x] 7. Medida 6,38 → 1,93 s; fichas actualizadas
- [x] Capturas antes/después (`recursos/antes_despues.png`) y exportación comprobada
- [x] Verificación final: `pruebas.bat cambios …` (40 guiones) y `pruebas.bat rendimiento`, 0 fallos

## Conocimiento
- Fichas leídas: `escenario_tramos`, `mundo_continuo`, `INDICE` de estructura.
- Fichas actualizadas: `escenario_tramos`, `mundo_continuo`, `herramientas`, `pruebas`, `INDICE`.

## Decisiones técnicas tomadas al implementar
- `indice.json` con el resumen MD5 de cada `.res`: sin él, un archivo a medias cierra Godot de golpe al cargarlo.
- La prueba monta suelo y bosque de cada tramo fuera del árbol (sin enemigos ni fugas).
- `Horneado` no nombra al nivel ni a los tramos (evita el ciclo entre scripts).
- En el ejecutable exportado no se comprueba la firma (los `.gd` van compilados).

## Problemas abiertos
- Ninguno todavía.

## Última sesión
2027-01-02 — terminada; lista para /game-commit.
