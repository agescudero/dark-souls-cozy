# Atasco del caballero tras cruzar el puente del tutorial

- **Tarea:** `error-puente`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-11 · **Última revisión:** 2026-12-11

## Petición original

> ERROR_PUENTE — Error tras cruzar el puente en el tutorial.
> En contadas ocasiones, el personaje se queda pegado al suelo tras cruzar el puente. [captura]

Precisiones de Álvaro (ronda de preguntas):

- **Síntoma:** se queda pegado al suelo; puede **girar** (cambiar hacia dónde mira) pero **no avanza**. No se hunde.
  No ha podido comprobar si ataca o rueda.
- **Salida:** casi siempre no hubo manera y tuvo que cerrar el juego. Una vez se soltó **saltando**, pero entonces
  se quedó **flotando en el aire, sin animación de andar**.
- **Cómo cruzaba:** andando o trotando, y también corriendo (esprint).

Captura: `recursos/atasco_tras_puente.png`. Se ve, con la cámara normal, el puente de tablones al fondo (arriba a la
izquierda) y al caballero **unos 2–3 m pasado el extremo este del puente**, de pie en mitad del camino de tierra,
dentro del círculo del haz de luna de (63,5; 32,5), lejos de muros y árboles. Espada y escudo en la mano, vida 3/4,
esperanza 3.

## Resumen

Se reproduce el atasco con un guion de barrido, se confirma la causa y se arregla cambiando la forma de colisión de
**todos los personajes** de cilindro a **cápsula** del mismo tamaño. El barrido se queda en la batería para que el
fallo no vuelva.

## Diagnóstico (hecho en el refinado; confirmar en el paso 1)

- `project.godot` no fija `physics/3d/physics_engine`. Desde Godot 4.6, Jolt solo viene por defecto en los proyectos
  **nuevos**, así que este proyecto usa casi seguro **Godot Physics**. Hay que confirmarlo en el paso 1.
- El caballero (`escenas/jugador.tscn`) choca con un `CylinderShape3D` (radio 0,25 y alto 0,95). La documentación de
  Godot avisa de que el cilindro tiene **fallos conocidos** en Godot Physics y recomienda cápsula o caja. El fallo
  típico: el canto de la base plana se engancha en las aristas de una malla de triángulos (`ConcavePolygonShape3D`).
- El suelo del tutorial es una malla de triángulos con celdas de 0,5 m (`NivelTutorial._terreno`, `SueloColision`).
  Casi todo es llano, y ahí las aristas no se notan. Solo hay **dos zonas con pendiente hecha de triángulos**:
  - **la bajada del camino hasta el puente** (`MapaTutorial.altura`: de Y −0,25 a 0 entre 2,4 m y 6,5 m del centro
    del puente, `BAJADA_PUENTE`), justo donde se atascó en la captura;
  - la rampa de las ruinas (x 72 → 75,8).
- Los síntomas encajan con esta causa:
  - gira pero no avanza: el canto del cilindro está trabado en una arista;
  - al saltar «flota» sin animación: el cilindro se apoya en una arista cuya normal la física da como **pared**, no
    como suelo. Por eso `is_on_floor()` es falso (pose de vuelo congelada, `Jugador._tras_mover`) y aun así no cae.
- Antecedente: en la fase 1 del tutorial ya se bajó 1 cm la colisión del tablero (`nivel_tutorial.gd`, en `_puente()`,
  comentario «el cilindro del caballero rozaba la arista como si fuera una pared…»). Era el mismo fallo de cilindro,
  tapado en un sitio concreto.
- Descartado: el haz de luna de la captura es solo un `SpotLight3D` (`AtmosferaTutorial._haces`), sin colisión. Cerca
  de la salida del puente no hay objetos, troncos con colisión ni disparadores de guion (el de las ruinas está en
  x = 77,5).

## Experiencia de juego buscada

El jugador nunca se queda atascado al cruzar el puente, ni en la bajada, ni en la rampa de las ruinas, ni en ningún
sitio con pendiente. Por lo demás, mover al caballero se siente igual que hoy: misma velocidad, mismo salto, mismo
tamaño de choque contra enemigos y paredes.

Cambio de sensación aceptado por Álvaro: con la base redonda, quedarse en el **canto mismo** de un pilar o de un
bordillo resbala un poco hacia fuera (con el cilindro se aguantaba con media base en el aire). Subir escalones bajos,
en cambio, resulta algo más suave.

## Alcance

- **Incluye:**
  - guion de barrido que reproduce el atasco (en rojo antes del arreglo);
  - cambio de `CylinderShape3D` a `CapsuleShape3D` en los 16 personajes `CharacterBody3D` de `juego/escenas/`;
  - revisar y ajustar lo que dependa del cilindro, como el parche de 1 cm del tablero;
  - mantener verde toda la batería (`foso`, pilares, `tutorial_limites`, combate…).
- **No incluye:**
  - cambiar el motor de física a Jolt. Se descartó por ser un cambio global, con riesgo para escombros, áreas, rayos y
    muchas pruebas; si se quiere, será una tarea aparte;
  - una red de seguridad que despegue al personaje si no avanza. Álvaro eligió arreglar solo la causa: no se esconde
    el fallo;
  - cambiar las formas de colisión del escenario (troncos, cajas, destructibles…): no se mueven, y el fallo está en
    el personaje que se desliza;
  - rehacer el terreno o el puente.

## Diseño

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Forma de los personajes | `CapsuleShape3D` | no | `sub_resource id="forma"` de cada `.tscn` de personaje |
| Radio y alto de cada cápsula | los mismos de su cilindro actual (p. ej. caballero r 0,25, alto 0,95; hay radios de 0,25 a 0,3 y altos de 0,95 a 1,1) | no | ídem |
| Posición de `Colision` | la misma que hoy (centro a media altura: los pies siguen en el origen) | no | ídem |
| Puntos de partida del barrido | ≥ 9 desvíos laterales sobre el tablero (de −1,0 m a +1,0 m del eje, cada 0,25 m) | sí | guion `tutorial_puente` |
| Ángulos de salida | eje del puente y ±20°, ±40° | sí | guion `tutorial_puente` |
| Modos | andar (stick a 0,5), trotar (stick a 1), correr (mantener esquivar) | sí | guion `tutorial_puente` |
| Sentidos | de oeste a este y de este a oeste | no | guion `tutorial_puente` |
| Criterio de atasco | con entrada pedida, en el suelo o sin caer, avanza < 0,05 m en 0,5 s; o sale del tablero y en 3 s no ha llegado a 4,5 m del extremo | sí | guion `tutorial_puente` |
| Criterio de «flotar» | `is_on_floor()` falso durante > 0,6 s seguidos, con el pie a < 0,4 m por encima de `MapaTutorial.altura_pisable` y sin haber saltado | sí | guion `tutorial_puente` |

Godot 4: en `CapsuleShape3D`, `height` es el alto **total** con las semiesferas, igual que en el cilindro. Basta con
cambiar el tipo y conservar `radius` y `height`; todos cumplen alto ≥ 2 × radio.

### Casos límite

- **Pilares escalonados y foso de la demo:** con la cápsula, el borde de una plataforma aguanta menos. Los guiones
  `foso` y `caida` (y el que cubra los pilares) deben seguir pasando sin tocar sus umbrales. Si alguno falla por esto,
  se explica a Álvaro y se le propone el ajuste (p. ej. alargar 0,05 m una plataforma), sin cambiar el diseño por cuenta
  propia.
- **Muros invisibles del tutorial** (`tutorial_limites`): la cápsula tiene el mismo radio, así que el margen de
  0,4 m debe seguir valiendo.
- **Choques entre personajes:** mismos radios, misma separación. Los guiones de combate (`combate`, `contraparry`,
  `acoso`, `lateral`, `tutorial_combate1`, `tutorial_ruinas`) deben seguir en verde.
- **Personajes de la sala del trono y aldeanos** (`Deambulante`): sin cambios de comportamiento; `trono` y `aldea`
  en verde.
- **Parche de 1 cm del tablero:** se deja si no molesta (es inocuo). Se quita solo si el barrido demuestra que con la
  cápsula sobra, y se anota en el PROGRESO.
- **Rampa de las ruinas:** el barrido incluye también subir y bajar la rampa (mismo criterio de atasco), porque es la
  otra pendiente de triángulos.
- **Morir o reiniciar a mitad:** no aplica; el guion coloca al caballero con `_colocar` en cada tirada.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Arreglo | Cápsula | Jolt: cambio global y arriesgado, mejor como tarea propia. «Que decida el diagnóstico»: Álvaro prefirió fijarlo ya | Álvaro |
| Alcance | Todos los personajes | Solo el caballero: los enemigos (B persigue por la rampa) y los NPC se seguirían atascando | Álvaro |
| Red de seguridad anti-atasco | No | Taparía fallos de colisión que es mejor ver | Álvaro |
| Mismo radio y alto que cada cilindro | Sí | Cambiar medidas alteraría choques, combate y pruebas sin motivo | Claude |
| Escenario (troncos, cajas) | Se queda con cilindros y cajas | Son estáticos; el fallo es del cuerpo que se desliza | Claude |
| Guion nuevo `tutorial_puente` en lugar de ampliar `tutorial_recorrido` | Guion propio | El recorrido cruza una sola vez por el eje; el barrido necesita decenas de tiradas y un informe por tirada | Claude |

## Impacto en lo existente

- `juego/escenas/*.tscn` (16): `aldeano_bufanda`, `aldeano_sombrero`, `aliado`, `arquero`, `capitan`, `curandero`,
  `esqueleto`, `esqueleto_mago`, `esqueleto_sin_escudo`, `hechicero_oscuro`, `jugador`, `reina`, `reina_oscura`, `rey`,
  `rey_oscuro`, `sacerdote`: `CylinderShape3D` → `CapsuleShape3D`.
- Ningún script lee la forma como cilindro (comprobado con grep: solo `tutorial_decorado.gd` lee una `BoxShape3D`, la
  del tablero). Si alguno crea personajes por código, también se cambia.
- `juego/scripts/escenario/nivel_tutorial.gd` (`_puente`): actualizar el comentario del parche de 1 cm (o quitarlo; ver
  Casos límite).
- `juego/pruebas/guiones/tutorial_puente.gd` (nuevo) y su `.uid`, que genera Godot.
- Documentación:
  - `docs/arquitectura.md`, o el sitio donde se hable de colisiones: «los personajes chocan con cápsula, no con
    cilindro (fallos de Godot Physics)»;
  - `CLAUDE.md`: una lección aprendida;
  - `juego/pruebas/LEEME.md`: el guion nuevo, si se listan.

## Arte y sonido

No aplica (no cambia ningún modelo, clip ni sonido).

## Plan de implementación

1. **Confirmar el motor.** Imprimir en un guion de prueba el valor de `ProjectSettings.get_setting("physics/3d/physics_engine")`
   y la clase de `PhysicsServer3D`. Si resulta ser Jolt, **parar** y contárselo a Álvaro: el diagnóstico cambia. Anotarlo
   en el PROGRESO.
2. **Guion `tutorial_puente` en rojo.** (el prefijo `tutorial_` hace que el piloto cargue el tutorial) El barrido de la tabla de Diseño: desde el tablero hacia la orilla este y hacia la oeste,
   por cada desvío, ángulo y modo, más subir y bajar la rampa de las ruinas en 5 carriles. Como `tutorial_limites`:
   - `Controles.forzado`;
   - `inicio.omitir()`, `_sin_combate(...)` y `ruinas` desactivado;
   - `_colocar` en cada tirada.

   Registra por tirada si hubo atasco o flotación, con la posición, la normal del suelo o de la pared
   (`get_last_slide_collision`) y el colisionador. Lanzarlo con el cilindro hasta verlo fallar al menos una vez (si
   hace falta, afinar los desvíos al centímetro alrededor de los extremos del tablero y de la bajada). **Si con el
   cilindro no se reproduce** tras afinar, parar y contárselo a Álvaro con lo medido antes de cambiar nada.
3. **Cápsula en el caballero.** Cambiar `jugador.tscn` y ver el guion `tutorial_puente` en verde. Repetir el barrido varias
   veces para descartar que sea casualidad.
4. **Cápsula en el resto de personajes** (los otros 15 `.tscn`).
5. **Parche de 1 cm del tablero:** probar a quitarlo. Si `tutorial_puente` sigue en verde, quitarlo y actualizar el comentario;
   si no, dejarlo y explicar en el comentario por qué sigue.
6. **Batería completa** (`pruebas.bat`) en verde. Revisar a fondo `foso`, `caida`, `recorrido`, `tutorial_limites`,
   `tutorial_recorrido`, `tutorial_ruinas`, combate y `trono`. Cualquier fallo por el cambio de forma se explica y se
   propone el arreglo (ver Casos límite).
7. **Documentación:** `docs/arquitectura.md`, la lección en `CLAUDE.md` y `juego/pruebas/LEEME.md`.

## Criterios de aceptación

- [x] **CA1** — El motor de física en uso está confirmado y anotado en el PROGRESO · *Cómo se comprueba:* salida del
  paso 1. *Evidencia:* «DEFAULT» = Godot Physics (mismo barrido al milímetro forzando `GodotPhysics3D`); PROGRESO, paso 1.
- [x] **CA2** — El guion `tutorial_puente` falla con el cilindro (al menos una tirada atascada o flotando) · *Cómo se
  comprueba:* lanzarlo antes del cambio; es también la validación de «romper a propósito»: volver a poner el cilindro
  en `jugador.tscn` debe ponerlo en rojo. *Evidencia:* con el cilindro, 3 de 27 (barrido largo) y, en la versión de la
  batería, la orilla oeste, carril −0,75 → 0, atascada en los tres modos.
- [x] **CA3** — Con la cápsula, el guion `tutorial_puente` pasa: ninguna tirada se atasca ni flota, en ambos sentidos, en todos
  los modos, ni en la rampa de las ruinas · *Cómo se comprueba:* guion `tutorial_puente`, 3 veces seguidas en verde.
  *Evidencia:* 162 + 30 tiradas con `--todo` y, sin el parche, los 3 modos por separado; en la batería, verde en 3
  lanzamientos.
- [x] **CA4** — Los 16 personajes `CharacterBody3D` usan `CapsuleShape3D` con el mismo radio y alto que su cilindro
  anterior · *Cómo se comprueba:* `grep CylinderShape3D juego/escenas/*.tscn` solo devuelve escenas que no son de
  personajes (o nada) y diff de radios y altos sin cambios. *Evidencia:* el grep no devuelve nada; el diff de las 16
  escenas solo cambia la línea del tipo.
- [x] **CA5** — `pruebas.bat` en verde, sin tocar umbrales de los guiones existentes · *Cómo se comprueba:* batería.
  *Evidencia:* TODO BIEN, 0 fallos (248 s). Único cambio en un guion existente: `tutorial_decorado` esperaba la
  colisión del tablero en −0,16 (el parche); ahora −0,15, por quitar el parche (paso 5), no por relajar nada.
- [ ] **CA6** — Cruzar el puente varias veces, andando, trotando y corriendo, y bajar al pie de la rampa no atasca al
  caballero, y moverse se siente igual que antes · *Cómo se comprueba:* lo valida Álvaro jugando.
- [x] **CA7** — Documentación actualizada (arquitectura, lección en `CLAUDE.md`, LEEME de pruebas) · *Cómo se
  comprueba:* revisión del diff.

## Pruebas

- **Nuevo guion `tutorial_puente`** (`juego/pruebas/guiones/tutorial_puente.gd`): el barrido descrito.
  - *Se rompe a propósito:* volver a poner `CylinderShape3D` en `jugador.tscn` → rojo (CA2).
  - Si con la cápsula no hubiera ninguna tirada problemática que lo demuestre, también se puede romper bajando el
    umbral de avance a 0 m para ver que el criterio de atasco detecta.
- **Guiones existentes:** sin cambios de umbral. Si alguno cae por el cambio de forma, se analiza y se explica (no se
  relaja en silencio).

## Riesgos

- **No reproducirlo con el piloto.** El fallo es «al milímetro» y pasa en contadas ocasiones. Mitigación: barrido fino
  alrededor de los extremos y de la bajada, varias velocidades y ambos sentidos. Si aun así no sale, se para y se
  consulta (paso 2).
- **Bordes de plataformas en la demo:** la cápsula resbala del canto antes que el cilindro, y puede cambiar algún salto
  justo de los pilares o del foso. Mitigación: batería; propuesta de ajuste a Álvaro si hace falta.
- **Que la causa sea otra** (p. ej. el motor resulta ser Jolt, o el atasco viene de un estado del juego). Mitigación:
  pasos 1 y 2, con parada y consulta.
- **Altura de los pies:** se mantiene la posición de `Colision`, así que los pies no se mueven. Comprobar en el barrido
  que, tras aterrizar, `global_position.y` coincide con `altura_pisable` (±0,03 m), igual que hoy.

## Preguntas abiertas

- Ninguna.

## Historial

- 2026-12-11 — creada (refinado con Álvaro: síntoma, cápsula, todos los personajes, sin red de seguridad).
- 2026-12-11 — aprobada (Álvaro lanza `/game-implement`) y en curso.
- 2026-12-11 — implementada. Desviación: el barrido de la batería es más corto que la tabla de Diseño (1 m antes →
  2,5 m después, 2 llegadas, trotar y correr por turnos, 3 carriles en la rampa) para que tarde 63 s en vez de 204; el
  completo sigue con `-- --todo`. Hallazgo: con Jolt también se atascaba (la cresta del talud asoma a ras del tablero).
