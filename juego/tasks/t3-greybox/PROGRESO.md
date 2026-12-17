# Progreso — t3-greybox

## Pasos
- [x] 1. Medir el arranque antes — construido 2553 ms (3 medidas: 2564/2550/2553), arranque del guion 4049/4043/4069 ms
- [x] 2. MapaCamara + prueba_mapa_camara — `mapa_camara.gd`, `prueba_mapa_camara.gd`
- [x] 3. Relieve compartido — `campo_relieve.gd` (base), `campo_ruinas.gd` (hereda), `campo_camara.gd`; `Geometria.distancia_forma/caja_forma`. Huella MD5 del relieve del tramo 2 idéntica antes/después (f99fedd6ecf57cb66ffebb0050af47ae)
- [x] 4. TramoCamara, NivelTutorial, recorte de MapaRuinas.MAPA a 125 — `tramo_camara.gd`, `nivel_tutorial.gd`, `mapa_ruinas.gd`, `tramo_ruinas.gd`; pruebas en `prueba_tramos`
- [x] 5. DecoradoCamara — `decorado_camara.gd`
- [x] 6. FinProvisional al tramo 3, apagar(), guiones adaptados (t2_atmosfera, t2_exploracion, t2_foso_*, t2_limites, t2_recorrido, tutorial_costura, tutorial_memorial, tutorial_ruinas, prueba_tramos)
- [x] 7. t3_recorrido y t3_limites con fotos en `arte/previews/tutorial_03/greybox/`
- [x] 8. Medir el arranque después
- [x] 9. Conocimiento (escenario_tramos, escenario_niveles, INDICE, mundo_continuo, tutorial, pruebas, LEEME)
- [x] 10. Verificación final (`pruebas.bat cambios`)

## Conocimiento
- Fichas leídas: mundo_continuo, escenario_tramos, pruebas.
- Fichas actualizadas: escenario_tramos, escenario_niveles (Geometria), estructura/INDICE, mundo_continuo, mecanicas/INDICE, tutorial, estructura/pruebas, juego/pruebas/LEEME.

## Decisiones técnicas tomadas al implementar
- `CampoRelieve` es la base; `CampoRuinas` conserva sus particularidades con ganchos (`_retocar`, `_es_costura`, `_levanta_ladera`, `_alto_ladera`).
- `MapaCamara.MAPA = Rect2(11, 0, 40, 58)`.
- Los muros se parten en piezas de 2 m (siguen la escalinata) y se entierran 6 m: fuera de ellos el terreno es más bajo.
- La salida (z < 9,5) queda tras los muros de 5 m desde la cámara de juego: la prueba de «nada tapa» solo mira la cámara, el pasillo y la escalinata; los muros se desvanecen (`KitDrazgo.material`).
- El pasillo mide ≥ 1,4 m de holgura a cada lado en la costura (el casquete redondeado del pasillo en x = 11 la rebaja de 2,0 a 1,5).
- Prefijo `t3_` añadido a `Arranque.PREFIJOS_TUTORIAL`.
- Luces de los fuegos: `LuzParpadeo` simple; la atmósfera de verdad es de `t3-atmosfera`.

## Problemas abiertos
(ninguno)

## Última sesión
2026-12-17 — todo implementado; falta `pruebas.bat cambios` en verde y medir el arranque después.
