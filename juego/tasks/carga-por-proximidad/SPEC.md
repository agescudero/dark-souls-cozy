# carga-por-proximidad — Montar cada zona según te acercas, sin cargas ni tirones

- **Tarea:** `carga-por-proximidad`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2027-01-02 · **Última revisión:** 2027-01-02
- **Cuándo toca:** después de `arranque-suelo` (hecha) y antes de `aldea-de-lejos`, que la requiere.

## Petición original

> Esto es importante. Creo que la buena es el 1 [hacer antes `arranque-suelo`]. La aldea será una zona con mucha carga,
> que no tiene sentido que se cargue si no se necesita. Habrá que implementar técnicas de cargado gradual a medida que
> nos acercamos. Si hace falta una tarea expresa para esto, prepárala. Quiero siempre la opción más óptima, aunque
> implique más trabajo. (Álvaro, 2027-01-02)

## Resumen

Al empezar solo se monta la zona donde aparece el caballero. Las demás se montan mientras se juega, repartidas entre
muchos fotogramas, antes de que puedan verse. Vale para las cinco zonas actuales y las que vengan.

## Experiencia de juego buscada

**No se nota nada al andar:** ni pantallas, ni fundidos, ni tirones, ni cosas apareciendo. Solo se nota que «Jugar» y
«Reiniciar» tardan menos, y que eso no empeora al añadir zonas.

## Medida de partida (2027-01-02)

Headless, tres pasadas (variación ≈ 1 %), con el terreno horneado. Guion: `recursos/medir_por_tramo.gd`
(`<godot> --headless --path juego --script <ruta absoluta del guion>`).

| Tramo | 1 | 2 | 3 | 4 | 5 | Total |
|---|---|---|---|---|---|---|
| Montarlo (ms) | 502 | 410 | 108 | 122 | 834 | **1975** |
| Nodos | 2053 | 1881 | 930 | 920 | 2841 | 8625 |
| Enemigos | 3 | 19 | 1 | 0 | 45 | 68 |

Memoria estática con todo montado: 248 MB (sin ventana: no incluye la memoria gráfica).

## Alcance

- **Incluye:** montar por proximidad los cinco tramos; trocear su construcción; pedir antes sus recursos en segundo
  plano; los saltos («Avanzar», reaparecer, «Reiniciar», F9); sus pruebas.
- **No incluye:**
  - **Borrar zonas de memoria** (se quedan montadas; dormirlas sigue como hoy).
  - La maqueta para ver la aldea de lejos (es de `aldea-de-lejos`).
  - Hilos propios (`WorkerThreadPool`): con el terreno horneado no queda cálculo que repartir.
  - Cualquier cambio de aspecto o de jugabilidad.

## Diseño

- **Cuándo se monta.** La distancia se mide del caballero, o de donde mira la cámara (`ActivacionTramos.puntos_de_vista`),
  al rectángulo del tramo **más su margen de bosque** (`mapa().grow(margen())`).
  - Al cargar la escena, detrás de la pantalla de carga: de golpe (un tramo por fotograma, como hoy) los que estén a
    menos de 45 m del **punto de aparición** (inicio, memorial activo o destino de «Avanzar»).
  - Jugando: al bajar de 80 m se encola y se monta a trozos. De uno en uno, el más cercano primero.
  - Tiene que estar entero antes de los 45 m (`ReglasActivacion.DORMIR_TRAMO`: más lejos de eso hoy no se dibuja).
  - Red de seguridad: si a menos de 45 m sigue sin acabar, se termina de golpe y sale un `push_warning`. En un recorrido
    normal no debe pasar nunca.
- **Cómo se trocea** (decisión de Claude). Cada tramo declara su construcción como una lista ordenada de pasos
  (`Tramo.pasos() -> Array[Callable]`); los constructores gordos (decorado, bosque, esparcido, vegetación, atmósfera,
  enemigos) se parten en varios. Cargado de golpe (pruebas), se ejecutan todos seguidos en el mismo orden: **hay un solo
  camino de construcción**. Por fotograma se gastan como mucho 4 ms; ningún paso suelto debe pasar de 8 ms.
- **Mientras está a medias**, el tramo está en el árbol, oculto y con `PROCESS_MODE_DISABLED`: nada se mueve, suena ni
  colisiona. Al terminar se activa como cuando despierta un tramo dormido (visible, y procesa al tic siguiente).
- **Datos de los vecinos.** `muestra()`, `dueno()` y `altura()` ya trabajan con datos (`campo()`), sin el tramo
  montado. Los objetos `Tramo` se crean todos en `_init`, como hoy; lo que se aplaza es su contenido.
- **Recursos.** Antes de encolar un tramo se piden sus `.glb`, texturas y horneado con
  `ResourceLoader.load_threaded_request`. El horneado se lee por tramo, no los cinco de golpe.
- **Señales.** `NivelPorTramos.completado` pasa a significar «listo para jugar» (los tramos iniciales). Cada tramo emite
  `montado` al terminar. Lo que hable con otro tramo (avances, F9, `apagar()` de los guiones) asegura antes que está
  montado (`NivelPorTramos.asegurar(t)`: lo termina de golpe).
- **Por defecto es gradual** en el juego (también con F6 en el editor). El piloto lo carga todo de golpe salvo que el
  guion pida lo contrario (como `Transicion.real`).

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Distancia para empezar a montar | 80 m | sí | `ReglasActivacion` |
| Distancia a la que debe estar entero | 45 m | sí | `ReglasActivacion.DORMIR_TRAMO` |
| Presupuesto por fotograma | 4 ms | sí | `ReglasActivacion` |
| Tope de un paso suelto | 8 ms | sí | se mide, no lo impone el código |

Cuentas: de 80 a 45 m hay 35 m, ≈ 6,6 s corriendo (3,8 × 1,4 = 5,3 m/s). A 4 ms por fotograma y 60 fps caben ≈ 1,6 s de
construcción; el tramo mayor pide 0,83 s.

### Casos límite

- Aparición en (11, 40): el tramo 2 con margen está a 50 m, así que se monta durante el despertar, a trozos.
- Muerte o memorial: el memorial activo está en un tramo ya montado (no se borra nada). Si la escena se carga de nuevo
  con un memorial lejano, manda el punto de aparición.
- «Avanzar»: se monta el destino (y lo que esté a menos de 45 m) detrás de la pantalla de carga, antes de
  `aplicar_avance()`; `camara.arcano`, `camara.combate` y `sello.sala` se aseguran antes de usarlos.
- F9 (depuración): asegura los tramos 3 y 4.
- «Reiniciar» o cerrar a media construcción: sin `ERROR` ni fugas (los nodos creados y aún sin colgar se liberan).
- Pausa y menú de equipo: la construcción se detiene.
- Panorámica y vista libre del mirador (`bloquea_activacion()`): no se activa ningún tramo mientras duran; el mirador
  queda a menos de 45 m de lo que el plano necesita, así que ya está montado.
- Volver atrás: ya está montado.
- Orden de montaje distinto (saltos): ningún tramo puede depender de que otro se haya montado antes. **Ojo:**
  `AtmosferaRuinas` copia el `Environment` y `AtmosferaDescenso` le cambia la luz ambiente: la copia no puede quedarse
  con el valor subido.
- Terreno horneado viejo (solo editor y pruebas): ese tramo se calcula y habrá un tirón, con el aviso de siempre.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Zonas que se dejan atrás | Se quedan montadas | Borrar y rehacer: 248 MB no lo pide y obligaría a guardar enemigos, vasijas, puertas y jefes | Álvaro (2027-01-02) |
| A qué zonas | Las cinco y las nuevas | Solo las nuevas: sin probar hasta la aldea y «Jugar» seguiría en 2 s | Álvaro (2027-01-02) |
| Reparto | Lista de pasos con presupuesto por fotograma | `await` dentro de cada `_ready`: el modo de golpe dejaría de ser síncrono. Montar en un hilo: tocar el árbol desde hilos no es seguro | Claude |
| Orden frente al arranque | Primero `arranque-suelo` | — | Álvaro |

## Impacto en lo existente

- **Regla «un tramo no empieza nada en su `_ready` si va por partes»** (`mundo_continuo`): pasa a valer siempre y por
  tramo. Lo mismo la de no medir el suelo con rayos al montarse.
- `ActivacionTramos` no puede despertar ni dormir un tramo a medias.
- Los grupos `enemigos`, `reiniciables` y demás solo contienen lo montado. Revisar quien cuente sobre todo el nivel.
- `NivelTutorial.TRAMOS` y la barra de carga (`Transicion`, `ReglasCarga`) cuentan los tramos iniciales.
- `aldea-de-lejos` tiene en su rama una copia del borrador de este SPEC: al juntar las ramas, **vale esta**.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/scripts/escenario/nivel_por_tramos.gd` | Cola de montaje, presupuesto, `asegurar()`, señales |
| `reglas_activacion.gd`, `activacion_tramos.gd` | Reglas puras de qué montar y cuándo; no tocar tramos a medias |
| `tramo.gd` y `tramo_{campamento,ruinas,camara,sello,descenso}.gd` | `_ready` → `pasos()`, señal `montado` |
| Constructores que pasen de 8 ms (decorado, bosque, esparcido, vegetación, atmósfera, combates) | Partirse en pasos |
| `horneado.gd` | Leer por tramo, en segundo plano |
| `nivel_tutorial.gd` | `aplicar_avance()`, F9, `TRAMOS` |
| `nucleo/transicion.gd`, `nucleo/reglas_carga.gd` | Solo los tramos iniciales |
| `juego/pruebas/` | Ver «Pruebas» |
| `docs/arquitectura.md` §7 | El punto 4 deja de decir que todo se construye al arrancar |

## Conocimiento

- **Leer para implementar:** `mecanicas/mundo_continuo.md`, `estructura/escenario_tramos.md`, `estructura/pruebas.md`,
  `estructura/nucleo.md`; de `docs/arquitectura.md`, §4 (memoria) y §7; `juego/tasks/arranque-suelo/SPEC.md`, «Diseño».
- **Actualizar o crear al terminar:** `mundo_continuo` (montaje por proximidad; qué debe cumplir un tramo nuevo),
  `escenario_tramos` (`pasos()`, cola, reglas), `nucleo` (`Transicion`), `pruebas`, palabra «proximidad» en los índices.
- **Corregido durante el refinado:** nada.

## Arte y sonido

No aplica.

## Coste de rendimiento

No añade arte: órdenes de dibujo iguales. Coste nuevo: ≤ 4 ms por fotograma mientras se monta un tramo.

- **Objetivo de arranque:** montaje detrás de la pantalla de «Jugar» **≤ 0,7 s** (hoy 1,98 s). Estimación.
- **Mientras se monta:** ningún fotograma pasa de 33 ms y el p99 sigue < 16,7 ms (con ventana, comparado con el mismo
  recorrido sin montar). Si no se llega, se enseña el desglose a Álvaro antes de dar la tarea por terminada.
- **Medido al implementar** (2027-01-02, RTX 4060):
  - Montaje tras «Jugar»: **1,77 s → 0,35 s** (`recursos/medir_jugar.gd`, con `-- --todo` para el antes).
  - Recorrido a la carrera por las cinco zonas, con ventana (`tutorial_rendimiento --solo_proximidad`): p99 **11,9 ms**
    (igual que con todo montado, `--de_golpe`); peor fotograma montando **29 ms**, ninguno de más de 33. Solo los ≈ 230
    fotogramas que montan: mediana 7,6 ms, p99 21 ms.
  - `pruebas.bat rendimiento`: órdenes de dibujo y p99 dentro de los topes en los seis puntos.
  - **No se cumple el tope de 8 ms por paso:** quedan pasos de 10–30 ms (caído de la explanada 31, regueros del
    descenso ≈ 23, escalera de la rampa 17, uno de la cámara 15). No hacen pasar de 33 ms ningún fotograma.
  - Fuera de esta tarea: hay un fotograma de ≈ 87 ms al entrar en el mirador, también con todo montado de antemano.

## Plan de implementación

1. Huella de cada tramo montado como hoy (nodos por tipo, choques, enemigos, alturas); sirve de referencia.
2. Medir qué cuesta cada bloque de cada `_ready`, con ventana incluida (también el coste de activar un tramo entero y
   la primera vez que se dibuja).
3. Reglas puras y sus unitarias.
4. `pasos()` en `Tramo` y en los cinco, ejecutados aún de golpe. Huella idéntica. Partir lo que pase de 8 ms.
5. Cola y presupuesto en `NivelPorTramos`, `asegurar()`, señales; arranque solo con lo inicial; saltos.
6. Recursos y horneado en segundo plano.
7. Medir (arranque, fotogramas al recorrer) y ajustar.
8. Actualizar el conocimiento.

## Criterios de aceptación

- [x] **CA1** — Montado a trozos, cada tramo es igual que montado de golpe, también en otro orden. · `tutorial_carga`
- [x] **CA2** — Recorriendo el juego a velocidad de carrera, ningún tramo se termina de golpe (sin aviso) y cada uno está
  entero antes de los 45 m. · `tutorial_carga`
- [x] **CA3** — Al empezar solo hay montado lo que está a menos de 45 m; con «Avanzar», el destino está entero antes de
  aparecer. · `tutorial_carga`, `tutorial_avance`
- [x] **CA4** — Montaje tras «Jugar» ≤ 0,7 s. · `recursos/medir_por_tramo.gd`, antes y después
- [x] **CA5** — Ningún fotograma > 33 ms por montar y p99 < 16,7 ms. · `tutorial_rendimiento` con ventana
- [x] **CA6** — «Reiniciar» y cerrar a media construcción, sin `ERROR` ni fugas. · `tutorial_carga`
- [x] **CA7** — No se ve aparecer nada ni se nota ningún tirón. · Álvaro jugando de principio a fin

Evidencia (2027-01-02): `tutorial_carga` 33/33 (CA1, CA2, CA3, CA6); `tutorial_avance` 90/90 (CA3); CA4 y CA5, en «Coste
de rendimiento». Tanda final: 60 guiones y la pasada con ventana, 0 fallos. CA7, validado por Álvaro jugando.

## Pruebas

**Bloques:** `pruebas.bat cambios tutorial_carga reinicio memoria tutorial_avance @t1 @t2.santuario @t2.foso @t3 @t4
@t5.mapa @t5.muro @t5.terraplen @t5.zarzal @t5.vigia @t5.explanada`, más `pruebas.bat rendimiento`. Son casi todos los
guiones, porque cambia cómo se construye cada zona.

Sin guion nuevo: lo gradual va en `tutorial_carga` (que ya usa la carga de verdad), moviendo al caballero por la ruta a
velocidad de carrera; las reglas, en `prueba_planes`. Se rompe a propósito: saltarse un paso (CA1), subir el umbral de
empezar a 46 m (CA2), montar todo al empezar (CA3) y no liberar lo a medias (CA6).

## Riesgos

- **Pasos que no se pueden partir** (instanciar un `.glb` grande, generar una malla del bosque): marcan el tirón mínimo.
- **Activar un tramo entero** mete cientos de choques en la física en un fotograma; quizá haya que activarlo por partes.
- **Primera vez que se dibuja algo** (Godot prepara los sombreadores): puede dar un tirón que el headless no ve.
- Dependencias de orden entre tramos que hoy no se notan porque siempre se montan igual.
- Los cinco `_ready` y varios constructores cambian a la vez: mucha superficie.

## Preguntas abiertas

- Ninguna.

## Desviaciones

- El primer tramo se monta siempre al empezar, aunque se aparezca lejos: `TutorialInicio` pone al caballero como empieza
  la partida, y montado a media partida le quitaría las armas.
- Las lecturas en segundo plano van de una en una: varias a la vez daban errores de Godot sin ventana.
- Del choque del suelo y de los límites se hornean los triángulos, no las formas (en trozos de 8.000): una forma leída en
  segundo plano la prepara el motor en el hilo principal, y era un fotograma de 55 ms.
- La señal del tramo se llama `terminado` (no `montado`, que es la variable).
- CA6 se ha validado rompiendo la recogida de la lectura a medias al cerrar: los tramos a medias cuelgan del árbol y se
  liberan solos, así que no hay nada que olvidar liberar.
- `reglas_carga.gd` no ha necesitado cambios.

## Historial

- 2027-01-02 — creada como borrador desde el refinado de `aldea-de-lejos`.
- 2027-01-02 — refinada: medida por tramo; Álvaro elige no borrar y aplicar a las cinco zonas.
- 2027-01-02 — aprobada por Álvaro.
- 2027-01-02 — implementada.
- 2027-01-02 — Álvaro la juega en modo speedrun: «todo ha cargado a la perfección» (CA7).
