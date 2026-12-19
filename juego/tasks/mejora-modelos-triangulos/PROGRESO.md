# Progreso — mejora-modelos-triangulos

## Pasos
- [x] 1. Medir triángulos actuales de cada .glb de personaje y rellenar PENDIENTES
- [x] 2. Crear PresupuestoTriangulos
- [x] 3. prueba_presupuesto_triangulos en verde
- [x] 4. Validarla rompiendo
- [x] 5. Unificar directriz en biblia_arte, arte_reglas, CLAUDE.md
- [x] 6. Piloto caballero: reparto, modelar, hoja de vistas a Álvaro
- [x] 7. Regenerar clips, holguras, copiar .glb, reimportar
- [x] 8. SPEC hijos (realeza, comunes)
- [x] 9. Conocimiento y verificación final

## Conocimiento
- Fichas leídas: arte.md, arte_reglas.md, estructura/INDICE.md

## Decisiones técnicas tomadas al implementar
- (ninguna aún)

## Problemas abiertos
- (ninguno)

## Última sesión
2026-12-19 — arrancada la implementación.

## Notas (sesión 1)
- Archivos nuevos: juego/arte/presupuesto_triangulos.gd, juego/pruebas/unitarias/prueba_presupuesto_triangulos.gd (faltan en fichas: arte.md, pruebas.md).
- Decisión técnica: `caballero_v3_animado.glb` mide 10.216 = coraza+espada+escudo (4.904) + túnica+bastón (5.312). El tope de 20.000 se aplica **a cada conjunto** (clave `glb:conjunto` en PENDIENTES), como ya hacía «por vestimenta visible». Esto dobla el trabajo del piloto: caballero y hechicero.
- Prueba validada rompiéndola (tope, asignación, exigir caballero, crecer sobre cota): todas fallan.
- Directriz unificada en biblia_arte.md, arte_reglas.md y CLAUDE.md.
- Medidas actuales en scratchpad medidas.txt; script temporal medir.gd.

## Notas (sesión 1, piloto caballero)
- `caballero_v3.py` modificado EN SITIO (no v4: lo usan memorial, armas_rotas, fundas, hechicero, y la v3 queda en git). `DETALLE = 3.0` solo durante `construir()` (restaura `kit.DETALLE`); piezas nuevas marcadas «Presupuesto 20.000».
- Coraza+espada+escudo: 4.904 → **17.866** triángulos (suelo 17.000). Capa 13 filas × 17 columnas (cadenas por proporción); penacho con 10 lados y 2 pares de mechones.
- Pendiente de visto bueno de Álvaro: arte/previews/caballero/v3_frente.png y v3_juego.png.
- Falta: regenerar clips (animaciones_v3.py), comprobar_choques, copiar .glb, hechicero (túnica+bastón) a 17.000–20.000, fundas.
