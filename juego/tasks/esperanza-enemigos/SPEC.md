# Los enemigos sueltan esperanza al morir

- **Tarea:** `esperanza-enemigos`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-17 · **Última revisión:** 2026-12-17

## Petición original

> Los enemigos sueltan esperanza al morir, al azar. Es la economía ya decidida del juego y la va a necesitar la sala del
> jefe del tutorial 03. Lee las fichas curacion_y_esperanza y enemigos.
>
> Antes de nada, comprueba si ya hay un sorteo de esperanza al morir un enemigo. A 17-12-2026 no lo había en main: si
> ahora existe, respeta sus valores y deja la tarea en lo que le falte de estas reglas.
>
> Contexto: hoy solo dan esperanza las llamitas puestas a mano (LlamaEsperanza.soltar, en secuencia_foso,
> tramo_ruinas_arqueros, tramo_ruinas_combates y tutorial_combate; desvios_ruinas). Los esqueletos no se rearman solos
> (Enemigo.rearmarse = false): vuelven con el memorial o al morir el caballero.
>
> Reglas:
> - Cada tipo tiene una probabilidad exportada de soltar llamitas al morir: esqueleto sin escudo 25 %, con escudo 30 %,
>   arquero 30 %, esqueleto mago 50 %. Jefes: 100 % y más de una (exporta también la cantidad, 1 por defecto).
> - Seguro contra rachas: tras 4 muertes seguidas sin premio, la 5.ª suelta seguro. El contador es global, vive en
>   EstadoJuego, no se pone a cero al morir y sí con «Reiniciar».
> - Cada muerte sortea, aunque ese enemigo ya haya muerto antes y lo hayan revivido.
> - Se puede activar y desactivar por enemigo. Activo en la demo. En el tutorial, apagado: sus llamitas fijas siguen
>   igual (tramos 1 y 2). El tramo 3 lo encenderá en su sala.
> - Las muertes de guion (Enemigo.morir_ya) no sortean ni cuentan para el seguro.
> - La llamita aparece donde cae el enemigo; si cae en un sitio inaccesible (foso, vacío), en el punto pisable más
>   cercano.
> - El sorteo (probabilidad y seguro), en una clase pura con pruebas unitarias con semilla.
> - Si es la primera llamita de la partida, sale su mensaje de siempre (EstadoJuego.esperanza_vista), también en la demo.
>
> Casos límite: varias muertes a la vez con una bola de fuego (cada una sortea, en orden); un esqueleto que cae al vacío.
>
> Fuera de alcance: perder la esperanza al morir.
>
> Hecha cuando: en la demo mato esqueletos y de vez en cuando sueltan una llamita, nunca más de 4 seguidos sin premio;
> en los tramos 1 y 2 del tutorial todo sigue igual. Unitaria de la regla y un guion en la demo.

## Resumen

Al morir, un enemigo con el sorteo encendido puede soltar una llamita de esperanza, con la probabilidad de su tipo y un
seguro global contra rachas. Se enciende en los 13 enemigos de la demo y queda apagado en todo lo demás (tramos 1 y 2
intactos), listo para que la sala del jefe del tutorial 03 lo encienda. Los jefes sueltan una única llamita grande que
vale 3.

Comprobado el 2026-12-17 sobre `main` en `1e2a134`: **no existía ningún sorteo**. La tarea es entera.

## Experiencia de juego buscada

- El premio se lee como «esto lo ha soltado él»: la llamita sale de los huesos **cuando el cuerpo ya ha parado**, unos
  0,8 s después del golpe mortal, sin pisar la parada de impacto ni las chispas del remate.
- Luego se comporta como cualquier llamita: sube, flota, espera `t_antes_iman` y vuela al caballero si está cerca.
- La de un jefe **se ve que no es normal**: un solo objeto, más grande y con más luz; al cogerla el contador sube 3.

## Alcance

- **Incluye:** regla pura del sorteo y el seguro; exports por enemigo; colocación de la llamita (también foso y vacío);
  llamita grande; encendido en la demo; mensaje de la primera llamita en la demo; unitaria y guion.
- **No incluye:** perder la esperanza al morir; encender nada en el tutorial; el jefe ni su sala; cambiar o quitar
  llamitas puestas a mano; sonido nuevo; modelos o animaciones; límites al farmeo con el memorial (cada muerte sortea,
  también la de un revivido: es lo pedido).

## Diseño

### Regla del sorteo

Solo participa una muerte si el enemigo tiene `suelta_esperanza = true` **y** no es una muerte de guion (`morir_ya()`).
Si no participa: ni se tira el dado ni se toca el contador.

Para una muerte que participa, con `sin_premio` = muertes seguidas sin premio:

1. Probabilidad efectiva: 1 si es `jefe`; si no, la de su tipo.
2. Hay premio si `sin_premio >= 4` (seguro) **o** `tirada < probabilidad`, con `tirada` en [0, 1).
3. Con premio, `sin_premio = 0` (venga del dado, del seguro o de un jefe). Sin premio, `sin_premio += 1`.

El sorteo se resuelve **en el instante de la muerte**, de forma síncrona dentro de `Enemigo._morir()`: así, con varias
muertes en el mismo fotograma, cada una ve el contador que dejó la anterior. Solo la *aparición* se retrasa.

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Sorteo encendido | `false` (en la demo, `true` por instancia) | sí, por enemigo | `Enemigo.suelta_esperanza` (export) |
| Probabilidad, esqueleto sin escudo | 0,25 | sí | `Enemigo.prob_esperanza` en `esqueleto_sin_escudo.tscn` |
| Probabilidad, esqueleto con escudo | 0,30 | sí | `Enemigo.prob_esperanza` en `esqueleto.tscn` |
| Probabilidad, arquero | 0,30 | sí | `Enemigo.prob_esperanza` en `arquero.tscn` |
| Probabilidad, esqueleto mago | 0,50 | sí | `Enemigo.prob_esperanza` en `esqueleto_mago.tscn` |
| Probabilidad, jefe | 1,0 | no | regla: `jefe = true` |
| Esperanza que vale la llamita | 1 | sí, por enemigo | `Enemigo.cantidad_esperanza` (export) |
| Esperanza que vale la de un jefe | 3 | sí, por jefe | `Enemigo.cantidad_esperanza_jefe` (export) |
| Muertes sin premio antes del seguro | 4 | sí | `SorteoEsperanza.MAX_SIN_PREMIO` |
| Contador | 0 | — | `EstadoJuego.muertes_sin_esperanza` |
| Espera mínima hasta aparecer | 0,8 s | sí | componente de aparición |
| Espera máxima (cuerpo que no para) | 2,5 s | sí | componente de aparición |
| Margen al borde al recolocar | ≥ 0,3 m | sí | componente de aparición |
| Llamita grande: escala | ×1,7 | sí, a ojo | `LlamaEsperanza` |
| Llamita grande: luz (alcance / energía) | 5,0 m / 1,8 | sí, a ojo | `LlamaEsperanza` |

Nota de balance (informada a Álvaro): con un solo tipo de enemigo, el seguro sube la tasa real a ≈ 33 % (base 25 %),
≈ 36 % (base 30 %) y ≈ 52 % (base 50 %). Limpiar la demo da unas 5 llamitas. No hay que compensarlo.

### Aparición

- Si hay premio, se crea **una** `LlamaEsperanza` con `valor` = la cantidad (jefe: la de jefe). Si `valor > 1`, es grande.
- Sale en el suelo bajo el cuerpo cuando este ha parado (en el suelo y sin empuje) y han pasado ≥ 0,8 s; a los 2,5 s
  sale en cualquier caso.
- **Encima de un pilar se queda arriba** (magos de la arena a 1,5 m, arquero de las ruinas a 2,05 m): se puede subir, no
  es inaccesible.
- **Foso o vacío** (sin suelo pisable bajo el cuerpo, o muerto por `y < −6`): sale en el punto pisable más cercano a
  donde cayó, con suelo debajo, a ≥ 0,3 m del borde y sin estar vetado por `suelo_seguro(p)` del nivel si el nivel lo
  tiene (es el mismo veto que usa `Jugador._suelo_seguro()`). Si la búsqueda no encuentra nada, en el último punto en
  que el enemigo tuvo suelo bajo su centro. Ojo: `is_on_floor()` no basta, la cápsula puede apoyarse de canto con el
  centro ya sobre el vacío.
- La llamita es hija del padre del enemigo (o del nivel), nunca del enemigo: el enemigo se hunde y puede revivir.

### Mensaje de la primera llamita

Pasa de `TutorialCombate._al_cambiar_esperanza()` a un sitio que exista en las dos escenas (`Interfaz`), con la misma
condición que hoy (`total > 0 and not EstadoJuego.esperanza_vista`, escuchando `esperanza_cambiada`) y el mismo texto
`esperanza_01`. Se quita del tutorial: no debe quedar dos veces.

### Casos límite

- **Bola de fuego que mata a varios:** cada muerte sortea, en el orden en que reciben el golpe. Con `sin_premio = 3` y
  dos muertes con dado perdido, la primera deja 4 y la segunda cobra el seguro.
- **Cae al vacío vivo** (empujado): muere por `y < −6`, sortea, y la llamita sale en lo pisable.
- **Muere de un golpe y resbala al foso:** `murio` se emitió arriba, en suelo; como la llamita se coloca cuando el cuerpo
  para, sale en lo pisable.
- **Muere por daño a través del escudo** (`danar_a_traves`): sortea como cualquier otra.
- **Golpe a uno ya muerto, o `_morir` sobre uno ya muerto:** un solo sorteo por muerte.
- **Revivido antes de que salga su llamita** (memorial o muerte del caballero): la llamita sale igual, en la última
  posición del cuerpo muerto, no en su puesto.
- **El caballero muere:** el contador no se toca; las llamitas sin recoger siguen donde estaban.
- **Descansar en un memorial:** el contador no se toca.
- **«Reiniciar» y tecla R** (`EstadoJuego.reiniciar_partida()`): contador a 0.
- **Pausa:** la espera hasta aparecer se congela.
- **Reiniciar con una aparición pendiente:** muere con la escena, sin errores ni fugas.
- **Pasar del tutorial a la demo:** el contador se conserva (viaja en `EstadoJuego`); llega a 0 porque en el tutorial
  está apagado.
- **Enemigo con `rearmarse = true`:** sortea en cada muerte.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Cuándo aparece | Cuando el cuerpo para (~0,8 s) | En el golpe mortal: se mezcla con el impacto y se separa del cuerpo si resbala | Álvaro |
| Muerte sobre un pilar | La llamita queda arriba | Bajarla al suelo: es accesible y exigiría otra regla | Álvaro |
| Premio de jefe | Una sola llamita grande que vale 3 | Tres grandes en corro; dos normales y una grande | Álvaro |
| Valor por defecto del interruptor | `false`, y la demo lo enciende por instancia | `true` y apagarlo en el tutorial: obligaría a tocar cada constructor de los tramos 1 y 2 y un olvido cambiaría el tutorial | Claude |
| Muertes con el sorteo apagado | No cuentan para el seguro | Contarlas: el tutorial alteraría la economía de la demo | Claude |
| Dónde se sortea / dónde se coloca | Dado en `_morir()`; colocación en un componente aparte | Todo al final de la espera: rompe el orden con muertes simultáneas | Claude |
| Muerte de guion | `morir_ya()` llama a `_morir()` indicándole que no sortee | Deducirla por el estado o la vida: frágil | Claude |
| Azar en los guiones | El piloto apaga el sorteo por defecto; el guion nuevo lo enciende con semilla | Dejar el azar: guiones intermitentes (matan esqueletos en la demo y algunos afirman cuánta esperanza hay) | Claude |

## Impacto en lo existente

- `Enemigo._morir()` es común a golpes, guiones y caídas: hay que separar la muerte de guion.
- `Enemigo.murio` se emite antes de que el cuerpo pare y, en una caída, ya bajo y = −6: no sirve como posición.
- El mensaje de la primera llamita cambia de dueño. `tutorial_combate1` ya lo comprueba en el tutorial y debe seguir en
  verde sin tocar sus comprobaciones. Al pasar a `Interfaz`, los guiones de la demo que hacen `sumar_esperanza()` para
  prepararse (p. ej. `curar`) verán salir el mensaje: si les estorba, que pongan `esperanza_vista = true` al preparar.
- `LlamaEsperanza._physics_process` asigna `_llama.scale` cada fotograma (parpadeo): la escala grande tiene que
  multiplicarse ahí o se pierde.
- Sin otras specs abiertas que toquen esto. Sin arte, sin triángulos nuevos, sin efecto en el arranque.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/scripts/personajes/sorteo_esperanza.gd` (nuevo) | Clase pura `SorteoEsperanza`: premio y contador siguiente |
| `juego/scripts/personajes/<componente de aparición>.gd` (nuevo) | Espera a que el cuerpo pare, busca el punto pisable y suelta la llamita |
| `juego/scripts/personajes/enemigo.gd` | Exports; `_morir()` sortea; `morir_ya()` no; último punto con suelo |
| `juego/scripts/nucleo/estado_juego.gd` | `muertes_sin_esperanza`, sorteo con su `RandomNumberGenerator`, `reiniciar_partida()` |
| `juego/scripts/escenario/llama_esperanza.gd` | Variante grande (`soltar()`, `_ready()`, `_physics_process()`) |
| `juego/scripts/interfaz/interfaz.gd` | Mensaje de la primera llamita |
| `juego/scripts/escenario/tutorial_combate.gd` | Se le quita `_al_cambiar_esperanza()` y su conexión |
| `juego/escenas/esqueleto.tscn`, `esqueleto_sin_escudo.tscn`, `arquero.tscn`, `esqueleto_mago.tscn` | `prob_esperanza` de cada tipo |
| `juego/escenas/demo.tscn` | `suelta_esperanza = true` en los 13: `Esqueleto`, `Esqueleto2`, `Esqueleto3`, `Arquero`, `Cripta/Quieto`, `Cripta/Vigia`, `Arena/SinEscudo1`–`5`, `Arena/MagoIzq`, `Arena/MagoDer` |
| `juego/pruebas/piloto/piloto.gd` | Sorteo apagado por defecto en los guiones |
| `juego/pruebas/unitarias/prueba_sorteo_esperanza.gd` (nuevo) | Unitaria de la regla |
| `juego/pruebas/unitarias/prueba_estado_juego.gd` | El contador y su reinicio |
| `juego/pruebas/guiones/esperanza_enemigos.gd` (nuevo) | Guion en la demo |
| `juego/pruebas/cobertura.txt` | Filas del guion y de los archivos nuevos |

## Conocimiento

- **Leer para implementar:** `ia/conocimiento/mecanicas/curacion_y_esperanza.md`, `ia/conocimiento/mecanicas/enemigos.md`,
  `ia/conocimiento/mecanicas/niveles_demo.md`, `ia/conocimiento/estructura/personajes.md`,
  `ia/conocimiento/estructura/nucleo.md`, `ia/conocimiento/estructura/pruebas.md`.
- **Actualizar al terminar:** `mecanicas/curacion_y_esperanza` (sorteo, números, mensaje en `Interfaz`, llamita grande,
  historia), `mecanicas/enemigos` (soltar esperanza, historia), `estructura/personajes` (archivos nuevos y exports),
  `estructura/nucleo` (`EstadoJuego`), `estructura/interfaz` (mensaje), `estructura/escenario_objetos` (`LlamaEsperanza`),
  `estructura/pruebas` (unitaria y guion); palabras clave «sorteo», «drop», «soltar esperanza» en el índice de mecánicas.
- **Corregido durante el refinado:** `mecanicas/curacion_y_esperanza` (quién crea las llamitas; que el mensaje de la
  primera solo lo sacaba el tutorial) y `mecanicas/enemigos` (todas las muertes pasan por `_morir()`, incluida la caída
  bajo y = −6, y en qué momento se emite `murio`).

## Arte y sonido

Sin modelos, clips ni sonidos nuevos. La llamita grande es la misma llama por código, escalada y con más luz; se valida
con una captura junto a una normal.

## Plan de implementación

1. `SorteoEsperanza` + `prueba_sorteo_esperanza` en verde. Nada conectado todavía.
2. Contador y sorteo en `EstadoJuego`, con `reiniciar_partida()` y su unitaria.
3. Exports en `Enemigo` (apagado por defecto), separar `morir_ya()`, probabilidades en las cuatro escenas. El juego sigue igual.
4. Componente de aparición: cuerpo parado, pilar, foso y vacío. Piloto con el sorteo apagado por defecto.
5. Variante grande de `LlamaEsperanza`.
6. Mensaje de la primera llamita a `Interfaz`; pasar `tutorial_combate1` y `curar`.
7. Encender los 13 de la demo y escribir el guion `esperanza_enemigos`; filas en `cobertura.txt`.
8. Actualizar el conocimiento.
9. Verificación: `pruebas.bat cambios` en verde (tocar `enemigo` y `demo.tscn` seleccionará la batería entera) y capturas
   para Álvaro: llamita saliendo de un esqueleto, llamita tras una caída al foso, y llamita grande junto a una normal.

## Criterios de aceptación

- [x] **CA1** — Con `tirada < p` hay premio y con `tirada >= p` no; con 4 sin premio hay premio con cualquier tirada; un
  jefe siempre; el premio pone el contador a 0 y el fallo suma 1. · *Unitaria `prueba_sorteo_esperanza`.* ✔ verde y rota a propósito (sin seguro, `<=`).
- [x] **CA2** — Con semilla fija y 10 000 muertes, nunca hay más de 4 seguidas sin premio, y la misma semilla da la misma
  secuencia. · *Unitaria `prueba_sorteo_esperanza`.*
- [x] **CA3** — Morir el caballero o descansar no toca el contador; `reiniciar_partida()` lo pone a 0. · *Unitaria
  `prueba_estado_juego` y guion `esperanza_enemigos`.*
- [x] **CA4** — Los 13 enemigos de la demo tienen el sorteo encendido y la probabilidad de su tipo. · *Guion.*
- [x] **CA5** — Matar de un golpe a un enemigo con el seguro a punto suelta una llamita junto al cuerpo, no antes de
  0,8 s, que se recoge y suma 1. Revivido y vuelto a matar, vuelve a sortear. · *Guion.*
- [x] **CA6** — `morir_ya()` no suelta nada ni mueve el contador; un enemigo con el sorteo apagado, tampoco. · *Guion.*
- [x] **CA7** — Dos enemigos muertos por la misma explosión con el contador en 3 y dado perdido: el primero no da, el
  segundo cobra el seguro. · *Guion, con la tirada controlada.*
- [x] **CA8** — Un esqueleto empujado al foso de las ruinas, y otro muerto de un golpe que resbala dentro, dejan su
  llamita sobre suelo pisable a ≥ 0,3 m del borde. · *Guion y captura.*
- [x] **CA9** — La llamita del arquero y la de un mago quedan sobre su pilar y se pueden recoger (comprobar también si
  el imán la coge desde el pie: se estimó por distancias, no se ha probado). · *Guion.*
- [x] **CA10** — Un enemigo con `jefe = true` suelta una sola llamita grande que suma 3. · *Guion y captura.*
- [x] **CA11** — En la demo, con `esperanza_vista = false`, la primera llamita recogida saca «Recoge esperanza para un
  mundo mejor»; la segunda, no. · *Guion.*
- [x] **CA12** — Tramos 1 y 2 sin cambios: ningún enemigo del tutorial tiene el sorteo encendido y sus llamitas fijas
  siguen igual. · *Guiones `tutorial_*` y `t2_*` en verde sin cambiar sus comprobaciones de llamitas.*
- [ ] **CA13** — Se siente bien: de vez en cuando cae una, y se entiende de quién. · *Lo valida Álvaro jugando la demo.*

## Pruebas

- **Unitaria `prueba_sorteo_esperanza`** (CA1, CA2). Se rompe a propósito: quitar el seguro; no poner el contador a 0 con
  premio; cambiar `<` por `<=`.
- **`prueba_estado_juego`** (CA3). Se rompe: quitar el contador de `reiniciar_partida()`.
- **Guion `esperanza_enemigos`** (CA3–CA11), en la demo, con semilla o tirada controlada. Las muertes que deben sortear
  se hacen con `recibir_golpe`, nunca con `morir_ya()`. Se rompe: dejar que `morir_ya()` sortee; soltar en la posición
  de `murio` (debe fallar CA8); sortear tras la espera en vez de en el acto (debe fallar CA7); quitar el mensaje de
  `Interfaz` (debe fallar CA11).

## Riesgos

- **Búsqueda del punto pisable** es la parte delicada: foso con dos orillas, muretes, cajas. Por eso tiene criterio
  propio (CA8) y un último recurso (último punto con suelo).
- **Un foso con fondo sólido por encima de y = −6** no mata al que cae y su fondo contaría como suelo. En la demo no hay
  ninguno (el foso de las ruinas no tiene fondo); el tramo 3, al encender su sala, tendrá que vetarlo con `suelo_seguro`.
- **Guiones intermitentes** si algún guion de la demo se queda con el sorteo encendido: de ahí el apagado por defecto en
  el piloto.

## Preguntas abiertas

- Ninguna.

## Historial

- 2026-12-17 — creada y aprobada por Álvaro.
- 2026-12-17 — implementada. CA1–CA12 verificados (unitarias `prueba_sorteo_esperanza` y `prueba_estado_juego`, guion `esperanza_enemigos` con 70 comprobaciones; tutorial y tramo 2 en verde en `pruebas.bat cambios`: 0 fallos). Falta CA13 (lo valida Álvaro jugando). Capturas en `arte/previews/esperanza_enemigos/`.
