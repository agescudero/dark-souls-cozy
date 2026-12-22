# Ajustes del campo de los troncos

- **Tarea:** `troncos-ajustes`
- **Estado:** implementada
- **Creada:** 2026-12-22 · **Última revisión:** 2026-12-22

## Petición original

> Ajustes del campo de los troncos tras jugarlo. Lee la ficha mecanicas/troncos_rodantes y
> juego/tasks/troncos-rodantes/SPEC.md (historial y desvíos).
> 1. Atropello: al soltar mi tronco desde el terraplén, el esqueleto del escudo (51, 115,8) está a 15 m y queda fuera de
>    pantalla aun con el encuadre lejos. Opciones: (a) la cámara sigue al tronco unos 2 s y vuelve, la recomendada;
>    camara_iso.gd ya tiene enfocar_nodo() y volver_al_jugador(), y la cuña emite «soltado»; (b) acercar el del escudo,
>    que dejaría de cerrar la salida; (c) dejarlo.
> 2. Con túnica (3,8 m/s) se cruza antes de que llegue el primer tronco.
> 3. Lo que he visto al jugar.

Respuestas de Álvaro al preguntarle: 1 = **encuadre a medias** (propuesta nueva); 2 = **que el primer tronco salga
antes**; 3 = **los troncos saben a poco** (probar uno cada 2,5 s).

## Resumen

Tres retoques al encuentro ya hecho: al soltar tu tronco, la cámara se desplaza a medio camino para que se vea el
atropello; el primer tronco de los leñeros sale antes, para que también alcance a quien cruza con túnica; y los leñeros
tiran cada 2,5 s en vez de cada 3,5.

## Experiencia de juego buscada

- Das el tercer tajo, el tronco sale y la cámara se abre hacia abajo: ves a la vez a tu caballero y al del escudo, y el
  tronco entre los dos hasta que lo arrolla. Vuelve sola, suave. No se pierde de vista al caballero en ningún momento.
- Cruzando, los troncos se sienten como una amenaza seguida, no como uno suelto; la túnica ya no se los salta todos.

## Alcance

- **Incluye:** el encuadre del atropello, `primer_turno`, `intervalo`, sus comprobaciones en `t5_troncos` y
  `t5_terraplen`, un GIF del atropello, la ficha y §⑥ del documento de nivel.
- **No incluye:** mover o cambiar al esqueleto del escudo, seguir al tronco en primer plano, tocar `camara_iso.gd`,
  `CunaTronco` o `TroncoRodante` (`ReglasTronco` sí gana `conviene_esperar()`), el encuadre del tronco del muro (tarea `t5-muro-escudos`), arte,
  sonidos y animaciones.

## Diseño

### 1. Encuadre a medias al soltar tu tronco

Lo hace el encuentro (`TramoDescensoTroncos`), al recibir `cuna.soltado`, además de echar a rodar el tronco:

- **Solo si** el del escudo está vivo y en la calle (|z_local − 115,5| ≤ 1,25, medio largo más radio). Si no, la cámara
  no se mueve.
- `camara.enfocar(escudo.global_position, 0,6, 0,5)`: el encuadre queda a medio camino entre el caballero (que se sigue
  en vivo) y el punto donde estaba el del escudo al soltar.
- **Vuelve** (`volver_al_jugador(0,6)`) 0,8 s después de que el tronco pase la x de ese punto o se rompa antes.
- **Vuelve antes** (0,3 s) si el caballero recibe daño o muere. Reinicio y `apagar()`: vuelve al instante.
- Solo deshace un enfoque que haya puesto él (una bandera propia): nunca corta el de una cinemática.
- La cámara no bloquea nada: se sigue jugando con normalidad.

Cuentas (16:9, encuadre lejos: 11 m de alto, ≈ 19,6 de ancho, inclinación 40°): el del escudo cae ≈ 10,6 m a la derecha
y ≈ 9,7 m abajo del caballero, fuera de pantalla. A medias, cada uno queda a ≈ 5,3 m en horizontal y ≈ 4,9 m en vertical
del centro (margen vertical: 5,5). **Cabe, pero justo**: se comprueba en captura. Si el caballero o el del escudo quedan
cortados, abrir además `ajustar_zoom(1,15)` mientras dure el enfoque y devolverlo a 1 al volver.

### 2. El primer tronco sale antes

`primer_turno`: 0,5 → **0,15 s**. No es 0 a propósito: por la ruta del guion (entra por z = 131,5 y cruza por x = 46),
el primer tronco alcanza a los dos atuendos solo si el gesto empieza entre ≈ 0,05 y ≈ 0,3 s. Con 0,5 la túnica
(3,8 m/s) ya ha pasado; con 0, la coraza (≈ 3,0 m/s) aún no ha llegado. Son cuentas a mano: manda lo que mida el guion.

Si ningún valor cumple con los dos (CA3), la alternativa **aprobada por Álvaro** es que ese primer tronco ruede más
rápido (solo el primero; vuelve a valer tras un reinicio); ajustar la velocidad y `primer_turno` juntos hasta cumplirlo.

**Corrección al implementar (Álvaro eligió «que apunte»).** Medido: la túnica (3,8 m/s) solo recibe el primer tronco con
`primer_turno` ≤ 0,3 y la coraza con escudo (2,66 m/s, no 3,0) solo con ≥ 0,5; la alternativa del tronco rápido tampoco
sirve (la llegada que necesita cada una no se solapa). Queda `primer_turno` 0,15 y el primer tronco **aguarda** (≤ 1,5 s,
`espera_primero`) mientras el caballero vaya hacia una calle de leñero a la que aún no habrá llegado cuando pase
(`ReglasTronco.conviene_esperar`). Quieto, no espera.

### 3. Uno cada 2,5 s

`intervalo`: 3,5 → **2,5 s** (de gesto a gesto). El gesto (0,8 s), la puntería y la alternancia no cambian. Puede haber
dos troncos rodando a la vez (cada uno tarda ≈ 4 s en recorrer su calle). Los arqueros siguen igual.

| Parámetro | Valor | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Peso del enfoque | 0,5 | sí | `TramoDescensoTroncos`, exportado |
| Ida y vuelta de la cámara | 0,6 s (0,3 si te hieren) | sí | `TramoDescensoTroncos` |
| Pausa tras el paso del tronco | 0,8 s | sí | `TramoDescensoTroncos` |
| `primer_turno` | 0,15 s (era 0,5) | sí | `TramoDescensoTroncos` |
| `intervalo` | 2,5 s (era 3,5) | sí | `TramoDescensoTroncos` |

### Casos límite

- El del escudo muerto, o fuera de la calle: sin enfoque; el tronco rueda igual.
- Cuña quemada: no hay enfoque (`soltado` no se emite).
- Muerte durante el enfoque: vuelve y el reinicio lo deja limpio.
- Un leñero con la espada o una flecha te hiere durante el enfoque: la cámara vuelve.
- Con un enemigo fijado: el enfoque se mezcla con el encuadre del fijado; se acepta.
- Cambiar el zoom durante el enfoque: sigue bloqueado en lejos mientras quede alguien en pie (ya era así).
- Pausa: el enfoque y la espera se congelan con el juego (no usar temporizadores que corran en pausa).
- Volver a soltar tras un reinicio: el enfoque se repite.
- Entrar al campo mucho más al este (x ≈ 50): con túnica aún se puede pasar antes del primer tronco; se acepta.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Ver el atropello | Encuadre a medias | Seguir al tronco: 3 o 4 s sin ver al caballero entre leñeros armados y flechas (y con 2 s no llega al golpe). Acercar al del escudo: deja de cerrar la salida. Dejarlo | Álvaro |
| Túnica | El primer tronco sale antes (0,15) y apunta | Más rápido: imposible para las dos. Un valor por vestimenta: atado a una ruta y al escudo. Dejarlo | Álvaro |
| Cadencia | 2,5 s | 3,5 s: saben a poco | Álvaro |
| `primer_turno` | 0,15 s | 0: según las cuentas, la coraza dejaría de recibir el primer tronco | Claude |
| Dónde va el enfoque | En el encuentro | En `CunaTronco`: no conoce al del escudo y la reutiliza el muro | Claude |
| Punto del enfoque | Fijo, donde estaba el del escudo | `enfocar_nodo`: fuerza peso 1 y el tronco no necesita seguirse | Claude |

## Impacto en lo existente

- CA5 de `troncos-rodantes` («cruzando sin reaccionar, un tronco alcanza») tiene que seguir cumpliéndose con coraza.
- Su «límite conocido» (la túnica) y el desvío «desde el terraplén, E queda fuera de pantalla» quedan resueltos.
- `t5_troncos` comprueba hoy 3,5 s en `_turnos()`: pasa a 2,5.
- `t5-muro-escudos` (en curso) reutiliza `CunaTronco` y toca `tramo_descenso.gd` y `mapa_descenso.gd`; esta tarea no
  toca ninguno de los tres.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/scripts/escenario/tramo_descenso_troncos.gd` | exportados; conexión de `cuna.soltado` en `_ready()`; vigilar la vuelta en `_physics_process`; `apagar()`, `reiniciar_mundo()` |
| `juego/pruebas/guiones/t5_troncos.gd` | `_turnos()` (2,5 s); `_cruzar_sin_reaccionar()` con coraza y con túnica |
| `juego/pruebas/guiones/t5_terraplen.gd` | `_atropello()`: encuadre y vuelta |
| `docs/niveles/tutorial_05_prompt.md` | §⑥: cada 2,5 s; §⑦: la cámara al soltar tu tronco |

## Conocimiento

- **Leer para implementar:** `ia/conocimiento/mecanicas/troncos_rodantes.md`;
  `ia/conocimiento/estructura/escenario_tramos.md` y `pruebas.md`.
- **Actualizar al terminar:** `mecanicas/troncos_rodantes.md` (cadencia 2,5 s, `primer_turno`, encuadre al soltar, quitar
  el «límite conocido»).
- **Corregido durante el refinado:** nada.

## Arte y sonido

Sin arte ni sonidos nuevos. GIF del atropello con la cámara del juego en
`juego/tasks/troncos-ajustes/recursos/atropello_a_medias.gif` (`recursos/` con `.gdignore`).

## Plan de implementación

1. `intervalo` y la comprobación de `_turnos()`.
2. `_cruzar_sin_reaccionar()` con los dos atuendos (ver fallar la túnica con 0,5) y después `primer_turno`.
3. El encuadre al soltar, con su vuelta, y sus comprobaciones en `_atropello()`.
4. GIF del atropello; comprobar el margen en pantalla y enseñárselo a Álvaro.
5. Actualizar el documento de nivel y la ficha.
6. `pruebas.bat cambios`.

## Criterios de aceptación

- [x] **CA1** — Al soltar tu tronco con el del escudo en su puesto, en el momento del golpe se ven en pantalla él y el
  caballero enteros; después la cámara vuelve (`peso_enfoque` 0). · `t5_terraplen` (frustum) y captura
- [x] **CA2** — Sin el del escudo (muerto o fuera de la calle) la cámara no se mueve; si hieren al caballero durante el
  enfoque o se reinicia, vuelve. · `t5_terraplen`
- [x] **CA3** — Cruzando sin reaccionar desde fuera del campo, al menos un tronco alcanza al caballero **con coraza y con
  túnica**. · `t5_troncos`
- [x] **CA4** — Parado en una calle cae un tronco cada 2,5 s. · `t5_troncos`
- [x] **CA5** — `pruebas.bat cambios` en verde, sin `ERROR` ni fugas. · batería
  - Evidencia: `cambios` (13 guiones) con 1 fallo: `tutorial_ruinas` se cerró a los 4 s (código -1073741819); repetido solo dos veces, 47/47. CA1–CA2: `t5_terraplen` 19/19; CA3–CA4: `t5_troncos` 24/24 y `prueba_combate`. GIF en `recursos/atropello_a_medias.gif`.
- [ ] **CA6** — El encuadre se entiende y la cadencia no agobia. · Álvaro jugando y el GIF

## Pruebas

Sin guiones nuevos. **Romper a propósito:** `primer_turno` 0,5 (CA3 con túnica), no llamar a `enfocar` (CA1), no llamar a
`volver_al_jugador` (CA1), quitar la condición de vivo y en la calle (CA2), no volver al recibir daño (CA2),
`intervalo` 3,5 (CA4).

## Riesgos

- Margen vertical del encuadre muy justo (≈ 0,6 m): puede hacer falta abrirlo un 15 %.
- A 2,5 s, con las flechas, puede agobiar: si pasa, probar 3 s.
- La ventana de `primer_turno` para los dos atuendos es estrecha y depende de por dónde se entre.

## Preguntas abiertas

- (Ninguna.)

## Historial

- 2026-12-22 — creada.
- 2026-12-22 — aprobada por Álvaro.
- 2026-12-22 — implementada. Desvíos: el primer tronco apunta (elegido por Álvaro); encuadre abierto ×1,15 (a medias solo quedaban 0,03 m de margen arriba).
