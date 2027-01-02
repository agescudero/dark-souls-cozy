# Arquitectura y buenas prácticas del juego

Criterios para todo el código de `juego/`. Se decidieron en diciembre de 2026 tras revisar la demo entera y ya
están aplicados a lo hecho hasta entonces. Las reglas cortas están en `CLAUDE.md`; aquí está el porqué.

## 1. ¿Arquitectura hexagonal? No tal cual. Lo que sí se aplica

La hexagonal (puertos y adaptadores) protege un dominio de la infraestructura: la base de datos o la web se
pueden cambiar sin tocar las reglas de negocio. En un juego de acción, en cambio, el «dominio» es en gran parte
el propio motor: física, colisiones, animación y entrada se ejecutan 60 veces por segundo y están entrelazados.
Poner puertos delante de Godot obligaría a reimplementar o envolver el motor entero, y no hay a qué otro motor
cambiar.

De la hexagonal se conserva la idea útil: **separar las reglas puras del motor cuando sea barato**.

- **Reglas puras** (no saben nada del motor; se prueban con pruebas unitarias):
  - `Equipo` y `Pieza`: compatibilidad, velocidad, vida y maná del equipo;
  - `Medidas`: radios en «personajes»;
  - `Golpe`: los datos de un golpe.
  - Si una regla de juego se puede escribir sin nodos, va aquí.
- **Nodos del motor** (personajes, cámara, interfaz): usan esas reglas y se prueban con el piloto automático.

La arquitectura que sí encaja es la propia de Godot. Equivalencias con Spring:

| Godot | En Java/Spring | En este proyecto |
|---|---|---|
| Árbol de nodos y escenas (`.tscn`) | el contenedor y sus beans | `demo.tscn`, `jugador.tscn`... |
| Script adjunto a un nodo | una subclase del tipo del nodo | `Jugador extends Personaje extends CharacterBody3D` |
| Autoload | bean singleton | `Controles`, `Sonidos`, `Recursos`, `Arranque`, `IconosEntrada`, `Transicion` |
| Señal (`signal`) | evento / listener | `jugador.vida_cambiada`, `murio`, `sin_mana` |
| Resource | objeto de datos serializable | `Pieza` |
| RefCounted | objeto normal con recolección | `Animador`, `Fijador`, `Interaccion`, `Golpe`, `Equipo` |

### Regla de comunicación: «llamar hacia abajo, señales hacia arriba»

- **Hacia abajo:** un nodo llama directamente a lo que contiene o posee. El Jugador llama a su Animador y a su
  Fijador.
- **Hacia arriba:** un nodo avisa con una señal a quien le contiene o le observa, sin saber quién escucha. El
  Jugador emite `murio` y la Interfaz enseña «Has caído».
- **Entre hermanos:** señales, o un *contrato* común. Ejemplo: cualquier golpeable implementa
  `recibir_golpe(golpe)`.
- **Servicios globales:** autoloads (`Sonidos.reproducir(...)`) o grupos (`get_first_node_in_group(&"camara")`)
  con tipo y con comprobación de nulo. El nivel activo está en el grupo `mapa` (se apunta en `_enter_tree`, antes de
  cualquier `_ready`) y responde `zona_en(p)`: así los personajes saben su zona en la demo (`Nivel`) y en el tutorial
  (`NivelTutorial`) sin conocer el nivel (`Personaje.zona_en`).
- **Excepción aceptada:** el Jugador espera el fundido a negro de la Interfaz para reaparecer
  (`Interfaz.fundido`). Es la única llamada «hacia un lado» y está documentada en el código.

### Carpetas por dominio

```
juego/scripts/
├─ nucleo/       autoloads y utilidades: controles, sonidos, recursos, arranque, iconos de botón, efectos, medidas, capas
├─ personajes/   personaje (base), jugador + fijador + apariencia_jugador, enemigo, esqueleto, arquero, animador
├─ combate/      golpe (contrato y datos), bola_fuego, flecha
├─ equipo/       equipo (reglas), pieza (datos)
├─ escenario/    nivel, destructible, camara_iso
└─ interfaz/     interfaz
juego/pruebas/   batería: unitarias/, piloto/ (base del piloto), guiones/ (un archivo por guion)
```

El código de pruebas no vive en las escenas del juego. El piloto lo añade el autoload `Arranque` solo con
`-- --piloto`, así que `pruebas/` se puede dejar fuera de la versión que se publique.

## 2. Jerarquía de clases

### Personajes: herencia, porque comparten comportamiento

```
Personaje (CharacterBody3D) ─┬─ Jugador
                             ├─ Aldeano
                             ├─ Deambulante    (la realeza de la sala del trono: solo pasea)
                             └─ Enemigo ─┬─ Esqueleto      (con o sin escudo: un @export, no una subclase)
                                         ├─ Arquero
                                         └─ EsqueletoMago
```

El esqueleto sin escudo no es una subclase porque no trae comportamiento nuevo: solo le falta uno. Se resuelve con
la propiedad `con_escudo` y otra escena, igual que el equipo son datos.

**Zonas del nivel.** `Nivel.zona_en(p)` (función estática pura sobre la lista `ZONAS`) dice en qué zona cae un punto.
`Enemigo.zona` se fija en `_ready` y `en_mi_zona(p)` filtra perseguir, disparar y dar pasos. El aldeano hace lo mismo.
Es una regla de datos, sin nodos de límite ni áreas que mantener.

**Zonas pobladas** (tarea `guardar-armas`). Una zona **poblada** es la que tiene NPC no hostiles; en ellas rigen reglas
de convivencia (de momento, el caballero guarda las armas al entrar; vendrán más). Cada nivel declara las suyas con
`zona_poblada_en(p) -> bool` y entra en el grupo `nivel`: la demo, `Nivel.POBLADAS` (aldea y sala del trono); el tutorial,
ninguna. Quien necesite saberlo pregunta al nivel activo, no a `Nivel.zona_en()`, que mira los rectángulos de la
demo aunque se juegue otro nivel.

**Pasear por la zona.** `Personaje.punto_de_paseo()`, `paso_libre()` y `andar()` los comparten el aldeano y el
deambulante: elegir un destino al azar dentro de la zona, no salirse de ella ni caer por un borde, y acelerar o frenar
con suavidad. Estaban en `Aldeano`; al llegar el segundo que los necesitaba subieron a la base.

`Personaje` reúne lo que antes estaba copiado en el jugador y en los enemigos:

- el modelo y su `Animador`;
- la orientación (`mirada`, `orientar()`, `girar_hacia()`, `frente_visual()`);
- los empujes con frenada;
- `direccion_hacia()` y `cubre()`, lo que usan los escudos;
- `esperar()`.

`Enemigo` funciona como una clase abstracta: las subclases sobrescriben `_comportamiento()`, `_clips_accion()`...

Límite: **como mucho tres niveles de herencia**. Más allá, composición.

### Composición para repartir responsabilidades

Una clase grande se parte en **componentes**: objetos ayudantes (RefCounted) que la clase crea y llama.
`jugador.gd` tenía 1.088 líneas. Ahora:

- delega fijar enemigo en `Fijador`;
- delega su aspecto (piezas visibles, sombra) en `AparienciaJugador`;
- delega qué objeto tiene delante para interactuar (recoger, leer) en `Interaccion`;
- se queda con movimiento, estados y combate.

`Enemigo` delega el sigilo (desprevenido, vista, oído, alerta de grupo y calma) en `Vigilancia`; sus reglas sin
motor son clases puras con pruebas: `Percepcion` (cono, oído, ruido del caballero; funciones estáticas sin estado) y
`ConductaVistazos` (el reloj del vigía). La alerta de grupo recorre el grupo `enemigos` filtrando por `zona`: no hay
estado de alerta por zona en un `static var`.

**Criterio:** si un script pasa de ~600 líneas o mezcla dos temas que se pueden explicar por separado, se saca
un componente.

**Siguiente paso cuando crezca:** sacar cada estado (combo, caída, lanzar...) a su propio objeto (patrón
*State*). Hoy el `match estado` aún se lee bien.

### Equipo: datos, no jerarquía

Armas, armaduras y escudos **no** son subclases, porque hoy solo se diferencian en números: velocidad, vida,
maná, requisitos y si son cuerpo a cuerpo. Por eso:

- hay una sola clase de datos, `Pieza` (un Resource), con esos campos;
- el catálogo vive en `Equipo._crear_catalogo()`;
- añadir una pieza es añadir unas líneas al catálogo, sin crear una clase nueva.

Antes eran seis diccionarios paralelos (nombre, descripción, requisito, velocidad...) que había que tocar a la
vez.

**Cuándo sí crear una subclase** (p. ej. `Arma extends Pieza`): cuando una pieza traiga *comportamiento* propio,
como su tabla de golpes del combo o su ataque especial. Mientras, el comportamiento vive en el Jugador según el
arma puesta.

### Contratos sin interfaces: «golpeable»

GDScript no tiene interfaces. El contrato es por convención y está documentado en `Golpe`:

- todo lo que se puede golpear implementa `recibir_golpe(golpe: Golpe) -> StringName`;
- devuelve `Golpe.HERIDO`, `BLOQUEADO`, `PARRY` o `ESQUIVADO`;
- quien golpea construye un `Golpe` (origen, fuerza, daño, imbloqueable, daño a través del escudo...), lo
  entrega y reacciona al resultado.

Antes cada receptor tenía una firma distinta y quien golpeaba tenía que preguntar «¿eres un enemigo o una
vasija?».

### Contrato «reiniciables»: el mundo vuelve a su sitio sin recargar la escena

Al morir el caballero o al descansar en un memorial, `ReinicioMundo.ejecutar()` devuelve el mundo a su estado inicial
**en el sitio** (la escena no se recarga: el arranque tardaría ~5,5 s y rompería el mundo continuo). Todo lo que tenga
estado de encuentro (triggers, temporizadores, enemigos que empiezan dormidos, vasijas rotas) se apunta al grupo
`reiniciables` y atiende `reiniciar_mundo()`. Las reglas puras (quién se reinicia) están en `ReglasReinicio`.

## 3. Evitar la duplicación

- **Una sola vez cada cosa compartida:**
  - consultas de área: `Golpe.golpeables_en()`;
  - efectos: `Efectos.chispas/polvo/humo/onda/destello/sacudir/etiqueta`;
  - velocidad del tiempo: solo `Efectos.parada/poner_escala/camara_lenta` tocan `Engine.time_scale` (la escala vigente
    vive en `Recursos.escala_tiempo`: una parada en plena cámara lenta vuelve a ella, no a 1). La interfaz que tenga que
    ir a ritmo real usa tweens con `set_ignore_time_scale(true)`;
  - empujes y orientación: `Personaje`;
  - capas de colisión: `Capas`;
  - radios: `Medidas`;
  - variantes de un modelo (el aliado azul, los cuerpos apagados del tutorial): *override* de material en Godot, con
    copias del material (los cuerpos las comparten vía `Recursos`); el `.glb` no se toca (`Aliado`, `CuerpoCaido`);
  - decorado por código: clases sin estado con una función por pieza que devuelve un `Node3D` (`DecoradoTutorial`,
    `Geometria`); la colisión la pone el nivel con sus datos, no la pieza.
- **Los personajes chocan con una cápsula** (`CapsuleShape3D` en su `.tscn`), nunca con un cilindro: el motor es Godot
  Physics (`physics/3d/physics_engine` sin fijar, es decir, «DEFAULT»), y su `CylinderShape3D` tiene fallos conocidos (el
  canto de la base se engancha en las aristas de las mallas de triángulos y el personaje gira pero no avanza, o «flota»
  apoyado en una arista que la física da por pared). Visto al bajar del puente del tutorial (tarea `error-puente`, guion
  `tutorial_puente`). El escenario estático sí puede usar cilindros (troncos, columnas).
- **Nada de números mágicos de capas:** `Capas.ENEMIGOS`, no `16`. Los nombres también están en `project.godot`.
- **Constantes de diseño en un solo sitio**, con nombre y comentario: `Equipo.VELOCIDAD_BASE`,
  `Jugador.CAIDA_DANO`, tablas como `Jugador.COMBO`.
- **Antes de copiar un bloque**, búscale casa en `Personaje`, `Efectos`, `Golpe` o un componente. La segunda
  copia ya es una señal de alarma.

## 4. Memoria y estabilidad (evitar cuelgues y fugas)

En Java la memoria la limpia el recolector. En Godot hay dos mundos:

- **Nodos:** se liberan **solo** si alguien los borra con `queue_free()`. Un nodo olvidado vive para siempre. Si
  además está fuera del árbol, es un «huérfano».
- **RefCounted y Resource:** se liberan solos cuando nadie los referencia, como en Java, salvo que haya ciclos
  de referencias.

Reglas:

1. **Todo lo que se crea en tiempo de juego tiene caducidad.** Partículas, trozos, flechas, bolas, ondas: se
   borran solos al terminar (`finished.connect(queue_free)` o un tween que acaba en `queue_free`). La prueba
   `memoria` lo vigila: tras una ráfaga de efectos, el número de nodos vuelve al de partida y no hay huérfanos.
2. **Lo que no cambia se crea una vez y se comparte.** Mallas, materiales y formas de consulta van al autoload
   `Recursos` (`Recursos.obtener(clave, crear)`), no uno nuevo por chispa o por fotograma. La prueba `memoria`
   comprueba que la caché no crece al repetir efectos.
3. **Nada de estado mutable en variables estáticas** (`static var`):
   - **Por qué:** un script con estado estático que se usa desde la escena no se libera al cerrar el juego,
     Godot avisa de fugas que taparían las de verdad, y el estado sobrevive a reiniciar la escena apuntando a
     nodos borrados.
   - **Dónde va en su lugar:** en un autoload.
   - **Excepciones permitidas y comentadas:**
     - datos que no cambian, calculados una vez (`Equipo.CATALOGO`);
     - `Esqueleto._turno`, que se suelta en `_exit_tree`;
     - `BolaFuego.registro`, que tiene tope;
     - la infraestructura de pruebas.
4. **Esperas: `await esperar(s)`** (de `Personaje`), no `await get_tree().create_timer(s).timeout`. La espera
   se congela con la pausa y muere con el personaje. Con el temporizador del árbol, un esqueleto muerto se
   rearmaba con el menú de pausa abierto: lo caza la prueba `memoria`.
   - **Medir duraciones: `Recursos.ahora_ms()`**, no `Time.get_ticks_msec()`: en las pruebas el reloj es simulado.
   - **Nada de GDScript en hilos** (`WorkerThreadPool`, `Thread`) en el juego: cerraba el motor al montar el relieve.
5. **Referencias a nodos que pueden desaparecer:** `is_instance_valid()` antes de usarlas (el fijado, el
   objetivo de la bola de fuego).
6. **Cerrar el juego con `Sonidos.salir()`.** Sigue cuatro pasos:
   1. pausa el juego y deja de aceptar sonidos nuevos;
   2. corta los que suenan;
   3. descarga la escena con el motor aún entero;
   4. cierra.

   Hubo dos fallos intermitentes que solo aparecían con la batería entera:
   - un esqueleto o un mago pedía un sonido durante la espera de cierre y quedaba a medias (fuga);
   - la escena se liberaba con algunos servidores del motor ya apagados (cierre brusco).
7. **La batería falla con cualquier aviso de fuga al cerrar** («leaked») y con cualquier `ERROR` de Godot.
8. **Dos fugas de scripts que no se ven en el código** (salieron con el escenario nuevo):
   - **Dos scripts que se nombran el uno al otro** (`Nivel` usaba `Decorado` y `Decorado` usaba `Nivel`) no se
     liberan al cerrar. Lo común va a un tercero que no nombra a ninguno (`Geometria`), o se pasa como argumento.
   - **Recursos en constantes con `preload`** en scripts con `class_name` (sombreadores, texturas): Godot cuenta las
     fugas antes de soltar el script. Se cargan en variables del nodo (`var _ruido: Texture2D = load(...)`).
9. **Materiales superpuestos temporales (`material_overlay`), siempre con `Efectos._superponer()`.** Pone el
   material, devuelve la función que lo quita al acabar el efecto y, si la malla sale del árbol antes (se recarga o
   se cierra la escena), se lo quita en ese momento. Si se descarga la escena en mitad del efecto, el material moría
   antes que la instancia de la malla en el servidor de render y el de `--headless` daba
   `ERROR: Parameter "material" is null` (tarea `fallo-memoria-materiales`; lo caza el guion `recarga_efectos`).

## 5. Tipado

- **Variables, parámetros y retornos siempre con tipo.** Es obligatorio: en `project.godot`, declarar sin tipo
  (`untyped_declaration`) es un **error de compilación**, y una prueba unitaria comprueba que sigue así.
- Los bucles sobre listas sin tipo llevan el tipo del elemento: `for p: Pieza in lista`.
- Las llamadas por contrato (`c.recibir_golpe(g)` sobre un `Node`) son la única llamada «sin tipo» aceptada.

## 6. Estrategia de pruebas

Pirámide, como en Java:

| Nivel | Qué | Dónde | Coste |
|---|---|---|---|
| Unitarias | reglas puras (Equipo, Pieza, Medidas) y salud del proyecto (todo compila con tipos, escenas sin código de pruebas, controles, sonidos) | `pruebas/unitarias/prueba_*.gd` | 1 s |
| De juego (integración) | la demo de verdad, sin ventana, jugada por el piloto automático; un guion por mecánica | `pruebas/guiones/<nombre>.gd` | ~50 s (4 a la vez) |
| Memoria | nodos, huérfanos, caché, esperas con pausa y recarga | guion `memoria` | incluido |
| Arte | holguras de las animaciones | `comprobar_choques.py` (Blender) | aparte |

- **Regla:** nada se da por terminado sin `pruebas.bat cambios <bloques>` en verde (la batería completa, solo cuando la pide Álvaro).
  Así la duración no crece con el número de guiones: cada cambio paga solo los que le tocan. Cada mecánica llega con su prueba y cada
  error con la prueba que lo habría cazado.
- **Toda prueba nueva se valida rompiéndola:** se estropea el código a propósito y se comprueba que falla. Una
  prueba que nunca ha fallado no ha demostrado nada.
- **Cuanto más lógica pura, más pruebas unitarias.** Si una regla se puede sacar del nodo a una clase pura, se
  saca y se prueba en milisegundos.
- **Guiones robustos:**
  - no dependen del azar de la IA (fijar `_t_paciencia`, desactivar a los que no participan);
  - no dependen de lo que haya hecho un paso anterior (comprobar y preparar el estado);
  - aíslan a los enemigos con `_apartar()`.
- **Los guiones se descubren solos:** basta con crear `pruebas/guiones/<nombre>.gd`, que extienda
  `res://pruebas/piloto/piloto.gd` e implemente `guion()`.

## 7. Mundo continuo

Norma de todo el proyecto (decidida con Álvaro en la tarea `t2-mundo-continuo`):

1. El juego se presenta como **un único escenario**: ir de una zona a otra es andar. Nada de fundidos, pantallas de
   carga ni `change_scene_*` entre zonas.
2. Una zona nueva es un **tramo** de una escena continua, no una escena aparte: datos puros (`Mapa…`), constructor
   (`Tramo…`) y desplazamiento en el mundo. Dentro trabaja en sus coordenadas locales.
3. Un tramo **no nombra a otro**: lo que necesite de sus vecinos (qué es pisable, alturas) se lo da el compositor
   (`NivelPorTramos`). Así, más adelante, se podrá construir y borrar por proximidad sin reescribirlo. Las secuencias de
   un tramo cuelgan de su nodo.
4. Se cargan **por proximidad** (`carga-por-proximidad`): al arrancar, solo los cercanos; los demás, a trozos mientras
   se juega (`MontajeTramos`), y no se borran. Cada tramo declara sus `pasos()` de montaje y sus `recursos()`, y no
   supone que los demás estén montados (quien los necesite, `NivelPorTramos.asegurar()`).
   El relieve, el suelo y el reparto del bosque van **horneados** (aprobado en `arranque-suelo`): `hornear.bat` tras
   cambiar un mapa o un constructor.
5. **Excepciones admitidas:** menú de inicio → partida, «Reiniciar» y, temporalmente, «Continuará…» → demo. Cualquier
   otra la aprueba Álvaro.
6. No hay checkpoints: se reaparece en el **último memorial formado o descansado** (`EstadoJuego.memorial_activo`) o, antes del primero, al inicio del nivel.
7. Un tramo tiene que poder **dormirse** (oculto y sin procesar) sin romper nada: lo que deba seguir vivo al alejarse (lo que acompaña al caballero) cuelga del nivel, y lo global que coja (cámara, niebla, luz ambiente) lo suelta al irse el caballero.

**Componer, no heredar.** El nivel *tiene* tramos (un contenedor de objetos, cada uno con su propio origen: al nodo se
le da una posición y sus hijos se colocan respecto a él). La herencia queda para el comportamiento común (`Tramo`,
`NivelPorTramos`), como una clase abstracta de Java.
