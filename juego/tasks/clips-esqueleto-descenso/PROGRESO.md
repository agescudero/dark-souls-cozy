# Progreso — clips-esqueleto-descenso

## Pasos
- [x] 1. Espada/escudo reutilizables y atrezo (huella igual) — esqueleto_v1.py, atrezo_esqueleto_v1.py (nuevo)
- [x] 2. Clips y holguras — clips_esqueleto.py (nuevo), animaciones_v3.py (enganche), comprobar_choques.py
- [x] 3. Hoja y GIF hechos (arte/previews/esqueleto/); Aprobados por Álvaro.
- [x] 4. Exportar e importar
- [x] 5. Prueba en prueba_modelos
- [x] 6. Actualizar el conocimiento
- [x] 7. Verificación final

## Conocimiento
- Fichas leídas: arte_reglas, arte

## Decisiones técnicas tomadas al implementar
- Los clips van en clips_esqueleto.py (no dentro de animaciones_v3.py, 1700 líneas).
- golpear_escudo es bucle de 12 (clave 13 = 1): mismos 0,5 s y la capa encadena sin salto.
- TRONCO_DIST = 0,45 m. Poses ajustadas por búsqueda numérica.
- Iteración 2 (Álvaro de acuerdo): tabas con torso atrás y pies a los lados, protesta girando el torso, golpe de escudo por delante de su cara. Hoja y GIF rehechos; esperando visto bueno. Pendiente: capa hasta -5,4 cm bajo el suelo en las tabas.

## Problemas abiertos
- `t3_fase4` falló una vez en la batería completa (reloj de resurrección) y pasa sola.

## Última sesión
2026-12-22 — implementada; falta `/game-commit`.
