# Mecánica de los poblados: diseño

- **Estado:** v5, aprobada. Lo pendiente son detalles con una propuesta por defecto (§7.2).
- **Fecha:** 21-12-2026
- **Base:** el diseño de la v4 (11-12-2026), con los cambios de Álvaro del 21-12, contrastado con el repo de esa fecha. Desde la v4, el repo ya tiene: aldeanos v2, memorial, muerte souls, sorteo de esperanza y el modelo de la estatua.
- **Dónde está:** en el repo, `docs/mundo/poblados.md`; en el proyecto de Claude, `diseno/poblados.md`. Las dos copias son iguales.
- **Prompts de las tareas:** `poblados_tareas.md`, junto a este documento.
- **Referencias desde otros documentos:** `lordania.md` (en el proyecto, `mapa_lordania.md`) cita §4.4, §4.9, §4.10, §4.12, D8 y D19. Esa numeración se conserva.

Términos:
- **vecino:** el aldeano que vive en la aldea;
- **extraviado:** el vecino que falta al llegar y espera en una zona de conexión a que lo mandes a casa;
- **caído:** el vecino o guardia derribado por el caballero, que sigue en el suelo hasta el siguiente reinicio.

---

## 0. En pocas líneas

El caballero es la esperanza de la gente, y la aldea lo refleja: le saluda si la protege, huye si la ataca y se va iluminando, poco a poco, cuando él le devuelve la esperanza. Todo gira alrededor de **un solo verbo**, *Ofrecer esperanza* (Y), y de **un solo recurso**: la misma esperanza que cura y que se pierde al morir.

Decidido:

1. **La aldea tiene un estado colectivo:** amistosa, hostil o recelo.
2. **Los PNJ no mueren de verdad.**
   - Un golpe: huyen y la aldea pasa a hostil.
   - Dos golpes: caen y se quedan en el suelo hasta el siguiente reinicio.
   - No hay cuerpos que llevar, ni esqueletos, ni vecinos que volver a buscar.
3. **El reinicio:** morir y reaparecer, descansar en un memorial o en una estatua, o cargar partida. Al reiniciar:
   - los caídos vuelven de pie a su sitio;
   - los enemigos (salvo los jefes) vuelven a su puesto;
   - la aldea hostil pasa a recelo. Eso no la calma.
4. **Reconciliación:** ofrecer 1 esperanza calma a un vecino asustado. Con **un tercio** de los vecinos calmados, la aldea vuelve a amistosa.
5. **Los guardias son el Guardia del poblado** (lanza, garitas en las entradas).
   - Nunca empiezan la hostilidad: dan el alto, empujan, y solo tus golpes la desatan.
   - En hostil son feroces: 4 de vida y parry de frente.
6. **La estatua de Elanda es el corazón de la aldea:**
   - se le ofrece esperanza y cada una enciende una vela;
   - a 10, da una bendición (solo la primera vez);
   - es punto de descanso y de reaparición, y nodo del viaje;
   - la aldea se ilumina por grados y se marchita si la agredes.
7. **Extraviados iniciales:** algunos vecinos faltan al llegar y esperan en las zonas de conexión. Se rescatan una sola vez y, desde entonces, viven en la aldea.
8. **Desesperanzados:** vecinos sentados llorando; 1 esperanza los levanta y te dan oro, una sola vez.

---

## 1. Lo que ya existe (repo, 21-12-2026)

| Hecho | Consecuencia |
|---|---|
| **Aldeanos v2** (`mejorar-aldeanos`): 12 tipos y 21 vecinos con oficio en el poblado `aldea` de la demo (42 × 12 m, ocho casas, `PobladoAldea`, `VidaAldea`, `Puesto`) | Base de todo. El trazado ya existe: solo hay que adaptarlo (tarea `aldea-v2`) |
| Entre los tipos está el **Guardia**: lanza, gorra acolchada, tabardo; dos garitas en las entradas. Con la coraza se pone «firmes» | Será el guardia feroz: se le añaden clips de combate, sin modelo nuevo |
| Reacciones de hoy: coraza → reverencia; túnica → susto (los niños se esconden); otra ropa → saludo. El clip `asombro` **ya existe** | La túnica pasa a dar asombro sin modelar nada |
| Hostilidad de hoy: por vecino, el golpeado y los de ≤ 6 m; 2 golpes y muere; el cuerpo se queda para siempre | La sustituye el estado de aldea, y la muerte pasa a ser temporal |
| **Memorial** (`mecanica-memorial`): túmulo sobre un caballero caído. Formarlo o descansar llena la vida, fija la reaparición y **reinicia el mundo**. Solo se puede usar sin enemigos vivos en su zona | Es el reinicio de este diseño |
| `ReinicioMundo`: al morir y al descansar, todo lo del grupo `reiniciables` atiende `reiniciar_mundo()` | Aldeas, caídos y guardias se enganchan ahí |
| **Muerte souls** (`muerte-souls`), en todo el juego, también en el tutorial: la esperanza queda en un montón donde caíste; reapareces con 1; el oro se conserva | Hecho |
| **Sorteo de esperanza** (`esperanza-enemigos`): probabilidad por tipo de enemigo y seguro contra rachas | Hecho |
| **Estatua de Elanda** (`estatua-diosa`): modelo de unos 3 m (un ala, una antorcha en cada mano, armadura), estados apagada y encendida. Hoy, solo decorativa, en la zona de inicio | Falta toda la mecánica |
| Zona poblada: las armas se guardan solas al entrar (`Funda`) | Se mantiene, salvo con la aldea hostil |
| `lordania.md`: viaje entre estatuas (solo entre aldeas amistosas), un memorial fuera de cada aldea, zonas de conexión con los puntos de rescate | Encaja con este diseño |
| No hay guardado en disco ni navegación (navmesh) | «Cargar partida» llegará con `guardado-partida`. Los extraviados no viajan andando |

---

## 2. Pilares

1. **Eres la esperanza de la gente.** Atacarles no es solo un crimen: es que la gente pierde la esperanza.
2. **Un verbo, un recurso.** *Ofrecer esperanza* sirve para calmar, levantar, rescatar y llenar la estatua. Es la misma esperanza que cura y que pierdes al morir.
3. **Todo se puede reparar, nada sale gratis.** Una agresión cuesta lo ofrecido a la estatua y la esperanza necesaria para el perdón.
4. **Lo que cambia se ve,** y poco a poco: velas, ventanas, detalles y posturas.
5. **Nunca un bloqueo permanente.** Los caídos vuelven con el reinicio, y la esperanza se renueva porque los enemigos vuelven.

---

## 3. Modelo

### 3.1 Estado de la aldea

| Estado | Cómo se ve | Vecinos | Guardias | Estatua |
|---|---|---|---|---|
| **AMISTOSA** | Ventanas encendidas; velas y detalles según lo ofrecido | Reaccionan al equipo; miedo si hay armas fuera | «Firmes» o saludo; dan el alto si hay armas fuera | Acepta esperanza, deja descansar y forma parte del viaje |
| **HOSTIL** | Ventanas cerradas, velas apagadas, detalles marchitos | Huyen | Atacan, feroces | A 0; ni acepta, ni deja descansar, ni viaje |
| **RECELO** | Ventanas entornadas, velas apagadas, detalles marchitos | Se asustan al verte, sin huir; se les puede calmar | Te dan el alto | Deja descansar; no acepta esperanza ni forma parte del viaje |

| Desde | Qué pasa | Hacia | Efectos |
|---|---|---|---|
| AMISTOSA o RECELO | El caballero hace daño a un vecino o a un guardia dentro de la aldea (directo, proyectil u onda) | HOSTIL | «La gente ha perdido la esperanza»; velas apagadas de golpe; estatua a 0; detalles marchitos; deja de estar restaurada; calmados a 0 |
| HOSTIL | Reinicio (§4.4) | RECELO | Caídos de pie en su sitio; guardias en sus puestos; todos asustados |
| RECELO | Los calmados llegan a **un tercio de los vecinos**, redondeando arriba (21 → 7) | AMISTOSA | Todo vuelve a la normalidad, salvo lo perdido en la estatua |

«Armas fuera» no es un estado, sino una reacción mientras se llevan fuera: guardarlas la deshace.

### 3.2 Cada vecino

- **Ánimo:** normal, asustado (en recelo), calmado o desesperanzado.
- **Caído:** temporal, hasta el reinicio.
- **Qué manda en su reacción:** el estado de la aldea, después las armas fuera y por último la vestimenta.

| Estado de la aldea | Armas guardadas, coraza | Armas guardadas, túnica | Armas guardadas, otra ropa | Armas fuera (o fijando) |
|---|---|---|---|---|
| AMISTOSA | Reverencia / guardia «firmes» | **Asombro** / le siguen con la mirada | Saludo | Miedo / el guardia da el alto |
| RECELO | Miedo / el guardia da el alto | Miedo / el guardia da el alto | Miedo / el guardia da el alto | Miedo / el guardia da el alto |
| HOSTIL | Huye / ataca | Huye / ataca | Huye / ataca | Huye / ataca |

### 3.3 Vecinos y extraviados

- Cada aldea tiene **su lista de vecinos**, fija.
- Algunos **faltan al llegar**: son extraviados, colocados a mano en las zonas de conexión cercanas (`lordania.md`, M9).
- Rescatado una vez, el extraviado vive en la aldea para siempre.
- Nadie vuelve a desaparecer: un caído reaparece de pie en su sitio con el reinicio.

### 3.4 Qué se recuerda (`EstadoJuego`)

- **Por aldea:**
  - estado, esperanza en la estatua, si ya dio la bendición y si está restaurada;
  - calmados;
  - extraviados rescatados;
  - desesperanzados levantados (su recompensa ya se dio).
- **Global:**
  - punto de reaparición (memorial o estatua);
  - estatuas visitadas (para el viaje);
  - montón de esperanza y contador del seguro (ya existen);
  - jefes derrotados;
  - aldeas restauradas.
- **No se recuerda:** quién está caído. El reinicio y la carga de partida los levantan a todos.

---

## 4. Cada mecánica

### 4.1 Respeto y asombro

- **Coraza:** reverencia. El guardia se pone «firmes» (ya existe).
- **Túnica:** **asombro**, con el clip que ya existe, en vez de susto. Los niños, que hoy corren a esconderse, se deciden en el refinado.
- **Otra ropa:** saludo con la mano, como hoy.
- **`asustarse`** queda reservado para el miedo: armas fuera y aldea en recelo.

### 4.2 Armas fuera

- **Con las armas fuera:** los vecinos se asustan y los guardias dan el alto. Guardarlas basta; no es un crimen.
- **Cuentan como armas fuera:** fijar (saca las armas) y lanzar con el bastón.

### 4.3 La agresión

- **Primer golpe** (cualquier daño del caballero a un vecino o guardia dentro de la aldea: espadazo, bola, explosión, onda del ataque en caída, bola devuelta):
  - el golpeado huye;
  - toda la aldea pasa a HOSTIL, en cascada de unos 0,3 s;
  - mensaje «La gente ha perdido la esperanza»;
  - efectos de §3.1.
- **Segundo golpe:** cae (`caer_bocabajo`) y se queda en el suelo hasta el reinicio. No se puede interactuar con él, no suelta nada y no estorba.
- **No es agresión:** romper vasijas o cajas, ni los golpes de otros.
- **Funda:** en una aldea HOSTIL las armas no se guardan solas al entrar. En RECELO sí.

### 4.4 El reinicio: memorial y estatua

- **Qué lo provoca:**
  - **morir** y reaparecer;
  - **descansar** en un memorial (ya existe) o en una estatua;
  - **cargar partida** tras salir (cuando exista el guardado).
- **Qué hace,** además de lo que ya hace `ReinicioMundo` (vida llena al descansar, enemigos salvo los jefes de vuelta a su puesto, vasijas enteras):
  - los caídos se levantan en su sitio;
  - los guardias, repuestos con la vida llena;
  - toda aldea HOSTIL pasa a RECELO. **No calma:** el perdón exige esperanza (§4.6).
- **Memoriales:** uno fuera de cada aldea, junto a su entrada (`lordania.md` §5), sobre un caballero caído, como ya funcionan.
- **Descansar en la estatua:**
  - mismo efecto que en un memorial;
  - fija la estatua como punto de reaparición;
  - no se puede con la aldea HOSTIL. Es la misma regla que el memorial, que exige no tener enemigos vivos en su zona, y en hostil los guardias lo son.
- **Menú de la estatua** (propuesta): Y abre «Descansar», «Ofrecer esperanza» y, cuando exista, «Viajar». Así no chocan pulsar y mantener Y.

### 4.5 Morir (hecho)

- La esperanza que llevas queda en un montón donde caíste. Si mueres antes de recogerlo, se pierde.
- Reapareces con 1 esperanza. El oro se conserva.
- Vale en todo el juego, también en el tutorial (tarea `muerte-souls`).

### 4.6 Recelo y reconciliación

- **Calmar:** ofrecer 1 esperanza a un vecino asustado.
- **Perdón:** con los calmados llegando a **un tercio de los vecinos** (redondeando arriba), la aldea vuelve a AMISTOSA. Con 21 vecinos hacen falta 7.
- **Un extraviado rescatado durante el recelo** llega agradecido y cuenta como calmado.
- **Un calmado** se comporta como en amistosa, aunque la aldea siga en recelo.
- **Un desesperanzado en recelo:** una llamita le calma y le levanta.
- **Una nueva agresión:** HOSTIL y calmados a 0. Los derribados siguen en el suelo hasta el siguiente reinicio.

### 4.7 Guardias

- **Quiénes:** el Guardia del poblado, con su lanza y sus dos garitas en las entradas. Se le añaden clips de combate.
- **Nunca empiezan la hostilidad.** Escalada:
  1. **Alto.** Con las armas fuera, o en recelo, y a radio 5 (2,75 m): «¡Alto!» y `dar_el_alto` (lanza apuntando, a la altura del pecho).
  2. **Empujón.** Si **tú** entras a radio 2 (1,25 m) y te quedas 1 s: empujón con el asta, que te aparta sin daño (1 de daño si insistes por tercera vez). Si es él quien se acerca, se para o se aparta.
  3. **Pelea.** Solo si le golpeas: la aldea pasa a HOSTIL.
- **En HOSTIL, feroces:**
  - 4 de vida; agresivos y rápidos;
  - parry automático de frente con el asta, que te deja aturdido 1 s.
- **Cómo se les daña** (D4): por la espalda, tras tu parry o con magia. Además, las excepciones de los esqueletos: la caída es imbloqueable, la estocada en carrera rompe la guardia, y si están desprevenidos y les golpeas por la espalda, golpe furtivo.
- **Si caen:** no sueltan nada. Vuelven con el reinicio.
- **Otras reglas:** solo son fijables en HOSTIL y no salen de la aldea.

### 4.8 Desesperanzados

- **Cómo son:** sentados en el suelo, llorando, con un sollozo suave que los delata.
- **Clips:** nuevo `sentado_llorando`; `levantarse` ya existe.
- **Ofrecerles 1 esperanza:** se levantan, reaccionan al caballero y sueltan oro. Una sola vez por vecino.
- **En HOSTIL** huyen. Si no se les había levantado, vuelven a su rincón.

### 4.9 La estatua de Elanda

- **Una por aldea:** la diosa del modelo que ya existe (alada, con una antorcha en cada mano).
- **Velas:** un corro de 10 velas blancas a su alrededor.
- **Ofrecer** (desde el menú; se mantiene Y): una llamita cada 0,25 s. Cada una enciende una vela y aviva la llama de las antorchas, que va de apagada a encendida del todo.
- **Bendición** (D9): fija por estatua. La de la demo: curar cura 1 rombo más.
  - Solo se da la primera vez que se llena, y nunca se quita.
  - Volver a llenarla tras una agresión cuenta para restaurar la aldea, pero no da otra bendición.
- **No acepta esperanza** en HOSTIL ni en RECELO («Aún no confían en ti»).
- **Aldea restaurada** (D8) = estatua llena + AMISTOSA + todos los extraviados rescatados. Cuenta para el final.
- **También es:**
  - punto de descanso y de reaparición (§4.4);
  - nodo del viaje entre estatuas, solo con la aldea amistosa (`lordania.md` §2.2; tarea aparte).

#### 4.9.1 La aldea se ilumina por grados

Un cuarto del coste cada grado:

| Lo ofrecido | Qué aparece |
|---|---|
| 0 (amistosa) | Ventanas con luz tenue; la paleta apagada de hoy; sin humo ni sonidos de vida |
| ¼ | Humo en las chimeneas; ventanas más cálidas; macetas con flores |
| ½ | Faroles cálidos por las calles; ropa tendida; cubo y cuerda en el pozo |
| ¾ | Banderines entre las casas; pájaros y luciérnagas blancas; murmullo de conversación |
| Llena | Haz de luz sobre la estatua; motas blancas a su alrededor; la aldea con todo su color; una campanada |

- **Color:** la saturación y la calidez de la aldea suben con lo ofrecido (parámetro del sombreador).
- **Con una agresión:**
  - lo vivo se va al instante;
  - lo físico (flores, banderines, ropa tendida) se marchita y destiñe;
  - todo vuelve a brotar al rellenar la estatua.

### 4.10 El final

- Cuenta las aldeas restauradas: las seis con vecinos (`lordania.md` §2.1).
- Se evalúa antes del jefe final.
- Una aldea restaurada que sufre una agresión deja de contar hasta que se vuelve a restaurar.

### 4.11 Cuerpos y pira

**Eliminado en la v5.** Los caídos se quedan en el suelo hasta el reinicio.

### 4.12 Extraviados

- **Dónde:** colocados a mano en las zonas de conexión cercanas a su aldea; en la demo, ruinas, arena y cripta. Escondidos y lejos de los puestos enemigos, que les ignoran.
- **Cómo se encuentran:** un sollozo con emisor 3D guía hasta ellos.
- **Rescatarlo** es ofrecerle 1 esperanza. Se levanta, se va andando y, cuando ya no se ve, aparece en su casa. Nada de escoltas.
- **Al llegar:**
  - en AMISTOSA, vecino normal;
  - en RECELO, agradecido, y cuenta como calmado;
  - en HOSTIL, huye como los demás.
- **Si le golpeas fuera de la aldea:** no es agresión a la aldea, porque no hay testigos. Huye unos metros y se encoge. Si cae, vuelve a su escondite con el reinicio.

---

## 5. La economía de la esperanza (hecha)

- **Entradas:**
  - sorteo por tipo de enemigo, más alto cuanto más duro, con seguro tras 4 sin premio;
  - los enemigos vuelven con el reinicio;
  - llamitas fijas del tutorial, una vez por partida.
- **Salidas:** curarse (1), calmar (1), levantar (1), rescatar (1) y la estatua (10).
- **Riesgo:** se pierde al morir (montón). Lo ofrecido queda a salvo.

---

## 6. Escenarios límite

| Escenario | Qué pasa |
|---|---|
| Tu bola de fuego, o la onda del ataque en caída, alcanza a un vecino | Agresión: es daño tuyo |
| Rompes una vasija o una caja | Nada |
| Golpeas por la espalda a un guardia desprevenido de una aldea amistosa | Agresión, y golpe furtivo |
| Un guardia se te arrima él | No cuenta: se para o se aparta |
| Entras en una aldea HOSTIL | Las armas no se guardan solas |
| Derribas a todos los vecinos y a los guardias | La aldea sigue HOSTIL y vacía hasta el reinicio; entonces todos están de pie y asustados |
| Quieres descansar en la estatua con la aldea hostil | No se puede; hay que morir o descansar en un memorial |
| Descansas en la estatua en recelo | Se puede: vida, reaparición y reinicio. La aldea sigue en recelo |
| Derribas a un vecino en recelo | HOSTIL, calmados a 0; sigue caído hasta el siguiente reinicio |
| Mueres dentro de una aldea hostil | Montón dentro; reinicio, y la aldea pasa a recelo |
| Te faltan 7 calmas y no tienes esperanza | Toca salir a buscarla: los enemigos la sueltan y vuelven con el reinicio |
| Quieres curarte en plena pelea con un vecino delante | En HOSTIL los vecinos no son interactuables: Y cura |
| Golpeas a un extraviado mientras peleas con esqueletos | La aldea no se entera |
| Llenas la estatua y después agredes | Estatua a 0, velas apagadas, detalles marchitos, deja de estar restaurada. La bendición se queda |
| Cambias de atuendo delante de un vecino | Reacciona en el siguiente encuentro |
| Fijas un objetivo dentro de la aldea | Cuenta como armas fuera |
| Reinicias la partida (R) | Todo a su estado inicial |

---

## 7. Decisiones

### 7.1 Decididas

| # | Qué | Cómo queda |
|---|---|---|
| D1 / D12 / D15 / D17 | Esperanza y enemigos | Sorteo por tipo con seguro; los enemigos no se rearman solos, vuelven con el reinicio (salvo jefes). Hecho |
| D2 / D2b | Reinicio | Morir, descansar en memorial o estatua, o cargar partida: vida (al descansar), reaparición, enemigos y caídos de vuelta, HOSTIL → RECELO. **No calma** |
| D13 / D14 | Morir | Montón souls en todo el juego, también en el tutorial; reaparecer con 1. Hecho |
| D19 | Reglas del tutorial | Superada: el tutorial ya usa las reglas souls (`muerte-souls`) y el reinicio del mundo |
| D3 | Guardias | Nunca empiezan: alto, empujón y solo tus golpes |
| **D20** (v5) | Muerte de PNJ | Temporal: 1 golpe huye, 2 cae hasta el reinicio. Sin cuerpos, pira, esqueletos ni vuelta a buscarlos |
| **D21** (v5) | Perdón | Un tercio de los vecinos calmados (21 → 7) |
| **D22** (v5) | Extraviados | Solo los iniciales; se rescatan una vez |
| **D23** (v5) | Quiénes son los guardias | El Guardia del poblado (lanza), con clips de combate |
| **D24** (v5) | Estatua | También punto de descanso y de reaparición |
| D8 | Aldea restaurada | Estatua llena + AMISTOSA + todos los extraviados rescatados |
| D10 | Rescatados en recelo | Agradecidos, cuentan como calmados |
| D16 / D18 | Luces y detalles | Velas, ventanas y detalles por grados; con la agresión, lo vivo se va y lo físico se marchita |

### 7.2 Pendientes menores

Se aplica la propuesta mientras no se diga otra cosa.

| # | Pregunta | Propongo |
|---|---|---|
| D4 | ¿Mismas excepciones de combate con guardias que con esqueletos? | Sí |
| D7 | ¿Golpear a un extraviado fuera es agresión? | No |
| D9 | ¿Bendiciones fijas o a elegir? | Una fija por estatua |
| D11 | ¿Premio de los desesperanzados? | Oro |
| D25 | ¿Menú en la estatua? | Sí: Descansar / Ofrecer esperanza / Viajar |
| D26 | Con la túnica, ¿los niños se siguen escondiendo? | Que se asombren y después se acerquen curiosos, como con otra ropa |

---

## 8. Tareas y orden

Los prompts están en `poblados_tareas.md`, junto a este documento.

| # | Tarea | Qué entrega | Depende de | Tamaño |
|---|---|---|---|---|
| 1 | `aldeano-asombro` | Túnica → `asombro` (clip existente); `asustarse` solo para el miedo | — | S |
| 2 | `aldea-estado` | Nodo `Aldea`, estados y transiciones; agresión; caídos temporales; enganche al reinicio; reacciones; funda | — | M-L |
| 3 | `ofrecer-esperanza` | Verbo con coste; clip `ofrecer`; calmar; perdón con un tercio | 2 | M |
| 4 | `guardia-combate` | Clips de combate del Guardia (alto, empujón, estocada, parry, caer) y su conducta | 2 | L |
| 5 | `aldea-v2` | Adaptar el poblado: plaza de la estatua con su corro de velas, memorial fuera, rincón del desesperanzado, sitios para los detalles, puntos de rescate | 2 | M |
| 6 | `estatua-aldea` | La mecánica de la estatua: menú, descansar, ofrecer, velas, bendición, restaurada | 3, 5 | L |
| 7 | `aldea-ilumina` | Los grados de §4.9.1 y el marchitado | 5, 6 | M-L |
| 8 | `desesperanzados` | Clip `sentado_llorando`, levantarlos, oro | 3, 5 | M |
| 9 | `extraviados` | Extraviados iniciales, sollozo, rescate, restaurada completa | 3, 5, 6 | M |
| 10 | `guardado-partida` | Guardar y cargar; cargar = reinicio | 2 (antes de la segunda aldea) | M |
| 11 | `final-esperanza` | Finales según las aldeas restauradas | 6, 9, 10 | — |

- **Fuera de esta lista:**
  - `kit-poblado` (`kit_poblado_tareas.md`), después de la 5 o en paralelo;
  - el viaje entre estatuas (`lordania.md` §2.2), cuando haya una segunda estatua.
- **Hechas o eliminadas desde la v4:**
  - hechas: `esperanza-enemigos`, `memorial` (como `mecanica-memorial`), `perder-esperanza` (como `muerte-souls`) y el modelo de `estatua-diosa`;
  - sustituida: `guardia-modelo`, por `guardia-combate`;
  - eliminada: `cuerpos-pira`.
- **Hitos:**
  - A, «El pueblo te mira»: tareas 1 a 3;
  - B, «La aldea se defiende»: 4;
  - C, «Devolver la esperanza»: 5 a 9;
  - D, «La partida entera»: 10 y 11.

---

## 9. Riesgos técnicos

- **Reescribir la hostilidad de `Aldeano`** (hoy por vecino, con oficios, charlas y puestos de `VidaAldea`), sin romper la vida del poblado. Un vecino que huye o cae debe soltar su puesto y su pareja de charla.
- **Levantar a los caídos en el reinicio** sin recargar la escena: vuelven a su sitio y a su rutina, y recuperan su puesto.
- **El combate del Guardia** reutiliza las reglas del parry de los esqueletos (`Jugador.aturdir`): hay que sacar lo común a un componente sin cambiar a los esqueletos. La herencia permite `Personaje → Aldeano → Guardia` (3 niveles).
- **Clips con lanza** en el cuerpo `aldeano_v2`: holguras de la lanza contra la cabeza y el suelo.
- **Rendimiento:** 21 vecinos con muelles, más velas, faroles y partículas. Medir en la aldea (≥ 60 fps).

---

## Historial

- **11-12-2026, v1 a v4:** análisis, decisiones de economía, memorial, muerte souls, guardias, cuerpos y pira, extraviados con plazas, velas y grados.
- **21-12-2026, v5:**
  - la muerte de los PNJ es temporal, hasta el reinicio;
  - se eliminan cuerpos, pira, esqueletos de vecino, plazas y la vuelta de los extraviados;
  - se mantienen solo los extraviados iniciales;
  - perdón con un tercio;
  - los guardias son el Guardia del poblado (lanza);
  - la estatua es también punto de descanso y reaparición.

  Actualizado con lo ya hecho en el repo (aldeanos v2, memorial, muerte souls, sorteo, modelo de la estatua). Quedan 11 tareas. Copia en el repo: `docs/mundo/`.
