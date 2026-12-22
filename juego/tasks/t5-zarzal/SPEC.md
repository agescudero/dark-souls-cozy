# Zarzas que arden y tablones que ceden (el zarzal del Descenso)

- **Tarea:** `t5-zarzal`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-22 · **Última revisión:** 2026-12-22

**Depende de `t5-tabas-vigia` en `main`** (dormidos delatables con la túnica, reposo de enemigos lejanos, montaje de
encuentros del descenso). Antes de implementar: traer `main` a esta rama. Si aún no está fusionada, parar y decirlo.

## Petición original

> Zarzas que arden y tablones que ceden. Lee docs/niveles/tutorial_05_prompt.md, beat ⑪, §5.5, §5.6 y §7. Fichas:
> proyectiles, combate_ataque, objetos_y_oro.
>
> Alcance:
> - Zarza: solo le afecta el fuego; arde 1,5 s, quita 1 a quien la toque y mata a sus dormidos. La del rincón cierra el
>   paso.
> - Dos dormidos, que se alzan a 3 m, delatables con la túnica.
> - TablonesPodridos: solo ceden a la onda del ataque en caída. Debajo, el hoyo con tres vasijas y una llamita fija, y
>   una piedra para salir.
> - EstadoJuego.tablones_descenso. La llamita del hoyo, una vez por partida (llamitas_fijas).
> - Las zarzas y los dormidos vuelven con ReinicioMundo. suelta_esperanza = true en los dos.
> - El camino al norte queda siempre libre: nada de esto es obligatorio.
>
> Hecha cuando: quemo una zarza con su dormido dentro; la espada no les hace nada; los tablones aguantan si ando y ceden
> si caigo atacando; veo lo que hay en el hoyo y salgo de él. Guiones t5_zarzas y t5_tablones.

## Resumen

El claro del zarzal (beat ⑪) es el respiro antes del muro: tres zarzas secas que solo arden con fuego (dos esconden un
esqueleto dormido, la tercera cierra el rincón del refugiado) y un hoyo secreto bajo unas tablas podridas que solo
rompe el ataque en caída. Todo es opcional.

## Experiencia de juego buscada

Calma, curiosidad y dos descubrimientos sin texto. El fuego sirve para explorar: quemas una zarza y sale medio
esqueleto que se deshace antes de levantarse. La caída también: las tablas crujen, por las rendijas se cuela una luz, y
al caer con la espada se abren en astillas.

## Alcance

- **Incluye:** `Zarza` (tres), los dos dormidos y su reinicio, `TablonesPodridos`, vasijas y llamita del hoyo,
  `EstadoJuego.tablones_descenso`, sonidos con nombre, guiones `t5_zarzas` y `t5_tablones`.
- **No incluye:** el refugiado, su árbol (ya en greybox), su sollozo ni la excepción «la zarza del rincón no vuelve»
  (`t5-refugiado`); luciérnagas, niebla y luces (`t5-atmosfera`); modelos de Blender; punto «Avanzar»; el poder ver
  dormidos con la túnica (lo trae `t5-tabas-vigia`, aquí solo se activa).

## Diseño

Posiciones en coordenadas locales del tramo 5 (x, z). Ya están en el greybox el claro, el hoyo (`MapaDescenso.HOYO`,
suelo a +0,8, claro a +2,2), `roca_hoyo` (cara de arriba +3,1) y `piedra_hoyo` (+1,5).

### Zarzas

| Zarza | Centro | Radio | Cierra paso | Dormido debajo |
|---|---|---|---|---|
| 1 | (57,6, 44,6) | 1,5 m | no (se atraviesa andando) | sí |
| 2 | (65,6, 40,8) | 1,5 m | no | sí |
| 3 (rincón) | (70,6, 43,6) | 1,4 m | **sí**, hasta que se consume | no |

- **Solo le afecta el fuego:** impacto o explosión de la bola del bastón, bola devuelta y explosión de la de un mago.
  No se puede fijar.
- **Espada** (tajo, estocada, onda de la caída):
  - la del rincón devuelve `BLOQUEADO`: el caballero rebota como contra un escudo, caen ramitas;
  - las otras dos solo se sacuden y sueltan ramitas: **no frenan el brazo ni cortan el combo** (respuesta sin reacción
    del caballero, tipo `ESQUIVADO`).
- **Al prender:** arde 1,5 s (llamas y chispas) y desaparece dejando ceniza. Prender una que ya arde no hace nada.
- **Daño:** quita 1, una sola vez por quema, a **cualquiera que la toque** mientras arde: caballero o esqueleto en pie.
  El escudo no lo para; rodar (invulnerable) sí.
- La del rincón tiene pared hasta que termina de arder, alta lo suficiente para que no se salte (2,5 m o más), y no deja
  huecos a los lados del paso de 2,5 m.
- La explosión de una bola de mago no llega hasta aquí desde el vado, pero la regla se implementa igual (§5.5).

### Dormidos

Dos `esqueleto_sin_escudo.tscn` bajo las zarzas 1 y 2: vida 3, `suelta_esperanza = true`, `delatable = true`,
`reinicio_memorial = false`, zona `t5_zarzal`, vista 7 m y correa 10 m (las de siempre).

- **Se alzan** (1,5 s, `alzarse()`) cuando el caballero está a menos de 3 m en planta, con zarza o sin ella. No se les
  puede golpear mientras suben (regla de siempre).
- **Quemar su zarza antes de que estén de pie** (dormido o a medio alzarse) los mata: entre las llamas **asoma medio
  esqueleto, suena a huesos, se desmorona y queda un montoncito** en la ceniza. Cuenta como muerte normal: sortea
  esperanza. Se ve sin túnica.
- **De pie**, quemar la zarza solo le quita 1 si la está tocando.
- Con la túnica, sus huesos se ven bajo tierra (lo de `t5-tabas-vigia`); la marca se apaga al alzarse o morir.
- El camino principal, por el centro, pasa a unos 4 m de cada uno: no los despierta.

### Tablones podridos

- Suelo de 5 × 4 m a la cota del claro (+2,2), sobre el hoyo (x 64–69, z 47,5–51,5).
- **Pista:** tablas viejas, combadas, **con huecos entre ellas, por donde se ve la luz de la llamita** de abajo. Al
  pisarlas crujen y sueltan polvo (con un enfriamiento, para que no sea un martilleo).
- **Solo los rompe el ataque en caída** (`Golpe.TIPO_CAIDA`: onda o mandoble), caiga encima o justo al borde si la onda
  los toca. Espada, estocada y fuego: nada, y el caballero no rebota.
- Se rompen enteros: fuera colisión, astillas, sonido y sacudida leve. El caballero cae 1,4 m sin daño.
- **Se quedan rotos** toda la partida (`EstadoJuego.tablones_descenso`, a cero en `reiniciar_partida()`). No atienden a
  `ReinicioMundo`.

### El hoyo

- Contra la pared norte (la que ve la cámara), a la derecha de `piedra_hoyo`: **tres vasijas** con 3, 2 y 3 monedas en
  (65,9, 48,0), (67,9, 48,0) y (68,5, 48,6), y la **llamita** (valor 1) en (66,9, 48,0).
- Se sale por `piedra_hoyo`: dos saltos de 0,7 m.
- Las vasijas vuelven con el mundo, como todas. La llamita es **una por partida**: se monta solo si no se ha recogido
  (`llamitas_fijas`, clave `LlamitaHoyo`) y se marca **al recogerla**.
- **Con las tablas enteras**, lo de abajo está inactivo: no se recoge la llamita desde arriba ni la explosión de una
  bola (radio 1,5 m) rompe vasijas a través de las tablas.

### Los esqueletos y el hoyo

Se paran en el borde, como en el resto del juego (`Esqueleto._hay_suelo_delante`); **no se cambia**. Un empujón (estocada,
golpe) sí puede tirarlos: se quedan abajo y siguen peleando allí hasta que mueran o se reinicie el mundo. No pueden
subir. `&"hoyo"` se añade a las formas de la zona `t5_zarzal` en `MapaDescenso.ZONAS`, para que sigan en zona abajo.

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Zarza: tiempo ardiendo / daño | 1,5 s / 1 | sí | `Zarza` (exportadas) |
| Zarza: radios | 1,5 · 1,5 · 1,4 m | sí | `MapaDescenso` |
| Dormidos: distancia a la que se alzan | 3 m | sí | encuentro del zarzal |
| Monedas del hoyo | 3, 2, 3 | sí | `MapaDescenso` |
| Crujido: enfriamiento | 0,6 s | sí | `TablonesPodridos` |

### Casos límite

- Morir o descansar: vuelven las tres zarzas (también a mitad de quema, sin dejar fuego ni daño pendiente) y los dos
  dormidos a dormir (`volver_a_dormir()`), muertos, despiertos, a medio alzarse o caídos en el hoyo.
- En pausa o con el menú de equipo: la quema y el alzado se congelan (`esperar()`).
- Con bastón no hay ataque en caída: para las tablas hace falta espada. En llano la ventana es estrecha (salto 1,0 m,
  mínimo 0,95 m); desde `roca_hoyo` es cómoda.
- Lanzar la bola desde dentro de una zarza: la zarza en la que estás tiene que prender igual si la explosión la toca, y
  la bola no debe atravesar el claro sin prender nada al apuntarla a su zarza (comprobar: el rayo no ve la forma desde
  dentro).
- Montón de esperanza, llamita de un enemigo o monedas que estén sobre las tablas al romperse: caen al fondo del hoyo.
  Nada se queda flotando ni inalcanzable.
- Esqueleto sobre las tablas al romperse (lo atrae el caballero): cae con ellas; la onda le hiere como siempre.
- Recargar la escena o volver al tramo con las tablas ya rotas: el hoyo aparece abierto.
- Caballero en el rincón con el mundo reiniciándose: no se da (solo se reinicia al morir o en un memorial).
- Sin maná: se recupera solo con la túnica (1 cada 3 s); nada se bloquea.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Dormido quemado | Asoma medio cuerpo y se desmorona | Solo huesos en la ceniza; nada: sin túnica no se entendería | Álvaro |
| Espada contra las zarzas | Rebota solo en la del rincón | Las tres: cortaría combos en plena pelea; ninguna: no se lee que no sirve | Álvaro |
| Esqueletos y hoyo | Solo caen a empujones | Que se tiren solos: excepción a «se paran en los bordes» que los vuelve tontos | Álvaro |
| Pista de las tablas | Luz de la llamita entre rendijas, además del crujido | Solo tablas rotas o solo crujido: secreto demasiado escondido | Álvaro |
| Tablas rotas | Se quedan rotas | Que vuelvan con el mundo (propuesta de §11) | Álvaro (lo pide `EstadoJuego.tablones_descenso`) |
| Fuego de la zarza sobre esqueletos | También les quita 1 | Solo al caballero: «quien la toque» | Claude (se le dijo a Álvaro) |
| Fijar zarzas | No | Fijables: sobra con el radio de la explosión | Claude (se le dijo a Álvaro) |
| Aspecto | Mallas por código en Godot (ramas y tablas sencillas, reconocibles) | Modelos de Blender: fuera del alcance | Claude |
| Dos guiones nuevos | `t5_zarzas` y `t5_tablones` | Meterlo en `t5_recorrido`: apaga los encuentros. Lo pide Álvaro | Álvaro |

## Impacto en lo existente

- El fuego necesita llegar a las zarzas: la explosión hostil solo consulta `JUGADOR | ENEMIGOS`
  (`BolaFuego._explotar_hostil`); hay que avisar también a las zarzas. La bola del bastón no cambia.
- Capas: la zarza atravesable tiene que ser golpeable sin bloquear (como `Capas.CRISTALES`); la del rincón, además,
  pared; las tablas, suelo (`ESCENARIO`) y golpeables. Sin números sueltos.
- `revivir()` dejaría de pie a un dormido muerto: por eso `reinicio_memorial = false` y reinicio propio.
- `t5_recorrido` y `t5_limites`: `TramoDescenso.apagar()` debe retirar también este encuentro. Comprobar que ningún
  punto de `t5_limites` cae por el hoyo con las tablas puestas.
- **Tareas en paralelo** que tocan `tramo_descenso.gd`, `mapa_descenso.gd` o `cobertura.txt` (`t5-tabas-vigia`,
  `t5-titulo-caido`, `troncos-rodantes`…): lo nuevo, en archivos propios, y en los comunes solo líneas sueltas.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/scripts/escenario/zarza.gd`, `tablones_podridos.gd`, encuentro del zarzal (nuevos; nombres orientativos) | Componentes |
| `juego/scripts/escenario/mapa_descenso.gd` | Datos de zarzas, dormidos, vasijas y llamita; `hoyo` en `ZONAS` |
| `juego/scripts/escenario/tramo_descenso.gd` (o el montaje que traiga `t5-tabas-vigia`) | Montaje y `apagar()` |
| `juego/scripts/personajes/enemigo.gd` o un componente | Morir asomando desde dormido (`enemigo.gd` es grande: preferir componente) |
| `juego/scripts/combate/bola_fuego.gd` | `_explotar_hostil` alcanza zarzas |
| `juego/scripts/nucleo/estado_juego.gd` | `tablones_descenso` |
| `juego/scripts/nucleo/sonidos.gd` | `zarza_arde`, `tablon_cruje`, `tablon_rompe` |
| `juego/pruebas/` | Unitarias, guiones, `cobertura.txt` |

## Conocimiento

- **Leer para implementar:** `mecanicas/proyectiles.md`, `combate_ataque.md`, `objetos_y_oro.md`, `enemigos.md`,
  `vista_arcana.md` (ya con lo de `t5-tabas-vigia`); `estructura/escenario_tramos.md`, `escenario_objetos.md`,
  `personajes.md`, `combate.md`, `nucleo.md`, `pruebas.md`.
- **Actualizar o crear al terminar:** `combate_ataque` (la caída rompe tablas; rebote en la zarza que cierra),
  `proyectiles` (el fuego quema zarzas), `objetos_y_oro` (hoyo), `enemigos` (dormidos del zarzal, empujados al hoyo),
  `estructura/escenario_objetos` o `escenario_tramos` (archivos nuevos), `nucleo`, `pruebas`; palabras clave «zarza»,
  «tablones», «hoyo» en los índices. Anotar lo decidido en `docs/niveles/tutorial_05_prompt.md` §5.5 y §5.6.
- **Corregido durante el refinado:** nada.

## Arte y sonido

- Zarza: maraña de ramas secas por código (sin verde vivo ni blanco); llamas, chispas y ceniza. Nada de gore.
- Tablas: listones desiguales y combados con rendijas visibles desde la cámara, sobre todo encima de la llamita.
- Sonidos por nombre: `zarza_arde`, `tablon_cruje`, `tablon_rompe` (sin grabación si no la hay; **no descargar nada**).

## Plan de implementación

1. Traer `main` (con `t5-tabas-vigia`).
2. `Zarza` (fuego, espada, daño, pared, reinicio) y las tres en el claro, con sus unitarias.
3. Dormidos: alzarse a 3 m, delatables, muerte asomando, reinicio; guion `t5_zarzas`.
4. `TablonesPodridos`, `tablones_descenso` y sonidos.
5. Vasijas y llamita del hoyo (inactivas con las tablas puestas), caída de lo que esté encima; guion `t5_tablones`.
6. Capturas y GIF (quema con dormido; tablas enteras con su brillo; rotura y salida del hoyo).
7. Actualizar el conocimiento y el documento del nivel. `pruebas.bat cambios`.

## Criterios de aceptación

- [x] **CA1** — Una bola quema una zarza en 1,5 s; con su dormido dentro, asoma, se desmorona y sortea esperanza; con
  túnica se le veía antes. · `t5_zarzas`; `recursos/04…06` (fotos, no GIF: no hay con qué montarlo en este PC).
- [x] **CA2** — Combo, estocada y caída no dañan ninguna zarza; rebota solo la del rincón. · `t5_zarzas`.
- [x] **CA3** — La del rincón cierra el paso (andando y saltando) y, quemada, lo abre. · `t5_zarzas`.
- [x] **CA4** — Zarza ardiendo: 1 de daño una vez al caballero y a un esqueleto que la toquen. · `t5_zarzas`.
- [x] **CA5** — A menos de 3 m el dormido se alza; por el centro del camino al norte no se alza ninguno. · `t5_zarzas`.
- [x] **CA6** — Las tablas aguantan andar, saltar, atacar y una bola; ceden al ataque en caída, sin daño. · `t5_tablones`.
- [x] **CA7** — Con ellas enteras no se recoge la llamita ni se rompen vasijas. · `t5_tablones`.
- [x] **CA8** — Se rompen las vasijas, se recoge la llamita y se sale por la piedra. · `t5_tablones`.
- [x] **CA9** — Morir repone zarzas, dormidos y vasijas; las tablas siguen rotas y la llamita recogida no vuelve. ·
  `t5_tablones`, `t5_zarzas`; unitaria `prueba_estado`.
- [x] **CA10** — Un esqueleto se para en el borde del hoyo; empujado, cae y se queda. · `t5_tablones`.
- [ ] **CA11** — Se ve el brillo entre las rendijas y se ve lo que hay en el hoyo con la cámara del juego. · capturas;
  lo valida Álvaro.

## Pruebas

- Unitarias en los temas que ya hay (`prueba_mapas_descenso`: datos y zona; `prueba_combate`: qué golpe afecta a cada
  cosa; `prueba_estado`: `tablones_descenso`).
- Guiones `t5_zarzas` y `t5_tablones`, cortos (presupuesto de batería ≤ 10 min).
- Romper a propósito: que la espada queme; que el dormido quemado no muera; quitar el reinicio propio; que un tajo rompa
  las tablas; dejar activas las vasijas bajo las tablas; marcar la llamita sin recogerla.

## Riesgos

- `t5-tabas-vigia` puede cambiar nombres (`delatable`, `MarcaDelatora`, montaje): mandan los de `main`.
- La llamita entre rendijas puede no verse con la cámara ortográfica: ajustar huecos y luz, y enseñarlo.

## Preguntas abiertas

- (Ninguna.)

## Historial

- 2026-12-22 — creada.
- 2026-12-22 — en curso. Por orden de Álvaro se adelantan zarzas, tablones y hoyo sin los dormidos, que esperan a
  `t5-tabas-vigia`; no se cierra hasta tenerlo todo. Ajustes: en llano no hay ataque en caída (solo desde `roca_hoyo`);
  la tercera vasija pasa a (65,8, 49,0) porque la pared este la tapaba; con las tablas enteras las vasijas existen
  pero están inactivas y de la llamita solo se ve la luz.
- 2026-12-22 — implementada, con los dos dormidos tras traer `main`. Ajustes: el fuego de la zarza sale en corro para
  que se vea lo que asoma; el dormido asoma casi todo el torso (la maraña tapa la mitad de abajo); la segunda vasija
  pasa a (67,4, 48,7) porque la pared este la tapaba. Falta que Álvaro valide CA11 jugando.
