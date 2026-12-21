# Kit de decorado de poblado

- **Tarea:** `kit-poblado`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-21 · **Última revisión:** 2026-12-21

## Petición original

> Objetos de decorado para las aldeas que den sensación de lugar habitado sin bajar los fotogramas. Lee la ficha
> arte_reglas, la ficha acabado_visual y juego/tasks/aldea-v2/SPEC.md (si existe), y mira cómo están montados el kit de
> arte/escenario/drazgo/ y la Vegetacion de los tramos del tutorial.
>
> Objetivo: que la aldea parezca vivida, con historias pequeñas, y que siga yendo a ≥ 60 fps a 1080p.
>
> Antes de modelar nada, mide la aldea actual en los tres zooms: tiempo de fotograma (con vsync desactivado), draw calls,
> triángulos y memoria de vídeo. Esos números son la línea base.
>
> Alcance, en arte/escenario/poblado/, generado por script como los demás kits:
> - Pequeñas (≤ 150 triángulos): cesta, cántaro, taburete, herramientas apoyadas, haz de leña, piedras sueltas, matas de hierba.
> - Medianas (≤ 500): barril, pila de leña, banco, saco apilado, valla (tramo entero y roto), poste indicador, abrevadero, tajo con hacha.
> - Grandes (≤ 1.500): carro volcado o aparcado, puesto de mercado vacío, telar u horno de pan.
> - Agrúpalas en 5 o 6 composiciones (rincón del leñador, puesto, patio de casa, etc.) para que no parezcan esparcidas al azar.
>
> Reglas de rendimiento (obligatorias): un solo material compartido para todo el kit, con color por vértice, sin texturas
> propias; escenario.gdshader o uno compatible, para que las piezas ganen color con la aldea (aldea-ilumina); las piezas
> repetidas, con MultiMeshInstance3D; sin luces nuevas, sin partículas y sin animaciones ni _process por objeto; las
> pequeñas no proyectan sombra ni tienen colisión; en medianas y grandes, colisión de caja simple, solo si se puede chocar
> con ellas; visibility_range en las pequeñas, comprobando que no se vean aparecer en ningún zoom; como máximo 40.000
> triángulos y 30 draw calls más que la línea base en la aldea.
>
> Reglas de juego y lectura: paleta fría y apagada, nada blanco puro (es de la esperanza); ninguna pieza se puede
> confundir con las vasijas o cajas que se rompen; no tapan pasillos, puestos de guardia, el corro de la estatua, el
> camino a la pira ni los sitios reservados para aldea-ilumina; nada importante queda oculto con la cámara isométrica.
>
> Primero enséñame una hoja de vistas del kit y una composición en el juego desde la cámara, y espera mi visto bueno
> antes de poblar la aldea.
>
> Hecha cuando: veo la escena de muestra y la aldea decorada, con fotos en los tres zooms en arte/previews/poblado/; una
> tabla con las mediciones antes y después; ≥ 60 fps; el recorrido de la aldea sigue sin atascos; y doy el visto bueno.

**Aclaraciones de Álvaro (2026-12-21):** `aldea-v2` y `aldea-ilumina` **no existen todavía**: los objetos son para
incluirlos en la aldea más adelante. Aun así, en esta tarea se hace el kit **y** se decora la aldea actual de la demo,
como banco de pruebas y medida real.

## Resumen

Un kit de decorado rural hecho por script, con un único material de color por vértice, organizado en composiciones
reutilizables. Con él se sustituyen las primitivas equivalentes de la aldea de la demo (`PobladoAldea`) y se añaden las
composiciones, sin pasar de los presupuestos de rendimiento.

## Experiencia de juego buscada

La aldea parece vivida: cada rincón cuenta a qué se dedica alguien (quien corta leña dejó el hacha clavada; una valla
rota; un carro descargado; un telar a medias). Se lee como fondo: no llama más que los vecinos, no se confunde con lo que
se rompe o se usa, y no estorba al andar.

## Alcance

- **Incluye:**
  - Medición de la línea base **antes de modelar**.
  - El kit (`arte/escenario/poblado/`), su sombreador y el constructor de composiciones.
  - 6 composiciones reutilizables, definidas como datos.
  - Sustituir en `PobladoAldea` las primitivas con equivalente en el kit y colocar las composiciones.
  - Hoja de vistas, fotos en los tres zooms y tabla de mediciones antes y después.
- **No incluye:**
  - Diseñar la aldea futura (`aldea-v2`), estatua, pira ni `aldea-ilumina` (solo se deja un parámetro preparado).
  - Cambiar casas, pozo, estanque, huerto, ovejas, fragua, yunque, horno, farolillos, espantapájaros, cartel ni muros.
  - Vecinos, rutinas, puestos (`PUESTOS`) y vasijas o cajas rompibles: no se mueven.
  - Piezas rompibles o interactuables, cajas de madera, luces, partículas, animaciones, `_process`, texturas propias.
  - Decorar el poblado Rume, el trono o el tutorial.

## Diseño

### Piezas (20)

| Grupo | Tope de triángulos | Piezas |
|---|---|---|
| Pequeñas | 150 | `cesta`, `cantaro`, `taburete`, `herramientas` (apoyadas), `haz_lena`, `piedras`, `mata` |
| Medianas | 500 | `barril`, `pila_lena`, `banco`, `sacos`, `valla`, `valla_rota`, `poste`, `abrevadero`, `tajo` (con hacha), `mesa` |
| Grandes | 1.500 | `carro` (aparcado), `puesto_mercado` (vacío; toldo en dos colores), `telar` |

`mesa` no estaba en la petición: hace falta para sustituir las de la taberna.

**Lectura frente a lo rompible:** ningún cajón. El `cantaro` lleva asa y cuello estrecho, mide ≤ 0,30 m, es de barro
gris pizarra (no el terracota `#9A5A3C` de la vasija) y va siempre arrimado a una pieza mayor, nunca solo en el paso.

### Medidas de contacto (los vecinos ya las usan; se conservan)

| Pieza | Medida (m) | Choque |
|---|---|---|
| `banco` | 1,1 × 0,34; asiento con la cara de arriba a 0,20; respaldo detrás | no (se sientan) |
| `taburete` | radio 0,14, alto 0,28 | no |
| `mesa` | tablero 1,0 × 0,6, cara de arriba a 0,66 | caja 0,9 × 0,62 × 0,5 |
| `tajo` | radio 0,32, alto 0,38 | caja 0,54 × 0,38 × 0,54 |
| `barril` | radio 0,24, alto 0,50 | caja 0,41 × 0,5 × 0,41 |
| mostrador de `puesto_mercado` | 1,8 × 0,55 × 0,7; toldo a 1,5 | caja del mostrador |
| `valla` | alto 0,6; largueros a 0,22 y 0,45 | no (como el corral hoy) |

### Composiciones (6)

Posiciones orientativas sobre la aldea actual (x ±21, z −28,5…−16,5); se ajustan con las fotos.

| Composición | Dónde | Piezas principales | Qué cuenta |
|---|---|---|---|
| `lenador` | tajo, (−14,5, −18,5) | tajo, pila de leña, haces, herramientas, piedras | Leña a medio apilar |
| `taberna` | (6…11, −27…−23) | mesas, taburetes, barriles, cántaros | Una mesa recién dejada |
| `mercado` | (13…19, −23) | dos puestos, cestas, sacos, barril | Género a medio descargar |
| `corral_huerto` | (−20…−16, −24…−17) | vallas (una rota), abrevadero, sacos, herramientas | La oveja que se escapa |
| `patio` | junto a una casa | banco, telar, cesta, cántaro, matas | Labor a medias |
| `camino` | junto a la entrada, fuera del paso | carro, poste indicador, piedras, matas | Alguien acaba de llegar |

Los cuatro bancos de `PUESTOS` pasan a ser la pieza `banco`, en el mismo sitio y con el mismo giro.

### Zonas que quedan libres

| Zona | Regla |
|---|---|
| Paso de la entrada a la salida, de (−1,5, −16,5) a (0, −28,5) | banda de 2,4 m sin piezas medianas ni grandes |
| Pozo (0, −22,5) | radio 2,5 m sin piezas con choque |
| Puestos de guardia | radio 1,2 m libre |
| Resto de `PUESTOS` | radio 0,6 m libre, salvo la pieza que usa ese puesto (tajo, mesa, banco, mostrador) |
| Vasijas y cajas rompibles de la aldea | ninguna pieza a menos de 1,2 m |
| Cámara (azimut 45°: mira desde +X, +Z) | nada de más de 0,8 m de alto en los 1,5 m por el lado de la cámara de un puesto o un rompible |

El corro de la estatua, el camino a la pira y los sitios de `aldea-ilumina` no existen aún: no hay nada que respetar.

### Construcción y rendimiento

- Cada `.glb` es una malla con **un solo material** y el color (con la oclusión horneada) en el vértice. En Godot, todas
  las piezas usan **un único `ShaderMaterial`** guardado en `Recursos`.
- `poblado.gdshader`: color = vértice; grano y mugre triplanar con `ruido.png` (como `escenario.gdshader`);
  `#include "res://arte/shaders/no_tapar.gdshaderinc"`; uniforme `ganado` (0…1, **0 por defecto**; a 1, saturación ×1,35).
  `escenario.gdshader` no sirve tal cual: no lee el color del vértice.
- **Fundido por composición:** al construir, las piezas de cada composición se juntan en una malla sin sombra (pequeñas)
  y otra con sombra (medianas y grandes). Las mallas fundidas van a `Recursos.obtener()`.
- **`MultiMeshInstance3D`** solo para lo muy repetido: `mata`, `piedras` y `valla`.
- Los choques son cajas (`Capas.ESCENARIO`), aparte de la malla.
- `visibility_range_end` = 55 m en lo pequeño. La cámara es ortográfica, a 30 m, con alto visible de 6,5 / 8,5 / 11 m, y
  lo de fuera de pantalla ya se descarta: este rango casi no ahorra nada; se pone holgado para que nada aparezca de golpe.

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| `ganado` | 0 | sí | `poblado.gdshader` / material en `KitPoblado` |
| Rango de visión de lo pequeño | 55 m | sí | `KitPoblado` |
| Tope del kit en la aldea | 40.000 triángulos y 30 draw calls | no | criterio de aceptación |

### Casos límite

- Muerte, reinicio del mundo y pausa: el decorado es estático, no se entera.
- Vecino huyendo o yendo a su puesto contra un choque nuevo: no puede quedarse enganchado (CA6).
- Bolas de fuego, flechas y golpes: chocan con las cajas como con cualquier escenario; no rompen nada del kit.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Alcance | Kit + aldea actual | Solo kit y muestra: sin medida real | Álvaro |
| Primitivas equivalentes | Sustituirlas | Convivir: duplicados y dos estilos | Álvaro |
| Draw calls | Fundir por composición; MultiMesh en lo muy repetido | MultiMesh para todo: ~20 órdenes más sombras, pegado al tope | Álvaro |
| Sombreador | `poblado.gdshader` compatible | `escenario.gdshader`: ignora el color por vértice | Claude |
| Pieza grande opcional | Telar | Horno de pan: ya hay uno | Claude |
| Carro | Aparcado | Volcado: estorba más y pide contar un percance que la aldea no tiene | Claude |
| Color de `aldea-ilumina` | Un uniforme `ganado` sin usar | Diseñarlo ahora: esa tarea no existe | Claude |
| Composiciones | Datos + constructor, en coordenadas locales | `.tscn` por composición: menos fácil de fundir y de probar | Claude |
| 60 fps en la aldea | El kit no empeora; los vecinos, en tarea aparte | Meter aquí el aligerado de vecinos: la tarea crece mucho | Álvaro |

## Impacto en lo existente

- Los límites de 40.000 triángulos y 30 draw calls se miden contra la línea base, pero al quitar primitivas la diferencia
  puede salir negativa y ocultar el coste del kit. Por eso se miden **además** con el kit visible y oculto, y los topes se
  cumplen de las dos formas.
- La aldea ya iba a ~80 fps con los 21 vecinos (margen de unos 4 ms).
- `tutorial.tscn` no cambia.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `arte/escenario/poblado/poblado_v1.py` (nuevo) | Una función por pieza, `construir()`, `medir()`, `hoja()`, como `drazgo_v1.py` |
| `arte/exportados/poblado/`, `juego/arte/poblado/` (nuevos) | `poblado_<id>_v1.glb`; `.import` con `importar_personaje.gd` |
| `juego/arte/shaders/poblado.gdshader` (nuevo) | Ver arriba |
| `juego/scripts/escenario/composiciones_poblado.gd` (nuevo) | Datos puros: piezas, posiciones locales, choques |
| `juego/scripts/escenario/kit_poblado.gd` (nuevo) | Material único, fundido, MultiMesh, choques |
| `juego/scripts/escenario/poblado_aldea.gd` | `_lenera()`, `_corral()`, `_taberna()`, `_mercadillo()`, `_banco()`: fuera las primitivas sustituidas; colocar composiciones |
| `juego/pruebas/guiones/aldea_rendimiento.gd` (nuevo, manual) | Mediciones y fotos; alta en `MANUALES` de `ejecutar.gd` |
| `juego/pruebas/guiones/poblado.gd`, unitarias `prueba_modelos` y `prueba_mapas_ruinas_escenario`, `cobertura.txt` | Comprobaciones nuevas |

## Conocimiento

- **Leer para implementar:** `estructura/arte_reglas.md` (obligatoria), `estructura/arte.md` («Escenario», «Comandos»),
  `estructura/escenario_niveles.md` (`poblado_aldea.gd`), `estructura/pruebas.md`, `mecanicas/acabado_visual.md`,
  `mecanicas/niveles_demo.md`, `mecanicas/npc.md` (rutinas y puestos).
- **Actualizar al terminar:** `estructura/arte.md` (kit poblado y sombreador), `estructura/escenario_niveles.md` (los dos
  scripts nuevos y `PobladoAldea`), `estructura/pruebas.md` (guion manual), `mecanicas/acabado_visual.md` (material del
  poblado, `ganado`, medidas), `mecanicas/niveles_demo.md` (aldea); palabras clave «poblado, kit, decorado, composición».
- **Corregido durante el refinado:** nada.

## Arte y sonido

- Low-poly suavizado como el resto; referencia de montaje: `arte/escenario/drazgo/drazgo_v1.py` y `fundir()` de
  `poblado_rume_v1.py`.
- Paleta fría y apagada: maderas grisáceas, piedra azulada, paja y telas desvaídas; ningún canal por encima de 0,90.
- Sin animaciones (no hay holguras que medir) y sin sonidos.

## Plan de implementación

1. **Línea base, antes de modelar.** Guion `aldea_rendimiento`: 1920 × 1080 con ventana, vsync desactivado y sin tope de
   fps; tres sitios (oeste (−15, 0, −21), centro (0, 0, −22), este (13,5, 0, −22)) × tres zooms, con los 21 vecinos; 5 s
   por combinación: ms medios, percentil 99, draw calls, triángulos y memoria de vídeo. Guarda
   `juego/tasks/kit-poblado/recursos/mediciones_antes.txt` y las fotos `antes_*` en `arte/previews/poblado/`.
2. Script del kit: las 20 piezas, `.glb` y `arte/previews/poblado/hoja_kit.png` con la cuenta de triángulos.
3. `poblado.gdshader`, `KitPoblado`, `ComposicionesPoblado` y las pruebas unitarias.
4. Composición `lenador` puesta en la aldea; fotos en los tres zooms.
5. **PARAR:** enseñar la hoja del kit y la composición, con sus medidas. **Esperar el visto bueno de Álvaro.**
6. Las otras cinco composiciones y la sustitución de primitivas.
7. Comprobaciones del guion `poblado`, `aldea_rendimiento` «después», fotos en los tres zooms y tabla antes/después.
8. Actualizar el conocimiento; `pruebas.bat cambios` en verde.

## Criterios de aceptación

- [x] **CA1** — Existe la línea base tomada antes de crear el primer `.glb`. · `mediciones_antes.txt`
- [x] **CA2** — Cada pieza respeta su tope (150 / 500 / 1.500), tiene un solo material, color por vértice sin textura y
  ningún canal > 0,90. · unitaria `prueba_modelos`
- [x] **CA3** — Álvaro aprueba la hoja del kit y la composición de muestra antes de poblar. · Álvaro — aprobado el 2026-12-21.
- [x] **CA4** — El kit no empeora los fps: con los vecinos quietos, añade como mucho 1 ms medio en los nueve puntos. La aldea ya no llega a 60 fps sin él; aligerar a los vecinos es otra tarea. · `aldea_rendimiento`
- [x] **CA5** — El kit suma ≤ 40.000 triángulos y ≤ 30 draw calls, tanto contra la línea base como con el kit visible u
  oculto (cifras del motor, sombras incluidas). Tabla antes/después con ms, draw calls, triángulos y memoria de vídeo. ·
  `aldea_rendimiento`
- [x] **CA6** — Sin atascos: el caballero cruza la aldea de la entrada a la salida y va a cada composición; todos los
  vecinos llegan a sus puestos y nadie sale de la aldea. · guion `poblado`
- [x] **CA7** — Se respetan las zonas libres y los rompibles. · unitaria `prueba_mapas_ruinas_escenario` sobre
  `ComposicionesPoblado`
- [x] **CA8** — Un solo material en todo el kit; sin luces, partículas ni `_process`; las pequeñas sin sombra ni choque. ·
  guion `poblado`
- [x] **CA9** — Nada aparece de golpe ni tapa algo importante en ningún zoom; nada se confunde con lo rompible. · fotos en
  `arte/previews/poblado/` y Álvaro jugando
- [x] **CA10** — Álvaro da el visto bueno a la aldea decorada. · Álvaro

## Pruebas

| Prueba | Se rompe a propósito |
|---|---|
| `prueba_modelos` (topes, material, color) | bajar un tope por debajo de una pieza; pintar un vértice de blanco |
| `prueba_mapas_ruinas_escenario` (zonas libres) | mover el carro al paso |
| guion `poblado` (atascos, material, sombras) | un choque delante de un puesto; sombra en una pequeña |
| `aldea_rendimiento` (manual: solo mide, por eso es un guion nuevo) | — |

## Riesgos

- La aldea es pequeña (42 × 12 m) y tiene ocho casas: puede que no quepan seis composiciones sin recargar. Se prefiere
  menos piezas por composición a invadir pasos.
- Los vecinos van en línea recta a sus puestos: un choque nuevo puede engancharlos.
- Al fundir, el `no_tapar` actúa por fragmento; comprobar que sigue bien con las mallas grandes.

## Preguntas abiertas

- (Ninguna.)

## Historial

- 2026-12-21 — creada y aprobada por Álvaro.
- 2026-12-21 — la línea base no llega a 60 fps (los 21 vecinos); Álvaro cambia CA4 y aprueba la muestra.
- 2026-12-21 — implementada. Evidencia: `recursos/tabla.md`, `recursos/mediciones_*.txt`, fotos en `arte/previews/poblado/`, unitarias y guion `poblado`. Batería completa: 55 de 56 guiones; `esperanza_enemigos` falló una comprobación con el PC cargado y pasa sola dos veces. Álvaro da el visto bueno a la aldea decorada (CA9, CA10).
