# Progreso — t4-greybox

## Pasos
- [x] 1. Medir el arranque antes — mediana 11 158 ms (11158, 11014, 11604, 11582, 10978; headless, `--verbose --quit-after 60 -- --tutorial`)
- [x] 2. MapaSello + prueba_mapa_sello — `mapa_sello.gd`, `pruebas/unitarias/prueba_mapa_sello.gd`; rota a propósito (altura de la sala, muro de 5 m a 1 m) y falla
- [x] 3. CampoSello y TramoSello, colgados de NivelTutorial — `campo_sello.gd`, `tramo_sello.gd`, `nivel_tutorial.gd`
- [x] 4. DecoradoSello, puerta cerrada con atajo — `decorado_sello.gd`
- [x] 5. FinProvisional al tramo 4 y guiones adaptados — `tramo_camara.gd`, `mapa_camara.gd`, guiones `t3_recorrido`, `t3_sombrero`, `t3_recarga`, `tutorial_ruinas`, `tutorial_memorial`, `tutorial_costura`, `t2_recorrido`, `t2_foso_devolver`, `piloto_camara`
- [x] 6. AVANCES, aplicar_avance y tecla F9 — `nivel_tutorial.gd`; `CombateMagoNegro.apagar()` idempotente
- [x] 7. Submenú «Avanzar» — `menu_inicio.gd/.tscn`, `textos.csv`, `prueba_proyecto`, guion `tutorial_avance`
- [x] 8. Guiones t4_recorrido y t4_limites con fotos (`arte/previews/tutorial_04/greybox/`); rotos a propósito (puerta abierta de salida, muro alto, F9 sin abrir) y fallan
- [x] 9. Medir el arranque después — mediana 11 488 ms (+330 ms, < 1 s)
- [x] 10. Actualizar el conocimiento
- [x] 11. pruebas.bat cambios en verde — 0 fallos (1085 s)

## Conocimiento
- Fichas leídas: mundo_continuo, escenario_tramos, pruebas (estructura), interfaz, escenas, escenario_niveles.
- Fichas actualizadas o creadas: escenario_tramos (sección «El tramo 4», TramoCamara, FinProvisional), mundo_continuo, tutorial, escenario_niveles, interfaz, escenas, pruebas, INDICEs, `juego/pruebas/LEEME.md`, `cobertura.txt`.

## Decisiones técnicas tomadas al implementar
- `T4_B06` = (20,6, 35,6), no (19,75, 34,75): el punto del JSON cae sobre el borde del chaflán (s = 0). B07/B09 (32, 13) y B08 (37,5, 17,5), delante de la puerta y del pedestal.
- Las formas se solapan ≥ 0,5 m en cada unión (pasillo prolongado hasta z = 25; umbral de z = 10,5 a 12,5): `ConstructorTerreno` pone el límite invisible donde distancia = 0, y con bordes coincidentes cerraba el paso en la costura.
- El muro alto (3,5 m) del lado oeste de la pierna norte del pasillo acaba en z = 29; de ahí a la sala, un pretil de 1 m (8 líneas de muro, no 7): un muro alto en el final tapaba el rincón suroeste de la sala.
- Límite invisible del mirador: el genérico de `ConstructorTerreno` (4 m sobre el suelo), no uno propio de 3 m; la prueba exige ≥ 3 m.
- Acantilado norte y ladera este: la ladera normal de `CampoRelieve` (0,7 m de caída por metro), sin barranco propio.
- `TramoCamara.tapa_lo_pisable()` mira ahora lo pisable de todo el nivel (un árbol de la cámara tapaba el pasillo del tramo 4), y `TramoSello.tapa_lo_pisable()` mira también ±1,4 m de ancho de copa.
- `CombateMagoNegro.apagar()` es idempotente (F9 o un avance repetidos fallaban con un `mago` ya liberado).
- `t3_sombrero`/`t3_recarga` ya no prueban el permiso del «Continuará…» (ya no depende del sello): comprueban `sello_salida.esta_bloqueando()` y que se sale andando. La demo con esperanza y oro la prueba ahora `t4_recorrido`.
- `Arranque.PREFIJOS_TUTORIAL` incluye `t4_`.

## Problemas abiertos
- Ninguno.

## Última sesión
2026-12-20 — todo hecho; falta ver la batería `pruebas.bat cambios` en verde y repasar los criterios.
