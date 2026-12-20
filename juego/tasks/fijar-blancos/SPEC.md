# Fijar blancos que no son enemigos: contrato «fijable» y `CristalDrazgo`

- **Tarea:** `fijar-blancos`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-20 · **Última revisión:** 2026-12-20

## Petición original

> El fijado sirve también para blancos que no son enemigos, y un cristal drazgo que solo se rompe con fuego. Lee
> docs/niveles/tutorial_04_prompt.md §5.3, §5.4 y ⑧. Fichas: camara_y_fijado, proyectiles, combate_ataque.
> (Alcance, comprobaciones y «hecha cuando» de la petición: recogidos abajo, sin cambios.)

## Resumen

Se generaliza el fijado con un contrato «fijable» (como el de golpeable) para que `Fijador` y `BolaFuego` trabajen con
cualquier `Node3D` que lo cumpla, no solo con `Enemigo`. Sobre él se construye `CristalDrazgo`: un cristal flotante que
solo rompe el fuego del bastón, que rebota el acero y que hay que **fijar** para acertarlo si está alto. Es la fase F3 del
tutorial 04; los cristales se colocan en el nivel en tareas posteriores (F4, F6). Aquí solo hay contrato, cristal, una
escena de muestra y el guion `fijar_cristal`.

## Experiencia de juego buscada

- Fijo el cristal alto y la bola sube hasta él; sin fijar, la bola corre a ras de suelo, revienta contra el plinto y el
  cristal apenas parpadea: el jugador aprende que **fijar es la solución** sin ningún texto.
- Con la espada, el cristal no cede: rebota (el caballero retrocede) y salen chispas cobalto.
- Fijado, el cristal «responde»: late más rápido, saca un aro cobalto y su zumbido sube 3 dB. Al romperse, fogonazo,
  pausa de golpe y esquirlas que se deshacen.

## Alcance

- **Incluye:**
  - Contrato «fijable»: `punto_fijado() -> Vector3`, `se_puede_fijar() -> bool`, `alcance_fijado: float`, grupo `&"fijables"`.
  - `Enemigo` lo cumple; `Fijador` y `BolaFuego` pasan a `Node3D` con el contrato; `Jugador.fijado` pasa a `Node3D`.
  - `CristalDrazgo` (`cristal_drazgo.tscn` + script), con modelo provisional.
  - Escena de muestra `muestra_cristal.tscn` (F6) con los dos cristales de §5.4.
  - Guion `fijar_cristal` y ajustes de las pruebas existentes que lo necesiten.
- **No incluye:** el modelo final (llega con `kit-drazgo-sello`), hilos, puerta, sello, texto, pistas, maná del tutorial,
  atuendos, vista arcana, el nivel del tutorial 04 y sus beats. `Devolucion` no cambia (sigue buscando solo enemigos).
  Tampoco se hace fijable ninguna otra cosa (vasijas, aldeanos…).

## Diseño

### Contrato «fijable» (como `recibir_golpe` en «golpeable»)

| Miembro | Tipo | Quién lo da |
|---|---|---|
| `punto_fijado()` | `Vector3` | `Enemigo` ya lo tiene (pies + 0,6 m); el cristal, su centro |
| `se_puede_fijar()` | `bool` | `Enemigo`: `esta_vivo()`; el cristal: no roto |
| `alcance_fijado` | `float` (0 = el del caballero, 9 m) | `Enemigo` ya lo exporta (jefe 20 m) |
| grupo `&"fijables"` | — | se une en `_ready`, además de `&"enemigos"` en el caso de `Enemigo` |

Extras **opcionales** que `Fijador` lee si existen (decisión de Claude, para no atar el contrato a los cristales):
- propiedad `altura_marca: float` (m sobre `global_position` donde va la ▼; por defecto `Fijador.ALTURA_MARCA` 1,45; el
  cristal pone su centro + 0,6 m);
- método `marcar_fijado(fijado: bool)` (se llama al fijarlo y al soltarlo).

### Cambios en `Fijador`, `Jugador`, `BolaFuego`

- `Fijador.objetivo: Node3D`; `a_tiro()` recorre el grupo `&"fijables"` (devuelve `Array[Node3D]`), filtra por
  `se_puede_fijar()` y por `alcance_de(n)`: se lee `n.alcance_fijado`. `mas_cercano()` y `siguiente()` igual, tipados a
  `Node3D`. La penalización a la espalda (×1,6) y el radio de refijar no cambian. Donde hoy dice `esta_vivo()`, `se_puede_fijar()`.
- El fijado cambia → `Fijador` llama a `marcar_fijado(false)` al anterior y `marcar_fijado(true)` al nuevo (si tienen el
  método). Al soltarse por cualquier motivo (alejarse, caído, destruido, `fijado = null` desde guiones) también se
  desmarca: la fuente única es el setter de `objetivo`.
- `Jugador.fijado: Node3D`. `_soltar_bola()` usa `se_puede_fijar()` en lugar de `esta_vivo()`. `_mirar_fijado()` usa solo
  `global_position` (orientación plana): sin cambios. `devolver_proyectil` compara `e == _j.fijado`: sin cambios.
- `BolaFuego._objetivo: Node3D`, `lanzar(..., objetivo: Node3D, ...)`; la persecución usa `se_puede_fijar()`.
- `CamaraIso` lee `fijado` como `Node3D` y solo usa x, z: un cristal alto no mueve la altura del encuadre. Sin cambios.
- **Se mantienen:** jefe a 20 m, resto a 9 m, lo de la espalda cuenta ×1,6, `Devolucion` sin tocar.

### `BolaFuego` y el cristal

- El cristal es golpeable. Capa nueva **`Capas.CRISTALES := 128`** (capa 8, «cristales»), incluida en `Capas.GOLPEABLES` y,
  por tanto, en `BolaFuego.MASCARA`; hay que nombrarla en `project.godot` (`layer_names`). No se reutiliza `DESTRUCTIBLES`
  porque hay código que asume que lo que está en esa capa es un `Destructible`.
- Para saber «es una bola del bastón» se añade `Golpe.TIPO_BOLA := &"bola"`, que pone `BolaFuego._explotar()` en el golpe
  de la bola propia (la devuelta sigue con `TIPO_BOLA_DEVUELTA`, que también rompe: es fuego del caballero). Un golpe de
  la bola hostil no llega al cristal (su máscara no incluye la capa).
- **Impacto y explosión:** la bola explota al chocar con el cristal (rayo) o cerca (radio 1,5 m); en ambos casos entra por
  `recibir_golpe` y rompe. Por eso «el bajo se rompe aunque no lo fije»: la bola sin fijar sale a 0,35 m del suelo, choca
  con la pila bajo el cristal y su explosión (1,5 m) lo alcanza. El alto, a 3,6 m, queda fuera de ese radio.
- `Enemigo.ruido_en` y sonidos de la explosión: sin cambios.

### `CristalDrazgo` (`juego/scripts/escenario/cristal_drazgo.gd`, `juego/escenas/cristal_drazgo.tscn`)

`StaticBody3D` en capa `CRISTALES`, grupo `&"fijables"`. Cumple el contrato y «golpeable».

- **Exporta:** `escala` (1,0), `altura_centro` (m del suelo al centro; el nodo se coloca en el suelo y el modelo flota),
  `alcance_fijado` (14 m), `interactuable: bool` + `texto_clave` (para ③; si es `true` crea un `Interactuable` hijo y
  reenvía su señal a `examinado`), `periodo_pulso` (2,0 s; ver tabla).
- **Métodos:** `intensificar()` (brillo ×1,6, pulso 1,0 s, zumbido +3 dB, hilo ×1,5: el hilo no existe aún, queda el
  gancho `hilo_intensidad`), `marcar_fijado(bool)` (aro cobalto de 0,9 m, pulso 0,8 s, zumbido +3 dB), `parpadear()`
  (un destello corto de la luz, sin texto; lo usa la explosión que no llega), `romper()`.
- **Señales:** `roto`, `examinado(quien)`, `golpeado_con_acero`.
- **`recibir_golpe(golpe)`:** bola del bastón (`TIPO_BOLA` o `TIPO_BOLA_DEVUELTA`) → `romper()` y devuelve `Golpe.HERIDO`;
  cualquier otra cosa (espada, estocada, onda de la caída) → chispas cobalto, `golpeado_con_acero.emit()` y devuelve
  **`Golpe.BLOQUEADO`** (decisión de Claude: así `Jugador._aplicar_golpe()` ya hace `_rebotar()` y el caballero rebota,
  sin tocar el jugador; la petición hablaba de `&"rebote"`, que no existe y habría que inventar). Roto: devuelve `ESQUIVADO`.
- **`romper()`:** `se_puede_fijar()` pasa a `false` (el `Fijador` suelta el foco), se desmarca, fogonazo cobalto con luz
  breve, `Efectos.parada(…, 0.08)` y sacudida suave, 6–10 esquirlas con física (capa `ESCOMBROS`, se encogen y se
  borran en ≤ 1,5 s con `queue_free`), sonido, emite `roto`, y se libera. Más pequeño cuanto menor `escala`.
- **Aspecto (provisional):** bipirámide de 8 caras, núcleo #2A55FF con emisión y aristas #8FB0FF; gira 20°/s y sube y baja
  3 cm cada 2,4 s; luz cobalto de 4–6 m de alcance sin sombra; nada blanco. Zumbido: sonido en bucle posicional de radio
  10 m (usa un sonido existente o uno provisional; el definitivo llega con la tarea del sello). Mallas y materiales por
  `Recursos.obtener()`. El modelo de Blender (§5.4) **no** se hace aquí: se sustituirá por el de `kit-drazgo-sello`, así que
  el script no debe depender de la forma, solo de un nodo `Modelo` y del radio de choque.
- **Choque:** esfera de radio 0,6 m × `escala` centrada en `altura_centro` (para el rayo y la explosión). No bloquea
  el paso del caballero (capa propia, que `Jugador` no usa de máscara).

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Cristal de la pila: escala / centro / alcance de fijado | ×1,25 / 1,3 m / 12 m | sí | `@export` en la escena de muestra |
| Cristales de la sala: escala / centro / alcance | ×1,0 / 3,6 m / 14 m | sí | idem |
| Pulso normal / fijado / intensificado | 2,0 s / 0,8 s / 1,0 s (brillo ×1,6) | sí | `CristalDrazgo` (constantes) |
| Zumbido: radio / subida al fijar | 10 m / +3 dB | sí | idem |
| Aro de fijado | cobalto, 0,9 m | sí | idem |
| Giro / flotación | 20°/s / ±3 cm cada 2,4 s | sí | idem |
| Radio de choque | 0,6 m × escala | sí | idem |
| Capa nueva | `Capas.CRISTALES = 128` | no | `Capas`, `project.godot` |

### Escena de muestra (F6)

`juego/escenas/muestra_cristal.tscn` + `scripts/escenario/muestra_cristal.gd` (misma idea que `muestra_drazgo`: suelo
llano, luz nocturna, caballero con espada y bastón, maná lleno). Contiene:
- una **pila** (cilindro/bloque provisional de 1,0 m con colisión) y, sobre ella, el cristal bajo (×1,25, centro a 1,3 m,
  `interactuable`, alcance 12 m);
- un **pedestal** (plinto de 2,4 × 2,4 × 1,3 m, con colisión) con una columna (radio 0,35 m hasta 3,0 m) y, sobre él,
  el cristal alto (×1,0, centro a 3,6 m, alcance 14 m). Las medidas son las de §5.4/§7 del prompt.
- Un esqueleto inmóvil a 6 m (opcional, para ver que el fijado sigue valiendo para enemigos y que `siguiente()` salta
  entre un enemigo y un cristal).

`Arranque` enruta el guion `fijar_cristal` a esta escena (hoy solo enruta por prefijo `muestra_` / `muestra_mago_`:
añadir una constante `ESCENA_MUESTRA_CRISTAL` y la condición).

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Representación del contrato | Grupo + métodos por «duck typing» (como golpeable) | Clase base `Fijable`: forzaría herencia en `Enemigo` y `CristalDrazgo` (regla de herencia mínima) | Álvaro (petición) |
| Resultado de la espada | `Golpe.BLOQUEADO` (reusa el rebote del caballero) | `&"rebote"` nuevo: habría que enseñar a `Jugador` un resultado más | Claude |
| Capa del cristal | `Capas.CRISTALES` (128), dentro de `GOLPEABLES` | Reusar `DESTRUCTIBLES`: hay código que asume `Destructible` | Claude |
| Identificar la bola | `Golpe.TIPO_BOLA` | Mirar `golpe.fuerza`/`dano`: frágil | Claude |
| Altura de la ▼ | propiedad opcional `altura_marca` | Subir la ▼ de todos: cambiaría el aspecto de los enemigos | Claude |
| Escena de muestra | Nueva `muestra_cristal.tscn` | Añadirlo a `muestra_drazgo`: mezcla temas y pesa | Claude |
| Nombre del guion | `fijar_cristal` (pedido) + ruta en `Arranque` | `muestra_cristal`: sería más natural pero no es lo pedido | Álvaro |
| Cristal roto | `queue_free` | Dejarlo oculto: el nivel recibirá la señal `roto` y no necesita el nodo | Claude |

## Impacto en lo existente

- `Jugador.fijado` pasa de `Enemigo` a `Node3D`: revisar los usos (`tutorial_combate`, `curarse`, secuencias que ponen
  `fijado = null`, cámara) — todos comparan, leen posición o anulan; ninguno asume métodos de `Enemigo` salvo
  `_soltar_bola` (`esta_vivo()`, que cambia a `se_puede_fijar()`). Los guiones del piloto que lean `jugador.fijado`
  como `Enemigo` se tiparán a `Node3D`.
- Guion `muestra_mago_vuelo`: llama a `alcance_de(Enemigo)` (sigue valiendo: el parámetro pasa a `Node3D`).
- **Posible lío al fijar con cristal cerca:** `mas_cercano()` compite con enemigos; un cristal a 12–14 m solo se fija
  si no hay enemigos más cerca y delante. Aceptado: en el tutorial 04 no hay enemigos en la sala del sello.
- **Línea de tiro (§⑧, «desde cualquier punto pasa por encima del plinto»):** la bola sale a ~1 m de altura. Con el
  caballero pegado al plinto (cápsula de 0,3 m de radio, a 0,3 m del borde) la línea hacia el centro a 3,6 m queda a
  ~1,5 m en el borde del plinto (1,3 m): pasa, con poco margen. El guion lo mide en el punto más cercano posible; si
  roza, se sube el origen de la bola fijada o se avisa a Álvaro (no se cambia el diseño del plinto aquí).
- Alcance de la bola: 14 m; el cristal alto se fija a 14 m, así que a máxima distancia la bola puede apagarse al
  límite. Con el radio de explosión (1,5 m) aún lo rompe; el guion lo comprueba a 13,5 m de distancia horizontal.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/scripts/personajes/fijador.gd` | `objetivo: Node3D`, `a_tiro()` por grupo, `se_puede_fijar()`, `altura_marca`, `marcar_fijado()`, `alcance_de(Node3D)` |
| `juego/scripts/personajes/jugador.gd` | `fijado: Node3D`; `_soltar_bola()` |
| `juego/scripts/personajes/enemigo.gd` | grupo `&"fijables"` en `_ready`, `se_puede_fijar()` |
| `juego/scripts/combate/bola_fuego.gd` | `_objetivo: Node3D`, `lanzar()`, persecución; `TIPO_BOLA` en `_explotar()` |
| `juego/scripts/combate/golpe.gd` | `TIPO_BOLA` |
| `juego/scripts/nucleo/capas.gd`, `juego/project.godot` | `CRISTALES`, en `GOLPEABLES`, nombre de capa |
| `juego/scripts/escenario/cristal_drazgo.gd` + `juego/escenas/cristal_drazgo.tscn` | nuevos |
| `juego/scripts/escenario/muestra_cristal.gd` + `juego/escenas/muestra_cristal.tscn` | nuevos |
| `juego/scripts/nucleo/arranque.gd` | ruta del guion `fijar_cristal` |
| `juego/pruebas/guiones/fijar_cristal.gd` | nuevo |
| `juego/pruebas/cobertura.txt` | filas para los archivos nuevos y el guion |
| `ia/conocimiento/…` | ver «Conocimiento» |

## Conocimiento

- **Leer para implementar:** `mecanicas/camara_y_fijado.md`, `mecanicas/proyectiles.md`, `mecanicas/combate_ataque.md`,
  `estructura/jugador.md` (`Fijador`), `estructura/combate.md` (`BolaFuego`, `Golpe`), `estructura/pruebas.md`,
  `estructura/escenario_objetos.md` (muestras), `estructura/nucleo.md` (`Capas`, `Arranque`).
  `docs/niveles/tutorial_04_prompt.md` §5.3, §5.4, ⑧ y §7 (valores).
- **Actualizar o crear al terminar:** `camara_y_fijado` (se fijan también blancos no enemigos; alcance por blanco),
  `proyectiles` (la bola rompe cristales por impacto o explosión), `combate_ataque` (contrato «golpeable» con un
  objeto que rebota el acero), una ficha de mecánica nueva `cristal_drazgo.md` (+ `mecanicas/INDICE.md`),
  `estructura/jugador.md` (`Fijador`), `combate.md` (`BolaFuego`, `Golpe.TIPO_BOLA`), `escenario_objetos.md`
  (`CristalDrazgo`, `muestra_cristal`), `nucleo.md` (`Capas.CRISTALES`, `Arranque`), `pruebas.md` (guion `fijar_cristal`).
  Palabras clave: fijable, cristal, blanco, fijar cristal. Todo archivo nuevo, en su ficha (`prueba_conocimiento`).
- **Corregido durante el refinado:** nada (las fichas coinciden con el código leído).

## Arte y sonido

- Modelo provisional (bipirámide con emisión), sin Blender: malla procedural en Godot. Presupuesto de triángulos: no
  aplica (no es personaje). El de verdad, en `kit-drazgo-sello`.
- Sonido: zumbido en bucle (+3 dB al fijar), tintineo al rebotar el acero, estallido al romper. Si no hay sonidos
  adecuados en `Sonidos`, usar los más cercanos existentes y dejarlo anotado.
- Aro de fijado: malla de toro/anillo plano cobalto emisivo, de 0,9 m, en el centro del cristal, encarado a la cámara.

## Plan de implementación

1. Prueba unitaria/guion que fallan: contrato (el jefe a 20 m, el resto a 9 m, espalda ×1,6) con el código actual como
   referencia; después `Capas`, `Golpe.TIPO_BOLA`.
2. Refactor del contrato: `Enemigo` (grupo, `se_puede_fijar`), `Fijador`, `Jugador.fijado`, `BolaFuego`. `pruebas.bat zoom
   combate lateral muestra_mago_vuelo` en verde antes de seguir (nada cambia para el jugador).
3. `CristalDrazgo` (escena y script, sin muestra aún) + prueba de `recibir_golpe` (bola rompe, espada no).
4. Escena de muestra, `Arranque` y guion `fijar_cristal`.
5. Romper a propósito para validar las pruebas (ver «Pruebas»).
6. Captura/GIF de la muestra para Álvaro (fijar el alto, bola, rotura; espada rebotando).
7. Actualizar el conocimiento (fichas de la sección «Conocimiento» e índices) y `cobertura.txt`.
8. `pruebas.bat cambios` en verde.

## Criterios de aceptación

- [x] **CA1** — `Fijador` fija a un jefe a 20 m y a un esqueleto a 9 m (no a 10 m); lo de la espalda cuenta ×1,6 (el de la espalda a 6 m pierde frente al de delante a 8 m). · *Guion `muestra_mago_vuelo`, `combate`, `lateral`, `zoom` (existentes) y comprobaciones en `fijar_cristal`*
- [x] **CA2** — La devolución no cambia (el parry devuelve al fijado/al más cercano enemigo). · *`prueba_devolucion` y guiones `bloqueo_fuego`, `muestra_mago_devolver`*
- [x] **CA3** — El cristal alto (3,6 m) se fija desde cualquier punto de la muestra (8 puntos alrededor, incluido el más pegado al plinto) y la bola le llega y lo rompe. · *Guion `fijar_cristal`*
- [x] **CA4** — Sin fijar, la bola revienta contra el plinto, el cristal alto no se rompe y solo parpadea. · *Guion `fijar_cristal`*
- [x] **CA5** — Con la espada (golpe y estocada), el cristal bajo no se rompe, rebota al caballero y emite `golpeado_con_acero`. · *Guion `fijar_cristal`*
- [x] **CA6** — El cristal bajo se rompe con la bola sin fijar. · *Guion `fijar_cristal`*
- [x] **CA7** — Fijado, el cristal pulsa cada 0,8 s, muestra el aro y sube el zumbido 3 dB; al soltar, vuelve. `intensificar()` pone 1,0 s y brillo ×1,6. · *Guion `fijar_cristal` (lee las propiedades)*
- [x] **CA8** — Al romperse: `roto` una sola vez, deja de ser fijable, el `Fijador` suelta el foco, las esquirlas se borran solas y no queda memoria colgada. · *Guion `fijar_cristal` + fuga de memoria al cerrar*
- [ ] **CA9** — Lo que se ve es correcto (modelo provisional, aro, rotura, rebote). · *Captura/GIF; lo valida Álvaro* (capturas: `recursos/alto_fijado.png`, `recursos/espada_rebota.png`; falta la validación de Álvaro)
- [x] **CA10** — Ningún `ERROR` de Godot y `pruebas.bat cambios` en verde. · *Batería*

## Pruebas

- Nuevo guion `fijar_cristal` (escena de muestra, `Controles.forzado`). Se valida **rompiendo a propósito**: quitar el
  grupo `&"fijables"` del cristal (CA3 falla), no incluir `CRISTALES` en `GOLPEABLES` (CA5/CA6 fallan), devolver
  `HERIDO` a la espada (CA5), quitar la rama del radio de explosión (CA6), no desmarcar al soltar (CA7).
- Ampliar `muestra_mago_vuelo`/`combate`/`lateral`/`zoom` solo si sus tipos `Enemigo` ya no compilan.
- Unitaria nueva `prueba_fijable`: función pura que ordena candidatos (distancia × penalización a la espalda) si se
  extrae de `Fijador` para probarla sin escena; opcional, a juicio de quien implemente.
- `cobertura.txt`: filas para `cristal_drazgo`, `muestra_cristal` y el guion; `prueba_cobertura` lo exige.

## Riesgos

- `Jugador.fijado` tipado a `Node3D`: un guion antiguo que llame a un método de `Enemigo` sobre él no compilará (con el
  tipado estricto se ve enseguida).
- Físicas: capa nueva y esferas pequeñas: el rayo de la bola puede «saltarse» el cristal si va rápido; la explosión por
  radio lo cubre.
- La línea de tiro al lado del plinto es ajustada (ver «Impacto»).
- Los demás efectos (sonidos nuevos, modelo final) quedan para `kit-drazgo-sello` y F4/F6.

## Preguntas abiertas

- Ninguna que cambie lo que se construye. Valores por defecto aceptados: capa 128, `BLOQUEADO` como rebote, zumbido con
  un sonido provisional, guion `fijar_cristal` enrutado por `Arranque`.

## Historial

- 2026-12-20 — creada y aprobada por Álvaro.
- 2026-12-20 — implementada. Desviaciones: (1) la espada devuelve `BLOQUEADO`, como se decidió; (2) el parpadeo lo dispara `BolaFuego` con el método opcional `eco_explosion()` (≤ 6 m); (3) hallazgo: pegado al plinto (< ~0,9 m) la bola no llega al cristal alto; la muestra pone un anillo vedado de 0,9 m (muro invisible de capa LIMITES) y el nivel del tutorial 04 deberá hacer lo mismo; (4) no se añadió el esqueleto opcional de la muestra; (5) sonidos nuevos `cristal_zumbido` y `cristal_rompe` (provisionales sintetizados).
