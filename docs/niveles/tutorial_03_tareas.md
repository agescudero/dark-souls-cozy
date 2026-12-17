# Tutorial 03, «La cámara de la llama»: tareas

Reparto en tareas de `docs/niveles/tutorial_03_prompt.md` (la especificación) para el jefe final del tutorial, el mago negro. Cada tarea pasa por `/game-refine` → `/game-implement` → `/game-commit`. Lo de cada bloque de código se pega tal cual detrás de `/game-refine`.

## Recursos

Todos en `docs/niveles/`. Cada petición cita los suyos.

| Archivo | Para qué | Lo usan |
|---|---|---|
| `tutorial_03_prompt.md` | La especificación | todas |
| `tutorial_03_mapa.png`, `tutorial_03_nivel.json` | Mapa cenital y sus coordenadas | 2, 5, 7, 8 |
| `tutorial_03_fases.png` | Puestos, rutas y tiempos de cada fase | 4, 5, 6 |
| `tutorial_03_vistas.png` | Encuadre de combate y barra de vida | 2, 4, 6 |
| `tutorial_03_grabados.png`, `tutorial_03_grabados.json` | Los cinco grabados y sus vértices en metros | 3 |
| `tutorial_03_audio.md` | Sonidos que faltan | 8 |

Los `.svg` de las láminas están por si quieres retocarlas; ninguna tarea los necesita.

## Cómo se lanza

**Paso 0, una sola vez.** Las peticiones citan estos archivos y cada tarea sale de `main`, así que tienen que estar guardados en `main` antes de la primera. En Claude Code, en la carpeta principal: `/game-commit docs del tutorial 03`.

**Después, para cada tarea:**
1. `/game-refine `, un espacio, y pega el bloque entero. Su primera palabra ya es el nombre. Contesta «aprobado» cuando el SPEC te convenza.
2. `/game-implement <tarea>`, si quieres en una sesión nueva. Al acabar, comprueba jugando el «Hecha cuando».
3. `/game-commit <tarea>`.

## Orden y dependencias

| # | Tarea | Depende de | Tamaño | Al acabarla puedes… |
|---|---|---|---|---|
| 1 | `esperanza-enemigos` | — | S | ver a los esqueletos de la demo soltar esperanza |
| 2 | `t3-greybox` | — | M | andar de la sala del foso a la cámara, sin enemigos |
| 3 | `kit-drazgo-camara` (arte) | — (en paralelo) | M-L | ver los muros de 5 m y los grabados |
| 4 | `mago-negro-jefe` | — (en paralelo) | M-L | pelear con el mago suelto en una escena de muestra, con su barra |
| 5 | `t3-ritual-fase1` | 1, 2, 4 | L | interrumpir el ritual y jugar la fase 1 |
| 6 | `t3-fases-vuelo` | 5 | L | jugar la pelea entera |
| 7 | `t3-derrota-sombrero` | 6 | M | ganar, llevarte la túnica y salir |
| 8 | `t3-atmosfera` | 7 (y 3) | M | jugarlo de noche, con su luz y sus piedras |

**Por qué este orden:**
- **De la 1 a la 4 no dependen entre sí:** puedes lanzar varias a la vez, cada una en su sesión. La 3 es la única que abre Blender.
- **La 1 estaba pendiente** de la mecánica de poblados (`poblados_prompts.md`, tarea 2). Las probabilidades están decididas, pero no programadas: comprobado el 17-12-2026 en `main` y en las ramas de GitHub. La sala la necesita, y su petición de entonces se ha quedado vieja (los esqueletos de la demo ya no se rearman solos), así que aquí va actualizada. **Sustituye a aquella.**
- **La 4 va suelta de la cámara** para ajustar el vuelo, las bolas y la barra sin nueve esqueletos encima.
- **La 5 y la 6 son las grandes.** La 5 deja la pelea jugable hasta el 75 %; la 6 la completa. Si al refinar la 6 sale demasiado, pártela en «fases 2 y 3» y «fase 4».

---

## 1. `esperanza-enemigos`

```
esperanza-enemigos Los enemigos sueltan esperanza al morir, al azar. Es la economía ya decidida del juego y la va a necesitar la sala del jefe del tutorial 03. Lee las fichas curacion_y_esperanza y enemigos.

Antes de nada, comprueba si ya hay un sorteo de esperanza al morir un enemigo. A 17-12-2026 no lo había en main: si ahora existe, respeta sus valores y deja la tarea en lo que le falte de estas reglas.

Contexto: hoy solo dan esperanza las llamitas puestas a mano (LlamaEsperanza.soltar, en secuencia_foso, tramo_ruinas_arqueros, tramo_ruinas_combates y tutorial_combate; desvios_ruinas). Los esqueletos no se rearman solos (Enemigo.rearmarse = false): vuelven con el memorial o al morir el caballero.

Reglas:
- Cada tipo tiene una probabilidad exportada de soltar llamitas al morir: esqueleto sin escudo 25 %, con escudo 30 %, arquero 30 %, esqueleto mago 50 %. Jefes: 100 % y más de una (exporta también la cantidad, 1 por defecto).
- Seguro contra rachas: tras 4 muertes seguidas sin premio, la 5.ª suelta seguro. El contador es global, vive en EstadoJuego, no se pone a cero al morir y sí con «Reiniciar».
- Cada muerte sortea, aunque ese enemigo ya haya muerto antes y lo hayan revivido.
- Se puede activar y desactivar por enemigo. Activo en la demo. En el tutorial, apagado: sus llamitas fijas siguen igual (tramos 1 y 2). El tramo 3 lo encenderá en su sala.
- Las muertes de guion (Enemigo.morir_ya) no sortean ni cuentan para el seguro.
- La llamita aparece donde cae el enemigo; si cae en un sitio inaccesible (foso, vacío), en el punto pisable más cercano.
- El sorteo (probabilidad y seguro), en una clase pura con pruebas unitarias con semilla.
- Si es la primera llamita de la partida, sale su mensaje de siempre (EstadoJuego.esperanza_vista), también en la demo.

Casos límite: varias muertes a la vez con una bola de fuego (cada una sortea, en orden); un esqueleto que cae al vacío.

Fuera de alcance: perder la esperanza al morir.

Hecha cuando: en la demo mato esqueletos y de vez en cuando sueltan una llamita, nunca más de 4 seguidos sin premio; en los tramos 1 y 2 del tutorial todo sigue igual. Unitaria de la regla y un guion en la demo.
```

## 2. `t3-greybox`

```
t3-greybox Construye en greybox el tramo 3 del tutorial, «La cámara de la llama», como tramo nuevo del mundo continuo. Lee docs/niveles/tutorial_03_prompt.md §1, §2, §3 y los beats ①, ② y ⑩ de §4; mira docs/niveles/tutorial_03_mapa.png y docs/niveles/tutorial_03_vistas.png. Los datos están en docs/niveles/tutorial_03_nivel.json. Fichas: mundo_continuo y escenario_tramos.

Alcance:
- Tramo3 en NivelTutorial, desplazado (188, 0, −71), con MapaCamara (datos puros) y su prueba unitaria, como MapaRuinas. Comprueba la costura con la forma «salida» del tramo 2, que aquí acaba en (12, 43), que ni el bosque ni la ladera del tramo 2 invaden la cámara, y que la franja oeste (x < 13) no sale con el suelo del tramo 2 (§2, «Ojo con el dueño de las celdas»).
- Suelos y alturas de §2: pasillo a +8,5; escalinata de z = 35 a z = 29; cámara y salida a +10.
- Muros como cajas: 5 m al norte y al oeste, 1 m como mucho al sur y al este. Pila, columnas rotas, media columna, braseros y arco con las piezas del kit drazgo que ya existen.
- Zona t3_camara y un Marker3D por beat (T3_B01…T3_B10). Sin checkpoint nuevo: el punto de reaparición es el memorial de K, en la sala del foso, que ya existe y no se toca.
- El «Continuará…» pasa del tramo 2 (x = 122) al tramo 3: línea z = 5, de x = 18 a x = 22. Conserva esperanza y oro. Adapta los guiones que hoy llegan a ⑳ del tramo 2 (t2_recorrido, t2_foso_devolver, tutorial_ruinas, tutorial_memorial…).
- Deja un apagar() en el tramo 3 para los guiones que lo crucen probando otra cosa, como en el tramo 2.

Mide el arranque antes y después: si sube más de 1 s, pregúntame antes de optimizar.

Hecha cuando: abierta la puerta del foso, voy andando hasta ⑩ sin carga, sin costura y sin atascarme; desde ningún punto de la cámara me tapa un muro o un árbol; las cuatro esquinas se ven con el encuadre de combate de tutorial_03_vistas.png (ajústalo a mano en una captura: la cámara de duelo llega en t3-fases-vuelo). Guiones t3_recorrido y t3_limites, con fotos por beat en arte/previews/tutorial_03/greybox/.
```

## 3. `kit-drazgo-camara` (arte)

```
kit-drazgo-camara Las piezas monumentales de la arquitectura drazga, para la cámara del jefe del tutorial 03 y para lo que venga después. Lee docs/drazgos.md, la ficha arte_reglas y docs/niveles/tutorial_03_prompt.md §3 y §6; mira docs/niveles/tutorial_03_grabados.png y docs/niveles/tutorial_03_vistas.png.

Amplía arte/escenario/drazgo/ sin tocar las piezas que ya hay, con su mismo lenguaje (sillares enormes y biselados, friso de hojas, cuernos, la luna con la llama):
- muro_monumental_4 (4 × 1 × 5 m) con un campo liso de 3,2 × 2,0 m, y muro_monumental_2 (2 × 1 × 5 m) con un campo de 1,4 × 2,4 m. La base del campo, a 0,95 m del suelo. Remate roto e irregular: es viejo.
- Los cinco grabados, como piezas aparte que encajan en esos campos. Los vértices están en docs/niveles/tutorial_03_grabados.json, en metros, con el saliente de cada forma en centímetros: léelos y extrúyelos con un bisel pequeño, no los redibujes. Los motivos son provisionales: cambiar el JSON y regenerar tiene que bastar para cambiarlos.
- contrafuerte_monumental (1 × 1 × 5,4 m, con su cuerno) para las juntas y las esquinas; media_columna adosada (radio 0,45, alto 3,6 m).
- pila_ritual: radio 0,8, alto 0,8, con un nodo Fuego para la llama.
- circulo_ritual: inciso en el suelo, 6,4 m de diámetro, con diez lunas crecientes; se pisa, 1–2 cm de relieve. Las losas del kit se descartaron en t2-atmosfera porque parecían manchas: compruébalo pronto en el juego, de noche.

Primero, enséñame muro_monumental_4 con el grabado G3 desde la cámara del juego, de noche y con un brasero delante, y espera mi visto bueno. El relieve tiene que leerse a 14 m de alto visible: si no se lee, sube los salientes antes que la luz.

Presupuesto: ≤ 2.500 triángulos por pieza y ≤ 1.500 por grabado. Choque simple aparte, sin cilindros. Añádelas a KitDrazgo.PIEZAS y a la escena de muestra.

Hecha cuando: veo la hoja de vistas de las piezas nuevas y los cinco grabados colocados en la escena de muestra desde la cámara del juego, y doy el visto bueno.
```

## 4. `mago-negro-jefe`

```
mago-negro-jefe El mago negro como enemigo jefe: vuela, lanza, se aturde y cae, con su barra de vida. Suelto en una escena de muestra, sin esqueletos ni cámara del templo. Lee docs/niveles/tutorial_03_prompt.md §5.1, §5.2, §5.3, §5.8 y §7, y docs/mago_negro.md entero; mira docs/niveles/tutorial_03_fases.png y docs/niveles/tutorial_03_vistas.png. Fichas: enemigos, proyectiles, defensa, interfaz_y_controles. El modelo y los 16 clips ya están en juego/arte/mago_negro/: no toques los .glb.

Alcance:
- MagoNegro (extiende Enemigo) y mago_negro.tscn, con los métodos y señales de §5.2. Vuelo fluido con altura propia (Enemigo aplica gravedad siempre), clip según la dirección, y un aro naranja en el suelo debajo de él.
- FasesJefe (pura, con pruebas): 40 de vida, cuatro fases de 10, umbrales exactos, daño por tipo de golpe, tope de 5 por aturdimiento.
- Bola del jefe: alcance, daño y velocidad por bola; devuelta, persigue siempre a quien la lanzó y atraviesa a los esqueletos hiriéndolos. Las bolas del bastón y de los magos no cambian (arena y bloqueo_fuego en verde).
- Ráfaga de n bolas con 0,65 s de separación. Comprueba en un guion que las tres se pueden devolver seguidas (§7).
- Alcance de fijado por enemigo: 20 m para el jefe, 9 m para el resto.
- BarraJefe en Interfaz, genérica para futuros jefes.
- Clip de derrota con sus fotogramas de efectos y el cambio por sombrero_caido_v1.glb, que de momento no se puede inspeccionar.
- Escena de muestra (F6), como muestra_drazgo: una sala vacía de 16 × 16 m con cuatro braseros, donde el mago repite sin parar el ciclo de la fase 1 (a ras de suelo, se le puede pegar y aturdir), el de la 2 o el de la 3; una variable lo elige.

Hecha cuando: en la muestra, el vuelo se ve suave y le sigo sin perderlo; le devuelvo una bola y le llega aunque ya se esté moviendo; la barra baja, marca los cambios de fase y al vaciarse el mago se esfuma en su sombrero. Enséñame un GIF del vuelo antes de cerrar los tiempos.
```

## 5. `t3-ritual-fase1`

```
t3-ritual-fase1 El ritual interrumpido y la primera fase del mago negro, en la cámara del tramo 3. Lee docs/niveles/tutorial_03_prompt.md, beats ③, ④ y ⑤, §5.1, §5.4, §5.5, §5.6, §5.9, §7 y §9; mira docs/niveles/tutorial_03_mapa.png y docs/niveles/tutorial_03_fases.png (fase 1). Fichas: enemigos, vida_muerte_reaparicion, memorial, tutorial, escenario_tramos. SecuenciaFoso y TramoRuinasMagos te sirven de modelo.

Alcance:
- El corro: el mago de espaldas en (20, 19,7) y los nueve esqueletos, en los sitios de la tabla de ④. En marcha antes de que llegue el caballero, sin reaccionar a él.
- Cinemática con la tabla de ④ (todos los tiempos exportados), una sola vez (EstadoJuego.cinematica_mago_vista). Tras morir, la entrada corta de 1,0 s.
- SelloBrasas (§5.6): el de salida, encendido desde el principio, y el de entrada, que arde al empezar y se apaga si muere el caballero.
- CombateMagoNegro con la fase 1: los tres puestos del mago, su bola cada 8 s, el papel de cada tipo de esqueleto (tres acosan, dos escoltan, cuatro tiran por turnos), un solo tajo y un solo fuego a la vez.
- Resurrecciones a los 7 s con el hilo violeta: cuentas en una clase pura con pruebas; alzarse de los huesos donde cayeron (Enemigo.revivir hoy los devuelve de golpe a su puesto); cancelables.
- Herir al mago: aturdido 3 s, tope de 5 de daño, cuentas a 7, hilos rotos y retirada al puesto más lejano con sus escoltas.
- Esperanza al azar encendida para los nueve.
- Al llegar a 30 de vida, de momento el mago se queda invulnerable en el centro y ahí acaba: la fase 2 llega en t3-fases-vuelo.
- Muerte (§5.9): se reaparece en el memorial de K (o en CP5, si no se formó) con el mecanismo de siempre; en la cámara, todo desde el principio, los nueve en pie y la entrada abierta hasta volver a cruzar el umbral; se conservan la esperanza y las llamitas del suelo.
- Aviso t3_ve_a_por_el. Textos en juego/datos/textos.csv.

Hecha cuando: entiendo sin que nadie me lo diga que es él quien los levanta y que herirle lo corta; puedo ganar esperanza si lo necesito, pero la barra solo baja yendo a por él; nunca me llegan dos tajos o dos fuegos a la vez; al morir vuelvo al memorial de K, los magos del foso siguen muertos y la pelea empieza de cero sin cinemática. Guiones t3_ritual, t3_fase1, t3_resurreccion y t3_muerte_jefe. Enséñame un GIF de la cinemática y otro de una resurrección cortada.
```

## 6. `t3-fases-vuelo`

```
t3-fases-vuelo Las fases 2, 3 y 4 del mago negro. Lee docs/niveles/tutorial_03_prompt.md, beats ⑥, ⑦ y ⑧, §5.4, §5.7 y §7; mira docs/niveles/tutorial_03_fases.png y docs/niveles/tutorial_03_vistas.png. Fichas: proyectiles, camara_y_fijado, enemigos. Parte de CombateMagoNegro y de lo que dejó mago-negro-jefe.

Alcance:
- Cambios de fase de 2,5 s, con el jefe invulnerable y sin fuego. En el primero, los que sigan en pie se desmoronan y él se eleva a 2,2 m; en el segundo, los braseros pasan a violeta; en el tercero, los nueve se alzan en el corro.
- Fase 2: P1 → P2 → P3 → P4 en orden, una bola por esquina. Fase 3: al azar sin repetir, con diagonales, y ráfagas de tres. Fase 4: como la 3, con los nueve y sus resurrecciones; arqueros y magos tiran solo entre ráfaga y ráfaga.
- Se salta la esquina que tenga al caballero a menos de 4 m. Aviso de destino: el brasero al que va llamea 0,5 s antes.
- Cámara de duelo (§5.7), desde la fase 1 hasta la derrota: ×1,3 y foco 40 / 40 / 20. No la sumes al peso del fijado.
- Recordatorio de devolver de la sala del foso (RecordatorioDevolucion) en las fases 2, 3 y 4.
- Al agotar la vida, el clip de derrota y los esqueletos desmoronados; lo demás llega en t3-derrota-sombrero.

Hecha cuando: en las fases 2 y 3 siempre sé dónde está y me da tiempo a encararle; la bola devuelta le llega; en la fase 4 puedo con todo si no me quedo quieto; y el jefe no sale de cuadro en ninguna esquina. Guiones t3_fase2, t3_fase3, t3_fase4 (uno devuelve las bolas de verdad, con su tiempo) y t3_camara_duelo (caballero y jefe en pantalla en los cruces de sala y esquina). Apunta en PROGRESO.md cuánto dura cada fase jugada por el piloto, para ajustar la vida.
```

## 7. `t3-derrota-sombrero`

```
t3-derrota-sombrero El final de la pelea y del tutorial de combate: cae el mago, su sombrero da el equipo de mago y se abre la salida. Lee docs/niveles/tutorial_03_prompt.md, beats ⑨ y ⑩, §5.5, §5.6, §5.9 y §9; mira docs/niveles/tutorial_03_mapa.png. Fichas: equipo, objetos_y_oro, curacion_y_esperanza, memorial (por los clips arrodillarse, hurgar e incorporarse).

Alcance:
- La derrota con su tabla de fotogramas: cámara lenta, todos los esqueletos a la vez y sin esperanza, deslizarse al punto de caída, rayos, y el farolillo que se rompe: dos llamitas al caballero y la tercera a la pila, que se enciende.
- Sombrero interactuable con BrilloUsable: arrodillarse, hurgar, incorporarse, panel t3_tunica; túnica y bastón obtenidos, no equipados. Comprueba que el menú de equipo los ofrece y que la coraza, la espada y el escudo siguen puestos.
- Los dos sellos se apagan al cerrar el panel. Antes, bloqueo suave en la salida con t3_bloqueo_salida.
- Indicadores mago_negro_vencido y sombrero_inspeccionado; recargar la escena en cada punto deja lo que toca.
- El «Continuará…» solo salta con la salida abierta.

Hecha cuando: venzo al mago, veo volver la llama a la pila, no puedo irme sin mirar el sombrero, me llevo la túnica y el bastón y salgo. Guiones t3_derrota, t3_sombrero (no se sale sin inspeccionarlo) y t3_recarga. GIF de la derrota.
```

## 8. `t3-atmosfera`

```
t3-atmosfera La atmósfera, las piedras y el sonido de la cámara de la llama. Lee docs/niveles/tutorial_03_prompt.md §1, §6 y §8 (F6), y docs/niveles/tutorial_03_audio.md; mira docs/niveles/tutorial_03_mapa.png y docs/niveles/tutorial_03_vistas.png. Ficha: acabado_visual. Parte de AtmosferaRuinas y VegetacionRuinas.

Alcance:
- Si kit-drazgo-camara ya está, sustituye las cajas por los muros monumentales, los grabados, la pila y el círculo del suelo. Si no, deja preparado el cambio.
- Luz de §6: haces de luna, braseros (naranja, violeta en las fases 3 y 4, naranja bajo al final), antorcha del recodo, resplandor de la pila desde la escalinata. Sombras solo en la luna y, como mucho, en un brasero.
- El paso del tiempo: raíces, hiedra, musgo, losas levantadas junto a los muros y el derrumbe del arco. El suelo de la pelea, limpio.
- Partículas: motas blancas en la pila, brasas de los sellos, luciérnagas tras el arco.
- Sonido: emisores con nombre y sin grabación para lo que falte, como en el tramo 2. Actualiza docs/niveles/tutorial_03_audio.md con lo que ya suene. No descargues nada sin preguntarme.

Hecha cuando: al cruzar el umbral la cámara impone, los grabados se leen de noche y se sabe que esto fue la sala principal; el fuego y los avisos del jefe se siguen viendo bien con toda la luz puesta; la pelea entera, con los diez en pie, va a ≥ 60 fps a 1080p (amplía tutorial_rendimiento). Fotos por beat y de cada fase en arte/previews/tutorial_03/.
```
