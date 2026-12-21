# Tarea: tutorial 04, «El sello drazgo» (el cierre del tutorial)

Vas a construir en Godot lo que viene justo después de vencer al mago negro, hasta el final del tutorial. Son tres cosas:

- **Cambios en la cámara de la llama (tramo 3):** el cristal de la pila, el sombrero como primer paso, los sellos que caen con magia y un oratorio secreto.
- **Un tramo nuevo (tramo 4):** el pasillo del relieve, la sala del sello y el mirador con la panorámica de Lordania.
- **Dos mecánicas para todo el juego:** el cambio rápido de atuendo con la cruceta y la «vista arcana». Además, el fijado sirve también para blancos que no son enemigos.

Este documento es la especificación. Los números ①–⑪ de los mapas son los *beats* de §4 y las coordenadas coinciden con las de las imágenes.

| Archivo (en `docs/niveles/`) | Qué es |
|---|---|
| `tutorial_04_camara.png` y `tutorial_04_camara.json` | Hoja 1/2: lo que cambia en la cámara, en **coordenadas del tramo 3** (beats ①–⑤) |
| `tutorial_04_mapa.png` y `tutorial_04_nivel.json` | Hoja 2/2: el tramo 4, en **coordenadas del tramo 4** (beats ⑥–⑪) |
| `tutorial_04_panoramica.png` y `tutorial_04_panoramica.json` | Composición de la panorámica: rumbos de cada lugar, capas y guion de cámara |
| `tutorial_04_audio.md` | Sonidos que hacen falta |
| `tutorial_04_tareas.md` | El reparto en tareas, con la petición de cada una para `/game-refine` |

## 0. Antes de tocar nada

1. Sigue el protocolo de `CLAUDE.md`. Fichas que vas a necesitar, según la tarea: `equipo`, `camara_y_fijado`, `proyectiles`, `interfaz_y_controles`, `jefe_mago_negro`, `mundo_continuo`, `objetos_y_oro`, `curacion_y_esperanza`, `acabado_visual` y `tutorial`. Estructuras: `escenario_tramos` (`TramoCamara`, `DerrotaMago`, `InspeccionSombrero`, `SelloBrasas`, `PuertaDrazga`, `FinProvisional`), `jugador` (`Fijador`), `combate` (`BolaFuego`, `Golpe`), `equipo`, `interfaz` y `nucleo` (`Controles`, `IconosEntrada`, `EstadoJuego`).
2. **Reutiliza lo que exista:**
   - `PuertaDrazga` (se amplía, §5.5) y `SelloBrasas.apagar_al_centro`;
   - `FinProvisional` (se muda del tramo 3 al 4);
   - `Interactuable`, `BrilloUsable`, las vasijas y monedas, `LlamaEsperanza` y `Cine`;
   - `CamaraIso.enfocar()` / `volver_al_jugador()`;
   - la transparencia de lo que tapa al caballero y las atmósferas de los tramos.
3. Cada tarea de `tutorial_04_tareas.md` pasa por `/game-refine` → `/game-implement` → `/game-commit`, y su SPEC cita las secciones de este documento que cubre.
4. GDScript con tipos. Cuando uses por primera vez un concepto de Godot, explícamelo en dos o tres líneas, con su equivalente en Java si lo tiene.
5. Si al implementarlo cambias algo del diseño, actualiza este documento y el JSON que toque.

## 1. Intención

El caballero acaba de ganar la ropa del mago negro, y la necesita enseguida:
- primero, para salir de la sala donde le ha vencido, porque el cristal de la pila resiste el acero;
- después, para abrir una puerta drazga cuyos cristales están fuera de su alcance.

Por el camino aprende tres cosas, de una en una y sin peligro:
1. a **cambiar de atuendo** con un botón;
2. a **fijar** algo que no es un enemigo para que el fuego le llegue;
3. que la túnica **deja ver lo que otros no ven** (el primer secreto).

El tutorial se cierra con una recompensa de vista: desde un acantilado, de noche, toda Lordania. Es lo que queda por delante. La pregunta que dejó el sombrero, «¿y si el fuego fuera mío?», se contesta sola: sí.

Tras el pico del jefe, todo esto es un **valle largo**: nada puede herir al caballero. Lo que sube es la curiosidad y, al final, la emoción.

**Colores, sin excepciones:**
- **blanco puro**, solo la esperanza;
- **azul cobalto eléctrico**, la magia drazga: cristales, hilos y sello de la puerta;
- **turquesa etéreo**, la vista arcana;
- **naranja con halo violeta**, el mago y sus sellos de brasas.

## 2. Coordenadas, alturas y cámara

- **Dos sistemas, en metros:**
  - **Tramo 3** (hoja 1/2): X = x + 188, Z = z − 71, como en `tutorial_03_prompt.md`.
  - **Tramo 4** (hoja 2/2): X = x + 188, Z = z − 115. Desde el tramo 3: x₄ = x₃ y z₄ = z₃ + 44.
  - En los dos, X = este, Z = sur (−Z = norte) e Y = arriba.
- **Tramo 4 nuevo:**
  - `TramoSello` («Tramo4»), con `MapaSello` de datos puros y su prueba unitaria, como `MapaCamara`. Se cuelga de `NivelTutorial` con desplazamiento (188, 0, −115) y va el último de la lista.
  - Su dibujo mide 48 × 56 m (z₄ de 0 a 56) y se solapa con el del tramo 3 en z₄ = 44–56.
  - **Ojo con el dueño de las celdas:** el tramo 4 no puede quedarse las celdas del arco ni de la cámara. Recorta su dibujo a z₄ < 46 o resuélvelo en el compositor, como se hizo con el tramo 3.
- **Costura:** la forma `salida` del tramo 3 llega hasta (20, 2), que en el tramo 4 es (20, 46). El pasillo empieza en z₄ = 47 para que se solapen 1 m.
- **Alturas:**
  - El puente y el oratorio, a +10, como la cámara: flotan sobre la ladera.
  - En el tramo 4, el pasillo a +10 hasta z = 43. La escalinata va de z = 43 a z = 37 (de +10 a +11,5; 14°, peldaños pintados sobre una rampa, como en el tramo 3).
  - Todo lo demás, a +11,5.
- **Se sube hacia el norte.** Solo son altos los muros del norte y del oeste:
  - **pasillo:** oeste y norte de 3,5 m (también el chaflán del relieve);
  - **sala:** norte, noroeste, noreste y oeste de 5 m;
  - **el resto:** pretil de 1 m como mucho.
- **Lo que tape al caballero se vuelve transparente**, como ya hace el juego. Comprueba en el greybox los dos sitios donde pasa: el muro norte de la cámara al entrar en el pasillo y el marco de la puerta al salir al mirador.
- **Límites:**
  - bosque y ladera como en el tramo 3;
  - al norte del mirador, el acantilado, con balaustrada de 1 m y límite invisible de 3 m;
  - al este de la sala, ladera.
  - Ningún árbol entre la cámara de juego y lo pisable (`tapa_lo_pisable()`). Bajo el oratorio, ni árboles ni nada que pase de +10.
- **Sin zonas de enemigos ni checkpoint nuevo.** El punto de reaparición sigue siendo el memorial de K.

## 3. Zonas

| Zona | Geometría | Función | Intensidad |
|---|---|---|---|
| **Z16 Puente y oratorio** (tramo 3) | Puente: camino de 2,5 m de (28,5, 18) a (33,5, 18). Oratorio: octógono (35, 14,5), (39, 14,5), (40,5, 16), (40,5, 20), (39, 21,5), (35, 21,5), (33,5, 20), (33,5, 16) | Primer secreto de la vista arcana | baja |
| **Z17 Pasillo del relieve** | Polígono (18, 47), (18, 36,5), (21,5, 33), (30, 33), (30, 26), (34, 26), (34, 37), (22, 37), (22, 47): sube al norte, gira al este por un chaflán y vuelve al norte | Respiro y pista silenciosa | baja |
| **Z18 Sala del sello** | Octógono (25, 12), (39, 12), (41, 14), (41, 24), (39, 26), (25, 26), (23, 24), (23, 14), de 18 × 14 m. Umbral de la puerta: (29, 11), (35, 11), (35, 12,2), (29, 12,2) | El puzle de fijar | baja-media |
| **Z19 Mirador** | Polígono (27, 11), (37, 11), (40, 8,5), (40, 3), (22, 3), (22, 8) | La panorámica | media (emoción) |
| **Z20 Bajada** | Bloqueado: camino de 3 m de (22, 5,5) a (6, 5,5) | Será la bajada al poblado (otro diseño) | |

**Lo nuevo en la cámara** (coordenadas del tramo 3):

| Qué | Dónde | Notas |
|---|---|---|
| Cristal de la pila | (20, 16,5), centro a 1,3 m | Resurge en ① |
| Sellos (ya existen) | de (18, 26,3) a (22, 26,3) y de (18, 9,9) a (22, 9,9) | Ahora se apagan al romper el cristal |
| Pretil arcano | de (28,5, 16,75) a (28,5, 19,25) | El tramo del pretil este que se esfuma con la túnica |
| Vasijas del oratorio | (35,2, 15,3), (36,6, 15,2), (38,9, 15,4), (39,8, 16,9), (39,8, 19,1), (38,8, 20,7), (37,2, 20,8), (35,3, 20,7), (34,4, 20,3) | Arcanas, con oro |
| Llamita del oratorio | (37, 18), sobre un altar de 0,7 m | Fija, valor 1 |
| Bloqueos suaves | en la línea z = 10,9 (ya existe) y en la nueva z = 25,7, las dos de x = 18 a x = 22 | Ver ③ |
| Emisores | cristal en (20, 16,5); zumbido arcano en (28,5, 18) | Ver ① |

**Lo que hay en el tramo 4:**

| Qué | Dónde | Notas |
|---|---|---|
| Relieve del bastón | de (18,9, 35,6) a (20,6, 33,9), en el chaflán, mirando al sureste | La cámara lo ve de frente, como el G3 |
| Puerta drazga grande | de (29, 11,5) a (35, 11,5) | Losa de 6 × 4,5 m con el sello partido en dos |
| Pedestales y cristales | (26,5, 15) (CO) y (37,5, 15) (CE) | Plinto de 2,4 × 2,4 × 1,3 m; cristal con el centro a 3,6 m |
| Hilos de luz | de (26,5, 15) a (32, 11,5) y de (37,5, 15) a (32, 11,5) | Llegan al centro del sello, a 3,0 m de alto |
| Punto de «Contemplar» | (32, 3,3), junto a la balaustrada | Ver ⑩ |
| Rocas del mirador | (24,2, 9,6) y (38,6, 3,9) | Decorado con colisión |
| Haces de luna | (20, 41), radio 2,4, en la escalinata; (32, 19,5), radio 3,2, en la sala (el techo se hundió) | |
| Antorcha | (27,6, 32,9), en el muro norte del pasillo | Lejos del relieve: no lo alumbra |
| Luciérnagas | (25, 6,5) | En el mirador, hacia la bajada |
| Triggers | panorámica en la línea z = 9,5, de x = 29 a x = 35; «Continuará…» en la línea x = 19, de z = 4 a z = 7 | |

## 4. Recorrido beat a beat

### ① El cristal resurge, en (20, 16,5)
- **Cambio en la derrota** (`DerrotaMago`, `CombateMagoNegro.llama_a_la_pila`). En el fotograma 54, la tercera llamita del farolillo vuela a la pila, como ahora. Al llegar ya **no enciende la llama blanca**: de la pila **resurge un cristal drazgo** (`CristalDrazgo`, §5.4).
  - Sube en 1,2 s hasta flotar con el centro a 1,3 m, justo por encima de la pila (0,8 m).
  - Escala ×1,25 (unos 0,95 m de alto): más grande que una vasija, salta a la vista que es un objeto.
  - Gira 20°/s y late cada 2,0 s.
- `LuzPila`, `ResplandorPila` y `MotasPila` pasan a cobalto y laten con él. La llama blanca no vuelve.
- **Empiezan los dos zumbidos, nunca antes de la derrota,** para no despistar en la pelea:
  - el del cristal, en la pila, audible a 10 m;
  - en el fotograma 84 (cuando cae el sombrero y todo se calma), el **zumbido arcano** en (28,5, 18), audible a 9 m, con otro timbre.
- Para qué: la sala dice adónde ir sin texto. La esperanza despierta la magia vieja del templo.

### ② El sombrero, en su punto de caída
- `InspeccionSombrero` sigue igual. Lo que cambia es lo que pasa al cerrar el panel `t3_tunica`:
  - los sellos **ya no se apagan**;
  - sale el aviso `t4_atuendo` («{atuendo} Cambiar de atuendo»), que se queda hasta que el jugador cambia de atuendo por primera vez.
- Desde ese momento, la ruleta de atuendos (§5.1) tiene dos: caballero y hechicero.
- Para qué: el equipo llega con la forma de usarlo al momento, sin abrir menús.

### ③ El cristal se resiste, en (20, 16,5)
- **Interactuable** (radio 1,8 m, con `BrilloUsable`) con el aviso `t4_examinar` («{interactuar} Examinar»). Además es golpeable y fijable (§5.3, §5.4); se puede fijar a 12 m.
- **Antes de inspeccionar el sombrero**, si lo examinas o lo golpeas:
  1. sale el mensaje narrativo `t3_bloqueo_salida` («Algo arde todavía bajo el sombrero.»);
  2. el caballero se gira hacia el sombrero (0,4 s);
  3. la cámara va al sombrero y vuelve (`enfocar`: 0,6 s de ida, 1,0 s quieta y 0,6 s de vuelta). Durante ese momento el jugador no tiene control.
  - Si se repite antes de 6 s, solo sale el mensaje.
- **Después del sombrero:**
  - Si lo examinas, sale el mensaje narrativo `t4_cristal_examinar` («Una energía fluye de él. Parece que se puede romper.»).
  - Si lo golpeas con la espada (cualquier golpe cuerpo a cuerpo, también el de caída), rebota con chispas cobalto, no le hace nada y sale el aviso `t4_cristal_acero` («El acero no lo dañará.»), como mucho una vez cada 4 s.
- **Con una bola del bastón, estalla.** Vale un impacto directo o la explosión que lo alcance: una bola sin fijar vuela a 0,35 m del suelo, revienta contra la pila y su explosión (1,5 m de radio) llega al cristal. Aquí fijar ayuda, pero no hace falta.
  - **El estallido:** fogonazo cobalto de 0,25 s, una pausa de golpe (*hitstop*) de 0,1 s y esquirlas que se deshacen en 0,8 s, sin restos. Suena suave (un tintineo cristalino y un soplo), sin explosión ni temblor de cámara.
  - **La onda:** desde la pila corre por el suelo un anillo de luz cobalto a 8 m/s.
  - **Los sellos:** cada uno se apaga cuando le toca la onda, con `apagar_al_centro(1,2)`. Primero el de salida (≈ 0,8 s) y el de entrada después (≈ 1,2 s: cada sello se apaga al llegarle la onda; el desfase sale de la geometría, ≈ 0,4 s).
  - Se enciende el haz de luna de la salida (ya existe) y la pila se queda vacía y a oscuras.
- **Bloqueos suaves** en la línea z = 10,9 (salida) y en la nueva z = 25,7 (entrada), de x = 18 a x = 22:
  - antes del sombrero: lo de hoy (`t3_bloqueo_salida` y el paso atrás);
  - con el sombrero hecho y el cristal entero: paso atrás sin texto, el cristal late dos veces más fuerte y el zumbido crece (como mucho, una vez cada 5 s);
  - con el cristal roto, desactivados.
- **Pista de fijar:** una cuenta de 30 s desde que se cierra el panel del sombrero. Solo avanza con el caballero dentro de la cámara: se para en el puente y en el oratorio. Al llegar a 30 s, si el cristal sigue entero:
  - si nunca ha cambiado de atuendo, vuelve a salir `t4_atuendo`;
  - si ya lo ha hecho, sale `t4_fijar` («Puedes fijar objetivos con {fijar}.») durante 8 s.
  - Solo una vez.
- **Primer fuego:** la primera vez que el caballero lanza una bola con el bastón en la partida, antes de soltarla, se lleva el bastón a la altura de los ojos y mira su cristal, que se enciende (0,9 s, con el clip `mirar_baston` de la tarea `clip-mirar-baston`). Después dispara como siempre (`EstadoJuego.primer_fuego_visto`).
- Para qué: el acero contra la magia, descubierto en una sala segura. Los sellos siguen ardiendo mientras tanto, así que el jugador no se va por donde ha venido sin saber qué hacer.

### ④ El puente etéreo, en (28,5, 18)
- **La primera vez que el caballero se pone la túnica** (en el tutorial solo puede pasar aquí), se revela el conjunto arcano de la cámara (§5.2):
  - el pretil de (28,5, 16,75) a (28,5, 19,25) se esfuma y deja de chocar;
  - el puente y el oratorio se materializan en 0,6 s (el valor de §5.2 y §7; decidido con Álvaro en `vista-arcana`), del muro hacia fuera.
- Esa primera vez, la cámara se deja llevar hacia el punto (31, 18) (peso 0,35 durante 2,5 s), **sin quitar el control**.
- Encima del puente o del oratorio se va de mago a la fuerza: no se puede cambiar de atuendo (§5.2).
- Para qué: la mecánica aparece donde llevaba un rato sonando el zumbido. Una vez vista, es evidente.

### ⑤ El oratorio, en (37, 18)
- Un octógono etéreo de 7 × 7 m que flota a +10 sobre la ladera:
  - suelo turquesa translúcido con glifos drazgos;
  - pretiles de 0,6 m y arcos rotos de 2,5 m al norte y al oeste, también translúcidos;
  - límite invisible de 3 m en todo el borde (también arcano).
- **Contenido:**
  - en el centro, un altar de 0,7 m con la **llamita** (37, 18), fija, de valor 1;
  - las **nueve vasijas** de §3, con oro (2–4 monedas cada una, el botín de siempre).
- Todo lo que hay dentro forma parte del conjunto: sin túnica no se ve, tampoco las monedas sueltas ni la llamita.
- Para qué: premia la curiosidad y deja claro que la túnica ve lo que otros no ven.

### ⑥ El pasillo del relieve, en (19,8, 34,8)
- Tras el arco, la salida del tramo 3 no cambia. En el tramo 4 empieza el pasillo:
  1. la escalinata, de z = 43 a z = 37;
  2. el chaflán, que gira al este;
  3. un tramo corto al este y otro al norte, hasta la sala.
- **El relieve** está en el chaflán, de (18,9, 35,6) a (20,6, 33,9), mirando al sureste. Al subir los peldaños queda delante y a la izquierda, de frente a la cámara, sin buscarlo.
  - **Motivo (aprobado):** una figura con túnica larga (que no lleva armadura) apunta un bastón hacia arriba, a un cristal en lo alto de un pedestal. Del bastón sale un trazo hasta el cristal y, al lado, se ve una puerta con un sello partido en dos.
  - Lenguaje drazgo, como los grabados G1–G5, con salientes que se lean a 14 m de alto visible.
- **Silencioso:** nada lleva al jugador hacia él. No tiene luz propia, ni mensaje, ni cámara. Lo alumbra la misma luna que al resto, y la antorcha (27,6, 32,9) queda a 7 m y no apunta hacia él.
- **Luz del pasillo:**
  - el haz de luna (20, 41) sobre los peldaños;
  - la antorcha del tramo este;
  - desde el último tramo, el resplandor cobalto de la sala.
- Para qué: el valle después de la primera lección, y una pista para quien sea avispado.

### ⑦ La puerta sellada, en (32, 11,5)
- **La sala:** tranquila y sin enemigos. La alumbran el haz de luna (32, 19,5), los dos cristales y el sello de la puerta.
- **La puerta drazga grande:** una losa de 6 m de ancho, 4,5 de alto y 0,8 de grueso, del kit (`puerta_losa` a escala, o una pieza `puerta_losa_grande`).
  - Lleva el **sello**, un círculo de 1,6 m centrado a 3,0 m de alto, partido en dos mitades, en cobalto. Late al mismo ritmo que los cristales.
- **Al interactuar** con la puerta (radio 1,8 m, aviso `t4_abrir`, «{interactuar} Abrir») sale el mensaje narrativo `t4_puerta_sellada` («Un conjuro poderoso sella la puerta.»).
  - La primera vez, empieza la cuenta de la pista de fijar (⑧).
- **Pedestales** (26,5, 15) y (37,5, 15):
  - plinto de 2,4 × 2,4 × 1,3 m (no se sube: el salto es de 1 m);
  - columna de radio 0,35 hasta 3,0 m;
  - **cristal** de escala ×1,0, que flota con el centro a 3,6 m y el borde de abajo a 3,15 m. A esa altura no llega la espada, ni saltando.
- **Hilos de luz:** de cada cristal sale un rayo fino (0,05 m) hasta el centro del sello. Por él viajan pulsos hacia la puerta, uno por segundo.
- Para qué: de un vistazo se entiende que esos dos cristales sostienen el sello.

### ⑧ Fijar y disparar, en (37,5, 15)
- **Sin fijar no funciona:** una bola sin fijar vuela a 0,35 m del suelo y revienta contra el plinto. Su explosión no llega al cristal (está a más de 3 m), que solo parpadea, sin texto.
- **Fijándolo**, funciona. Desde ahora `Fijador` fija también **blancos fijables** (§5.3):
  - los cristales se fijan a 14 m y llevan la marca ▼;
  - mientras están fijados, laten más rápido (cada 0,8 s), les sale un aro cobalto de 0,9 m y su zumbido sube 3 dB.
- **La bola fijada** sale apuntando en 3D (`Jugador._soltar_bola` ya apunta a `punto_fijado()`) y da en el cristal. Desde cualquier punto de la sala, la línea de tiro pasa por encima del plinto. Si roza la columna, su explosión alcanza igualmente el cristal.
- **Al romper un cristal:**
  - estalla como el de la pila, pero más pequeño;
  - su hilo se recoge hacia la puerta (0,4 s) y se apaga su mitad del sello;
  - la puerta gime y baja 5 cm, con polvo del dintel (0,6 s) y una sacudida suave (0,15).
- **El otro cristal se intensifica:** late cada 1,0 s, brilla ×1,6, zumba 3 dB más y su hilo engorda ×1,5. Nada más.
- **Pista de fijar:** 60 s después del primer mensaje de la puerta, si no se ha fijado ningún cristal, sale `t4_fijar` durante 8 s. Solo una vez. El orden de los cristales es libre.
- **Maná:** 3, y hacen falta 2. Se recupera 1 cada 3 s. Sin maná, el chisporroteo de siempre.
- Para qué: fijar pasa a ser necesario, y el premio es un avance que se ve.

### ⑨ La puerta se hunde, en (32, 11,5)
- **Al romper el segundo cristal:**
  1. pausa de 0,6 s;
  2. las dos mitades del sello se juntan, dan un fogonazo cobalto y se deshacen en motas (1,0 s);
  3. la losa se hunde en el suelo en 7,0 s, **atascándose dos veces:**
     - al 30 %: se para 0,5 s, da un tirón y suelta una bocanada de polvo;
     - al 65 %: se para 0,7 s, con un tirón más fuerte y piedrecillas que caen del dintel.
  4. termina de hundirse.
- **Mientras se hunde:**
  - un retumbo grave continuo y piedra que rechina;
  - una sacudida suave (0,1) y polvo del dintel;
  - detrás, el aire frío de la noche: viento y el primer trozo de cielo.
- **La cámara se deja llevar hacia la puerta** (peso 0,5) mientras se abre, sin quitar el control. La losa choca hasta que se ha hundido del todo.
- Se guarda `EstadoJuego.puerta_sello_abierta`.
- Para qué: una puerta ancestral tiene que pesar. Los atascos dan tensión y edad.

### ⑩ El mirador, en (32, 3,3)
- **Trigger** en la línea z = 9,5, de x = 29 a x = 35, nada más cruzar la puerta, una sola vez (`EstadoJuego.panoramica_vista`): la panorámica de §5.6, con el guion de `tutorial_04_panoramica.png`.
- **Después**, en (32, 3,3), junto a la balaustrada, queda un interactuable con el aviso `t4_contemplar` («{interactuar} Contemplar») que la repite sin el paseo.
- **La terraza:**
  - balaustrada rota a lo largo de z = 2,5 (pretil de 1 m y límite de 3 m);
  - dos rocas, (24,2, 9,6) y (38,6, 3,9);
  - luciérnagas en (25, 6,5) y un emisor de viento.
- Para qué: es la recompensa del tutorial y la anticipación de todo lo que va a venir.

### ⑪ La bajada, en (19, 5,5)
- El camino rayado que sale hacia el oeste, de (22, 5,5) a (6, 5,5), será la bajada al poblado (otro diseño).
- **Provisional:** el `FinProvisional` se muda del tramo 3 a la línea x = 19, de z = 4 a z = 7. Muestra «Continuará…» y carga la demo conservando esperanza y oro. Solo salta con la panorámica ya vista (`permitido`).
- En el tramo 3 desaparece el de la línea z = 5.
- Para qué: el tutorial se acaba con el destino a la vista.

## 5. Sistemas

### 5.1 Cambio rápido de atuendo (todo el juego)
- **Atuendos = datos en `Equipo`:** una lista ordenada `ATUENDOS`, por ahora:
  - `caballero`: coraza, espada y escudo;
  - `hechicero`: túnica y bastón.
- **La ruleta es invisible** y solo incluye los atuendos con todas sus piezas obtenidas:
  - cruceta → pasa al siguiente y cruceta ← al anterior (con dos, los dos botones alternan);
  - en teclado, → y ←;
  - no hay ningún botón atado a un atuendo concreto.
- **Cambia el fijado:** pasa a cambiarse solo con el stick derecho; en teclado, con la rueda del ratón.
  - Actualiza la tabla de controles, la chuleta, `Controles`, `IconosEntrada` (marca nueva `{atuendo}`: la cruceta ←→; en teclado, ← →) y los textos.
- **El cambio** dura 0,35 s, con un destello cálido breve (no blanco) y el sonido `atuendo_cambio`. Mientras dura no se ataca ni se bloquea.
- **No se puede cambiar:** en el aire, atacando, rodando, aturdido, en una cinemática, sin control o sobre suelo arcano (§5.2). Fuera de ese último caso, la pulsación se ignora sin más.
- **Vida:** se conserva el daño recibido (vida = máximo − daño) y nunca baja de 1. Comprueba primero qué hace hoy `Jugador.equipar()` y no lo dupliques.
- **Maná:** se conserva, y solo se recupera con la túnica.
- **Menú de equipo:** sigue en Start, para depurar. Si con él se monta un conjunto que no es de la lista, el siguiente cambio pone el atuendo siguiente entero.
- **La demo** empieza con todo, así que allí la ruleta tiene los dos desde el principio.
- **Pruebas:**
  - unitaria de la ruleta: orden, solo lo obtenido, anterior y siguiente con uno y con dos;
  - guion: cambiar tras el sombrero, y no poder cambiar en el aire.

### 5.2 Vista arcana (mecánica nueva, para todo el juego)
- **`ConjuntoArcano` (Node3D):** lo que cuelga de él existe solo con la túnica puesta. Se ve, choca y responde: mallas, colisiones, límites, interactuables y objetos.
  - `modo`: `CON_TUNICA` (por defecto) o `SIN_TUNICA`, el inverso, para lo que se esfuma, como el pretil de ④.
  - **Transición** de 0,6 s, con un sombreador de disolución turquesa (#5FE3D0, alfa 0,45, con *fresnel*).
  - Lo que reaparece al quitarse la túnica (el pretil) no vuelve a chocar mientras haya un personaje dentro: espera a que salga.
- **`activo`:** si es falso, no se ve nada ni suena. El tramo lo enciende cuando toca (aquí, con `mago_negro_vencido`).
- **Zumbido:** un `AudioStreamPlayer3D` propio, que suena mientras está activo, con túnica o sin ella. Radio de unos 9 m y un timbre distinto del de los cristales. Es la única pista de que el camino existe.
- **Sobre suelo arcano se va de mago a la fuerza: no se cambia de atuendo.** Si el caballero pisa una colisión de un conjunto arcano, el cambio se niega con un chisporroteo turquesa en el bastón y el sonido `arcano_niega`. Así nadie se cae ni se queda empotrado.
- **Señales:**
  - `revelado` cada vez que aparece;
  - `revelado_por_primera_vez` una sola vez en la partida (`EstadoJuego.vista_arcana_vista`). El tramo la usa para la deriva de cámara de ④.
- **Objetos de dentro** (vasijas, monedas, llamitas): son hijos del conjunto. Las monedas que caen allí se quedan allí, invisibles sin túnica.
- **Cómo hacerlo:**
  - nada de estado en `static var`;
  - los conjuntos están en el grupo `&"arcanos"`;
  - `Jugador` emite `atuendo_cambiado(id)` y los conjuntos lo escuchan.
- **Implementado (`vista-arcana`):** el menú de equipo también niega el cambio de vestimenta sobre suelo arcano; `activo` falso deja lo `SIN_TUNICA` como el mundo de siempre (el pretil existe antes de la derrota); el puente nace en x = 28,0 (el borde de la cámara) para que el suelo sea continuo.
- **Ficha nueva** `ia/conocimiento/mecanicas/vista_arcana.md`: es una mecánica que se va a reutilizar por todo el juego.

### 5.3 Blancos fijables (`Fijador` y `BolaFuego`)
- Hoy los dos tipan el objetivo como `Enemigo`. Se generaliza con un **contrato «fijable»**, como el de golpeable:
  - `punto_fijado() -> Vector3`;
  - `se_puede_fijar() -> bool`;
  - `alcance_fijado: float`;
  - el grupo `&"fijables"`.
- `Enemigo` lo cumple (con `esta_vivo()` dentro) y `CristalDrazgo` también.
  - `Fijador.a_tiro()` busca en el grupo.
  - `BolaFuego._objetivo` pasa a ser un `Node3D` con el contrato.
- `Devolucion` no cambia: sigue buscando enemigos.
- No se rompe nada: el jefe a 20 m, el resto a 9 m y lo que está a la espalda cuenta como más lejos. Los guiones `zoom`, `combate`, `lateral` y `muestra_mago_vuelo` siguen en verde.

### 5.4 `CristalDrazgo`
- Escena `cristal_drazgo.tscn`. El modelo sale de Blender: bipirámide facetada, cobalto, con un núcleo que brilla.
- **Exporta:**
  - `escala`, `altura_centro` y `alcance_fijado`;
  - `interactuable` (con las claves de sus textos);
  - `periodo_pulso`.
- **Métodos:** `intensificar()`, `marcar_fijado(fijado)`, `romper()` y `parpadear()`.
- **Señales:** `roto`, `examinado` y `golpeado_con_acero`.
- **Golpeable:** `recibir_golpe(golpe)`:
  - si es una bola del bastón (impacto o explosión), `romper()`;
  - si no, devuelve `&"rebote"`, con chispas cobalto y su señal.
- **Aspecto:**
  - núcleo #2A55FF y aristas #8FB0FF;
  - gira 20°/s y sube y baja 3 cm cada 2,4 s;
  - una luz cobalto de 4–6 m de alcance, sin sombras.
  - Nada blanco.
- **Las tres copias:**
  - la de la pila: ×1,25, centro a 1,3 m, interactuable, alcance de fijado 12 m;
  - CO y CE: ×1,0, centro a 3,6 m, no interactuables, alcance de fijado 14 m.

### 5.5 La puerta grande y su sello (amplía `PuertaDrazga`)
- **`PuertaDrazga`** gana `abrir_con_atascos(segundos, atascos)`, donde cada atasco es `[fracción, pausa]`, y `estremecer(cm, segundos)`. Sus valores por defecto dejan la puerta del tramo 2 como está.
- **`SelloPuerta`:** dos mitades, con `apagar_mitad(lado)` y `deshacer()`.
- **`HiloLuz`:** el rayo con pulsos de cada cristal al sello, con `recoger()`.
- **`SalaSello`** (hija de `Tramo4`) une las piezas:
  - el mensaje de la puerta;
  - la cuenta de la pista;
  - el orden libre de los cristales;
  - la apertura;
  - la recarga.

### 5.6 La panorámica
- **`Panoramica`** (hija de `Tramo4`): con la cámara isométrica no se ve el horizonte, así que la vista es un plano propio, con una `Camera3D` en **perspectiva** (unos 43° de vertical; ≈ 70° de horizontal en 16:9).
- **Guion de la primera vez** (los tiempos, exportados):

  | t (s) | Qué pasa |
  |---|---|
  | 0,0 | Barras de cine, sin control. El caballero anda hasta (32, 3,6) (a 3 m/s, ≈ 2,4 s: se espera a que llegue, con tope) y se asoma |
  | 1,8 | La cámara del juego sube y se abre (0,6 s); corte suave de 0,3 s a la cámara de la vista, por encima del hombro del caballero (2,2 m de alto y 1,6 m detrás: con 1,6 / 2,0 el pretil tapaba el poblado) |
  | 2,4 | Encuadre A: la bahía, a −80°, con cabeceo de **+11°** (el texto decía −4° y el esquema +4°, pero con las barras de cine la luna a +27° no entraba; `Panoramica.cabeceo_ab`) |
  | 2,4–9,6 | Barrido hasta +40°, con suavizado, y un desplazamiento lateral de 2 m que da paralaje al primer plano |
  | 9,6–11,6 | Vuelve a −5° y baja hasta −14°: el poblado |
  | 11,6–14,0 | Quieta sobre las luces del poblado |
  | 14,0 | Corte a la cámara del juego; fuera barras y vuelve el control |

- **«Contemplar»** repite el guion desde 1,8 s. Si las cinemáticas del juego se pueden saltar, esta también, con la misma regla.
- **Capas** (`tutorial_04_panoramica.png`):
  - **C0:** la geometría real del mirador.
  - **C1:** copas del Bosque Profundo bajando la ladera (MultiMesh real, de 20 a 150 m, visible solo durante el plano).
  - **C2–C5:** cuatro **telones**: cilindros de 195° de arco (de −120° a +75°) y de −25° a +30° de elevación, a 600, 1.500, 3.000 y 5.000 m, con texturas RGBA renderizadas en Blender. **Contrato con el arte:** `juego/arte/panoramica/telon_c2.png` … `telon_c5.png` y `telon_cielo.png`, RGBA ≈ 4096 × 1024, proyección cilíndrica, rumbo 0 = norte, positivo al este; `TelonPanoramica` las usa en cuanto existen. Mientras no existan, el juego pone siluetas planas provisionales de `MapaPanoramica`.
  - **El cielo:** el de la noche del tutorial.
- **Lo que se mueve:**
  - las luces del poblado (unas 40), como *sprites* que titilan;
  - el Aullido, animado sobre la Catedral, con ruido que se desplaza o con partículas.
- **La luna:** si la del cielo cae fuera del barrido, se pinta un disco en el telón del cielo, a +26° y 27° de altura, sin tocar la luz.
- **Los lugares, sus rumbos y sus luces** están en `tutorial_04_panoramica.json`, calculados con las celdas de `mapa_lordania.md`. Ahí se ve todo menos el interior de las cavernas de los Rumes.
- **Fuente del arte:** `arte/escenario/lordania/panoramica.py` construye la maqueta low-poly con ese JSON y renderiza cada capa como panorámica cilíndrica con alfa, de noche (≈ 4096 × 1024 por capa).
  - Si cambia el mapa del mundo, se vuelve a ejecutar.
  - Las luces van aparte, como datos, para que Godot ponga los *sprites*.
- **Rendimiento:** los telones, con compresión de VRAM y `visible = false` fuera del plano. Durante el plano, ≥ 60 fps.
- No cuenta como cambio de zona: es un plano de cine dentro del mismo escenario.

### 5.7 Estado, recarga y muerte
- **`EstadoJuego`**, todos a cero en `reiniciar_partida()`:
  - `cristal_pila_roto`;
  - `primer_fuego_visto`;
  - `vista_arcana_vista`;
  - `cristal_sello_oeste_roto` y `cristal_sello_este_roto`;
  - `puerta_sello_abierta`;
  - `panoramica_vista`.
- **Recargar en cada punto deja lo que toca:**
  - sombrero inspeccionado y cristal entero: cristal flotando, sellos ardiendo y sin repetir el aviso de atuendo;
  - cristal roto: sellos apagados y pila vacía;
  - los cristales de la sala, uno a uno, con sus hilos y su mitad del sello;
  - la puerta abierta, hundida.
  - Las cuentas de las pistas no se guardan: empiezan otra vez si sigue haciendo falta.
- **Sin peligro no hay muerte.** Si aun así se muere (depuración), se reaparece en el memorial de K y en el tramo 4 no se reinicia nada.
- **Menú «Avanzar»:** añade a `NivelTutorial.AVANCES` tres puntos para probar:
  - «tras el mago»: jefe vencido y sombrero sin mirar;
  - «sala del sello»;
  - «mirador».

## 6. Atmósfera, luz y sonido

- **La cámara, tras la derrota:**
  - braseros bajos (ya existen) y la luz cobalto del cristal;
  - roto el cristal, solo quedan los braseros y la luna;
  - el oratorio, con un brillo turquesa suave (una luz de 6 m, baja), motas turquesa que suben y glifos.
- **El pasillo:**
  - las lunas y la antorcha de §3;
  - raíces y hiedra como en el tramo 3 (`VegetacionCamara`), pero **ninguna sobre la cara del relieve**, como mucho en su marco;
  - losas levantadas en el tramo del este.
- **La sala:**
  - el haz de luna (32, 19,5);
  - luces cobalto en los cristales (4 m) y en el sello;
  - motas cobalto junto a los hilos;
  - sillares caídos junto al muro oeste, fuera de la línea de tiro.
- **El mirador:**
  - cielo abierto, viento y luciérnagas;
  - por encima de la balaustrada, un resplandor cálido muy tenue que sube del valle.
- **Colores:**
  - cobalto drazgo: núcleo #2A55FF y aristas #8FB0FF;
  - turquesa arcano: #5FE3D0 con alfa 0,45;
  - el blanco puro, solo para la esperanza.
- **Audio:** `docs/niveles/tutorial_04_audio.md`. **No descargues nada sin preguntarme.**

## 7. Valores de ajuste iniciales

En un Resource o en variables exportadas, para cambiarlos jugando.

| Parámetro | Valor inicial |
|---|---|
| Cristal de la pila: escala / centro / giro / pulso | ×1,25 / 1,3 m / 20°/s / 2,0 s |
| Cristales de la sala: escala / centro / plinto / columna | ×1,0 / 3,6 m / 2,4 × 2,4 × 1,3 m / radio 0,35 hasta 3,0 m |
| Alcance de fijado: cristal de la pila / de la sala | 12 m / 14 m |
| Pulso fijado / intensificado | 0,8 s / 1,0 s y brillo ×1,6 |
| Estallido: fogonazo / pausa de golpe / esquirlas | 0,25 / 0,1 / 0,8 s |
| Onda del estallido: velocidad / desfase entre sellos | 8 m/s / por geometría (≈ 0,4 s: salida ≈ 0,8 s, entrada ≈ 1,2 s) |
| Apagado de cada sello | 1,2 s, de las puntas al centro |
| Vuelta al sombrero: giro / ida / quieta / vuelta / enfriamiento | 0,4 / 0,6 / 1,0 / 0,6 s / 6 s |
| Mensaje del acero: enfriamiento | 4 s |
| Bloqueo con el cristal pendiente: enfriamiento | 5 s |
| Pista de fijar: cámara / sala | 30 s desde el panel / 60 s desde el mensaje de la puerta |
| Cambio de atuendo | 0,35 s |
| Primer fuego: gesto | 0,9 s |
| Vista arcana: fundido / deriva de cámara / radio del zumbido | 0,6 s / peso 0,35 durante 2,5 s / 9 m |
| Zumbido del cristal: radio / subida al fijarlo | 10 m / +3 dB |
| Puerta: hundimiento / atascos | 7,0 s / al 30 % (0,5 s) y al 65 % (0,7 s) |
| Puerta: estremecimiento por cada cristal | 5 cm en 0,6 s |
| Hilos: grosor / pulsos | 0,05 m / 1 por segundo |
| Panorámica: vertical / barrido / desplazamiento / duración | 43° / de −80° a +40° en 7,2 s / 2 m / 14,0 s |
| Oro por vasija del oratorio | 2–4 monedas |

## 8. Fases de trabajo y cuándo están hechas

| Fase | Contenido | Hecha cuando… |
|---|---|---|
| **F1 Greybox** | §2 y §3 del tramo 4, la costura y el «Continuará…» en ⑪ | Voy de la cámara a la bajada andando, sin carga ni costuras, y nada me tapa |
| **F2 Atuendo rápido** | §5.1 | Con la cruceta alterno caballero y hechicero en la demo y en el tutorial; el fijado se cambia con el stick |
| **F3 Fijables y cristal** | §5.3, §5.4 | Fijo un cristal en una escena de muestra y la bola le llega desde cualquier sitio; la espada rebota |
| **F4 El cierre de la cámara** | ①, ②, ③ y §5.7 | Sin texto entiendo que el cristal me retiene, que el acero no sirve y que la túnica sí |
| **F5 Vista arcana** | ④, ⑤, §5.2 | Con la túnica aparece el puente; sin ella, solo se oye; nunca me caigo |
| **F6 La sala del sello** | ⑥, ⑦, ⑧, ⑨, §5.5 | Veo qué sostiene la puerta; al romper los cristales noto que avanzo; la puerta pesa |
| **F7 Panorámica** | ⑩, ⑪, §5.6 | Me asomo, veo Lordania entera de noche y sé adónde voy |
| **F8 Arte y atmósfera** | §6 y las piezas nuevas | El relieve se lee si lo miro; ≥ 60 fps en todo el tramo y en la panorámica |

**No en esta tarea:** la bajada al poblado, otros atuendos, más usos de la vista arcana y la música.

## 9. Textos exactos

| Clave | Texto |
|---|---|
| `t4_atuendo` | {atuendo} Cambiar de atuendo |
| `t4_examinar` | {interactuar} Examinar |
| `t4_cristal_examinar` | Una energía fluye de él. Parece que se puede romper. |
| `t4_cristal_acero` | El acero no lo dañará. |
| `t4_fijar` | Puedes fijar objetivos con {fijar}. |
| `t4_abrir` | {interactuar} Abrir |
| `t4_puerta_sellada` | Un conjuro poderoso sella la puerta. |
| `t4_contemplar` | {interactuar} Contemplar |
| `t3_bloqueo_salida`, `t3_tunica`, `t3_inspeccionar`, `fin_seccion` | Ya existen; se reutilizan |

## 10. Qué no hacer

- Nada de blanco puro que no sea esperanza: ni el destello del cambio ni las luces del poblado.
- No le pongas luz, mensaje ni cámara al relieve: si se destaca, se pierde la gracia.
- No cambies la velocidad ni el daño de la bola del bastón; solo el tipo de su objetivo.
- Sin enemigos ni checkpoint en esta parte. Sin fundidos ni cargas entre zonas: el corte de la panorámica es un plano dentro de una cinemática.
- No edites los `.glb`; las piezas nuevas salen de scripts de Blender. No descargues recursos.
- No añadas mecánicas que no estén aquí sin preguntarme.

## 11. Decisiones

De Álvaro, el 20-12-2026:
- **Botones:** la cruceta ← → solo cambia de atuendo, como una ruleta sin botón fijo por atuendo. El enemigo fijado se cambia con el stick derecho. El menú de equipo sigue en Start, para depurar.
- **El sombrero va primero.** El cristal te manda a él si no lo has inspeccionado.
- **El cristal de la pila:** la espada no lo daña y una bola lo rompe. Estalla con un sonido suave, en cobalto, y abre los dos sellos. No deja nada.
- **Pistas de fijar:** 30 s en la cámara, sin contar la cámara oculta, y 60 s en la sala, contados desde el primer mensaje de la puerta.
- **El color drazgo** es el azul cobalto eléctrico. Los cristales de la sala son como el de la pila, para que se reconozcan.
- **La sala:** la puerta drazga se hunde, más grande y más lenta, atascándose. Los cristales hay que fijarlos sí o sí.
- **El relieve es silencioso.** Los hilos van al sello y el segundo cristal solo se intensifica.
- **El primer disparo** lleva su gesto.
- **Vista arcana:**
  - el camino solo existe con la túnica;
  - la única pista es su zumbido, que empieza tras la derrota;
  - color turquesa etéreo;
  - el primero está en la cámara del mago y lleva a una sala con vasijas con oro y una sola llama;
  - es una mecánica para todo el juego.
- **La panorámica** se ve desde un acantilado: todo Lordania, con la capital y el castillo, menos el interior de las cavernas de los Rumes.

Aprobado también por Álvaro el 20-12-2026, tras revisar este documento:
- **El puente y el oratorio** flotan sobre la ladera, al este, y encima se va de mago a la fuerza: no se puede cambiar de atuendo.
- **La primera vez que se revela el puente**, la cámara se deja llevar hacia él sin quitar el control.
- **Mientras se abre la puerta**, la cámara se deja llevar hacia ella sin quitar el control.
- **Los nombres, los textos y el motivo del relieve** son los de este documento.
- **El gesto del primer disparo** lleva su propio clip, `mirar_baston` (tarea `clip-mirar-baston`).
