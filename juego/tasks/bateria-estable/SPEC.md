# Batería de pruebas rápida y estable

- **Tarea:** `bateria-estable`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-22 · **Última revisión:** 2026-12-24

## Petición original

> La batería completa (pruebas.bat) tarda 17 min y el presupuesto es de 10, y falla a ratos con carga.
> - El 2026-12-22 la completa dio 4 fallos: equipo (la bola de fuego no daña ni rompe la vasija), esperanza_enemigos (mensaje de la segunda llamita) y tutorial_combate1 (aviso «Fija al enemigo»). Los tres pasan solos.
> - Antecedentes en juego/tasks/atuendo-rapido, animacion-despertar y fijar-blancos.
> - Los guiones más lentos que he visto: t5_recorrido (≈ 360 s), t5_limites (≈ 290 s), t5_troncos (≈ 120 s).
> - Averigua si los cinco enemigos nuevos del campo de los troncos, siempre activos, influyen en la carga.
> Hecha cuando: la completa baja de 10 min y sale en verde tres veces seguidas.

## Resumen

Los guiones pasan a correr con **reloj simulado** (cada fotograma vale 1/60 s y el motor va todo lo deprisa que puede),
se reparten empezando por los más largos, las baterías grandes hacen **cola** (una a la vez en el PC) y cada fallo
intermitente se arregla por su causa. El juego, al jugarlo, no cambia.

## Experiencia de juego buscada

No aplica: la tarea no se nota al jugar. Si algo del juego se nota distinto (mensajes, paradas de impacto, cámara
lenta, avisos), es un fallo de esta tarea.

## Medidas del refinado (2026-12-22)

Ryzen 7 7800X3D (8 núcleos, 16 hilos). Una tirada por caso, con 24–32 procesos de Godot abiertos (otras sesiones).

| Guion | Tiempo real | `--fixed-fps 60` |
|---|---|---|
| `t5_recorrido` | ≈ 360 s (dato de Álvaro) | 89 s, 19 bien |
| `t5_limites` | ≈ 290 s (dato de Álvaro) | 85 s, 7 bien |
| `t5_troncos` | 124 s, 23 bien | 38 s, 23 bien |
| `tutorial_combate1` | 55 s, **1 fallo** (aviso «Fija al enemigo») | 44 s, 43 bien |
| `esperanza_enemigos` | 56 s, 70 bien | 45 s, **1 fallo** (segunda llamita: «Has recuperado la esperanza» sigue a la vista) |
| `equipo` | 28 s, 37 bien | 23 s, 37 bien |

- **Los cinco enemigos del campo de los troncos** (L1, L2, A1, A2, E; 5 de los 37 del tutorial): con ellos, 9,5 ms por
  paso de física; sin ellos (y sin el nodo del campo), 7,5 ms. Sonda de una sola pasada, con carga y el caballero
  quieto en el inicio: es una orientación (≈ 2 ms, ≈ 20 %), no una cifra fina. Pesan en los guiones del tutorial
  (`tutorial_*`, `t2_*`–`t5_*`, `vista_arcana`); **la demo no los carga**, así que no explican `equipo` ni
  `esperanza_enemigos`.
- A las 11:43 había cinco baterías a la vez (hasta 4 guiones cada una); una completa llevaba 27 min.
- En la carpeta principal, el `resultado.txt` de las 11:42 falla en bloque con «Could not find type "TramoDescenso"».
  Hipótesis sin comprobar: caché de clases sin reimportar tras fusionar.

## Alcance

- **Incluye:** reloj simulado en los guiones de la batería; reloj de juego para la lógica que hoy mira el reloj del PC;
  semilla fija en los guiones; orden de reparto por duración; cola entre sesiones; arreglo de los fallos intermitentes;
  número de guiones en paralelo ajustado midiendo.
- **No incluye:**
  - Aligerar o dormir enemigos (ni ninguna carga por proximidad): otra tarea.
  - Quitar, recortar o mover a `extra` comprobaciones **sin que Álvaro lo apruebe** caso a caso.
  - Reintentos automáticos que tapen un fallo (se queda solo el del cierre brusco del motor, que ya existe).
  - Cambiar los guiones manuales (`MANUALES`): miden fps y siguen en tiempo real.

## Diseño

1. **Reloj simulado.** `ejecutar.gd` añade `--fixed-fps 60` al lanzar cada guion que no esté en `MANUALES`. Opción
   `real` para lanzarlos como antes (diagnóstico).
2. **Reloj de juego.** Bajo reloj simulado, `Time.get_ticks_msec()` va por libre. La **lógica del juego y de los
   guiones** que mide duraciones pasa a un reloj que suma el tiempo de fotograma sin escalar (autoload `Recursos`, sin
   `static var`; corre también en pausa). Las medidas de rendimiento y los tiempos de construcción siguen con el reloj
   del PC.
   Sitios vistos: `efectos.gd` (`parada`, `_aplicar_escala`), `mensajes.gd` (`_abierto_en`, `puede_cerrar_panel`),
   `jugador.gd` (`negar_arcano`), `tramo_ruinas_arqueros.gd` (`_vigilar_aviso`), guiones `t2_galeria`, `t2_salvas`,
   `t4_recorrido`.
3. **Comprobar primero** (paso 1 del plan) cómo se comportan con `--fixed-fps` los temporizadores y `Tween` con
   «ignorar escala de tiempo» y las esperas que dependan de que acabe un sonido.
4. **Semilla.** Con `--piloto`, `seed()` fija antes de que la escena haga sus `_ready` (autoload `Arranque`). Hay ≈ 216
   líneas con azar en `scripts/`; los `RandomNumberGenerator` propios se revisan si salen en un fallo.
5. **Orden.** Los guiones se lanzan de más a menos duración según la última tirada (guardada en `user://`, común a
   todos los worktrees, no versionada). Sin datos, la lista `PRIMEROS`, con `t5_recorrido` y `t5_limites` dentro.
6. **Cola.** Una tirada con más de 4 guiones (completa o `cambios` grande) toma un turno único en el PC; las demás
   esperan, lo dicen por consola y el informe separa el tiempo de espera del de la batería. Las tiradas pequeñas y las
   unitarias no esperan. El turno se libera solo si el proceso muere. Propuesta técnica: un `TCPServer` escuchando en un
   puerto fijo de `127.0.0.1` (comprobar en Windows que el segundo no puede abrirlo).
7. **Paralelo.** `EN_PARALELO` (hoy 4) se ajusta midiendo 4, 6 y 8 con el turno en exclusiva.
8. **Caché de clases.** Reproducir el fallo en bloque; si es eso, la batería reimporta antes de las unitarias solo
   cuando haga falta.

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Fotogramas por segundo simulados | 60 | no | `ejecutar.gd` |
| Guiones en paralelo | 4 (medir 6 y 8) | sí | `ejecutar.gd` `EN_PARALELO` |
| Umbral para hacer cola | más de 4 guiones | sí | `ejecutar.gd` |
| Presupuesto de la completa | 600 s sin contar la espera | no | esta tarea |

### Casos límite

- Una sesión muere o se cancela a mitad: el turno queda libre sin borrar nada a mano.
- La espera puede pasar de los 10 min que admite una orden en primer plano: la batería completa se lanza en segundo
  plano (anotarlo en `LEEME.md` y en `ia/comandos/game-commit.md` y `game-implement.md`).
- Ramas que aún no tengan este cambio no hacen cola: la garantía es completa cuando todas hayan traído `main`.
- El límite de cada guion (`limite_s()`) pasa a contar tiempo simulado; un guion colgado de verdad (sin fotogramas)
  necesita además un corte por reloj del PC en el ejecutor.
- El cierre brusco `-1073741819` del motor sigue con su reintento actual.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Sesiones simultáneas | Cola: una batería grande a la vez | Repartir núcleos (todas más lentas); no coordinar (el objetivo no se cumpliría en el uso real) | Álvaro |
| Si no baja de 10 min | Recortar solo con su visto bueno, lista con ahorro por cambio | Recortar sin preguntar; no tocar nada | Álvaro |
| Enemigos del campo | Fuera de esta tarea | Dormir lejanos (cambia el juego); apagarlos en pruebas (deja de probarse el mundo real) | Álvaro |
| Cómo acelerar | Reloj simulado | Subir `time_scale` (cambia la física y el juego ya usa la escala); más paralelo (más carga) | Claude |
| Intermitencias | Arreglar la causa | Reintentar el guion que falla: escondería errores reales | Claude |

## Impacto en lo existente

- El reloj de juego toca código del juego (no solo pruebas). Al jugar, el comportamiento debe ser el mismo.
- `tutorial_combate1` falló en tiempo real y pasó con reloj simulado, y `esperanza_enemigos` al revés: una tirada de
  cada no demuestra la causa de ninguno. El reloj simulado no basta por sí solo.
- Antecedentes (`atuendo-rapido`, `animacion-despertar`, `fijar-blancos`, `troncos-rodantes`, sus `PROGRESO.md`):
  `equipo`, `esperanza_enemigos`, `tutorial_combate1`, `t2_foso_cinematica` (cierre brusco); también `memorial`,
  `muestra_mago_devolver`, `trono` y `t3_recorrido`, que ya no figuran con ese nombre entre los guiones.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/pruebas/ejecutar.gd` | `_trabajador` (reloj simulado, corte por reloj), `_lista_guiones` (orden), `_guiones` (cola), `_process` (opción `real`, informe) |
| `juego/pruebas/piloto/piloto.gd` | `limite_s`, `_tiempo_agotado` |
| `juego/scripts/nucleo/recursos.gd`, `arranque.gd` | reloj de juego; semilla con `--piloto` |
| `juego/scripts/nucleo/efectos.gd`, `interfaz/mensajes.gd`, `personajes/jugador.gd`, `escenario/tramo_ruinas_arqueros.gd` | usar el reloj de juego |
| `juego/pruebas/guiones/` | `equipo`, `esperanza_enemigos`, `tutorial_combate1`, `t2_galeria`, `t2_salvas`, `t4_recorrido` y los que fallen al repetir |
| `juego/pruebas/LEEME.md`, `ia/comandos/game-commit.md`, `game-implement.md` | cola, segundo plano, reloj simulado |

## Conocimiento

- **Leer para implementar:** `ia/conocimiento/estructura/pruebas.md`, `nucleo.md`, `interfaz.md`.
- **Actualizar o crear al terminar:** `pruebas.md` (reloj simulado, semilla, orden, cola, duración real), `nucleo.md`
  (reloj de juego); regla nueva en `docs/arquitectura.md`: en la lógica del juego no se usa el reloj del PC.
- **Corregido durante el refinado:** `pruebas.md` decía que la completa tarda ≈ 10 min; hoy tarda ≈ 17.

## Arte y sonido

No aplica.

## Plan de implementación

1. **Sonda del motor:** comprobar temporizadores, `Tween` y sonidos con `--fixed-fps 60`. Línea base: una completa en
   real con el PC libre, guardando el tiempo de cada guion.
2. Reloj de juego y sus usos, con su unitaria. Batería en real en verde.
3. Reloj simulado y semilla en el ejecutor y el piloto. Arreglar lo que falle de forma fija.
4. Orden por duración y corte por reloj.
5. Cola entre sesiones.
6. Intermitentes: cada guion sospechoso, 20 veces seguidas con carga; causa y arreglo de cada uno.
7. Medir `EN_PARALELO` 4, 6 y 8. Si la completa no baja de 10 min, **parar** y enseñar a Álvaro la lista de recortes.
8. Caché de clases: reproducir y, si procede, arreglar.
9. Actualizar el conocimiento.
10. Tres baterías completas seguidas.

## Criterios de aceptación

- [x] **CA1** — La completa tarda < 10 min sin contar la espera de cola, en este PC con el editor abierto. ·
  *Cómo se comprueba:* última línea de `resultado.txt`
- [x] **CA2** — Tres completas seguidas en verde, sin cambios entre ellas. · *Los tres informes, copiados en `recursos/`*
- [x] **CA3** — Los tres guiones de la petición pasan 20 veces seguidas cada uno con 8 guiones más corriendo. ·
  *Informe en `PROGRESO.md`*
- [x] **CA4** — Ninguna comprobación desaparece sin aprobación: el número de «✓» por guion no baja respecto a la línea
  base. · *Comparar informes*
- [x] **CA5** — Dos completas lanzadas a la vez: la segunda espera y ambas acaban; matando la primera, la segunda
  arranca. · *Prueba manual anotada en `PROGRESO.md`*
- [ ] **CA6** — Al jugar, paradas de impacto, cámara lenta, avisos y paneles duran lo mismo. · *Unitaria del reloj y
  Álvaro jugando*

**Evidencia (2026-12-24).** CA1 y CA2: 374, 385 y 379 s, las tres en verde, con el editor abierto (`recursos/final_1..3.txt`;
línea base 1165 s en `recursos/linea_base_real.txt`). CA3: 20 de 20 cada uno con otros 8 guiones en marcha. CA4: 1971
comprobaciones frente a 1968, ningún guion con menos. CA5: B esperó, y al matar A arrancó (34 s de espera fuera del
total). CA6: `prueba_salud` (`reloj_de_juego`); **falta que Álvaro lo juegue**.

## Pruebas

- Unitaria del reloj de juego (avanza con la escala al 0,05 y en pausa). Se rompe: contar el tiempo escalado.
- Unitaria del orden de reparto (lógica pura en `seleccion.gd`). Se rompe: orden alfabético.
- Cola y corte por reloj: a mano (CA5 y un guion colgado a propósito).

## Riesgos

- El reloj simulado puede destapar fallos hoy ocultos en guiones que daban por hecho el tiempo real.
- Los guiones cortos apenas aceleran (≈ 1,2×): su coste es arrancar la escena. La ganancia está en los largos; que
  baste para los 10 min está sin demostrar hasta el paso 7.
- Otras tareas abiertas (`t5_*`) añaden guiones y comprobaciones mientras tanto.

## Preguntas abiertas

- Ninguna.

## Historial

- 2026-12-22 — creada.
- 2026-12-22 — aprobada por Álvaro.
- 2026-12-24 — implementada. Desviaciones: el reloj de juego es el del PC al jugar y cuenta fotogramas solo en las
  pruebas (no suma deltas); `EN_PARALELO` = 8; la causa de los cierres al arrancar era el relieve calculado en hilos (se
  calcula en uno, mismo resultado y mismo tiempo); la reimportación va en un paso previo, `preparar.gd`.
