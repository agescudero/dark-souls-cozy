# Tarea: tutorial 03, «La cámara de la llama» (el mago negro, jefe final del tutorial)

Vas a construir en Godot el final del tutorial: lo que hay tras la puerta drazga de la sala del foso, donde hoy pone «Continuará…». Un pasillo corto y, al final, la cámara principal del templo, con el primer jefe. Este documento es la especificación. Los números ①–⑩ del mapa son los *beats* de §4 y las coordenadas coinciden con las de la imagen.

| Archivo (en `docs/niveles/`) | Qué es |
|---|---|
| `tutorial_03_mapa.png` y `tutorial_03_nivel.json` | Mapa cenital y su fuente, con todas las coordenadas |
| `tutorial_03_fases.png` | Las cuatro fases del jefe: puestos, rutas y tiempos de un ciclo |
| `tutorial_03_vistas.png` | Maqueta del encuadre de combate con la proyección real del juego, y la barra de vida |
| `tutorial_03_grabados.png` y `tutorial_03_grabados.json` | Los cinco grabados de los muros y sus vértices, para Blender |
| `tutorial_03_audio.md` | Sonidos que hacen falta |
| `tutorial_03_tareas.md` | El reparto en tareas, con la petición de cada una para `/game-refine` |

## 0. Antes de tocar nada

1. Sigue el protocolo de `CLAUDE.md`. Fichas que vas a necesitar, según la tarea: `enemigos`, `proyectiles`, `defensa`, `camara_y_fijado`, `curacion_y_esperanza`, `vida_muerte_reaparicion`, `equipo`, `interfaz_y_controles`, `mundo_continuo`, `tutorial`; y las estructuras `escenario_tramos`, `personajes`, `combate`, `interfaz`. Del jefe, `docs/mago_negro.md` («Para la tarea de la pelea»). **Reutiliza lo que exista:** el modelo y los 16 clips del mago negro ya están en `juego/arte/mago_negro/`, y los esqueletos, el director de disparos, las bolas devueltas, las llamitas, los memoriales y el cine ya funcionan. §5.1 dice qué piezas hay que ampliar.
2. Cada tarea de `tutorial_03_tareas.md` pasa por `/game-refine` → `/game-implement` → `/game-commit`, y su SPEC cita las secciones de este documento que cubre.
3. GDScript con tipos. Cuando uses por primera vez un concepto de Godot, explícamelo en dos o tres líneas, con su equivalente en Java si lo tiene.
4. Si al implementarlo cambias algo del diseño, actualiza este documento y el JSON.

## 1. Intención

El jugador acaba de aprender a devolver el fuego porque vio morir a K. Sale del foso, respira en un pasillo y sube hacia un cántico. Arriba está la sala principal del templo, vieja y rota como todo lo demás, pero **imponente**: muros de cinco metros con grabados, una luna entera en el suelo y, en el centro, un mago de espaldas rodeado de sus muertos. No le esperaban: **le interrumpe.**

La pelea es el examen del tutorial y cada fase pregunta por algo distinto: en la 1, abrirse paso entre esqueletos hasta quien los levanta; en la 2, devolver el fuego a un blanco que se mueve; en la 3, devolverlo tres veces seguidas; en la 4, todo a la vez. Es un jefe retador, pero de tutorial: cada cambio de fase regala un respiro, los esqueletos sueltan esperanza y la que se recoge se conserva al morir.

Al final, la pregunta que deja el sombrero en el suelo es la que abre la siguiente parte: ¿y si el fuego fuera mío?

Tono «dark souls cozy»: travieso y siniestro, nunca gore. **El blanco puro es solo de la esperanza:** la llama de la pila, el farolillo del mago y las llamitas. El fuego del mago es naranja con halo violeta.

## 2. Coordenadas, alturas y cámara

- **Coordenadas locales del tramo 3**, en metros. X = este, Z = sur (−Z = norte, arriba en el mapa), Y = arriba. El origen (0, 0) es la esquina superior izquierda del mapa.
- **En el mundo: X = x + 188 y Z = z − 71.** Desde el tramo 2: x₃ = x₂ − 114 y z₃ = z₂ + 15,5. La puerta drazga, (119,5, 27,5) del tramo 2, es aquí (5,5, 43). Es un tramo nuevo (`Tramo3`, con `MapaCamara` de datos puros), colgado de `NivelTutorial` con desplazamiento (188, 0, −71).
- **Alturas:** pasillo, +8,5 (la de la sala del foso). Escalinata, de +8,5 (z = 35) a +10 (z = 29): 14° de pendiente, peldaños pintados sobre una rampa. Cámara y salida, +10.
- **Se sube hacia el norte,** alejándose de la cámara: lo alto nunca tapa al caballero. Los muros del norte y del oeste miden 5 m; los del sur y el este, 1 m como mucho. Las columnas rotas de la cámara (1,7 m) usan el material que se desvanece.
- **Límites:** bosque y ladera como en el tramo 2. Fuera de los muros, la ladera cae; del lado de la cámara, ningún árbol asoma por encima del pretil.
- **Costura:** la forma `salida` del tramo 2 llega hasta (126, 27,5), que aquí es (12, 43). El pasillo empieza en (11, 43) para que se solapen y no quede una pared invisible en la junta.
- **Ojo con el dueño de las celdas:** el dibujo del tramo 2 (`MapaRuinas.MAPA`, 127 m de ancho) llega aquí hasta x = 13 y pisa un metro del oeste de la cámara. `NivelPorTramos.dueno()` da cada celda al primer tramo que la tiene en su dibujo, así que esa franja saldría con el suelo del tramo 2. Recorta ese rectángulo o resuélvelo en el compositor.

## 3. Zonas

| Zona | Geometría | Función | Intensidad |
|---|---|---|---|
| **Z13 Pasillo** | Camino de 4 m (11, 43) → (20, 43), a la derecha; después, camino de 4 m (20, 43) → (20, 25,5), hacia arriba, con la escalinata entre z = 35 y z = 29 | Respiro y presagio | baja |
| **Z14 Cámara de la llama** | Octógono (15, 10), (25, 10), (28, 13), (28, 23), (25, 26), (15, 26), (12, 23), (12, 13): 16 × 16 m con las esquinas cortadas | El jefe | muy alta |
| **Z15 Salida** | Camino de 4 m (20, 10,5) → (20, 2), bajo un arco de (17,5, 9,5) a (22,5, 9,5) | Cerrada hasta el final | |

**Zona de enemigos** (`zona_en()`): `t3_camara`, solo la Z14. El pasillo y la salida no son de nadie.

**Lo que hay en la cámara:**

| Qué | Dónde | Notas |
|---|---|---|
| Pila del ritual | (20, 16,5), radio 0,8, alto 0,8 m | Con una llama blanca. Baja: no tapa el fuego, pero sí estorba a pie |
| Columnas rotas (cobertura) | (15,5, 20,5) y (24,5, 20,5), radio 0,8, alto 1,7 m | Tapan las bolas, también las del jefe en vuelo si el caballero está pegado a ellas |
| Braseros-percha P1–P4 | (14, 12), (26, 12), (26, 24), (14, 24) | Alumbran las cuatro esquinas; el jefe vuela de uno a otro |
| Media columna adosada | (12,3, 18), radio 0,45 | Entre los dos grabados del muro oeste |
| Grabados | G1 de (12,1, 22,4) a (12,1, 19,2); G2 de (12,1, 16,8) a (12,1, 13,6); G3 de (12,4, 12,6) a (14,6, 10,4); G4 de (15,3, 10,1) a (16,7, 10,1); G5 de (23,3, 10,1) a (24,7, 10,1) | La base del campo, a 0,95 m del suelo. G3 es el único que la cámara ve de frente: es el principal |
| Sello de entrada | de (18, 26,3) a (22, 26,3) | 1 m de alto a la vista: está del lado de la cámara. Se enciende en ③ |
| Sello de salida | de (18, 9,9) a (22, 9,9) | 2,4 m de alto. Arde desde antes de que llegue el caballero |

## 4. Recorrido beat a beat

### ① Tras la puerta drazga, en (8, 43)
- **Cambio en el tramo 2:** el «Continuará…» de x = 122 desaparece y pasa a ⑩. La puerta de la sala del foso, de (5,5, 41) a (5,5, 45) en estas coordenadas, sigue igual.
- El pasillo discurre hacia la derecha. En el muro norte, alto, un panel de relieve de (8,5, 40,9) a (14,5, 40,9) (el `panel_relieve` del kit, liso de momento). Una antorcha en (18,3, 40,9), justo en el recodo, tira del jugador; junto a ella, una vasija vacía en (18,6, 41,6).
- **El memorial de K, en la sala del foso, es la cura y el punto de reaparición de esta pelea** (§5.9). Ya existe (id `foso`, orden 7) y no se toca: no hay checkpoint nuevo ni cura en el pasillo.
- Silencio después de las explosiones. Para qué: es el valle entre dos picos, y deja sitio para volver atrás a descansar.

### ② La escalinata, en (20, 36,6)
- Al pie de los peldaños ya se oye un **cántico** grave que baja de la cámara (emisor en la pila) y, en lo alto de los peldaños, un resplandor blanco que late despacio.
- Para qué: es el umbral. Quien quiera volver a descansar, todavía puede.

### ③ Umbral, en (21,4, 25)
- **Trigger** en la línea z = 25, de x = 18 a x = 22, con el caballero vivo y con control:
  - la primera vez, la cinemática de ④ (indicador `cinematica_mago_vista` en `EstadoJuego`);
  - tras morir, una entrada corta de 1,0 s, sin barras de cine: el mago se gira, la barra se llena, arde el sello de entrada y empieza la fase 1.
- **La entrada se cierra:** arde el sello de entrada (§5.6) y no se sale hasta el final. Para qué: sin él, el pasillo sería un sitio seguro desde el que curarse sin riesgo.

### ④ El ritual interrumpido, en (20, 16,5)
- **Antes del trigger**, desde la puerta, la escena ya está en marcha y nadie mira al caballero:
  - **El mago negro**, en (20, 19,7), **de espaldas** al caballero, de pie en el suelo (`reposo`).
  - **Nueve esqueletos** cierran el corro alrededor de la pila, a 3,2 m, quietos y mirando a la llama, con los ojos al 40 % latiendo a la vez:

    | | Tipo | En el corro | Puesto de combate |
    |---|---|---|---|
    | L1 | espada | (17, 17,5) | libre |
    | L2 | espada | (23, 17,5) | libre |
    | L3 | espada | (20, 13,3) | libre |
    | L4 | espada y escudo | (18,1, 19,1) | escolta: 1,4 m a la izquierda y 1,7 m por delante del mago |
    | L5 | espada y escudo | (21,9, 19,1) | escolta: lo mismo, a la derecha |
    | L6 | arquero | (17, 15,5) | (16,2, 11,6) |
    | L7 | arquero | (23, 15,5) | (23,8, 11,6) |
    | L8 | mago | (18,1, 13,9) | (13,2, 16,6) |
    | L9 | mago | (21,9, 13,9) | (26,8, 16,6) |

- **Guion** (todos los tiempos, en variables exportadas; el caballero, sin control e invulnerable):

  | t (s) | Qué pasa |
  |---|---|
  | 0,0 | Barras de cine. El caballero anda hasta (20, 24). La cámara abre hasta ver la sala entera, con el grabado G3: centro en (19,5, 16,5), ×1,3, en 1,2 s |
  | 1,4 | La llama de la pila tiembla, se estira en un hilo blanco y entra en el **farolillo** del mago (1,0 s). La pila se queda a oscuras y el cántico se corta en seco |
  | 2,6 | El mago levanta la cabeza. Un segundo de silencio |
  | 3,4 | **Se da la vuelta** despacio hacia el caballero (0,8 s). Al encararle, los ojos se encienden ×3: está molesto |
  | 4,4 | Se despega del suelo (`elevarse`, 1,25 s). Los nueve esqueletos giran la cabeza a la vez, con un solo chasquido |
  | 5,7 | `lanzar`, sin bola: un manotazo hacia el caballero que los manda a por él. Se llena la barra de vida (0,8 s) y arde el sello de entrada |
  | 6,6 | Fuera barras. Vuelve el control y empieza la fase 1 |

- Al acabar, el mago vuela por encima del corro hasta la retaguardia, (20, 12,3), y cada esqueleto va a su puesto andando (2,4 m/s).
- No existe un clip de fastidio: basta el giro con `reposo`, la pausa y los ojos. Si no se lee, anota como pendiente de arte un clip `fastidio` (gira la cabeza, golpea el suelo con el bastón).

### ⑤ Fase 1, del 100 al 75 %: la retaguardia, en (20, 12,3)
- El mago flota a ras de suelo (`flotar`) en uno de sus **tres puestos**: B1 (20, 12,3), B2 (15, 14,4) y B3 (25, 14,4). La espada le alcanza.
- **Lanza una bola cada 8 s** (la primera, a los 4 s): 6 m/s, quita 1, se puede devolver.
- **Cada tipo de esqueleto tiene su papel:** L1–L3 persiguen y acechan por toda la sala; L4 y L5 no se separan del mago y solo pelean si el caballero se acerca a menos de 4,5 m de él; L6–L9 tiran por turnos desde sus puestos, uno cada 3 s en total. Siempre **un solo tajo a la vez y un solo fuego a la vez** (§5.4).
- **Resurrección:** cada esqueleto que cae empieza una cuenta de **7 s**. A los 5,5 s sale un **hilo violeta** del bastón del mago hasta sus huesos, que tiemblan y empiezan a alzarse (1,5 s, como los dormidos); a los 7 s está en pie, con la vida llena. Los de a pie se alzan donde cayeron; los arqueros y los magos, en su puesto.
- **Cada muerte sortea esperanza**, también las de los ya revividos (§5.5).
- **Herir al mago** (tajo, 1; bola devuelta, 2) le deja **aturdido 3 s** (clip `aturdido`), **devuelve a 7 todas las cuentas** y rompe los hilos: el que se estuviera alzando vuelve a caer.
  - Mientras está aturdido le entra todo, hasta **5 de daño**: un combo completo. El golpe que completa los 5 le despide hacia atrás y corta el aturdimiento.
  - Al recuperarse, invulnerable, vuela en 1,2 s al puesto más alejado del caballero, y sus dos escoltas van con él.
- **Solo se avanza hiriéndole.** Si el caballero lleva 3 resurrecciones o 25 s sin tocarle, aviso de 5 s: «El mago negro los levanta. Ve a por él.»
- Para qué: el bucle es limpiar un hueco, cruzarlo antes de los 7 s, castigar y volver. Quien va justo de vida puede quedarse a ganar esperanza, pero la pelea no avanza.

### ⑥ Fase 2, del 75 al 50 %: de esquina en esquina, en (26, 12)
- **Cambio de fase** (2,5 s, jefe invulnerable, sin fuego): va al centro, sobre la pila, y hace `conjuro_grande`. Al soltarlo (1,5 s), **los esqueletos que sigan en pie se desmoronan** y su luz violeta sube hacia él, que se eleva a **2,2 m**. Le ha robado la fuerza a los suyos para volar. Estas muertes no sueltan esperanza.
- Vuela **en orden**, P1 (14, 12) → P2 (26, 12) → P3 (26, 24) → P4 (14, 24) → P1, siempre encarado al caballero. La primera esquina es la más alejada de él. **Si el caballero está a menos de 4 m de la esquina que toca, se la salta** (también en las fases 3 y 4): así una bola tarda siempre más de medio segundo en llegar y no se gana esperando debajo.
- **Ciclo de 3,6 s:** vuelo suave de 1,7 s, apunta 0,5 s (`lanzar`, la bola sale en el fotograma 12) y se queda 1,4 s. Una bola en cada esquina, a 6 m/s.
- Solo le hieren sus propias bolas devueltas: 2 de vida cada una. **La bola devuelta le persigue**, así que le llega aunque ya haya echado a volar.
- Para saber dónde está de verdad: un **aro naranja en el suelo**, debajo de él, y el brasero al que se dirige, que llamea 0,5 s antes de que llegue.

### ⑦ Fase 3, del 50 al 25 %: tres seguidas, en (26, 24)
- Cambio de fase: se sacude entero, tiembla la cámara y **los cuatro braseros pasan de naranja a violeta**.
- Vuela **al azar**, también en diagonal, sin repetir esquina: 1,1 s por los lados y 1,5 s en diagonal.
- En cada esquina, **ráfaga de tres bolas** a 7 m/s, con 0,65 s entre una y otra, apuntando cada una a donde está el caballero al salir. Después, 1,0 s quieto. Ciclo de unos 4 s.
- De una ráfaga, la primera bola que le devuelves quita 2 y las siguientes, 1: premia devolver las tres sin que la fase dure un suspiro.
- Para qué: es la lección de K («de una en una se devuelven; tres a la vez te arrollan») convertida en ritmo.

### ⑧ Fase 4, del 25 al 0 %: todo a la vez, en (14, 24)
- Cambio de fase: sobre la pila, `conjuro_grande`. Los nueve se alzan **en el corro del ritual**, en los mismos sitios que al principio, y van a sus puestos. L4 y L5 ya no escoltan: acosan como L1–L3.
- El jefe vuela y dispara como en la fase 3, con vuelos de 1,3 s (1,7 s en diagonal) y 2,0 s quieto tras la ráfaga: ese hueco es el turno de los arqueros y los magos, que solo tiran entonces.
- Vuelven las resurrecciones a los 7 s y la esperanza. Devolverle una bola pone las cuentas a 7.

### ⑨ La derrota y el sombrero, en (15,4, 22,6)
- Con el último golpe: cámara lenta 0,3× durante 0,6 s, **la cámara se centra en el mago con el zoom más cercano y vuelve suave al caballero en zoom normal en el fotograma 84 (decidido por Álvaro, 20-12-2026)**, el caballero deja de poder ser herido, se borran los proyectiles y **todos los esqueletos se desmoronan a la vez**, sin soltar esperanza.
- Clip `derrota` (84 fotogramas). Durante los 40 primeros, el mago se desliza a su **punto de caída**, 2 m hacia el centro desde la esquina más cercana: (15,4, 13,4), (24,6, 13,4), (24,6, 22,6) o (15,4, 22,6).

  | Fotograma | Qué se dispara |
  |---|---|
  | 6, 14, 22, 32 | Rayo y explosión sobre el cuerpo, cada vez mayores |
  | 54 | La última explosión. **El farolillo se rompe** y salen tres llamitas: dos van al caballero (`volar_a`, 1,8 s) y la tercera **vuelve a la pila y la enciende** |
  | 54–66 | El sombrero, ya solo, cae desde 2,2 m |
  | 66 | Golpe en el suelo: polvo y un «pof» sordo |
  | 84 | Se cambia por `sombrero_caido_v1.glb` (mismo sitio y giro) con `BrilloUsable` e `Interactuable` |

- La barra de vida se va 1 s después. Los braseros vuelven a naranja, bajos. **Los sellos siguen ardiendo:** es lo único que aún obedece al mago.
- **Inspeccionar es obligatorio.** Aviso flotante «{interactuar} Inspeccionar». El caballero se arrodilla, hurga y se levanta (los clips del memorial: `arrodillarse`, `hurgar`, `incorporarse`) y sale el panel «Has obtenido la túnica y el bastón de mago.» Se obtienen (`Equipo.obtener`), **no se equipan**: cambiar de equipo es la siguiente lección. El sombrero se queda donde está, sin brillo.
- **Bloqueo suave:** si intenta salir antes, en la línea z = 10,9, de x = 18 a x = 22, mensaje narrativo «Algo arde todavía bajo el sombrero.»

### ⑩ La salida, en (20, 7,6)
- Al cerrar el panel se apagan los dos sellos (1,2 s, de los extremos al centro, con un soplo). Detrás del arco, luna y luciérnagas en (20, 4).
- **Provisional,** hasta la siguiente parte: un trigger en la línea z = 5, de x = 18 a x = 22, muestra «Continuará…» y carga la demo conservando esperanza y oro (la demo ya empieza con todo el equipo).

## 5. Sistemas

### 5.1 Lo que hay que ampliar de lo que ya existe
Comprobado en el código a 16-12-2026:

| Hoy | Qué hace falta |
|---|---|
| `Enemigo._physics_process` aplica gravedad siempre, y en `GUION` no se le puede fijar (`esta_vivo()` da falso) | El mago vuela estando vivo y fijable: `MagoNegro` lleva su propia altura |
| `Enemigo.revivir()` devuelve al muerto a su puesto de golpe; `alzarse()` solo sale de `DORMIDO` | Revivir alzándose de los huesos, donde cayó o en su puesto, y poder cancelarlo a medias |
| `Enemigo.jefe` solo lo mira `ReglasMemorial`; `NivelTutorial._al_reaparecer` reinicia a los **vivos** de la zona | Al morir el caballero en `t3_camara` vuelve todo al principio: jefe con la vida llena y **los nueve en pie**, muertos incluidos |
| `BolaFuego.ALCANCE` es constante (14 m) y `devolver()` olvida el objetivo: la bola devuelta va recta | Alcance por bola (24 m para el jefe) y devolución que persigue a quien la lanzó (9 m/s, giro 6) |
| `Devolucion` elige al fijado o al más cercano en ±60° y 15 m | La bola **del jefe vuelve siempre al jefe**, sin buscar a otro. Las de L8 y L9 siguen la regla de hoy, y si dan al mago, le hieren |
| Una bola devuelta explota con el primer enemigo que toca | La del jefe atraviesa a los esqueletos: hiere a cada uno (2) y sigue |
| `Fijador`: alcance 9 m, se suelta a 12,6 m | Alcance propio por enemigo: 20 m para el jefe |
| `CamaraIso.enfocar()` va a un punto fijo con peso 1 | Encuadre de duelo (§5.7) |
| `Interfaz`: los avisos ocupan de 130 a 220 px sobre el borde inferior | La barra del jefe cabe debajo, sin moverlos |
| Los enemigos no sueltan esperanza salvo las llamitas puestas a mano | §5.5 |

### 5.2 `MagoNegro` (extiende `Enemigo`)
- Escena `mago_negro.tscn`, con cápsula de 0,25 × 0,95 m. `vida_maxima = 40`, `jefe = true`, `sigilo = false`, `rearmarse = false`, `reinicio_memorial = false`, **sin rombos** sobre la cabeza.
- Métodos: `volar_a(punto, altura, segundos)`, `lanzar_bola()`, `lanzar_rafaga(n, separacion)`, `conjurar_grande()`, `aturdir_jefe()`, `retirarse_a(punto)`, `derrotar(punto_caida)`. Señales: `herido(dano)`, `recuperado`, `ha_llegado`, `bola_lanzada(bola)`, `rafaga_terminada`, `derrotado`.
- **Vuelo fluido:** aceleración y frenada suaves (*smootherstep*), con un arco lateral de 1,2 m y una subida de 0,4 m a mitad de camino. Mira siempre al caballero; el clip (`flotar_avanzar`, `_atras`, `_der`, `_izq`) sale de la dirección en que se mueve respecto a su frente.
- En vuelo suben el cuerpo y la colisión a la vez. A 2,2 m la espada no llega: la esfera del tajo sube hasta 1,0 m y el ataque en caída pega al aterrizar.
- Invulnerable (cinemática, cambio de fase, retirada): el golpe rebota con chispas violetas, sin quitar vida.
- Tras `derrota`, `reset_physics_interpolation()` antes de reutilizar el muñeco (aviso de `docs/mago_negro.md`).

### 5.3 `FasesJefe` (clase pura, con pruebas unitarias)
- Lleva la vida (40) y las cuatro fases de 10. **Cada fase empieza justo en 30, 20 y 10:** el daño que sobra en el golpe que cambia de fase se pierde, y hasta que termina el cambio no entra más.
- Decide cuánto quita cada golpe: tajo, 1; ataque en caída, 2; bola devuelta, 2, o 1 si es la segunda o la tercera de la misma ráfaga. Y el tope de 5 por aturdimiento.

### 5.4 `CombateMagoNegro`: quién ataca y cuándo
- Un nodo hijo de `Tramo3` que gobierna al jefe, a los nueve, los sellos, la barra y la cámara. Si pasa de 600 líneas, repártelo en componentes: fases, lacayos y resurrecciones, cámara e interfaz.
- **Un solo tajo a la vez:** ya lo hace `Esqueleto._turno`. `grupo_ataque` común a los cinco, con 0,9 s de cadencia.
- **Un solo fuego a la vez:** `DirectorDisparos` en modo `TURNOS` con L6–L9 (3,0 s; 3,5 s con dos vivos o menos). Cuando le toca al jefe, el director espera: `retrasar(2,0)` en la fase 1; en la 4, `pausar()` desde que el jefe apunta hasta que se resuelve su última bola.
- **Las cuentas de resurrección**, en una clase pura con pruebas: alta al morir, hilo a los 5,5 s, en pie a los 7 s, vuelta a 7 al herir al jefe (cada golpe las devuelve a 7). Se paran durante los cambios de fase.

### 5.5 Esperanza
- Es la economía ya decidida (`poblados.md` §5), activada en esta sala. **En `main`, a 17-12-2026, ningún enemigo sortea todavía** (las llamitas de los tramos 1 y 2 son fijas): el sorteo lo pone la tarea `esperanza-enemigos`. Probabilidad al morir: espada, 25 %; con escudo, 30 %; arquero, 30 %; mago, 50 %. **Seguro:** tras 4 muertes sin premio, la 5.ª suelta.
- El resto del tutorial conserva sus llamitas fijas. Los desmoronamientos de guion (cambio a la fase 2 y derrota) no sortean ni cuentan para el seguro.
- El jefe da tres llamitas (⑨): es el «100 % y más de una» de los jefes.

### 5.6 `SelloBrasas`
- Muro de fuego bajo y ancho: lenguas naranjas con el corazón violeta, brasas que suben y una sola luz. Exporta ancho, alto a la vista y color. La colisión mide siempre 3 m (el salto es de 1 m) y solo para a los personajes. No quema: empuja 0,3 m.
- `encender(segundos)`, `apagar(segundos)`, señal `apagado`.

### 5.7 Cámara de duelo
- Desde que empieza la fase 1 hasta la derrota: `forzar_lejos`, factor ×1,3 (14,3 m de alto visible) y foco en **40 % caballero + 40 % jefe + 20 % centro de la sala**, (20, 18). Sustituye al peso del fijado: no se suman.
- Es lo que se ve en `tutorial_03_vistas.png`. Con esta mezcla, el caballero y el jefe, en cualquiera de las cuatro esquinas, salen los dos en pantalla en el 98 % de las posiciones de la sala, dejando libre el 10 % de abajo para la barra. Con el zoom «lejos» de hoy y sin fijar, solo en el 48 %.
- Encuadre de la cinemática y extremos de la sala: de (11, 8,6) a (29, 27,4).

### 5.8 Barra de vida del jefe
- `BarraJefe`, componente de `Interfaz`: nombre («El mago negro», clave `t3_jefe`), barra y tres marcas en el 25, 50 y 75 %. Centrada abajo, 56 % del ancho. Aspecto y medidas, en `tutorial_03_vistas.png`.
- Se llena en 0,8 s al aparecer. Al herirle, baja al momento y lo perdido se queda en dorado 0,4 s antes de vaciarse. Al llegar a una marca, late una vez.
- Pensada para cualquier jefe: `mostrar(nombre, maxima, marcas)`, `poner(vida)`, `ocultar()`. Escucha señales; nadie del combate la pinta a mano.

### 5.9 Muerte y reaparición
- **Se reaparece en el memorial de K** (tramo 2, orden 7), con el mecanismo de siempre. Desde allí hay unos 43 m andando hasta la cámara, sin enemigos. Formarlo es opcional: quien no lo haya hecho reaparece en CP5, en la misma sala y a este lado del foso. En ninguno de los dos casos se repite a los magos, que siguen muertos.
- Al morir en `t3_camara`, con la pantalla en negro: jefe con la vida llena y de espaldas en el corro, los nueve en pie en sus sitios, la llama otra vez en la pila, sellos apagados, barra oculta, proyectiles fuera y contadores a cero. La puerta drazga sigue abierta. Al volver a cruzar el umbral, sin cinemática: la entrada corta de ③.
- Descansar en el memorial a mitad de camino no cambia nada en la cámara.
- La esperanza y el oro se conservan, y las llamitas sin recoger se quedan donde cayeron. Cada intento deja al jugador un poco mejor preparado.
- Indicadores en `EstadoJuego`, y a cero en `reiniciar_partida()`: `cinematica_mago_vista`, `mago_negro_vencido`, `sombrero_inspeccionado`. Si se recarga con el jefe vencido y el sombrero sin inspeccionar, el sombrero está en (20, 19,7) y los sellos arden.

## 6. Atmósfera, luz y sonido

- **Haces de luna:** pila en (20, 16,5), 3,4 m (el techo se hundió: entra la luna entera); salida en (20, 5), 2,2 m, apagado hasta ⑩.
- **Luces cálidas:** antorcha del recodo en (18,3, 40,9) y los braseros P1–P4. Sombras solo en la luna y, como mucho, en un brasero. En las fases 3 y 4, violetas.
- **El tiempo ha pasado:** raíces por encima de los muros, hiedra en los bordes de los grabados G1 y G4 (nunca sobre el campo grabado, para que se lean de noche), losas levantadas, musgo en las juntas y un derrumbe pequeño junto al arco. Nada de eso en el suelo de la pelea.
- **Suelo:** un círculo inciso de 6,4 m de diámetro alrededor de la pila, con diez lunas crecientes: los sitios del corro.
- **Partículas:** motas blancas sobre la pila, brasas en los sellos, luciérnagas en (20, 4).
- **Audio:** `docs/niveles/tutorial_03_audio.md`. **No descargues nada sin preguntarme.**

## 7. Valores de ajuste iniciales

En un Resource o en variables exportadas, para cambiarlos jugando.

| Parámetro | Valor inicial |
|---|---|
| Vida del jefe / por fase | 40 / 10 |
| Daño al jefe: tajo / caída / bola devuelta / siguientes de la ráfaga | 1 / 2 / 2 / 1 |
| Aturdimiento (fase 1) / tope de daño / retirada | 3 s / 5 / 1,2 s |
| Bola del jefe: daño / velocidad en fases 1–2 / en 3–4 / alcance | 1 / 6 m/s / 7 m/s / 24 m |
| Bola devuelta al jefe: velocidad / giro | 9 m/s / 6 |
| Fase 1: cadencia de bola / primera | 8 s / 4 s |
| Fase 2: vuelo / apunta / quieto | 1,7 / 0,5 / 1,4 s |
| Fase 3: vuelo (lado, diagonal) / apunta / entre bolas / quieto | 1,1 y 1,5 / 0,5 / 0,65 / 1,0 s |
| Fase 4: vuelo (lado, diagonal) / quieto | 1,3 y 1,7 / 2,0 s |
| Altura de vuelo / distancia a la que se salta una esquina | 2,2 m / 4 m |
| Cambio de fase | 2,5 s |
| Resurrección: en pie / hilo | 7 s / 5,5 s |
| Lacayos: vista y correa de L1–L3 | 20 m (toda la sala) |
| Escoltas: distancia al mago a la que pelean | 4,5 m |
| Tiro por turnos de L6–L9: con 3–4 vivos / con 1–2 | 3,0 / 3,5 s |
| Aviso «ve a por él» | 3 resurrecciones o 25 s sin tocarle |
| Recordatorio de devolver (fases 2–4) | el de la sala del foso: 4 paradas o 3 impactos |
| Cámara: factor / pesos (caballero, jefe, centro) | ×1,3 / 0,4, 0,4 y 0,2 |

**De dónde sale la vida del jefe.** Diez por fase son dos combos completos en la fase 1 y cinco bolas devueltas en la 2. Lo he tanteado con una simulación sencilla (4.000 peleas por perfil), que no sustituye a jugarlo: con 40 de vida, quien devuelve la mitad de las bolas tarda unos 105 s de combate puro y pierde unos 10 rombos; quien devuelve tres de cada diez cae casi siempre al primer intento, sobre todo en la fase 3, y gana hacia el sexto. Si al jugarlo se hace largo, baja primero a 32 (8 por fase) antes de tocar los tiempos.

**Las tres bolas se pueden devolver.** Tras devolver una, `Jugador` queda en `BLOQUEO` y con la guardia mantenida *atacar* reabre la ventana de parry, así que 0,65 s bastan. Con defensa perfecta sola, entre bajar el escudo (0,25 s) y la recuperación harían falta unos 0,8 s. Compruébalo en un guion; si no se puede, sube la separación antes que bajar la velocidad.

## 8. Fases de trabajo y cuándo están hechas

| Fase | Contenido | Hecha cuando… |
|---|---|---|
| **F1 Greybox** | §2, §3, la costura y el «Continuará…» en ⑩ | Voy de la sala del foso a ⑩ andando, sin carga ni costuras; nada me tapa en la cámara |
| **F2 El jefe, suelto** | §5.2, §5.3 y §5.8 en una escena de muestra | Vuela, lanza, se aturde y cae, y la barra lo cuenta |
| **F3 Ritual y fase 1** | ③, ④, ⑤, §5.4, §5.5, §5.6 (entrada), §5.9 | Entiendo sin texto que los levanta él y que herirle lo corta; al morir vuelvo al memorial de K y la pelea empieza de cero |
| **F4 Las fases de vuelo** | ⑥, ⑦, ⑧, §5.7 | Le devuelvo la bola y le llega siempre; la fase 4 aprieta sin ser un caos |
| **F5 Cierre** | ⑨, ⑩ | Cae el sombrero, lo inspecciono, tengo la túnica y el bastón y se abre la salida |
| **F6 Atmósfera y arte** | §6 y las piezas monumentales | La cámara impone al entrar; ≥ 60 fps con los diez en pie |

**No en esta tarea:** enseñar a cambiar de equipo, a fijar y a usar el bastón (la siguiente parte); música; que el mago vuelva a aparecer.

## 9. Textos exactos

| Clave | Texto |
|---|---|
| `t3_jefe` | El mago negro |
| `t3_ve_a_por_el` | El mago negro los levanta. Ve a por él. (**PROVISIONAL**) |
| `t3_inspeccionar` | {interactuar} Inspeccionar |
| `t3_tunica` | Has obtenido la túnica y el bastón de mago. |
| `t3_bloqueo_salida` | Algo arde todavía bajo el sombrero. (**PROVISIONAL**) |
| `t2_devolver_recordatorio`, `fin_seccion` | Ya existen; se reutilizan |

## 10. Qué no hacer

- Nada de sangre ni gore: los esqueletos se desmoronan y el mago se esfuma en su sombrero.
- No edites los `.glb` del mago negro ni del kit. Las piezas nuevas salen de scripts de Blender.
- No pongas muros altos ni árboles en el lado de la cámara (sur y este).
- No uses el blanco puro en nada que no sea esperanza.
- No dejes que dos tajos o dos fuegos lleguen a la vez: la dificultad está en el ritmo, no en el montón.
- No añadas mecánicas que no estén aquí sin preguntarme, ni descargues recursos.

## 11. Decisiones

De Álvaro, en su petición del 16-12-2026: el orden de las fases y sus umbrales (25 % cada una); bola de 1 de daño que se puede devolver; resurrección a los 7 s; herir al mago lo aturde y reinicia la cuenta; barra de vida abajo en lugar de rombos; esperanza en cada muerte, también tras revivir; inspeccionar el sombrero es obligatorio y da túnica y bastón.

De Álvaro, el 17-12-2026: son **nueve** esqueletos (3 de espada, 2 con escudo, 2 arqueros y 2 magos); los que sigan en pie **se desmoronan** al pasar a la fase 2; la entrada **se cierra** durante la pelea; al morir se reaparece en el **memorial de K**, sin checkpoint ni cura nuevos en el pasillo.

Propuestas por defecto, pendientes de su visto bueno (cada una, en su `/game-refine`):

| Qué | Propuesta | Alternativa |
|---|---|---|
| La bola devuelta al jefe | Le persigue siempre, sin tener que fijarle (fijar se enseña después) | Solo si le tienes fijado o delante |
| El farolillo | **Decidido (20-12-2026):** dos llamitas para el caballero y la tercera vuelve a la pila | Las tres para el caballero |
| Nombre de la sala, del jefe y motivos de los grabados | Los de este documento | Los que escriba Álvaro |
