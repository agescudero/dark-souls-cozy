# CLAUDE.md — Proyecto videojuego «dark souls cozy»

Punto de entrada. Lo que sabe el proyecto del juego (mecánicas implementadas, archivos, reglas de arte) está en
**`ia/`**: se consulta con el protocolo de abajo, **nunca entero**.

## Qué es esto

Un videojuego hecho desde cero por Álvaro con Claude: acción en 3D con vista isométrica, low-poly y personajes
cabezones (muy en la línea de *Tunic*), ambientación de fantasía oscura tipo *Dark Souls* pero «cozy». Protagonista:
un caballero con espada, escudo y un gran yelmo que le tapa la cara. Objetivo inmediato: **una demo jugable pequeña**;
a largo plazo, publicarlo en Steam. Todo el stack es gratuito. Motor: **Godot 4.7** (GDScript con tipos), en `juego/`.
Arte: Python sobre Blender 5.3, en `arte/`.

## Cómo trabajamos

- **Idioma:** español en conversación, comentarios, nombres de archivos y de objetos.
- **Reparto:** Álvaro es el director de arte y de diseño. **No modela ni anima, y no quiere aprender a hacerlo.**
  Claude programa, modela y anima por código siguiendo sus descripciones e imágenes de referencia.
- **Álvaro es desarrollador Java** (Spring, Maven/Gradle): explica las decisiones propias de juegos y de 3D, no las de
  programación general.
- **Sé directo.** Si una idea tiene un problema técnico, dilo y propón alternativas. Cuando se atasque (técnica o
  creativamente) quiere un compañero con quien pensar, no solo una solución cerrada.
- **Enseña siempre el resultado visual** (render, hoja de vistas, captura o GIF) antes de dar algo por bueno. Él
  valida a ojo; tú validas también con medidas.
- Las decisiones de diseño grandes (mecánicas, estilo, motor) se consultan. Los detalles técnicos los decides tú.

## Protocolo de lectura (obligatorio: lee lo mínimo)

1. **Mecánicas:** `ia/conocimiento/mecanicas/INDICE.md` → abre solo las fichas que encajen con la petición (1–3).
2. **Archivos:** `ia/conocimiento/estructura/INDICE.md` → abre solo la ficha del dominio que toque. Dice qué hace cada
   archivo y por qué funciones entrar.
3. **Código, al final y por tramos:** localiza con `grep -n` la función que nombra la ficha y lee ese tramo
   (`offset`/`limit`). **Ningún archivo de más de 400 líneas entero.**
4. **Búsquedas acotadas** a la carpeta que diga la ficha. Por todo el repo solo si el índice no responde; entonces, al
   terminar, añade a la ficha o al índice lo que faltaba (`ia/comandos/mantener_conocimiento.md`).
5. **`docs/*.md`:** solo la sección que cite la ficha. `juego/README.md` y `juego/tasks/*/SPEC.md`: solo si una ficha
   lo pide.
6. **No se leen:** `herramientas/`, `juego/.godot/`, `.git/`, `*.glb`, `*.import`, `arte/previews/` (salvo para
   enseñar o validar una imagen), `arte/personajes/caballero/historico/`, `juego/tareas/` y los worktrees de otras tareas.
7. **Pruebas:** el informe es `juego/pruebas/resultado.txt`; no vuelques la salida de la consola.
8. **Si una ficha y el código no coinciden, manda el código:** corrige la ficha.

Un hook de Claude Code (`.claude/settings.json`) rechaza leer entero un archivo de más de 400 líneas y buscar desde la
raíz del repo; su mensaje dice cómo seguir (dar el tramo o la carpeta).

## Flujo de trabajo por tareas (comandos `/game-*`)

| Comando | Etapa | Qué hace | Qué NO hace |
|---|---|---|---|
| `/game-refine NOMBRE_TAREA <petición>` | 1. Refinar | En su rama, analiza, pregunta, propone y escribe `juego/tasks/NOMBRE_TAREA/SPEC.md` (con las fichas que hay que leer y actualizar) hasta que Álvaro lo aprueba; corrige las fichas que encuentre mal | No toca código, arte ni escenas |
| `/game-implement NOMBRE_TAREA` | 2. Implementar | Ejecuta el SPEC aprobado en bucle (prueba → código → romper la prueba → corregir → verificar) con `pruebas.bat cambios` en verde y actualiza `ia/conocimiento/` | No cambia el diseño ni hace commit |
| `/game-commit [pista]` | 3. Guardar | Commit en español; trae `main` a la rama (resuelve choques y concilia fichas), sube y, si la tarea está terminada, la fusiona en `main` y limpia | No fuerza el push ni reescribe la historia |

- **Procedimientos completos:** `ia/comandos/` (los `SKILL.md` de `.claude/skills/` solo remiten allí). Ramas:
  `ia/comandos/rama_de_trabajo.md`. Plantilla del SPEC: `ia/comandos/plantilla_spec.md`.
- **Ramas:** la carpeta principal está **siempre en `main`** (Álvaro tiene ahí abierto Godot). Cada tarea, en la rama
  `tarea/<T>` y el worktree `.claude/worktrees/<T>/`. Nunca se cambia de rama en la carpeta principal.
- `NOMBRE_TAREA` en kebab-case, sin tildes. Carpeta `juego/tasks/<T>/`: `SPEC.md`, `PROGRESO.md` y `recursos/`
  (con `.gdignore`: Godot no la importa).
- Estados del SPEC: `borrador` → `aprobada` → `en curso` → `implementada`. **El SPEC tiene que bastar por sí solo:** lo
  ejecuta otra sesión sin memoria de la conversación.
- **Cambios pequeños y evidentes** (un valor, un fallo claro) pueden hacerse directamente en `main`, sin el flujo; si
  cambian algo que recoge una ficha, se corrige la ficha en el mismo cambio.

## Reglas de código (obligatorias; el porqué, en `docs/arquitectura.md`)

- **Arquitectura de Godot, no hexagonal:** árbol de nodos y escenas, autoloads como servicios, «llamar hacia abajo,
  señales hacia arriba». Las reglas que no necesitan el motor van en clases puras con pruebas unitarias.
- **Carpetas por dominio** en `juego/scripts/`: `nucleo/`, `personajes/`, `combate/`, `equipo/`, `escenario/`,
  `interfaz/`. El código de pruebas, solo en `juego/pruebas/`, nunca en las escenas del juego.
- **Herencia solo para comportamiento compartido**, máximo 3 niveles (`Personaje` → `Jugador` / `Enemigo` →
  `Esqueleto` / `Arquero`). Una clase de más de ~600 líneas o con dos temas se reparte en **componentes**.
- **Equipo = datos:** una pieza es un `Pieza` en el catálogo de `Equipo`; subclases solo con comportamiento propio.
- **Contrato «golpeable»:** todo lo que recibe golpes implementa `recibir_golpe(golpe: Golpe) -> StringName`; las áreas
  se consultan con `Golpe.golpeables_en()`.
- **Radios en «personajes»**, no en metros: radio N = 0,25 + 0,5·N m (`Medidas.radio()`).
- **Sin duplicar:** capas con `Capas.*` (nunca números), radios con `Medidas.radio()`, efectos con `Efectos.*` (solo él
  toca la escala de tiempo), empujes y orientación en `Personaje`.
- **Memoria:** todo lo creado en juego se borra solo (`queue_free`); mallas, materiales y formas repetidas van a
  `Recursos.obtener()`; **nada de estado mutable en `static var`** (excepciones en `docs/arquitectura.md`); esperas con
  `await esperar(s)`, no con `get_tree().create_timer()`; para cerrar, `Sonidos.salir()`.
- **Tipado obligatorio:** declarar sin tipo es error de compilación (`project.godot`).
- **Los personajes chocan con cápsula, nunca con cilindro** (en Godot Physics el cilindro se engancha en las aristas).

## Mundo continuo (norma de diseño; el detalle, en `docs/arquitectura.md` §7)

- El juego es **un único escenario**: de una zona a otra se anda. **Sin fundidos, pantallas de carga ni
  `change_scene_*` entre zonas.**
- Una zona nueva es un **tramo** (datos `Mapa…`, constructor `Tramo…`, desplazamiento), no una escena aparte. Un tramo
  no nombra a otro.
- Excepciones: menú → partida, «Reiniciar» y «Continuará…» → demo (temporal). Cualquier otra la aprueba Álvaro.
- Si una tarea sube el arranque más de 1 s, se pregunta antes de cachear, repartir o cargar por proximidad.

## Batería de pruebas (obligatoria antes de dar por terminado cualquier cambio en `juego/`)

- **Por bloques.** `pruebas.bat cambios <bloques del SPEC>` (raíz del repo): unitarias, el bloque `humo`, esos bloques y
  los guiones de lo que has cambiado respecto a `main`. Es la que se pasa **durante el desarrollo, al terminar un cambio y
  antes de fusionar**. Los bloques (por zona y mecánica) están en `juego/pruebas/cobertura.txt`; si cambias a propósito una
  mecánica que afecta hacia atrás (salto, daño, cámara…), nombra los de todo lo que toca.
- **Ventana:** si cambia arte o niveles, `cambios` abre además una ventana del juego ≈ 1 min (cuenta órdenes de
  dibujo). `pruebas.bat rendimiento` mide además el percentil 99.
- **La batería completa (`pruebas.bat` a secas, ≈ 7 min) solo cuando Álvaro la pida expresamente.** Ni al terminar ni al
  fusionar. `pruebas.bat unitarias` (30 s), `pruebas.bat <guion|bloque>…` para iterar y `pruebas.bat extra` (fps, tiempos
  y atmósfera a ojo, solo cuando haga falta). Nada se da por terminado sin ver lo suyo en verde, o sin explicar a Álvaro
  cada fallo que quede.
- **La batería no debe volver a crecer:** una mecánica nueva añade sus comprobaciones al guion de su zona o a la unitaria de su tema, no un guion nuevo (solo si necesita una escena o configuración que ninguno tiene; se dice en el SPEC). Medidas, fps y capturas van a los manuales (`extra`). Presupuesto: batería completa ≤ 10 min.
- Cada mecánica nueva llega con su comprobación (unitaria o guion del piloto) y cada error con la prueba que lo habría
  cazado. Toda prueba nueva se valida **rompiendo el código a propósito** y viéndola fallar.
- Falla también con cualquier `ERROR` de Godot, con cualquier fuga de memoria al cerrar y, por `prueba_salud`,
  con un archivo del juego o del arte que no esté en su ficha de `ia/conocimiento/estructura/`.

## Arte

- **Presupuesto de triángulos por categoría** (protagonista 20.000 · jefe 18.000 · realeza 16.000 · común 12.000, tope
  duro y suelo del 85 %): tabla en `docs/biblia_arte.md`, datos en `juego/arte/presupuesto_triangulos.gd`, lo hace
  cumplir `prueba_salud`. Manos con dedos solo los Rumes.
- **Coste de rendimiento:** toda tarea de arte o de nivel sigue las directrices de ahorro de `arte_reglas.md` («Coste y
  ahorro»: superficies por modelo, órdenes de dibujo por punto de referencia, p99 < 16,7 ms) y declara su coste en el
  SPEC. Los topes los hacen cumplir `prueba_salud` y la pasada con ventana; no se suben sin preguntar a Álvaro.
- **Antes de modelar, animar o regenerar un `.glb`: `ia/conocimiento/estructura/arte_reglas.md`** (control de calidad
  y lecciones aprendidas). La fuente de verdad son los scripts de Python, nunca los `.glb`.
- Comandos de Blender y Godot: `ia/conocimiento/estructura/arte.md` y `herramientas.md`.

## Herramientas en este PC (Windows)

- Godot 4.7.2 portátil: `herramientas\godot\Godot_v4.7.2-stable_win64_console.exe` (consola, `--headless`).
- Blender 5.3: `C:\Program Files\Blender Foundation\Blender 5.3\blender.exe`. Git for Windows con LFS.
