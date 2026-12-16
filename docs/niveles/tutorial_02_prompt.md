# Tarea: tutorial 02, «El santuario de Elanda» (segundo tramo del Bosque Profundo)

Vas a construir en Godot el segundo tramo del tutorial: las ruinas drazgas que empiezan donde hoy pone «Continuará…». Este documento es la especificación. El mapa cenital está en `docs/niveles/tutorial_02_mapa.png` y su fuente, con todas las coordenadas, en `docs/niveles/tutorial_02_nivel.json`: ábrelos antes de planificar. Los números ①–⑳ del mapa son los *beats* que se describen aquí, y las coordenadas coinciden con las de la imagen (salvo la rampa y la repisa del arquero y el ancho del foso, que cambiaron en `t2-greybox`: el PNG aún pinta lo antiguo; manda el JSON). El reparto en tareas, con su petición lista para `/game-refine`, está en `docs/niveles/tutorial_02_tareas.md`.

## 0. Antes de tocar nada

1. Sigue el protocolo de `CLAUDE.md`. Fichas que vas a necesitar: `tutorial`, `enemigos`, `proyectiles`, `defensa`, `movimiento`, `memorial`, `objetos_y_oro`, `camara_y_fijado`, `interfaz_y_controles` y la estructura `escenario_niveles`. **Reutiliza lo que exista, no dupliques nada.** El tramo 1 ya tiene esqueletos con y sin escudo, arquero, esqueleto mago, bolas devueltas, voltereta, memorial, vasijas con oro, llamitas, checkpoints, `IconosEntrada`, avisos, mensajes narrativos, cine y secuenciador. Este documento solo especifica lo nuevo y lo que cambia.
2. Cada tarea de `tutorial_02_tareas.md` pasa por `/game-refine` → `/game-implement` → `/game-commit`, y su SPEC cita las secciones de este documento que cubre.
3. GDScript con tipos. Cuando uses por primera vez un concepto de Godot, explícamelo en dos o tres líneas, con su equivalente en Java si lo tiene.
4. Si al implementarlo cambias algo del diseño, actualiza este documento y el JSON.

## 1. Intención del nivel

Tras enterrar al aliado, el caballero cruza el derrumbe y entra en un santuario de los drazgos, la civilización que habitó Lordania antes que los humanos, dedicado a Elanda, la diosa de la esperanza, y medio tragado por el bosque. Es un lugar viejo y solemne. El jugador **sube**: cada terraza le aleja del bosque y le acerca al cielo. Afianza lo aprendido en combates cortos, aprende a **rodar** bajo una lluvia de flechas y, en lo alto, ve morir a otro caballero devolviendo el fuego de unos magos: tendrá que **devolver el fuego** él mismo para seguir. Cada pico va seguido de un respiro con una estatua de Elanda, como un rezo.

Tono «dark souls cozy»: melancólico, nunca gore. **El blanco puro sigue reservado para la esperanza.** La luna es azulada; los braseros, naranja apagado; el fuego de los magos, naranja con un halo violeta.

## 2. Sistema de coordenadas, alturas y cámara

- **Coordenadas locales del tramo**, en metros. X = este, Z = sur (−Z = norte, arriba en el mapa), Y = arriba. El origen (0, 0) es la esquina superior izquierda del mapa.
- **En el mundo del tutorial 01: X = x + 74 y Z = z − 55,5.** La entrada (12, 65,5) cae en (86, 10), el derrumbe del tramo 1. Pon el tramo bajo un nodo `Tramo2` desplazado (74, 0, −55,5) y usa dentro las coordenadas locales de este documento.
- **Alturas del suelo** (Y del tramo 1: las ruinas del vado están a +0,5):

  | Zona | Y |
  |---|---|
  | Z5 entrada y atrio, Z6 patio | +0,5 |
  | D1 hornacina | −0,5 (la bajada baja 1 m) |
  | Escalinata 1 | de +0,5 a +2,5 |
  | Z7 plaza, D2 cornisa y balcón, Z8 paso y patio, Z9 pasaje | +2,5 |
  | Z8 rampa / repisa | de +2,5 a +5,5 / +5,5 |
  | Z10 escalinata | de +2,5 (z = 50,5) a +8,5 (z = 18,5) |
  | Z10 galería, D3 balcón, Z11 terraza y antesala, Z12 plataforma | +8,5 |
  | Z12 galería de los magos | +9 |
  | Foso | sin fondo |

- **Regla de verticalidad: siempre se sube alejándose de la cámara.** La cámara mira hacia el noroeste, así que lo que está al norte o al oeste del caballero queda «detrás» en la pantalla. Todas las subidas van al norte y todo lo alto (repisa, galería, galería de los magos) está al norte o al oeste de donde está el jugador. Así nada de arriba le tapa nunca.
- **Muros del lado de la cámara** (cara sur y cara este de cada espacio): de 1 m como mucho o con un sombreador de recorte que los desvanezca cuando quedan entre la cámara y el caballero. Afecta sobre todo a la sala del foso: los muros (120, 29,5) → (120, 34,6) → (103,5, 34,6) son bajos.
- **Peldaños drazgos:** la colisión es siempre una rampa; los escalones solo se ven. La pendiente máxima es de unos 16° (la de la escalinata 1).
- **Límites:** fuera de lo transitable hay bosque cerrado o muros drazgos con colisión y, detrás, paredes invisibles. Más allá, más árboles y ruinas de fondo, para que nunca se vea el vacío salvo en el foso.

## 3. Zonas

| Zona | Geometría | Función | Intensidad |
|---|---|---|---|
| **Z5 Atrio de Elanda** | Entrada: camino de 4 m (12, 65,5) → (12,2, 59) → (12,5, 54). Atrio: claro de 6 m de radio con centro en (12,5, 48). Al patio: camino de 4,5 m (18, 47) → (23,5, 46,5) | Umbral y primera Elanda | baja |
| **Z6 Patio de las raíces** | Polígono (24, 41), (38, 39,5), (42,5, 44), (41, 52,5), (29, 54), (24, 50) | Combate sencillo | media |
| **D1 Hornacina hundida** | Bajada de 2,8 m (40,5, 50,5) → (44, 54,5) → (47,5, 56); claro de 3,6 m de radio con centro en (51, 57) | Desvío: oro | baja |
| **Escalinata 1** | Camino de 4 m (33, 40) → (33,5, 32,5) | Subida y CP3 | baja |
| **Z7 Plaza de la diosa rota** | Claro de 8 m de radio con centro en (34, 23) | Emboscada | media-alta |
| **D2 Balcón de las raíces** | Cornisa de 2,6 m (26,5, 20,5) → (21, 18) → (15, 18,5) → (11, 21); claro de 2,6 m de radio con centro en (8,5, 22,5) | Desvío: llamita | baja |
| **Z8 Paso y patio del arquero** | Paso de 4 m (40, 17,5) → (46, 14,5) → (53, 15) → (57,5, 18,5). Patio: polígono (56, 19), (66, 17,5), (70,5, 21,5), (70, 30), (63, 33), (56,5, 30,5), (54,5, 24). Rampa en zigzag de 2,4 m (69, 22) → (69,5, 17,5) → (68,5, 15,8) → (60, 15,5) → (61,5, 12). Repisa: polígono (61, 7,5), (71, 7,5), (72,5, 13,5), (64, 14), (61, 12) | Presenta al arquero | media |
| **Z9 Pasaje de los relieves** | Camino de 4 m (66,5, 31,5) → (68,5, 40,5) → (73,5, 48,5) → (80,5, 51,5) → (83,6, 52,6) → (86,64, 52,6) | Respiro, narrativa | baja |
| **Z10 Escalinata de los arqueros** | Escalinata de 6 m (eje x = 86,64): polígono (83,64, 51), (89,64, 51), (89,64, 18), (83,64, 18) (el arranque, de 50,5 a 51, es llano para empalmar con el pasaje). Galería: polígono (76,5, 18,5), (81, 18,5), (81, 40,5), (76,5, 40,5). Entre las dos, un muro de contención de 2,64 m de grueso (x 81–83,64) de (82,3, 19,5) a (82,3, 49,5), que baja con la escalera: su remate va 0,6 m sobre la escalinata, con tope en la galería | Rodar bajo las salvas | alta |
| **D3 Balcón de la galería** | Claro de 2,6 m de radio con centro en (78,8, 42,5) | Desvío: llamita y oro | baja |
| **Z11 Terraza del santuario** | Polígono (75,5, 18,5), (75,5, 9), (79,5, 5,5), (95,5, 5), (99,5, 9), (99,5, 16), (93,5, 18,5). Antesala: camino de 3,5 m (99, 13) → (101,2, 18) → (101,2, 27,5) → (104,5, 27,5) | Respiro, presagio | baja → media |
| **Z12 Sala del foso** | Plataforma: polígono (104, 20), (119,5, 20), (119,5, 34), (104, 34). Galería de los magos (inalcanzable): polígono (104,5, 8,15), (119, 8,15), (119, 16,65), (104,5, 16,65). Foso sin fondo entre z = 16,65 y z = 20 (3,35 m), de x = 104 a x = 119,5 | Clímax | muy alta |
| **Salida** | Puerta drazga en el muro este, de (119,5, 25,5) a (119,5, 29,5). Detrás, el camino (119,5, 27,5) → (126, 27,5): es lo que continuará (zona del jefe) | | |

**Zonas de enemigos** (para `zona_en()`; los pasos, pasajes, cornisas, la terraza y la antesala no son de ninguna): `t2_patio` (Z6), `t2_plaza` (Z7), `t2_arquero` (patio, rampa y repisa de Z8; **no** el paso), `t2_escalinata` (escalinata, galería y D3) y `t2_foso` (plataforma y galería de los magos).

## 4. Recorrido beat a beat

### ① Paso entre los escombros, en (12,2, 61)
- **Cambios en el tramo 1:** el trigger «Continuará…» de z = 12,4 y el cambio de escena a la demo desaparecen de ⑮. Se mantiene el bloqueo suave de ⑮: sin el memorial del aliado formado no se sale. El derrumbe de (86, 10,5) (coordenadas del tramo 1) deja de cerrar: sus rocas quedan a los lados, en (9,5, 61,2) y (14,8, 60,4) (locales), con un paso de unos 2,6 m entre ellas. Abre los límites del tramo 1 para que el camino siga sin costuras.
- Sin cinemática ni pantalla de carga. El paso estrecho es el umbral entre las ruinas humanas del vado y lo drazgo: piedras más grandes, otra forma de tallarlas.

### ② Elanda cubierta de musgo, en (12,5, 44,5)
- **Puerta drazga:** un arco ciclópeo de (9,2, 54,5) a (15,8, 54,5), con muros a los lados de (5,5, 54,5) a (9,2, 54,5) y de (15,8, 54,5) a (19,5, 54,5). Raíces gruesas lo abrazan.
- Al cruzarlo, el atrio, y al fondo, enmarcada por el arco, la **estatua E1** (variante con musgo) en (12,5, 44,5), mirando al arco por el que se llega (como todas, recibe al caballero), bajo un haz de luna. Es la primera imagen del tramo.
- **Estatuas de Elanda (todas):** usan el modelo de la estatua de la diosa en dos variantes nuevas (`musgo` y `rota`, §5.6). **No** son la estatua de la demo: ni velas, ni ofrecer esperanza, ni viaje. Al acercarse, aviso flotante «{interactuar} Observar»; al interactuar, mensaje narrativo «Elanda, diosa de la esperanza». Sin destello: no son objetos que se usen. Las ilumina la luna.

  | Estatua | Posición | Variante | Mira | Interactuable |
  |---|---|---|---|---|
  | E1 | (12,5, 44,5) | musgo | al arco (sur) | sí |
  | E2 | (34, 22,5) | rota | a la escalinata (sur) | sí, sin enemigos vivos en la plaza |
  | E3 | (52,6, 54,4) | rota | al centro de la hornacina | sí |
  | E4 | (87,5, 8,5) | musgo | a lo alto de la escalinata (sur) | sí |
  | E5 | (111,8, 9,45) | musgo | a la plataforma (sur) | no (tras el foso) |

- **Vasijas del atrio:** (7,6, 50,8) con oro, (8,2, 45,2) vacía y (17,2, 44,6) con oro. Cada vasija con oro suelta 2 monedas. Primera vez que el jugador ve vasijas: aquí no hay peligro.
- Un árbol ha reventado las losas en (18,2, 51,8). Una **antorcha** en (23,5, 43,5), a la entrada del patio, tira del jugador hacia el este.

### ③ Patio de las raíces, en (34, 47)
- Combate sencillo de repaso. **P1**, esqueleto con escudo, de pie en (37, 45,5) mirando a la entrada (24, 46,5). **P2**, esqueleto sin escudo, dormido en un montón de huesos en (30,5, 50,5): se alza cuando el jugador entra en la zona.
- Un árbol grande en (32,5, 44,5) y pilares rotos en (26,5, 42,5) y (39,5, 51,5) parten el espacio: se puede jugar con ellos.
- Sin textos. Para qué: comprobar que bloquear y contraatacar se han quedado, con un segundo enemigo que obliga a no olvidarse de la espalda.

### ④ Desvío: hornacina hundida, en (51, 57)
- Una bajada estrecha de musgo, de (40,5, 50,5) a (47,5, 56), baja 1 m hasta una hornacina con un haz de luna en (51, 57) que entra por un hueco del techo, y niebla baja.
- Dentro, la **estatua E3** (rota) en (52,6, 54,4) y tres vasijas: (49, 59,5) con oro, (53,5, 58,8) con oro y (54,1, 56) vacía. Un goteo de agua suena en (51, 57).
- Luciérnagas en la bajada, en (44,5, 54), para que se vea desde el patio.

### ⑤ Escalinata a la plaza y CP3, en (33,3, 36)
- Rampa con peldaños pintados de (33, 40) a (33,5, 32,5), de +0,5 a +2,5. **CP3** en (33,5, 32,5), arriba del todo, antes de la plaza.

### ⑥ Plaza de la diosa rota: la emboscada, en (34, 23)
- La plaza: claro de 16 m con la **estatua E2** (rota) en el centro, en (34, 22,5), bajo un haz de luna, y cuatro pilares en (27,8, 16,8), (40,2, 16,8), (27,2, 29,6) y (40,8, 29,6). En los muros oeste y este hay dos hornacinas con huesos.
- **F1**, esqueleto con escudo, de pie al fondo en (34, 16), mirando al sur, junto a una antorcha en (34, 13,8). **F2** y **F3**, esqueletos sin escudo, **dormidos** en las hornacinas, en (27, 25,5) y (41, 25,5).
- **Trigger** de un solo uso en la línea z = 27, de x = 28 a x = 40:
  - F1 echa a andar hacia el jugador rodeando la estatua: (34, 16) → (30,2, 20,2) → (32,5, 26).
  - A los 0,6 s, F2 y F3 se alzan (1,5 s). Ya en pie, buscan los flancos: (27, 25,5) → (29, 28,5) y (41, 25,5) → (38,5, 28,8), y desde ahí la táctica de flanqueo (§5.4).
  - **F4**, esqueleto sin escudo, dormido bajo un montón de huesos junto a uno de los dos pilares sur (en (28,8, 28,0) o (39,2, 28,0); los pilares quedan fuera del claro). A los **5 s de tiempo en la plaza** desde el trigger (el contador solo corre con el caballero vivo y dentro) se alza en el sitio más lejano al caballero, a su espalda, para cerrarle la retirada. Sale siempre. Se une al grupo como si hubiera estado desde el principio (ese es su puesto).
  - La cámara abre el encuadre un 15 % mientras dura el combate.
  - Salir de la zona no cura a nadie: vuelven a su puesto con la vida que tengan.
- Para qué: mientras el escudo te entretiene de frente, te llegan golpes por los lados. Es la lección del aliado vista desde dentro. Se gana retrocediendo hasta tenerlos a todos delante o quitándose primero a los que no tienen escudo.
- Al morir, **F1 suelta una llamita** (fija, como el esqueleto del claro del tramo 1).

### ⑦ Desvío: balcón de las raíces, en (8,5, 22,5)
- Desde el oeste de la plaza sale una cornisa estrecha de musgo, (26,5, 20,5) → (21, 18) → (15, 18,5) → (11, 21), medio tapada por arbustos en (25,3, 18,2) y (23,8, 21).
- Al final, un balcón asomado al bosque con una **llamita** en (7,8, 22,8) y luciérnagas en (10, 22). Su brillo blanco se ve desde el final de la cornisa (desde la plaza queda fuera de pantalla; `t2-atmosfera` guiará con luciérnagas).

### ⑧ Presagio: una flecha se clava a tu lado, en (46, 14,5)
- El paso sale de la plaza hacia el este. Hay un **poste** de madera en (50,5, 16,6).
- **Trigger** de un solo uso en la línea x = 46, de z = 12,5 a z = 16,5. Al cruzarlo sale una sola flecha desde la repisa, sin nadie a la vista, de (66, 11) a (50,5, 16,6), que se clava en el poste con un golpe seco. La flecha se queda clavada hasta que se reinicie la zona.
- El jugador mira hacia arriba a la derecha y ve al arquero en su repisa, recortado contra el brasero. Para qué: presentar al enemigo nuevo antes de que pueda hacerle daño.

### ⑨ Primer arquero en alto, en (62, 25,5)
- **E1 y E2**, dos esqueletos con espada y sin escudo, en la repisa a +5,5 en (67,5, 9,5) y (65,5, 12,3), mirando hacia (55, 18), junto a un brasero en (69,5, 9). Esperan arriba de la rampa y pelean si subes; E2 suelta una llamita de esperanza al caer. Tres vasijas de oro (8 monedas) en la repisa compensan la cuesta.
- **S1**, esqueleto sin escudo, de pie en el patio en (62, 25,5). Pilares en (57,2, 20,6) y (68,6, 29,4): se puede usar uno de cobertura contra las flechas.
- **La rampa**, en zigzag de (69, 22) a (61,5, 12), sube a la repisa. La deja a la vista el brasero de arriba. Para qué: el arquero en alto se puede alcanzar. Matarlo es opcional; dejarle vivo cuesta flechas.

### ⑩ Pasaje de los relieves, en (77,5, 50,5)
- Respiro. El pasaje baja del patio del arquero hacia el sureste. En la pared norte del último tramo, un **relieve** de (74,5, 46,2) a (80,5, 48,8): drazgos (altos, de hombros anchos y orejas largas) ofreciendo una llama a Elanda. **PROVISIONAL**: Álvaro decidirá qué cuenta. Luciérnagas en (71,5, 43,5).
- **Promesa:** encima del pasaje, 6 m más alto, se ve el balcón D3 con el brillo de su llamita. Todavía no se puede llegar. Se alcanzará por arriba (⑬).

### ⑪ Umbral de la escalinata: aprender a rodar, en (89, 47,5)
- **CP4** en (82, 51,7), en el pasaje, antes del umbral.
- **Trigger** de un solo uso (guardado en `EstadoJuego`) en la línea z = 47,5, de x = 85 a x = 93. Al cruzarlo:
  - A1, A2 y A3, en la galería (§⑫), tensan los arcos a la vez: crujido, ojos encendidos.
  - Sueltan la primera salva, **en tiempo normal** (se probó una cámara lenta y confundía; decidido tras jugar `t2-arqueros`). Esta salva apunta a donde está el jugador, sin adelantarse: rodar de lado la esquiva siempre.
  - Aviso «Pulsa {rodar} para rodar y esquivar.» Se queda hasta la primera voltereta o 8 s, como «{atacar} Atacar» en el tramo 1.
- Para qué: enseñar en el momento justo, sin parar el juego, y con una primera salva que se puede esquivar con holgura.

### ⑫ Subir bajo las salvas, en (89, 34)
- La escalinata: 8 m de ancho, 32 m de largo, de +2,5 a +8,5, con braseros en lo alto, en (85,5, 17,5) y (92,5, 17,5), que tiran del jugador.
- **A1, A2 y A3**, arqueros, en la galería en (80,6, 37), (80,6, 30,5) y (80,6, 24), pegados al canto y mirando al este. Disparan en salvas con el director de disparos (§5.3) mientras el jugador está en `t2_escalinata`.
- **G1**, esqueleto con escudo, espera arriba en (86,64, 21,5). **Trigger** en la línea z = 34, de x = 83,64 a x = 89,64: al cruzarlo, G1 baja a su encuentro pegado al suelo, (86,64, 21,5) → (86,64, 29), y pelea en mitad de la escalinata. Si el jugador pasa a la galería (al otro lado del muro), G1 deja de perseguirle y vuelve a su puesto.
- La cámara queda **obligada a lejos** (zoom máximo, sin poder acercar) mientras viva algún arquero, en la escalinata y en la galería, para que se vean a la vez los arqueros y el jugador.
- Los arqueros solo disparan **a tiro**: A1–A3 a menos de 26 m; ninguno tira a un jugador lejano.
- Para qué: las flechas llegan por el flanco oeste mientras G1 ataca de frente. Cubrirse de lado es lento, así que la respuesta fiable es **rodar**: el espacio premia lo que se acaba de enseñar.
- Las flechas atraviesan a los esqueletos: solo chocan con el caballero y con el escenario.

### ⑬ Galería de los arqueros (opcional), en (78,8, 33)
- Desde la terraza se entra a la galería por su extremo norte. Allí espera **G2**, esqueleto sin escudo, en (78,5, 27,2), mirando al norte.
- Al entrar el jugador por el norte, A1–A3 se **reagrupan** (marcha guionizada, sin tirar) en una línea a lo ancho del pasillo, en z = 36 (x 80,2 · 78,75 · 77,3), de cara al norte. Desde ahí tiran por turnos, uno cada 2 s en total, girándose hacia él; si otro esqueleto le tapa la línea, ese turno pasa a otro o espera. Si el jugador se acerca a menos de 9 m de la línea, pasan a **salvas** (cada 3 s) y vuelven a turnos al alejarse.
- Cuando el jugador llega a 9 m de la línea se alza **G3**, esqueleto con escudo, 6 m detrás de él (al norte, entre huesos): o le planta cara y se expone a las flechas, o va a por los arqueros mientras G3 se le acerca. Muere con el resto; al morir el jugador, G3 vuelve bajo tierra y la línea se repite.
- Al fondo, el **balcón D3**: una **llamita** en (78,8, 43,4) y dos vasijas con oro en (77, 41,3) y (80,6, 41,4). Es la promesa de ⑩ cumplida.

### ⑭ Terraza del santuario, en (87,5, 8,5)
- Respiro en lo alto. La **estatua E4** (musgo) en (87,5, 8,5), mirando al sur, bajo un haz de luna, enmarcada al llegar a lo alto de la escalinata. Luciérnagas en (82, 12) y viento en (87,5, 12,5).
- Los arqueros ya no disparan: la terraza no es de su zona.
- **Presagio de los magos:** desde aquí se oyen explosiones apagadas (emisor 3D en (111,8, 12,65), con distancia máxima grande) y, sobre el muro del este, destellos naranja y violeta cada 3 s. Como los choques del tramo 1, el sonido guía.

### ⑮ Antesala y CP5, en (101,2, 23)
- La antesala, de (99, 13) a (104,5, 27,5), con **CP5** en (101,2, 23). Paredes chamuscadas, piedra ennegrecida y alguna brasa flotando: aquí ha habido fuego. Las explosiones suenan ya cerca.

### ⑯ Trigger de la cinemática, en (105,5, 31,5)
- **Trigger** en la línea x = 105,5, de z = 21 a z = 33,5. Solo la primera vez (indicador `cinematica_foso_vista` en `EstadoJuego`):
  - se bloquea el control y el caballero camina solo hasta unos (107, 27,5);
  - entran las barras de cine;
  - la cámara pasa al **encuadre de la cinemática**, de (104, 6) a (119,5, 25), en 1,2 s. Mantiene el ángulo isométrico.

### ⑰ El caballero devuelve una bola y cae ante tres, en (111, 21,5)
- **Actores:**
  - **K**, un caballero: el modelo del aliado con capa y penacho burdeos (`#7A2E2E`) por override de material. Está en (111, 21,5), al borde del foso, mirando al norte, con el escudo alzado.
  - **M1–M4**, esqueletos magos, en la galería de enfrente: (106,5, 15,7), (109,5, 15,7), (112,5, 15,7) y (115,5, 15,7) (a 1 m del filo, para que entren en pantalla), mirando a K. Detrás, la **estatua E5** en (111,8, 9,45), con dos braseros en (105,5, 9,65) y (118,2, 9,65).
- **Guion** (tiempos orientativos; todos en variables exportadas):

  | t (s) | Qué pasa |
  |---|---|
  | 0,0 | K en guardia. M2 empieza a conjurar (manos juntas, ojos violeta) |
  | 0,8 | Sale la bola de M2. Impacta hacia 1,8: bloqueo normal, con chispa y empujón de 0,2 m |
  | 2,8 | M3 conjura. K **baja el escudo del todo** (que se vea) |
  | 3,2 | Sale la bola de M3. Justo antes del impacto (≈ 4,0), K alza el escudo, con un **destello en el canto** (es lo que enseña cuándo), y la para en ≈ 4,2: **defensa perfecta**. Destello, cámara lenta 0,3× durante 0,5 s. La bola sale devuelta, blanco dorada, hacia M3: (111, 21,5) → (112,5, 15,7) |
  | ≈ 5,4 | La bola alcanza a M3, que se desmorona. Sus huesos caen al foso |
  | 6,6 | M1, M2 y M4 conjuran **a la vez**, con un sonido más grave |
  | 7,0 | Salen las tres bolas. K para la primera (≈ 8,0). La segunda le estalla a los pies por el flanco (≈ 8,2): `recibir_dano`. La tercera (≈ 8,3; M4 la suelta 0,1 s después) le derriba: `caer`. Ha muerto |
  | 10,2 | Los tres magos se giran hacia el jugador. La cámara vuelve a él en 1,0 s y salen las barras |
  | 11,2 | Vuelve el control. Aviso «Alza el escudo con {bloquear} justo antes del impacto para devolver el fuego.», que se queda hasta la primera bola devuelta o 10 s. Empieza el director de los magos (§5.3); la primera bola, a los 1,5 s |

- Durante la secuencia, los magos y K están en modo guion, sin IA.
- La lección, sin texto: **de una en una se devuelven; tres a la vez te arrollan.**
- Si el jugador muere después, reaparece en CP5 sin cinemática. K sigue en el suelo; los magos vivos, en su puesto.

**Cámara de la sala del foso:** al entrar pasa sola al zoom «lejos» y no se puede acercar; al salir vuelve el que había. Desde que empieza el combate y mientras quede algún mago vivo, sigue así aunque el caballero salga (`TramoRuinas.encuadre_foso.sostener()`; ya implementado lo de la sala).

### ⑱ Devolver el fuego a los magos, en (112,5, 15,7)
- Los tres magos vivos disparan **de uno en uno**, por turnos (§5.3). El jugador solo puede matarlos devolviéndoles su bola: con defensa perfecta (alzar el escudo desde abajo justo antes del impacto) o con parry (guardia alzada y *atacar* a tiempo). Una bola devuelta mata a un mago.
- **Sin franja:** con los magos al filo (z = 15,7) y la devolución buscando blancos a 15 m (§7), se les puede devolver desde el borde y desde la altura de las columnas. Detrás de las **columnas rotas** de (107,5, 26) y (115,5, 26,5) las bolas no pasan: es el sitio para curarse. Ciclo del combate: cubrirse, salir, devolver, volver.
- **Red de seguridad:** si el jugador para 4 bolas sin devolver ninguna o recibe 3 impactos, aviso de 4 s «Baja el escudo y álzalo con {bloquear} justo antes del impacto».
- En el tutorial, la bola de estos magos quita **1** (en la demo, 2).
- **Caer al foso:** es un vacío sin fondo. Al pasar de Y −6 actúa el rescate que ya existe (`Jugador._reaparecer(false)`: fundido y vuelta al último suelo seguro) y, al reaparecer en el borde, el caballero **pierde 1 rombo**, con el destello rojo de siempre y sin empujón. Si era el último, muere y se aplican las reglas de muerte (§5.8). Mientras dura el rescate, el director de los magos espera y no suelta otra bola hasta 1,5 s después. Junto al borde no hay pretil: taparía las bolas.

### ⑲ La llamita cruza el foso, en (113, 24)
- Cuando cae el último mago: se apaga el emisor de explosiones y hay 2,5 s de silencio.
- Del sitio del último mago sale una **llamita** que cruza el foso flotando hasta el jugador, en 2,5 s, con un arco de 1,5 m de alto (por ejemplo (115,5, 15,7) → (113, 24)), y se recoge sola. La esperanza cruza el vacío.
- La **puerta drazga** del muro este, de (119,5, 25,5) a (119,5, 29,5), es una losa que se hunde en el suelo en 3 s, con polvo, un temblor leve de cámara y un retumbo. Detrás, una luz fría tenue.
- El **memorial** sobre K queda disponible: la zona ya no tiene enemigos vivos (`ReglasMemorial.puede_usarse()`). Es el memorial de siempre, con cinta burdeos. Opcional, pero es el sitio natural para descansar antes del jefe.

### ⑳ Salida hacia la zona del jefe, en (119,5, 27,5)
- Tras la puerta empieza el camino (119,5, 27,5) → (126, 27,5), que llevará a la zona del jefe (otro diseño).
- **Provisional,** hasta que exista la zona del jefe: un trigger en la línea x = 122, de z = 25,5 a z = 29,5, muestra «Continuará…» y carga la demo conservando esperanza y oro, como hacía ⑮.

## 5. Sistemas nuevos o que cambian

### 5.1 Un solo escenario: tramos en la misma escena
- El tutorial sigue en `tutorial.tscn`, **sin cambio de escena entre tramos.** `NivelTutorial` (759 líneas) se reparte en tramos: cada uno tiene sus datos puros (`MapaTutorial` para el tramo 1; `MapaRuinas` para este, con los datos del JSON) y su constructor, colgado de un nodo con su desplazamiento. `NivelTutorial` compone los tramos y responde a `zona_en()` y `suelo_en()` preguntando al tramo que contiene el punto.
- Las secuencias de este tramo van en sus propios nodos: `TramoRuinasCombates` (③, ⑥, ⑨, ⑫, ⑬) y `SecuenciaFoso` (⑯–⑳). `SecuenciaRuinas` pierde el cambio de escena.
- **Mide antes y después** el tiempo de arranque del tutorial y los fps (guion `tutorial_rendimiento`). Si el arranque crece mucho por construir por código, cachea lo pesado (rejilla del terreno, MultiMesh del bosque) en recursos generados en el editor, o reparte la construcción en varios fotogramas. Dímelo antes de elegir.

### 5.2 Orden de checkpoints y memoriales
- Hoy el memorial tiene orden 100 fijo, por encima de CP1 y CP2: con él, CP3–CP5 nunca sustituirían al memorial del aliado. Haz que cada checkpoint y cada memorial tengan su `orden` (exportado), según el avance:

  | Punto | Orden |
  |---|---|
  | CP1, CP2 | 1, 2 |
  | Memorial del aliado | 3 |
  | CP3 (33,5, 32,5), CP4 (82, 51,7), CP5 (101,2, 23) | 4, 5, 6 |
  | Memorial de K | 7 |

- Se conserva la regla: uno anterior no sustituye al último. En la demo, el memorial sigue funcionando igual.
- **Descansar a propósito manda:** formar o usar un memorial mueve siempre ahí la reaparición, aunque su orden sea anterior; los checkpoints automáticos sí respetan el orden.

### 5.3 Director de disparos (arqueros y magos)
- Un nodo `DirectorDisparos` que reparte los turnos de un grupo de tiradores (`Arquero` o `EsqueletoMago`), en lugar de que cada uno dispare por su cadencia.
  - **Modo salva** (A1–A3 con el jugador en la escalinata): todos tensan a la vez durante 0,6 s y sueltan con 0,15 s de desfase, apuntando con algo de adelanto a donde va el jugador. Una salva cada 3,0 s. La primera, la de ⑪, sin adelanto.
  - **Modo turnos** (magos, A1–A3 con el jugador en la galería): uno cada vez, por rotación entre los vivos. Para los magos, 2,4 s entre bolas con tres vivos, 2,0 s con dos y 1,8 s con uno, y una pausa de 1,0 s tras cada devolución.
  - Señales `tiro_soltado(tirador)` y `grupo_derrotado`.
- Los tiradores del director no disparan por su cuenta, pero conservan el aviso de siempre (tensar, conjurar).
- Implementado en `t2-arqueros` (arqueros); los magos lo usarán en `t2-sala-foso`. Adelanto de las salvas: 0,7 (la primera, 0).

### 5.4 Táctica de flanqueo (F2 y F3)
- `Esqueleto` gana una táctica exportable `FLANQUEAR`, con una referencia a su compañero frontal (F1). Antes del acecho, busca un punto a 2,2 m del jugador y a ±90° del eje jugador–F1, uno a cada lado. Llegado, acecha como siempre.
- Se mantiene «solo ataca uno a la vez» (decidido), pero con una **cadencia de grupo** de 0,9 s entre ataques de miembros distintos, para que la presión cambie de lado.
- El punto de flanco se recalcula cada fotograma y no cubre el paso: si el caballero retrocede, los flanqueadores (más lentos) se quedan atrás y acaban delante. Si no llegan en 5 s, o F1 ha muerto, acechan como cualquier esqueleto. Sin gracia al llegar. La cadencia de grupo se aplica a F1–F4 (`grupo_ataque`). F4 no flanquea.

### 5.5 Arqueros y magos del tutorial
- `Arquero`: zona por grupo, cadencia exportada, disparo de guion `disparar_a(punto)` (el presagio ya no lo usa: lo suelta `TramoRuinasArqueros` sin arquero), y flechas que solo chocan con el caballero y el escenario.
- `EsqueletoMago`: daño de la bola exportado (1 en el tutorial), `reinicio_memorial = false` y modo guion para la cinemática.
- `Devolucion.ALCANCE_BUSQUEDA`: de 12 a 15 m. Comprueba que la arena de la demo sigue bien; si no, hazlo exportable por mago.
- El aliado: `Aliado` admite el color de capa y penacho, para K.

### 5.6 Estatuas de Elanda
- **Arte:** dos variantes de la estatua de la diosa en `arte/escenario/estatua_diosa/` (parámetro del script, sin tocar la original):
  - `musgo`: piedra más oscura y gastada, musgo en el pedestal, los pies, los pliegues y los hombros (**nunca en el rostro**, según la biblia de arte), hiedra trepando por el pedestal, antorchas apagadas y alguna grieta;
  - `rota`: derrumbada por el tiempo, con un corte irregular en diagonal que deja en pie parte del torso y el brazo de la antorcha alta; los trozos (la cabeza con el yelmo, el resto del pecho, el brazo de la antorcha baja y el ala en dos) están caídos alrededor, también con musgo.
- Hasta que existan, sirve la estatua actual con un material más oscuro.
- **Juego:** un `Interactuable` con «{interactuar} Observar» que muestra «Elanda, diosa de la esperanza» con `mostrar_mensaje_narrativo()`. E5, sin interactuable.
- Cada estatua mira hacia donde llega el caballero, como si lo recibiera. La que está en una zona de enemigos (E2) no ofrece «Observar» mientras quede alguno vivo y no dormido, para que Y cure. El bosque deja un claro hacia la cámara delante de estatuas, vasijas, llamitas y arbustos.

### 5.7 Puerta drazga y llamita que vuela
- `PuertaDrazga`: una losa con colisión que, con `abrir()`, se hunde en 3 s con polvo, retumbo y temblor de cámara.
- `LlamaEsperanza` gana `volar_a(objetivo, duracion, altura_arco)`.

### 5.8 Muerte en este tramo
- Las reglas del tramo 1 (D19 de `poblados.md`): se reaparece en el último checkpoint o memorial según el orden de §5.2; los enemigos **vivos** de la zona donde se murió vuelven a su puesto con la vida llena; **los muertos siguen muertos**, magos incluidos; la esperanza y el oro se conservan.
- No se repiten: el presagio de ⑧, la primera salva de ⑪ y la cinemática de ⑯–⑰ (indicadores en `EstadoJuego`).
- F4 cuenta sus 5 s solo con el caballero en la plaza: si muere antes de que salga, el contador se para y sigue al volver.
- Los que se alzaban o esperaban un trigger (P2, F1–F3, G1) vuelven **de pie** a su puesto y se activan cuando el jugador entra en su zona, como B en el tramo 1.
- Si se muere en la sala del foso: reaparición en CP5; al cruzar otra vez x = 105,5, el director de los magos empieza sin cinemática.
- **Caer al foso** no es morir: rescate al borde y 1 rombo de daño (⑱). El daño de la caída al vacío es un valor exportable: 1 en este tramo, 0 en el resto del juego, que sigue como hoy.

### 5.9 Kit drazgo
- Arte por código en `arte/escenario/drazgo/`, pensado para reutilizarse en la calzada drazga, el cruce y las puertas de piedra (Lordania §2.5 y §8). El aspecto: sillares enormes y biselados, columnas gruesas con el fuste estriado (lo élfico) y capitel de cuernos (lo orco), arcos apuntados de dovelas grandes y la llama de Elanda tallada. Las puertas, 1,5 veces la escala humana.
- Piezas: muro (dos alturas), muro roto, columna entera, rota y caída, arco ciclópeo, peldaños para pintar sobre rampa, losas de 2 × 2 m, pretil, hornacina, panel de relieve, brasero de piedra y la puerta-losa.
- En esta tarea basta el *greybox* con primitivas. El kit es una tarea de arte aparte.
- El kit ya existe (tarea `kit-drazgo`): `KitDrazgo.crear(id)`; lenguaje y medidas en `docs/drazgos.md`.

## 6. Atmósfera, luz y sonido

- **Entorno:** el mismo de la noche del tramo 1. Al subir, la niebla de altura se aclara un poco: en la terraza se ve más cielo.
- **Haces de luna** (SpotLight3D estrechos y fríos): E1 en (12,5, 44,5), 2,2 m; plaza en (34, 22,5), 3,5 m; hornacina en (51, 57), 1,8 m; E4 en (87,5, 8,5), 2,4 m; K en (111, 21,5), 2,4 m.
- **Luces cálidas** con parpadeo por ruido: antorchas en (23,5, 43,5) y (34, 13,8); braseros en (69,5, 9), (85,5, 17,5), (92,5, 17,5), (105,5, 9,65) y (118,2, 9,65). Sombras solo en la luna y en los braseros de lo alto de la escalinata.
- **Magos:** una OmniLight violeta tenue por mago que se enciende al conjurar. Desde ⑭, el destello se ve por encima del muro.
- **Partículas:** luciérnagas en (14, 50,5), (10, 22), (44,5, 54), (71,5, 43,5) y (82, 12); niebla baja en la hornacina y una niebla densa y oscura dentro del foso, para que no se vea el fondo; brasas en la antesala; polvo al abrirse la puerta.
- **Vegetación:** raíces sobre los muros, hiedra, árboles que salen de entre las losas (como el del atrio) y musgo en las juntas, con los sombreadores del tramo 1.
- **Audio:** AudioStreamPlayer3D con nombre y sin sonido asignado, más `docs/niveles/tutorial_02_audio.md` con la lista de lo que hace falta: goteo en la hornacina, viento en la terraza, explosiones lejanas y cercanas, conjuro de mago (normal y triple), arco que se tensa, salva de flechas, flecha clavada en madera, losa que se hunde, pasos en piedra. Todo CC0. **No descargues nada sin preguntarme.**

## 7. Valores de ajuste iniciales

En el Resource de ajustes del tutorial o en variables exportadas.

| Parámetro | Valor inicial |
|---|---|
| Salva: tensado / desfase entre flechas / entre salvas | 0,6 s / 0,15 s / 3,0 s |
| Arqueros con el jugador en la galería | línea; turnos de 2 s en total y, a menos de 9 m de la línea, salvas cada 3 s |
| Magos: entre bolas con 3 / 2 / 1 vivos | 2,4 / 2,0 / 1,8 s |
| Magos: pausa tras una devolución | 1,0 s |
| Bola de los magos del tutorial: daño | 1 (2 en la demo) |
| Bola: velocidad y alcance | 6 m/s; estalla sola a 14 m (sin cambios). Con los magos a 1 m del filo, la bola tarda ≈ 1 s en llegar al borde de enfrente (antes ≈ 1,7 s): comprobar en `t2-sala-foso` que da tiempo a devolverla y, si no, bajarla a ≈ 4,5 m/s para estos magos |
| Devolución: alcance de búsqueda | 15 m (antes 12) |
| Recordatorio de devolver | tras 4 bolas paradas sin devolver o 3 impactos |
| Emboscada: F2 y F3 se alzan | 0,6 s después del trigger |
| Flanqueo: distancia y ángulo | 2,2 m del jugador, ±90° del eje jugador–F1 |
| Cadencia de grupo de la emboscada | 0,9 s |
| F4: tiempo en la plaza hasta alzarse | 5 s |
| Esqueletos de ③ y ⑥: vista / correa | 14 m en el patio y 10 m en la plaza / 14 m desde el centro de la zona |
| Zoom: emboscada / escalinata y galería | ×1,15 / lejos obligado (11 m, 40°) |
| Caída al foso: daño | 1 rombo (0 fuera de este tramo) |
| Caída al foso: espera del director de magos tras el rescate | 1,5 s |
| Monedas por vasija con oro | 2 |
| Llamita que cruza el foso | 2,5 s; arco de 1,5 m |
| Puerta drazga | 3 s |
| Checkpoints | radio 3 m, como CP1 y CP2 |

## 8. Fases y cuándo están hechas

| Fase | Contenido | Hecha cuando… |
|---|---|---|
| **F1 Un solo escenario y greybox** | §5.1, §5.2 y la geometría completa: suelos a su altura, rampas con peldaños, muros, el foso sin fondo, límites, un `Marker3D` por beat (`T2_B01`…`T2_B20`), CP3–CP5 y las zonas | Voy del campamento a ⑳ sin pantallas de carga ni costuras, en 3–4 minutos sin enemigos, sin atascarme ni escaparme; nada alto me tapa |
| **F2 Estatuas, vasijas y desvíos** | ②, ④, ⑦, las estatuas interactuables, las vasijas con oro y las llamitas sueltas | Leo «Elanda, diosa de la esperanza» en E1–E4, rompo las vasijas y cojo las llamitas de los desvíos |
| **F3 Combates sencillos y emboscada** | ③ y ⑥, la táctica de flanqueo, la llamita de F1, las reglas de muerte en las zonas nuevas | En la plaza me rodean y gano retrocediendo; al morir reaparezco en CP3 |
| **F4 Arqueros** | ⑧–⑬, el director de disparos en modo salva y por turnos, el aviso de rodar, la línea de arqueros y G3 | La flecha se clava en el poste; subo la escalinata rodando; limpio la galería y cojo la llamita del balcón |
| **F5 La sala del foso** | ⑭–⑳, K, la cinemática, el director con los magos, los avisos, la puerta, el memorial de K y el «Continuará…» provisional | La cinemática se entiende sin texto; devuelvo las tres bolas; la llamita cruza el foso, se abre la puerta y puedo formar el memorial |
| **F6 Atmósfera y decorado** | §6, el kit drazgo y las variantes de la estatua cuando existan | Se lee de noche, la luz y el sonido guían a cada objetivo y el tutorial entero va a ≥ 60 fps |

**No en esta tarea:** la zona del jefe; el arte definitivo del kit drazgo y de las variantes de la estatua (tareas de arte en `tutorial_02_tareas.md`).

## 9. Textos exactos

| Clave | Texto |
|---|---|
| `t2_observar` | {interactuar} Observar |
| `t2_elanda` | Elanda, diosa de la esperanza |
| `t2_rodar` | Pulsa {rodar} para rodar y esquivar. |
| `t2_devolver` | Alza el escudo con {bloquear} justo antes del impacto para devolver el fuego. |
| `t2_devolver_recordatorio` | Baja el escudo y álzalo con {bloquear} justo antes del impacto |
| `fin_seccion` | Continuará… (ya existe; pasa de ⑮ a ⑳) |

Los del memorial (`memorial_respetos`, `memorial_recuerdo`) ya existen y se reutilizan.

## 10. Qué no hacer

- Nada de sangre ni gore: los esqueletos se desmoronan, K cae como el aliado.
- Ninguna estatua de este tramo es la estatua de la demo: ni velas, ni esperanza, ni viaje.
- No añadas mecánicas que no estén aquí sin preguntarme.
- No edites los `.glb`: K y las estatuas se hacen con overrides de material o con variantes del script de Blender.
- No descargues recursos sin preguntarme.
- No cambies la cámara isométrica base ni el control del caballero más allá de lo necesario. Si tienes que tocarlos, explícame antes por qué.
- No pongas muros altos del lado de la cámara (§2).

## 11. Decisiones (Álvaro, 14-12-2026)

| Qué | Cómo queda |
|---|---|
| Cómo se enseña rodar y devolver | Con avisos que se van al hacerlo (como «{atacar} Atacar» en el tramo 1), sin congelar el juego |
| Textos de pantalla | Los de §9 |
| Daño de la bola de los magos del tutorial | 1 (2 en la demo) |
| Alcance de la devolución | 15 m |
| Emboscada | Uno ataca a la vez, con cadencia de grupo |
| Caer al foso | Rescate al borde y 1 rombo de daño |
| Memorial de K | Opcional |
| Capa de K | Burdeos `#7A2E2E` |
| Por definir | Nombre de K, motivo de los relieves; los nombres de zona y del tramo se mantienen hasta que Álvaro los cambie |
