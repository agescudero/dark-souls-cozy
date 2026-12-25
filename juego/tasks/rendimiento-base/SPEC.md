# Medición base de rendimiento

- **Tarea:** `rendimiento-base`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-24 · **Última revisión:** 2026-12-24

## Petición original

> Una medición fiable de todo el juego antes de optimizar nada. Lee la ficha pruebas y los guiones aldea_rendimiento y
> tutorial_rendimiento, y mira juego/tasks/aligerar-vecinos/recursos/medir.gd.
> - Mide por separado CPU de render, GPU, proceso y física, además de ms medios, percentil 99, draw calls y triángulos.
> - Puntos: aldea, santuario con sus diez enemigos, ejército del tutorial 5, poblado Rume y panorámica.
> - Sin vsync, con el equipo libre (ninguna otra batería a la vez) y tres pasadas. Mide también una versión exportada,
>   no solo la ejecutada desde el editor.
> - Di qué limita en cada punto: CPU o GPU. Si no son los personajes, dímelo antes de seguir con el plan.
>
> Hecha cuando: hay una tabla por punto y las tres pasadas difieren menos de un 10 %.

## Resumen

Un medidor repetible y una orden que lo lanza: cinco puntos, tres pasadas, en editor y exportado. Entrega una tabla por
punto y un veredicto (CPU, GPU o mixto, y cuánto pesan los personajes). No optimiza nada.

## Experiencia de juego buscada

No aplica: el juego no cambia.

## Alcance

- **Incluye:** el medidor, los guiones de los cinco puntos, el lanzador, el ajuste de exportación, las plantillas de
  Godot 4.7.2, la tanda de medición y el informe.
- **No incluye:** optimizar; tocar `juego/scripts/`, `juego/arte/` o las escenas; cambiar `aldea_rendimiento` y
  `tutorial_rendimiento` (siguen como comprobaciones de fps); meter la medición en la batería normal.
- **Al terminar, parar:** si los personajes no son lo que limita, decírselo a Álvaro antes de seguir con su plan de
  optimización.

## Diseño

### Puntos (1920×1080)

| Punto | Escena | Cómo se monta | Zoom | Ventana medida |
|---|---|---|---|---|
| `aldea` | demo | caballero en (0, 0, −21), 21 vecinos en marcha | normal | 30 s |
| `camara_llama` (el «santuario») | tutorial | cámara de la llama, pelea en fase 1 con mago y 9 esqueletos; local (20, 21) + `MapaCamara.DESPLAZAMIENTO` (como `_camara_de_la_llama()`) | el del combate | 30 s |
| `ejercito` | tutorial | local (52, 100,5) + `MapaDescenso.DESPLAZAMIENTO`, los 8 marchando y peleando (como `_ejercito()`) | el del encuadre | 15 s |
| `poblado_rume` | demo | plaza del poblado, hacia (−11, 0, 15,4), con la penumbra puesta y los Rumes | normal | 10 s |
| `panoramica` | tutorial | vista libre «Contemplar», 4 s a la derecha y 6 a la izquierda (como `_panoramica()`) | cámara de vista | 10 s |

El caballero es invulnerable (`invulnerable_guion`) y la semilla es la del piloto. Antes de medir, 3 s de asentamiento
(en la panorámica, hasta que esté en `LIBRE`) para dejar fuera la compilación de sombreadores y las cargas.

### Columnas

ms medios · p99 · CPU de render · GPU · proceso · física (por fotograma y por tic) · draw calls · triángulos.

- **CPU de render:** `viewport_get_measured_render_time_cpu` + `get_frame_setup_time_cpu`, activando antes
  `viewport_set_measure_render_time`. **GPU:** `viewport_get_measured_render_time_gpu`.
- **Proceso y física: con marcas de tiempo propias** (`Time.get_ticks_usec`), no con `Performance.TIME_PROCESS` /
  `TIME_PHYSICS_PROCESS`. Según un resumen de `main.cpp` (Godot 4.7; no se ha visto el código literal), esos monitores
  dan el máximo de una ventana y «proceso» incluye el envío a render, así que `medir.gd` no vale para esto.
- Proceso: del inicio del proceso del árbol al final de los `_process` (animaciones incluidas), sin el dibujo ni la
  espera a la GPU. Física: desde `physics_frame` hasta el siguiente tic o el proceso (incluye el paso del motor).
- Las marcas se validan metiendo una espera activa de 3 ms en un `_process` y en un `_physics_process`: debe aparecer en
  su columna y en ninguna otra.

### Variantes (para saber la causa)

Cada una en un arranque nuevo, para que todas vean la misma secuencia:

| Variante | Qué hace (en memoria) | Qué aísla |
|---|---|---|
| `base` | nada | el juego como está |
| `sin_personajes` | oculta y desactiva caballero, enemigos y NPC (cámara aparte) | todo lo que cuestan |
| `ocultos` | solo los oculta | su dibujo |
| `sin_animar` | `AnimationMixer.active = false` | su animación |
| `sin_sombras` | quita las sombras de las luces | las sombras |
| `media_resolucion` | `scaling_3d_scale = 0.5` | carga de píxel de la GPU |

### Pasadas y tandas

- Exportado (plantilla release): 6 variantes × 5 puntos × 3 pasadas. Es la tabla que manda.
- Editor (binario de Godot, depuración): `base` × 5 puntos × 3 pasadas.
- Gráfica integrada (`--gpu-index`, comprobando el nombre del adaptador): `base` × 5 puntos × 1 pasada, exportado,
  tabla aparte; informativa, no cuenta para el 10 %. La CPU sigue siendo la 7800X3D.
- Las pasadas se intercalan (todos los puntos de la pasada 1, luego la 2…). Duración estimada: unos 40 min.

### Criterios del informe

| Parámetro | Valor inicial | ¿Ajustable? |
|---|---|---|
| Diferencia entre pasadas, (máx − mín) / mediana | < 10 % en cada columna de `base`; en tiempos de menos de 2 ms vale ≤ 0,2 ms | sí |
| Limita la GPU | `media_resolucion` baja los ms medios ≥ 15 % | sí |
| Limita la CPU | baja < 5 % y proceso + física + CPU de render > GPU | sí |
| Mixto | cualquier otro caso (se explica) | — |
| «Son los personajes» | `sin_personajes` ahorra ≥ 30 % de los ms medios | sí |

Se informa la mediana de las tres pasadas y su diferencia. Si algo no baja del 10 %, se alarga la ventana y se repite; si
sigue sin bajar, se dice cuál y por qué, sin maquillarlo.

### Casos límite

- **Equipo ocupado:** el lanzador no arranca si hay otro proceso de Godot (editor incluido) o el puerto de turno de la
  batería (47831, `ejecutar.gd`) está cogido, y lo retiene mientras mide. Álvaro cierra Godot antes de la tanda.
- **Ventana:** sin bordes, 1920×1080, vsync apagado y `Engine.max_fps = 0`; se apunta la cabecera (CPU, GPU, controlador,
  plan de energía, versión y commit).
- **Exportado:** `res://` es de solo lectura; el resultado se escribe en la ruta de `--salida=`.
- **Montaje fallido** (no hay 10 en la cámara, el ejército no llega a marchar, la panorámica no abre): ese dato se
  marca como inválido y el lanzador sale con error.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| «Santuario con diez enemigos» | cámara de la llama | santuario de Elanda (más de diez y repartidos); los dos | Álvaro |
| Exportado | descargar las plantillas oficiales (> 1 GB) | instalarlas él; no medir exportado | Álvaro |
| Equipo modesto | pasada extra con la integrada | solo la RTX 4060 | Álvaro |
| Proceso y física | marcas propias | monitores de Godot (ver «Columnas») | Claude |
| Causa | variantes, un arranque por cada una | solo comparar CPU y GPU (no dice si son los personajes) | Claude |
| Guiones | dos nuevos manuales con un medidor común | ampliar los actuales (mezclan comprobación y medida; falta el poblado) | Claude |

## Impacto en lo existente

- `aldea_rendimiento` y `tutorial_rendimiento` no cambian. `medir.gd` queda como histórico.
- `pruebas.bat extra` correrá también los dos guiones nuevos; sin argumentos hacen una vuelta corta (`base`, una vez).
- `prueba_salud` exige ficha y fila de `cobertura.txt` para cada archivo nuevo.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/pruebas/piloto/medidor.gd` (nuevo) | marcas, columnas y variantes |
| `juego/pruebas/guiones/base_rendimiento.gd` (nuevo) | `aldea` y `poblado_rume`; `--punto=`, `--variante=`, `--salida=` |
| `juego/pruebas/guiones/tutorial_base_rendimiento.gd` (nuevo) | `camara_llama`, `ejercito`, `panoramica` |
| `juego/pruebas/rendimiento/lanzar.gd` y `resumen.gd` (nuevos), `rendimiento.bat` (raíz) | turno, exportar, lanzar, medianas, veredicto y tablas |
| `juego/pruebas/unitarias/prueba_rendimiento.gd` (nuevo) | medianas, diferencia y veredicto |
| `juego/export_presets.cfg` (nuevo) | ajuste Windows que incluye `pruebas/`; salida en `juego/export/` (ya ignorada) |
| `juego/pruebas/ejecutar.gd` | `MANUALES` |
| `juego/pruebas/cobertura.txt` | filas nuevas |

Fuera del repo: plantillas en `%APPDATA%\Godot\export_templates\4.7.2.stable\`, de la publicación oficial de Godot.

## Conocimiento

- **Leer para implementar:** `ia/conocimiento/estructura/pruebas.md`, `ia/conocimiento/estructura/herramientas.md`.
- **Actualizar o crear al terminar:** `pruebas.md` (medidor, guiones, lanzador, unitaria), `herramientas.md`
  (plantillas, exportar, `rendimiento.bat`).
- **Corregido durante el refinado:** nada.

## Arte y sonido

No aplica.

## Plan de implementación

1. `medidor.gd` y la validación de las marcas con la espera de 3 ms.
2. Los dos guiones con los cinco puntos y las variantes; una foto por punto y variante para ver que se mide lo que toca.
3. `resumen.gd` con su unitaria y `lanzar.gd` con el turno y la comprobación de equipo libre.
4. Plantillas y `export_presets.cfg`; comprobar que el exportado corre un punto y escribe su resultado.
5. Pedir a Álvaro que cierre Godot y lanzar la tanda.
6. Informe en `recursos/informe.md`: tabla por punto, veredicto y conclusión sobre los personajes. Parar ahí.
7. Actualizar el conocimiento.

## Criterios de aceptación

- [x] **CA1** — Proceso y física miden lo que dicen · *espera de 3 ms en cada uno, visible solo en su columna (± 0,5 ms)*
  - _Aldea con ventana: `espera_proceso` sube proceso de 2,61 a 5,57 ms; `espera_fisica`, la física por tic de 2,23 a 5,22._
- [x] **CA2** — Una tabla por cada uno de los cinco puntos con todas las columnas, en editor y exportado · *`informe.md`*
- [ ] **CA3** — Las tres pasadas de `base` difieren < 10 % (regla de «Criterios del informe») · *el resumen lo marca*
  - _Ms medios sí (≤ 8,1 %). No: p99 de la cámara (exportado 28 %, editor 23 %) y del ejército en el editor (31 %);
    física por fotograma en el editor, cámara 12 % y ejército 11 %. Álvaro lo acepta así (2026-12-25)._
- [x] **CA4** — Cada punto dice CPU, GPU o mixto y cuánto pesan los personajes · *`informe.md`; unitaria del veredicto*
- [x] **CA5** — El lanzador se niega con otro Godot abierto o el turno cogido · *probarlo abriendo uno*
  - _Con el editor abierto lo lista y sale con 1; con el puerto 47831 cogido, igual._
- [ ] **CA6** — Cada punto y variante enseña lo que debe · *fotos, las ve Álvaro*

## Pruebas

**Bloques:** `pruebas.bat cambios` (humo y lo que elija por lo cambiado). Unitaria nueva `prueba_rendimiento`; se valida
rompiendo la mediana y el umbral del veredicto. Guiones nuevos (manuales): es necesario crearlos porque ninguno cubre los
cinco puntos ni las variantes.

## Riesgos

- El p99 puede no bajar del 10 % en puntos con pelea en tiempo real (la secuencia varía con los ms de cada fotograma).
- El exportado puede fallar donde el editor no (rutas `res://`, archivos fuera del paquete): se arregla solo en `pruebas/`;
  si el fallo es del juego, se avisa a Álvaro.
- La integrada (2 unidades de cómputo) es un sustituto tosco de un equipo modesto.

## Preguntas abiertas

- (Ninguna.)

## Historial

- 2026-12-24 — creada.
- 2026-12-24 — primera tanda no válida (el caballero moría en la cámara: la entrada del mago apaga la invulnerabilidad) y
  p99 de aldea y cámara por encima del 10 %: ventanas de esos dos puntos de 10 a 30 s.
- 2026-12-25 — segunda tanda. En la cámara los nueve esqueletos se exigen al empezar, no al acabar (alguno cae en 30 s).
- 2026-12-25 — implementada. Álvaro acepta el p99 tal como está (CA3 queda sin marcar); CA6, las fotos, a su revisión.
