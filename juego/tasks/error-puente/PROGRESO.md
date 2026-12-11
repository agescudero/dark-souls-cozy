# Progreso — error-puente

## Pasos
- [x] 1. Motor de física: `physics/3d/physics_engine` = «DEFAULT» = **Godot Physics**. Comprobado forzando
  `GodotPhysics3D` en `project.godot` (y deshaciéndolo): mismo resultado del barrido, al milímetro. El guion
  imprime el motor.
- [x] 2. Guion `tutorial_puente` en rojo con el cilindro. Barrido largo (orilla este, 27 tiradas): 3 atascos en el último
  metro del tablero, con normales del terreno de ≈ 52° (`SueloColision n(-0.77, 0.62, -0.17)`): la cresta del talud
  del arroyo asoma a ras del tablero. Velocidad 0, `is_on_wall` cierto, estado LIBRE: «gira pero no avanza». Con Jolt
  (probado y deshecho) también se atascaban 2 de los 3. — archivos: `juego/pruebas/guiones/tutorial_puente.gd`.
- [x] 3. Cápsula en el caballero: 162 tiradas (3 modos × 2 orillas × 9 carriles × 3 llegadas) y la rampa, todo en verde.
- [x] 4. Cápsula en los otros 15 personajes (solo cambia la línea del tipo; radio y alto intactos).
- [x] 5. Parche de 1 cm del tablero: quitado. Barrido en los 3 modos y en las 2 orillas, en verde. Comentario
  actualizado (`nivel_tutorial.gd`, `_puente`). `tutorial_decorado` comprobaba −0,16: ahora −0,15, con el porqué.
- [x] 6. `pruebas.bat` completo: TODO BIEN, 0 fallos (248 s).
- [x] 7. Documentación: `docs/arquitectura.md` (regla de la cápsula), `CLAUDE.md` (estado + lección),
  `juego/pruebas/LEEME.md` (guion nuevo).

## Decisiones técnicas tomadas al implementar
- El barrido de la batería es más corto que el del SPEC: 1 m antes del extremo → 2,5 m dentro de la orilla, 2 llegadas
  (0 y +1,2) en vez de 3, trotar y correr por turnos (sin andar), y 3 carriles en la rampa. Con el barrido completo
  tardaba 204 s (el vigilante del piloto corta a los 240 s); ahora tarda 63 s. Andar, con el cilindro, nunca falló donde
  no lo hicieran los otros dos modos. El barrido completo sigue disponible con `-- --todo` / `--modo=` / `--solo=`.
- Reproductor fiable del fallo con el cilindro: orilla oeste, carril −0,75 → 0, se atasca en los tres modos (por eso la
  versión corta sigue en rojo con el cilindro).
- Criterio de «no llegó» por tiempo: distancia / velocidad prevista × 1,6 + 1 s (en vez de «3 s y 4,5 m»).
- `--fixed-fps 60` sirve para investigar deprisa, pero el vigilante de 240 s cuenta tiempo de juego: tandas largas, por
  partes.

## Problemas abiertos
- Ninguno. Hallazgo para el futuro: la geometría del tablero y el talud también atasca con Jolt, así que si algún día se
  pasa a Jolt, este guion lo vigilará.

## Última sesión
2026-12-11 — terminada; falta que Álvaro valide CA6 jugando.
