# Que el mirador muestre la panorámica de Lordania definitiva (y no la provisional)

- **Tarea:** `arreglo-panoramica`
- **Estado:** implementada
- **Creada:** 2026-12-21 · **Última revisión:** 2026-12-21

## Petición original

> Aplica el arreglo. EL objetivo es que al llegar al mirador, se vea la panorámica y no la provisional.

(Contexto: tras fusionar `arte-panoramica-lordania`, el mirador seguía mostrando las siluetas provisionales de
`t4-panoramica`. Álvaro eligió el alcance «telones + luces + Aullido».)

## Resumen

Las capas `c2…c5.png`, `aullido.png` y `luces.json` de `juego/arte/panoramica/` ya están en `main`, pero ningún script
las usa: `TelonPanoramica` busca `telon_c<N>.png` (no existe) y cae a la malla de siluetas; además su malla «con arte»
asume otro rango vertical y otro reparto de filas que el del arte. Esta tarea enchufa el arte: nombres, mapeo vertical,
luces desde `luces.json` y el Aullido desde `aullido.png`, con pruebas que habrían cazado el fallo.

## Experiencia de juego buscada

Al llegar al mirador y empezar el plano de cine, el fondo es la Lordania modelada (cordilleras con bruma, el castillo de
Galen Lorian, la Catedral con su Aullido, el poblado con sus luces calientes), no manchas planas de color. No se ve
ninguna costura, ni hueco bajo el horizonte, ni salto de carga apreciable al empezar el plano.

## Alcance

- **Incluye:**
  - Telones C2–C5 con la textura `c<N>.png` (nombres del arte; **no** se renombran los PNG).
  - Mapeo correcto: sector −120°…+75° × −15°…+30,24°, filas lineales en tan(elevación).
  - Luces lejanas desde `luces.json` (69 entradas: titileo, color, intensidad, humo y neblina).
  - El Aullido con `aullido.png` (forma) animado por el sombreador.
  - Pruebas: que los archivos existan con el nombre que se carga, y que se use el arte y no las siluetas.
  - Fichas y contrato de `t4-panoramica` al día.
- **No incluye:** regenerar o retocar el arte (`panoramica.py`), la luna y las estrellas (`&"cielo"` sigue procedural),
  la cámara y el guion del plano, C1 (copas reales), cargar por proximidad o cachear (solo si la medida lo exige:
  ver Riesgos). Las siluetas provisionales **se quedan** como respaldo si faltase una textura.

## Diseño

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Textura de cada capa | `res://arte/panoramica/c2.png` … `c5.png` (`capa.to_lower()`) | no (nombres fijados por el arte) | `TelonPanoramica.ruta_textura()` |
| Sector horizontal | −120°…+75° (195°), 4096 px, lineal en el rumbo | no (§5.6) | `MapaPanoramica.ARCO_*` |
| Elevación del borde inferior del arte | −15° | no (viene de `siluetas.json: rango.el_bajo`) | `MapaPanoramica.ARTE_ELEV_MIN` (nueva) |
| Elevación del borde superior del arte | `atan(tan(−15°) + 1024/(4096/rad(195°)))` ≈ **30,24°** | no (derivada) | `MapaPanoramica.ARTE_ELEV_MAX` (nueva, calculada) |
| Reparto de filas | lineal en **tan(elevación)** (cilindro verdadero), no en el ángulo | no | `TelonPanoramica._malla_con_arte()` |
| Telones provisionales | −25°…+30° lineal en el ángulo | — | siguen igual (respaldo) |
| Luces | las de `res://arte/panoramica/luces.json` | — | `MapaPanoramica.luces()` |
| Aullido | `aullido.png` (mismo sector y rango que las capas) en el radio de C3 × 0,99 | sí (alfa, deriva) | `Panoramica._construir_aullido()` + `aullido.gdshader` |

- **Malla con arte:** columnas cada 5° (39) y, en vertical, filas por **tan**: para la fila `j` de `N` (≥ 24, para que el
  error de interpolar lineal entre vértices sea inapreciable), `t = tan_alto − (j/N)·(tan_alto − tan_bajo)`,
  `elevación = atan(t)`, `v = j/N`. Textura con `repeat` desactivado (borde sujeto) y filtro lineal con mipmaps si el
  importador los trae.
- **Luces desde el JSON:** cada entrada → una instancia del `MultiMesh` actual en `rumbo/elevacion` de su `capa`
  (`radio·0,995`), color = `color`, tamaño en grados = `radio_px` convertido con los 4096 px / 195° (≈ 21 px/°),
  `titila`/`periodo` → fase y frecuencia (`2π/periodo`; las que no titilan, frecuencia 0). `intensidad` multiplica el
  alfa del color por instancia. `tipo: humo` y `tipo: neblina`: mismo billboard, pero más grande, tenue (intensidad ≤ 0,35)
  y **sin titileo**; si el sombreador no puede, se separan en un segundo `MultiMesh`. Ninguna luz es blanco puro.
  `MapaPanoramica.LUCES` (la tabla generada) desaparece: lo que decide dónde van las luces es el arte.
- **Aullido:** la malla del sector (la misma `_malla_con_arte()`, factorizada para no duplicar) con material de
  `aullido.gdshader`: `ALPHA = forma.a · (0,75 + 0,25·ruido derivando) · alfa`; el ruido sigue siendo la textura pequeña
  actual; `forma` = `aullido.png`. El quad y la constante `MapaPanoramica.AULLIDO` se eliminan si nada más los usa.
  `render_priority` por encima de C3 (hoy 5; vale).
- **Carga:** las cinco texturas se cargan en `construir()` (perezoso, al empezar el plano), no al arrancar el juego.

### Casos límite

- Falta una `c<N>.png` (por ejemplo, un export sin ella): ese telón usa siluetas, sin error ni aviso en consola de
  Godot; la prueba de salud del arte sí falla (ver Pruebas).
- `luces.json` ausente o con una entrada de capa desconocida: **error claro en la prueba**, y en el juego se cae a
  «sin luces» (no a las antiguas).
- Repetir con «Contemplar»: las mallas y materiales vienen de `Recursos.obtener()`: no se reconstruyen ni se duplican.
- Cerrar el juego durante el plano: sin fugas (las texturas son recursos cargados, no `static`).

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Nombre de los archivos | Cambiar el cargador a `c<N>.png` | Renombrar los PNG a `telon_c<N>.png`: rompería el `.import` y la salida de `panoramica.py`, que es la fuente de verdad | Claude |
| Alcance | Telones + luces + Aullido | Solo telones, o telones + luces: dejarían luces y Aullido descolocados sobre el arte nuevo | Álvaro |
| Mapeo vertical | Filas lineales en tan, −15°…+30,24° | Mantener −25°…+30° lineal: estiraría el arte y desplazaría lugares ~5° | Claude |
| Siluetas provisionales | Se conservan como respaldo | Borrarlas: nada que mostrar si falla la carga | Claude |
| Luces | Leer `luces.json` en ejecución (`load() as JSON`) | Copiarlas a una constante GDScript: dos fuentes de verdad | Claude |

## Impacto en lo existente

- `t4-panoramica` (implementada) fijó el contrato `telon_c<N>.png` y −25°…+30°; el arte salió con `c<N>.png` y
  −15°…+30,24°. Manda el arte (sus nombres y su rango se fijaron con el visto bueno de Álvaro); se anota en el SPEC de
  `t4-panoramica` («Arte y sonido») que el contrato final es el de esta tarea.
- `prueba_guion_panoramica` comprueba «40 cálidas en el poblado» sobre `MapaPanoramica.luces()`: se mantiene la intención
  (40 luces cálidas en C2, ninguna blanca) sobre los datos del JSON.
- El criterio CA9 de `arte-panoramica-lordania` («con `t4_panoramica` cuando exista») se cierra aquí con las capturas.
- No hay otras tareas abiertas que toquen estos archivos (`t4-panoramica`, `t4-atmosfera` y `arte-panoramica-lordania`
  están implementadas y fusionadas).

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/scripts/escenario/telon_panoramica.gd` | `ruta_textura()` → `c<N>.png`; `_malla_con_arte()` con rango del arte y filas por tan (parametrizable para reusarla en el Aullido); propiedad `con_arte: bool` |
| `juego/scripts/escenario/mapa_panoramica.gd` | `ARTE_ELEV_MIN/MAX`; `luces()` lee el JSON; se quitan `LUCES` y `AULLIDO` si quedan sin uso |
| `juego/scripts/escenario/panoramica.gd` | `_construir_luces()` (tamaño, intensidad, humo/neblina), `_construir_aullido()` (malla del sector con `aullido.png`), `_material_aullido()` |
| `juego/arte/shaders/aullido.gdshader` | `uniform sampler2D forma`; alfa = forma × ruido |
| `juego/arte/shaders/luces_lejanas.gdshader` | solo si hace falta para intensidad/humo |
| `juego/pruebas/unitarias/prueba_guion_panoramica.gd` | comprobaciones nuevas (ver Pruebas) |
| `juego/pruebas/escenarios/…t4_recorrido` (el guion que ya pasa por el plano) | comprobar `con_arte` en los 4 telones y el Aullido; capturas A/B/C |
| `juego/pruebas/cobertura.txt` | solo si se toca un archivo sin línea |

## Conocimiento

- **Leer para implementar:** `ia/conocimiento/estructura/escenario_tramos.md` (sección «La panorámica del mirador»),
  `ia/conocimiento/estructura/arte.md` (líneas de `lordania/panoramica.py` y `juego/arte/panoramica/`),
  `ia/conocimiento/estructura/pruebas.md` (filas `prueba_guion_panoramica`, `t4_recorrido`, `tutorial_rendimiento`),
  `ia/conocimiento/mecanicas/acabado_visual.md` (telones, luces lejanas, Aullido).
- **Actualizar al terminar:** `escenario_tramos.md` (telón: nombres, rango, filas por tan; luces del JSON; Aullido con
  `forma`; `MapaPanoramica` sin `LUCES`/`AULLIDO`), `arte.md` (la línea «Aún no las usa ningún script» → quién las usa;
  tabla de sombreadores), `acabado_visual.md`, `pruebas.md`, y la nota de contrato en `juego/tasks/t4-panoramica/SPEC.md`.
- **Corregido durante el refinado:** nada (las fichas son correctas hasta que esta tarea cambie el código).

## Arte y sonido

No se genera arte nuevo. Se consumen `c2..c5.png` (RGBA 4096×1024), `aullido.png` y `luces.json`. Comprobar en el importador
que las PNG no llevan compresión con pérdida que ensucie la bruma (hoy: valores por defecto de Godot). Sonido: no aplica.

## Plan de implementación

1. **Prueba primero:** en la unitaria, `TelonPanoramica.ruta_textura()` de C2…C5 y `aullido.png` existen en disco
   (falla hoy), y la malla con arte tiene extremos −15° / +30,24° con `v` lineal en tan (falla hoy). Verlas fallar.
2. `ruta_textura()` → `c<N>.png`; `ARTE_ELEV_*`; `_malla_con_arte()` por tan; `con_arte`. Captura del mirador: los
   cuatro telones con arte.
3. Luces desde `luces.json` y su prueba (40 cálidas en el poblado, 3 en el cruce, 9 del pesquero, ninguna blanca, humo
   y neblina sin titileo). Captura.
4. Aullido con `aullido.png`; retirar quad, `AULLIDO` y `LUCES` si no los usa nadie. Captura.
5. Guion `t4_recorrido`: tras el plano, `con_arte` verdadero en cada telón y el Aullido con malla de sector; capturas
   de los encuadres A (t = 2,4 s), B (9,6 s) y C. Enseñarlas a Álvaro.
6. Medir: `pruebas.bat tutorial_rendimiento` (≥ 60 fps durante el plano) y el hipo al empezar el plano; si pasa de
   ~100 ms, pedir la carga con `ResourceLoader.load_threaded_request()` al entrar en el tramo (antes del trigger).
7. Romper a propósito (ver Pruebas), restaurar, `pruebas.bat cambios`.
8. Actualizar el conocimiento (sección «Conocimiento»).

## Criterios de aceptación

- [x] **CA1** — Los cuatro telones usan su `c<N>.png` y ninguno cae a siluetas · *Cómo se comprueba:* guion `t4_recorrido` (`con_arte`) y unitaria (los archivos existen con el nombre cargado) · OK: `t4_recorrido` (con_arte) y `prueba_arte_enchufado`
- [x] **CA2** — La malla cubre −120°…+75° × −15°…+30,24° con `v` lineal en tan · *unitaria `prueba_guion_panoramica`*
- [ ] **CA3** — Lugares reconocibles en su sitio (castillo, Catedral, poblado, bahía) y sin hueco ni costura bajo el horizonte · *capturas A/B/C; lo valida Álvaro*
- [x] **CA4** — Las luces salen de `luces.json` (69 entradas), posadas sobre el poblado/Catedral del arte, titilando las que `titila`; ninguna blanca pura · *unitaria + capturas*
- [ ] **CA5** — El Aullido toma su forma de `aullido.png`, se anima y se ve sobre la Catedral · *captura B + Álvaro jugando*
- [x] **CA6** — ≥ 60 fps durante el plano; sin salto perceptible al empezarlo · *`tutorial_rendimiento` (`extra`)* · OK: 180 fps medios, fotograma más lento 9,2 ms en el plano (1080p); construir el plano 203 → 51 ms con la precarga
- [x] **CA7** — Sin `ERROR` de Godot ni fugas al cerrar; archivos nuevos en su ficha · *`pruebas.bat cambios`, `prueba_salud`*

## Pruebas

- Unitaria `prueba_guion_panoramica` (ampliada, no se crea otra): existencia de los archivos de arte, extremos y reparto
  por tan de la malla, luces del JSON. Guion `t4_recorrido` (ampliado): `con_arte` y capturas.
- **Romper a propósito:** (a) renombrar `c3.png` → el guion/unitaria deben fallar; (b) poner de nuevo `ELEV_MIN = −25` en
  el mapeo → la unitaria debe fallar; (c) quitar una entrada de `luces.json` del poblado → la de «40 cálidas» falla.

## Riesgos

- **Memoria y carga:** cinco PNG de 4096×1024 son ≈ 80 MB de VRAM sin comprimir y un tirón al cargarlas al empezar el
  plano. Mitigación: carga en hilo antes del trigger si la medida pasa de ~100 ms; compresión VRAM solo si Álvaro acepta
  el cambio de aspecto de la bruma.
- **Borde inferior en −15°:** el provisional llegaba a −25°. Si por debajo del arte se ve el vacío entre telón y copas C1,
  se corrige subiendo el límite inferior de la cámara o prolongando el último píxel; se decide con la captura.
- **Luces del JSON vs titileo del sombreador:** puede obligar a tocar `luces_lejanas.gdshader`.

## Preguntas abiertas

- (Ninguna. Valores por defecto aceptados: humo y neblina sin titileo y tenues; siluetas como respaldo.)

## Historial

- 2026-12-21 — creada (alcance elegido por Álvaro: telones + luces + Aullido).
- 2026-12-21 — aprobada por Álvaro.
- 2026-12-21 — implementada. Desviaciones: prolongación de la malla de −15° a −40° repitiendo la última fila (hueco visible en el encuadre C); precarga en hilo (`distancia_precarga` 20 m) porque construir costaba 203 ms; neblina y humo del JSON sin `radio_px` (parche con rangos y radio por defecto). CA3 y CA5 los valida Álvaro jugando (capturas en `recursos/`).
- 2026-12-21 — ajuste tras probarla Álvaro: (1) «miopía»: el desenfoque lejano de `tutorial.tscn` (40 m) borraba los telones; `CamaraVista` lleva ahora sus propios atributos (desenfoque desde 1.500 m, cantidad 0,004). (2) La tormenta se veía fija: `aullido.gdshader` la retuerce en torbellino, la ondula, la hace respirar y le da relámpagos suaves. El guion `t4_recorrido` con `--capturas` saca dos fotos de la tormenta con la cámara quieta, 1,5 s aparte, y la comprobación de la duración por reloj de pared solo corre sin capturas.
