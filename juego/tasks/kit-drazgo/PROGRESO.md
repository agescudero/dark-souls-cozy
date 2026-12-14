# Progreso — kit-drazgo

## Pasos
- [x] 1. `tallas.py` y `drazgo_v1.py` con muro alto, columna y arco
- [x] 2. Resto de piezas; `medir()`; hoja de vistas
- [x] 3. `KitDrazgo` (materiales y choque) y prueba unitaria
- [x] 4. Escena de muestra, color bajo la noche, guion de fotos
- [x] 5. Documentación y conocimiento; `pruebas.bat` en verde

## Conocimiento
- Fichas leídas: arte_reglas, arte, escenario_tramos, escenario_objetos, escenas, pruebas, documentacion, herramientas.
- Fichas actualizadas: arte, escenario_objetos, escenas, pruebas, documentacion, INDICE (estructura); `docs/drazgos.md`
  (nuevo), biblia_arte, lordania §2.5, tutorial_02_prompt §5.9 y tutorial_02_tareas.

## Decisiones técnicas tomadas al implementar
- Los `.glb` drazgos usan `importar_personaje.gd` como el resto (lo exigen las pruebas); en el juego `KitDrazgo`
  sustituye el material.
- Núcleo de junta de los muros fino (0,46 m) y esquinas menos rotas: con el grueso asomaba a través de los sillares.
- Colores del juego más claros y menos contrastados que los del SPEC; sin musgo en losas y peldaños.
- Los guiones `muestra_*` cargan la escena de muestra (`Arranque.ESCENA_MUESTRA`).
- `Arranque` cambiaba al menú cualquier escena abierta sin opciones: `se_queda()` exceptúa la muestra, para F6.

## Problemas abiertos
- De noche y lejos de un fuego la piedra se ve gris azulada: el verde y el ocre solo con luz cálida.
- El motivo del panel de relieve lo decide Álvaro.

## Última sesión
2026-12-15 — visto bueno de Álvaro; tarea terminada.
