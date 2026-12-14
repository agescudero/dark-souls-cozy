# Mundo continuo por tramos (tutorial 02, fase 1)

- **Tarea:** `t2-mundo-continuo`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-14 · **Última revisión:** 2026-12-14

## Petición original

> Prepara el tutorial para crecer por tramos dentro de la misma escena, sin pantallas de carga. Lee
> docs/niveles/tutorial_02_prompt.md §0, §1, §2, el beat ① de §4, §5.1 y §5.2, y mira el mapa
> docs/niveles/tutorial_02_mapa.png.
>
> Alcance:
> 1. Reparte NivelTutorial por tramos: cada tramo tiene sus datos puros y su constructor, colgado de un nodo con su
>    desplazamiento. El tramo 1 queda exactamente como está (MapaTutorial). Deja preparado un Tramo2 vacío desplazado
>    (74, 0, −55,5), con un MapaRuinas que de momento solo tenga el camino de entrada (12, 65,5) → (12,2, 59) →
>    (12,5, 54) a Y +0,5, para poder comprobar la costura. NivelTutorial compone los tramos y zona_en() y suelo_en()
>    preguntan al tramo que contiene el punto.
> 2. En SecuenciaRuinas (⑮): quita el trigger «Continuará…» y el cambio de escena a la demo. Se mantiene el bloqueo
>    suave mientras no esté formado el memorial del aliado. Deja el «Continuará…» y la carga de la demo en un punto que
>    pueda mover después a ⑳ (temporalmente, al final del camino de entrada del Tramo2).
> 3. El derrumbe de (86, 10,5) deja de cerrar: sus rocas, a los lados, en (83,5, 5,7) y (88,8, 4,9) del tramo 1 (las
>    (9,5, 61,2) y (14,8, 60,4) del tramo 2), con un paso de unos 2,6 m. Abre ahí los límites invisibles del tramo 1
>    para que el camino siga sin costuras.
> 4. Orden de checkpoints y memoriales (§5.2): orden exportado por punto (CP1 = 1, CP2 = 2, memorial del aliado = 3;
>    dejamos reservados 4–7 para el tramo 2). La regla de siempre: uno anterior no sustituye al último. En la demo, el
>    memorial sigue igual.
> 5. Mide el arranque del tutorial y los fps antes y después (guion tutorial_rendimiento) y apúntalo en el SPEC. Si el
>    arranque se dispara, propón cachear la rejilla del terreno o el bosque y pregúntame antes de hacerlo.
>
> Hecha cuando: tras formar el memorial del aliado salgo por el arco roto, cruzo el derrumbe entre las rocas y sigo
> andando por el camino nuevo sin fundido ni carga; al final de ese camino sale «Continuará…» y pasa a la demo con la
> esperanza y el oro. Todos los guiones tutorial_* y el de memorial siguen en verde.
>
> Explícame con equivalentes de Java cualquier concepto nuevo de Godot. Que además esta mecánica de diseño sea el
> estándar para el resto del desarrollo, no solo para el tutorial. La idea es que el juego parezca un único escenario,
> sin pantallas de carga (salvo casos puntualísimos que quizá se den).

Diseño: `docs/niveles/tutorial_02_prompt.md` (§0–§2, §4 ①, §5.1, §5.2) y mapa `docs/niveles/tutorial_02_mapa.png`.

## Resumen

El nivel tutorial deja de ser un bloque único y pasa a componerse de **tramos** (datos + constructor + desplazamiento)
dentro de la misma escena. El derrumbe se abre y se pasa andando a un Tramo2 que de momento es solo el camino de
entrada. El mecanismo es genérico y queda escrito como **norma del proyecto**: el mundo es continuo.

## Experiencia de juego buscada

Cruzar el derrumbe no se nota como un cambio de nivel: mismo suelo, mismo bosque, sin fundido, sin tirón, sin pared
invisible. El paso estrecho entre las dos rocas es un umbral.

## Alcance

- **Incluye:**
  - Clase base de tramo, constructor común (terreno, límites, bosque, esparcido) y compositor de tramos, con nombres
    genéricos (no «tutorial»): los usará cualquier zona futura.
  - `TramoCampamento` (el tutorial actual) y `TramoRuinas` (solo el camino de entrada).
  - Derrumbe abierto, `FinProvisional` al final del camino, orden de memoriales y «descansar manda».
  - La norma de mundo continuo en `CLAUDE.md`, `docs/arquitectura.md` y una ficha nueva.
- **No incluye:**
  - Cargar o descargar tramos por proximidad, ni cargar en segundo plano (decisión: cuando las medidas lo pidan).
  - Cachear rejilla o bosque (se pregunta antes).
  - Convertir la demo (`Nivel`) a tramos ni unirla al tutorial.
  - Nada más del santuario: puerta drazga, estatuas, enemigos, luces, sonido, piedra drazga (tareas 2 a 9 de
    `docs/niveles/tutorial_02_tareas.md`).

## Diseño

### Norma de mundo continuo (texto que irá a `CLAUDE.md` y `docs/arquitectura.md`)

1. El juego se presenta como **un único escenario**: ir de una zona a otra es andar. Nada de fundidos, pantallas de
   carga ni `change_scene_*` entre zonas.
2. Una zona nueva es un **tramo** de una escena continua, no una escena aparte: datos puros (`Mapa…`), constructor
   (`Tramo…`) y desplazamiento en el mundo. Dentro trabaja en sus coordenadas locales.
3. Un tramo **no nombra a otro**: lo que necesite de sus vecinos (qué es pisable, alturas) se lo da el compositor.
   Así, más adelante, se podrá construir y borrar por proximidad sin reescribirlo. Las secuencias de un tramo cuelgan
   de su nodo.
4. Hoy todos se construyen al arrancar. Se medirá el arranque en cada tramo nuevo; si sube más de 1 s en una tarea,
   se pregunta a Álvaro antes de cachear, repartir en fotogramas o cargar por proximidad.
5. **Excepciones admitidas:** menú de inicio → partida, «Reiniciar» y, temporalmente, «Continuará…» → demo. Cualquier
   otra la aprueba Álvaro.
6. Checkpoints y memoriales llevan su `orden`. Uno automático anterior no sustituye al último; **descansar a propósito
   en un memorial (formarlo o usarlo) mueve siempre ahí la reaparición.**

### Estructura

```
Nivel (NivelTutorial extends NivelPorTramos)   grupos «nivel» y «mapa»
├─ Tramo1 (TramoCampamento extends Tramo)      posición (0, 0, 0)
│    Terreno, Limites, Puente, Arboles*, Objetos, Marcadores, TutorialInicio, SecuenciaRuinas, …
└─ Tramo2 (TramoRuinas extends Tramo)          posición (74, 0, −55.5)
     Terreno, Limites, Arboles*, FinProvisional
```

- `Tramo` (Node3D): contrato de datos en coordenadas locales (`mapa()` → `Rect2`, `transitable(p)`, `altura(p)`,
  `altura_pisable(p)`, `zona_en(p)`, `suelo_en(p)`). Son métodos que cada subclase sobrescribe (como los abstractos de
  Java); los datos siguen en `MapaTutorial` / `MapaRuinas`, puros y sin nodos.
- `NivelPorTramos` (Node3D): la lista de tramos y la conversión mundo ↔ local. Los tramos se crean en `_init`, para
  que `zona_en()` y `suelo_en()` funcionen en unitarias sin árbol. Pasan de `static` a métodos de instancia.
- `NivelTutorial` conserva `inicio`, `combate`, `ruinas`, `atmosfera`, `copas` y `esparcido` (apuntan al tramo 1) y la
  muerte/reaparición. Los tramos con desplazamiento (0, 0, 0) siguen usando coordenadas de mundo, así que
  `TutorialInicio`, `TutorialCombate`, `SecuenciaRuinas` y `AtmosferaTutorial` no cambian por esto.

### La costura (lo delicado)

El camino nuevo atraviesa el bosque de fondo del tramo 1 (su mapa acaba en z = 0 y su margen llega a z = −15, con
árboles sólidos y suelo a Y 0, frente a los +0,5 del camino). Reglas:

- **Pisable compuesto:** máximo de `transitable()` de todos los tramos. Con él se pintan caminos, se levantan límites
  y se plantan árboles.
- **Altura compuesta:** continua, sin escalón en la costura; el arroyo y el resto del tramo 1 no cambian. Propuesta:
  el máximo de las alturas de los tramos con `transitable` > −1; si ninguno, la del dueño de la celda.
- **Cada celda de suelo la construye un solo tramo** (ni suelo doble ni límites dobles): el primero de la lista cuyo
  `mapa()` la contiene; si ninguno, el primero cuyo mapa con margen la contiene. Rejillas de 0,5 m alineadas en el
  mundo (el desplazamiento es múltiplo de 0,5: los vértices coinciden). Las normales, de la altura compuesta.
- **`zona_en()` y `suelo_en()`:** contesta el tramo con mayor `transitable` en el punto (si ninguno es positivo, el
  dueño de la celda).
- **El bosque del tramo 1 no se reordena:** se generan sus árboles como hoy (mismas llamadas al azar) y **después** se
  descartan los que caen en celdas de otro tramo o a menos de 0,6 m de lo pisable. Si se descartaran dentro del
  reparto, cambiarían las variantes de todo el bosque. Lo mismo con el esparcido.
- El Tramo2 usa el mismo sombreador de suelo, variantes de árbol y esparcido: no debe verse dónde acaba uno.

### MapaRuinas (de momento)

- Camino de 4 m por (12, 65.5) → (12.2, 59) → (12.5, 54), locales; en mundo (86, 10) → (86.2, 3.5) → (86.5, −1.5).
  Altura 0,5 con el mismo fundido al bosque que las ruinas del tramo 1. `suelo_en` → `tierra`; `zona_en` → `&""`.
- `mapa()` provisional: `Rect2(2, 40, 22, 27)` local, margen 15. `t2-greybox` lo amplía a `(0, 0, 125, 63)`; en el
  solape con el tramo 1 (mundo x 74–100, z 0–7,5) el suelo lo sigue construyendo el tramo 1.

| Parámetro | Valor | ¿Ajustable? | Dónde |
|---|---|---|---|
| Desplazamiento del Tramo2 | (74, 0, −55,5) | no | `MapaRuinas` |
| Rocas del derrumbe (mundo) | (83,5, 5,7) r 1,3 y (88,8, 4,9) r 1,4 → paso ≈ 2,66 m | sí | `MapaTutorial.ROCAS` (sustituyen a las cuatro de ahora) |
| Bloqueo suave | z ≤ 13, x 83,8–88,2 (como hoy) | no | `SecuenciaRuinas.FIN_Z`, `FIN_X` |
| «Continuará…» | segmento local (10, 55) – (15, 55); salta a ≤ 0,8 m | sí (irá a ⑳: (122, 25.5) – (122, 29.5)) | `FinProvisional` (`@export a`, `b`, `escena_siguiente`, tiempos) |
| Orden de checkpoints | CP1 = 1, CP2 = 2 | sí | `Checkpoint.orden` |
| Orden del memorial del aliado | 3 | sí | `Memorial.orden` (`@export`, por defecto 1) |
| Reservados | 4–7 para el tramo 2 | — | `tutorial_02_prompt.md` §5.2 |

### Memorial y checkpoints

- `Memorial.orden` exportado; `ReglasMemorial.ORDEN` (100) desaparece. La demo tiene un solo memorial y ningún
  checkpoint: se comporta igual con cualquier orden.
- `EstadoJuego.guardar_checkpoint(t, orden, escena, forzar := false)`: con `forzar` (solo `Memorial._descansar()`)
  sustituye aunque sea anterior, y `checkpoint_orden` pasa a ser el suyo.

### FinProvisional

Hace lo que hoy hace `SecuenciaRuinas._fin()`: quita el control, bloquea menús, escala de tiempo a 1,
«Continuará…» 3 s, fundido de 1 s y `change_scene_to_file(demo)`. Esperanza y oro viajan en `EstadoJuego`.

### Casos límite

- Sin memorial, el derrumbe se ve abierto, pero el bloqueo de z = 13 actúa antes de llegar (no cambia).
- Ir y volver por el derrumbe: no pasa nada en ningún sentido; el memorial sigue usable desde la zona `ruinas`.
- Morir en el Tramo2 (hoy solo posible a propósito): se reaparece en el memorial.
- Descansar en el memorial del aliado tras un checkpoint posterior: la reaparición vuelve al memorial; al pasar otra
  vez por un checkpoint de orden mayor que 3, ese la recupera.
- «Reiniciar»: recarga y reconstruye todo (hoy 4,7 s).
- El segmento de «Continuará…» no comprueba el memorial: solo se llega a él habiendo pasado el bloqueo.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Alcance de la norma | Contrato ahora; carga por proximidad más adelante | Cargar por proximidad ya (tarea mucho mayor, sin casi nada con qué probarla); solo norma escrita (cada tramo a su aire) | Álvaro |
| Memorial anterior al último | Descansar a propósito manda; los checkpoints automáticos respetan el orden | El orden manda siempre (rompe la idea de hoguera al volver atrás) | Álvaro |
| Componer o heredar | El nivel **tiene** tramos; herencia solo para el comportamiento común (`Tramo`, `NivelPorTramos`, 2 niveles) | Un `NivelTutorial` más grande | Claude |
| Propietario de la celda | Orden de la lista y `mapa()` | Cortar por una línea fija (no sirve para otros tramos) | Claude |
| Aumento de arranque que obliga a preguntar | +1 s | — | Claude (propuesto en el refinado) |

## Impacto en lo existente

- `tutorial_ruinas` y `tutorial_memorial` esperan «Continuará…» al cruzar el arco (z = 12): pasan a comprobarlo al
  final del camino nuevo.
- Los guiones buscan `Nivel/Objetos`, `Nivel/Marcadores`, `Nivel/Terreno`, `Nivel/Puente`, `Nivel/CajasOro` y
  `Arboles*` como hijos de `Nivel`: pasan a `Nivel/Tramo1/…`.
- `ruta_tutorial.gd`: el borde del derrumbe `[(86, 12.8), (86, 5), true]` deja de valer.
- `prueba_memorial` y `memorial` usan `ReglasMemorial.ORDEN`.
- `docs/niveles/tutorial_02_prompt.md` §5.2: añadir «descansar manda».
- «El tramo 1 queda como está»: cambian solo las rocas del derrumbe, los árboles que caerían en el camino y la
  apertura de límites.

### Archivos que se tocarán

| Archivo (`juego/`) | Qué cambia |
|---|---|
| `scripts/escenario/tramo.gd`, `nivel_por_tramos.gd` | Nuevos: contrato y composición |
| `scripts/escenario/constructor_terreno.gd`, `constructor_bosque.gd` | Nuevos: secciones «Rejilla», «Terreno», «Límites invisibles», «Bosque» sacadas de `nivel_tutorial.gd` |
| `scripts/escenario/tramo_campamento.gd` | Nuevo: puente, agua, rocas, objetos, marcadores y secuencias del tutorial |
| `scripts/escenario/tramo_ruinas.gd`, `mapa_ruinas.gd`, `fin_provisional.gd` | Nuevos |
| `scripts/escenario/nivel_tutorial.gd` | Queda como compositor y muerte/reaparición |
| `scripts/escenario/esparcido_tutorial.gd` | `_ready()`: rectángulo, datos y celdas propias por parámetro |
| `scripts/escenario/mapa_tutorial.gd` | `ROCAS` |
| `scripts/escenario/secuencia_ruinas.gd` | Fuera `_fin()`, `fin_cruzado` y las variables del grupo «⑮ Fin»; `_physics_process()` solo bloquea; cabecera |
| `scripts/escenario/memorial.gd`, `reglas_memorial.gd`, `scripts/nucleo/estado_juego.gd` | Orden y `forzar` |
| `pruebas/` | Ver «Pruebas» y `LEEME.md` |
| `CLAUDE.md`, `docs/arquitectura.md`, `docs/niveles/tutorial_02_prompt.md` | Norma y §5.2 |

## Conocimiento

- **Leer para implementar:** `mecanicas/tutorial.md`, `mecanicas/memorial.md`, `mecanicas/vida_muerte_reaparicion.md`,
  `estructura/escenario_niveles.md`, `estructura/escenario_objetos.md`, `estructura/pruebas.md`.
- **Actualizar o crear al terminar:** crear `mecanicas/mundo_continuo.md` (palabras clave: mundo, tramo, continuo,
  costura, pantalla de carga, zona nueva, desplazamiento) y añadirla al índice; `tutorial`, `memorial`,
  `vida_muerte_reaparicion`, `escenario_niveles`, `escenario_objetos`, `pruebas`.
- **Corregido durante el refinado:** nada.

## Arte y sonido

No aplica: se reutilizan suelo, árboles, esparcido y la roca de greybox.

## Medidas de arranque y fps

PC de desarrollo (RTX 4060), 1920×1061, `tutorial_rendimiento` con ventana y `--verbose`, tres pasadas.

| Medida | Antes (2b25e95) | Después |
|---|---|---|
| «NivelTutorial: construido en» | 4737 / 4754 / 4710 ms (repetido el mismo día: 4646 / 4613 / 4722) | 5539 / 5553 / 5556 ms (**+0,9 s**) |
| — de ello, esparcido del tramo 1 | 255 / 253 / 247 ms | 330 / 326 / 333 ms (+ 21 ms el del tramo 2) |
| fps medios, campamento | 166 / 165 / 169 | 169 / 166 / 169 |
| fps medios, ruinas | 180 / 180 / 180 (tope del monitor) | 180 / 179 / 180 |
| fps medios, costura (sitio nuevo) | — | 180 / 180 / 180 |
| Fotograma más lento, campamento | 131 / 125 / 12 ms (los picos, previsiblemente sombreadores al primer arranque) | |
| Fotograma más lento, campamento (repetición) | 132 / 126 / 16 ms | 17 / 121 / 15 ms |

Comparación «después» hecha alternando las dos versiones, sin otros programas usando la GPU.

Si «construido en» pasa de ≈ 5,7 s, **parar y preguntar** (proponer cachear rejilla o bosque). Aviso para
`t2-greybox`: estimado por superficie, el santuario entero podría llevar el arranque a unos 10 s.

## Plan de implementación

1. Extraer `constructor_terreno` y `constructor_bosque` sin cambiar nada del resultado (batería en verde).
2. `Tramo`, `NivelPorTramos`, `TramoCampamento`; actualizar las rutas de los guiones. Verde y mismo aspecto.
3. `MapaRuinas`, `TramoRuinas` y las reglas de la costura, con `prueba_tramos`.
4. Rocas, `FinProvisional`, `SecuenciaRuinas`; guiones de salida y `tutorial_costura`.
5. Orden de memoriales y `forzar`, con sus unitarias.
6. Medir «después», rellenar la tabla y capturas de la costura (antes de dar por bueno, se enseñan a Álvaro).
7. Norma en `CLAUDE.md` y `docs/arquitectura.md`, §5.2 del diseño y fichas.

## Criterios de aceptación

- [x] **CA1** — Con el memorial formado, se anda de la plaza de las ruinas al final del camino nuevo sin teletransporte,
  fundido, cambio de escena, caída ni atasco, a Y ≈ 0,5. · guion `tutorial_costura`
- [x] **CA2** — Al final sale «Continuará…» y carga la demo con la misma esperanza y el mismo oro. · `tutorial_costura`
- [x] **CA3** — Sin memorial, el bloqueo suave sigue igual. · `tutorial_memorial`
- [x] **CA4** — No se sale del camino nuevo ni se rodean las rocas. · `tutorial_limites` con bordes nuevos
- [x] **CA5** — Ningún tronco ni límite dentro de lo pisable compuesto; altura sin saltos en la costura; paso entre
  rocas ≥ 2,4 m; `zona_en()` y `suelo_en()` contestan bien a ambos lados. · unitaria `prueba_tramos`
- [x] **CA6** — El tramo 1 se ve igual salvo lo previsto: los árboles que quedan son los mismos y con la misma variante.
  · `prueba_tramos` o `tutorial_decorado` + capturas antes/después
- [ ] **CA7** — No se ve la costura (suelo, bosque, esparcido). · captura con la cámara del juego; Álvaro
- [x] **CA8** — Un checkpoint anterior no sustituye al último; descansar en un memorial sí; la demo igual. ·
  `prueba_estado_juego`, `prueba_memorial`, guiones `memorial` y `tutorial_muerte`
- [x] **CA9** — Arranque y fps anotados; arranque ≤ +1 s; ≥ 60 fps. · `tutorial_rendimiento` con ventana
- [x] **CA10** — La norma de mundo continuo está en `CLAUDE.md`, `docs/arquitectura.md` y la ficha. · lectura
- [x] **CA11** — `pruebas.bat` en verde.

## Pruebas

- Nuevas: `prueba_tramos` (unitaria), guion `tutorial_costura`.
- Modificadas: `tutorial_ruinas`, `tutorial_memorial`, `tutorial_limites` (+ `datos/ruta_tutorial.gd`),
  `tutorial_rendimiento` (sitio «costura», en mundo (86, 3)), `tutorial_muerte`, `tutorial_decorado` y los demás que
  usen rutas de nodos, `memorial`, `prueba_memorial`, `prueba_estado_juego`, `prueba_mapa_tutorial`.
- Romper a propósito: quitar el máximo del pisable compuesto (CA1, CA5); altura del Tramo2 a 0 (CA5); filtrar árboles
  dentro del reparto (CA6); ignorar `forzar` (CA8); quitar `FinProvisional` (CA2).

## Riesgos

- La costura: z-fighting, huecos en la colisión del suelo en z = 0 o un tronco invisible. Por eso CA1 se anda de verdad.
- Refactor de 759 líneas: el paso 1 no cambia el resultado y se prueba antes de seguir.
- Arranque: ya son 4,7 s, también al reiniciar.

## Preguntas abiertas

- (Ninguna.)

## Historial

- 2026-12-14 — creada.
- 2026-12-14 — implementada. CA7 pendiente del visto bueno de Álvaro. Diferencias con lo escrito: `esparcido_tutorial.gd`
  pasa a `esparcido.gd`; `forzar` se llama `a_proposito`; CA6 se comprobó volcando las transformaciones de árboles,
  esparcido y vértices del suelo antes y después (no hay prueba automática, así que esa rotura a propósito no se hizo);
  las fichas de los tramos van en `estructura/escenario_tramos.md`; `Geometria` gana las funciones de distancia; el bosque
  de fondo del tramo 1 más allá de su mapa, en la zona del camino, lo replanta el Tramo2.
