# Progreso — t5-isla-arcana

## Pasos
- [x] 1. `ConjuntoArcano`: zumbido por distancia al caballero y `anuncia_primera_vez` — `conjunto_arcano.gd`, `reglas_arcano.gd`, `prueba_arcano`, `vista_arcana`
- [x] 2. Base `VistaArcana` — `vista_arcana_base.gd` (nuevo), `arcano_camara.gd`
- [x] 3. Datos, `ArcanoIsla`, fuera la pasarela y el terreno falso — `mapa_descenso.gd`, `arcano_isla.gd` (nuevo), `tramo_descenso.gd`, `decorado_descenso.gd`, `prueba_mapas_descenso`, `t5_recorrido`
- [x] 4. Hondonada, árboles, orla y esparcido — `campo_descenso.gd`, `tramo_descenso.gd`
- [x] 5. Vasijas, altar, marcador y adornos
- [x] 6. Guion `t5_isla`, `cobertura.txt`, capturas
- [x] 7. Conocimiento
- [x] Verificación final: `pruebas.bat cambios`, 0 fallos (15 guiones)

## Conocimiento
- Fichas leídas: `vista_arcana`, `escenario_tramos`, `pruebas`.
- Actualizadas o creadas: `vista_arcana`, `vista_arcana_isla` (nueva), `mundo_continuo`, `escenario_tramos`, `estructura/pruebas`, índice de mecánicas, `pruebas/LEEME.md`.

## Decisiones técnicas tomadas al implementar
- La huella del puente empieza en x = 29,8 (no en 30,5) y el tapón va en 29,75, para que ponerse la túnica contra él no lo deje sin colisión.
- La luz de la isla está en su centro, no sobre el altar (CA6).
- La mayor parte de la hondonada ya es natural al quitar el terreno falso; `_retocar()` solo rebaja lo que pasaba de +5,8.
- `distancia_arcana()` devuelve INF lejos de la isla (`ARCANO_CERCA`): se llama por cada vértice y árbol.
- El control de árboles de `t5_isla` cuenta los que taparían desde el suroeste: el terreno ahí es tan bajo que un punto suelto no vale.
- Las roturas a propósito (sin tapón, huella en la boca, sin límites, primera vez, corte por la cámara, sin hondonada) fallaron todas.

## Problemas abiertos
- Ninguno. Pendiente de Álvaro: CA1 y CA10 de oído, CA9 a ojo.

## Última sesión
2026-12-22 — implementada; falta solo lo que valida Álvaro y `/game-commit`.
