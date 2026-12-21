# Progreso — contemplar-libre

## Pasos
- [x] 1. Unitarias de MiradaLibre (verlas fallar)
- [x] 2. MiradaLibre
- [x] 3. Controles.mirada()
- [x] 4. Panoramica: Estado.LIBRE, salida con B, pausa, pista, texto
- [x] 5. t4_recorrido: sección Contemplar + capturas
- [x] 6. Capturas y rendimiento
- [x] 7. Romper a propósito + pruebas.bat cambios
- [x] 8. Actualizar conocimiento

## Conocimiento
- Fichas leídas: camara_y_fijado, interfaz_y_controles, escenario_tramos (panorámica), pruebas
- Fichas actualizadas o creadas: (pendiente)

## Decisiones técnicas tomadas al implementar
-

## Problemas abiertos
-

## Última sesión
2026-12-21 — empezando.

## Notas de la implementación
- Tope blando: en vez de `smoothstep` (SPEC) se usa velocidad máxima ∝ distancia al tope con ganancia `respuesta/4` (amortiguación crítica): sin rebote ni golpe y llega al tope en ≈ 2 s. Desaparecen los parámetros `libre_margen_*` del SPEC (el margen sale de vmax/ganancia: ≈ 17,5° en rumbo, 10° en cabeceo).
- `Input.get_connected_joypads()` → `for d: int` (tipado obligatorio).
- Clase nueva `MiradaLibre`: hay que reimportar (`--import`) para que Godot la vea (caché de clases globales).
