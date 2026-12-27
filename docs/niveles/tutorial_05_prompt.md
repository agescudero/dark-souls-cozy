# Tarea: tutorial 05, «El Descenso de los Caídos» (del mirador al poblado)

Vas a construir en Godot el tramo que sigue al mirador: la bajada por el monte hasta las puertas del poblado de refugiados. Este documento es la especificación. Los números ①–⑭ del mapa son los *beats* de §4 y las coordenadas coinciden con las de la imagen.

| Archivo (en `docs/niveles/`) | Qué es |
|---|---|
| `tutorial_05_mapa.png` | Mapa cenital completo |
| `tutorial_05_mapa_norte.png`, `_centro.png`, `_sur.png` | El mismo mapa, ampliado en tres trozos |
| `tutorial_05_nivel.json` | La fuente del mapa, con todas las coordenadas |
| `tutorial_05_tareas.md` | El reparto en tareas, con la petición de cada una para `/game-refine` |

## 0. Antes de tocar nada

1. Sigue el protocolo de `CLAUDE.md`. Fichas que vas a necesitar, según la tarea: `mundo_continuo`, `enemigos`, `sigilo`, `proyectiles`, `defensa`, `combate_ataque`, `movimiento`, `memorial`, `vida_muerte_reaparicion`, `vista_arcana`, `curacion_y_esperanza`, `objetos_y_oro` y `camara_y_fijado`.
2. **Reutiliza lo que existe, sin cambiarlo:** la bola del bastón (radio 1,5 m; quita 2, o 1 si la para un escudo), el escudo de los esqueletos, la muerte tipo Souls, el memorial, `ConjuntoArcano`, `DirectorDisparos`, `FLANQUEAR`, los dormidos, las vasijas y las llamitas. §5 dice qué es nuevo.
3. Cada tarea de `tutorial_05_tareas.md` pasa por `/game-refine` → `/game-implement` → `/game-commit`, y su SPEC cita las secciones de este documento que cubre.
4. GDScript con tipos. Cuando uses por primera vez un concepto de Godot, explícamelo en dos o tres líneas, con su equivalente en Java si lo tiene.
5. Si al implementarlo cambias algo del diseño, actualiza este documento y el JSON.

## 1. Intención

El caballero acaba de ver Lordania entera y ahora tiene que bajar hasta ella. La ladera es más abierta que el bosque del principio, pero sus muertos no descansan: vigilan, tienden emboscadas y pelean juntos. El jugador llega con todo aprendido (escudo, voltereta, devolver el fuego, túnica) y aquí lo combina. Lo nuevo es **la altura**: saltar, caer sobre alguien, tomar la posición de quien te dispara, soltar un tronco cuesta abajo.

Hay dos picos. **El ejército** (⑨) es para disfrutar: dieciséis espadachines que te rodean, a los que ir mermando a espada o a fuego. **El muro de escudos** (⑬) es un reto de verdad. Entre los dos hay un respiro largo, con el zarzal y el refugiado. La bajada acaba en silencio, con las luces del poblado al lado.

Tono «dark souls cozy»: travieso y melancólico, nunca gore. Los esqueletos tienen vida propia: juegan a las tabas y se asustan.

**Colores:** blanco puro, solo la esperanza; turquesa `#5FE3D0`, lo arcano; naranja con halo violeta, el fuego de los magos; luces cálidas, el poblado.

## 2. Coordenadas, alturas y cámara

- **Coordenadas locales del tramo 5**, en metros. X = este, Z = sur (−Z = norte, arriba en el mapa), Y = arriba. El dibujo mide 84 × 190 m.
- **En pantalla,** el norte queda arriba a la derecha y el este, abajo a la derecha: todo el recorrido lleva hacia la esquina superior derecha, donde estará el poblado.
- **En el mundo: X = x + 184 y Z = z − 295.** Desde el tramo 4: x₅ = x₄ + 4 y z₅ = z₄ + 180. La bajada del tramo 4, (16, 5,5), es aquí (20, 185,5).
- **Tramo nuevo:** `TramoDescenso` («Tramo5»), con `MapaDescenso` de datos puros y su prueba unitaria. Se cuelga de `NivelTutorial` con desplazamiento (184, 0, −295) y va el último de la lista.
- **Ojo con el dueño de las celdas:** el dibujo del tramo 4 (`MapaSello.MAPA`, 48 × 46 m) cubre aquí de x = 4 a x = 52 y de z = 180 a z = 226, así que se quedaría con las celdas de la entrada. Recórtalo o resuélvelo en el compositor. El camino de entrada empieza en x = 21 para solaparse 1 m con la bajada.
- **La panorámica del mirador** oculta los demás tramos mientras dura: comprueba que también oculta este.

### Alturas

| Zona | Y |
|---|---|
| Entrada | de +11,5 a +11 |
| Claro del caído | +11 |
| Bancales A / B / zanja / C | +10,2 / +9,4 / +8,5 / +9 |
| Cornisa / corrillo | +9 / +7,2 |
| Barranquera | de +7,2 a +6 |
| Campo de los troncos | de +6 (oeste) a +5,2 (este) |
| Terraplén e isla arcana | +9 |
| Paso y explanada del ejército | de +5,2 a +4,6; la explanada baja hasta +3,6 al norte |
| Vado (las dos orillas) / agua | +2,8 / +1,8 |
| Zarzal / hoyo | +2,2 / +0,8 |
| Rellano del muro / senda alta / retaguardia | +2 / +4,4 / +1,4 |
| Último recodo | de +1,4 a 0 |

### La cámara manda en el relieve

Hasta ahora siempre se subía alejándose de la cámara. Aquí se baja hacia el norte, así que lo que dejas atrás queda **entre la cámara y tú**. Con 35° de inclinación, un escalón de altura h tapa unas 1,4 × h m de suelo por detrás.

- **Los desniveles grandes caen al este:** la pared se ve entera. En el mapa, los dientes de la línea amarilla señalan el lado bajo.
- **Hacia el norte, solo rampas** de 12° como mucho.
- **Al sur y al este de lo pisable,** nada de más de 1 m de alto. El talud alto de la garganta va solo al oeste.
- La vista ortográfica aplana las cuestas suaves. La bajada se tiene que leer por otras cosas: los bancales, el arroyo que corre en tu misma dirección, los árboles inclinados ladera abajo y los troncos que ruedan.

### Saltos

- El salto sube 1,0 m y, a 3,8 m/s, mide unos **1,9 m de largo en llano**. En carrera mide lo mismo (`Jugador._saltar`).
- **Todo hueco obligatorio mide 1,5 m o menos** y todo escalón que haya que subir, 0,9 m o menos.
- **Lo que se baja de golpe se vuelve a subir saltando riscos** (plataformas y pilares de roca), nunca por un camino o una
  rampa paralelos al desnivel: el jugador no entendería qué le aporta uno u otro para bajar (decisión de Álvaro, 22-12-2026;
  vale para cualquier nivel). Por eso no existen la rampa de servicio ni la de la cornisa que dibuja el mapa; en la
  cornisa hay dos pilares, a +7,8 en (40,4, 151,5) y a +8,4 en (38,7, 151,5).
- **El terreno es una rejilla de 0,5 m:** un escalón de 1 m saldría como una rampa de 63°. Haz los cortes con cajas de roca de cara vertical, como el muro de contención del tramo 2. **Prueba primero uno solo**, con el salto y con un esqueleto parado en el borde, antes de hacer los demás.
- **Ajustes del greybox** (`t5-greybox`; mandan sobre §3 y sobre el JSON; los datos reales, en `MapaDescenso`): la zanja
  a +8,5 (desde +8,4 el salto de vuelta era de 1 m); el campo de los troncos llega hasta el pie del terraplén (x = 36,5);
  la senda alta se une a la garganta por un rellano (x 56,2–58,5, z 13,6–15,4) con pared en x = 56,9; las rocas de la
  senda a +2,8 y +3,6 (la segunda, de 2 × 2,4 m); hay pared de roca al pie de la senda (z = 23,5).

### Límites

- Bosque y ladera con pared invisible, como en los demás tramos, pero con los árboles más separados: es una zona arbolada, no un bosque cerrado. Ningún árbol entre la cámara y lo pisable (`tapa_lo_pisable()`).
- **El arroyo** no se cruza, salvo en el vado: (22, 150) → (25, 134) → (27, 120) → (27, 108) → (30, 94) → (33, 80) → (39,5, 69,5), con 2,2 m de ancho; el remanso del vado, (39,5, 69,2) → (45, 68,5) → (52, 67,8), con 5,4 m; y la salida al este, (52, 67,8) → (66, 70) → (84, 75), con 2,6 m.

## 3. Zonas

| Zona | Geometría | Función | Intensidad |
|---|---|---|---|
| **Z21 El caído** | Entrada: camino de 3 m (21, 185,5) → (13, 185,5) → (10, 180). Claro de 6 m de radio con centro en (11, 173) | Título y memorial | baja |
| **Z22 Bancales** | A: (15, 175), (21,5, 174), (21,5, 164), (16, 164), (14, 168). B: (21,5, 174), (27,5, 172), (27,5, 163), (21,5, 164). Zanja: (27,5, 172), (30,5, 171), (30,5, 162,5), (27,5, 163). C: (30,5, 171), (36,5, 169), (36,5, 160), (30,5, 162,5). | Aprender a saltar | baja |
| **Z23 Cornisa y corrillo** | Paso de 4 m (34, 162) → (34, 155). Cornisa: (31, 157), (38, 157), (38, 149), (31, 149). Corrillo: (38, 157), (48, 155,5), (49,5, 148), (38, 147). Pilares de vuelta a +7,8 en (40,4, 151,5) y +8,4 en (38,7, 151,5) | Caer sobre alguien | media |
| **Z24 Barranquera** | Camino de 3 m (47, 149) → (48,5, 142) → (45, 136) → (46, 129) | Persecución o emboscada | media-alta |
| **Z25 Campo de los troncos** | Campo: (40, 130), (52, 130), (58, 124), (58, 114), (46, 112), (40, 114). Terraplén: (30, 129), (37, 129), (37, 112), (30, 112). Pie de las rocas: (36, 112), (36, 108), (45, 108,6), (45,5, 113) | Cruzar bajo el fuego y tomar la altura | alta |
| **Z26 Isla arcana** | Puente de 2,5 m (30,5, 120) → (24, 120). Isla: (15,5, 114), (20,5, 114), (24, 117,5), (24, 122,5), (20,5, 126), (15,5, 126), (12, 122,5), (12, 117,5) | Secreto | respiro |
| **Z27 El ejército** | Paso de 5 m (55, 116) → (58, 109) → (54, 103). Explanada: (36, 102), (54, 105), (57, 100), (56, 86), (50, 82), (38, 83), (34, 90) | Primer pico y memorial | muy alta |
| **Z28 El vado** | Bajada de 4 m (42, 84) → (42, 77). Orilla sur: (40, 77), (50, 78), (51, 73), (41, 72). Orilla norte: (38, 64), (54, 65), (55, 57), (39, 56). | Saltar bajo el fuego | media |
| **Z29 Zarzal** | Paso de 4 m (53, 61) → (59, 57) → (60, 50). Claro de 6,5 m de radio con centro en (62, 44). Hoyo: (64, 47,5), (69, 47,5), (69, 51,5), (64, 51,5). Paso de zarzas de 2,5 m (67,5, 44) → (74, 43). Rincón del refugiado: 3,2 m de radio con centro en (76,5, 42,5) | Respiro y secretos | baja |
| **Z30 El muro** | Umbral de 4 m (61, 38,5) → (60, 33). Rellano: (54, 33), (66, 33), (67, 26), (65, 22), (55, 22), (53, 26). Garganta de 4 m (60, 23) → (60, 12). Retaguardia: (54, 13), (66, 13), (66, 7), (54, 7). Pie de la senda: (49, 30,5), (54, 30,5), (53,2, 23,5), (49, 23,5). Senda alta de 2 m (51,8, 22,2) → (55,4, 19) → (55,8, 15) | Segundo pico, el reto | muy alta |
| **Z31 Último recodo** | Camino de 4 m (60, 8) → (62, 4) → (62, 0) | Calma | baja |

**Zonas de enemigos** (`zona_en()`): `t5_caido` (el claro, sin enemigos: es la zona del memorial), `t5_corrillo` (cornisa y corrillo), `t5_barranquera`, `t5_troncos` (campo, pie de las rocas y terraplén), `t5_ejercito` (explanada), `t5_vado` (las dos orillas y las piedras), `t5_zarzal` (claro) y `t5_muro` (rellano, pie de la senda, senda alta, garganta y retaguardia). El resto no es de nadie. La isla tampoco: desde ella no se pelea.

**Enemigos: 40.** Todos con su vida de siempre: 3, los magos 2.

| Zona | Espada | Escudo | Arquero | Mago |
|---|---|---|---|---|
| Corrillo | 2 | | | |
| Barranquera | 1 vigía + 3 dormidos | | | |
| Campo de los troncos | 2 leñeros | 1 | 2 | |
| Ejército | 16 | | | |
| Vado | | 1 | | 2 |
| Zarzal | 2 dormidos | | | |
| Muro | | 3 | 4 | 1 |
| **Total** | **26** | **5** | **6** | **3** |

Todos sortean esperanza al morir y vuelven con `ReinicioMundo`, como en el resto del juego; el ejército, solo mientras no lo hayas vencido (⑨). **Ojo:** en el tutorial el sorteo está apagado, así que cada encuentro tiene que poner `suelta_esperanza = true`.

## 4. Recorrido beat a beat

### ① El título, en (17, 185,5)
- **Trigger** en la línea x = 17, de z = 184 a z = 187, una vez por partida (`EstadoJuego.titulo_descenso_visto`).
- Aparece «El Descenso de los Caídos» con `RotuloZona` (§5.1), sin parar el juego ni quitar el control.
- El camino sale al oeste y gira al norte. El monte se abre: más cielo, viento y, muy abajo, hacia la esquina superior derecha de la pantalla, el primer puñado de luces cálidas entre los árboles.
- **Se quita el `FinProvisional` del tramo 4.** El «Continuará…» pasa a ⑭.
- Para qué: deja claro que empieza otro capítulo.

### ② El caído, en (8,5, 172)
- El **cuerpo de un caballero** con capa y penacho **verde musgo** (`#4F5D33`), bajo un haz de luna en (8,5, 172). Es un memorial de los de siempre, con la cinta de su color: id `descenso`. No hay enemigos en su zona, así que se puede formar nada más llegar.
- Para qué: el punto de reaparición de la primera mitad del tramo.

### ③ Los bancales, en (29, 166,6)
- Del claro al bancal A se bajan 0,8 m, y otros 0,8 m hasta el B.
- Después hay una **zanja** de 3 m de ancho y 1 m de hondo, con un **tronco caído** que la cruza en (29, 166,6). Se puede pasar por el tronco, o bajar a la zanja y subir de un salto al C (0,6 m).
- En el bancal C, una vasija con oro en (33,6, 166,3) y luciérnagas en (33, 167).
- Se vuelve saltando los mismos bancales: no hay camino paralelo.
- Sin enemigos ni textos. Para qué: aprender qué se baja y qué se salta donde fallar no cuesta nada.

### ④ La cornisa y las tabas, en (41,2, 152,8)
- En el corrillo, **dos espadachines** en (40,6, 154) y (42, 152,8) juegan a las tabas: están **desprevenidos** (sigilo encendido), frente a frente, y cada 3–5 s uno lanza y el otro protesta con un chasquido.
- La cornisa está 1,8 m más alta, justo al oeste, bajo un haz de luna en (36, 156). Saltando desde el borde, x = 38, el caballero cae a unos 2,5 m: encima de ellos.
- **Están distraídos** (§5.2): con el oído normal oirían trotar al caballero por la cornisa, a 4,25 m, y se perdería la sorpresa.
- **El ataque en caída es furtivo:** 2 de daño × 2. Mata al que acierta. El ruido de aterrizar no puede alertarlos antes de que entre el golpe.
- Todos bajan por la cornisa: se les cae encima.
- Para qué: enseña que la altura es un arma y regala una sonrisa antes del primer susto.

### ⑤ El vigía y su cuerno, en (48,2, 143)
- **V**, un espadachín, vigila en (48,2, 143), mirando al corrillo. El **cuerno** cuelga de un poste en (45,7, 131), junto a una antorcha en (47,4, 130,4).
- **Trigger** en la línea z = 149, de x = 45,4 a x = 48,6: V da un respingo («!») y **corre al cuerno** a 2,6 m/s por (48,2, 143) → (45, 136) → (45,7, 131,6). Tarda unos 4,7 s, y 0,8 s más en tocarlo.
- **Tres dormidos** en el pasillo: (47,4, 139,4), (44,4, 136,4) y (46,3, 133,2).
  - Si V toca el cuerno, los tres se alzan a la vez (1,5 s) y el caballero, que venía persiguiéndole, queda en medio.
  - Si V muere antes, siguen dormidos hasta que se reinicie el mundo.
- **Con la túnica puesta** se ven bajo tierra, en turquesa (§5.3).
- Se le alcanza corriendo (con coraza y escudo, 3,7 m/s: justo) o con una bola. Andando al trote con la armadura (2,7 m/s), no. Si le hieren y no muere, sigue corriendo.
- Para qué: el señuelo es también un aviso. Premia mirar y ser rápido.

### ⑥ El campo de los troncos, en (46, 125)
- Un campo abierto de 18 m, en cuesta hacia el este. Al oeste, el **terraplén**, 3 m más alto, con un brasero en (31,5, 127).
- **Trigger** en la línea z = 130, de x = 44,5 a x = 47,5: empieza el acoso.
- **A1** (35,6, 127,3), **A2** (35,6, 118), **A3** (35,6, 122,5) y **A4** (34, 113,8), arqueros, con `DirectorDisparos` por turnos: una flecha cada 1,25 s en total (menos al caer arqueros).
- **L1** (34,4, 125) y **L2** (34,4, 120), espadachines leñeros, sueltan **troncos** desde (36,3, 125) y (36,3, 120): cada uno uno cada 1,7 s por su calle, a contratiempo, con 0,8 s de aviso. El primero lo tira **el de la calle en la que está el caballero o a la que va** y aguarda (1,5 s como mucho) a que, a su paso, el caballero vaya a coincidir con él. Ruedan hacia el este por las calles z = 125 y z = 120, hasta x = 57. **Se saltan.**
- **Cuatro esqueletos con escudo** patrullan en fila la franja z = 115,5 (x 44,5–53,5), delante de la salida. Si uno ve al caballero (4 m) acuden los cuatro, sin salir de ella; se les puede rodear.
- **Rocas de cobertura** en (44,5, 127,5), (48,5, 122,5) y (54,5, 118): paran flechas y quedan entre las calles, así que nunca les llega un tronco.
- Encuadre lejos durante el combate, para que se vea el terraplén.
- Para qué: el salto como esquiva, y las ganas de subir ahí arriba.

### ⑦ Tomar la altura, en (40,2, 109,4)
- **Tres rocas** de 2,2 × 2,2 m suben desde el pie: (43, 110,4) a +6,8; (40,2, 109,4) a +7,7; y (37,3, 109,8) a +8,5. De ahí al terraplén. El pie está a +6. Los huecos son de 0,6 a 1,1 m. Si te caes, vuelves al pie.
- Arriba, los arqueros y los leñeros quedan de espaldas o de lado. Los leñeros sacan la espada en cuanto el caballero pisa el terraplén.
- Queda **un tronco con cuña** en (36,3, 115,5). Golpear la cuña lo suelta por la calle z = 115,5, donde patrullan los cuatro, y **los mata**. Mientras rueda, la cámara se va a medio camino entre el caballero y el más lejano, se abre un 30 % y vuelve sola (antes si le hieren).
- Es opcional: se puede salir del campo sin subir. El mago también puede fijar a los arqueros desde abajo, a 9 m.
- Para qué: dar la vuelta a la situación. Lo que te hacían a ti ahora lo haces tú, y aprendes el tronco antes de necesitarlo en el muro.

### ⑧ La isla arcana, en (27,2, 120)
- Desde el terraplén se oye el **zumbido arcano** en (30,8, 118,4). Es la única pista.
- **Con la túnica** aparecen el puente, de (30,5, 120) a (24, 120), y la isla, los dos a +9 sobre el arroyo. Es un `ConjuntoArcano` normal: suelo translúcido, límites arcanos de 3 m y sin cambio de atuendo encima.
- **Siete vasijas** con oro (2–4 monedas): (16,4, 115,2), (19,8, 115,2), (22,6, 118,2), (22,6, 122), (19,8, 124,8), (16,4, 124,8) y (13,2, 123,2).
- **Un altar** de 0,7 m en (15, 120), reservado para un objeto que Álvaro decidirá. De momento, vacío y con un `Marker3D` llamado `ObjetoPendiente`. **No** le pongas `Interactuable` ni brillo: nada debe parecer roto.
- Para qué: recompensa a quien tomó la altura, y un valle entre dos picos.

### ⑨ El ejército, en (45, 92)
- Una explanada de unos 23 × 23 m bajo una luna grande en (46, 92). Al fondo, **dieciséis espadachines** formados y quietos, mirando al sureste:
  - en una muralla a 1,2 m, de unos 9 m, centrada en (46, 88): ocho delante y ocho detrás, desplazados 0,6.
- **Trigger** en la línea z = 101, dentro de la explanada: se encienden todos los ojos a la vez, un solo golpe de espada contra el suelo, y echan a andar **en bloque** (§5.4).
- A 6 m del caballero rompen filas y **le rodean** (`esqueletos-segunda-mitad-descenso`): los 4 de cada extremo van por fuera hasta sus costados y su espalda (a ±100, 123, 147 y 170°); los 8 del centro le encaran. Quieto, en 6 s está rodeado; se evita corriendo, rompiendo una punta (sus bajas no se reponen) o con el borde a la espalda.
- **Atacan hasta dos a la vez**, el segundo solo desde otro lado (≥ 90°) y 0,5 s después.
- **Vida 3** (decisión de Álvaro: se van mermando, no se regalan). Dos bolas bien puestas tumban al grupo que pillen; hay maná para tres antes de tener que correr o sacar la espada.
- Encuadre lejos ×1,35 mientras quede más de uno.
- Sin rocas ni pilares en el centro: es un sitio para moverse.
- **El segundo caído.** Detrás de la formación, en (46,5, 83,8), yace **otro caballero** con capa y penacho **ocre** (`#8A6A2A`), bajo un haz de luna pequeño. Se le ve al fondo desde la entrada, entre las filas: lo han matado ellos. A su lado, dos montones de huesos en (44,6, 83,7) y (48,3, 84,2) dicen que vendió cara la vida.
  - Al caer el último espadachín se puede convertir en memorial, id `ejercito`, con la cinta ocre. Es la regla de siempre: su zona, sin enemigos vivos.
  - **Vencido el ejército, no vuelve nunca más**, ni al morir ni al descansar, se haya formado el memorial o no (`EstadoJuego.ejercito_vencido`). Si mueres con alguno en pie, vuelven los dieciséis.
  - Está junto a la salida, fuera del sitio donde se pelea: los cadáveres de caballero son sólidos.
- Para qué: el momento de poder del tramo, y un descanso ganado justo después. Tiene que dar vértigo al verlos y gusto al deshacerlos.

### ⑩ El vado, en (46,4, 68,4)
- El camino baja al arroyo. **Tres piedras** de 1,6 m, a +2,8, cruzan el remanso: (45, 70,8), (46,4, 68,4) y (44,8, 66,1). Los huecos no llegan a 1 m.
- **Trigger** en la línea z = 76, a todo lo ancho de la orilla. En la otra orilla:
  - **M1** (42, 61) y **M2** (50,5, 61,5), magos, por turnos: una bola cada 2,6 s en total, junto a un brasero en (52,6, 59);
  - un esqueleto **con escudo** en (46, 62), que espera al final de las piedras. No cruza.
- Las bolas se devuelven con el escudo desde cualquier piedra. Las de los magos también hieren a los suyos: basta con ponerlo entre ellos y tú (desde las piedras no queda en medio).
- **Caer al agua** no quita vida: rescate de siempre a la orilla (`dano_caida()` = 0). Los magos esperan 1,5 s tras un rescate. Las piedras no cuentan como último suelo firme.
- Tras morir más adelante se vuelve a cruzar, desde el memorial de ⑨, con los tres otra vez en su puesto. Con las piedras ya aprendidas es un trámite corto, y se puede pasar corriendo sin matarlos.
- Para qué: un salto con consecuencias suaves.

### ⑪ El zarzal, en (62, 45,4)
- Un claro tranquilo con luciérnagas en (62, 45). Tres **zarzas secas** (§5.5): (57,6, 44,6) y (65,6, 40,8), de 1,5 m de radio, y (70,6, 43,6), de 1,4 m, que cierra el paso al rincón del refugiado.
- **Dos dormidos** bajo las dos primeras: (57,6, 44,6) y (65,6, 40,8). Se alzan cuando el caballero pasa a menos de 3 m. Si antes les quema la zarza, **mueren sin levantarse**. Con la túnica se ven.
- **Los tablones podridos** (§5.6) tapan el hoyo: 5 × 4 m con centro en (66,5, 49,5). Crujen al pisarlos. A su lado, una roca de 1,4 m en (62,9, 49,4), 0,9 m más alta, desde la que saltar.
  - Un ataque en caída los rompe y se cae al hoyo, de 1,4 m, sin daño. Dentro, tres vasijas con oro y una llamita fija, pegadas a la pared norte, que es la que ve la cámara. Una piedra de 0,7 m permite salir.
- El camino principal, al norte, está libre: nada de esto es obligatorio.
- Para qué: el fuego explora y la caída también. Es el respiro antes del reto.

### ⑫ El refugiado, en (77, 42,6)
- Quemada la zarza de (70,6, 43,6), un rincón con un **árbol hueco** en (76,9, 42,3), de 1 m de radio, bajo la luna en (78, 43). Se oye un sollozo desde (79,6, 43,6) ya en el claro.
- Dentro, **un niño asustado** (clip de miedo, de pie) en (77, 42,6). «{interactuar} Ofrecer esperanza» cuesta 1:
  - se levanta, hace la reverencia, dice `t5_refugiado_gracias` y se va andando hacia el norte. Cuando sale de la vista, desaparece;
  - queda `EstadoJuego.refugiado_descenso = true`. Cuando se diseñe la entrada del poblado, estará allí, esperando.
- Sin esperanza: el «toc» de siempre y `t5_refugiado_miedo`.
- Los enemigos no le ven y no se le puede herir. Es un caso de guion: **no** construyas aquí el sistema de extraviados de `poblados.md`.
- Para qué: por primera vez, la esperanza sirve para alguien más que tú.

### ⑬ El muro de escudos, en (60, 21,5)
- **Umbral:** dos rocas, (57,4, 33,6) y (63, 33,6). Desde ahí ya se ven, al fondo de la garganta, tres escudos y un brasero en (64,6, 9).
- **Trigger** en la línea z = 32, de x = 54 a x = 66. El muro golpea los escudos tres veces y avanza (§5.7), por (60, 17) → (60, 21,5):
  - **tres con escudo**, hombro con hombro: (58,7, 16), (60, 16) y (61,3, 16);
  - **cuatro arqueros**, 2,5 m detrás: (58,5, 13,5), (59,5, 13,5), (60,5, 13,5) y (61,5, 13,5).
- El rellano tiene dos rocas de cobertura, (56, 27) y (64,4, 26,6). Cubren de las flechas, pero desde ellas no se gana.
- **Cuatro maneras de romperlo:**

  | Cómo | Qué pasa | Qué cuesta |
  |---|---|---|
  | **Estocada en carrera** | Rompe la guardia de uno: 1 s de hueco | Correr de frente entre dos salvas |
  | **Fuego** | Cada bola quita 1 a cada escudo. Hacen falta tres, y la explosión no llega a los arqueros | Todo el maná, a pecho descubierto |
  | **El tronco con cuña** de (60, 30,8), de 3 m | Barre la garganta: 2 de daño a los tres y guardia rota 2 s | La cuña está delante, cuesta abajo: tres golpes desde su camino, con las flechas a la espalda, y saltar o rodar (cruje 0,6 s antes de rodar) |
  | **La senda alta** | Dos rocas de 2 m, (52,2, 28,6) a +2,8 y (50,9, 25,7) a +3,6, y la cornisa a +4,4. Desde su final se cae encima de los arqueros | Saltar mientras los arqueros te siguen |

- **Arriba, al final de la senda alta, un mago esqueleto** (56,2, 18,1): su bola cae en el hueco entre las salvas. Se sube a por él; no cuenta para romper el muro.
- Las cuatro se combinan. Lo que no funciona es pegar de frente: el escudo para, y el que ataca hace parry.
- Implementado (`t5-muro-escudos`): con los tres en pie y en guardia no se cruza la línea; cada bola que les da trae otra salva; si huye, los vivos se curan del todo. El tronco revienta en los escudos (no llega a los arqueros) y se repone al huir o morir; su cuña va delante, al norte; desde detrás la espada no llega, el fuego sí.
- El muro no cierra la salida: si el caballero se va del rellano, vuelve a su sitio y se recompone.
- Para qué: todo lo aprendido en el tramo, en un solo problema. Tiene que costar algún intento.

### ⑭ El último recodo, en (62, 4)
- Silencio: se calla el viento y suenan los grillos. Luciérnagas en (62, 3).
- **Las luces del poblado**, ya cerca: tejados en silueta, humo y ventanas cálidas entre los árboles, al norte. Se oyen un perro, una puerta y voces bajas. Marcador V en (62, 4).
- **Provisional:** `FinProvisional` en la línea z = 2,5, de x = 60 a x = 64: «Continuará…» y la demo, conservando esperanza y oro. La entrada del poblado es otro diseño.
- Para qué: después del muro, llegar a casa de alguien.

## 5. Sistemas nuevos o que cambian

### 5.1 `RotuloZona` (componente de `Interfaz`)
- `mostrar(clave)`: el nombre en grande, centrado en el tercio superior, con dos filetes finos a los lados. Entra en 0,8 s, se queda 2,4 s y sale en 1,0 s. No pausa ni quita el control.
- Color hueso cálido, **no blanco puro**. Un golpe grave y largo (`zona_nueva`).
- Para todas las zonas del juego (componente `RotuloZona`). Espera si hay un mensaje, un panel, una cinemática o un fundido; en pausa se oculta.

### 5.2 Sigilo, vigía y cuerno
- El sigilo ya existe, pero el tutorial lo apaga. En este tramo se enciende para los dos del corrillo y el vigía. El resto actúa por sus triggers.
- **`distraido`** (exportado, para los de las tabas): mientras juegan, solo ven a 1,5 m y oyen a la mitad de distancia. Un golpe o un compañero alertado los saca del juego.
- `Vigia` (componente): al alertarse no pelea; corre a su `cuerno` por una ruta dada y emite `cuerno_tocado`. Si el cuerno ya sonó, pelea como un espadachín normal.
- `Cuerno`: `alza` es la lista de dormidos que despierta. Reutilizable en otras zonas.

- **Hecho (`t5-tabas-vigia`):** el ataque en caída sorprende en todo el juego (ni vista ni oído hasta que pega); el vigía
  tropieza con cada golpe y sigue; los de las tabas, de lado a la cámara y libres de los pilares.

### 5.3 La túnica delata a los dormidos
- `Enemigo` en `DORMIDO` con `delatable = true` tiene una marca arcana: sus huesos bajo tierra, en turquesa, con el material de `arcano.gdshader` y un pulso cada 2 s. Es un `ConjuntoArcano` pequeño, sin suelo ni zumbido.
- Solo se ve con la túnica y hasta 12 m. Se apaga al alzarse.
- **No se les puede golpear** mientras duermen, salvo los del zarzal con su zarza.
- Vale para todo el juego. Los dormidos de los tramos anteriores **no** cambian. Actualiza la ficha `vista_arcana`.

- **Hecho (`t5-tabas-vigia`):** silueta tumbada de sus huesos, sin armas ni armadura (`MarcaDelatora`).

### 5.4 `FormacionMarcha` (el ejército)
- Clase pura con pruebas: puestos relativos en dos filas, centro y rumbo. Los dieciséis andan a 1,6 m/s sin perder el sitio, con el paso acompasado, girando el bloque hacia el caballero como mucho 25°/s. El cerco, en `TacticaCerco`.
- **Huida:** si el caballero sale de la zona 1,5 s, vuelven andando y se recompactan con los que queden.
- **Rompe filas** a 6 m del caballero, si una bola da a alguno, o si le hieren. Entonces cada uno pasa a su conducta normal de espadachín.
- **Dos anillos** para que no se amontonen: los cuatro más cercanos acechan a 1,4 m; los demás, a 2,8 m, y ocupan el hueco de quien cae.
- Sigue atacando **uno a la vez**, con `cadencia_grupo` de 0,5 s (0,9 en el resto del juego).
- Vista y correa de 22 m: toda la explanada.

### 5.5 `Zarza` (arde)
- Golpeable: solo le afecta el fuego (impacto o explosión, también el de los magos). La espada rebota con ramitas y nada más.
- Al prender, arde 1,5 s y desaparece dejando ceniza. Mientras arde, quita 1 a quien la toque y **mata a los dormidos** de su `dormidos`.
- `cierra_paso`: con colisión hasta que se consume. Vuelve con `ReinicioMundo`, salvo la del refugiado si ya está a salvo.

### 5.6 `TablonesPodridos`
- Suelo normal que cruje al pisarlo y suelta polvo. **Solo lo rompe la onda del ataque en caída.** Con la espada, nada.
- Al romperse quita su colisión, caen astillas y se ve el hoyo. No vuelve: es un secreto abierto (`EstadoJuego.tablones_descenso`).
- El hoyo es a cielo abierto, sin techo: la cámara no podría ver una cueva de verdad.

**Implementado (`t5-zarzal`):** la espada solo rebota en la zarza que cierra el paso; las tablas solo se rompen desde la roca (en llano el salto no llega al ataque en caída) y dejan ver la luz de la llamita; vasijas en (65,7, 48), (67,4, 48,7) y (65,8, 49). Los dos dormidos se alzan a 3 m y, quemada su zarza antes de estar de pie, asoman, se desmoronan y dejan un montoncito.

### 5.7 `FormacionMuro` (el muro de escudos)
- Clase pura con pruebas, más un nodo que la aplica. Estados: `ESPERA`, `AVANCE`, `FIRME`, `ROTO`.
- **Avance:** los tres a la vez, 0,6 m/s, de z = 16 a z = 21,5, siempre con el escudo alzado y mirando al sur. Los arqueros los siguen a 2,5 m, con la marcha guionizada que ya tienen los del tramo 2, y se paran en z = 19.
- **Firme:** el muro tapa la boca de la garganta y no sale de ella. Si el caballero está a menos de 1,9 m, uno ataca (con su parry de siempre) y los otros dos cubren.
- **Los arqueros:** `DirectorDisparos` en modo salva, una cada 3 s. Se ve venir por los ojos y el crujido de los arcos. Las flechas atraviesan a los esqueletos, como siempre.
- **Cierran filas:** si cae uno, los otros dos se juntan en x = 59,3 y x = 60,7 en 1,2 s. Ese es el hueco para colarse.
- **Se rompe** (`ROTO`) cuando queda un solo escudo, cuando el caballero está detrás de la línea o cuando los cuatro arqueros han caído. Entonces cada uno pelea como siempre. Con el caballero a menos de 3 m, los arqueros disparan por turnos, uno cada 2 s.
- **Tal como está hecho:** un tope impide cruzar la línea mientras los tres estén en pie y en guardia (con uno aturdido o fuera de sitio hay hueco); los arqueros solo tiran por turnos con el muro roto; una bola que daña a un escudo adelanta la salva.
- **Recomponer:** si el caballero sale de `t5_muro` sin haberlos vencido, los vivos vuelven a su puesto de `ESPERA`.

### 5.8 `TroncoRodante` y su cuña
- Cilindro de 0,5 m de diámetro y 2 m de largo (3 m el del muro). Rueda a 5 m/s por una línea recta dada, siguiendo el suelo, con polvo y un retumbo que se oye antes de verlo. **Por guion, sin física de cuerpo rígido:** así siempre pasa por su calle.
- **Al caballero:** 1 de daño y empujón. Se evita saltando o rodando. El escudo no lo para.
- **A los esqueletos** (sea de quien sea el tronco): 2 de daño, imbloqueable, y guardia rota 2 s.
- Se rompe en astillas al final de su calle o contra una roca.
- **`Cuña`:** golpeable, 3 golpes de espada (cualquiera; uno de fuerza ≥ 1,5 cuenta por dos). El fuego no la suelta: quema el tronco sin más, y se pierde. Se repone con `ReinicioMundo`.
- **Leñero:** un espadachín en modo guion que hace `empujar` cada vez que le toca: 0,8 s de gesto con el tronco a la vista, por la calle que busca al caballero. Si el caballero entra en el terraplén o le hieren, pasa a su conducta normal y deja de soltar troncos.

### 5.9 Estado y reinicio
- **`EstadoJuego`**, todos a cero en `reiniciar_partida()`: `titulo_descenso_visto`, `ejercito_vencido`, `refugiado_descenso`, `tablones_descenso`.
- **`ReinicioMundo`** repone los troncos, las cuñas y las zarzas, y devuelve a su puesto a todos los enemigos (los dormidos, a dormir), **salvo al ejército ya vencido**. Cada encuentro va en su nodo, dentro del grupo `reiniciables`.
- La llamita del hoyo cae una sola vez por partida (`llamitas_fijas`).
- **Menú «Avanzar»:** cuatro puntos nuevos, con túnica y bastón: «descenso» (11, 176), «ejército» (57,3, 110,5), «vado» (42, 82) y «muro» (61, 40).
- **Rendimiento:** 31 esqueletos en un tramo. Los de zonas a más de 40 m, sin proceso ni animación. Mide el arranque antes y después: si sube más de 1 s, pregúntame antes de optimizar.

## 6. Atmósfera, luz y sonido

- **Noche**, un poco más clara según se baja. Cielo abierto y árboles sueltos.
- **Haces de luna:** (8,5, 172), 2,4 m; (36, 156), 2,2 m; (46, 92), 4 m; (46,5, 83,8), 1,8 m; (78, 43), 2 m. Sombras solo en el del ejército.
- **Luces cálidas:** antorcha en (47,4, 130,4) y braseros en (31,5, 127), (52,6, 59) y (64,6, 9).
- **El poblado se acerca:** grupos de luces cálidas (*sprites* que titilan) entre los árboles, al norte y más abajo, que se ven desde ①, el terraplén, el vado y ⑭. Cada vez más, más grandes y con más sonido: 5, 9, 15 y unas 40 con tejados. Ninguna blanca.
  *(Implementado en `t5-atmosfera`: cada grupo es decorado para su mirador, en una hondonada fuera de lo pisable; el cuarto se ve entero en el remate.)*
- **La cuesta:** troncos inclinados ladera abajo entre 5° y 10°, piedrecillas que ruedan solas de vez en cuando y espuma en los saltos del arroyo.
- **Partículas:** luciérnagas en (33, 167), (62, 45) y (62, 3); niebla baja en el vado; polvo de los troncos; chispas de las zarzas.
- **Sonidos que faltan** (emisores con nombre, sin grabación si no la hay): `zona_nueva` (el rótulo), `tabas`, `cuerno_vigia`, `tronco_rueda`, `tronco_astillas`, `cuna_golpe`, `marcha_huesos`, `golpe_escudos`, `zarza_arde`, `tablon_cruje`, `tablon_rompe`, `sollozo`, `poblado_lejano`. **No descargues nada sin preguntarme.**
- **Clips que faltan:** `jugar_tabas`, `tocar_cuerno`, `empujar`, `golpear_escudo` y `golpear_suelo` (esqueleto; hechos en `clips-esqueleto-descenso`, ver `docs/esqueleto.md`). Sustitutos anteriores: `reposo` con la cabeza girando, `conjurar`, un tajo sin daño y `bloquear`.

## 7. Valores de ajuste iniciales

En un Resource o en variables exportadas, para cambiarlos jugando.

| Parámetro | Valor inicial |
|---|---|
| Rótulo: entra / queda / sale | 0,8 / 2,4 / 1,0 s |
| Vigía: velocidad / tiempo de tocar | 2,6 m/s / 0,8 s |
| Dormidos delatados: distancia / pulso | 12 m / 2 s |
| Arqueros del terraplén | una flecha cada 1,25 s en total (2,5 con uno o dos) |
| Troncos: velocidad / intervalo / daño al caballero / a esqueletos | 5 m/s / 1,7 s por leñero / 1 / 2 (el tuyo del campo, 3) |
| Cuña | 3 golpes |
| Leñeros: primer tronco (espera máxima) / aviso / anticipación al apuntar | 0,15 (+1,5) / 0,8 / 4 s |
| Ejército: marcha / rompe filas / cadencia / anillos | 1,6 m/s / 6 m / 0,5 s / 1,4 y 2,8 m |
| Ejército: vida | 3 |
| Magos del vado | una bola cada 2,6 s en total |
| Zarza: tiempo ardiendo / daño | 1,5 s / 1 |
| Dormidos del zarzal: distancia a la que se alzan | 3 m |
| Muro: avance / salva / cerrar filas | 0,6 m/s / 3,0 s / 1,2 s |
| Muro: distancia de los arqueros | 2,5 m (la explosión llega a 1,5) |
| Encuadre: campo / ejército / muro | lejos / lejos ×1,35 / lejos ×1,15 |

**Si el muro resulta injusto**, sube primero la salva a 3,5 s y después baja a tres arqueros. No toques la vida ni el escudo.

## 8. Fases y cuándo están hechas

| Fase | Contenido | Hecha cuando… |
|---|---|---|
| **F1 Greybox** | §2, §3, un `Marker3D` por beat (`T5_B01`…`T5_B14`), piedras y rocas | Voy del mirador a ⑭ andando, sin carga ni costuras; hago todos los saltos; noto que bajo y nada me tapa |
| **F2 Entrada** | ①, ②, ③ | Sale el título, formo el memorial y reaparezco en él |
| **F3 Primeros encuentros** | ④, ⑤, §5.2, §5.3 | Caigo sobre los de las tabas; si llego tarde al vigía, me rodean |
| **F4 Troncos** | ⑥, ⑦, §5.8 | Salto los troncos, tomo la altura y suelto yo el último |
| **F5 Ejército** | ⑨, §5.4 | Ver venir a los ocho impresiona; ganar con espada y con fuego son dos peleas distintas y las dos gustan; formo el segundo memorial y los ocho no vuelven |
| **F6 Vado** | ⑩ | Cruzo bajo el fuego y caer al agua no me castiga |
| **F7 Secretos** | ⑧, ⑪, ⑫, §5.5, §5.6 | Encuentro los tres sin ayuda de texto y ninguno me cierra el paso |
| **F8 El muro** | ⑬, §5.7 | Me cuesta varios intentos y lo gano de al menos dos maneras distintas |
| **F9 Atmósfera** | ⑭, §6 | El poblado se acerca en cada recodo; ≥ 60 fps en todo el tramo |

**No en esta tarea:** la entrada del poblado, el objeto del altar, el sistema de extraviados y la música.

## 9. Textos exactos

| Clave | Texto |
|---|---|
| `t5_titulo` | El Descenso de los Caídos |
| `t5_ofrecer` | {interactuar} Ofrecer esperanza |
| `t5_refugiado_gracias` | Creí que ya no quedaba nadie… |
| `t5_refugiado_miedo` | Está demasiado asustado para moverse. |
| `fin_seccion` y los del memorial | Ya existen; se reutilizan |

## 10. Qué no hacer

- Nada de sangre ni gore, tampoco al quemar zarzas o arrollar esqueletos: se desmoronan.
- No cambies la bola del bastón, el escudo de los esqueletos ni las reglas de muerte: están probados en la demo.
- No pongas paredes altas al sur ni al este de lo pisable.
- No bajes la vida del ejército para hacerlo más fácil.
- No uses el blanco puro en nada que no sea esperanza, tampoco en el rótulo ni en las luces del poblado.
- No edites los `.glb`: los dos caídos y el refugiado salen de overrides de material.
- No añadas mecánicas que no estén aquí sin preguntarme, ni descargues recursos.

## 11. Decisiones

De Álvaro, el 21-12-2026:
- **El nombre:** «El Descenso de los Caídos».
- **El caído de la entrada** lleva capa verde musgo y su cuerpo se convierte en memorial.
- **La muerte** es tipo Souls, como en el resto del juego.
- **El ejército:** dieciséis espadachines, con vida 3.
- **El muro:** tres con escudo en línea y cuatro arqueros detrás. Tiene que ser un reto.
- **La bola y el escudo** funcionan como hoy.
- **Las ideas** aceptadas: troncos tuyos y suyos, tablones, zarzas, vigía, esqueletos con vida propia, luces que se acercan, refugiado y túnica que delata.
- **Sin atajo:** se descarta el camino de la vaguada, con su portón. En su lugar, un segundo caído tras el ejército, que se convierte en memorial. El ejército vencido no vuelve.
- **La entrada del poblado** queda fuera. El altar de la isla, reservado.
- **Tras revisar este documento:** el ejército ataca de uno en uno cada 0,5 s (desde `esqueletos-segunda-mitad-descenso`, hasta dos); los textos de §9 valen como están; el caído no tiene nombre; la cueva de los tablones es un hoyo a cielo abierto.

Propuestas por defecto, pendientes de su visto bueno (cada una, en su `/game-refine`):

| Qué | Propuesta | Alternativa |
|---|---|---|
| Los tablones, tras romperlos | Se quedan rotos | Vuelven con el mundo |
| Capa del segundo caído (en `t5-ejercito`) | Ocre `#8A6A2A`, sin nombre | Otro color |
