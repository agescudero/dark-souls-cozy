# Zoom de la cámara

- **Tarea:** `zoom`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-08 · **Última revisión:** 2026-12-08

## Petición original

> Vamos a implementr un pequeño zoom, que acerque un poco la vista de la escena, también rotando verticalmente unos
> pocos grados para ver la escena más a nivel. También se podrá alejar un poco la vista para tener algo más de
> perspectiva del escenario. Esto se gestrionará mediante el stick derecho, pulsando arriba o abajo.

## Resumen

La cámara isométrica pasa a tener tres encuadres: **cerca**, **normal** (el de ahora) y **lejos**. Con el stick
derecho arriba se acerca un paso y baja unos grados (la escena se ve más a nivel); con el stick abajo se aleja un paso
y sube unos grados (más cenital, se ve mejor el escenario). En teclado, rueda del ratón y Re Pág / Av Pág. El cambio
es una transición suave; el zoom es solo de vista: no cambia el combate.

## Experiencia de juego buscada

- **Cerca:** momento íntimo, para mirar a los personajes, el detalle del arte, la sala del trono; se ve más «de lado».
- **Normal:** el encuadre de juego de siempre.
- **Lejos:** orientarse, ver qué hay en la zona, planear antes de entrar en la arena.
- Predecible: un golpe de stick = un paso. Mantener el stick no sigue cambiando; hay que volver al centro.
- La transición dura ≈ 0,4 s con salida suave (sin tirón al empezar ni al acabar). Sin sonido ni indicador en pantalla.

## Alcance

- **Incluye:** tres niveles de zoom (tamaño ortográfico + inclinación), controles de mando y teclado, transición
  suave, ayuda de controles en pantalla actualizada, pruebas, capturas de los tres niveles.
- **No incluye (a propósito):**
  - zoom continuo o más de 3 niveles (descartado por Álvaro);
  - girar la cámara en horizontal (el azimut sigue fijo en 45°);
  - cambiar a cámara en perspectiva (sigue ortográfica);
  - guardar el nivel de zoom entre partidas (no hay sistema de guardado);
  - ocultar o transparentar lo que tape al caballero (si con «cerca» molesta, será otra tarea).

## Diseño

Cada nivel tiene un **tamaño** (alto visible en metros de la cámara ortográfica, `Camera3D.size`) y una
**inclinación** (grados que mira hacia abajo; 90° sería cenital, 0° horizontal).

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Cerca: tamaño / inclinación | 6,5 m / 28° | sí | `CamaraIso.NIVELES` (o export) |
| Normal: tamaño / inclinación | 8,5 m / 35,264° (lo de hoy) | no (es el de referencia) | `CamaraIso` |
| Lejos: tamaño / inclinación | 11 m / 40° | sí | `CamaraIso.NIVELES` |
| Nivel al empezar | normal | no | `CamaraIso` |
| Transición | ≈ 0,4 s, interpolación exponencial o suavizada de tamaño e inclinación a la vez | sí | `CamaraIso` |
| Umbral del stick | media carrera (0,5), como cambiar de fijado | sí | `Controles` |

- **Stick derecho arriba** (`JOY_AXIS_RIGHT_Y` negativo) = acercar; **abajo** = alejar. En los extremos no hace nada
  (de «cerca» no se acerca más; no da la vuelta).
- **Teclado:** rueda arriba o **Re Pág** = acercar; rueda abajo o **Av Pág** = alejar. Cada clic de rueda = un paso.
- **Diagonales del stick derecho:** el stick derecho ya cambia de enemigo fijado a los lados. Un golpe solo cuenta
  para el eje dominante: el zoom solo cambia si |y| > |x| en el momento del golpe, y cambiar de fijado solo si
  |x| ≥ |y|. Así un golpe en diagonal no hace las dos cosas.
- La cámara sigue a la misma `distancia` (30 m) del foco a lo largo de su eje; en ortográfica la distancia no cambia
  el tamaño. El seguimiento, el adelanto, el encuadre con el enemigo fijado y la sacudida funcionan igual en los tres.
- El movimiento del caballero ya proyecta la base de la cámara sobre el suelo (`jugador.gd`, `_direccion`): cambiar
  la inclinación no cambia hacia dónde anda.
- **El zoom no cambia el combate:** `Fijador.radio_refijar()` hoy usa `cam.size * 0.5`; pasa a usar el tamaño del
  nivel **normal** (`CamaraIso.tamano`), para que alejar la vista no deje fijar o refijar enemigos más lejos.

### Casos límite

- **Pausa y menú de equipo:** congelan el árbol (`get_tree().paused`); el zoom no responde y no queda un paso
  pendiente al salir.
- **Muerte y reaparición:** la escena es la misma; el nivel de zoom se conserva.
- **Reiniciar (R / Back):** recarga la escena; vuelve a «normal».
- **Teletransportes del piloto y `saltar_a_objetivo()`:** no tocan el nivel de zoom.
- **Pulsar dos pasos seguidos durante una transición:** se encadena (de cerca a lejos pasando por normal) sin saltos
  bruscos; la transición va siempre hacia el último nivel pedido.
- **Fotos de las pruebas:** el guion `trono` cambia `cam.size` a mano para sus fotos. La cámara tendrá un modo manual
  (`manual := true`) que deja de aplicar tamaño e inclinación del zoom, y el guion lo activa.
- **Oclusión:** con «cerca» (28°) lo cercano tapa algo más (columnas, casas, muros del lado de la cámara). Aceptado;
  se revisa en las capturas.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Forma del zoom | 3 niveles fijos con transición | continuo (menos predecible, cuesta volver al normal); 5 niveles (pasos demasiado finos) | Álvaro |
| Inclinación al alejar | más cenital (40°) | igual que ahora (menos legible); más a nivel (más oclusión justo cuando quieres ver el mapa) | Álvaro |
| Teclas | rueda del ratón + Re Pág / Av Pág | Z/X, + / − | Álvaro |
| Valores de tamaño e inclinación | 6,5/28°, 8,5/35,264°, 11/40° | — | Claude (ajustables tras verlo) |
| Diagonales del stick derecho | eje dominante | permitir las dos cosas (cambios de fijado sin querer) | Claude |
| Alcance de refijado | ligado al encuadre normal | ligado al zoom (alejar daría ventaja en combate) | Claude |
| Lugar de la lógica | niveles y paso en `CamaraIso`; acciones en `Controles` | clase pura aparte: es demasiado poca regla para separarla | Claude |
| Modo manual para fotos | `CamaraIso.manual` | que las pruebas peleen con la cámara cada fotograma | Claude |

## Impacto en lo existente

- `juego/scripts/escenario/camara_iso.gd`: niveles, nivel actual, transición, modo manual; la inclinación deja de
  fijarse solo en `_ready`.
- `juego/scripts/nucleo/controles.gd`: acciones `zoom_cerca` y `zoom_lejos` (tecla, rueda y eje del stick derecho con
  zona muerta 0,5); comentario de cabecera; regla del eje dominante (una función de `Controles` que diga si el stick
  derecho está más vertical que horizontal, usada por la cámara y por `Fijador`).
- `juego/scripts/personajes/fijador.gd`: eje dominante al cambiar de fijado; `radio_refijar()` con el tamaño normal.
- `juego/scripts/interfaz/interfaz.gd`: texto de ayuda (mando: «stick der. ↑ ↓ zoom»; teclado: «rueda / RePág AvPág zoom»).
- `juego/pruebas/unitarias/prueba_proyecto.gd`: `zoom_cerca` y `zoom_lejos` en la lista de `prueba_controles`.
- `juego/pruebas/guiones/trono.gd`: activa `cam.manual` antes de cambiar `cam.size`.
- Docs: `juego/README.md` (controles), `CLAUDE.md` (línea de estado), `juego/pruebas/LEEME.md` (guion nuevo).
- Sin contradicciones con mecánicas: el zoom es solo vista.

## Arte y sonido

No aplica (sin modelos, animaciones ni sonidos).

## Plan de implementación

1. Acciones `zoom_cerca` / `zoom_lejos` en `Controles` y en `prueba_controles`; validar quitando la tecla a una.
2. `CamaraIso`: niveles, `nivel` actual, `acercar()` / `alejar()`, transición de tamaño e inclinación, modo
   `manual`; leer las acciones en `_process` (con eje dominante). `trono.gd` activa `manual`.
3. Eje dominante también en `Fijador` y `radio_refijar()` con el tamaño normal.
4. Guion `zoom` (ver «Pruebas») y capturas de los tres niveles en dos sitios: zona de inicio y sala del trono
   (`arte/previews/zoom/`).
5. Ayuda en pantalla y documentación.
6. `pruebas.bat` completo en verde.

## Criterios de aceptación

- [x] **CA1** — Existen `zoom_cerca` y `zoom_lejos` con tecla (Re Pág / Av Pág), rueda y eje del stick derecho.
  · *Cómo se comprueba:* `prueba_proyecto · controles`.
  ✔ `prueba_proyecto · controles` (54); validado quitando la tecla de `zoom_lejos`.
- [x] **CA2** — Acercar desde normal deja la cámara en 6,5 m / 28° y alejar en 11 m / 40° (±0,05 m, ±0,5°) en menos
  de 0,8 s; el movimiento es continuo (ningún fotograma salta más del 40 % del recorrido). · *guion `zoom`*.
  ✔ guion `zoom`: los 4 pasos llegan en < 0,8 s; a los 2-3 fotogramas va por menos del 60 % y ningún fotograma salta más del 40 % (validado con el salto instantáneo).
- [x] **CA3** — En los extremos no pasa nada: acercar en «cerca» y alejar en «lejos» dejan el nivel igual. · *guion `zoom`*.
  ✔ guion `zoom` (validado quitando el tope).
- [x] **CA4** — Mantener el stick no encadena pasos: hay que volver al centro. · *guion `zoom`* (pulsar y mantener 1 s
  = un solo paso).
  ✔ guion `zoom`: stick mantenido 1 s = un paso (validado leyendo `is_action_pressed`).
- [x] **CA5** — Un golpe en diagonal con más componente horizontal cambia de enemigo fijado y no hace zoom; con más
  componente vertical hace zoom y no cambia de fijado. · *guion `zoom`* (con enemigos de la zona de ruinas).
  ✔ guion `zoom`, con los esqueletos de las ruinas (validado quitando el eje dominante en `Fijador` y, aparte, en la cámara).
- [x] **CA6** — En «lejos», `Fijador.radio_refijar()` vale lo mismo que en «normal». · *guion `zoom`*.
  ✔ guion `zoom`: 4,25 m en los dos (validado volviendo a `cam.size`: 5,50 m).
- [x] **CA7** — En pausa y con el menú de equipo abierto el zoom no cambia. · *guion `zoom`*.
  ✔ guion `zoom` (validado con la cámara en `PROCESS_MODE_ALWAYS`).
- [x] **CA8** — Morir y reaparecer conserva el nivel; reiniciar vuelve a «normal». · *guion `zoom`*.
  ✔ guion `zoom` (morir con `_morir()`; reiniciar recarga la escena y el guion sigue en la fase 1).
- [x] **CA9** — Con la cámara inclinada, el caballero sigue andando hacia donde apunta el stick (dirección en
  pantalla igual en los tres niveles, ±3°). · *guion `zoom`*.
  ✔ guion `zoom`: misma dirección con los tres encuadres (< 3°).
- [x] **CA10** — Capturas de los tres niveles en la zona de inicio y la sala del trono en `arte/previews/zoom/`;
  el caballero se ve entero en las tres. · *captura*.
  ✔ `arte/previews/zoom/01_inicio_cerca.png` … `06_sala_lejos.png`; el guion comprueba que el caballero queda dentro de la pantalla.
- [x] **CA11** — `pruebas.bat` en verde (incluido `trono`, con sus fotos iguales que antes). · *batería*.
  ✔ `pruebas.bat`: TODO BIEN, 0 fallos (17 guiones; `trono` usa `cam.manual`).
- [ ] **CA12** — Se siente bien: valores, velocidad de la transición, oclusión con «cerca». · *Álvaro jugando*.

## Pruebas

- `prueba_controles`: añadir las dos acciones. Romper: quitar la tecla de `zoom_lejos` → falla.
- Guion nuevo `juego/pruebas/guiones/zoom.gd` que simula la entrada con `Input.action_press` / `parse_input_event`
  (eventos de eje para el stick, para probar el eje dominante) y cubre CA2–CA9; saca las fotos de CA10.
  Romper a propósito, por separado:
  - quitar la comprobación de extremos (CA3 falla);
  - leer con `is_action_pressed` en vez de «recién pulsado» (CA4 falla);
  - quitar el eje dominante en `Fijador` (CA5 falla);
  - volver a `cam.size * 0.5` en `radio_refijar` (CA6 falla);
  - poner la cámara en `PROCESS_MODE_ALWAYS` (CA7 falla).

## Riesgos

- **Oclusión en «cerca»:** con 28° las columnas de las ruinas y los muros cercanos tapan más. Mitigación: valor
  ajustable; si molesta, subir a 30°.
- **Recorte del plano lejano:** la cámara está a 30 m del foco con `far = 100`; bajar la inclinación no debería
  recortar nada, se confirma en las capturas.
- **Rueda del ratón:** genera eventos de pulsar/soltar en el mismo fotograma; hay que comprobar que
  `is_action_just_pressed` la detecta (si no, leerla en `_unhandled_input`).

## Preguntas abiertas

- (Ninguna.)

## Historial

- 2026-12-08 — implementada (enum `CamaraIso.Zoom`; la rueda se lee en `_unhandled_input`). Falta CA12: lo valida Álvaro.
- 2026-12-08 — aprobada (Álvaro lanzó /game-implement zoom).
- 2026-12-08 — creada (3 niveles, más cenital al alejar, rueda + Re Pág / Av Pág: decisiones de Álvaro).
