# Tutorial 02, «El santuario de Elanda»: tareas

Reparto en tareas de `docs/niveles/tutorial_02_prompt.md` (la especificación), con su mapa `tutorial_02_mapa.png` y su fuente `tutorial_02_nivel.json`. Cada tarea pasa por `/game-refine` → `/game-implement` → `/game-commit`. Lo de cada bloque de código se pega tal cual detrás de `/game-refine`.

## Cómo se lanza

**Paso 0, una sola vez.** Las peticiones citan `docs/niveles/tutorial_02_*`, y cada tarea se trabaja en una rama que sale de `main`, así que esos archivos tienen que estar en `main` antes de la primera tarea:
1. Copia `tutorial_02_prompt.md`, `tutorial_02_mapa.png`, `tutorial_02_nivel.json` y este archivo a `Gaming_Develop/docs/niveles/`.
2. En Claude Code, en la carpeta principal: `/game-commit docs del tutorial 02`. Sin nombre de tarea, guarda directamente en `main`.

**Después, para cada tarea, en orden:**
1. **Refinar.** Escribe `/game-refine `, un espacio, y pega el bloque de código entero de la tarea; su primera palabra ya es el nombre. Claude Code crea la rama, lee, te hace como mucho 4 preguntas por ronda, escribe `juego/tasks/<tarea>/SPEC.md` y te pregunta si lo apruebas. Contesta «aprobado» cuando te convenza.
2. **Implementar.** `/game-implement <tarea>` (por ejemplo, `/game-implement t2-mundo-continuo`). Puede ser en una sesión nueva: el SPEC basta. Al acabar, comprueba jugando el «Hecha cuando» de la tarea. Si algo falla, díselo en esa misma sesión.
3. **Guardar.** `/game-commit <tarea>`: guarda, sube la rama y, si la tarea está terminada y las pruebas pasan, la fusiona en `main`.
4. Siguiente tarea de la tabla.

Las tareas 3 y 4 (arte) no dependen de nada: si quieres, lánzalas en otra sesión de Claude Code a la vez que las demás. Cada tarea tiene su propia rama.

## Orden y dependencias

| # | Tarea | Fase | Depende de | Tamaño | Al acabarla puedes… |
|---|---|---|---|---|---|
| 1 | `t2-mundo-continuo` | F1 | — | M | salir del tramo 1 por el derrumbe sin cambio de escena |
| 2 | `t2-greybox` | F1 | 1 | M-L | recorrer el santuario entero, con sus alturas, sin enemigos |
| 3 | `estatua-elanda-variantes` | arte | — (en paralelo) | S-M | ver las Elandas con musgo y rota |
| 4 | `kit-drazgo` | arte | — (en paralelo) | L | ver las piezas drazgas en una hoja de vistas |
| 5 | `t2-desvios-estatuas` | F2 | 2 (y 3 si ya está) | S | leer «Elanda, diosa de la esperanza», romper vasijas y coger llamitas |
| 6 | `t2-emboscada` | F3 | 2 | M | pelear en el patio y que te rodeen en la plaza |
| 7 | `t2-arqueros` | F4 | 2, 6 | M-L | subir la escalinata rodando bajo las salvas |
| 8 | `t2-sala-foso` | F5 | 2, 7 | L | ver caer a K y devolver el fuego a los magos |
| 9 | `t2-atmosfera` | F6 | 5–8 (y 3, 4 si ya están) | M | jugarlo de noche, con luz y sonido que guían |

**Por qué este orden:**
- **La 1 va sola y primero:** toca código que ya funciona (`NivelTutorial`, `SecuenciaRuinas`, checkpoints) y hay que dejarla probada antes de construir encima.
- **La 3 y la 4 son solo arte:** pueden ir en paralelo desde el principio. Hasta que lleguen, el greybox usa primitivas y la estatua actual oscurecida.
- **La 6 va antes que la 7:** el director de disparos y las reglas de muerte de las zonas nuevas se prueban mejor con enemigos que ya conoces.
- **La 7 va antes que la 8:** la sala del foso reutiliza el director de disparos (modo turnos).
- **La 9 va al final:** la luz y el sonido se ajustan sobre el recorrido ya jugable.

---

## 1. `t2-mundo-continuo`

```
t2-mundo-continuo Prepara el tutorial para crecer por tramos dentro de la misma escena, sin pantallas de carga. Lee docs/niveles/tutorial_02_prompt.md §0, §1, §2, el beat ① de §4, §5.1 y §5.2, y mira el mapa docs/niveles/tutorial_02_mapa.png.

Alcance:
1. Reparte NivelTutorial por tramos: cada tramo tiene sus datos puros y su constructor, colgado de un nodo con su desplazamiento. El tramo 1 queda exactamente como está (MapaTutorial). Deja preparado un Tramo2 vacío desplazado (74, 0, −55,5), con un MapaRuinas que de momento solo tenga el camino de entrada (12, 65,5) → (12,2, 59) → (12,5, 54) a Y +0,5, para poder comprobar la costura. NivelTutorial compone los tramos y zona_en() y suelo_en() preguntan al tramo que contiene el punto.
2. En SecuenciaRuinas (⑮): quita el trigger «Continuará…» y el cambio de escena a la demo. Se mantiene el bloqueo suave mientras no esté formado el memorial del aliado. Deja el «Continuará…» y la carga de la demo en un punto que pueda mover después a ⑳ (temporalmente, al final del camino de entrada del Tramo2).
3. El derrumbe de (86, 10,5) deja de cerrar: sus rocas, a los lados, en (83,5, 5,7) y (88,8, 4,9) del tramo 1 (las (9,5, 61,2) y (14,8, 60,4) del tramo 2), con un paso de unos 2,6 m. Abre ahí los límites invisibles del tramo 1 para que el camino siga sin costuras.
4. Orden de checkpoints y memoriales (§5.2): orden exportado por punto (CP1 = 1, CP2 = 2, memorial del aliado = 3; dejamos reservados 4–7 para el tramo 2). La regla de siempre: uno anterior no sustituye al último. En la demo, el memorial sigue igual.
5. Mide el arranque del tutorial y los fps antes y después (guion tutorial_rendimiento) y apúntalo en el SPEC. Si el arranque se dispara, propón cachear la rejilla del terreno o el bosque y pregúntame antes de hacerlo.

Hecha cuando: tras formar el memorial del aliado salgo por el arco roto, cruzo el derrumbe entre las rocas y sigo andando por el camino nuevo sin fundido ni carga; al final de ese camino sale «Continuará…» y pasa a la demo con la esperanza y el oro. Todos los guiones tutorial_* y el de memorial siguen en verde.

Explícame con equivalentes de Java cualquier concepto nuevo de Godot (por ejemplo, componer nodos con desplazamiento frente a heredar).
```

## 2. `t2-greybox`

```
t2-greybox Construye en greybox todo el tramo 2 del tutorial, «El santuario de Elanda», sobre el Tramo2 que dejó t2-mundo-continuo. Lee docs/niveles/tutorial_02_prompt.md §2 (coordenadas, alturas, regla de verticalidad, muros del lado de la cámara, peldaños como rampas, límites) y §3 (zonas), y recorre §4 para saber qué hay en cada sitio. Los datos están en docs/niveles/tutorial_02_nivel.json: pásalos a MapaRuinas como datos puros, con su prueba unitaria como prueba_mapa_tutorial.

Alcance:
- Suelos a su altura (tabla de §2), con rampas donde hay escalinatas: escalinata 1 (33, 40) → (33,5, 32,5); bajada de la hornacina (40,5, 50,5) → (47,5, 56); rampa del arquero (69,5, 22,5) → (73,5, 17) → (71,5, 12,5); escalinata grande de z = 50,5 (Y +2,5) a z = 18,5 (Y +8,5). Peldaños solo pintados.
- Muros drazgos como cajas: los de la puerta del atrio, el muro de contención entre la galería y la escalinata (83, 19,5) → (83, 49,5) con su pretil de 0,6 m, y los de la sala del foso (bajos los del sur y el este).
- El foso sin fondo, de x = 104 a x = 119,5 y de z = 15 a z = 20: al caer por debajo de Y −6 actúa el rescate que ya existe.
- Bosque y límites invisibles alrededor, como en el tramo 1; nunca se ve el vacío salvo en el foso.
- Árboles, pilares, columnas, arco, poste, relieve y puerta-losa como primitivas, en sus coordenadas.
- Un Marker3D por beat (T2_B01…T2_B20), CP3 (33,5, 32,5), CP4 (82, 51,7) y CP5 (101,2, 23) con orden 4, 5 y 6, y las zonas de enemigos t2_patio, t2_plaza, t2_arquero, t2_escalinata y t2_foso (§3).
- Mueve aquí el «Continuará…» provisional: trigger en la línea x = 122, de z = 25,5 a z = 29,5 (⑳), tras la puerta, que de momento queda abierta.

Hecha cuando: voy del campamento a ⑳ sin carga en 3–4 minutos sin enemigos, sin atascarme ni escaparme; ningún muro o terraza me tapa; si me caigo al foso vuelvo al borde (el rombo de daño llega en t2-sala-foso). Fotos desde la cámara de juego en cada beat, en arte/previews/tutorial_02/greybox/. Guiones nuevos t2_recorrido y t2_limites.
```

## 3. `estatua-elanda-variantes` (arte)

```
estatua-elanda-variantes Dos variantes nuevas de la estatua de la diosa (que ya se llama Elanda, diosa de la esperanza) para las ruinas drazgas del tutorial 02. Lee docs/estatua_diosa.md, la ficha de arte_reglas y docs/niveles/tutorial_02_prompt.md §5.6.

- No toques la estatua original: añade un parámetro de variante a arte/escenario/estatua_diosa/estatua_diosa_v1.py y exporta aparte estatua_diosa_musgo.glb y estatua_diosa_rota.glb.
- musgo: piedra más oscura y gastada, musgo en el pedestal, los pies, los pliegues y los hombros (nunca en el rostro), hiedra trepando por el pedestal, antorchas apagadas, alguna grieta. Si piedra_tallada.gdshader necesita un parámetro para subir el musgo, añádelo sin cambiar el aspecto de la estatua de la demo.
- rota: la mitad superior se ha partido a la altura de la cintura, con un corte irregular, y sus trozos (la cabeza velada, el brazo con la antorcha alta y algún fragmento) están caídos alrededor, con musgo. Los trozos, como piezas sueltas que se puedan colocar.
- Mismas medidas que la original; triángulos dentro del presupuesto de arte_reglas.

Hecha cuando: me enseñas la hoja de vistas de las dos variantes junto a la original (frente, juego y detalle del corte) y doy el visto bueno.
```

## 4. `kit-drazgo` (arte)

```
kit-drazgo Kit de arquitectura de los drazgos, la civilización que vivió en Lordania antes que los humanos (mezcla de elfos y orcos). Primero se usará en las ruinas del tutorial 02 y después en la calzada drazga, el cruce y las puertas de piedra. Lee docs/biblia_arte.md, la ficha de arte_reglas, docs/mundo/lordania.md (§2.5 y §8) y docs/niveles/tutorial_02_prompt.md §5.9.

Primero, antes de modelar todo, propónme el lenguaje visual con dos o tres piezas (un muro, una columna, el arco) y una hoja de vistas, y espera mi visto bueno. La idea de partida: sillares enormes y biselados; columnas gruesas con el fuste estriado (lo élfico) y capitel de cuernos (lo orco); arcos apuntados de dovelas grandes; la llama de Elanda tallada; puertas a 1,5 veces la escala humana. Piedra verdosa y ocre, distinta de las ruinas humanas del vado.

Después, el kit completo en arte/escenario/drazgo/: muro (dos alturas), muro roto, columna entera, rota y caída, arco ciclópeo, peldaños para pintar sobre rampa, losas de 2 × 2 m, pretil, hornacina, panel de relieve (con un hueco para el motivo, que decidiré yo), brasero de piedra y la puerta-losa. Piezas modulares en una rejilla de 1 m, con su choque simple aparte, y una escena de muestra en Godot.

Hecha cuando: veo la hoja de vistas del kit completo y la escena de muestra desde la cámara de juego.
```

Hecho. Al sustituir el greybox en `t2-atmosfera`, las medidas del kit no coinciden con las cajas: la columna ocupa 1,35 × 1,35 × 3,6 m (pilares del greybox: 0,7 × 0,7 × 2,4); el arco tiene 4 m de paso y 6 m de ancho (greybox: 5 y 6,6); los muros tienen 1 m de fondo (greybox: 1,4 y 0,9). El marco de la puerta del muro este cae del lado de la cámara: confiar en el fundido o poner solo las jambas.

## 5. `t2-desvios-estatuas`

```
t2-desvios-estatuas Los beats de exploración del tramo 2 del tutorial. Lee docs/niveles/tutorial_02_prompt.md, beats ②, ④, ⑦ y ⑩, §5.6 (juego) y §9 (textos), y mira el mapa.

- Estatuas E1–E4 con un Interactuable «{interactuar} Observar» que muestra «Elanda, diosa de la esperanza» con mostrar_mensaje_narrativo(). E5, sin interactuable. Ninguna es la estatua de la demo: ni velas, ni esperanza, ni viaje. Sin el destello de lo usable. Si estatua-elanda-variantes ya está, usa sus modelos; si no, la estatua actual con un material más oscuro.
- Vasijas: tres en el atrio, tres en la hornacina y dos en el balcón D3, en las coordenadas de §4; las que llevan oro sueltan 2 monedas.
- Llamitas sueltas en el balcón de las raíces (7,8, 22,8) y en el balcón D3 (78,8, 43,4).
- Arbustos que tapan a medias la cornisa en (25,3, 18,2) y (23,8, 21).
- Textos nuevos en juego/datos/textos.csv: t2_observar y t2_elanda.

Hecha cuando: leo el mensaje en las cuatro estatuas, rompo las ocho vasijas y me quedo con el oro, y cojo las dos llamitas. Guion t2_exploracion.
```

## 6. `t2-emboscada`

```
t2-emboscada Los combates sencillos del tramo 2 del tutorial y la emboscada de la plaza. Lee docs/niveles/tutorial_02_prompt.md, beats ③, ⑤ y ⑥, §5.4 (táctica de flanqueo), §5.8 (muerte en este tramo) y §7 (valores), y la ficha de enemigos.

- ③ Patio de las raíces: P1 con escudo de pie en (37, 45,5); P2 sin escudo dormido en (30,5, 50,5), que se alza al entrar en la zona.
- ⑥ Plaza: F1 con escudo en (34, 16); F2 y F3 sin escudo dormidos en (27, 25,5) y (41, 25,5). Trigger en la línea z = 27, de x = 28 a x = 40: F1 avanza rodeando la estatua y, 0,6 s después, F2 y F3 se alzan y buscan los flancos. Cámara a ×1,15 durante el combate. F1 suelta una llamita fija.
- Táctica FLANQUEAR exportable en Esqueleto (2,2 m del jugador, ±90° del eje jugador–F1) y cadencia de grupo de 0,9 s, manteniendo «solo ataca uno a la vez» (decidido: no se deja atacar a dos a la vez).
- Reglas de muerte de §5.8 en t2_patio y t2_plaza: los que esperaban un trigger vuelven de pie a su puesto y se activan al entrar en la zona.

Hecha cuando: en la plaza me rodean de verdad (golpes que me llegan por los lados) y gano retrocediendo o quitándome primero a los que no tienen escudo; al morir reaparezco en CP3 y la plaza no se rompe. Guiones t2_patio, t2_emboscada y t2_muerte_plaza.
```

## 7. `t2-arqueros`

```
t2-arqueros Los arqueros del tramo 2 del tutorial y la lección de rodar. Lee docs/niveles/tutorial_02_prompt.md, beats ⑧ a ⑬, §5.3 (director de disparos), §5.5 (arqueros), §5.8 (muerte) y §7, y las fichas de enemigos, proyectiles y movimiento.

- ⑧ Presagio: trigger en la línea x = 46, de z = 12,5 a z = 16,5; A0 dispara una sola flecha de guion, de (66, 11) a (50,5, 16,6), que se queda clavada en el poste. Una sola vez (indicador en EstadoJuego).
- ⑨ A0 en la repisa (66, 11) a +5,5, con cadencia de 2,5 s, solo con el jugador en t2_arquero; S1 sin escudo en (62, 25,5).
- DirectorDisparos nuevo (§5.3), con modo salva y modo turnos, y señales tiro_soltado y grupo_derrotado. Los arqueros de su grupo no disparan por su cuenta, pero conservan el aviso.
- ⑪ Trigger en la línea z = 47,5, de x = 85 a x = 93: A1–A3 tensan a la vez; la primera salva, sin adelanto y en cámara lenta (0,35× durante 1,2 s, con Efectos); aviso t2_rodar hasta la primera voltereta o 8 s. Una sola vez.
- ⑫ Salvas cada 3 s mientras el jugador está en la escalinata; G1 con escudo baja de (89, 21,5) a (89, 29) al cruzar la línea z = 34; cámara a ×1,2. Las flechas solo chocan con el caballero y el escenario.
- ⑬ En la galería, modo turnos (uno cada 2 s, girándose hacia el jugador; si otro esqueleto le tapa la línea, espera); G2 sin escudo en (78,5, 27,2).
- CP4 con orden 5. Texto t2_rodar en textos.csv.

Hecha cuando: la flecha del presagio se clava a mi lado y veo al arquero; aprendo a rodar con la primera salva; subo la escalinata rodando mientras G1 me ataca de frente; limpio la galería y llego al balcón. Guiones t2_presagio, t2_salvas (una voltereta a tiempo esquiva la salva), t2_galeria y una unitaria del director.
```

## 8. `t2-sala-foso`

```
t2-sala-foso El clímax del tramo 2 del tutorial: la sala del foso. Lee docs/niveles/tutorial_02_prompt.md, beats ⑭ a ⑳, §5.2, §5.3 (modo turnos), §5.5 (magos, devolución y aliado), §5.7 (puerta y llamita), §5.8 (muerte), §7 y §9, y las fichas de proyectiles, defensa, memorial y tutorial (SecuenciaRuinas te sirve de modelo).

- K: el Aliado con capa y penacho burdeos #7A2E2E (color exportable en Aliado), en (111, 21,5), al borde del foso.
- M1–M4, esqueletos magos, en la galería de enfrente a +9: (106,5, 11,5), (110, 11), (113,5, 11) y (117, 11,5). La bola del tutorial quita 1; reinicio_memorial = false.
- SecuenciaFoso: trigger en la línea x = 105,5, de z = 21 a z = 33,5; encuadre de (104, 6) a (119,5, 25); el guion de la tabla de ⑰, con todos los tiempos exportados (defensa perfecta de K con la bola devuelta a M3; triple conjuro; K cae). Una sola vez (cinematica_foso_vista).
- ⑱ El director de disparos en modo turnos con los magos vivos (2,4 / 2,0 / 1,8 s; pausa de 1,0 s tras cada devolución). Aviso t2_devolver hasta la primera devolución o 10 s; recordatorio t2_devolver_recordatorio tras 4 bolas paradas sin devolver o 3 impactos. Devolucion.ALCANCE_BUSQUEDA a 15 m: comprueba que la arena de la demo sigue bien y, si no, hazlo exportable por mago.
- ⑲ Cuando cae el último: silencio de 2,5 s; la llamita vuela del último mago al jugador cruzando el foso (LlamaEsperanza.volar_a); la PuertaDrazga de (119,5, 25,5) a (119,5, 29,5) se hunde en 3 s; el memorial sobre K, con cinta burdeos y orden 7, queda disponible.
- ⑳ El «Continuará…» provisional, solo con la puerta abierta.
- Muerte: CP5 con orden 6; tras morir, sin cinemática; los magos muertos siguen muertos.
- Caer al foso (decidido): el rescate de siempre al último suelo seguro y, al reaparecer en el borde, 1 rombo de daño con el destello rojo y sin empujón; si era el último, muerte normal. El daño de la caída al vacío, exportable: 1 en este tramo y 0 en el resto del juego. El director de los magos espera 1,5 s tras el rescate.
- Textos t2_devolver y t2_devolver_recordatorio en textos.csv.

Hecha cuando: entiendo sin texto por qué murió K; devuelvo las tres bolas desde la franja junto al borde y me curo tras las columnas; la llamita cruza el foso, se abre la puerta y formo el memorial; si muero a mitad, vuelvo a CP5 sin cinemática y con los magos muertos todavía muertos. Guiones t2_foso_cinematica, t2_foso_devolver, t2_foso_muerte y t2_foso_caida (caer al foso me devuelve al borde con un rombo menos; con un solo rombo, muero y reaparezco en CP5).
```

## 9. `t2-atmosfera`

```
t2-atmosfera La atmósfera, el decorado y el sonido del tramo 2 del tutorial. Lee docs/niveles/tutorial_02_prompt.md §1, §6 y §8 (F6), y la ficha de acabado_visual; mira cómo lo hizo AtmosferaTutorial en el tramo 1 y reutilízalo.

- Haces de luna, luces cálidas con parpadeo (sombras solo en la luna y en los braseros de lo alto de la escalinata), la luz violeta de los magos al conjurar y sus destellos visibles desde la terraza.
- Partículas: luciérnagas, niebla de la hornacina, la niebla oscura del foso (que no se vea el fondo), brasas de la antesala, polvo de la puerta.
- Vegetación: raíces sobre los muros, hiedra, árboles que salen de entre las losas y musgo en las juntas, con los sombreadores del tramo 1. Al subir, la niebla de altura se aclara.
- Decorado: si kit-drazgo y estatua-elanda-variantes ya están, sustituye las primitivas por sus piezas; si no, deja preparado el cambio.
- Audio: AudioStreamPlayer3D con nombre y sin sonido, y docs/niveles/tutorial_02_audio.md con la lista (todo CC0; no descargues nada sin preguntarme).

Hecha cuando: el santuario se lee de noche sin forzar la vista; las estatuas, el balcón y la sala del foso se encuentran por la luz y el sonido; el tutorial entero, del campamento a ⑳, va a ≥ 60 fps a 1080p (guion tutorial_rendimiento ampliado). Fotos por beat en arte/previews/tutorial_02/.
```
