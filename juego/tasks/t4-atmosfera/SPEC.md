# La atmósfera, el arte y el sonido del cierre del tutorial (tramo 4)

- **Tarea:** `t4-atmosfera`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-21 · **Última revisión:** 2026-12-21

## Petición original

> La atmósfera, el arte y el sonido del cierre del tutorial. Lee docs/niveles/tutorial_04_prompt.md §1, §6 y §8 (F8), y docs/niveles/tutorial_04_audio.md; mira docs/niveles/tutorial_04_mapa.png y docs/niveles/tutorial_04_camara.png. Ficha: acabado_visual. Parte de AtmosferaCamara y VegetacionCamara.
>
> Alcance:
> - Sustituye las cajas del tramo 4 por las piezas de kit-drazgo-sello (y el modelo del cristal en las tres copias).
> - Luz de §6: haces de luna del pasillo y de la sala, antorcha, luces cobalto de los cristales y del sello, brillo turquesa del oratorio, resplandor del valle en el mirador. Sombras solo en la luna.
> - Vegetación y paso del tiempo en el pasillo y la sala (nunca sobre la cara del relieve ni en la línea de tiro de los cristales). Partículas: motas cobalto junto a los hilos, turquesa en el oratorio, polvo de la puerta, luciérnagas del mirador.
> - Sonido: emisores con nombre y sin grabación para lo que falte, como en el tramo 3. Actualiza docs/niveles/tutorial_04_audio.md con lo que ya suene. No descargues nada sin preguntarme.
>
> Hecha cuando: el pasillo se ve viejo y tranquilo, la sala se entiende de un vistazo y el mirador da ganas de seguir; todo el tramo y la panorámica van a ≥ 60 fps a 1080p (amplía tutorial_rendimiento). Fotos por beat en arte/previews/tutorial_04/.

## Resumen

Se viste el tramo 4 (pasillo del relieve, sala del sello y mirador) como se vistió la cámara en `t3-atmosfera`: las cajas pasan a piezas del kit, el cristal estrena su modelo de verdad, y se añaden la luz de luna, las luces cobalto, el paso del tiempo (raíces, hiedra, losas, sillares), las partículas y los emisores de sonido. Del oratorio del tramo 3 solo se afina y se mide lo que `vista-arcana` ya trae.

## Experiencia de juego buscada

- **Pasillo:** viejo y tranquilo. Piedra con musgo, raíces, un haz de luna en la escalinata, una antorcha lejos del relieve; el relieve se lee si lo miras y no se anuncia.
- **Sala:** se entiende de un vistazo: la luna cae sobre el centro, dos cristales cobalto brillan sobre sus pedestales, sus hilos llegan al sello de la puerta y nada estorba la línea de tiro.
- **Mirador:** cielo abierto, viento, luciérnagas y un resplandor cálido muy tenue que sube del valle: ganas de seguir.
- **Colores:** cobalto drazgo (#2A55FF núcleo, #8FB0FF aristas) para cristales, hilos y sello; turquesa (#5FE3D0) solo para lo arcano; **nada de blanco puro** (es de la esperanza); el naranja con halo violeta es del mago y no aparece aquí.

## Alcance

- **Incluye:**
  1. **Arte (kit):** muros del pasillo, de la sala y pretiles/balaustrada del mirador con piezas del kit; relieve del bastón; modelo `cristal_drazgo` en `CristalDrazgo` (vale para la pila, CO, CE y la muestra).
  2. **Luz** de §6 en el tramo 4 (clase nueva `AtmosferaSello`).
  3. **Paso del tiempo** (`VegetacionSello`) y **partículas**.
  4. **Sonido:** emisores con nombre (con grabación los que tengan evento, mudos el resto) y `tutorial_04_audio.md` al día.
  5. **Oratorio del tramo 3:** solo verificarlo: foto, fps y color (la luz `LuzOratorio` y las `Motas` ya existen en `ArcanoCamara`).
  6. **Rendimiento:** ≥ 60 fps a 1080p en todo el tramo 4 y en la panorámica (se amplía `tutorial_rendimiento`).
  7. **Fotos por beat** en `arte/previews/tutorial_04/atmosfera/`.
- **No incluye:** música; la bajada al poblado; grabaciones de sonido (no se descarga nada); cambiar la mecánica de la sala, del cristal o de la panorámica; nuevos grabados en la sala (los cinco son de la cámara); el arte de los telones de Lordania (`arte-panoramica-lordania`).

## Diseño

Coordenadas locales del tramo 4 (X = este, Z = sur), alturas sobre el suelo local. Todos los valores son ajustables y viven en datos puros (`MapaSelloAtmosfera`).

### Arte: del greybox al kit

| Qué | Hoy (`DecoradoSello`) | Pasa a |
|---|---|---|
| Muros del pasillo (oeste y norte, incl. chaflán) | cajas de 3,5 m | `muro_alto_2` (2,56 m), una `hornacina` como mucho; **`MapaSello.ALTO_MURO_PASILLO` = 2,56** (decidido por Álvaro). Colisión: cajas de siempre al nuevo alto |
| Muros de 5 m de la sala (oeste, noroeste y noreste) | cajas | `muro_monumental_4/2` lisos + `contrafuerte_monumental` en las uniones, como `DecoradoCamara._monumental()` (sin grabados). La colisión no cambia |
| Pretiles de 1 m (pasillo este/sur, sala sur/este, mirador) | cajas | `muro_bajo_2` (pasillo y sala) y `balaustrada_entera_2` (mirador); `balaustrada_caida_2` solo como escombro fuera del borde, sin tocar la colisión |
| Relieve del chaflán | `panel_relieve` liso | `relieve_baston` (2,7 × 0,32 × 1,75 m): ajustar `MapaSello.RELIEVE` a 2,7 m de largo; sin luz propia |
| Cristal (pila ×1,25, CO y CE, muestra) | bipirámide provisional en `CristalDrazgo._construir()` | pieza `cristal_drazgo` del kit (0,75 m, origen en su centro). Material **propio por cristal** (el del kit es compartido). Se conservan aro, pulso, luz, esquirlas, zumbido y contrato fijable |
| Pedestales, puerta, rocas | ya del kit / rocas | sin cambios |

Reglas: la colisión y la física de hoy **no cambian** (el piloto y `t4_limites` siguen igual); el grosor visible de los pretiles se iguala al de su colisión (`MapaSello.MUROS`) para que no haya muros invisibles. El cristal del kit es más pequeño que la bipirámide (0,75 m frente a 1,2 m): `MEDIA_ALTURA`, `altura_marca` y las esquirlas se recalculan; la ▼ del fijador y la bola (esfera de 0,6 m × escala) no cambian. **Si en la foto el cristal alto se lee pequeño desde la cámara, se sube `escala` en la sala (ajustable, p. ej. 1,4) en vez de tocar el kit.**

### Luz (`AtmosferaSello`, hija de `Atmosfera`, creada por `TramoSello`)

| Qué | Dónde | Valor inicial | Sombra |
|---|---|---|---|
| Haz de luna de la escalinata | (20, 41), radio 2,4 | `Atmosfera._haces` (3,0, azulado) | no |
| Haz de luna de la sala | (32, 19,5), radio 3,2 | ídem | **sí: la única luz con sombra del tramo** |
| Antorcha del pasillo | (27,6, 32,9), 1,45 m, en el muro norte | `LuzParpadeo`, 1,2 de energía, 5 m; mástil como `DecoradoCamara` (`DecoradoTutorial.antorcha`). A ≥ 7 m del relieve: no lo alumbra | no |
| Luz de cada cristal alto | sobre CO (26,5, 15) y CE (37,5, 15), a 3,6 m | cobalto `#2A55FF`, energía 1,4, **4 m** (propiedad nueva `alcance_luz` de `CristalDrazgo`; hoy fija a 5 m) | no |
| Luz del sello | `CentroSello` de la puerta, a 3,0 m | cobalto, energía 1,0, 5 m; baja a la mitad con cada mitad apagada y se va al deshacerse el sello (la maneja `SelloPuerta`) | no |
| Resplandor del valle | al norte de la balaustrada, (32, 0,5), 1,0 m por debajo del suelo del mirador | cálido tenue `#D9A066`, energía 0,5, 12 m, sin sombra (excepción cálida: es el pueblo, no el mago) | no |
| Oratorio (tramo 3) | `LuzOratorio` de `ArcanoCamara` | ya existe (turquesa, 0,8, 6 m): solo se mide y se ajusta si hace falta | no |

Tope: **una sola luz con sombra** dentro de la vista del tramo 4. Presupuesto de luces en vista: se mide en `tutorial_rendimiento`; si no llega a 60 fps se recorta antes la energía/alcance que la sombra de la luna (en la cámara hubo que quitar la sombra del brasero P3).

### Paso del tiempo (`VegetacionSello`, hija de `Vegetacion`)

- Raíces sobre los muros del pasillo y de la sala, hiedra en los bordes, losas levantadas junto a los muros, sillares caídos y musgo en los bordes del camino. Sin colisión.
- **Prohibido:** (a) sobre la cara del relieve o a menos de 1,2 m de ella (como mucho, en su marco); (b) dentro de la sala a más de 1 m del borde (`admite_estorbo`, igual que la cámara) y a menos de 2,5 m de cada plinto (anillo vedado de 0,9 m + margen); (c) en la línea de tiro del caballero a cada cristal (franja de 1,5 m de ancho de la sala a cada pedestal); (d) sobre el umbral de la puerta y el mirador pisable.
- Sillares caídos junto al muro oeste de la sala (x < 24), fuera de la línea de tiro.
- Una raíz o dos asomando por la coronación de la balaustrada; nada que tape al caballero.
- Datos en `MapaSelloAtmosfera` (formato de `MapaCamaraAtmosfera`: `RAICES`, `HIEDRA`, `LOSAS`, `SILLARES`, `MUSGO`); semilla propia; `Recursos.obtener()` para mallas y materiales (se reutilizan las de `Vegetacion`).

### Partículas

| Qué | Dónde | Cuántas | Notas |
|---|---|---|---|
| Polvo en los haces | pasillo (20, 41) y sala (32, 19,5) | 14 + 14 | como `PolvoPasillo`; sin sombra |
| Chispas de la antorcha | (27,6, 32,9) | 8 | como `ChispasAntorcha` |
| Motas cobalto junto a los hilos | a lo largo de cada `HiloLuz` | 10 por hilo | hijas del hilo: mueren con él al recogerse |
| Polvo de la puerta | cara norte/sur de la losa, (32, 12,2) | 12 | cae despacio; el golpe de `estremecer` y los atascos de `abrir_con_atascos` ya traen lo suyo, no se tocan |
| Luciérnagas del mirador | (25, 6,5) hacia la bajada | 10 | como las de la cámara; hacia la bajada, no sobre la balaustrada |
| Motas turquesa del oratorio | `ArcanoCamara` | 18 (ya existen) | solo verificar |

Todas `GPUParticles3D` con `Recursos.obtener()` y `visibility_aabb` ajustado; las partículas de `SelloPuerta` (disolución) no cambian.

### Sonido

- Emisores con nombre en un nodo `Sonido` de `AtmosferaSello` (con los eventos que ya existen en `Sonidos.EVENTOS`): `BrasasAntorcha` (`brasas`, −4 dB, 10 m), `VientoPasillo` (`viento`, en (20, 40), 20 m) y `VientoMirador` (`viento`, en el mirador).
- **Mudos** (sin grabación, como `CantoRitual` en el tramo 3): `VientoAcantilado` en (36,4, 4,4) (evento `viento_acantilado`), `ValleLejano` en (32, 2) (evento `valle_lejano`) y `GoteoPasillo` en (24, 40).
- `panoramica_entra`: se anota en el audio como pendiente (lo dispara `Panoramica`, que no se toca).
- `callar_ambiente()` (heredado de `Atmosfera`) calla los emisores del tramo al irse a «Continuará…» si procede; `Sonidos.salir()` al cerrar.
- **`docs/niveles/tutorial_04_audio.md`:** pasar a «Ya suenan (sintetizados, provisionales)» los eventos que ya tienen entrada en `Sonidos.EVENTOS` (cristal_zumbido, cristal_rompe, cristal_surge, onda_cristal, zumbido_arcano, arcano_aparece/desaparece, arcano_niega, atuendo_cambio, hilo_luz, hilo_recoge, sello_mitad_apaga, sello_deshace, puerta_estremece, puerta_grande_hunde y los reutilizados) y dejar «Falta por grabar» solo lo demás, indicando el nombre del emisor mudo. Verificar cada nombre contra `Sonidos.EVENTOS`. **No se descarga nada.**

### Casos límite

- **Con la puerta ya abierta** (recarga, avance «mirador»): sin hilos, sin luz de cristales ni de sello; queda la luna, el polvo y el valle.
- **Un cristal roto:** su luz y sus motas se van con él; la luz del sello baja a la mitad.
- **Panorámica:** `Panoramica` oculta los demás tramos y los `Arboles*`; las luces y partículas de `AtmosferaSello` deben verse bien en el plano (luciérnagas visibles) y no sumar luces con sombra a la vista de Lordania (el resplandor del valle y la luna de la panorámica no se duplican: si chocan, manda la panorámica).
- **Con la pausa / muerte / reinicio:** nada queda vivo (`queue_free`); los tweens ligados a nodos.
- **Con mando y teclado, con túnica y con coraza:** no cambia nada; todo es ambiente.
- **El sello nunca blanco:** la luz del sello y de los cristales son cobalto; un blanco puro rompe la regla de color.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Altura de los muros del pasillo | 2,56 m, `muro_alto` del kit (como el del tramo 3); `ALTO_MURO_PASILLO` de 3,5 a 2,56 | Apilar a 3,5 m (riesgo de tapar al caballero); monumental de 5 m (encajona y recorta la luna) | Álvaro |
| Oratorio | Esperar a `vista-arcana` (ya fusionada, `12eb65c`); aquí solo se verifica | Dejar un hueco apagado: ya no hace falta | Álvaro |
| Muros de 5 m de la sala | `muro_monumental_4/2` lisos y contrafuertes | Con grabados nuevos: los cinco son de la cámara | Claude |
| Pretiles y balaustrada | `muro_bajo_2` y `balaustrada_entera_2`; la caída solo como escombro | Pasarlos a `huecos`: abriría un paso junto al acantilado | Claude |
| Relieve | `relieve_baston` sin luz propia | Iluminarlo: debe leerse solo si se mira | Claude |
| Modelo del cristal | Pieza del kit dentro de `CristalDrazgo._construir()` (un único sitio) | Cambiar las tres escenas a mano | Claude |
| Una luz con sombra | La luna de la sala | Sombra en antorcha/cristales: costó fps en la cámara | Claude |
| Pruebas | Sin guion nuevo: comprobaciones en `t4_recorrido`, `vista_arcana` solo si cambia algo y `prueba_mapas_camara_sello`; fps en `tutorial_rendimiento`; fotos con `--capturas` | Guion `t4_atmosfera`: la batería no debe crecer | Claude |
| Resplandor del valle cálido | `#D9A066`, tenue, bajo la balaustrada | Azul: pierde el contraste «lo que queda por delante» de §6 | Claude |

## Impacto en lo existente

- `ALTO_MURO_PASILLO` baja a 2,56 m: `t4_limites` y `t4_recorrido` miran la colisión y los saltos; el pretil mantiene su colisión actual. Revisar que el chaflán sigue encerrando al caballero.
- `CristalDrazgo` es compartido (pila del tramo 3, sala, muestra): `fijar_cristal`, `t4_cristal_pila` y `t4_sala_sello` deben seguir en verde con el nuevo tamaño (el choque es el mismo).
- `SelloPuerta` gana una luz y `HiloLuz` unas motas: dentro de los componentes ya existentes, sin cambiar su API.
- No toca `Panoramica` ni `ArcanoCamara`, salvo ajustes de energía/alcance de `LuzOratorio` si la medida lo pide.
- Arte: sin Blender; todas las piezas del kit ya existen. Presupuesto de triángulos intacto.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/scripts/escenario/decorado_sello.gd` | `_muro`/`_pieza_muro`, `_relieve`, pretiles y balaustrada con piezas del kit; mástil de la antorcha |
| `juego/scripts/escenario/mapa_sello.gd` | `ALTO_MURO_PASILLO` = 2,56; `RELIEVE` a 2,7 m; grosor de pretiles |
| `juego/scripts/escenario/mapa_sello_atmosfera.gd` (nuevo) | datos puros: haces, fuegos, luces, raíces, hiedra, losas, sillares, musgo, partículas, emisores; `admite_estorbo()` |
| `juego/scripts/escenario/atmosfera_sello.gd` (nuevo) | luz, partículas y sonido del tramo |
| `juego/scripts/escenario/vegetacion_sello.gd` (nuevo) | el paso del tiempo |
| `juego/scripts/escenario/tramo_sello.gd` | crea `AtmosferaSello` y `VegetacionSello`; `callar_ambiente`/`apagar` |
| `juego/scripts/escenario/cristal_drazgo.gd` | modelo del kit, material propio, `alcance_luz`, medidas |
| `juego/scripts/escenario/sello_puerta.gd`, `hilo_luz.gd`, `sala_sello.gd` | luz del sello, motas de los hilos, luz y alcance de los cristales |
| `juego/scripts/nucleo/sonidos.gd` | solo si falta un evento nuevo (no se espera) |
| `juego/pruebas/guiones/t4_recorrido.gd`, `tutorial_rendimiento.gd` | comprobaciones, fotos y fps del tramo 4 |
| `juego/pruebas/unitarias/prueba_mapas_camara_sello.gd` | datos de `MapaSelloAtmosfera` |
| `juego/pruebas/cobertura.txt` | archivos nuevos y qué guiones los tocan |
| `docs/niveles/tutorial_04_audio.md`, `tutorial_04_tareas.md` | audio al día; tarea 11 hecha |

## Conocimiento

- **Leer para implementar:** `mecanicas/acabado_visual.md`, `mecanicas/cristal_drazgo.md`, `mecanicas/vista_arcana.md` (solo el oratorio), `estructura/escenario_tramos.md` (`AtmosferaCamara`, `VegetacionCamara`, `MapaCamaraAtmosfera`, `DecoradoCamara`, tramo 4, `SalaSello`, `SelloPuerta`, `HiloLuz`), `estructura/escenario_objetos.md` (`KitDrazgo`, `CristalDrazgo`), `estructura/pruebas.md`, `estructura/arte_reglas.md` (solo si se toca un `.glb`: no se espera).
- **Actualizar o crear al terminar:** `acabado_visual.md` (sección «Tramo 4 de noche», números y archivos, historia), `cristal_drazgo.md` (modelo del kit, `alcance_luz`), `escenario_tramos.md` (`AtmosferaSello`, `VegetacionSello`, `MapaSelloAtmosfera`, `DecoradoSello` y `TramoSello` con el kit), `escenario_objetos.md` (`CristalDrazgo`), `estructura/pruebas.md`, `juego/pruebas/LEEME.md` y `cobertura.txt`, `docs/niveles/tutorial_04_audio.md`, palabras clave en los índices.
- **Corregido durante el refinado:** nada (las fichas coincidían con el código).

## Arte y sonido

Sin modelado nuevo: todo del kit (`kit-drazgo-sello`, `kit-drazgo-camara`). Sonido: ver «Diseño → Sonido». Referencias: `docs/niveles/tutorial_04_mapa.png` (haces, antorcha, luciérnagas, emisores) y `tutorial_04_camara.png`.

## Plan de implementación

1. **Datos puros:** `MapaSelloAtmosfera` con sus constantes y la unitaria en `prueba_mapas_camara_sello` (romper a propósito: una raíz sobre el relieve y un sillar en la línea de tiro deben fallar).
2. **Muros y pretiles con el kit:** `ALTO_MURO_PASILLO` y `RELIEVE`; `DecoradoSello` con `muro_alto_2`, monumentales, `muro_bajo_2`, balaustrada y `relieve_baston`. `t4_limites` y `t4_recorrido` en verde.
3. **Cristal del kit:** modelo, material propio, medidas y `alcance_luz`. `fijar_cristal`, `t4_cristal_pila` y `t4_sala_sello` en verde; foto en la sala y en la pila.
4. **`AtmosferaSello`:** haces (sombra solo en la sala), antorcha, resplandor del valle, luces de cristales y sello; polvo, chispas, luciérnagas, motas de los hilos y polvo de la puerta.
5. **`VegetacionSello`** con las zonas prohibidas.
6. **Sonido:** emisores con y sin grabación; actualizar `tutorial_04_audio.md`.
7. **Comprobaciones** en `t4_recorrido` (estructura: sin cajas visibles de muro, una sola luz con sombra, luces cobalto, sin vegetación prohibida, emisores con nombre, con la puerta abierta sin luces de cristal) y **medida de fps** en `tutorial_rendimiento` (pasillo, relieve, sala entrando, sala con hilos, apertura de la puerta, mirador y panorámica).
8. **Fotos por beat** en `arte/previews/tutorial_04/atmosfera/` (B06 ante el relieve, B06 pasillo a la sala, B07 puerta, B08 pedestal este, B09 puerta abierta, B10 mirador, B11 bajada, oratorio con túnica, pila con el cristal nuevo). Ajustar a ojo con Álvaro.
9. **Conocimiento:** fichas e índices de la sección «Conocimiento».
10. **Verificación:** `pruebas.bat cambios` en verde, sin `ERROR` ni fugas.

## Criterios de aceptación

- [x] **CA1** — Ningún muro ni pretil del tramo 4 es una caja: todos son piezas del kit; la colisión es la de antes salvo el alto del pasillo (2,56 m). · *Cómo se comprueba:* `t4_recorrido` (nombres y mallas) y `t4_limites`
- [x] **CA2** — El cristal usa la pieza `cristal_drazgo` en la pila, CO y CE, con el mismo comportamiento (fijar, romper, latir). · *Cómo se comprueba:* `fijar_cristal`, `t4_cristal_pila`, `t4_sala_sello`
- [x] **CA3** — Hay exactamente una luz con sombra a la vista en el tramo 4 (la luna de la sala); todas las luces de cristales y sello son cobalto y ninguna es blanca pura. · *Cómo se comprueba:* `t4_recorrido`
- [x] **CA4** — Cada cristal roto apaga su luz y su hilo con sus motas; el sello baja a la mitad y se va al deshacerse; con la puerta abierta no queda ninguna. · *Cómo se comprueba:* `t4_sala_sello` / `t4_recorrido`
- [x] **CA5** — Nada de vegetación sobre el relieve, dentro de la sala a más de 1 m del borde ni en la línea de tiro. · *Cómo se comprueba:* unitaria `prueba_mapas_camara_sello` y `t4_recorrido`
- [x] **CA6** — Los emisores con nombre existen (con grabación los que tienen evento, mudos el resto) y `tutorial_04_audio.md` refleja lo que suena. · *Cómo se comprueba:* `t4_recorrido` y revisión del documento
- [x] **CA7** — Todo el tramo 4 y la panorámica van a ≥ 60 fps a 1080p. · *Cómo se comprueba:* `tutorial_rendimiento` (extra) → `resultado.txt`
- [ ] **CA8** — El pasillo se ve viejo y tranquilo, la sala se entiende de un vistazo y el mirador da ganas de seguir. · *Cómo se comprueba:* fotos por beat y lo valida Álvaro jugando
- [x] **CA9** — `pruebas.bat cambios` en verde, sin `ERROR`, sin fugas de memoria, y `prueba_salud` con los archivos nuevos en sus fichas. · *Cómo se comprueba:* `juego/pruebas/resultado.txt`

## Pruebas

- **Unitaria** `prueba_mapas_camara_sello`: datos de `MapaSelloAtmosfera` (zonas prohibidas, alturas, nombres). Romper: raíz sobre el relieve, sillar en la línea de tiro, dos luces con sombra.
- **Guion** `t4_recorrido` (ampliado, no uno nuevo): estructura de la noche, luces, emisores, puerta abierta; fotos con `--capturas`. Romper: dejar una caja de muro, activar sombra en la antorcha, quitar un emisor, poner una luz blanca.
- **Manual** `tutorial_rendimiento` (`extra`): añade el tramo 4 y la panorámica; presupuesto ≤ 10 min de batería completa.

## Riesgos

- **Fps:** la sala es el sitio más cargado (luna con sombra, dos luces de cristal, luz del sello, hilos, motas y la puerta). Plan: medir antes y después; recortar energía/alcance antes que la sombra.
- **Tamaño del cristal:** más pequeño que la bipirámide; se valida en foto y se sube `escala` si hace falta.
- **Uniones de los monumentales en las diagonales de la sala** (3,24 m, sin rejilla de 1 m): se cubren con contrafuertes; si queda a la vista un hueco, se ajusta la pieza o se añade un contrafuerte.
- **Comparte `CristalDrazgo` con la cámara de la llama:** tocar su modelo exige pasar las pruebas del tramo 3.
- **Panorámica:** las luces nuevas no deben alterar su aspecto ni su coste.

## Preguntas abiertas

- Ninguna. Valores por defecto en «Diseño» (todos ajustables tras ver las fotos).

## Historial

- 2026-12-21 — borrador; pausada a la espera de `vista-arcana`.
- 2026-12-21 — retomada tras fusionar `vista-arcana` (`12eb65c`): el oratorio ya trae su luz y motas, queda solo verificarlo; SPEC completo, pendiente de aprobación.
- 2026-12-21 — aprobada por Álvaro.
- 2026-12-21 — implementada: `pruebas.bat cambios` en verde (654 s, 0 fallos); 136–180 fps a 1080p en todo el tramo 4 y la panorámica. CA8 (a ojo) lo valida Álvaro jugando.
