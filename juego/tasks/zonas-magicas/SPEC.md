# Evidenciar la zona mágica del tutorial

- **Tarea:** `zonas-magicas`
- **Estado:** implementada
- **Creada:** 2027-01-01 · **Última revisión:** 2027-01-01

## Petición original

> Evidenciar las zonas mágicas en el tutorial. La cámara se centra en la entrada, pasa ahí un segundo más de lo que está
> ahora, vuelve al personaje. Aparece un mensaje del estilo "Puedes ver nuevos caminos con la visión de un mago". En la
> entrada del pasillo mágico, la primera baldosa parpadea demasiado, no está estable.

## Resumen

La primera vez que el caballero se pone la túnica en la cámara del mago y aparece el puente arcano, la cámara se centra en
su entrada con el caballero parado, sale un mensaje que explica la visión de mago y vuelve. Además se arregla el parpadeo
de la primera baldosa del puente.

## Experiencia de juego buscada

El jugador entiende sin duda que la túnica enseña caminos que antes no estaban: ve formarse el puente (fundido de 0,6 s,
con su sonido actual), lee la frase mientras lo mira y recupera el control. El puente, quieto: nada titila al andar por él.

## Alcance

- **Incluye:** la cinemática corta de la primera revelación (cámara centrada, sin control), el mensaje, y el parpadeo de
  la entrada del puente.
- **No incluye:** la isla arcana del tramo 5 (sin cámara ni mensaje, como ahora), la silueta de los dormidos, barras de
  cine, sonidos nuevos, cambios en el aspecto del puente o del oratorio, repetir la cinemática en revelaciones posteriores.

## Diseño

Disparo: el de ahora (`ConjuntoArcano.revelado_por_primera_vez` del puente de `ArcanoCamara`, con el caballero en la
cámara del mago). Secuencia, desde la revelación (t = 0):

1. `t = 0`: el jugador pierde el control (`Jugador.tomar_control()`); la cámara va en 0,8 s a centrarse (peso 1,0) en
   `MapaCamara.ARCANO_DERIVA`; sale el mensaje narrativo (arriba, `Interfaz.mostrar_mensaje_narrativo()`).
2. Hasta `t = 3,5 s`: la cámara se queda en la entrada (2,7 s quieta; ahora son 1,7 s: un segundo más).
3. De `t = 3,5` a `4,5 s`: vuelve al caballero. En `t = 4,5 s` se devuelve el control (`devolver_control()`).
4. El mensaje sigue su ciclo normal (0,6 s entra, 3,5 s queda, 0,8 s sale = 4,9 s): aún se ve al volver.

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Peso de la cámara | 1,0 (antes 0,35) | sí | `ArcanoCamara.deriva_peso` |
| Ida | 0,8 s (igual) | sí | `ArcanoCamara.deriva_ida` |
| Total con peso | 3,5 s (antes 2,5) | sí | `ArcanoCamara.deriva_total` |
| Vuelta | 1,0 s (igual) | sí | `ArcanoCamara.deriva_vuelta` |
| Punto que se centra | (31, 18) | sí, a ojo con la captura | `MapaCamara.ARCANO_DERIVA` |
| Texto | «Puedes ver nuevos caminos con la visión de un mago.» | sí | `juego/datos/textos.csv`, clave `arcano_vision_mago` |

El zoom es el que tenga el jugador.

### Parpadeo de la primera baldosa

**Hipótesis (sin confirmar en pantalla):** el suelo del terreno de la cámara, a y = 10, se mete bajo el arranque del puente
(x ≥ 28), que tiene la cara superior a la misma altura: dos superficies coplanarias que se disputan los píxeles.

1. Confirmarlo antes de tocar: capturas de la boca del puente con la cámara desplazada unos centímetros entre una y otra.
2. Si es eso, arreglo preferido: subir 1–2 cm solo la **malla** de las losas arcanas (`VistaArcana._losa()`), sin tocar la
   colisión. Vale también para la isla (comprobar que allí no cambia nada visible).
3. Si la causa es otra (deformación del fondo o bruma animada de `arcano.gdshader`), arreglarla ahí sin cambiar el aspecto
   del resto y contárselo a Álvaro con la captura.

### Casos límite

- **Fuera de la sala del mago:** en partida normal no puede ser la primera vez (el bastón exige túnica y las salidas solo
  se abren rompiendo el cristal con el bastón). Se mantiene el guardado actual (no hacer nada fuera de la cámara) para los
  atajos de «Avanzar».
- **Cambio desde el menú de equipo:** el juego está en pausa; la cinemática empieza al cerrarlo (esperas y tweens se
  congelan con la pausa). Si el menú se abrió en el aire, el caballero cae con normalidad y no queda suspendido.
- **Pausa durante la cinemática:** se congela y sigue; al volver no se queda sin control.
- **Durante la cinemática:** no se puede cambiar de atuendo desde la cruceta (no hay control). Cambiarlo desde el menú de
  equipo quita el puente, pero la cámara termina su recorrido y devuelve el control igual.
- **Otro enfoque corta el tween de la cámara** (o reinicio/reaparición): el control se devuelve igualmente a los 4,5 s; la
  espera va en un tween de `ArcanoCamara`, no en el de la cámara. `ArcanoCamara` está en un tramo que podría dormirse: no
  puede ocurrir sin control (el caballero está dentro), pero la espera no debe depender de un temporizador del árbol.
- **Recarga con la vista ya vista** (`EstadoJuego.vista_arcana_vista`): no se repite.
- **Aviso `t4_atuendo`:** se retira al cambiar de atuendo (ya ocurre); no se pisa con el mensaje narrativo.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Cámara | Centrada del todo y caballero parado | Centrada con control (podría salirse de pantalla); 35 % más larga (se nota poco) | Álvaro |
| Momento del mensaje | Con la cámara en la entrada | Al volver: no se sabe de qué habla | Álvaro |
| Fuera de la sala | No puede pasar en partida normal | Dejarlo pendiente: sobra, las salidas están selladas | Álvaro |
| Duración | +1 s quieta en la entrada (4,5 s en total) | — | Álvaro (petición) |
| Barras de cine | No | Sí: la pausa es corta y el mensaje narrativo ocupa la parte alta | Claude |

## Impacto en lo existente

- La tarea `vista-arcana` decidió «sin quitar el control» y «la única pista es el zumbido»: se cambia a propósito.
- El guion `vista_arcana` comprueba que no se quita el control: se invierte esa comprobación.
- Otros guiones que ponen la túnica en la cámara con `vista_arcana_vista` a falso (revisar `t4_cristal_pila`, `t3_recarga`,
  `t3_limites`, `t4_recorrido`) tendrán que esperar a recuperar el control o marcar la vista como ya vista.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/scripts/escenario/arcano_camara.gd` | `_derivar_camara()`, valores `deriva_*`, cabecera |
| `juego/scripts/escenario/vista_arcana_base.gd` | `_losa()` (parpadeo, si se confirma) |
| `juego/datos/textos.csv` | clave `arcano_vision_mago` |
| `juego/pruebas/guiones/vista_arcana.gd` y los que fallen | control, mensaje, altura de la losa |

## Conocimiento

- **Leer para implementar:** `ia/conocimiento/mecanicas/vista_arcana.md`; `ia/conocimiento/estructura/escenario_tramos.md` y
  `pruebas.md` (solo lo de estos archivos). API: `CamaraIso.asomar()` (`camara_iso.gd`), `Jugador.tomar_control()` /
  `devolver_control()` (`jugador.gd`), `Interfaz.mostrar_mensaje_narrativo()` (ver cómo llega `ArcanoCamara` a la interfaz;
  `CristalPila` la recibe por `combate.interfaz`), `ConstructorTerreno._medir()` y `_malla()` para el suelo.
- **Actualizar al terminar:** `vista_arcana.md` (cinemática, mensaje, números de la deriva, historia).
- **Corregido durante el refinado:** nada.

## Arte y sonido

No aplica (sin modelos ni sonidos nuevos). Referencia del aspecto actual:
`juego/tasks/sala-magica/recursos/despues_puente.png`.

## Coste de rendimiento

No aplica: no se añade geometría, materiales, luces ni partículas.

## Plan de implementación

1. Reproducir el parpadeo con capturas y arreglarlo; comprobación de altura en el guion `vista_arcana`.
2. Texto nuevo y cinemática en `ArcanoCamara`.
3. Ajustar guiones; capturas y GIF de la revelación para Álvaro.
4. Actualizar `vista_arcana.md`.

## Criterios de aceptación

- [x] **CA1** — Primera revelación en la cámara: sin control durante 4,5 s y cámara centrada en la entrada (peso 1,0) ·
  guion `vista_arcana`
- [x] **CA2** — El mensaje sale con la cámara allí, una sola vez en la partida · guion `vista_arcana`
- [x] **CA3** — Después se recupera el control y la cámara queda en el caballero; revelar de nuevo no repite nada · guion
  `vista_arcana`
- [x] **CA4** — Pausar a mitad (y cambiar desde el menú de equipo) no deja al caballero sin control · guion `vista_arcana`
- [ ] **CA5** (guion y capturas hechos; falta Álvaro jugando) — La primera baldosa no parpadea · guion (la losa queda ≥ 1 cm sobre el terreno que solapa, o la comprobación
  que pida la causa real), capturas y Álvaro jugando
- [ ] **CA6** — Encuadre, duración y mensaje convencen · GIF y Álvaro jugando

## Pruebas

**Bloques:** `pruebas.bat cambios t3 t4 vista_arcana t5_isla`.

Se modifica el guion `vista_arcana` (no hay guion nuevo). Para validar: romper quitando `devolver_control()` (CA3), dejando
`deriva_peso` en 0,35 (CA1), no mostrando el mensaje (CA2) y devolviendo la losa a su altura (CA5).

## Riesgos

- La causa del parpadeo no está confirmada.
- Algún guion que se ponga la túnica en la cámara puede fallar por los 4,5 s sin control.

## Preguntas abiertas

- (Ninguna.)

## Historial

- 2027-01-01 — creada.
- 2027-01-01 — aprobada por Álvaro.
- 2027-01-01 — implementada. Causa del parpadeo confirmada (terreno y losa a y = 10 entre x = 28 y 28,4). `pruebas.bat cambios t3 t4 vista_arcana t5_isla` en verde (0 fallos). Capturas y GIF en `recursos/`.
