# La noche del Descenso: atmósfera, decorado, sonido y el remate del poblado

- **Tarea:** `t5-atmosfera`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-22 · **Última revisión:** 2026-12-22

**Depende de `t5-refugiado` fusionada en `main`** (toca los mismos archivos: `decorado_descenso`, `tramo_descenso`,
`mapa_descenso`, `zarza`, `sonidos`). Antes de implementar: traer `main` a esta rama y comprobar que existe
`scripts/personajes/refugiado.gd`. Si no, parar y decirlo. El árbol hueco es de esa tarea: aquí no se rehace.

## Petición original

> La atmósfera, el decorado y el sonido del descenso. Lee docs/niveles/tutorial_05_prompt.md §1, §6, §8 (F9) y el
> beat ⑭; mira los mapas. Ficha: acabado_visual. Parte de la Atmosfera y la Vegetacion de los otros tramos.
>
> Alcance:
> - Luz de §6: cinco haces de luna (sombra solo en el del ejército), antorcha y tres braseros.
> - Las luces del poblado, en cuatro sitios y cada vez más grandes: 5, 9, 15 y unas 40 con tejados. Ninguna blanca.
> - La cuesta: árboles sueltos inclinados ladera abajo, piedrecillas que ruedan y espuma en el arroyo.
> - Roca de los cortes, orilla, zarzas y tablones con su aspecto definitivo (por código, como el resto).
> - El remate de ⑭: silencio, grillos, voces y tejados en silueta antes del «Continuará…».
> - Niebla del vado y partículas de §6.
> - Sonido: emisores con nombre, sin grabación si no la hay. Escribe docs/niveles/tutorial_05_audio.md con lo que
>   falta. No descargues nada sin preguntarme.
> - Sustituye los clips provisionales por los de clips-esqueleto-descenso.
>
> Hecha cuando: se nota que es una cuesta abajo en cualquier foto; el poblado se acerca en cada recodo; ≥ 60 fps a
> 1080p en todo el tramo, también con el ejército en marcha (amplía tutorial_rendimiento). Fotos por beat en
> arte/previews/tutorial_05/.

## Resumen

El tramo 5 pasa de greybox a su aspecto final: noche con luna y fuegos, roca y arroyo de verdad, suelo que dibuja la
pendiente, el poblado que asoma cada vez más cerca y un final de unos 6 s ante sus tejados. No cambia ninguna regla de
juego ni por dónde se pisa.

## Experiencia de juego buscada

Bajar hacia casa de alguien. Al principio, un puñado de luces en el fondo de un barranco; cada vez hay más, más grandes
y más cerca, hasta verse tejados. Después del muro, se calla el viento, cantan los grillos, la cámara avanza hasta las
casas y aparece «Continuará…». Todo cálido lo del poblado; azulado lo de la noche; nada blanco puro.

## Alcance

- **Incluye:** luz, decorado definitivo del tramo 5, vegetación y detalle de suelo, piedrecillas, espuma, niebla del
  vado, partículas, las cuatro hondonadas con luces, tejados, el remate de ⑭, emisores de sonido, documento de audio,
  los clips `empujar`, `golpear_escudo` y `golpear_suelo`, rendimiento y fotos.
- **No incluye:** grabaciones ni descargas; música; la entrada del poblado; el árbol hueco, el niño y su sollozo
  (`t5-refugiado`); el objeto del altar; cambios en colisiones pisables, rutas, combates o la cámara de juego; escalones
  nuevos; `jugar_tabas` y `tocar_cuerno` (ya enchufados); el vistazo de cámara en perspectiva.

## Diseño

Coordenadas locales del tramo 5 (mundo = local + (184, 0, −295)). Referencia de encuadre (ortográfica, 16:9): normal
≈ 15 × 8,5 m, lejos ≈ 19,5 × 11 m. En pantalla: derecha = (+x, −z), arriba = (−x, −z).

### Luz

- `AtmosferaDescenso extends Atmosfera`, datos puros en `MapaDescensoAtmosfera`, hija de `Tramo5`.
- **Haces** (radio según §6, ajustable): (8,5, 172) 2,4; (36, 156) 2,2; (46, 92) 4, **la única luz con sombra del
  tramo**; (78, 43) 2. El quinto, (46,5, 83,8), ya lo pone `Ejercito._poner_haz()`: no se duplica.
- **Antorcha** (47,4, 130,4): ya existe (`EncuentrosDescenso._crear_antorcha()`); solo aspecto definitivo y chispas.
  Si `EncuentrosDescenso` está apagado por un guion, no pasa nada.
- **Braseros** nuevos en (31,5, 127), (52,6, 59) y (64,6, 9): pieza del kit, `LuzParpadeo` (grupo `luces_descenso`),
  sin sombra, colisión pequeña como los de otros tramos. Que no corten ninguna ruta de los guiones.
- **Más claro según se baja:** la luz ambiente sube suave con la bajada (±15 %, ajustable) y vuelve a su valor fuera
  del tramo. **La densidad de niebla volumétrica la gobierna `AtmosferaRuinas`: no escribirla.** Un tramo no nombra a
  otro: se llega al entorno por el `World3D`/`WorldEnvironment`.
- Se quita el tinte provisional por altura de `TramoDescenso.material_suelo()`.

### La bajada: dibujo en el suelo

- Vegetación `VegetacionDescenso extends Vegetacion`, todo sin colisión y con `MultiMesh`.
- **Regueros secos** (franjas oscuras estrechas que siguen la máxima pendiente), **hierba peinada** ladera abajo y
  **raíces** cruzadas, sobre todo en las zonas anchas: explanada del ejército, campo de los troncos, rellano del muro y
  orillas. Las raíces, planas: no deben parecer un peldaño.
- **Árboles** inclinados 5–10°: ya lo hace `inclinacion_arbol()`; solo comprobar que se lee en las fotos.
- **Piedrecillas:** cada 4–9 s, 3–6 guijarros ruedan ~2 m ladera abajo cerca de lo que se ve, sin colisión, ni daño,
  ni parecido a un tronco (pequeñas y sin aviso sonoro fuerte).
- **Espuma** en el arroyo donde pierde altura y alrededor de las piedras del vado.

### Aspecto definitivo

Por código y con materiales compartidos (`Recursos.obtener()`), sin cambiar ninguna colisión: roca facetada en los
cortes y rocas que se saltan (la tapa sigue plana y a ras), orilla con piedras y barro, orla de matas y piedras en vez
de esferas, tronco de la zanja, poste del cuerno, zarzas, tablones podridos (con rendijas por las que se ve la luz de la
llamita). Las zarzas y los tablones conservan sus estados y señales.

### Partículas y niebla

Luciérnagas en (33, 167), (62, 45) y (62, 3); niebla baja en el vado (`FogVolume`, como `AtmosferaRuinas`); polvo de los
troncos y chispas de las zarzas (comprobar lo que ya emiten y completar).

### El poblado que se acerca

Decorado puesto cerca de cada mirador: **hondonada** fuera de lo pisable, sin árboles, donde el suelo cae 2–4 m hacia
un fondo oscuro, con *sprites* cálidos que titilan (un `MultiMesh`, sin luces reales salvo una tenue opcional). La
hondonada es terreno de verdad (rebaje en `CampoDescenso`), nunca tapa nada y no cambia lo pisable.

| Nº | Se ve desde | Centro orientativo | Luces | Tamaño del punto | Además |
|---|---|---|---|---|---|
| 1 | ① el título | ~9 m al norte de (17, 185,5) | 5 | 0,12 m | — |
| 2 | el borde norte del terraplén (33, 113) | ~(33, 104) | 9 | 0,18 m | — |
| 3 | la orilla sur del vado (49, 76) | ~(55, 72) | 15 | 0,24 m | alguna silueta de tejado |
| 4 | ⑭ | z de −4 a −14, x ≈ 62 | ~40 | 0,30 m | tejados en silueta, humo, ventanas |

Los centros se ajustan con foto. **Regla:** desde su mirador, con zoom normal, el grupo se ve entero en la mitad
superior de la pantalla (preferiblemente a la derecha). Si un sitio no tiene hueco, se mueve el mirador a otro punto del
mismo recodo y se anota aquí. Colores de la gama ámbar/naranja; ningún canal deja el color cerca del blanco.
Los tejados son mallas low-poly por código, fuera de lo pisable.

### El remate de ⑭

1. Al pasar z = 7 (recodo, con control): el viento baja a silencio en 1,5 s y quedan los grillos.
2. Al llegar a la línea del `FinProvisional` (z = 2,5): se quita el control, menú bloqueado, caballero sin poder ser
   herido, se para y mira al norte.
3. La cámara avanza hacia los tejados en 2 s (`CamaraIso.enfocar()`, hasta unos (62, −8), encuadre lejos).
4. 4 s quieta: grillos, luciérnagas, humo; emisores de perro, puerta y voces (mudos por ahora).
5. «Continuará…» (3 s), fundido (1 s) y la demo, conservando esperanza y oro, como hoy.

No se puede saltar (≈ 6 s antes del texto). La pausa lo congela. Se monta como paso previo opcional de
`FinProvisional` (p. ej. un `Callable antes` que se espera) con un componente `RemateDescenso`; el comportamiento sin él
no cambia.

### Sonido

Decisión de Álvaro: suenan los sintéticos que ya existen; no se descarga nada.

- **Con sonido sintético (ya en `Sonidos`):** `viento`, `grillos`, `arroyo` (emisores en el tramo), y los eventos de
  juego ya conectados.
- **Mudos, con emisor y nombre:** `poblado_lejano` (uno por hondonada, con más volumen y alcance en cada una), `perro`,
  `puerta_poblado`, `voces`. Si hace falta, sus entradas en `Sonidos` sin sintético.
- `docs/niveles/tutorial_05_audio.md` (como `tutorial_04_audio.md`): todos los eventos del tramo, cuáles suenan
  sintéticos, cuáles mudos y qué grabación pide cada uno. Actualizar `juego/audio/LEEME.md`.

### Los tres clips

| Clip | Dónde | Cómo |
|---|---|---|
| `empujar` | `TramoDescensoTroncos._gesto()` (hoy, un tajo) | El fotograma `F_SOLTAR_TRONCO` = 14 cae a los `t_gesto` (0,8 s). Manos vacías mientras empuja (`ArmasDejadas`), con la espada de atrezo clavada al lado; las recupera al acabar, al armarse, al ser herido y al reiniciar. **Mover `MapaDescenso.LENEROS` de x = 34,4 a x = 35,85** (eje del tronco 0,45 m por delante) |
| `golpear_escudo` | `MuroEscudos`, los tres golpes antes de avanzar (hoy `bloquear`) | Tres seguidos de 0,5 s; `golpe_escudos` en `F_GOLPE_ESCUDO` = 7. Mantener el tiempo hasta avanzar |
| `golpear_suelo` | `Ejercito`, el aviso (hoy `atacar_5_golpe_final`) | El golpe de sonido en `F_GOLPE_SUELO` = 8 |

Añadirlos en `Esqueleto._clips_accion()`. Ver `docs/esqueleto.md`, «Clips del descenso».

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Sombra | solo haz del ejército | no | `MapaDescensoAtmosfera` |
| Ambiente según se baja | hasta +15 % | sí | `AtmosferaDescenso` |
| Piedrecillas | cada 4–9 s | sí | `AtmosferaDescenso` o componente propio |
| Luces del poblado | 5 / 9 / 15 / ~40 | sí | `MapaDescensoAtmosfera` |
| Remate: viaje / quieta | 2 / 4 s | sí | `RemateDescenso` |

### Casos límite

- Muere o reinicia: la atmósfera no guarda estado; el viento vuelve al reaparecer.
- Llegar a ⑭ con arqueros del muro vivos o flechas en el aire: no le hacen daño durante el remate.
- Entrar en el recodo y volver atrás: el viento vuelve.
- Cruzar la línea en el aire o atacando: el remate empieza cuando hay control y está en el suelo.
- Zoom cerca o lejos puesto por el jugador: el remate fuerza lejos; las hondonadas se comprueban en normal.
- Con túnica: las marcas turquesa de los dormidos se siguen leyendo sobre el suelo nuevo.
- Guiones que apagan el tramo (`TramoDescenso.apagar()`): la atmósfera y el decorado siguen; no dependen de enemigos.
- Vista libre y panorámica del mirador: el tramo 5 sigue oculto, con su atmósfera incluida.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Luces del poblado | Hondonadas cercanas, en juego | Vistazo de cámara en perspectiva (corta el juego, caro); ambas | Álvaro |
| Remate | Escena corta con la cámara | Alargar el recodo (mapa y pruebas); quieto sin mover cámara | Álvaro |
| Leer la bajada en zonas anchas | Dibujo en el suelo | Escalones (cambian los combates); solo los bordes | Álvaro |
| Sonido | Sintéticos; perro, puerta y voces mudos | Buscar CC0; todo mudo | Álvaro |
| `poblado_lejano` | Mudo (no hay sintético) | Inventar uno: sonaría a ruido. El «con más sonido» de §6 no se oirá hasta tener grabación | Claude |
| Remate no saltable | Son ≈ 6 s y se ve una vez | Saltarlo: más código para poco | Claude |
| Leñeros | Se mueven a x = 35,85 | Estirar el clip: no toca el tronco | Claude |

## Impacto en lo existente

- El «en cualquier foto» se cumple con dibujo en el suelo, no con relieve: la cámara ortográfica aplana 12°. Lo valida
  Álvaro con las fotos.
- §6 dice que las luces están «al norte y más abajo»: se cumple con un decorado por mirador, no con un poblado único.
  Anotarlo en el documento del nivel.
- Mover a los leñeros afecta a `t5_troncos`, `t5_terraplen` y `prueba_mapas_descenso`.
- El remate alarga `FinProvisional`: revisar los guiones que esperan el cambio a la demo.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `scripts/escenario/atmosfera_descenso.gd`, `mapa_descenso_atmosfera.gd`, `vegetacion_descenso.gd`, `remate_descenso.gd`, `poblado_lejos.gd` (nuevos) | Noche, datos, suelo, ⑭ y hondonadas |
| `scripts/escenario/decorado_descenso.gd` | Aspecto definitivo (si pasa de ~400 líneas, repartir: roca, arroyo, poblado) |
| `scripts/escenario/tramo_descenso.gd` | `_ready()`, `material_suelo()`, `estorba_arbol()` (hondonadas, sin consumir `rng`) |
| `scripts/escenario/campo_descenso.gd`, `mapa_descenso.gd` | Rebajes de las hondonadas, `LENEROS` |
| `scripts/escenario/fin_provisional.gd` | Paso previo opcional; comentario de cabecera (hoy dice tramo 3) |
| `scripts/escenario/zarza.gd`, `tablones_podridos.gd` | Solo mallas y chispas |
| `scripts/escenario/tramo_descenso_troncos.gd`, `muro_escudos.gd`, `ejercito.gd`; `scripts/personajes/esqueleto.gd` | Los tres clips |
| `scripts/nucleo/sonidos.gd`, `audio/LEEME.md`, `docs/niveles/tutorial_05_audio.md` | Eventos mudos y lista |
| `arte/shaders/` | Espuma y regueros si hacen falta |
| `pruebas/guiones/t5_recorrido.gd`, `tutorial_rendimiento.gd`, `t5_troncos.gd`, `t5_muro_*.gd`, `t5_ejercito_*.gd`; `pruebas/unitarias/prueba_mapas_descenso.gd`; `cobertura.txt` | Comprobaciones |
| `docs/niveles/tutorial_05_prompt.md`, `tutorial_05_nivel.json`, `docs/esqueleto.md` | Lo que cambie |

(Rutas relativas a `juego/` salvo `docs/`.)

## Conocimiento

- **Leer para implementar:** `mecanicas/acabado_visual.md`, `mecanicas/sonido.md`, `estructura/escenario_tramos.md`
  («El tramo 5», `vegetacion.gd`, `atmosfera_ruinas.gd`), `estructura/pruebas.md`, `mecanicas/zarzas_y_tablones.md`,
  `mecanicas/troncos_rodantes.md`, `estructura/personajes.md` (`ArmasDejadas`, clips).
- **Actualizar o crear al terminar:** `acabado_visual` (apartado «El tramo 5 de noche»), `sonido`, `escenario_tramos`
  (archivos nuevos, obligatorio por `prueba_salud`), `troncos_rodantes`, `tutorial` o `mundo_continuo` (remate),
  `pruebas`; palabras clave «hondonada», «poblado», «remate», «reguero».
- **Corregido durante el refinado:** `estructura/escenario_tramos.md`: el `FinProvisional` está en el tramo 5, no en el 4.

## Arte y sonido

Sin `.glb` nuevos ni regenerados (los clips ya están). Piezas por código y del kit. No se lee ni modela nada de
personajes. Sonido: ver arriba.

## Plan de implementación

1. Comprobar la dependencia. Medir arranque y fps del tramo antes de tocar (`tutorial_rendimiento` con ventana).
2. Los tres clips y los leñeros, con sus comprobaciones.
3. `AtmosferaDescenso`: luces, ambiente, partículas, niebla, emisores. Fotos.
4. Suelo y bajada: regueros, hierba, raíces, piedrecillas, espuma; quitar el tinte. **Enseñar la explanada a Álvaro
   antes de seguir.**
5. Aspecto definitivo de roca, orilla, orla, zarzas y tablones.
6. Hondonadas y tejados. **Enseñar las cuatro fotos antes de seguir.**
7. Remate de ⑭ (GIF).
8. Rendimiento en cada beat y con el ejército; documento de audio; fotos finales en
   `arte/previews/tutorial_05/atmosfera/`; `pruebas.bat cambios` y `pruebas.bat extra`.
9. Actualizar documentos del nivel y fichas.

## Criterios de aceptación

- [x] **CA1** — Cuatro haces nuevos más el del ejército existente, una sola sombra, antorcha y tres braseros. ·
  `prueba_mapas_descenso`, `t5_recorrido`.
- [x] **CA2** — Las cuatro hondonadas tienen 5, 9, 15 y ≥ 36 luces, cada vez más grandes, ninguna blanca, fuera de lo
  pisable. · `prueba_mapas_descenso`.
- [x] **CA3** — Desde cada mirador, con zoom normal, su grupo cae dentro de la pantalla. · `t5_recorrido` (proyección con
  la cámara) y foto.
- [x] **CA4** — La bajada se lee en las fotos, también en la explanada. · Álvaro.
- [x] **CA5** — El remate: sin control ni daño, cámara a los tejados, «Continuará…» y la demo con esperanza y oro. ·
  `t5_recorrido`; GIF.
- [x] **CA6** — Emisores con nombre; los mudos, listados en `tutorial_05_audio.md`. · `t5_recorrido` y lectura.
- [ ] **CA7** — `empujar`, `golpear_escudo` y `golpear_suelo` en su sitio; las manos del leñero tocan el tronco. ·
  `t5_troncos`, un `t5_muro_*`, un `t5_ejercito_*`; GIF.
- [x] **CA8** — ≥ 60 fps a 1080p en cada beat y con el ejército en marcha y peleando. · `tutorial_rendimiento` con
  ventana.
- [x] **CA9** — El arranque no sube más de 1 s (si sube, preguntar). · medida antes/después.
- [x] **CA10** — Se va y se vuelve a todas partes; nada nuevo tapa lo pisable. · `t5_recorrido`, `t5_limites`, fotos.
- [x] **CA11** — `pruebas.bat cambios` en verde, sin errores ni fugas; fotos por beat. ·

## Pruebas

Sin guiones nuevos. Comprobaciones en `prueba_mapas_descenso`, `t5_recorrido`, `t5_troncos`, un guion del muro y uno del
ejército; sitios por beat en `tutorial_rendimiento` (opción `--solo_t5`). Se rompe a propósito: una segunda luz con
sombra; una luz blanca; una hondonada dentro de lo pisable; el remate sin proteger al caballero; no devolver la espada
al leñero; el clip del muro sin cambiar.

## Riesgos

- **Hueco para las hondonadas 1 y 3:** hay poco bosque libre; puede tocar mover el mirador o el centro.
- **Que las hondonadas parezcan farolillos en el suelo y no un pueblo lejano:** se decide con las fotos del paso 6.
- **fps:** 31 esqueletos, sombra en la explanada y mucho `MultiMesh`. Primer recorte: partículas y densidad de hierba;
  la sombra del ejército es lo último que se toca.
- Los regueros pueden confundirse con caminos: estrechos y oscuros.

## Preguntas abiertas

- (ninguna)

## Historial

- 2026-12-22 — creada.
- 2026-12-22 — aprobada por Álvaro.
- 2026-12-23 — implementada. `pruebas.bat cambios` en verde (completa); `tutorial_rendimiento` 52/0 (81–101 fps a 1080p en
  el tramo 5); arranque 10,8 → 11,2 s. Cambios sobre lo aprobado:
  - Miradores de las hondonadas: (19,185.5), (31,113), (52,59) y, la cuarta, el encuadre del remate (CA3: desde el camino
    solo se ve en parte).
  - A petición de Álvaro («demasiado cuadrada»), las esquinas norte del terraplén son curvas (cambia lo pisable) y los
    cortes llevan peñascos en el canto.
  - `ReglasTronco.toca`: un tronco ya no alcanza lo que queda a más de 0,25 m por detrás de él.
  - CA5: enseñado con vídeo y tira de fotogramas, no GIF; el paso a la demo no se ejercita (código sin cambios).
  - CA7 **sin marcar**: los clips pasan sus pruebas, pero no hay GIF ni revisión visual de las manos del leñero.
