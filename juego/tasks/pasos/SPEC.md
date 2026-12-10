# Pasos sincronizados con los pies

- **Tarea:** `pasos`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-10 · **Última revisión:** 2026-12-10

## Petición original

> Sonido de pasos desincronizado. Al andar, correr o sprintar, el sonido de los pasos lleva una frecuencia que no
> corresponde con el movimiento de los pies. Hay que ajustarlo.

## Resumen

Los pasos del caballero dejan de sonar por distancia recorrida y pasan a sonar **cuando un pie apoya en la
animación**: el `Animador` emite una señal `pisada` al cruzar las fases de apoyo del ciclo de marcha, y un componente
del jugador hace sonar el paso del suelo que pisa. Se añaden pasos a la demo (hoy solo hay en el tutorial) y un golpe
de aterrizaje al caer de un salto o de una caída. Solo el caballero.

## Diagnóstico (por qué se desincroniza hoy)

`juego/scripts/escenario/pasos_tutorial.gd` (`PasosTutorial`, creado por `AtmosferaTutorial`) suena un paso cada
`ZANCADA = 0,62 m` recorridos, sea cual sea la marcha. La animación (`Animador.actualizar`) usa otra zancada por
ciclo de dos pasos: `zancada = lerp(1,0, 2,0, min(marcha,1)) + 0,4·max(marcha−1, 0)` m, es decir:

| Marcha | m por pisada en la animación | Pasos que suenan / pisadas que se ven |
|---|---|---|
| caminar | 0,5 | 0,8× (más lento que los pies) |
| correr | 1,0 | 1,6× (demasiado rápido) |
| esprintar | 1,2 | ≈ 1,9× |

Además:
- **No hay fase:** aunque la frecuencia cuadrara, el sonido cae en cualquier punto del ciclo.
- El ritmo de la animación está acotado (`clamp(v / zancada, 0,8, 2,8)` ciclos/s): a muy poca velocidad los pies no
  frenan, pero el contador de metros sí.
- Con fijado (marcha atrás 0,8 m por ciclo, chassé 0,7 m) la diferencia es aún mayor.
- La voltereta, la estocada en carrera y los empujones cuentan como distancia recorrida por el suelo: suenan pasos
  sin que se vea ninguno.
- En la demo no hay pasos.

## Experiencia de juego buscada

Cada pisada que se ve, se oye en el mismo fotograma, tanto al andar como al correr o esprintar, con guardia, de lado
o hacia atrás con fijado, o a cualquier velocidad intermedia del stick. El ritmo de los pasos
transmite la marcha: pausado al andar, más seguido al correr y apremiante al esprintar. Al caer de un salto o de un
escalón alto suena un golpe sordo según el suelo, más fuerte cuanto más larga la caída: da peso al caballero.
Durante la voltereta, los ataques, el daño y demás acciones, ningún paso.

## Alcance

- **Incluye:**
  - Señal `pisada` en el `Animador` a partir de la fase real del ciclo de marcha.
  - Componente del jugador que convierte cada pisada en el sonido del suelo (sustituye a `PasosTutorial`).
  - `suelo_en()` en cada nivel: el tutorial (ya existe en `MapaTutorial`) y la demo (nuevo).
  - Sonido de aterrizaje según el suelo (3 eventos nuevos, provisionales sintetizados).
  - Actualizar el guion `tutorial_atmosfera` y añadir la prueba de sincronía.
- **No incluye:**
  - Pasos de otros personajes (esqueletos, aldeanos, corte): tarea futura. La señal `pisada` del `Animador` sirve
    para ellos, pero **no se conecta** a nadie más que al caballero.
  - Pasos dentro de los clips de acción (marcar fotogramas de apoyo en voltereta, ataques, etc.): descartado.
  - Cambios en los clips de Blender ni en `animaciones_v3.py`.
  - WAV reales (siguen los provisionales hasta que se pongan los de Sonniss; ver `juego/audio/LEEME.md`).

## Diseño

### 1. Fases de apoyo (medidas en `arte/personajes/caballero/animaciones_v3.py`)

Todos los clips de marcha se estiran a 1 s (`Animador._clip(nombre, 1.0, true)`) y van sincronizados (`sync`), así
que comparten una **fase normalizada 0..1**. En ella:

| Clips | Apoyos (fase) | Por qué |
|---|---|---|
| `caminar`, `correr`, `esprintar` y sus `*_libre`, `caminar_atras` | **0** y **0,5** | Pose `a` (piernas abiertas al máximo y raíz abajo) en el fotograma 1 y pose `b` a mitad de ciclo (fotograma 13/24, 9/16 y 7/12) |
| `paso_der`, `paso_izq` (chassé) | **1/6** y **2/3** (fuertes: la pierna de delante se planta, pose `abre`); **0** y **0,5** (suaves, −4 dB: la otra se junta, pose `junto`) | Claves en los fotogramas 1, 5, 9 y 13, 17, 21 de 24 |

Con fijado, el rombo de direcciones mezcla delante/atrás con los lados: se usan los apoyos de la dirección
dominante (`|dir.x| > |dir.y|` → chassé; si no, delante/atrás). Si en la implementación se ve que las fases reales
difieren de la tabla (p. ej., el contacto visual cae un fotograma después), se ajustan con un desfase
(`DESFASE_PISADA`, en fase) y se anota en `PROGRESO.md`. La prueba de sincronía (CA2) es la que manda.

### 2. Señal `pisada` en el `Animador`

- `signal pisada(fuerte: bool)`. El `Animador` es `RefCounted` y puede tener señales.
- **Fase:** la de verdad del árbol. Decisión de Claude: leer la posición real del clip de marcha en el
  `AnimationTree` si Godot 4.7 la expone (parámetro de solo lectura `current_position` de los
  `AnimationNodeAnimation`, que existe desde 4.3; comprobar la ruta dentro del espacio de mezcla). Si no se puede
  leer de forma fiable, la fase se acumula con el mismo `ritmo · delta` que recibe `ritmo_marcha/scale` y **solo
  mientras el árbol avanza la marcha** (el `Blend2` «andar» no tiene `sync`: con `blend_amount = 0` la marcha no
  avanza, y el acumulador tampoco). En los dos casos la prueba CA2 lo valida contra la pose de las piernas.
- **Cuándo se emite:** al cruzar una fase de apoyo entre el fotograma de física anterior y el actual (cuidado con
  la vuelta 1 → 0 y con cruzar dos apoyos en un mismo `delta`: se emite una sola vez por apoyo cruzado, sin
  duplicados), y solo si se cumple todo esto:
  - `en_suelo` (el que ya recibe `actualizar`);
  - el peso visible de la marcha `smoothstep(_andar) ≥ 0,5` (`UMBRAL_PISADA`, ajustable): girar en el sitio o el
    final de un frenazo no suenan;
  - la capa de acción visible `smoothstep(_mezcla) < 0,5`: durante la voltereta, los ataques, el daño, el salto
    y cualquier otro clip de acción, ningún paso (para `curar`, ver el punto siguiente).
- **Curar y guardia:** la guardia es una capa del torso (las piernas siguen en la marcha) y la capa de brazos
  (`sacar`, `guardar`) tampoco tapa las piernas: con ellas suenan pasos con normalidad. El gesto `curar` va por la
  capa de acción (`Curarse` llama a `anim.poner`): mientras se cura andando al 30 % la animación no da pasos y **no
  suena ninguno**. Es lo coherente (son 17 fotogramas) y se acepta.

### 3. Componente `PasosJugador` (sustituye a `PasosTutorial`)

- Nodo hijo del `Jugador` (`juego/scripts/personajes/pasos_jugador.gd`, `class_name PasosJugador`), creado por el
  jugador como los demás componentes. Se conecta a `anim.pisada`.
- En cada pisada: si el jugador está vivo, pregunta al nivel activo qué se pisa en su posición y reproduce
  `pasos_<suelo>` en esa posición (`Sonidos.reproducir`, que ya varía el tono entre 0,93 y 1,07). Si la pisada es
  suave (junta del chassé), `volumen_db = −4`.
- Lleva `cuantos: Dictionary` (pasos sonados por suelo) y `ultimo: StringName`, como hoy `PasosTutorial`, para las
  pruebas.
- **Nivel activo:** el que está en el grupo `mapa` (el mismo que ya se usa para las zonas, `Personaje.zona_en`).
  Se le pide `suelo_en(p: Vector3) -> StringName`. Si no hay nivel o no implementa `suelo_en`, `&"piedra"`.
- Se borran `pasos_tutorial.gd` y su creación en `AtmosferaTutorial` (y la variable `pasos`).

### 4. Qué se pisa en cada nivel

| Nivel | Dónde | Suelo |
|---|---|---|
| Tutorial (`NivelTutorial.suelo_en` → `MapaTutorial.suelo_en`) | puente / losas de las ruinas / resto | `madera` / `piedra` / `tierra` (como hoy) |
| Demo (`Nivel.suelo_en`, nuevo) | dentro de `ZONAS[&"aldea"]` (suelo cubierto de tierra) | `tierra` |
| Demo | todo lo demás (inicio, ruinas, pilares, arena, sala del trono, pasillos) | `piedra` |

### 5. Aterrizaje

- Al tocar el suelo tras **≥ 0,2 s en el aire** (`T_AIRE_ATERRIZAJE`, ajustable), sea por salto o por caída, suena
  `aterrizaje_<suelo>` en los pies. Volumen: `lerp(−6, 0, clamp((t_aire − 0,2) / 0,6, 0, 1))` dB sobre el volumen
  del evento (más fuerte cuanto más larga la caída).
- Se engancha donde el jugador ya detecta el aterrizaje (`Jugador._aterrizar` o el bloque de `is_on_floor()` que lo
  llama, con `_t_aire`). El componente `PasosJugador` expone `aterrizar(t_aire: float)` y el jugador lo llama
  («llamar hacia abajo»).
- Tras un aterrizaje con sonido, las pisadas callan **0,15 s** (`SILENCIO_TRAS_ATERRIZAR`) para que no se doble el
  golpe con un paso.
- El ataque en caída también lo hace sonar: es el cuerpo que cae, y su mandoble tiene sus propios sonidos.
- Reaparecer o teletransportarse (checkpoint, reinicio) **no** cuenta como aterrizaje: si el jugador ya filtra esos
  casos para la cámara, se reutiliza el mismo filtro; si no, se ignora cualquier aterrizaje en el primer 0,1 s tras
  `Jugador.reaparecio` o tras arrancar la escena.

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Fases de apoyo de frente y atrás | 0 y 0,5 | no (vienen de los clips) | `Animador` (constante) |
| Fases de apoyo del chassé | 0 y 0,5 (suaves), 1/6 y 2/3 (fuertes) | no | `Animador` |
| `DESFASE_PISADA` | 0 (fase) | sí | `Animador` |
| `UMBRAL_PISADA` (peso de la marcha) | 0,5 | sí | `Animador` |
| Volumen de la pisada suave | −4 dB | sí | `PasosJugador` |
| `T_AIRE_ATERRIZAJE` | 0,2 s | sí | `PasosJugador` |
| Volumen del aterrizaje | −6 → 0 dB entre 0,2 y 0,8 s de aire | sí | `PasosJugador` |
| `SILENCIO_TRAS_ATERRIZAR` | 0,15 s | sí | `PasosJugador` |

### Casos límite

- **Pausa / menú de equipo:** el árbol y la física se paran; no hay cruces de fase y no suena nada.
- **Muerte:** sin pasos (comprobación `esta_vivo()`). Caer bocabajo es una acción: tampoco.
- **Bajo guion** (`GuionJugador`: levantarse, andar solo en el tutorial; cinemáticas): si anda con la marcha, suenan
  pasos (es correcto); tenderse y levantarse son acciones: silencio.
- **Equipo:** la coraza y el escudo cambian la velocidad, pero las pisadas siguen a la animación: no hace falta nada.
- **Marcha libre (armas guardadas):** mismas fases, sin cambios.
- **Arrancar desde parado:** la primera pisada sale cuando la marcha pasa del umbral y cruza el siguiente apoyo, sin
  un paso «de regalo». Lo valida Álvaro jugando (CA7).
- **Cámara lenta / `Efectos.poner_escala`:** el árbol y la física van con la misma escala; las pisadas siguen igual.
- **Rampa o borde, con `is_on_floor()` intermitente:** no suena el aterrizaje si el tiempo en el aire es < 0,2 s.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Fuente del ritmo | Fase de la animación (apoyos de los clips) | Distancia con la zancada de cada marcha: la frecuencia cuadraría, pero no la fase | Álvaro |
| Alcance de niveles | Tutorial y demo | Solo tutorial: la demo seguiría muda | Álvaro |
| Durante las acciones | Silencio + aterrizaje nuevo | Marcar apoyos en ~15 clips de acción: mucho trabajo para poca ganancia; solo silencio: se pierde el peso de la caída | Álvaro |
| Personajes | Solo el caballero | Enemigos o todos: más alcance y ruido en la sala del trono; queda la señal lista para el futuro | Álvaro |
| Dónde vive el componente | Nodo hijo del `Jugador` (`PasosJugador`) | Seguir en `AtmosferaTutorial`: no existiría en la demo | Claude |
| Lectura de la fase | Posición real del árbol; si no, acumulador con el mismo ritmo, validado con la pose de las piernas | Pistas de método en los clips al importar: toca el importador y los `.glb` para algo que la fase ya da | Claude |
| Suelos de la demo | Aldea `tierra`, resto `piedra` | Leer el material del bloque bajo los pies: más código y la demo no tiene madera pisable | Claude |
| Sonido de aterrizaje | 3 eventos nuevos `aterrizaje_<suelo>` | Reutilizar `pasos_<suelo>` más alto: sonaría a paso, no a caída | Claude |

## Impacto en lo existente

- `juego/scripts/personajes/animador.gd`: señal `pisada`, fases de apoyo, cruce de fase en `actualizar`.
- `juego/scripts/personajes/pasos_jugador.gd`: **nuevo**.
- `juego/scripts/personajes/jugador.gd`: crea `PasosJugador`, lo conecta y le avisa del aterrizaje.
- `juego/scripts/escenario/pasos_tutorial.gd`: **se borra** (y su `.uid` si existe).
- `juego/scripts/escenario/atmosfera_tutorial.gd`: quita la creación de `PasosTutorial` y la variable `pasos`; su
  comentario de cabecera deja de citar los pasos.
- `juego/scripts/escenario/nivel_tutorial.gd`: `suelo_en(p: Vector3)` que delega en `MapaTutorial.suelo_en`.
- `juego/scripts/escenario/nivel.gd`: `suelo_en(p: Vector3)` nuevo.
- `juego/scripts/nucleo/sonidos.gd`: eventos `aterrizaje_tierra`, `aterrizaje_madera` y `aterrizaje_piedra`, con su
  descripción y su provisional sintetizado.
- `juego/audio/LEEME.md`: las carpetas de los tres eventos nuevos.
- `juego/pruebas/guiones/tutorial_atmosfera.gd`: cuenta los pasos en `PasosJugador` (`jugador.pasos` o como se
  llame), no en `atm.pasos`.
- `juego/pruebas/LEEME.md`, `juego/README.md`, `CLAUDE.md` («Estado actual»): reflejar el cambio.
- Ninguna contradicción con otras specs abiertas: ninguna toca el sonido de los pasos.

## Arte y sonido

- Sin cambios de modelos ni de clips.
- Sonidos nuevos (provisionales en `Sonidos._provisional`, en la línea de los `pasos_*`, pero más graves y largos):
  - `aterrizaje_tierra`: «Caída sobre tierra: golpe sordo y polvo (body fall dirt, landing thud)», −8 dB;
  - `aterrizaje_madera`: «Caída sobre tablas: golpe hueco de madera (landing wood plank, thump)», −7 dB;
  - `aterrizaje_piedra`: «Caída sobre piedra: golpe seco con roce de armadura (landing stone, armor thud)», −7 dB.
  - Volúmenes ajustables tras oírlos.

## Plan de implementación

1. **Fase y señal en el `Animador`.** Fases de apoyo, cálculo de la fase (real o acumulada), cruce y señal `pisada`
   con sus condiciones. Nadie la escucha aún: el juego no cambia.
2. **Prueba de sincronía (CA1–CA3).** Guion nuevo `pasos` en la demo (ver «Pruebas»). Romper la fase a propósito
   (desfase de 0,25) y verla fallar.
3. **`PasosJugador` + `suelo_en` de los dos niveles.** Conectar y borrar `PasosTutorial`. Ajustar
   `tutorial_atmosfera`. El juego ya suena bien en el tutorial y empieza a sonar en la demo.
4. **Aterrizaje.** Eventos nuevos en `Sonidos`, `PasosJugador.aterrizar` y la llamada del jugador.
5. **Docs** y batería completa en verde.

## Criterios de aceptación

- [x] **CA1** — Andando, corriendo y esprintando en línea recta por la demo, el número de pisadas por segundo es el
  de la animación: `2 · ritmo` (± 1 pisada en 3 s) a cada marcha, y no 0,62 m por paso. · *Cómo se comprueba:* guion
  `pasos`.
  *Evidencia:* guion `pasos`, «una pisada por cada apoyo de las piernas» y «cada pisada suena». Se compara con los
  apoyos que se ven en la pierna del modelo, una medida independiente de la fase. Medido: andar 6 pisadas / 6 apoyos
  (2,8 ciclos), trotar 8 / 8 (por distancia habrían sido 12,9), esprintar 8 / 8 (por distancia, 15,0); con las armas
  guardadas, 5 / 6, 8 / 8 y 8 / 7.
- [x] **CA2** — Sincronía: en el fotograma de cada pisada de frente, las piernas del modelo están en pose de apoyo:
  la rotación de balanceo de `pierna_R` (o la separación entre los dos pies a lo largo del frente) es ≥ 80 % de su
  máximo en el ciclo, en las tres marchas, con y sin armas guardadas. · *Cómo se comprueba:* guion `pasos` (lee los
  pivotes del modelo animado).
  *Evidencia:* guion `pasos`, «cada pisada cae con la pierna en apoyo», en las 6 marchas. Con un desfase de 0,25 la
  peor pisada cae al 0–3 % de la apertura máxima y la prueba falla.
- [x] **CA3** — Con un enemigo fijado, de lado (chassé) suenan 4 pisadas por ciclo (2 fuertes y 2 suaves) y hacia
  atrás 2. · *Cómo se comprueba:* guion `pasos`.
  *Evidencia:* guion `pasos`, «de lado, 2 pisadas fuertes y 2 suaves por ciclo» y «hacia atrás, 2 pisadas fuertes por
  ciclo».
- [x] **CA4** — Ningún paso durante la voltereta, un combo de ataques, la estocada en carrera, el salto en el aire
  ni girando en el sitio sin avanzar; ni con el caballero muerto. · *Cómo se comprueba:* guion `pasos` (contador sin
  cambios en esas ventanas).
  *Evidencia:* guion `pasos`, 6 casos «… no suena ningún paso» (estable en 4 tiradas seguidas). Ver «Desviaciones»: lo
  garantiza sobre todo el propio árbol, que congela la marcha bajo una acción.
- [x] **CA5** — Suelos: en la demo suena `pasos_piedra` en las ruinas y la sala del trono y `pasos_tierra` en la
  aldea; en el tutorial, tierra en el camino y madera en el puente. · *Cómo se comprueba:* guion `pasos` (demo),
  `tutorial_atmosfera` actualizado y prueba unitaria de `Nivel.suelo_en`.
  *Evidencia:* guion `pasos` (3 suelos), `tutorial_atmosfera` (tierra ≥ 2 y madera ≥ 3) y `prueba_pasos ·
  suelos_demo`.
- [x] **CA6** — Aterrizaje: saltar al foso o desde un pilar hace sonar `aterrizaje_<suelo>` una vez; un salto en el
  sitio de < 0,2 s en el aire o reaparecer en un checkpoint, no; en los 0,15 s siguientes no suena ninguna pisada.
  · *Cómo se comprueba:* guion `pasos`.
  *Evidencia:* guion `pasos`, en la zona de inicio: salto en llano (1 aterrizaje), caída de 1,2 m (suena), caída de
  0,4 m ≈ 0,14 s (no suena), caer al vacío y reaparecer (no suena) y ninguna pisada en los 0,15 s siguientes.
  El salto al foso y desde un pilar se sustituyen por un salto en llano y por una caída colocada (misma lógica).
- [x] **CA7** — A oído, los pasos caen con los pies al andar, correr y esprintar, con guardia y con fijado, y
  callan mientras se cura; el aterrizaje da peso sin molestar. · *Cómo se comprueba:* lo valida Álvaro jugando.
  *Evidencia:* validado por Álvaro jugando (2026-12-10).
- [x] **CA8** — `pruebas.bat` en verde, sin `ERROR` ni fugas. · *Cómo se comprueba:* batería.
  *Evidencia:* «TODO BIEN: 0 fallos», 33 guiones más las unitarias, el 2026-12-10. Hubo 2 ⚠ por el cierre brusco
  conocido del motor sin ventana (ver `juego/pruebas/LEEME.md`); se repitieron y pasaron.

### Desviaciones al implementar

- `PasosJugador` es un `RefCounted`, como los demás componentes del jugador (`Carrera`, `Curarse`, `Funda`), y no un
  nodo hijo. El jugador lo crea en `_ready` y le llama `actualizar(delta)` y `aterrizar(t_aire)`.
- La fase se lee del árbol (`parameters/marcha/current_position`, o la de `marcha_libre` cuando pesa más), sin el
  acumulador del plan B.
- Al reaparecer, el jugador pone a cero `_t_aire`. Así tocar el suelo al aparecer no es un aterrizaje: ni sonido ni
  sacudida de cámara (antes la cámara sí se sacudía tras caer al vacío).
- CA4: el `Blend2` «mezcla» del árbol no procesa la marcha mientras la acción pesa 1, así que la fase se congela bajo
  una acción y no hay apoyos que cruzar. La condición «capa de acción < 0,5» del `Animador` solo cubre los fundidos de
  entrada y salida (0,07–0,15 s). Por eso quitarla no hace fallar el guion, y se acepta. Por lo mismo, el silencio de
  0,15 s tras aterrizar es redundante con el clip `saltar`, que tapa la marcha al caer; se deja como seguro.

## Pruebas

- **Guion nuevo `juego/pruebas/guiones/pasos.gd`** (demo), con el piloto moviendo el caballero:
  - anda, corre y esprinta 3 s cada uno en recta por la sala del trono o las ruinas: cuenta pisadas (CA1) y, en cada
    pisada, mide la pose de las piernas del modelo (CA2); repetir con las armas guardadas;
  - fija a un esqueleto (ruinas) y se mueve de lado y hacia atrás (CA3);
  - rueda, ataca, hace la estocada en carrera, salta y gira en el sitio con el contador quieto (CA4);
  - pasa por la aldea y la sala del trono comprobando el suelo del último paso (CA5);
  - salta al foso, salta en llano y reaparece (CA6).
  - **Se rompe a propósito:** desfase de 0,25 en las fases (falla CA2); volver a la distancia de 0,62 m (falla CA1);
    quitar la condición de la capa de acción (falla CA4); que la demo devuelva siempre `tierra` (falla CA5); quitar
    el umbral de 0,2 s (falla CA6).
- **Unitaria** (`juego/pruebas/unitarias/`): `Nivel.suelo_en` en un punto de cada zona; si la detección del cruce de
  fase queda en una función pura (recomendado: `Animador.apoyos_cruzados(fase_antes, fase_ahora, apoyos) -> Array`),
  sus casos: cruce simple, vuelta 1 → 0, dos apoyos en un `delta`, sin avance. Romper la vuelta y verla fallar.
- **`tutorial_atmosfera`:** sigue pidiendo ≥ 2 pasos de tierra y ≥ 3 de madera, leyendo el nuevo componente.
- Registrar el guion nuevo en `juego/pruebas/LEEME.md`.

## Riesgos

- **Leer la fase real del árbol:** la ruta del parámetro dentro de un `BlendSpace1D` anidado (y del rombo 2D con
  fijado) puede no ser obvia o no estar expuesta. Plan B: acumulador, validado por CA2.
- **Deriva del acumulador** frente al árbol (si se usa el plan B): por ejemplo, si el árbol reinicia la marcha al
  salir de una acción. CA2 lo cazaría; si pasa, se resincroniza la fase al volver a la marcha.
- **Pruebas frágiles por tiempo:** contar pisadas con margen (± 1) y medir la pose con umbral, no a fotograma exacto.

## Preguntas abiertas

- (Ninguna.)

## Historial

- 2026-12-10 — creada (refinada con Álvaro: sincronía por animación, tutorial y demo, silencio en acciones +
  aterrizaje, solo el caballero).
- 2026-12-10 — aprobada por Álvaro.
- 2026-12-10 — implementada (CA1–CA6 y CA8 con pruebas; falta que Álvaro valide CA7 jugando).
- 2026-12-10 — CA7 validado por Álvaro jugando: todos los criterios cumplidos.
