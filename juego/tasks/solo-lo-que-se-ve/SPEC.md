# Solo cuesta lo que se ve

- **Tarea:** `solo-lo-que-se-ve`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-26 · **Última revisión:** 2026-12-26

## Petición original

> El mundo es continuo y sin pantallas de carga: lo que está lejos no debe costar. Lee las fichas mundo_continuo,
> personajes y escenario_tramos.
>
> - Zonas lejanas: ocultas y sin procesar.
> - Personajes fuera de cámara o lejos: animación y lógica a menor frecuencia, sin que se note al acercarse ni cambie el
>   combate.
> - Decorado repetido: MultiMesh por zona (no uno para todo el mapa, para que se descarte lo que no se ve), con material
>   compartido.
>
> Hecha cuando: el coste de un punto no sube al añadir zonas lejanas y los recorridos pasan sin saltos visibles.

## Resumen

Tres cambios independientes: dormir los tramos lejanos, abaratar los personajes que no se ven y trocear el decorado
repetido para que la cámara descarte lo que no enseña. El juego se ve y se juega igual.

## Experiencia de juego buscada

No se nota nada: ni apariciones, ni personajes parados a la vista, ni tirones al despertar una zona, ni peleas distintas.

## Alcance

- **Incluye:** dormir tramos (solo niveles por tramos: el tutorial), personajes lejos o fuera de cámara (tutorial y demo),
  troceo de los `MultiMesh` y agrupado de piezas sueltas repetidas (todo constructor de decorado), medición antes y después.
- **No incluye:** acortar el arranque (`arranque-suelo`); crear o destruir tramos sobre la marcha o cargar por proximidad
  (todo se sigue construyendo al empezar); partir la demo en tramos; niveles de detalle (LOD), oclusión; tocar `arte/`,
  `.glb`, cámara, luces o ambiente; cambiar la conducta de ningún enemigo o vecino a la vista o en combate.

## Situación de partida (medido 2026-12-26, `main` 559152a)

Censo sin ventana, binario de depuración, caballero en el campamento (`recursos/censo.gd`):

| | Como ahora | Tramos 2–5 con `process_mode = DISABLED` y ocultos |
|---|---|---|
| Proceso (ms) | 2,31 | 0,91 |
| Física por tic (ms) | 3,94 | 0,75 |
| Objetos de física activos | 58 | 5 |

Es el techo, no lo garantizado. GPU sin medir. `rendimiento-base/recursos/informe.md` es anterior a `fundir-personajes`
y a `sombras-y-luces`: no vale como «antes».

| Tramo | Enemigos | Nodos con física | Luces (omni + foco) | `MeshInstance3D` | `MultiMesh` | Triángulos en `MultiMesh` |
|---|---|---|---|---|---|---|
| 1 | 3 | 9 | 11 | 620 | 10 | 771 k |
| 2 | 19 | 30 | 19 | 479 | 13 | 652 k |
| 3 | 10 | 15 | 16 | 392 | 14 | 143 k |
| 4 | 0 | 1 | 7 | 360 | 14 | 100 k |
| 5 | 31 | 51 | 15 | 672 | 46 | 606 k |

Cada `MultiMesh` de árboles (`ConstructorBosque._dibujar`) o de esparcido abarca su tramo entero, así que se dibuja
entero (y entra entero en la sombra) con que asome una esquina.

## Diseño

### Qué es «lejos» y «se ve»

- **Puntos de vista:** el punto del suelo al que mira la cámara actual de juego (`global_position − basis.z · distancia` de
  `CamaraIso`) **y** el caballero. Lo que esté cerca de cualquiera de los dos cuenta como cerca: así las cinemáticas
  (`enfocar`, `toma_desde`, remate del poblado) despiertan lo que van a enseñar.
- **En pantalla:** dentro del encuadre actual con margen de 1,5 m (lo de `Aldeano.en_pantalla()` / `MARGEN_PANTALLA`).
- Las reglas, en una clase pura (`ReglasActivacion`), con histéresis.

### 1. Zonas (tramos)

Un componente del `NivelPorTramos` (`ActivacionTramos`), que decide antes que nadie en cada tic (`process_physics_priority`):

- **Dormido** = `visible = false` y `process_mode = PROCESS_MODE_DISABLED` en el nodo del tramo (para sus personajes,
  partículas, luces, sonidos, guiones y colisiones).
- Distancia = del punto de vista más cercano al rectángulo del dibujo del tramo (`mapa()` + desplazamiento).
- **Se duerme** tras estar a más de `DORMIR_TRAMO` durante `ESPERA_DORMIR` (la espera deja que sus guiones suelten lo que
  tengan cogido: `forzar_lejos`, ambiente, sonidos, encuadres). **Despierta** en el acto por debajo de `DESPERTAR_TRAMO`,
  también tras un salto (reaparecer, «Avanzar», teletransporte de guion).
- **No se duerme** un tramo con algún enemigo en combate.
- Al dormir y al despertar se llama a un gancho del tramo (`Tramo.al_dormir()` / `al_despertar()`, vacíos por defecto) para
  devolver el estado global que el tramo haya tocado (p. ej. `AtmosferaDescenso` y la luz ambiente).
- Con la panorámica en curso no se toca la visibilidad (`Panoramica` oculta y restaura los tramos ella).
- Al arrancar, los tramos lejanos se duermen en el primer tic (después de que todos hayan hecho su `_ready`).

### 2. Personajes

Un solo componente para todos (sustituye a `ReposoLejanos` y a la regla propia del aldeano):

| Situación | Cómo va |
|---|---|
| **En combate** (alertado, persiguiendo, atacando, herido, aturdido, en guion o formación en marcha, vigía a la carrera, jefe en pelea, aliado) | Completo siempre, se vea o no. **Decidido por Álvaro.** |
| En pantalla | Completo, como hoy |
| Fuera de pantalla y sin enterarse (enemigo desprevenido o dormido, aldeano en su rutina, deambulante) | Animación a 8 Hz (`Animador.intervalo`); decisiones y vista a 10 Hz |
| Lejos (> `DORMIR_PERSONAJE`) y sin enterarse | Quieto: sin física ni animación; sigue donde estaba. **Decidido por Álvaro.** |

- El movimiento (`move_and_slide`) no baja de frecuencia a quien se está moviendo (cambiaría rutas y choques). A quien está
  quieto, en el suelo, sin empuje y fuera de pantalla se le puede saltar.
- Si bajar las decisiones a 10 Hz no ahorra ≥ 0,1 ms en la medida de la aldea, del santuario y del campo de los troncos,
  no se aplica (se anota) y queda solo la animación.
- Un golpe, un ruido, un `alertar()`, `reiniciar()` o `guionizar()` lo devuelven a completo en el mismo tic.

### 3. Decorado

1. **Trocear** cada `MultiMesh` del escenario en celdas de `LADO_TROZO` alineadas en el mundo, un nodo por celda y malla,
   compartiendo `Mesh` y material (`Recursos.obtener()`). Un ayudante común, usado por `ConstructorBosque`, `Esparcido`,
   `Vegetacion*`, `DecoradoDescenso`, `KitPoblado` y `Decorado`. Con `Esparcido` se parte del mismo reparto y la misma
   semilla: las posiciones no cambian.
   - Los árboles siguen siendo hijos directos del tramo y su nombre empieza por `Arboles` (lo usa
     `Panoramica._ocultar_otros_tramos`). Comprobar con `grep` quién busca estos nodos por nombre antes de renombrar.
   - No se trocea lo que ya es local (luces lejanas, `Piedrecillas`, lo de la panorámica).
2. **Agrupar piezas sueltas repetidas** (muros, sillares, rocas, piezas de kit): primero un inventario por tramo (malla +
   material + copias) y solo lo que tenga ≥ 8 copias por celda.
   - **Fuera:** lo que se mueve, se rompe, se esfuma, se oculta por separado, brilla o lo usa alguien por referencia
     (puertas, `ConjuntoArcano`, rompibles, interactuables, sellos, cuerpos).
   - Los colores por pieza (`Geometria.marcar`: `tope`, `base`, `cubierta`, `tono`; y `radio` de `madera_decorado`) son
     `instance uniform`, que un `MultiMesh` no tiene: pasan a `INSTANCE_CUSTOM`/`use_colors`, y el sombreador tiene que
     seguir valiendo para las piezas sueltas. Si una familia no se ve idéntica en las fotos, se queda suelta.
   - Las colisiones no cambian.
3. Si tras medir un grupo no ahorra órdenes de dibujo ni triángulos, se deja como estaba.

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| `DORMIR_TRAMO` / `DESPERTAR_TRAMO` | 45 m / 40 m | sí | `ReglasActivacion` |
| `ESPERA_DORMIR` | 2 s | sí | `ReglasActivacion` |
| `DORMIR_PERSONAJE` / `DESPERTAR_PERSONAJE` | 40 m / 38 m (los de `ReposoLejanos`) | sí | `ReglasActivacion` |
| Ritmo fuera de pantalla: animación / decisiones | 8 Hz / 10 Hz | sí | componente de personajes |
| `LADO_TROZO` | 25 m (probar 20 y 30 con la medida) | sí | ayudante de `MultiMesh` |

Encuadre más abierto conocido: zoom lejos 11 m de alto visible, ×1,35 en el duelo. Los 40 m sobran.

### Casos límite

- **Muerte y reaparición lejos / descansar:** el reinicio del mundo (grupo `reiniciables`) debe reponer también lo dormido;
  comprobar que funciona sobre un tramo con `process_mode` apagado (llamadas sí; tweens, `esperar()` y física no).
- **`esperar()`, tweens y partículas** en un tramo dormido se congelan y siguen al despertar.
- **Montón de esperanza, llamitas y monedas** en un tramo lejano: siguen ahí al volver.
- **Pausa y menús:** la activación no cambia nada con el juego en pausa.
- **Recarga con jefe vencido / cristal roto y «Avanzar»:** el montaje de un tramo dormido tiene que quedar aplicado.
- **Partículas** de un tramo que nunca se ha despertado empiezan vacías: aceptado si no se ve al llegar andando; tras un
  salto, mirarlo en captura y, si se nota, `preprocess`.
- **Costuras:** a ambos lados de una costura los dos tramos están despiertos (distancia 0).
- **Enemigo que el jugador deja atrás en combate:** vuelve a su puesto por su correa y, ya en reposo, puede dormirse.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Personaje lejos | se queda quieto | seguir viviendo despacio: ahorra menos y es delicado | Álvaro |
| Combate fuera de pantalla | como si se viera | animar menos: riesgo de golpes y disparos desajustados | Álvaro |
| Decorado | trocear y agrupar sueltas | solo trocear | Álvaro |
| Granularidad de las zonas | el tramo | subzonas: el tramo 5 (190 m) ya queda cubierto por la regla de personajes y el troceo | Claude |
| Criterio de cercanía | cámara **y** caballero | solo caballero: las cinemáticas miran lejos | Claude |
| Demo | solo personajes y decorado | partirla en tramos | Claude |
| Una tarea o tres | una, en tres pasos medidos por separado | — | Claude |

## Impacto en lo existente

- `ReposoLejanos` (tramo 5: `EncuentrosDescenso`, `ZarzalDescenso`) se sustituye. Cambia una cosa: un enemigo **alertado**
  a más de 40 m ya no se para (hoy solo se libra el vigía). Los guiones que miran `en_reposo()` se adaptan.
- `Aldeano`: su animación a 8 Hz pasa al componente común.
- `Panoramica` gestiona visibilidad de tramos: la activación se aparta mientras dura.
- `ejercito.gd`, `panoramica.gd`, `conjunto_arcano.gd` y `secuencia_ruinas.gd` ya usan `process_mode` por su cuenta: la
  activación solo toca el nodo del tramo (y el componente de personajes, física y animación), nunca el de esos.
- La norma de mundo continuo (`docs/arquitectura.md` §7) gana una frase: un tramo tiene que poder dormirse (no contar con
  procesar estando lejos, y devolver en `al_dormir()` lo global que toque).

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/scripts/escenario/reglas_activacion.gd` (nuevo) | reglas puras |
| `juego/scripts/escenario/activacion_tramos.gd` (nuevo) | dormir y despertar tramos |
| `juego/scripts/personajes/ritmo_personajes.gd` (nuevo; sustituye `escenario/reposo_lejanos.gd`) | tabla de personajes |
| `juego/scripts/escenario/trozos.gd` (nuevo) | reparto de transformadas en celdas y creación de los `MultiMesh` |
| `nivel_por_tramos.gd`, `tramo.gd` | crear la activación; ganchos `al_dormir()` / `al_despertar()` |
| `atmosfera_descenso.gd` (y las que toquen estado global) | restaurar al dormir |
| `enemigo.gd`, `aldeano.gd`, `deambulante.gd`, `animador.gd` | ritmo reducido y «en combate» |
| `encuentros_descenso.gd`, `zarzal_descenso.gd` | dejan de crear `ReposoLejanos` |
| `constructor_bosque.gd`, `esparcido.gd`, `vegetacion*.gd`, `decorado*.gd`, `kit_poblado.gd`, `kit_drazgo.gd`, `geometria.gd` | troceo y agrupado |
| `juego/arte/shaders/escenario.gdshader`, `madera_decorado.gdshader` | datos por copia |
| `juego/pruebas/` (piloto, unitarias, guiones, `cobertura.txt`), `docs/arquitectura.md` §7 | ver «Pruebas» |

## Conocimiento

- **Leer para implementar:** `mecanicas/mundo_continuo.md`, `estructura/personajes.md`, `estructura/escenario_tramos.md`,
  `estructura/pruebas.md`; según el paso, `estructura/escenario_niveles.md` (decorado, kit de poblado),
  `estructura/escenario_objetos.md` (kit drazgo), `mecanicas/enemigos.md`, `mecanicas/sigilo.md`, `mecanicas/npc.md`.
- **Actualizar o crear al terminar:** `mundo_continuo` (tramos dormidos, distancias), `personajes` (ritmos),
  `escenario_tramos` (activación, troceo, sin `ReposoLejanos`), `escenario_niveles` y `escenario_objetos` si cambia su
  decorado, `pruebas` (variante y comprobaciones), palabras clave «lejos», «dormir», «MultiMesh».
- **Corregido durante el refinado:** `estructura/personajes.md` (líneas de `enemigo.gd`).

## Arte y sonido

Sin arte ni sonido nuevos.

## Plan de implementación

1. **Medir el «antes»:** en `tutorial_base_rendimiento`, punto nuevo `campamento` y variante `sin_lejanos` (libera los
   tramos a más de `DORMIR_TRAMO`). Sin ventana: proceso, física y nodos que procesan. Con ventana (Álvaro cierra Godot):
   draw calls, triángulos y tiempos de todos los puntos. Fotos fijas de referencia para comparar el decorado.
2. `ReglasActivacion` con su unitaria.
3. Tramos: `ActivacionTramos`, ganchos y la comprobación «sin saltos» en el piloto. Medir.
4. Personajes: `ritmo_personajes.gd`, retirar `ReposoLejanos`. Medir.
5. Decorado: trocear (bosque y esparcido primero). Comparar fotos y medir. Elegir `LADO_TROZO`.
6. Decorado: inventario y agrupado de sueltas, familia a familia, con fotos. Medir.
7. Medida final, tabla antes/después en `recursos/informe.md` y vídeo de un paseo (`--paseo` + `--write-movie`) de cada
   costura para Álvaro.
8. Actualizar el conocimiento.

## Criterios de aceptación

- [x] **CA1** — Al empezar en el campamento, los tramos a más de 45 m están ocultos y sin procesar · *piloto*
- [x] **CA2** — El coste de un punto no sube por las zonas lejanas: `base` frente a `sin_lejanos` en `campamento` y
  `camara_llama`: draw calls y triángulos ≤ 2 % de diferencia; proceso + física ≤ 0,2 ms · *medidor, con ventana*
- [x] **CA3** — Sin saltos: en los recorridos, en cada tic, todo tramo y personaje en pantalla está despierto, visible y a
  ritmo completo · *comprobación común del piloto en `t4_recorrido`, `t5_recorrido` y `poblado`; rota a propósito
  poniendo `DESPERTAR_TRAMO` en 5 m*
- [ ] **CA4** — Despertar un tramo no da un tirón: el fotograma del despertar ≤ 16,6 ms · *medidor en el paseo por cada
  costura, con ventana*
- [x] **CA5** — El combate no cambia: un enemigo alertado fuera de pantalla o a más de 40 m sigue con física y animación
  completas · *unitaria de la regla y guiones de combate en verde*
- [x] **CA6** — Un enemigo o vecino quieto por lejanía sigue en su sitio y reacciona al volver; tras morir o descansar,
  lo dormido queda repuesto · *guion (`muerte_souls` o `t5_cornisa`)*
- [ ] **CA7** — El decorado se ve igual · *fotos antes/después en puntos fijos, diferencia solo en lo animado; las ve Álvaro*
- [x] **CA8** — Menos triángulos o draw calls con el troceo en los puntos del tutorial; el arranque no sube más de 0,2 s ·
  *tabla del informe*
- [ ] **CA9** — Jugando no se ve nada aparecer ni congelarse · *Álvaro, con los vídeos y jugando*

## Pruebas

**Bloques:** la tarea toca a todos los personajes y a todos los tramos, así que van todos:
`pruebas.bat cambios @mec.combate @mec.equipo @mec.partida @demo @t1 @t2.santuario @t2.foso @t3 @t4 @t5.mapa @t5.muro
@t5.terraplen @t5.zarzal @t5.vigia @t5.explanada` (se acerca a la batería completa, ≈ 7 min; para iterar, el bloque del
paso).

- Unitaria: casos de `ReglasActivacion` y del reparto en celdas, en `prueba_planes`. Se rompe quitando la histéresis y la
  excepción de combate.
- Piloto: comprobación «sin saltos» (CA1, CA3, CA6) dentro de los guiones que ya existen; ningún guion nuevo.
- Manual: punto `campamento` y variante `sin_lejanos` en los de medición base.
- Sin ventana el `MultiMesh` no devuelve sus transformadas: las pruebas miran las listas guardadas (`posiciones`, `copas`).

## Riesgos

- Guiones del piloto que cuentan con que lo lejano procese (preparan un sitio y saltan): se despiertan al saltar; los que
  miren a distancia fallarán y habrá que acercarlos, no desactivar la activación.
- Dormir un tramo con algo global cogido (encuadre forzado, luz ambiente, sonido): es el fallo más probable.
- Más nodos `MultiMesh` tras trocear: más órdenes de dibujo cuando todo está a la vista; de ahí probar `LADO_TROZO`.
- El agrupado de sueltas es la parte con más riesgo visual y ganancia menos segura: va el último y se puede dejar fuera
  por familias.

## Preguntas abiertas

- (Ninguna.)

## Historial

- 2026-12-26 — creada.
- 2026-12-26 — aprobada (al lanzar /game-implement) y en curso.
- 2026-12-26 — implementada. Evidencia: CA1 y CA3 `t4_recorrido`, `t5_recorrido`, `poblado`; CA2 y CA8 `recursos/informe.md`; CA5 y CA6 `prueba_planes` y batería de los bloques (74 guiones, 0 fallos). **Sin cumplir del todo:** CA4 (el foso, la primera vez, 18–20 ms). Pendientes de Álvaro: CA7 (`recursos/comparado_*`) y CA9 (jugando; sin vídeos de las costuras).
