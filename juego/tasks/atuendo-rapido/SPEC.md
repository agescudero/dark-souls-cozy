# Cambio rápido de atuendo

- **Tarea:** `atuendo-rapido`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-20 · **Última revisión:** 2026-12-20

## Petición original

> Cambio rápido de atuendo con la cruceta, para todo el juego. Lee `docs/niveles/tutorial_04_prompt.md` §5.1 y §9 (`t4_atuendo`). Fichas: equipo, interfaz_y_controles, camara_y_fijado.
>
> Alcance:
> - Atuendos como datos en Equipo (lista ATUENDOS: caballero = coraza, espada y escudo; hechicero = túnica y bastón). La ruleta es invisible y solo incluye los que tienen todas sus piezas obtenidas: cruceta → al siguiente, ← al anterior (con dos, alternan). Teclado: → y ←. Regla en una clase pura con pruebas unitarias.
> - El cambio de fijado deja la cruceta: solo con el stick derecho, y en teclado con la rueda del ratón. Actualiza Controles, la tabla de controles, la chuleta, IconosEntrada (marca nueva {atuendo}, con su icono generado) y textos.csv.
> - Cambio de 0,35 s con destello cálido breve (nada blanco) y sonido atuendo_cambio (emisor con nombre y sin grabación si no la hay). No se permite en el aire, atacando, rodando, aturdido, en cinemática ni sin control: se ignora.
> - Vida: se conserva el daño recibido y nunca baja de 1. Maná: se conserva. Mira antes qué hace hoy Jugador.equipar() y no dupliques.
> - Jugador emite atuendo_cambiado(id) (la usará la vista arcana).
> - El menú de equipo sigue en Start, igual.
>
> Fuera de alcance: el aviso del tutorial (va en t3-cristal-pila) y negar el cambio sobre suelo arcano (va en vista-arcana).
>
> Hecha cuando: en la demo alterno caballero y hechicero con la cruceta, con la vida y el maná bien; en el tutorial, antes del sombrero, la cruceta no hace nada; el fijado se cambia con el stick derecho y no con la cruceta. Unitaria de la ruleta y guion atuendo_rapido.

## Resumen

Una ruleta invisible de atuendos (`caballero`, `hechicero`, datos en `Equipo`) que se recorre con la cruceta ← → (teclado: ← →) en un cambio de 0,35 s con destello cálido y sonido. Para liberar la cruceta y las flechas, el cambio de fijado pasa solo al stick derecho y a la rueda del ratón (contextual: con un enemigo fijado la rueda cambia de objetivo; sin fijado sigue siendo zoom). `Jugador.equipar()` pasa a una única regla de vida («se conserva el daño, mínimo 1, sin trampa de curarse alternando»).

## Experiencia de juego buscada

Cambiar de caballero a hechicero (y al revés) en mitad de un combate, sin abrir menús, con un gesto breve y legible: un destello cálido sobre el cuerpo, un chasquido y el aspecto nuevo. El menú de equipo queda como herramienta de depuración. Con el mando, la cruceta ←→ son atuendos, ↓ guardar armas y el stick derecho fija (←→) y hace zoom (↑↓).

## Alcance

- **Incluye:** lista `ATUENDOS` en `Equipo`; clase pura `RuletaAtuendos`; clase pura `VidaPorEquipo` (regla de vida única); acciones `atuendo_sig` / `atuendo_ant`; cambio de fijado solo con stick derecho y rueda (contextual); estado/componente de cambio de 0,35 s con destello y sonido; señal `Jugador.atuendo_cambiado(id)`; marca `{atuendo}` con icono generado; chuleta, tabla de controles, cabecera de `Controles` y fichas; pruebas.
- **No incluye:** el aviso `t4_atuendo` del tutorial (va en `t3-cristal-pila`: aquí solo se garantiza que el cambio funciona y que la marca `{atuendo}` existe); negar el cambio sobre suelo arcano (va en `vista-arcana`; este SPEC deja un único punto de entrada, `puede_cambiar_atuendo()`, donde engancharlo); cambiar el menú de equipo (sigue en Start, con ← → dentro del menú como hasta ahora).

## Diseño

### Atuendos como datos (`Equipo`)

`const ATUENDOS := [ {id: &"caballero", piezas: [CORAZA, ESPADA, ESCUDO]}, {id: &"hechicero", piezas: [TUNICA, BASTON]} ]` (diccionarios o `Atuendo` Resource ligero; decide el implementador, pero como datos en `equipo.gd`). Una pieza por ranura: la vestimenta es la que tiene `ranura == VESTIMENTA`; arma y defensa son las demás. Añadir un atuendo = una entrada.

### Ruleta (`RuletaAtuendos`, pura, `scripts/equipo/ruleta_atuendos.gd`)

Funciones estáticas sobre un `Equipo` (sin motor):
- `disponibles(equipo) -> Array[StringName]`: ids de `ATUENDOS`, en orden, cuyas piezas están **todas** obtenidas (`equipo.tiene()`).
- `actual(equipo) -> StringName`: el atuendo cuyas piezas son **exactamente** lo puesto (vestimenta, arma y defensa coinciden, y la ranura que el atuendo no cubre está vacía); `&""` si lo puesto no es un atuendo (conjunto raro montado con el menú, p. ej. caballero sin escudo).
- `destino(equipo, sentido: int) -> StringName`: el atuendo al que se pasa, o `&""` si no hay cambio:
  - sin disponibles → `&""`;
  - `actual` entre los disponibles → el siguiente (`sentido = +1`) o el anterior (`-1`), circular; con un solo disponible y es el actual → `&""`; con dos, `+1` y `-1` alternan;
  - `actual` vacío o no disponible (conjunto raro) → el **primero** disponible con `+1` y el **último** con `-1` («el siguiente atuendo entero»); con uno solo disponible, ese.
- `aplicar_a(equipo, id)`: pone las piezas del atuendo (vestimenta primero, luego arma y defensa, usando `Equipo.cambiar`). La ranura de arma o defensa que el atuendo no cubre se deja en `NADA` (el hechicero no lleva escudo; `cambiar` ya lo guarda por incompatible).

### Regla de vida (`VidaPorEquipo`, pura, `scripts/equipo/vida_por_equipo.gd`)

Una sola regla, la usan **el menú y la ruleta** (ambos pasan por `Jugador.equipar()`):

- Se guarda `dano_oculto` (entero, 0 al empezar): el daño que el tope de 1 rombo «se tragó».
- `tras_cambio(vida, max_antes, max_ahora, oculto) -> {vida, oculto}`:
  - `dano_real = (max_antes − vida) + oculto`;
  - `vida_nueva = clamp(max_ahora − dano_real, 1, max_ahora)` (si `vida <= 0` no se llama: está muerto);
  - `oculto_nuevo = max(0, dano_real − (max_ahora − 1))`;
  - si `vida_nueva == max_ahora`, `oculto_nuevo = 0` (vida llena: sin deuda).
- Ejemplos (caballero máx 4, hechicero máx 3): 4/4 → 3/3 → 4/4. 3/4 → 2/3 → 3/4. 1/4 → 1/3 (oculto 1) → 1/4 (no 2/4: sin trampa). 2/3 → 3/4 (hoy daría 2/4).
- `Jugador.dano_oculto` se pone a 0 al reaparecer, al reiniciar y cuando la vida llega a llena por cualquier vía (curarse, memorial); el implementador lo cuelga del mismo punto que emite `vida_cambiada`.

### Cambio de atuendo (jugador)

- **Entrada:** acciones `atuendo_sig` (cruceta →, tecla →) y `atuendo_ant` (cruceta ←, tecla ←). Se leen en `Jugador._leer_botones` / componente nuevo `CambioAtuendo` (`scripts/personajes/cambio_atuendo.gd`, como `Curarse`: estado propio `Estado.ATUENDO`).
- **Cuándo se puede** (`puede_cambiar_atuendo()`): `estado == LIBRE`, `is_on_floor()`, `con_control()`, vivo, sin cinemática, sin menú abierto, sin `_t_sin_entrada > 0` y con `RuletaAtuendos.destino()` distinto de `&""`. Si no: la pulsación se ignora **sin sonido ni gesto**. (Cubre aire, atacando, rodando, aturdido, herido, bloqueo, lanzando, curándose, en cinemática y sin control.) Con la guardia alta sí se puede: el cambio la baja si el escudo se va.
- **Durante los 0,35 s** (`t_cambio`, ajustable): estado `ATUENDO`, el caballero se frena (como `Curarse`), no ataca ni bloquea, los búferes de ataque / rodar / salto se vacían (al acabar no sale nada pulsado durante el gesto). Sin cancelaciones.
- **Momento del intercambio:** a los 0,12 s (≈ 3 fotogramas a 24 fps, pico del destello) se aplica el atuendo (`equipar` de las tres ranuras) y se emite `atuendo_cambiado(id)`; los 0,23 s restantes son recuperación.
- **Destello:** `Efectos.destello()` con color cálido (≈ `Color(1.0, 0.72, 0.30, 0.6)`; **prohibido blanco**), breve; el aspecto cambia en el pico. Si hace falta un destello más corto, usar `Efectos.brillo()`. Todo vive en `Efectos` (nada de crear temporizadores a mano).
- **Sonido:** evento `atuendo_cambio` en `Sonidos` (`reproducir`, con posición del jugador). El evento tiene sonido provisional generado (un «fshh» corto con un tintineo cálido, 0,3 s) y, si hay un WAV en la carpeta de audio, se usa ese; sin grabación no falla ni avisa. Emisor con nombre y registrado como los demás (ver `Sonidos._provisional` y la ficha de sonido).
- **Vida, maná y velocidad:** `Jugador.equipar()` se refactoriza para usar `VidaPorEquipo` en vez de su regla actual («cura si estaba llena y recorta al máximo»); el maná se conserva tal como hoy (`mana = mini(mana, mana_max)` solo si hay túnica; el valor no se toca al quitarla ni se rellena al cambiar) y solo se recupera con la túnica (`_recargar_mana`). La tarea no cambia esa parte de `equipar()`, solo la fija con una prueba en el guion. `_aplicar_velocidad()` y `funda.equipo_cambiado()` se llaman como hoy. Cambiar de atuendo hace **una sola** llamada coherente (el implementador evita emitir `equipo_cambiado` tres veces: aplicar las tres ranuras con el equipo puro y llamar al efecto del jugador una vez, o permitir `equipar` por lote).
- **Señal:** `signal atuendo_cambiado(id: StringName)` en `Jugador`.
- **Menú de equipo:** sin cambios de interfaz. Si se monta un conjunto que no es de la lista, el siguiente cambio pone «el siguiente atuendo entero» (ver `destino`).
- **Demo y tutorial:** la demo empieza con todo → ruleta [caballero, hechicero]. El tutorial empieza con solo la coraza (`empezar_sin_armas`): ruleta vacía; tras recoger espada y escudo: [caballero] → la cruceta no hace nada; tras obtener túnica y bastón con el sombrero: [caballero, hechicero].

### Controles

- **Atuendo:** `atuendo_sig` = cruceta → + tecla →; `atuendo_ant` = cruceta ← + tecla ←.
- **Fijado:** `fijar_izq` / `fijar_der` se quedan con **solo el stick derecho X** (zona muerta 0,5, igual que hoy). Pierden la cruceta y las flechas.
- **Rueda del ratón (contextual):** acciones nuevas `rueda_arriba` / `rueda_abajo` (`MOUSE_BUTTON_WHEEL_UP` / `WHEEL_DOWN`) que sustituyen a la rueda en `zoom_cerca` / `zoom_lejos`. Se leen como **evento** (la rueda no queda «recién pulsada»), como ya hace `CamaraIso._unhandled_input`:
  - con el caballero **con enemigo fijado** (`jugador.fijado != null`): rueda abajo = fijado siguiente (`siguiente(1)`), rueda arriba = anterior (`siguiente(-1)`); la cámara **ignora** la rueda;
  - **sin fijado:** la rueda hace zoom (arriba = acercar, abajo = alejar), como hoy.
  - Re Pág / Av Pág y el stick derecho ↑↓ siguen haciendo zoom siempre.
  - Un único sitio lee la rueda y decide (p. ej. `Controles`/`CamaraIso` pregunta a `Fijador`), para que un mismo evento no cambie de objetivo y de zoom a la vez.
- `Controles.derecho_vertical()` se conserva (el stick derecho sigue repartiéndose entre fijado y zoom).
- Cabecera de `Controles` y comentarios (`fijador.gd`, `camara_iso.gd`) puestos al día.

### Interfaz

- **Tabla de controles** (`ia/conocimiento/mecanicas/interfaz_y_controles.md`):
  | Acción | Mando | Teclado / ratón |
  |---|---|---|
  | Cambiar de atuendo | cruceta ← → | ← → |
  | Cambiar de fijado | stick derecho a un lado | rueda del ratón (con enemigo fijado) |
  | Zoom | stick derecho ↑ ↓ | Re Pág / Av Pág o rueda (sin enemigo fijado) |
- **Chuleta** (`interfaz.gd`, label `ayuda`): mando: «cruceta ← → atuendo · stick der. ← → cambiar de enemigo · stick der. ↑ ↓ zoom»; teclado: «← → atuendo · rueda cambiar de enemigo (si hay uno fijado) o zoom · RePág AvPág zoom».
- **`IconosEntrada`:** marca `{atuendo}`: Xbox → icono nuevo `cruceta_lr` (cruceta con ← y → resaltadas, generado en `generar_iconos.gd` como `ui/iconos/xbox/cruceta_lr.svg`, mismo estilo SVG neutro: fondo `#1d1b20`, borde `#e8e2d0`); PlayStation → texto `◀▶`; teclado → texto `← →`. Se corre el generador y `--import`.
- **`textos.csv`:** sin claves nuevas en esta tarea (`t4_atuendo` lo añade `t3-cristal-pila`); se comprueba que ninguna clave existente menciona la cruceta/flechas para cambiar de fijado (hoy ninguna). Se añade una clave de prueba solo si `prueba_iconos` la necesita.

### Parámetros

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Duración del cambio | 0,35 s | sí | `CambioAtuendo.DURACION` / export de `Jugador` |
| Instante del intercambio | 0,12 s | sí | `CambioAtuendo.T_INTERCAMBIO` |
| Color del destello | (1,0, 0,72, 0,30, 0,6) | sí | `CambioAtuendo.COLOR_DESTELLO` |
| Zona muerta del stick derecho (fijado) | 0,5 | sí | `Controles` |
| Orden de la ruleta | caballero, hechicero | sí (datos) | `Equipo.ATUENDOS` |

### Casos límite

- **Muere / reaparece** durante el cambio: el estado `ATUENDO` se aborta como cualquier otro (`MUERTO`); si el intercambio no llegó a aplicarse, no se aplica; `dano_oculto = 0` al reaparecer.
- **Pausa o menú de equipo abierto:** el árbol está pausado; las acciones no se procesan. Al cerrar el menú, `_t_sin_entrada` evita que la pulsación que lo cerró cambie de atuendo.
- **Armas guardadas** (`funda`): el cambio sigue la regla actual de `funda.equipo_cambiado()` (lo nuevo va adonde estén las armas).
- **Guardia alta** con escudo al pasar a hechicero: `equipar` ya la apaga (`guardia_alta=false`).
- **Con un enemigo fijado** al cambiar: el fijado se conserva.
- **Dos pulsaciones seguidas:** la segunda se ignora (estado `ATUENDO`); no hay búfer.
- **Zoom forzado (sala del foso) / cámara de cine:** sin efecto; con cinemática (`GUION`) la pulsación se ignora.
- **Mando y teclado a la vez:** `atuendo_sig` tiene las dos entradas; pulsar las dos en el mismo fotograma cambia una sola vez.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Rueda del ratón | Contextual: con enemigo fijado cambia de objetivo; sin fijado, zoom. Re Pág/Av Pág siempre zoom | Rueda solo para fijado (se perdía el zoom con ratón); rueda solo zoom y otra tecla para fijar (no cumplía la petición) | Álvaro |
| Regla de vida | Única en `equipar()`: conserva el daño, mínimo 1, con `dano_oculto` para que alternar no cure | Regla nueva solo en la ruleta (dos reglas); sin parche (curaba 1 rombo por ciclo) | Álvaro |
| Estado del jugador | Estado propio `ATUENDO` y componente `CambioAtuendo`, como `Curarse` | Hacerlo dentro de `_estado_libre` (haría crecer `jugador.gd`, que ya pasa de 1.200 líneas) | Claude |
| Intercambio a mitad del gesto (0,12 s) | El aspecto cambia en el pico del destello, para no ver el salto | Cambiar al pulsar (se ve el «pop») o al final (el efecto llega tarde) | Claude |
| Sin búfer de la pulsación | Se ignora si no se puede | Búfer corto (encadenaría cambios al salir de una voltereta) | Claude (lo pide la petición) |
| Con un solo atuendo disponible y conjunto raro | Se pone ese atuendo entero | No hacer nada (el jugador no sabría por qué) | Claude |
| Destello cálido | `Efectos.destello` con ámbar | Blanco (prohibido por la petición) | Álvaro |
| Pulsación no permitida | Silencio total | Sonido de «no» (la petición dice «se ignora») | Álvaro |

## Impacto en lo existente

- **Entrada:** hoy `fijar_izq` / `fijar_der` usan cruceta, flechas y stick derecho; `zoom_cerca` / `zoom_lejos` usan la rueda. Se reparten como arriba. Afecta a `Controles`, `Fijador`, `CamaraIso._zoom`/`_unhandled_input`, a la chuleta de `interfaz.gd` y a `prueba_controles`/`prueba_proyecto` (lista de acciones).
- **Menú de equipo** (`interfaz.gd`, `ui_left`/`ui_right` en foco): sin cambios, solo cuando está abierto (pausa el árbol).
- **Vida:** cambia el comportamiento del menú en un caso: coraza → túnica con 3/4 deja 2/3 (hoy 3/3). Pruebas del guion `equipo` y `prueba_equipo` que dependan de la regla antigua se ajustan.
- **Pruebas que pulsan acciones:** `guiones/combate.gd` pulsa `fijar_der` (la acción sigue existiendo con el stick); `guiones/zoom.gd` usa `zoom_*`, `fijar_*`, `equipo`; hay que comprobar que siguen valiendo.
- **Tutorial:** sin cambios de escena. Hay que comprobar que con solo la coraza o con coraza + espada + escudo la ruleta no cambia nada.
- **Arcano:** ninguno (otra tarea), pero `puede_cambiar_atuendo()` es el sitio.
- **Memoria:** el destello usa `Efectos` (no deja nodos); `Recursos.obtener()` para lo repetido. El sonido provisional no es un `static var`.

### Archivos que se tocarán

| Archivo | Qué cambia (función o sección, si se sabe) |
|---|---|
| `juego/scripts/equipo/equipo.gd` | Constante `ATUENDOS` (datos); nada del motor |
| `juego/scripts/equipo/ruleta_atuendos.gd` (nuevo) | Regla pura: `disponibles`, `actual`, `destino`, `aplicar_a` |
| `juego/scripts/equipo/vida_por_equipo.gd` (nuevo) | Regla pura de vida con `dano_oculto` |
| `juego/scripts/personajes/jugador.gd` | `Estado.ATUENDO`, `signal atuendo_cambiado`, `dano_oculto`, `equipar()` (regla única; ver `equipar` ~l. 1123), `_physics_process` (match de estado), `puede_cambiar_atuendo()` |
| `juego/scripts/personajes/cambio_atuendo.gd` (nuevo) | Componente: `intentar(sentido)`, `estado_atuendo(delta, dir)` |
| `juego/scripts/personajes/fijador.gd` | Lectura de la rueda (contextual) y solo stick derecho; `actualizar()` ~l. 40 |
| `juego/scripts/escenario/camara_iso.gd` | `_unhandled_input` y `_zoom`: la rueda hace zoom solo sin fijado |
| `juego/scripts/nucleo/controles.gd` | `atuendo_sig/ant`, `rueda_arriba/abajo`; `fijar_*` solo stick; cabecera |
| `juego/scripts/nucleo/iconos_entrada.gd` | Marca `{atuendo}` en las tres familias |
| `juego/scripts/nucleo/sonidos.gd` | Evento `atuendo_cambio` (descripción + sonido provisional) |
| `juego/scripts/interfaz/interfaz.gd` | Texto de la chuleta (`ayuda`) |
| `juego/utilidades/generar_iconos.gd` | Icono `cruceta_lr` |
| `juego/ui/iconos/xbox/cruceta_lr.svg` (+ `.import`) | Generado |
| `juego/pruebas/unitarias/prueba_ruleta_atuendos.gd` (nuevo), `prueba_vida_por_equipo.gd` (nuevo) | Unitarias |
| `juego/pruebas/unitarias/prueba_controles.gd`, `prueba_iconos.gd`, `prueba_proyecto.gd`, `prueba_equipo.gd` | Ajustes al nuevo mapa y a la regla de vida |
| `juego/pruebas/guiones/atuendo_rapido.gd` (nuevo) | Guion del piloto |
| `juego/pruebas/guiones/equipo.gd`, `zoom.gd`, `combate.gd` | Solo si dejan de valer |
| `juego/pruebas/cobertura.txt` | Registrar `atuendo_rapido` para los archivos de equipo, jugador, controles y fijador |

## Conocimiento

- **Leer para implementar:** `ia/conocimiento/mecanicas/equipo.md`, `…/interfaz_y_controles.md`, `…/camara_y_fijado.md`; `ia/conocimiento/estructura/equipo.md`, `…/jugador.md`, `…/nucleo.md`, `…/interfaz.md`, `…/pruebas.md` (para registrar guion y unitarias); `…/sonido.md` si hay que añadir un evento; `docs/niveles/tutorial_04_prompt.md` §5.1 y §9.
- **Actualizar o crear al terminar:** mecánicas `equipo` (ruleta, regla de vida, señal), `interfaz_y_controles` (tabla de botones, marca `{atuendo}`, chuleta), `camara_y_fijado` (fijado solo con stick derecho y rueda contextual; zoom); estructura `equipo` (`ruleta_atuendos.gd`, `vida_por_equipo.gd`, `ATUENDOS`), `jugador` (`cambio_atuendo.gd`, `Estado.ATUENDO`), `nucleo` (acciones nuevas, marca), `pruebas` (unitarias y guion nuevos); `INDICE.md` de mecánicas con palabras clave «atuendo, ruleta, cruceta».
- **Corregido durante el refinado:** nada (las fichas coincidían con el código; solo se detectó que la rueda es zoom, ya recogido en `camara_y_fijado`).

## Arte y sonido

- **Arte:** sin modelos nuevos. Un icono SVG generado por código (`cruceta_lr`).
- **Sonido:** evento `atuendo_cambio` (≈ 0,3 s, «fshh» suave con tintineo cálido; sin picos agudos). Provisional generado por código; sustituible por un WAV con el mismo nombre en la carpeta de audio.

## Plan de implementación

1. Clases puras: `Equipo.ATUENDOS`, `RuletaAtuendos`, `VidaPorEquipo` y sus unitarias (validar rompiéndolas a propósito).
2. `Jugador.equipar()` con la regla única de vida + `dano_oculto` + puesta a cero; ajustar `prueba_equipo` y guion `equipo`. `pruebas.bat unitarias` en verde.
3. `Controles`: acciones `atuendo_*`, `rueda_*`; `fijar_*` solo stick; `Fijador` y `CamaraIso` con la rueda contextual; ajustar `prueba_controles`, `prueba_proyecto`, guiones `zoom` y `combate`.
4. `CambioAtuendo` y `Estado.ATUENDO`: gesto, destello, sonido, señal.
5. Interfaz: `IconosEntrada` `{atuendo}`, icono generado (+ `--import`), chuleta, cabecera de `Controles`.
6. Guion `atuendo_rapido` (ver criterios) y `cobertura.txt`.
7. Actualizar el conocimiento (fichas e índices de la sección «Conocimiento»).
8. `pruebas.bat cambios` en verde; enseñar a Álvaro una captura o GIF del destello y de la chuleta.

## Criterios de aceptación

- [x] **CA1** — `Equipo.ATUENDOS` lista caballero (coraza, espada, escudo) y hechicero (túnica, bastón). · *unitaria `prueba_ruleta_atuendos`*
- [x] **CA2** — La ruleta solo incluye atuendos con todas sus piezas obtenidas: ninguna, solo coraza, coraza+espada+escudo, y todo; en orden. · *unitaria*
- [x] **CA3** — `destino` con uno y con dos: con uno no cambia; con dos, `+1` y `-1` alternan; circular; conjunto raro → primero (`+1`) / último (`-1`). · *unitaria*
- [x] **CA4** — `VidaPorEquipo`: 4/4↔3/3, 3/4→2/3→3/4, 1/4→1/3→1/4 (sin curarse), nunca menos de 1, `oculto` a 0 con vida llena. · *unitaria `prueba_vida_por_equipo`*
- [x] **CA5** — En la demo, cruceta → (y ←) alterna caballero y hechicero: aspecto, velocidad, maná máximo y arma correctos; vida con la regla CA4; el maná se conserva. · *guion `atuendo_rapido`*
- [x] **CA6** — El cambio dura 0,35 s (±1 fotograma a 24 fps); durante él no ataca ni bloquea; emite `atuendo_cambiado(id)` una vez. · *guion*
- [x] **CA7** — No se cambia en el aire, atacando, rodando, aturdido, herido, en cinemática (`GUION`) ni muerto: la pulsación se ignora (sin estado `ATUENDO`, sin señal). · *guion*
- [x] **CA8** — En el tutorial antes del sombrero (solo coraza, y con coraza+espada+escudo) la cruceta no hace nada; con túnica y bastón obtenidos funciona. · *guion (tutorial)*
- [x] **CA9** — La cruceta ya no cambia de fijado; el stick derecho ←→ sí; la rueda cambia de objetivo con enemigo fijado y hace zoom sin fijado; Re Pág/Av Pág y el stick ↑↓ hacen zoom siempre. · *guion `atuendo_rapido` + `prueba_controles`*
- [x] **CA10** — El destello es cálido (nada blanco: canal azul < canal rojo) y no deja nodos tras acabar. · *guion + `prueba_memoria`/cierre sin fugas*
- [x] **CA11** — La marca `{atuendo}` se resuelve en las tres familias y existe `cruceta_lr.svg`; la chuleta y la tabla de controles reflejan los cambios. · *unitaria `prueba_iconos` + Álvaro viéndolo*
- [x] **CA12** — El menú de equipo sigue en Start y funciona como antes (con la regla de vida única). · *guion `equipo`*
- [ ] **CA13** — Se siente bien: cambio ágil, legible y sin pops. · *lo valida Álvaro jugando*

## Pruebas

- **Unitarias nuevas:** `prueba_ruleta_atuendos` (rompe: invierte el orden de `ATUENDOS`, quita el requisito de «todas las piezas» y devuelve siempre el siguiente aunque haya uno solo), `prueba_vida_por_equipo` (rompe: quita el `dano_oculto` y ve fallar el caso 1/4→1/3→1/4; quita el `max(1)` y ve fallar el mínimo).
- **Guion nuevo `atuendo_rapido`:** (1) demo: cruceta → y ← alternan, con vida y maná comprobados (con daño previo y con 1/4); (2) no cambia en el aire, atacando, rodando ni aturdido; (3) la rueda con y sin enemigo fijado; (4) tutorial/estado equivalente: sin sombrero no cambia, con el sombrero sí; (5) captura del destello (se enseña a Álvaro).
- **Ajustes:** `prueba_controles`, `prueba_iconos`, `prueba_proyecto`, `prueba_equipo`, guiones `equipo`, `zoom`, `combate`.
- **Validación:** cada prueba nueva se rompe a propósito (ver arriba) y se ve fallar. `pruebas.bat cambios` en verde al terminar; la completa se pasa en `/game-commit` al fusionar.

## Riesgos

- **Rueda contextual:** que un mismo evento cambie de objetivo y de zoom. Mitigación: un solo punto que decide según `jugador.fijado`.
- **`equipar()` emite tres veces `equipo_cambiado`/`vida_cambiada`:** parpadeos en HUD o doble sonido; se agrupa en una sola aplicación.
- **`jugador.gd` ya pasa de 1.200 líneas:** el cambio va en un componente nuevo; en `jugador.gd` solo lo mínimo.
- **Regla de vida:** cambia el menú en un caso (documentado arriba); posibles pruebas antiguas que lo asumen.
- **Aviso del tutorial y vista arcana** dependen de esta tarea: `atuendo_cambiado(id)` y `puede_cambiar_atuendo()` son su contrato; no cambiarlos sin avisar.

## Preguntas abiertas

- Ninguna. Valores por defecto aceptados: 0,35 s, intercambio a 0,12 s, destello ámbar, sin sonido cuando la pulsación se ignora.

## Historial

- 2026-12-20 — aprobada por Álvaro. Creada (decididos con Álvaro: rueda contextual; regla de vida única con `dano_oculto`).
- 2026-12-20 — implementada. Fallos intermitentes por carga en la batería paralela (esperanza_enemigos, memorial, muestra_mago_devolver, trono, t3_recorrido): pasan sueltos; CA13 lo valida Álvaro jugando.
