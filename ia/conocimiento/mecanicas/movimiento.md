# Movimiento — mecánica

> Andar, correr, saltar y la voltereta del caballero. **Palabras clave:** andar, trotar, correr, esprintar, velocidad,
> saltar, salto variable, coyote, búfer, voltereta, rodar, esquivar, invulnerable, mezcla de marcha.

## Qué hace (para el jugador)
- El stick mueve con aceleración y frenada suaves; la animación mezcla reposo, andar, trotar y esprintar según la
  velocidad real. Con un enemigo fijado se anda de lado y hacia atrás (chassé) mirándole.
- **Saltar:** salto variable (soltar pronto lo recorta), con unos instantes de gracia tras salir de un borde y
  recordando la pulsación hecha un poco antes de tocar suelo. En el aire, el equipo no frena.
- **Esquivar** (un botón con dos usos): pulsación corta = **voltereta** al soltar (invulnerable mientras rueda);
  mantenerlo = **correr** mientras siga pulsado. La guardia corta la carrera; con fijado se corre mirando adonde se va.
- La velocidad depende del equipo ([equipo](equipo.md)); el salto mide lo mismo con cualquier equipo.

## Reglas y números
| Regla | Valor | Dónde |
|---|---|---|
| Velocidad base (sin nada que frene) | 3,8 m/s | `Equipo.VELOCIDAD_BASE` |
| Andar | 40 % de correr | `Equipo.PROPORCION_CAMINAR` |
| Correr (botón mantenido) | 1,4 × la del equipo | `Carrera.FACTOR_CARRERA` |
| Pulsación corta = voltereta | < 0,25 s | `PulsacionEsquivar.umbral` |
| Altura de salto | 1,0 m (plataformas de 0,45 a 0,55) | `Jugador.altura_salto` |
| Gravedad subida / bajada | 24 / 40 | `Jugador.grav_subida`, `grav_bajada` |
| Recorte al soltar pronto | 0,45 | `Jugador.corte_salto` |
| Tiempo de gracia en el borde | 0,12 s | `Jugador.coyote` |
| Búfer de entrada | 0,15 s | `Jugador.buffer_entrada` |
| Voltereta | 2,5 m en 0,6 s; cancelable a 0,66 s | `Jugador.dist_rodar`, `t_rodar_mov`, `t_rodar_cancelar` |
| Velocidad con guardia | 50 % | `Jugador.factor_guardia` |

## Cómo está hecho
- `Jugador._estado_libre()` mueve y decide guardia y carrera; `_saltar()`, `_empezar_rodar()` / `_estado_rodar()`.
- Se mueve con `Personaje.mover_sin_atascarse()`: Godot Physics puede dejar la cápsula clavada (ni anda ni salta) al
  rozar a la vez el suelo y el canto de una caja (pasó en el túmulo del foso); entonces se la levanta 3 mm.
- `PulsacionEsquivar` (pura) distingue voltereta y carrera; `Carrera` corre y lleva la estocada.
- El `Animador` mezcla la marcha según la velocidad (tercer punto: `esprintar`) y, con fijado, según la dirección.
- Archivos: [jugador](../estructura/jugador.md) (`Jugador`, `Carrera`, `PulsacionEsquivar`), [personajes](../estructura/personajes.md) (`Animador`).
- Más detalle de la suavidad del movimiento: `juego/README.md`, «Cómo está hecho el movimiento suave».

## Pruebas
- Guiones `carrera`, `foso` (cada combinación de equipo), `carrera`, `combate`, `t2_salvas` (la voltereta esquiva una salva y quita el aviso «rodar»); unitaria `prueba_combate`.

## Relacionadas
- [combate_ataque](combate_ataque.md): estocada en carrera y ataque en caída (tras un salto).
- [sigilo](sigilo.md): trotar, rodar, aterrizar y correr hacen ruido.
- [sonido](sonido.md): pasos con los pies.

## Historia
- Tarea `correr`: correr con el botón de esquivar y la estocada en carrera.
