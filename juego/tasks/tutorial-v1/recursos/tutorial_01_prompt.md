# Tarea: nivel tutorial 01, «El campamento caído» (primeras secciones)

Vas a construir en Godot las cinco primeras secciones del nivel tutorial. Este documento es la especificación. El mapa cenital que lo acompaña está en `docs/niveles/tutorial_01_mapa.png`: ábrelo antes de planificar. Los números ①–⑮ del mapa son los *beats* que se describen aquí, y todas las coordenadas coinciden con las de la imagen.

## 0. Antes de tocar nada

1. Lee `CLAUDE.md` y `docs/`. Después explora `juego/`: escena y script del jugador, InputMap, HUD de vida y maná, combate y animaciones, y la cámara isométrica. **Reutiliza lo que exista, no dupliques nada.** Si algo que este documento da por hecho no existe (por ejemplo el HUD de vida y maná), créalo en versión mínima y avísame.
2. Trabaja en **modo plan** y **por fases** (apartado 6). Al terminar cada fase:
   - haz un commit;
   - dame un resumen breve y explícame cómo probarla: qué hago en el juego y qué debería pasar;
   - espera mi OK antes de empezar la siguiente.
3. Escribe GDScript con tipos. Cuando uses por primera vez un concepto de Godot (señales, autoloads, Resources, `process_mode`, AnimationTree, Area3D…), explícamelo en dos o tres líneas, con su equivalente en Java si lo tiene.
4. Si al implementarlo cambias algo del diseño, actualiza este documento.

## 1. Intención del nivel

El caballero despierta como único superviviente de una compañía aniquilada. Es de noche, hace frío, hay silencio: el ambiente es de derrota. El nivel enseña cuatro cosas, en este orden: **equiparse, atacar, recoger esperanza, y bloquear y contraatacar.** Cada lección se presenta en un espacio seguro antes de exigirla, y cada pico de tensión va seguido de un respiro (en el mapa está la curva de intensidad).

El tono es «dark souls cozy»: melancólico, nunca gore. Sin sangre: los cuerpos son armaduras caídas.

Regla de color del nivel: **el blanco puro se reserva para la esperanza.** El bosque es frío (verdes oscuros y azules), y el fuego y los faroles son naranja apagado. La primera luz blanca que vea el jugador será la llamita.

## 2. Sistema de coordenadas

- Metros. X = este, Z = sur (−Z = norte, arriba en el mapa), Y = arriba. El origen (0, 0) es la esquina superior izquierda del mapa.
- El suelo está a Y = 0 salvo donde se indica otra cosa. Puedes desplazar el nivel entero en la escena, pero conserva las posiciones relativas.
- Todo lo que no es zona transitable es **bosque cerrado**: troncos con colisión y, detrás, límites invisibles para que no haya huecos por donde salir. Más allá del límite, más árboles como fondo, para que nunca se vea el vacío.

## 3. Zonas

| Zona | Geometría | Función | Intensidad |
|---|---|---|---|
| **Z0 Campamento caído** | Claro irregular de unos 9,5 m de radio con centro en (12, 37) | Despertar y equiparse; zona segura | baja |
| **Z1 Sendero de los estandartes** | Camino de 4,5 m de ancho: (17, 32,5) → (21,5, 24,5) → (19,5, 17) → (23, 10,5) → (29, 8) → (35,5, 8). Unos 37 m | Ambiente, guía, presagio | baja → media |
| **Z2 Claro del primer hueso** | Claro circular de 7 m de radio con centro en (42, 8) | Combate 1 | media |
| **Z3 Hondonada de las luciérnagas** | Camino de 5 m: (47, 11,5) → (53, 18) → (51,5, 25) → (55, 30,5) → (61, 33,5) → (67,5, 30,5) → (72, 27) → (76,5, 26). Unos 47 m. Desvío de 2,8 m de ancho: (52, 22) → (48,5, 24) → (45,8, 25,4) | Respiro y recompensa opcional | baja |
| **Z4 Ruinas del vado** | Polígono (75,5, 22), (77, 16), (82, 14), (89, 14), (92,5, 17,5), (92,5, 26), (89,5, 30), (80, 30,5), (75,5, 28,5). Suelo de losas a Y +0,5, con rampa desde x ≈ 72 | Cinemática y combate 2 | alta |
| **Arroyo** | Cauce de 2,6 m de ancho a Y −1: (64, −1) → (61, 10) → (58,5, 19) → (57, 25) → (55, 30,8) → (52,5, 38) → (51, 44) → (49,5, 51). No se puede cruzar salvo por el puente | | |
| **Puente** | Centro en (55,1, 30,5); 5,2 × 2,6 m; alineado con el tramo (55, 30,5) → (61, 33,5). El camino baja suavemente hasta él y vuelve a subir | | |
| **Salida norte** | Desde el arco roto de Z4 (pilares en (83,6, 14,6) y (87,6, 14,6)) hacia el norte. Hay un derrumbe en torno a (86, 10,5) que bloquea el paso | Continuará | |

## 4. Recorrido beat a beat

### ① Despertar, en (11, 40)
- Fundido desde negro de 2 s, con sonido de grillos, viento y crepitar de brasas.
- **Cámara de despertar:** empieza más cerca y más alta, centrada en la hoguera (12, 37), y se coloca en el encuadre normal de juego en unos 3 s con *ease-in-out*.
- El caballero está tumbado bocabajo, en el último fotograma de `caer`, orientado hacia ②. Se levanta con el primer input de movimiento o a los 4 s. De momento, como sustituto, reproduce `caer` al revés a 0,8×; más adelante haremos un clip `levantarse`. El control está bloqueado hasta que termina de levantarse.
- **Empieza sin armas.** Oculta las mallas de la espada y el escudo (busca sus nodos en el `.glb`; deberían colgar de `mano_R` y `mano_L`). Mientras va desarmado, `atacar` y `bloquear` no hacen nada, ni siquiera animación.
- El HUD de vida y maná se ve desde el principio. El de esperanza está oculto.
- Cuando se levanta aparece un aviso: «{mover} Moverse». Desaparece a los 4 s o cuando el jugador se ha movido 2 m.

### ② Cuerpo con espada y escudo, en (14,5, 37,5)
- Es uno de los **8 cuerpos** del campamento. Los otros 7 son decorado:

  | Cuerpo | Posición | Giro Y |
  |---|---|---|
  | 1 | (7, 35) | 30° |
  | 2 | (9, 31,5) | −60° |
  | 3 | (13, 43,5) | 80° |
  | 4 | (6,5, 41) | −20° |
  | 5 | (17,5, 41,5) | 45° |
  | 6 | (16,5, 32) | −100° |
  | 7 | (4,5, 37,5) | 10° |

- Los cuerpos son el mismo modelo del caballero en la pose final de `caer`, con los materiales oscurecidos y desaturados. Las armas de los 7 cuerpos de decorado están rotas (espadas partidas, escudos astillados) y no brillan, para que no se confundan con el cuerpo bueno.
- El cuerpo con armas tiene la espada y el escudo en el suelo a su lado. Lo ilumina un **haz de luna** (SpotLight frío y estrecho desde arriba) y la espada tiene un **destello periódico** (pulso emisivo cada 2,5 s). Esto crea un lenguaje visual que se repetirá en todo el juego: **lo que brilla se puede usar.**
- A 1,8 m o menos, mirando hacia él, aparece flotando «{interactuar} Recoger».
- Al interactuar se bloquea el control 1,2 s. El caballero se gira hacia el cuerpo; las armas del suelo desaparecen y aparecen en sus manos con un destello y un sonido metálico. Después, una pose breve de `defender` (0,4 s) para que se vea el escudo. Aviso: «Espada y escudo equipados».
- **Decorado del campamento:**
  - 3 tiendas rasgadas en (6, 31), (5,5, 44) y (18,5, 44,5);
  - 3 troncos para sentarse alrededor de la hoguera;
  - un armero roto en (19, 37,5);
  - un **estandarte caído**, rojo con la estrella dorada del escudo, tendido de (17,4, 31,6) a (19,4, 28,4). Apunta a la salida: es una línea guía.
- **Hoguera** en (12, 37): solo brasas, humo fino y una OmniLight naranja de poca energía que parpadea. Es la única luz cálida de la zona.

### ③ Salida del campamento
- Hay un trigger perpendicular al camino en (18,2, 30,4), de unos 6 m de largo.
- Si el jugador lo cruza desarmado, se detiene, aparece el aviso «No puedo seguir desarmado.» y retrocede 1 m suavemente. No pongas un muro invisible que se note. Una vez armado, el trigger se desactiva.

### ④ Caballero sentado, en (23,4, 20,8)
- Un caballero muerto, sentado contra un árbol en (24,5, 20,5), con un farol todavía encendido en (23,4, 21,9): luz cálida pequeña con un parpadeo suave.
- No es interactivo. Cuenta sin palabras que alguien intentó huir por aquí.

### ⑤ Carro volcado, en (19,4, 13,8), girado 30°
- Con cajas caídas. Invade la mitad oeste del camino, que se estrecha a unos 2,5 m y obliga a un pequeño zigzag. Sirve para romper la línea recta y variar el ritmo.

### ⑥ Presagio: un esqueleto cruza a lo lejos
- Trigger de un solo uso, de (17,6, 15) a (22,4, 17).
- Al cruzarlo, una silueta de esqueleto pasa entre los árboles, delante del jugador: de (16, 5,5) a (22,5, 3,2) y a (29,5, 1,5), en unos 6 s. No se fija en el jugador, no tiene colisión con él y desaparece al final, con un ruido de huesos lejano en audio 3D.
- Comprueba que se ve en el encuadre (tercio superior de la pantalla). Si no se ve, ajusta la ruta manteniendo la idea: se le ve lejos, entre los troncos.
- El objetivo es presentar al enemigo antes de la pelea y crear expectación.

### ⑦ Pergamino y CP1
- **Paso estrecho** entre dos rocas grandes: (34,5, 4,9) y (34,5, 11,1), de unos 1,6 m de radio. Queda un paso de unos 2,8 m.
- El **pergamino** está en (32,2, 9,4), sobre una piedra plana justo antes del paso. Tiene el mismo destello que las armas, y lo ilumina un farol sobre un poste en (31,3, 10,5).
- Al acercarse aparece «{interactuar} Leer». Leerlo abre un **panel de pergamino** y pausa el juego. El panel contiene:
  - una línea de ambiente en cursiva (**PROVISIONAL**, la reescribiré yo): «Se alzan de sus propios huesos. No les des tiempo.»;
  - la instrucción: «Pulsa {atacar} para atacar.»;
  - abajo, «{confirmar} Cerrar».
- Leerlo es **opcional**. Como red de seguridad: si el jugador entra en combate sin haberlo leído y pasa 6 s sin atacar con el esqueleto activo, aparece el aviso «{atacar} Atacar» durante 4 s.
- **CP1** en (30,3, 8): checkpoint invisible que se activa al pasar.

### ⑧ Umbral del claro
- Trigger de un solo uso en la línea x = 37, de z = 2,6 a z = 13,4.
- Al cruzarlo, el esqueleto **se alza** de un montón de huesos en (45, 8,5). Como sustituto: sale del suelo en 1,5 s, con ruido de huesos, y se le encienden los ojos. El combate empieza cuando está de pie del todo.
- Mientras dura el combate de Z2, la cámara abre el encuadre un 15 % (zoom out) y después vuelve al normal.
- No se cierra la salida. El esqueleto tiene una correa (*leash*): no sale del claro (radio 7 m + 2 m). Si el jugador se va, vuelve a su sitio y recupera la vida.
- Un haz de luna ilumina el centro del claro, como un foco de escenario.

### ⑨ Combate 1: esqueleto básico
- Máquina de estados: `alzarse` → `acechar` (camina hacia el jugador) → `preparar_ataque` (telegrafiado) → `atacar` → `recuperacion` → vuelta a `acechar`. Además, `recibir_dano` (tambaleo corto) y `morir`.
- **El telegrafiado debe leerse bien:** sube el brazo, los ojos brillan más y suena un aviso.
- Al morir se desmorona en huesos (sustituto: se desmonta o se encoge y desvanece) y deja una **llamita de esperanza**: una llama blanca pequeña a 0,8 m de altura, que flota con un vaivén suave y da una luz blanca tenue. Con el jugador a menos de 2,5 m, vuela hacia él; se recoge a 0,6 m.
- **Primera llamita que recoge:**
  - El **contador de esperanza** aparece arriba a la derecha, simétrico al HUD de vida y maná de la izquierda: mismo margen al borde, misma altura y escala, misma tipografía. Lleva un icono de llama y el número. Entra con *fade* y un desplazamiento de 0,4 s. El número pasa de 0 a 1 con un pulso (escala de 1,3 a 1,0).
  - Aparece el mensaje **«Recoge esperanza para un mundo mejor»**, centrado en el tercio superior, con tipografía serif si la hay. Entra en 0,6 s, se queda 3,5 s y sale en 0,8 s. No pausa el juego y solo sale la primera vez.
  - Respuesta: un tintineo suave, un destello breve de luz blanca sobre el caballero (OmniLight durante 0,5 s) y una vibración ligera del mando.
- Las siguientes llamitas suman 1 con el pulso, sin mensaje.
- La esperanza se guarda en estado global (autoload), con la señal `esperanza_cambiada(total: int)`. Al morir se conserva. Es una decisión provisional que revisaremos.

### ⑩ Desvío opcional: árbol hueco
- Un árbol hueco gigante en (44, 26,3) con una **llamita extra** en (46, 25,4).
- La entrada del desvío está medio tapada por arbustos en (50,4, 22,4), (49,6, 25,4) y (51,4, 24,6), pero el brillo blanco de la llamita se ve desde el camino principal: la luz funciona como invitación.
- Está después de Z2 a propósito, para que el contador ya exista cuando se encuentre. Aquí hay más luciérnagas.

### ⑪ Puente y llamada del siguiente combate
- El puente está en (55,1, 30,5). Lleva un emisor de sonido de agua.
- **A partir de aquí** empiezan a oírse, débiles, choques metálicos que vienen de Z4. Pon un emisor 3D en la pelea, en torno a (88, 21), con distancia máxima grande, para que el volumen suba según se acerca el jugador. El sonido guía hacia el siguiente evento.
- Niebla baja alrededor del arroyo (FogVolume) y luciérnagas. Un búho ulula de vez en cuando en (59,6, 21,2).
- **Señuelo cálido:** una antorcha clavada en el suelo a la entrada de Z4, en (74,2, 23,4), y el brasero de las ruinas en (88,2, 26,6). Se ven desde el final de Z3 y contrastan con el frío del bosque.

### ⑫ Trigger de la cinemática y CP2
- Trigger en la línea x = 77,5, de z = 22,8 a z = 29,6. **CP2** en (76, 26).
- Solo la primera vez:
  - se bloquea el control y el caballero camina solo hasta unos (78,5, 25,8), donde se para en reposo;
  - entran unas **barras de cine** (*letterbox*) en 0,4 s;
  - la cámara mueve su objetivo al encuadre de la pelea (rectángulo de (80,4, 15,6) a (90, 23,2), centro en torno a (85,2, 19,4)) en 1,2 s con *ease-in-out*. Mantiene el ángulo isométrico: es un desplazamiento con un ligero zoom in, no una cámara libre.

### ⑬ Secuencia guionizada: el aliado contra dos esqueletos con escudo
- **Actores:**
  - Aliado (NPC) en (85, 21), mirando al este (+X). Es el mismo modelo que el jugador, con la capa y el penacho azul noche (por ejemplo `#2E4A7A`) mediante un override de material en Godot. El `.glb` no se toca.
  - Esqueleto con escudo **A** en (87,2, 21), mirando al aliado.
  - Esqueleto con escudo **B** en (82, 17,4), rondando a su espalda.
- **Guion** (tiempos orientativos; ajústalos jugando y déjalos todos en una tabla o en variables exportadas):

  | t (s) | Qué pasa |
  |---|---|
  | 0,0 | El aliado está en guardia (`defender`). A golpea el escudo: bloqueo normal, con chispa y *clang*, y el aliado retrocede 0,2 m. B empieza a rodearlo despacio, de (82, 17,4) a (83,5, 20,4). |
  | 1,6 | A prepara un segundo golpe, con un telegrafiado largo y muy visible. |
  | 2,2 | **Parry.** El aliado bloquea justo a tiempo: destello grande, sonido agudo, la cámara tiembla un poco y hay 0,25 s de cámara lenta (`time_scale` a 0,3). A queda aturdido y se tambalea. |
  | 2,8 | El aliado contraataca con `ataque1` (la estocada) y A se desmorona en huesos. |
  | 3,4 | El aliado sigue en la recuperación del ataque, de espaldas a B y abierto. B, ya detrás de él, golpea. |
  | 3,7 | El aliado recibe el golpe (`recibir_dano`) y cae (`caer`). Ha muerto. |
  | 4,8 | B se gira despacio hacia el jugador y lo mira 0,6 s. La cámara vuelve al jugador en 1,0 s y salen las barras de cine. |
  | 6,0 | B echa a andar despacio hacia el jugador → ⑭. |

- La muerte del aliado tiene su propia lección, que no necesita texto: **después de atacar quedas vendido, y con varios enemigos no puedes bajar la guardia.**
- Durante la secuencia, A y B están en modo guionizado, sin IA. B pasa a IA después de ⑭.
- Hazlo con un secuenciador por script (awaits sobre temporizadores y señales) o con un AnimationPlayer con pistas de método, lo que sea más fácil de ajustar.

### ⑭ Escena congelada y combate 2
- Cuando la cámara ya está con el jugador y B ha dado uno o dos pasos, **se congela la escena**: `get_tree().paused = true`, con la UI en `PROCESS_MODE_ALWAYS`. Opcional: desaturar el mundo un 50 % con un shader de pantalla.
- A los 0,3 s aparece en el centro un panel de tutorial con:
  - «Pulsa {bloquear} para protegerte.»
  - «Pulsa {atacar} para contraatacar.»
  - abajo, «{confirmar} Continuar».
- El botón de continuar solo se acepta a partir de 0,8 s, para que no se cierre sin querer.
- Al cerrarlo vuelve el control. Durante los primeros 3 s, B se acerca al 60 % de su velocidad, para dar margen.
- **El escudo de B bloquea los ataques frontales.** El encuentro está pensado para que la forma fiable de ganar sea la que se acaba de enseñar: bloquear y contraatacar. El parry queda como premio para quien lo clave, igual que hizo el aliado.
- Cuando B muere: suelta una llamita, se apaga el emisor de choques (si no se apagó ya con la muerte del aliado) y hay 2–3 s de silencio antes de que vuelva el ambiente. Sin mensajes: deja que el momento respire.

### ⑮ Fin de estas secciones
- La salida es por el arco roto del norte de Z4. Hay un trigger en la línea z = 12,4, de x = 83,8 a x = 88,2, justo antes del derrumbe.
- Al cruzarlo aparece el aviso «Continuará…». El derrumbe bloquea el paso: lo abriremos cuando diseñemos la siguiente parte.

## 5. Sistemas a implementar

1. **Iconos de botón (autoload `IconosEntrada`):**
   - Acciones: `mover`, `atacar`, `bloquear`, `interactuar` y `confirmar`. Si el InputMap ya tiene acciones equivalentes, úsalas y no renombres lo que funciona.
   - Si falta algún botón, usa estos por defecto en mando de Xbox: `atacar` = X, `bloquear` = LB (mantenido), `interactuar` = Y, `confirmar` = A. Comprueba que no chocan con saltar o rodar.
   - Familias de dispositivo: `XBOX`, `PLAYSTATION` y `TECLADO`. De momento se fuerza `XBOX`. Deja preparadas `familia_actual` y la señal `familia_cambiada`, para que más adelante se detecte sola según el último dispositivo usado.
   - Los textos llevan marcas como `{atacar}`. La función `formatear(texto: String) -> String` las sustituye por BBCode `[img]` para RichTextLabel. Todos los textos del tutorial pasan por ella.
   - Genera por script iconos SVG sencillos y neutros en `juego/ui/iconos/xbox/`: círculo con letra para A, B, X e Y; rectángulo redondeado para LB y RB; un stick para `mover`. Sin logotipos oficiales. Más adelante se pueden cambiar por el pack «Input Prompts» de Kenney (CC0). Deja las tablas de PlayStation y teclado con las correspondencias rellenas, aunque todavía sin iconos.
2. **Textos:** todos en un único archivo (por ejemplo `juego/datos/textos.csv`, compatible con las traducciones de Godot), con clave. Ningún texto escrito a mano dentro de las escenas. Están en el apartado 8.
3. **Interacción:** un componente `Interactuable` (Area3D) con `texto_accion`, radio de 1,8 m y la señal `interactuado`. El jugador elige el más cercano que tenga delante. Hay un único aviso en pantalla a la vez, flotando sobre el objeto.
4. **Equipo:** el jugador tiene `armado: bool` y la señal `equipo_cambiado`. Muestra u oculta las mallas de la espada y el escudo, y bloquea `atacar` y `bloquear` mientras va desarmado.
5. **Mensajes de interfaz** (CanvasLayer en `PROCESS_MODE_ALWAYS`):
   - `mostrar_aviso(texto, segundos)`: abajo en el centro, no bloquea;
   - `mostrar_mensaje_narrativo(texto)`: centrado en el tercio superior, con *fade*, no bloquea;
   - `mostrar_panel(texto, estilo)`: modal; pausa el árbol y espera `confirmar`. Estilos: `"pergamino"` y `"tutorial"`.
6. **Esperanza:**
   - escena `LlamaEsperanza` (Area3D, malla o billboard, OmniLight y partículas);
   - autoload de estado (`EstadoJuego`) con `esperanza: int`, `sumar_esperanza(n)` y la señal;
   - HUD `ContadorEsperanza` arriba a la derecha, oculto hasta la primera llamita.
7. **Combate:**
   - Hitbox y hurtbox con Area3D, y un método común `recibir_dano(cantidad: int, origen: Node3D)` que implementan jugador y enemigos.
   - **Bloqueo:** mientras se mantiene `bloquear`, pose `defender`. Para el 100 % del daño en un arco frontal de 120°; por detrás no protege.
   - **Parry:** si el golpe llega en los primeros 0,20 s desde que se pulsó `bloquear`. El atacante queda aturdido. Respuesta: chispa grande, sonido, *hitstop*, cámara lenta breve y vibración.
   - **Contraataque:** si el jugador ataca mientras el enemigo está abierto (después de un bloqueo normal o de un parry), el golpe hace ×3 de daño.
   - **Sin abusos:** la ventana de parry solo cuenta al pulsar, no al mantener, y hay un enfriamiento antes de poder volver a abrirla.
   - **Sensación de golpe:** *hitstop* en cada impacto del jugador, destello blanco del enemigo durante 0,1 s y un pequeño empujón.
   - **Muerte del jugador:** `caer`, fundido a negro de 1 s y reaparición en el último checkpoint.
8. **Enemigos:**
   - `Esqueleto` (CharacterBody3D con máquina de estados basada en un enum) y `EsqueletoEscudo`, que lo extiende.
   - Hasta que tengan arte, modelo sustituto con primitivas: cuerpo en cápsula, calavera grande en esfera (proporción cabezona, como el caballero), ojos emisivos y, en la variante con escudo, una caja como escudo. Colores de hueso y metal viejo, coherentes con `docs/biblia_arte.md`.
   - `EsqueletoEscudo`: en guardia bloquea los golpes frontales (chispa, *clang*, el jugador rebota 0,3 s, sin daño). Solo abre la guardia al atacar, durante la recuperación o aturdido. Gira hacia el jugador con velocidad limitada: flanquearlo es posible pero difícil, y no estropea la lección.
9. **Secuencia de las ruinas:** un secuenciador como el descrito en ⑬. Los actores se controlan por script mientras dura.
10. **Checkpoints y muerte:**
    - CP1 y CP2 son áreas invisibles. `EstadoJuego` guarda el último checkpoint y los indicadores `armado` y `cinematica_ruinas_vista`.
    - Al morir: reaparición en el checkpoint y reinicio de los enemigos **vivos** de la zona actual. Los muertos siguen muertos. Las llamitas recogidas se conservan; las que no se recogieron siguen donde cayeron.
    - Si muere en Z4 después de la cinemática: reaparece en CP2, sin cinemática ni escena congelada. B espera en (83,5, 20,4) y se activa cuando el jugador se acerca a menos de 6 m.
11. **Cámara:** reutiliza la cámara isométrica actual y añádele `enfocar(punto, duracion)`, `volver_al_jugador(duracion)` y `ajustar_zoom(factor, duracion)`. Encuadres especiales: cámara de despertar (①), combate de Z2 (⑧) y cinemática (⑫).
12. **Atmósfera** (fase 6):
    - **WorldEnvironment:** noche, luz ambiental azul profunda y baja, niebla volumétrica tenue (requiere Forward+), *tonemapping* filmic o ACES, *glow* suave para que brillen llamas y brasas, una viñeta ligera y desenfoque de profundidad lejano moderado (efecto maqueta, como Tunic).
    - **Luna:** DirectionalLight3D fría y de poca energía, desde el noroeste, con sombras.
    - **Haces de luna:** SpotLight3D estrechos desde arriba, que se vean en la niebla volumétrica, en (14,5, 37,5) con 2,2 m de radio, en (42, 8) con 4 m, en (53, 18,5) con 2,5 m y en (63,5, 32,5) con 2,5 m.
    - **Luces cálidas:** brasas de la hoguera, los dos faroles, la antorcha y el brasero (el más fuerte), todas con parpadeo por ruido.
    - **Partículas:** brasas y humo en la hoguera; luciérnagas en (21, 20), (26, 9), (55,5, 27,5), (47,5, 24,5) y (64, 33); niebla baja con FogVolume en el arroyo.
    - **Vegetación:** árboles low-poly (tronco más copa de conos apilados o icosfera facetada) en 2 o 3 variantes, con escala y giro aleatorios. Los del fondo con MultiMeshInstance3D, por rendimiento, y colisión real solo en los del borde de lo transitable.
    - **Audio:** nodos AudioStreamPlayer3D con nombre y sin sonido asignado, más un archivo `docs/niveles/tutorial_01_audio.md` con la lista de sonidos que hacen falta: grillos, viento en las hojas, brasas, búho, arroyo, huesos, choque metálico, parry, tintineo de esperanza y pasos en tierra, madera y piedra. Todos CC0. **No descargues nada sin preguntarme.**

## 6. Fases y cuándo están hechas

| Fase | Contenido | Hecha cuando… |
|---|---|---|
| **F1 Greybox** | Terreno con las zonas transitables, caminos, cauce y puente, meseta de Z4 con rampa, límites del bosque con colisión (troncos como cilindros y paredes invisibles detrás), rocas, pilares y objetos como cajas, y un `Marker3D` por beat (`B01`…`B15`) más CP1, CP2 y el punto de inicio | Recorro de ① a ⑮ en 2–3 minutos sin atascarme ni escaparme; el encuadre funciona en todos los puntos y no se ve vacío detrás de los límites |
| **F2 Interacción, equipo, iconos y mensajes** | Beats ① ② ③ ⑦, los tres tipos de mensaje, iconos de botón y textos centralizados | Empiezo tumbado, me levanto, no puedo atacar, recojo las armas y aparecen en el caballero, no puedo salir desarmado y leo el pergamino con el icono de la X |
| **F3 Combate 1 y esperanza** | Esqueleto básico sustituto con su máquina de estados, beats ⑥ ⑧ ⑨ ⑩, llamitas, contador y mensaje, encuadre de combate de Z2 | Mato al esqueleto, recojo la llamita, aparece el contador simétrico a vida y maná y sale el mensaje una sola vez; la llamita del desvío suma 2 |
| **F4 Bloqueo, parry y la secuencia** | Bloqueo, parry y contraataque, `EsqueletoEscudo`, beats ⑪ ⑫ ⑬ ⑭ ⑮ | La cinemática se entiende sin texto, el congelado espera mi botón y gano a B bloqueando y contraatacando |
| **F5 Checkpoints y muerte** | Apartado 5.10 | Muero en Z2 y en Z4 y reaparezco donde toca, sin repetir la cinemática |
| **F6 Atmósfera y decorado** | Apartado 5.12, objetos del campamento, cuerpos, NPC con la capa azul | El nivel se lee de noche sin forzar la vista, y las luces cálidas y blancas guían hacia cada objetivo |

**No en esta tarea** (irá en una sesión aparte): el arte definitivo del esqueleto con los scripts de Blender. Iría en `arte/personajes/esqueleto/`, siguiendo `docs/biblia_arte.md`, con menos de 2.000 triángulos y estos clips: alzarse, reposo, caminar, preparar y atacar, bloquear, aturdido, recibir daño y desmoronarse. También el clip `levantarse` del caballero.

## 7. Valores de ajuste iniciales

Ponlos en un Resource (`ajustes_combate.tres`) o en variables exportadas, para poder cambiarlos desde el inspector.

| Parámetro | Valor inicial |
|---|---|
| Radio de interacción | 1,8 m |
| Ventana de parry | 0,20 s desde que se pulsa bloquear |
| Enfriamiento entre intentos de parry | 0,35 s |
| Apertura del enemigo tras un bloqueo normal | 0,8 s |
| Aturdimiento tras un parry | 1,5 s |
| Multiplicador del contraataque | ×3 |
| *Hitstop* en golpe normal / en parry | 0,06 s / 0,08 s, más cámara lenta a 0,3× durante 0,25 s |
| Daño del jugador | 1 por golpe |
| Esqueleto básico: vida | 3 |
| Esqueleto básico: velocidad | 1,6 m/s (más o menos la mitad del caminar del jugador; ajústalo a su velocidad real) |
| Esqueleto básico: preparación / golpe activo / recuperación | 0,8 s / 0,15 s / 1,0 s |
| Esqueleto básico: daño y alcance | 15 % de la vida del jugador; 1,3 m |
| Esqueleto con escudo: vida | 3 (un contraataque lo mata) |
| Esqueleto con escudo: preparación y cadencia | 0,7 s; ataca cada 2–3 s |
| Esqueleto con escudo: giro máximo | 180°/s |
| Esqueleto con escudo: daño | 20 % de la vida del jugador |
| Llamita: imán / recogida / altura | 2,5 m / 0,6 m / 0,8 m |
| Correa del esqueleto de Z2 | radio del claro + 2 m |

## 8. Textos exactos

| Clave | Texto |
|---|---|
| `tut_mover` | {mover} Moverse |
| `tut_recoger` | {interactuar} Recoger |
| `tut_equipado` | Espada y escudo equipados |
| `tut_desarmado` | No puedo seguir desarmado. |
| `tut_leer` | {interactuar} Leer |
| `perg_01_ambiente` | Se alzan de sus propios huesos. No les des tiempo. *(PROVISIONAL)* |
| `perg_01` | Pulsa {atacar} para atacar. |
| `tut_atacar_recordatorio` | {atacar} Atacar |
| `esperanza_01` | Recoge esperanza para un mundo mejor |
| `tut_bloqueo` | Pulsa {bloquear} para protegerte.⏎Pulsa {atacar} para contraatacar. |
| `ui_cerrar` | {confirmar} Cerrar |
| `ui_continuar` | {confirmar} Continuar |
| `fin_seccion` | Continuará… |

(⏎ = salto de línea.)

## 9. Qué no hacer

- Nada de sangre ni gore.
- No añadas mecánicas que no estén aquí (aguante, inventario, menús…) sin preguntarme.
- No edites los `.glb`. Las variantes (cuerpos, aliado) se hacen con overrides de material en Godot.
- No descargues recursos sin preguntarme.
- No cambies la cámara isométrica base ni el control del caballero más allá de lo necesario. Si tienes que tocarlos, explícame por qué antes.
