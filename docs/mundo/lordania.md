# Lordania: el mapa del mundo

- **Estado:** v1, base para ir refinando. No es el diseño final.
- **Fecha:** 13-12-2026.
- **Mapa:** `docs/mundo/mapa_lordania.png`. Se regenera con `docs/mundo/mapa_mundo.py`, que es su fuente: los
  cambios se hacen en el script, no en el PNG. Las celdas que cita esta guía («H7») son las de la cuadrícula del mapa:
  columnas de la A a la N y filas del 1 al 10. El mapa es un esquema y no está a escala.
- **Nombres:** todos provisionales.
- **Relacionados:**
  - `diseno/poblados.md` (proyecto): aldeas, estatua, memorial, esperanza, extraviados y final;
  - `docs/niveles/tutorial_01.md`: el primer tramo del Bosque Profundo.

---

## 0. En pocas líneas

Lordania es un reino caído en la magia oscura, levantado sobre las ruinas de los **drazgos**, un pueblo antiguo. El
caballero sale del **Bosque Profundo** al **poblado de refugiados**, el primer lugar con una estatua de la diosa, y
desde allí va abriendo el reino enclave a enclave.

Cada **enclave** tiene dos partes:
- una **aldea**, con su estatua;
- una **mazmorra**, donde están su gente extraviada, su jefe y un **noble** de la corte.

Al rescatarlo, el noble vuelve al poblado, que se va convirtiendo en la **corte en el exilio**. Al final esperan
**Galen Lorian**, la capital caída, y su **castillo**, con el rey y la reina.

La estructura es lineal, con una sola bifurcación:

> Bosque → Poblado → **Catedral** → (**Atalaya** y **Cementerio**, en cualquier orden) → Ruta de montaña →
> **Silvafauces** → Aldea Rume → **Centinelas** → Paso de montaña → **Galen Lorian** → **Castillo**

---

## 1. Decisiones (Álvaro, 13-12-2026)

| # | Qué | Cómo queda |
|---|---|---|
| M1 | Qué es completar un enclave | Vencer a su jefe y rescatar a su noble; eso abre lo siguiente. Restaurar la aldea es opcional y cuenta para el final |
| M2 | Qué cierra los caminos | **El Aullido**, una ventisca maldita que sale de la catedral, cierra el paso del fiordo y el del valle; amaina al caer la Catedral. La princesa y el príncipe guardan cada uno **un sello**, y hacen falta los dos para abrir las **puertas de piedra**, que forman parte de las ruinas drazgas |
| M3 | Silvafauces | Obligatorio: su NPC solo enseña a abrir la puerta rúnica cuando has salvado a su gente. Orden fijo: Silvafauces → Centinelas |
| M4 | La puerta del castillo | Una llama por cada noble rescatado más la estatua de Galen Lorian. En la práctica las llamas se cumplen siempre (todos los nobles son obligatorios), pero una secuencia las enciende para dar sensación de progreso |
| M5 | El tramo final | Aldea Rume → Bosque de los Centinelas → Paso de montaña → Galen Lorian (donde está la estatua que abre el castillo) → Castillo. Galen Lorian se explora libremente, sin orden fijo |
| M6 | Viaje | Viaje rápido entre estatuas, con atajos: «la diosa te lleva donde hay esperanza» |
| M7 | Geografía | La propuesta del mapa. Condición: desde el bosque se llega al poblado, y solo atravesándolo se llega al cruce |
| M8 | El cementerio | Una bahía cerrada con un remolino que lleva siglos arrastrando barcos de todas las épocas |
| M9 | Zonas de conexión | Zonas de combate cortas, cada una con su memorial, donde están los puntos de rescate del poblado. Al Bosque Profundo se puede volver, ya agotado |
| M10 | Los nobles rescatados | Van al poblado: la corte en el exilio |
| M11 | Duración | 8–12 h |
| M12 | Los drazgos | Una raza antigua sobre la que se levantó Lordania. Sus ruinas aparecen por todo el reino |
| M13 | La demo | No se toca: va a continuación del tutorial y es parte del juego final (§7) |
| — | Jefes; papel de los personajes ya modelados | Por definir más adelante (§9) |

---

## 2. Reglas del mundo

### 2.1 Completar un enclave
- Se completa al **vencer a su jefe y rescatar a su noble**, y eso abre el siguiente paso (§3).
- **Restaurar la aldea** (`poblados.md` §4.9, D8) no abre nada: es opcional y cuenta para el final (§4.10).
- Cuentan para el final las **seis aldeas con vecinos**: poblado, Catedral, Atalaya, pueblo pesquero, Silvafauces y
  aldea rume. Galen Lorian no cuenta, porque no tiene vecinos.

### 2.2 Viaje: «la diosa te lleva donde hay esperanza»
Lo decidido es el viaje entre estatuas. Lo demás es **propuesta**, a afinar en su SPEC:
- Se viaja **desde una estatua a otra**; los memoriales solo sirven para reaparecer (`poblados.md` §4.4).
- **Destino:** una estatua ya visitada cuya aldea esté **amistosa**. Ni a una aldea hostil o en recelo, ni desde ella:
  «allí no queda esperanza». Así, agredir una aldea la saca de la red de viaje hasta reconciliarte con ella, lo que
  refuerza el pilar «eres la esperanza de la gente».
- **Galen Lorian** está siempre en la red una vez visitada: no tiene vecinos, ni estados.
- La red tiene **siete estatuas** (§5).

### 2.3 Atajos
- **Cada mazmorra** abre al menos un atajo de vuelta a su aldea o a su memorial, como el ascensor del Santuario de
  Enlace del Fuego. En el mapa son las flechas cian.
- **Cada zona de conexión** se acorta después de cruzarla la primera vez: una puerta que se abre desde el otro lado,
  un puente que se baja.

### 2.4 La corte en el exilio
- Cada noble rescatado llega solo al poblado y se instala en su sitio (una tienda o un pabellón). Antes del castillo
  hay **cinco**: obispo, princesa, príncipe, capitán y herborista.
- Qué aporta cada uno: por definir (§9).
- **Idea:** un pebetero por noble en el poblado, que se enciende cuando llega. Anticipa las cinco llamas de Galen
  Lorian.
- **Consecuencia:** el poblado tiene que reservar cinco sitios cuando se rehaga (tarea `aldea-v2` de
  `poblados.md`). Queda anotado; la demo no se toca ahora.

### 2.5 Los drazgos
Son una raza antigua, mezcla de elfos y orcos, sobre la que se levantó Lordania. Sus ruinas son la capa más antigua del
mapa:
- las **ruinas drazgas** del Bosque Profundo (el tutorial);
- la **calzada drazga**, que sube desde esas ruinas, pasa bajo el poblado y llega al **cruce**, una plaza drazga;
- las **puertas de piedra** al pie de la cordillera, al final de esa calzada. Son una extensión de las mismas ruinas
  del tutorial, y se ven cerradas desde el cruce desde el principio;
- **propuesta:** los **cimientos** de Galen Lorian, como uno de sus barrios;
- además, restos sueltos por todo el reino (los cuadraditos del mapa).

Su símbolo es una luna creciente con la llama de Elanda dentro. El lenguaje visual y el kit de piezas: `../drazgos.md`.

### 2.6 El Aullido
- Es una **ventisca maldita** que baja de la catedral y cierra con nieve y niebla el paso del fiordo y el del valle. Se
  ve desde el cruce.
- Al caer la Catedral amaina, y se abren los dos caminos.
- **Propuesta:** el Aullido es también lo que retiene a los refugiados: no tienen por dónde irse.

---

## 3. Progresión

| # | Zona | Se abre cuando… | Qué lo cierra | Al completarla |
|---|---|---|---|---|
| 1 | Bosque Profundo | Inicio | — | Vences al mago negro y llegas al poblado |
| 2 | Poblado de refugiados | Sales del bosque | — | Llegas al cruce (solo a través del poblado) |
| 3 | Camino de la tundra | Siempre abierto | — | Llegas a la Catedral |
| 4 | Catedral del Aullido | — | — | **Amaina el Aullido**: se abren 5 y 7 |
| 5 → 6 | Camino del fiordo → Atalaya Onírica | Cae la Catedral | El Aullido | Primer sello (princesa) |
| 7 → 8 | Valle y cueva → Cementerio de Barcos | Cae la Catedral | El Aullido | Segundo sello (príncipe) |
| 9 | Ruta de montaña | Tienes los **dos sellos** | Las puertas de piedra drazgas | Llegas a los Silvafauces; se ven la puerta rúnica y el camino real cortado |
| 10 | Región de los Silvafauces | — | — | Un NPC te enseña a abrir la **puerta rúnica** |
| 11 | Aldea Rume | Sabes abrir la puerta | La puerta rúnica de anillos | — |
| 12 | Bosque de los Centinelas | — | — | Se abre la salida norte, hacia el paso |
| 13 | Paso de montaña | Completas los Centinelas | — | Llegas a Galen Lorian |
| 14 | Galen Lorian | — | — | Secuencia de las cinco llamas + estatua: **se abre la puerta del castillo** |
| 15 | Castillo de Galen Lorian | Llamas + estatua | La puerta del castillo | Final: rey y reina; cuentan las aldeas restauradas |

- **Cierre permanente:** el **camino real** de la ruta de montaña a Galen Lorian está cortado por un derrumbe. Por eso
  hace falta el camino secreto a través de la montaña oculta.

---

## 4. Las zonas

### 1 · Bosque Profundo — tutorial (G8–K10)
- **Tramos:**
  - el bosque (ya hecho: tutorial 01);
  - las ruinas drazgas;
  - la pelea con el mago negro;
  - la entrada al poblado.
- Sin estatua. Conserva sus checkpoints y sus reglas (`poblados.md`, D19).
- **Después:** se puede volver, ya agotado: sin jefe y, como mucho, algún secreto.

### 2 · Poblado de refugiados — primer núcleo (H7)
- Es **la demo actual, tal cual**: el poblado y sus alrededores. Sus ruinas, arena y cripta son las zonas aledañas que
  no llevan a otro enclave, y en ellas están los puntos de rescate (`poblados.md` §4.12). La sala del trono es el
  probador de personajes y no está en el mapa.
- **Estatua:** la primera. Memorial a la entrada.
- **El cruce,** al norte, en H6: una plaza drazga de la que salen cuatro caminos (tundra, fiordo, valle y ruta de
  montaña). Solo se llega a él atravesando el poblado.
- Crece con la corte en el exilio (§2.4).

### 3 · Camino de la tundra — conexión (H6–L6)
- Sube a la meseta helada. Es el único camino abierto al empezar.
- Un memorial y uno o dos puntos de rescate del poblado.

### 4 · Catedral del Aullido — enclave (L5–M6) · Obispo
- **Aldea:** en la falda del monte, con gente del clero. Estatua.
- **Mazmorra:** la catedral, en la cima. El monte recuerda al Mont-Saint-Michel, pero sin agua alrededor; se sube por un
  camino en espiral.
- Al caer la catedral, **amaina el Aullido**.
- **Atajo:** de la cima a la aldea.

### 5 · Camino del fiordo — conexión (E6–H6)
- Cerrado por el Aullido hasta que cae la Catedral.
- Bosque de pinos y costa recortada.

### 6 · Atalaya Onírica — enclave (D5–E6) · Princesa
- **Pueblo:** pequeño, al pie de una gran torre al estilo de Rapunzel, en el fondo del fiordo. Estatua.
- **Mazmorra:**
  - se trepa la torre;
  - arriba duerme la princesa, como la bella durmiente;
  - al intentar despertarla, el caballero entra en **su pesadilla**: una versión retorcida de la torre, y allí
    están los extraviados del pueblo.
- La princesa guarda **el primer sello**.

### 7 · Valle y cueva — conexión (E8–G7)
- Cerrado por el Aullido hasta que cae la Catedral.
- Un valle que baja hacia la costa y una cueva bajo los acantilados que sale a la bahía.

### 8 · Cementerio de Barcos — enclave (C8–E10) · Príncipe
- **Pueblo pesquero:** a la salida de la cueva, en la orilla de la bahía, a la entrada del cementerio. Tiene un aire a
  Malaz (*Malaz: El Libro de los Caídos*). Estatua.
- **Mazmorra:**
  - una bahía cerrada con un **remolino** que lleva siglos arrastrando barcos de todas las épocas: drakkars,
    trirremes, carracas…;
  - sus pecios forman el recorrido, como el cementerio de trenes de *Final Fantasy VII*;
  - aquí están los extraviados del pueblo.
- El príncipe guarda **el segundo sello**.

### 9 · Ruta de montaña — conexión (G4–H5)
- Empieza en las **puertas de piedra drazgas** (H5), al pie de la cordillera; se abren con los dos sellos.
- Sube a una bifurcación (G4):
  - al oeste, los Silvafauces;
  - al este, la montaña oculta, con la puerta rúnica cerrada;
  - al norte, el camino real a la capital, **cortado** por un derrumbe.

### 10 · Región de los Silvafauces — enclave (D2–F5) · Capitán de la guardia real
- **Paisaje:** tierras rojas y secas al noroeste, detrás de las montañas del fiordo, que frenan la lluvia.
- **Aldea:** como Durotar (*World of Warcraft*). Estatua.
- **Los Silvafauces:** humanoides de gran tamaño, con rasgos de grandes felinos, osos y lobos. Su aldea va a otra
  escala (§8).
- **Mazmorra:** la montaña, el pico rojo (D3).
- Al salvar a su gente, un NPC te enseña a abrir la **puerta rúnica**.

### 11 · Aldea Rume — dentro de la montaña oculta (I4)
- Se entra por la **puerta rúnica**, con forma de anillos concéntricos (I4).
- **Los rumes:** un pueblo entre elfos y enanos. Su aldea recuerda a Guadosalam (*Final Fantasy X*). Estatua.

### 12 · Bosque de los Centinelas — mazmorra (J3) · Herborista
- Un **bosque dentro de una cueva**, en la montaña oculta.
- Aquí están los extraviados rumes.
- Al completarlo se abre la salida norte, hacia el paso.

### 13 · Paso de montaña — el camino secreto (J2–J3)
- Baja desde la montaña oculta hasta Galen Lorian, rodeando el camino real cortado.
- Corto. Es el primer vistazo de la capital.

### 14 · Galen Lorian — la capital caída (H1–M2)
- **Lo que es:** la gran capital de Lordania, caída en la magia oscura.
- **Estatua:** no tiene vecinos, así que su estatua no tiene estados. Siempre acepta esperanza, y siempre se puede
  viajar a ella.
- **Exploración libre** (propuesta de estructura):
  - la **plaza de la diosa** en el centro (J1);
  - tres o cuatro barrios, uno de ellos los **cimientos drazgos**, que se recorren en cualquier orden;
  - atajos entre los barrios.
- **La secuencia, en la plaza:**
  - se encienden una a una las **cinco llamas** de los nobles rescatados;
  - la estatua pide su esperanza (coste propuesto: 15, frente a 10 de las demás);
  - al llenarla, se abre la **puerta del castillo**: el puente hacia el risco.

### 15 · Castillo de Galen Lorian — mazmorra final (M1–N2) · Rey y Reina
- Sobre un risco al noreste de la ciudad, unido a ella por un puente. Sin estatua.
- Aquí se salva al rey y a la reina.
- Final: cuenta las aldeas restauradas (`poblados.md` §4.10).

---

## 5. Estatuas (la red de viaje)

| Estatua | Celda | Notas |
|---|---|---|
| Poblado de refugiados | H7 | La primera |
| Aldea de la Catedral | L6 | |
| Pueblo de la Atalaya | E6 | |
| Pueblo pesquero | E9 | |
| Aldea silvafauz | E4 | |
| Aldea rume | I4 | Dentro de la montaña |
| Galen Lorian | J1 | Sin vecinos: siempre en la red |

- **Memoriales:** uno fuera de cada aldea, junto a su entrada (`poblados.md` §4.4). Además, al menos uno en cada zona
  de conexión, en cada mazmorra antes del jefe y a la llegada a Galen Lorian y al castillo. En el mapa su posición es
  orientativa.

---

## 6. Duración y tamaño (orientativo)

La duración es la de una primera partida por el camino principal, con sus muertes. Las áreas son escenas o tramos
jugables del tamaño de una zona del tutorial.

| # | Zona | Duración | Áreas |
|---|---|---|---|
| 1 | Bosque Profundo | 25–35 min | Tutorial 01 + 2 (ruinas drazgas, pelea del mago) |
| 2 | Poblado de refugiados | 25–40 min | La demo |
| 3, 5, 7 | Caminos de la tundra, del fiordo y del valle | 10–20 min cada uno | 2 cada uno |
| 4, 6, 8, 10 | Catedral, Atalaya, Cementerio, Silvafauces | 50–65 min cada uno | Aldea + 4–6 de mazmorra + jefe |
| 9 | Ruta de montaña | 20–30 min | 2–3 |
| 11 + 12 | Aldea Rume + Bosque de los Centinelas | 55–75 min | Aldea + 4–5 + jefe |
| 13 | Paso de montaña | 15–20 min | 1–2 |
| 14 | Galen Lorian | 60–90 min | Plaza + 3–4 barrios de unas 3 áreas |
| 15 | Castillo | 45–60 min | 5–6 + jefe final |
| | **Total** | **≈ 9,5 h (8–11 h)**, y restaurar aldeas y secretos añade ≈ 1 h | **≈ 70 áreas** |

---

## 7. Lo que ya existe en el repo

- **Tutorial 01** («El campamento caído»): el primer tramo del Bosque Profundo. Faltan las ruinas drazgas, la pelea con
  el mago negro y la entrada al poblado.
- **La demo:** el poblado de refugiados y sus alrededores. Hoy, el tutorial acaba en «Continuará…» y carga la demo.
- **Ya modelados:** la estatua de la diosa, el rey y la reina (con sus versiones corrompidas) y el mago negro (sin
  pelea aún). El papel de los demás personajes ya modelados queda pendiente (§9).

---

## 8. Riesgos y notas técnicas

- **Volumen.** Unas 70 áreas es mucho para producir por código. Propongo un **kit por bioma** que se reutilice en todas
  las áreas de ese bioma: tundra, fiordo, bahía con pecios, tierras rojas, bosque en cueva, ciudad y castillo. Y
  construir en orden de juego.
- **Guardar la partida.** Un mundo con varios enclaves exige guardar en disco (`poblados.md`, tarea 15) antes del
  segundo enclave. `EstadoJuego` también tendrá que recordar:
  - las estatuas visitadas;
  - los sellos;
  - los nobles rescatados;
  - los atajos abiertos.
- **Verticalidad en isométrico.** La torre de la Atalaya y el monte de la Catedral suben mucho, y la cámara isométrica
  tapa lo que queda por encima. Propongo rampas o espirales por fuera, y las plantas del interior como áreas aparte.
- **El bosque en una cueva** no tiene cielo: necesita su propia iluminación (la luz de los Centinelas).
- **La escala de los Silvafauces.** Sus puertas y casas deben ser 1,5–2 veces más grandes, y sus aldeanos serán un
  modelo nuevo, más grande, con otra cápsula de colisión.
- **Galen Lorian «inmensa».** La sensación de tamaño se consigue con vistas y fondos, no con metros jugables. Además,
  sin navmesh (`poblados.md` §1) no hay multitudes que caminen por la ciudad.
- **Viaje rápido.** Implica cargar la escena de la estatua de destino y colocar allí al caballero. Encaja con escenas
  separadas por zona unidas por pasos, como en *Tunic*.

---

## 9. Pendientes

| # | Qué | Propuesta |
|---|---|---|
| P1 | Jefe de cada zona y su relación con el noble | Por definir |
| P2 | Papel de los personajes ya modelados (alto sacerdote, curandero, hechicero oscuro) y si el mago negro reaparece | Por definir |
| P3 | Qué aporta cada noble en la corte en el exilio | Por definir |
| P4 | Qué hay en Galen Lorian además de la estatua | Barrios en cualquier orden, con su minijefe y atajos entre ellos |
| P5 | Coste de la estatua de Galen Lorian | 15 |
| P6 | Detalles del viaje | Desde una estatua; destino visitado y amistoso; Galen Lorian, siempre |
| P7 | Cómo se abre la puerta rúnica | Las instrucciones del NPC silvafauz, quizá un pequeño puzle de anillos |
| P8 | Nombres definitivos (zonas, caminos, el Aullido) | — |

---

## Historial

- **13-12-2026, v1:** primera versión con las respuestas de Álvaro (M1–M13): mapa base, progresión, viaje, corte en el
  exilio, drazgos, duración y pendientes.
