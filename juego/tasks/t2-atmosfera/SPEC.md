# Atmósfera, decorado y sonido del santuario de Elanda (tramo 2 del tutorial)

- **Tarea:** `t2-atmosfera`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-16 · **Última revisión:** 2026-12-16

## Petición original

> La atmósfera, el decorado y el sonido del tramo 2 del tutorial. Lee docs/niveles/tutorial_02_prompt.md §1, §6 y §8 (F6), y la ficha de acabado_visual; mira cómo lo hizo AtmosferaTutorial en el tramo 1 y reutilízalo.
>
> - Haces de luna, luces cálidas con parpadeo (sombras solo en la luna y en los braseros de lo alto de la escalinata), la luz violeta de los magos al conjurar y sus destellos visibles desde la terraza.
> - Partículas: luciérnagas, niebla de la hornacina, la niebla oscura del foso (que no se vea el fondo), brasas de la antesala, polvo de la puerta.
> - Vegetación: raíces sobre los muros, hiedra, árboles que salen de entre las losas y musgo en las juntas, con los sombreadores del tramo 1. Al subir, la niebla de altura se aclara.
> - Decorado: si kit-drazgo y estatua-elanda-variantes ya están, sustituye las primitivas por sus piezas; si no, deja preparado el cambio.
> - Audio: AudioStreamPlayer3D con nombre y sin sonido, y docs/niveles/tutorial_02_audio.md con la lista (todo CC0; no descargues nada sin preguntarme).
>
> Hecha cuando: el santuario se lee de noche sin forzar la vista; las estatuas, el balcón y la sala del foso se encuentran por la luz y el sonido; el tutorial entero, del campamento a ⑳, va a ≥ 60 fps a 1080p (guion tutorial_rendimiento ampliado). Fotos por beat en arte/previews/tutorial_02/.

## Resumen

Se viste el santuario, hoy en greybox, con el kit drazgo y las dos variantes de Elanda (ambos ya en `main`), y se le pone la noche: haces de luna, fuegos, partículas, vegetación, niebla por altura y emisores de sonido. Es la fase F6 de `docs/niveles/tutorial_02_prompt.md`. **No cambian enemigos, reglas, recorrido ni valores de combate.**

## Experiencia de juego buscada

Un lugar viejo y solemne de noche (§1 del prompt de nivel). Cada objetivo tira del jugador con una luz: la luna sobre las Elandas (respiro), el naranja apagado de los braseros (adelante), luciérnagas (desvíos) y un fogonazo naranja y violeta con una explosión apagada (el clímax, que se presiente pero no se ve). Cuanto más sube, menos niebla y más cielo. Blanco puro, solo la esperanza.

## Alcance

- **Incluye:** todo lo de la petición; `AtmosferaRuinas` nueva; extraer a una clase común lo reutilizable de `AtmosferaTutorial`; ampliar `tutorial_rendimiento`; guion `t2_atmosfera`; fotos por beat.
- **No incluye:** descargar audio; provisionales sintetizados nuevos; modelar o regenerar ningún `.glb`; el motivo del relieve (lo decide Álvaro; va el `panel_relieve` con su hueco); la zona del jefe; tocar la atmósfera o el aspecto del tramo 1 o de la demo; cambiar enemigos, triggers, puestos o valores de combate.

## Diseño

### Parada obligatoria: primero el atrio

**Decidido por Álvaro.** El primer entregable visual es **solo el atrio (②)**: arco y muros del kit, E1 con musgo, su haz de luna, luciérnagas de (14, 50,5), raíces en el arco, hiedra, musgo y el árbol de (18,2, 51,8). `/game-implement` saca la captura desde la cámara de juego, se la enseña y **para hasta que Álvaro diga que ese es el look**. Solo después sigue con el resto. Lo que corrija en el atrio se aplica a todos los beats. Anotar en `PROGRESO.md` que la parada se hizo y qué dijo.

### Decorado (primitivas → piezas)

| Hoy (`DecoradoRuinas`) | Pasa a ser | Choque |
|---|---|---|
| Arco (2 jambas + dintel), paso de ~5 m | `KitDrazgo.crear(&"arco")` **a tamaño real** (paso 4 m, 6 × 1 × 6,7 m), centrado en x = 12,5, z = 54,5 | El del kit |
| `MuroAtrio0/1` (fondo 1,4 m) | `muro_alto_4` / `muro_alto_2` / `muro_roto`, cubriendo de x = 5,5 al arco y del arco a x = 19,5, sin huecos | El del kit (fondo 1 m) |
| `Pilar0…9` (0,7 × 0,7 × 2,4) | `columna` **a escala 2/3** (≈ 0,9 × 0,9 × 2,4), mismas posiciones | Prisma del kit escalado (≈ 0,8 m de diámetro). Escalar la forma, no el `StaticBody3D` |
| `Columna0/1` del foso (cobertura, r 0,8, alto 1,6) | `columna_rota` a tamaño real | El del kit (r 0,8, alto 1,6): debe seguir parando las bolas |
| `MuroFoso0…7` | Piezas de muro alto o bajo según su cara alta en `MapaRuinas.MUROS_FOSO` | Cajas del kit o las actuales; **ninguna cara alta sube del lado de la cámara** (§2 del prompt de nivel) |
| `MuroContencion` (prisma inclinado) | La misma malla y el mismo choque, con `KitDrazgo.material()` (no hay pieza inclinada) | Sin cambios |
| `Relieve` | `panel_relieve` sobre la pared norte del pasaje | Comprobar que no estrecha el pasaje |
| `JambaPuerta0/1` | Jambas con material drazgo, **sin dintel** (el marco cae del lado de la cámara) | Sin cambios |
| Losa de `PuertaDrazga` | `puerta_losa` | La losa sigue bloqueando cerrada y hundiéndose en 3 s |
| Franjas `Peldano*` | `peldano_4` / `peldano_2` sobre las mismas rampas | Sin choque (se pisa la rampa) |
| Suelo de losas | `losa_a/b/c` solo donde aporten; el musgo en juntas, por sombreador | Sin choque |
| `Tronco`/`Copa` de `ARBOLES_SUELTOS` | Árboles low-poly con `copa.gdshader` y `madera_decorado.gdshader`, con raíces levantando losas | Solo el tronco, mismo tamaño que hoy |
| `Arbusto*` | Matas con el sombreador de copa | Sin choque |
| `Poste` | Igual, con `madera_decorado.gdshader` | **Sin cambios**: la flecha de ⑧ se clava ahí |
| (no hay) braseros | `brasero` del kit en los 5 puntos de §6 | Prisma del kit; comprobar que no tapa puestos, triggers ni el paso |
| (no hay) antorchas | Malla de `DecoradoTutorial.antorcha()` en (23,5, 43,5) y (34, 13,8) | Como en el tramo 1 |
| E1, E4, E5 | `escenas/estatua_elanda_musgo.tscn` | El de la escena |
| E2, E3 | `escenas/estatua_elanda_rota.tscn` | Base + trozos sólidos; ver casos límite |

Se conservan posiciones, orientación y nombres de nodo `E1`…`E5`.

### Luz

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Haces de luna (sin sombra, como los del tramo 1) | (12,5, 44,5) r 2,2 · (34, 22,5) r 3,5 · (51, 57) r 1,8 · (87,5, 8,5) r 2,4 · (111, 21,5) r 2,4 | sí | `MapaRuinas.HACES` |
| Antorchas, `LuzParpadeo` | (23,5, 43,5), (34, 13,8); energía 1,2, alcance 5 m, sin sombra | sí | `MapaRuinas.LUCES_CALIDAS` |
| Braseros, `LuzParpadeo` | (69,5, 9), (85,5, 17,5), (92,5, 17,5), (105,5, 9,65), (118,2, 9,65); energía 1,8, alcance 7 m | sí | `MapaRuinas.LUCES_CALIDAS` |
| Sombras | Sol/luna direccional y `LunaJugador` como hoy; **entre las luces nuevas, solo** los braseros de (85,5, 17,5) y (92,5, 17,5) | no | `AtmosferaRuinas` |
| Luz de conjuro | `OmniLight3D` por mago, `#9A6BFF`, energía 0 → 1,2, alcance 3,5 m, sube con el conjuro y se apaga en 0,3 s tras soltar, cortarse o morir | sí | componente `LuzConjuro`, solo en M1–M4 (la demo no cambia) |
| Resplandor de presagio | Cada 3 s, fogonazo de ≈ 0,5 s alternando naranja `#FF8A33` y violeta `#9A6BFF`, energía pico 3, alcance ≈ 9 m, sin sombra. Punto inicial: ≈ (102,6, 13, 15), **fuera de las cajas de `SombraFoso`**, bañando la cara exterior del muro oeste del foso y la antesala | sí | `AtmosferaRuinas` |
| Niebla volumétrica por altura | densidad 0,012 con el caballero a Y ≤ 0,5 → 0,006 a Y ≥ 8,5, interpolada y suavizada (≈ 1 s) | sí | `AtmosferaRuinas`, sobre una **copia** del `Environment` |

### Partículas y niebla

| Qué | Dónde y cómo |
|---|---|
| Luciérnagas | (14, 50,5), (10, 22), (44,5, 54), (71,5, 43,5), (82, 12) |
| Rastros a los balcones | 3–4 nubecitas como `RASTRO_SALIDA` del tramo 1, del oeste de la plaza por la cornisa a D2; y un enjambre pequeño en D3 (78,8, 42,5) |
| Niebla de la hornacina | `FogVolume` bajo, disco de ≈ 3,6 m en (51, 57), ≈ 0,8 m de alto |
| Niebla del foso | `FogVolume` denso y oscuro dentro de `MapaRuinas.FOSO`, con la cara alta ≈ 0,5 m bajo el borde. Si con la cámara ortográfica la volumétrica sola deja ver el fondo, añadir un plano con degradado a negro |
| Brasas de la antesala | Pocas partículas naranjas que suben despacio, de (99, 13) a (104,5, 27,5) |
| Polvo de la puerta | Ya existe (`PuertaDrazga._polvo()`): solo ajustar cantidad y color a la luz nueva |

### Vegetación

Raíces sobre muros y arco, hiedra en muros y pedestales, musgo en las juntas de las losas. Mallas por código con semilla fija, agrupadas en `MultiMeshInstance3D` cuando se repitan, con los sombreadores del tramo 1. **Sin colisión** (salvo troncos), sin tapar llamitas, vasijas, avisos ni la línea de tiro de los arqueros. Musgo nunca en el rostro de Elanda (ya lo cumplen los modelos).

### Sonido

**Decidido por Álvaro: solo suena lo que ya existe.** Nada de descargas ni de provisionales nuevos. Ojo: `Sonidos` sintetiza un provisional para todo evento de `EVENTOS`, así que **los emisores mudos no se dan de alta como evento**: son `AudioStreamPlayer3D` con nombre y `stream = null`.

| Emisor | Dónde | Al acabar la tarea |
|---|---|---|
| `VientoTerraza` | (87,5, 12,5) | Suena: bucle `viento`, posicional |
| `BrasasBrasero1…5` | los 5 braseros | Suena: bucle `brasas`, distancia máx. ≈ 16 m |
| `BrasasAntorcha1…2` | las 2 antorchas | Suena: bucle `brasas`, más bajo |
| `ExplosionesLejanas` | (111,8, 12,65), distancia máx. ≈ 60 m | Suena: `fuego_explota`, sincronizado con cada fogonazo |
| `ExplosionesCercanas` | antesala, (101,2, 23) | Suena: `fuego_explota`, más fuerte al acercarse |
| `GoteoHornacina` | (51, 57) | Mudo |
| `ConjuroMago`, `ConjuroTriple` | galería de los magos | Mudos |
| `ArcoTensa`, `SalvaFlechas` | galería de los arqueros | Mudos (los eventos de disparo que ya suenan siguen igual) |
| `FlechaEnMadera` | poste, (50,5, 16,6) | Mudo |
| `LosaPuerta` | puerta de salida | Mudo (el retumbo actual, `memorial_piedras`, sigue) |
| Pasos en piedra | — | Ya existe `pasos_piedra`; solo se documenta |

`docs/niveles/tutorial_02_audio.md` sigue el formato de `tutorial_01_audio.md`: emisor o carpeta, dónde o cuándo, palabras clave de búsqueda CC0, notas, y qué suena hoy.

### Cuándo está cada cosa

- **Antes de la cinemática** (`cinematica_foso_vista` en falso): fogonazo y explosiones activos.
- **Al empezar la cinemática:** fogonazo y los dos emisores de explosiones se apagan; manda el fuego real y la luz de conjuro.
- **Al caer el último mago** (`SecuenciaFoso.magos_derrotados`): los bucles del tramo 2 callan 2,5 s y vuelven en 1,5 s, como al morir B en el tramo 1.

### Casos límite

- **Morir antes de la cinemática:** fogonazo y explosiones siguen. **Morir después:** no vuelven (se decide por el indicador de `EstadoJuego`, no por un booleano local).
- **Reiniciar partida:** vuelve todo al estado inicial.
- **Pausa:** fogonazo, parpadeo y explosiones se paran con el juego.
- **Mago que muere o cuyo conjuro se corta:** su luz violeta se apaga; no queda encendida.
- **Cámara lenta del parry:** las luces siguen la escala de tiempo; no tocan `Engine.time_scale`.
- **Guiones que apagan enemigos o la sala del foso** (`apagar()`): la atmósfera no depende de que existan magos.
- **E2 y los trozos sólidos de la estatua rota:** no pueden cortar el recorrido de F1 ((34, 16) → (30,2, 20,2) → (32,5, 26)), ni los flancos, ni encerrar al caballero. E3 no puede tapar la hornacina ni sus vasijas. Si estorban: girar, o `con_trozos = false` y colocar los trozos con `trozo()`.
- **Demo:** sin ningún cambio visible ni sonoro.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Qué suena | Solo eventos que ya existen; lo nuevo, mudo | Todo mudo (no se podría validar que el oído guía); sintetizar lo nuevo (trabajo de usar y tirar) | Álvaro |
| Encontrar el foso por la luz | Fogonazo por fuera de `SombraFoso` | Asomar los braseros (revela la sala); quitar la sombra (se pierde la sorpresa de `t2-sala-foso`) | Álvaro |
| Medidas del kit | Pilares a 2/3, arco a tamaño real | Todo a tamaño real (cambia emboscada y coberturas ya probadas); todo a medida del greybox (arco de ~8 m, sillares deformados) | Álvaro |
| Ritmo | Atrio primero, con parada | Todo del tirón (si el look falla se rehace más); partir en dos tareas | Álvaro |
| Cómo se reutiliza `AtmosferaTutorial` | Extraer haces, partículas, niebla y emisores a una clase común `Atmosfera` (sin datos de ningún mapa); `AtmosferaTutorial` y `AtmosferaRuinas` la usan | Duplicar; nombrar el tramo 1 desde el 2 (prohibido: un tramo no nombra a otro) | Claude |
| «Niebla de altura se aclara» | Densidad volumétrica según la Y del caballero | Mover `fog_height`: está en −0,6 m, por debajo de todo el tramo 2, no se notaría | Claude |
| Luna del caballero | Se reutiliza la `LunaJugador` actual, que ya le sigue por todo el tutorial | Crear otra (dos focos con sombra) | Claude |

## Impacto en lo existente

- `t2_exploracion` convierte `E1`…`E5` con `as EstatuaDiosa` (líneas 74 y 86). `EstatuaRota` es otra clase: hay que adaptar el guion (y `DesviosRuinas._observable()`, que recibe `EstatuaDiosa`) a `Node3D`/`StaticBody3D` sin debilitar lo que comprueba.
- `MapaRuinas.HUELLA_ESTATUA`, `TAM_PILAR` y `DecoradoRuinas.solidos` alimentan el esparcido y los claros: actualizar las huellas con los choques nuevos.
- Arco de 4 m de paso y choques nuevos: repasar `t2_recorrido`, `t2_limites`, `t2_emboscada`, `t2_salvas`, `t2_galeria`, `t2_foso_devolver` (coberturas).
- `t2_foso_sorpresa`: tiene que seguir en verde; el fogonazo no puede iluminar dentro de la sala antes de la cinemática.
- `mapa_ruinas.gd` tiene 520 líneas: si los datos nuevos lo acercan a 600, ponerlos en `MapaRuinasAtmosfera` (datos puros).

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/scripts/escenario/atmosfera.gd` (nuevo) | Piezas comunes salidas de `AtmosferaTutorial`: `_haces`, `_particulas`, `quad`, materiales de partículas, `_emisor`, silencio |
| `juego/scripts/escenario/atmosfera_tutorial.gd` | Pasa a usar `Atmosfera`, sin cambio de aspecto ni de sonido |
| `juego/scripts/escenario/atmosfera_ruinas.gd` (nuevo) | Luz, partículas, niebla, fogonazo y emisores del tramo 2 |
| `juego/scripts/escenario/vegetacion_ruinas.gd` (nuevo) | Raíces, hiedra, árboles entre losas |
| `juego/scripts/personajes/luz_conjuro.gd` (nuevo) | Luz violeta atada al conjuro de un `EsqueletoMago` |
| `juego/scripts/personajes/esqueleto_mago.gd` | Solo si hace falta una señal o consulta de «conjurando»; sin cambiar conducta |
| `juego/scripts/escenario/decorado_ruinas.gd` | `_muros`, `_objetos`, `_columna`, `_arbol`, `_arbusto`, `_peldanos`: piezas del kit |
| `juego/scripts/escenario/desvios_ruinas.gd` | `_estatuas`, `_observable`: variantes de Elanda |
| `juego/scripts/escenario/mapa_ruinas.gd` | Datos de haces, luces, luciérnagas, huellas |
| `juego/scripts/escenario/tramo_ruinas.gd` | `_ready`: crear atmósfera y vegetación |
| `juego/scripts/escenario/secuencia_foso.gd` | Enganchar `LuzConjuro`; avisar del inicio de la cinemática |
| `juego/scripts/escenario/puerta_drazga.gd` | Losa del kit; ajuste de `_polvo()` |
| `juego/pruebas/guiones/t2_atmosfera.gd` (nuevo), `tutorial_rendimiento.gd`, `t2_exploracion.gd`, `juego/pruebas/cobertura.txt` | Ver «Pruebas» |
| `docs/niveles/tutorial_02_audio.md` (nuevo) | Lista de sonido |
| `arte/previews/tutorial_02/atmosfera/` (nueva) | Fotos por beat |

## Conocimiento

- **Leer para implementar:** `ia/conocimiento/mecanicas/acabado_visual.md`, `ia/conocimiento/mecanicas/sonido.md`, `ia/conocimiento/estructura/escenario_tramos.md`, `ia/conocimiento/estructura/escenario_niveles.md` (sección Tutorial), `ia/conocimiento/estructura/escenario_objetos.md` (estatuas y `KitDrazgo`), `ia/conocimiento/estructura/pruebas.md`. De `docs/`: `niveles/tutorial_02_prompt.md` §1, §2, §6 y `drazgos.md` solo para medidas. `arte_reglas.md` no hace falta: no se modela ni se regenera ningún `.glb`.
- **Actualizar o crear al terminar:** `acabado_visual` (santuario de noche; las variantes de Elanda ya colocadas), `sonido` (emisores del tramo 2), `escenario_tramos` (archivos nuevos, `DecoradoRuinas`, `DesviosRuinas`), `escenario_niveles` (`Atmosfera` común), `escenario_objetos` (`EstatuaRota` ya colocada), `personajes` (`LuzConjuro`), `pruebas` (guion nuevo).
- **Corregido durante el refinado:** nada.

## Arte y sonido

Sin modelado: `.glb` existentes (`juego/arte/drazgo/`, `juego/arte/estatua_diosa/`) y mallas por código. Sonido: tabla de «Sonido». Referencias del estado actual: `arte/previews/tutorial_02/greybox/` y `arte/previews/tutorial_02/desvios/`; del kit: `arte/previews/drazgo/hoja_kit.png` y `arte/previews/drazgo/muestra/`.

## Plan de implementación

1. **Línea base, antes de tocar nada:** `tutorial_rendimiento` con ventana a 1920×1080 (fps por sitio) y tiempo de arranque del tutorial. Anotar en `PROGRESO.md`.
2. Extraer `Atmosfera` de `AtmosferaTutorial`. `tutorial_atmosfera` en verde sin tocar sus comprobaciones.
3. **Atrio completo:** arco, muros, E1, haz, luciérnagas, raíces, hiedra, musgo, árbol. Captura a Álvaro. **Parar y esperar su visto bueno del look.**
4. Resto del decorado: pilares, columnas, muros del foso, puerta, peldaños, relieve, braseros, antorchas, E2–E5. Adaptar `t2_exploracion`. Guiones `t2_*` afectados en verde.
5. Resto de la luz: haces, `LuzParpadeo`, niebla por altura.
6. Partículas y nieblas locales (hornacina, foso, antesala, rastros, puerta).
7. Resto de la vegetación.
8. Fogonazo de presagio, `LuzConjuro` y sus transiciones (cinemática, muerte, último mago).
9. Emisores de sonido y `docs/niveles/tutorial_02_audio.md`.
10. Guion `t2_atmosfera` y `tutorial_rendimiento` ampliado; medir con ventana y ajustar hasta ≥ 60 fps. Volver a medir el arranque: **si sube más de 1 s, preguntar a Álvaro antes de cachear, repartir o cargar por proximidad.**
11. Fotos por beat (①–⑳) en `arte/previews/tutorial_02/atmosfera/`, con una hoja de contactos.
12. Actualizar el conocimiento (fichas de la sección «Conocimiento» e índices).
13. Verificación: `pruebas.bat cambios`.

## Criterios de aceptación

- [x] **CA1** — El look del atrio está aprobado por Álvaro antes de vestir el resto. · *Cómo se comprueba:* captura + su respuesta, anotada en `PROGRESO.md`
- [x] **CA2** — No queda ninguna primitiva de greybox de las listadas en «Decorado»; E1, E4, E5 son `musgo` y E2, E3 `rota`. · *Cómo se comprueba:* guion `t2_atmosfera` + fotos
- [x] **CA3** — El santuario se recorre igual: sin atascos ni escapes, emboscada, salvas y coberturas funcionan. · *Cómo se comprueba:* `t2_recorrido`, `t2_limites`, `t2_emboscada`, `t2_salvas`, `t2_galeria`, `t2_foso_devolver`
- [x] **CA4** — Están los 5 haces y las 7 luces cálidas; de las luces nuevas, solo tienen sombra los 2 braseros de lo alto de la escalinata; ninguna luz nueva es blanca pura. · *Cómo se comprueba:* guion `t2_atmosfera`
- [x] **CA5** — La luz violeta de un mago está a 0 en reposo, sube al conjurar y vuelve a 0 al soltar, al cortarse el conjuro y al morir. · *Cómo se comprueba:* guion `t2_atmosfera`
- [x] **CA6** — Antes de la cinemática hay fogonazo cada 3 s con su explosión, visible desde la terraza y la antesala, y la sala sigue a oscuras; después de la cinemática, también tras morir, no lo hay. · *Cómo se comprueba:* guion `t2_atmosfera`, `t2_foso_sorpresa`, captura en ⑭ y ⑮
- [x] **CA7** — No se ve el fondo del foso. · *Cómo se comprueba:* captura en ⑱ con la sala iluminada + luminancia media dentro del foso (casi negro)
- [x] **CA8** — La niebla volumétrica es 0,012 abajo y 0,006 en la terraza, y el `Environment` original no se modifica. · *Cómo se comprueba:* guion `t2_atmosfera`
- [x] **CA9** — Existen todos los emisores de la tabla con su nombre; los marcados «Mudo» no tienen stream; los demás suenan. Existe `docs/niveles/tutorial_02_audio.md`. · *Cómo se comprueba:* guion `t2_atmosfera`
- [x] **CA10** — Al caer el último mago, los bucles callan 2,5 s y vuelven. · *Cómo se comprueba:* guion `t2_atmosfera`
- [x] **CA11** — ≥ 60 fps medios a 1080p en cada sitio medido del campamento a ⑳, incluido el combate con los magos conjurando. · *Cómo se comprueba:* `tutorial_rendimiento` ampliado, **con ventana** (sin ventana no mide)
- [x] **CA12** — El arranque del tutorial no sube más de 1 s respecto a la línea base (o Álvaro lo ha aceptado). · *Cómo se comprueba:* medición antes/después en `PROGRESO.md`
- [x] **CA13** — El tramo 1 se ve y suena igual que antes. · *Cómo se comprueba:* `tutorial_atmosfera`, `tutorial_decorado` + capturas del campamento antes/después
- [ ] **CA14** — Se lee de noche sin forzar la vista, y las estatuas, los balcones y la sala del foso se encuentran por la luz (y el sonido que ya hay). · *Cómo se comprueba:* fotos por beat en `arte/previews/tutorial_02/atmosfera/` + **Álvaro jugando**

## Pruebas

- **Nuevo** `t2_atmosfera` (darlo de alta en `cobertura.txt` para los archivos nuevos y tocados): CA2, CA4, CA5, CA6, CA8, CA9, CA10. Romper a propósito para validarlo: dar sombra a una antorcha; no apagar `LuzConjuro` al morir el mago; dejar el fogonazo encendido con `cinematica_foso_vista`; escribir en el `Environment` compartido en vez de en la copia; asignar stream a un emisor mudo; quitar el silencio de `magos_derrotados`.
- **Ampliado** `tutorial_rendimiento`: a los 6 sitios actuales se suman atrio, hornacina, D2, patio del arquero, pasaje, galería, terraza, antesala y combate de los magos. Sigue sin exigir fps sin ventana.
- **Adaptado** `t2_exploracion`: estatuas de dos clases. Validar quitando el «Observar» de E2.

## Riesgos

- **Rendimiento:** es el riesgo principal (volumétrica + 2 omnis con sombra + vegetación). Palancas, en orden: apagar luces y partículas lejos del caballero, agrupar en `MultiMesh`, bajar partículas, recortar vegetación. Quitar las sombras de los braseros es lo último y se consulta.
- **Niebla volumétrica con cámara ortográfica** dentro del foso: puede no bastar; plan B en «Partículas y niebla».
- **Trozos de la estatua rota** en la plaza, en mitad de un combate ya ajustado.
- **Tamaño:** es una tarea M-L. La parada del atrio es un buen punto para cortar de sesión; el SPEC y `PROGRESO.md` tienen que bastar para retomarla.

## Preguntas abiertas

- (Ninguna.)

## Historial

- 2026-12-16 — creada.
- 2026-12-16 — aprobada por Álvaro, sin cambios.
- 2026-12-16 — implementada (CA1–CA13 verificados, `pruebas.bat cambios` en verde; CA14 pendiente de que Álvaro lo juegue). El fogonazo quedó en (98, 13, 14) con 13 m de alcance: en el punto inicial no se veía desde la terraza.
- 2026-12-16 — revisión de Álvaro jugando: las rampas pasan a verse como escaleras (`EscalerasRuinas`, sustituye a los `peldano_4`/`peldano_2` del kit); las luciérnagas de la cornisa y de D2 pasan al camino principal (plaza → patio del arquero), con claro de bosque ante la columna de (40,2, 16,8); el muro de contención, con coronación en ruinas y sin las raíces que flotaban. Manda sobre lo que dicen «Decorado» y «Partículas y niebla».
