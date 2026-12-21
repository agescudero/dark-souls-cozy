# Mecánica de los poblados: prompts de las tareas

- **Diseño:** `poblados.md` (v5, 21-12-2026), junto a este documento.
- **Dónde está:** en el repo, `docs/mundo/poblados_tareas.md`; en el proyecto de Claude, `diseno/poblados_tareas.md`. Las dos copias son iguales.
- **Cómo usarlos:** cada bloque se pega tal cual detrás de `/game-refine`. Cada uno basta por sí solo. Remite a las fichas de `ia/conocimiento/` y a las SPEC de las tareas anteriores (`juego/tasks/<tarea>/SPEC.md`).
- **Decisiones menores** (D4, D7, D9, D11, D25, D26 de `poblados.md` §7.2): van dentro de los prompts con la propuesta por defecto. Se pueden cambiar en el refinado.

| # | Tarea | Depende de | Tamaño | Hito |
|---|---|---|---|---|
| 1 | `aldeano-asombro` | — | S | A «El pueblo te mira» |
| 2 | `aldea-estado` | — | M-L | A |
| 3 | `ofrecer-esperanza` | 2 | M | A |
| 4 | `guardia-combate` | 2 | L | B «La aldea se defiende» |
| 5 | `aldea-v2` | 2 | M | C «Devolver la esperanza» |
| 6 | `estatua-aldea` | 3, 5 | L | C |
| 7 | `aldea-ilumina` | 5, 6 | M-L | C |
| 8 | `desesperanzados` | 3, 5 | M | C |
| 9 | `extraviados` | 3, 5, 6 | M | C |
| 10 | `guardado-partida` | 2 (antes de la segunda aldea) | M | D «La partida entera» |
| 11 | `final-esperanza` | 6, 9, 10 | — | D |

- **`kit-poblado`** (`kit_poblado_tareas.md`) va después de la 5 o en paralelo.
- **El viaje entre estatuas** (`docs/mundo/lordania.md` §2.2) es una tarea aparte, para cuando haya una segunda estatua de aldea.

---

## 1. `aldeano-asombro`

```
aldeano-asombro Con la túnica de mago, los vecinos del poblado reaccionan con asombro en vez de con susto. Lee la ficha npc y docs/aldeano.md.

CONTEXTO
- Hoy: coraza → reverencia (el guardia se pone «firmes»); túnica → susto (los niños corren a esconderse); otra ropa → saludo.
- El clip `asombro` ya existe en clips_aldeano.py.

QUÉ HAY QUE HACER
- Con la túnica, los vecinos hacen `asombro`, con un sonido nuevo: un «¡oh!» corto que sube, sintetizado provisional (el del susto cae).
- Los niños se asombran y después se acercan curiosos y siguen al caballero, como ya hacen con otra ropa. Es una propuesta: confírmala conmigo en el refinado.
- El guardia, con la túnica, solo sigue al caballero con la mirada.
- `asustarse` y `aldeano_susto` se conservan: serán el miedo de la tarea aldea-estado (armas fuera, aldea en recelo).
- Si `asombro` no se distingue bien de `asustarse` a la distancia de cámara, proponme ajustes del clip con una hoja de fotogramas.

HECHA CUANDO
- El guion del poblado comprueba la reacción a la túnica y falla si se rompe.
- Veo una captura de un vecino asombrado desde la cámara de juego.
```

---

## 2. `aldea-estado`

```
aldea-estado La aldea pasa a tener un estado colectivo que refleja lo que el caballero le hace: AMISTOSA, HOSTIL o RECELO. Es la base de la mecánica de poblados: el caballero es la esperanza de la gente y, si la ataca, la gente la pierde. Lee las fichas npc, memorial, vida_muerte_reaparicion y armas_guardadas, y docs/aldeano.md.

CONTEXTO
- Hoy la hostilidad va por vecino: el golpeado y los que estén a ≤ 6 m (Aldeano.RADIO_ALARMA). Dura hasta recargar la escena.
- Con 2 golpes, el vecino muere y su cuerpo se queda para siempre.
- Solo el caballero puede herir a un vecino: los enemigos ignoran la capa NEUTRALES. Golpe.atacante dice quién golpea; las bolas devueltas ya son del caballero.

QUÉ HAY QUE HACER

Nodo Aldea
- Uno por poblado, con id. En la demo, el de la zona `aldea`; el poblado Rume y la sala del trono, sin Aldea de momento.
- Agrupa a sus vecinos, sus guardias y su zona.
- Reglas puras (estados y transiciones), con pruebas unitarias.
- El estado de cada aldea se guarda en EstadoJuego, pensado para guardarse en disco más adelante. «Reiniciar» (R) lo devuelve al inicial.

Agresión: AMISTOSA o RECELO → HOSTIL
- Cualquier daño del caballero a un vecino o a un guardia dentro de la aldea: espadazo, bola, explosión, onda del ataque en caída o bola devuelta.
- Toda la aldea a la vez, con una cascada de unos 0,3 s.
- Mensaje narrativo «La gente ha perdido la esperanza» (en los textos).
- Romper vasijas o cajas no cuenta.

Golpes al vecino
- Primer golpe: huye.
- Segundo golpe: cae (caer_bocabajo) y queda CAÍDO. No estorba, no se puede interactuar con él y no suelta nada. Ya no muere para siempre.

Reinicio: HOSTIL → RECELO
- La Aldea entra en el grupo `reiniciables` y atiende reiniciar_mundo() de ReinicioMundo, que se lanza al morir y reaparecer y al descansar o formar un memorial.
- Los caídos se levantan en su sitio y vuelven a su rutina, con su puesto de VidaAldea.
- Si la aldea estaba HOSTIL, pasa a RECELO. No calma a nadie.
- Dejar preparado que cargar partida (aún no hay guardado) y descansar en la estatua de la aldea (tarea estatua-aldea) hagan lo mismo.

RECELO → AMISTOSA
- La regla (un tercio de los vecinos calmados) la pondrá la tarea ofrecer-esperanza. Aquí basta con el método y una forma de forzarlo en las pruebas.

Reacciones
Manda el estado de la aldea, después las armas fuera y por último la vestimenta.
- AMISTOSA, con las armas guardadas: como hoy (tras aldeano-asombro, la túnica da asombro).
- AMISTOSA, con las armas fuera (incluido fijar y el bastón en la mano): `asustarse` al entrar el caballero en su radio. Guardarlas lo deshace. No es agresión.
- HOSTIL: huyen (la HUIDA actual), sin salir de la aldea. Sueltan su puesto y su pareja de charla. No son interactuables.
- RECELO: no huyen. `asustarse` al ver al caballero en su radio, y siguen con su vida, más recogidos: menos charla y sin saludar.
- Los guardias, de momento, como los vecinos. Su combate es la tarea guardia-combate.

Funda
- En una aldea HOSTIL, las armas no se guardan solas al entrar. En RECELO y en AMISTOSA, sí.

Limpieza
- Quitar la hostilidad por vecino.

FUERA DE ALCANCE
- Guardias feroces, calmar con esperanza, la estatua y los extraviados.

HECHA CUANDO
- Hay unitarias de las reglas.
- Un guion (por ejemplo poblado_agresion) comprueba:
  - un golpe → toda la aldea huye y sale el mensaje;
  - dos golpes → el vecino cae;
  - morir → se levanta y la aldea está en recelo (se asustan sin huir);
  - descansar en el memorial → lo mismo;
  - armas fuera en amistosa → miedo, y al guardarlas cesa;
  - entrar con la aldea hostil → las armas siguen en la mano.
- Las pruebas del poblado (oficios, charlas) siguen en verde.
- Validado rompiendo el código.
```

---

## 3. `ofrecer-esperanza`

```
ofrecer-esperanza El verbo central de la mecánica de poblados: «Ofrecer esperanza». Gasta 1 esperanza y se la da a alguien. Aquí sirve para calmar a los vecinos asustados de una aldea en RECELO; después lo usarán la estatua, los desesperanzados y los extraviados. Lee la SPEC de aldea-estado y las fichas curacion_y_esperanza, objetos_y_oro y npc.

INTERACTUABLE CON COSTE
- Generalizar Interactuable e Interaccion lo justo para que un interactuable pida esperanza y diga si ahora mismo tiene efecto.
- Aviso: «{interactuar} Ofrecer esperanza», con el icono de llama y el coste.
- Solo aparece cuando tiene efecto: un vecino tranquilo de una aldea amistosa no lo muestra.
- Y sigue siendo contextual: si no hay nada delante, cura.
- Sin esperanza: no pasa nada, suena el «toc» (curar_no) y el contador parpadea, como al curar.

GESTO DEL CABALLERO
- Clip nuevo `ofrecer`, de 16 a 20 fotogramas: extiende una mano, con la palma arriba, a la altura del pecho, hacia quien la recibe.
- Sirve con coraza y con túnica, con las armas guardadas (en la aldea) o en la mano (fuera, para los extraviados).
- El caballero se queda quieto durante el gesto. Un golpe lo corta sin gastar.
- La llamita vuela de la mano a quien la recibe (LlamaEsperanza.volar_a), con tintineo y un destello blanco sobre él.

CALMAR
- Un vecino asustado en RECELO que recibe la llamita pasa a calmado y se comporta como en amistosa: reverencia, asombro o saludo en el siguiente encuentro.
- Si hace falta un gesto de alivio, puede ser la reverencia.

PERDÓN
- La aldea pasa de RECELO a AMISTOSA cuando los calmados llegan a UN TERCIO de sus vecinos, redondeando hacia arriba. Con 21 vecinos hacen falta 7.
- Cuentan los vecinos que viven en la aldea; los extraviados aún no rescatados, no.
- Mensaje breve (propuesta: «La gente vuelve a confiar en ti»).
- Una nueva agresión → HOSTIL y calmados a 0.
- En HOSTIL los vecinos no son interactuables: Y cura.

HECHA CUANDO
- Unitarias: coste, regla del tercio, calmados a 0 con una agresión.
- Guion:
  - agredir → morir → calmar a 7 → la aldea vuelve a amistosa;
  - sin esperanza no calma;
  - un golpe durante el gesto no gasta.
- Holguras ≥ 0 del clip `ofrecer` con coraza y con túnica, con su hoja de fotogramas.
```

---

## 4. `guardia-combate`

```
guardia-combate El Guardia del poblado (lanza, garitas en las entradas) defiende la aldea: se cuadra, da el alto cuando hace falta y, si el caballero agrede a la aldea, pelea con ferocidad. Nunca empieza él la hostilidad. Lee la SPEC de aldea-estado, las fichas npc, defensa, enemigos y sigilo, y docs/aldeano.md.

ARTE
Clips nuevos del Guardia en clips_aldeano.py, sobre el cuerpo aldeano_v2 y con la lanza:
- `dar_el_alto`: lanza apuntando al caballero a la altura del pecho, peso adelantado. Entrada corta y bucle.
- `empujon_asta`: empuje corto con el asta en horizontal, a la altura del pecho, con el fotograma de impacto marcado.
- `estocada_lanza` (y un segundo ataque si hace falta).
- `parry_lanza`: desvía el golpe con el asta.
- `guardia_lanza` (en guardia) y `andar_en_guardia`.
- Holguras ≥ 0: la lanza contra la cabeza, el cuerpo y el suelo. Hojas de fotogramas.

CONDUCTA

En AMISTOSA, con las armas guardadas
- Como hoy: en su garita; «firmes» con la coraza; solo mirada con la túnica.

Con las armas fuera (incluido fijar) en AMISTOSA, o siempre en RECELO: escalada
1. A radio 5 (2,75 m): «¡Alto!» y `dar_el_alto`, mirando al caballero.
2. Si es EL CABALLERO quien entra a radio 2 (1,25 m) y sigue ahí 1 s: `empujon_asta`, que le aparta 1 m sin daño. A la tercera vez seguida, 1 de daño.
3. Si es el guardia quien se acerca, se para o se aparta.
- El empujón no es agresión: la aldea no cambia de estado.

Agresión
- Golpear a un guardia es agresión, igual que a un vecino. Lo gestiona Aldea.

En HOSTIL: combate feroz
- 4 de vida. Agresivo y rápido: más cadencia que el esqueleto con escudo.
- Parry automático con el asta a los ataques de frente, que deja al caballero aturdido 1 s (Jugador.aturdir, como el parry al atacar de los esqueletos).
- Se le daña:
  - por la espalda;
  - tras un parry del caballero;
  - con magia;
  - con las mismas excepciones que a los esqueletos: el ataque en caída es imbloqueable, la estocada en carrera rompe la guardia, y si está desprevenido y se le golpea por la espalda, golpe furtivo.
- Decide en el refinado cómo le afecta la bola de fuego.
- Solo es fijable en HOSTIL.
- No sale de la aldea. Si le atacan desde fuera, se aparta de la línea de tiro.

Al caer
- No suelta nada.
- Vuelve con el reinicio, a su garita y con la vida llena.

CÓDIGO
- Guardia puede ser una subclase de Aldeano (Personaje → Aldeano → Guardia: 3 niveles) o un componente de combate.
- Lo que se comparta con los esqueletos (parry automático, aturdir) va a un componente común, sin cambiar a los esqueletos.

SONIDO
- «¡Alto!», empujón y estocada. Provisionales sintetizados.

HECHA CUANDO
- Unitarias de la escalada (clase pura) y del componente común.
- Guiones:
  - «firmes»;
  - alto con las armas fuera, y cesa al guardarlas;
  - empujón sin que cambie el estado de la aldea;
  - agresión → combate;
  - parry de frente que aturde;
  - daño por la espalda;
  - reposición en el reinicio.
- Las pruebas de los esqueletos siguen en verde.
```

---

## 5. `aldea-v2`

```
aldea-v2 Adaptar el poblado de la demo (zona `aldea`, PobladoAldea) a la mecánica de poblados, en greybox donde haga falta. Lee la ficha niveles_demo, docs/aldeano.md, docs/estatua_diosa.md, la ficha memorial y docs/mundo/lordania.md (§2.2 y §5).

CONTEXTO
- Hoy el poblado mide 42 × 12 m: ocho casas, puestos de oficio, dos garitas en las entradas y 21 vecinos.
- La estatua de la diosa está en la zona de inicio, solo decorativa.

HAY QUE HACER SITIO PARA
- La estatua de Elanda de la aldea (tarea estatua-aldea):
  - en una plaza visible desde la entrada principal;
  - con un corro de 10 velas alrededor, de unos 3 m de diámetro, y espacio para usarla.
  - La de la zona de inicio se queda como está.
- Un memorial fuera de la aldea, junto a su entrada, sobre un caballero caído, como el de la zona de inicio.
- Un rincón para un vecino desesperanzado sentado en el suelo (tarea desesperanzados). Puede ser uno de los 21.
- Marcadores con nombre para los detalles que aparecerán al iluminar la aldea (tarea aldea-ilumina): chimeneas, macetas en las ventanas, faroles en las calles, ropa tendida entre dos casas, banderines entre casas y el cubo del pozo. Ventanas en las casas, si no las tienen.
- Puntos de rescate de extraviados (tarea extraviados): 2 o 3 Marker3D con nombre en ruinas, arena y cripta.
  - Escondidos (rincones, detrás de columnas), lejos de los puestos enemigos y alcanzables.
  - Propuesta: 3 de los 21 vecinos empiezan fuera, como extraviados. Decídelo conmigo.

REQUISITOS
- Los guardias siguen en las entradas, sin estorbar el paso entre los vecinos.
- Nada importante queda tapado con la cámara isométrica, en ninguno de los tres zooms.
- La vida del poblado (puestos, charlas) sigue funcionando.

HECHA CUANDO
- Veo capturas en los tres zooms.
- El recorrido por la aldea y sus pasillos va sin atascos.
- Las pruebas del poblado siguen en verde.
```

---

## 6. `estatua-aldea`

```
estatua-aldea La estatua de Elanda de cada aldea: el lugar donde el caballero devuelve la esperanza al pueblo, descansa y reaparece. Lee docs/estatua_diosa.md, las fichas memorial, vida_muerte_reaparicion y curacion_y_esperanza, las SPEC de aldea-estado, ofrecer-esperanza y aldea-v2, y docs/mundo/lordania.md §2.2.

CONTEXTO
- El modelo ya existe (estatua_diosa.tscn, apagada o encendida).
- La estatua de la zona de inicio es decorativa y se queda así.

MENÚ
- Y abre un menú pequeño con «Descansar», «Ofrecer esperanza» y, cuando exista el viaje, «Viajar». Deja «Viajar» preparado y oculto.

DESCANSAR
- Como en un memorial (Memorial._descansar): vida llena, la estatua pasa a ser el punto de reaparición (memorial_activo o su equivalente) y se lanza ReinicioMundo.
- No se puede con la aldea HOSTIL (mensaje propuesto: «Aquí ya no queda esperanza»).
- En RECELO sí se puede, y la aldea sigue en recelo.

OFRECER ESPERANZA
- Se mantiene Y. Cada 0,25 s, una llamita vuela a la estatua (volar_a) y enciende una vela del corro.
- 10 velas: el coste, exportado por estatua.
- Soltar Y para. Mientras se mantiene, el caballero hace `ofrecer` en bucle.
- La llama de las antorchas crece con cada vela, de apagada a encendida del todo. Una sola luz que crece, no una por vela.
- No acepta esperanza:
  - en HOSTIL ni en RECELO: «Aún no confían en ti»;
  - llena: sin aviso;
  - sin esperanza: «toc».

BENDICIÓN
- Al llenarla la primera vez, da la bendición fija de esa estatua (exportada). La de la demo: curar cura 1 rombo más (Curacion pasa de 4 a 5).
- Mensaje «Elanda te bendice: …» y una campanada.
- Se recuerda en EstadoJuego y nunca se quita. Volver a llenarla no da otra.

AGRESIÓN (la aldea pasa a HOSTIL)
- La estatua vuelve a 0.
- Las velas se apagan de golpe, con un sonido de soplo, y las antorchas también.
- La aldea deja de estar restaurada.

ALDEA RESTAURADA
- Estatua llena + AMISTOSA. Deja preparada la tercera condición, todos los extraviados rescatados, que añadirá la tarea extraviados.
- Mensaje «{Aldea} ha recuperado la esperanza».
- Contador global de aldeas restauradas en EstadoJuego.

LUZ
- Velas blancas: el blanco puro es de la esperanza.

HECHA CUANDO
- Unitarias: coste, bendición una sola vez, bloqueos por estado, la agresión pone la estatua a 0, restaurada, descanso bloqueado en hostil.
- Guion:
  - descansar y reaparecer en la estatua;
  - llenarla manteniendo Y y soltar a medias;
  - una agresión la apaga;
  - rellenarla no da una segunda bendición;
  - curar cura 5.
- Capturas con 0, 5 y 10 velas.
```

---

## 7. `aldea-ilumina`

```
aldea-ilumina La aldea recupera la vida poco a poco a medida que se llena su estatua, y se marchita si el caballero la agrede. Lee las SPEC de estatua-aldea, aldea-v2 y aldea-estado, la ficha acabado_visual y la ficha arte_reglas.

GRADOS
Un cuarto del coste de la estatua cada uno. Los detalles de cada grado se pueden ajustar.
- 0 (aldea amistosa): ventanas con luz cálida tenue; la paleta apagada de hoy; sin humo ni sonidos de vida.
- ¼: humo en las chimeneas; ventanas más cálidas; macetas con flores en algunas ventanas.
- ½: faroles cálidos en las calles; ropa tendida entre dos casas; cubo y cuerda en el pozo.
- ¾: banderines de tela entre las casas; pájaros y luciérnagas blancas; un murmullo de conversación.
- Llena: un haz de luz sobre la estatua; motas blancas flotando a su alrededor; la aldea con todo su color; una campanada.

COLOR
- La saturación y la calidez de la aldea suben de forma continua con lo ofrecido.
- Con un parámetro del sombreador del escenario limitado a la zona de la aldea. Que lo compartan las piezas del kit-poblado.

VENTANAS (señalan el estado)
- Encendidas en AMISTOSA.
- Entornadas, con luz tenue, en RECELO.
- Cerradas y apagadas en HOSTIL.

TRANSICIONES
- Suaves al subir de grado: aparecen con un fundido y las flores brotan.

CON UNA AGRESIÓN
- Lo vivo se va al instante: humo, faroles, pájaros, luciérnagas, murmullo y haz.
- Lo físico (flores, banderines, ropa tendida) se marchita y se destiñe, sin desaparecer.
- Al rellenar la estatua, todo vuelve a brotar, grado a grado.

RENDIMIENTO
- ≥ 60 fps en la aldea a 1080p.
- Partículas y luces con mesura: nada de una luz por farol si no hace falta.

HECHA CUANDO
- Unitarias de la tabla de grados (clase pura).
- Un guion pone la estatua a 0, ¼, ½, ¾ y llena, y después provoca una agresión, con una captura de cada paso.
- Medición de fps.
```

---

## 8. `desesperanzados`

```
desesperanzados Vecinos que han perdido la esperanza: están sentados en el suelo, llorando. El caballero puede ofrecerles esperanza para levantarlos y, a cambio, le dan oro. Lee las SPEC de ofrecer-esperanza, aldea-estado y aldea-v2, las fichas npc y objetos_y_oro, y docs/aldeano.md.

ARTE
- Clip nuevo `sentado_llorando`, en bucle: sentado en el suelo, abrazado a las rodillas o con la cara entre las manos, con los hombros temblando.
- `levantarse` ya existe.
- Holguras ≥ 0 y hoja de fotogramas.

CONDUCTA
- Ánimo «desesperanzado»: no trabaja, no charla y no reacciona al equipo.
- Sollozo suave en bucle (emisor 3D) que se oye a unos metros.

OFRECERLE 1 ESPERANZA
- La llamita vuela hasta él, hace `levantarse` y después reacciona al caballero (reverencia, asombro o saludo).
- Suelta oro con las MonedaOro que ya existen. Propuesta: 6 monedas, exportado.
- Vuelve a la vida normal del poblado.
- La recompensa se da una sola vez por vecino (se recuerda en EstadoJuego).

SEGÚN EL ESTADO DE LA ALDEA
- En RECELO: la misma llamita le levanta y le calma, y cuenta para el tercio.
- En HOSTIL: se levanta y huye como los demás. Si no se le había levantado, con el reinicio vuelve a su rincón.

EN LA DEMO
- Uno, en el rincón que reservó aldea-v2.

HECHA CUANDO
- Guion:
  - ofrecer → se levanta y suelta oro;
  - la recompensa no se repite;
  - en recelo cuenta como calmado;
  - con una agresión huye, y con el reinicio vuelve a su rincón.
```

---

## 9. `extraviados`

```
extraviados Algunos vecinos faltan al llegar a la aldea: esperan escondidos en las zonas cercanas, y el caballero puede mandarlos a casa ofreciéndoles esperanza. Se rescatan una sola vez. Lee las SPEC de ofrecer-esperanza, aldea-v2 y estatua-aldea, la ficha npc y docs/mundo/lordania.md (M9).

CONTEXTO
- Los puntos de rescate ya están marcados en ruinas, arena y cripta (aldea-v2).
- Los enemigos ignoran a los aldeanos (capa NEUTRALES).
- No hay navegación (navmesh): los PNJ no pueden cruzar pasillos solos.

QUÉ HAY QUE HACER
- Cada aldea declara qué vecinos empiezan como extraviados y en qué punto, colocados a mano.
- El extraviado:
  - está agachado o encogido, escondido;
  - tiene un sollozo con emisor 3D que guía desde lejos, como los choques metálicos del tutorial;
  - no es enemigo ni se le puede fijar.
- Rescatarlo es ofrecerle 1 esperanza. Se levanta, hace un gesto de gratitud y se va andando hacia la salida de la zona. Cuando ya no se ve, desaparece y aparece en su casa, con su oficio. Sin escoltas.
- Rescatado, ya es vecino para siempre: se recuerda en EstadoJuego.
- Al llegar a la aldea:
  - en AMISTOSA, es un vecino normal;
  - en RECELO, llega agradecido y CUENTA COMO CALMADO para el tercio;
  - en HOSTIL, huye como los demás y no cuenta como calmado.
- Si el caballero le golpea fuera de la aldea, no es agresión a la aldea (no hay testigos): huye unos metros y se encoge. Si cae, vuelve a su escondite con el reinicio.
- Aldea restaurada: pasa a exigir todos los extraviados rescatados, además de la estatua llena y la aldea en AMISTOSA.

HECHA CUANDO
- Unitarias de la llegada (cuenta como calmado en recelo) y de la condición de restaurada.
- Guion:
  - encontrar al extraviado por el sollozo;
  - rescatarlo → aparece en su casa;
  - en recelo cuenta como calmado;
  - «restaurada» exige tenerlos a todos.
```

---

## 10. `guardado-partida`

```
guardado-partida Guardar y cargar la partida en disco. Cargar cuenta como un reinicio del mundo. Lee las fichas vida_muerte_reaparicion, memorial e interfaz_y_controles.

CONTEXTO
- EstadoJuego guarda hoy en memoria:
  - esperanza y oro;
  - el montón de esperanza y el contador del seguro;
  - el punto de reaparición y los memoriales formados;
  - los indicadores del tutorial y las llamitas fijas ya soltadas;
  - el jefe vencido;
  - y, con la mecánica de poblados, por aldea: estado, estatua, bendición, calmados, extraviados rescatados, desesperanzados levantados y aldeas restauradas.
- No hay guardado en disco.

QUÉ HAY QUE HACER
- Guardar EstadoJuego en user:// (JSON o ConfigFile: decídelo), con versión de formato para poder migrar.
- Cuándo se guarda: al descansar en un memorial o una estatua, al reaparecer y al salir. Decide conmigo si también cada pocos minutos.
- Un solo hueco de partida, de momento.
- El menú de inicio ofrece «Continuar» si hay partida. «Nueva partida» la borra, con confirmación.
- Al cargar:
  - el caballero aparece en su punto de reaparición;
  - se lanza el reinicio del mundo: enemigos a su puesto (salvo jefes), caídos de pie y aldeas hostiles en recelo.
  - Quién estaba caído no se guarda.
- «Reiniciar» (R) sigue funcionando. Decide conmigo si también borra la partida guardada.
- Robustez: un archivo corrupto o de otra versión → aviso y partida nueva, sin colgarse.

HECHA CUANDO
- Unitarias de ida y vuelta: guardar → cargar → todo igual.
- Un guion guarda, recarga y comprueba aldeas, bendiciones, montón y punto de reaparición.
```

---

## 11. `final-esperanza`

```
final-esperanza Los finales del juego dependen de cuántas aldeas tenga restauradas el caballero. Es una tarea para cuando haya juego que terminar: de momento, solo hay que dejar escrito el contrato. Lee docs/mundo/lordania.md (§2.1 y §15).

CONTEXTO
- EstadoJuego cuenta las aldeas restauradas: estatua llena + AMISTOSA + todos los extraviados rescatados.
- Cuentan las seis aldeas con vecinos.
- Una aldea restaurada que sufre una agresión deja de contar hasta que se vuelve a restaurar.

QUÉ HAY QUE DECIDIR CUANDO LLEGUE
- Cuándo se evalúa (antes del jefe final, en el castillo).
- Cuántos finales hay y con qué umbrales.
- Qué muestra cada uno.

HASTA ENTONCES
- Solo un SPEC en estado borrador con estas preguntas y el contrato de EstadoJuego.
```
