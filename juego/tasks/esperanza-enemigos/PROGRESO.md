# Progreso — esperanza-enemigos

## Pasos
- [x] 1. `SorteoEsperanza` + unitaria — archivos: `scripts/personajes/sorteo_esperanza.gd`, `pruebas/unitarias/prueba_sorteo_esperanza.gd` — roto a propósito (sin seguro, `<=`): falla
- [x] 2. Contador y sorteo en `EstadoJuego` (`muertes_sin_esperanza`, `sortear_esperanza`, `fijar_semilla`, `reiniciar_partida`) — `prueba_estado_juego · sorteo_esperanza`
- [x] 3. Exports en `Enemigo`, `morir_ya()` → `_morir(false)`, `prob_esperanza` en las 4 escenas de tipo
- [x] 4. `AparicionEsperanza` (componente) + el piloto apaga el sorteo por defecto (`_arrancar`, `_encender_sorteo`, `sorteo_de_escena`)
- [x] 5. Llamita grande: `LlamaEsperanza.escala_base`, `ESCALA_GRANDE`, `ALCANCE_GRANDE`, `ENERGIA_GRANDE`
- [x] 6. Mensaje de la primera llamita: de `TutorialCombate` a `Interfaz._al_cambiar_esperanza`
- [x] 7. 13 de la demo encendidos en `demo.tscn`; guion `esperanza_enemigos`; filas en `cobertura.txt`
- [x] 8. Conocimiento actualizado
- [ ] 9. Verificación final (`pruebas.bat cambios`) y capturas — capturas hechas en `arte/previews/esperanza_enemigos/`

## Conocimiento
- Fichas leídas: curacion_y_esperanza, enemigos, estructura/pruebas
- Fichas actualizadas: mecanicas/curacion_y_esperanza, mecanicas/enemigos, mecanicas/INDICE, estructura/personajes, nucleo,
  interfaz, escenario_objetos, pruebas, `juego/pruebas/LEEME.md`

## Decisiones técnicas tomadas al implementar
- Godot importado en el worktree (hay que reimportar tras crear un `class_name` nuevo).
- `AparicionEsperanza` es un `Node3D` hijo del padre del enemigo; busca suelo con rayos en `Capas.ESCENARIO`
  (`suelo_bajo`, `es_pisable` con 8 muestras a 0,3 m y salto máximo de 0,5 m) y anota el último suelo mientras el cuerpo cae.
  `Enemigo.ultimo_suelo` se actualiza cada fotograma solo si `suelta_esperanza` (un rayo por enemigo encendido).
- Ciclo de dependencias GDScript `Enemigo` ↔ `AparicionEsperanza`: `ultimo_suelo` se inicializa con `Vector3.INF`, no con la
  constante de la otra clase.
- Dado propio de `EstadoJuego` (`RandomNumberGenerator`), con `fijar_semilla()` para los guiones. El guion controla el azar
  con el contador (seguro a punto = premio) y con `prob_esperanza = 0` (dado perdido).
- Los guiones de la demo ya no ven llamitas ajenas: el piloto apaga `suelta_esperanza` en todos los enemigos al empezar.
- Desde el pie de un pilar el imán no coge la llamita de arriba (medido en el guion): hay que subir.
- Descansar en un memorial no toca el contador: no hay código del memorial que lo mencione (no hay guion propio de eso; el
  caballero muerto sí está en el guion).

## Problemas abiertos
- Capturas del foso: la llamita sale sobre suelo pero la cámara no la enmarca bien; son ilustrativas.

## Última sesión
2026-12-17 — todo implementado; `pruebas.bat cambios` en curso.
