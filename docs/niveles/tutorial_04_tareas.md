# Tutorial 04, «El sello drazgo»: tareas

Reparto en tareas de `docs/niveles/tutorial_04_prompt.md` (la especificación) para el cierre del tutorial. Cada tarea pasa por `/game-refine` → `/game-implement` → `/game-commit`. El bloque de código de cada tarea se pega tal cual detrás de `/game-refine`.

## Recursos

Todos en `docs/niveles/`. Cada petición cita los suyos.

| Archivo | Para qué | Lo usan |
|---|---|---|
| `tutorial_04_prompt.md` | La especificación | todas |
| `tutorial_04_camara.png`, `tutorial_04_camara.json` | Hoja 1/2: la cámara del mago, en coordenadas del tramo 3 | 6, 7 |
| `tutorial_04_mapa.png`, `tutorial_04_nivel.json` | Hoja 2/2: el tramo 4, en coordenadas del tramo 4 | 3, 8, 9, 11 |
| `tutorial_04_panoramica.png`, `tutorial_04_panoramica.json` | Composición, rumbos, capas y guion de la panorámica | 9, 10 |
| `tutorial_04_audio.md` | Sonidos que faltan | 11 |

Los `.svg` de las láminas están por si quieres retocarlas; ninguna tarea los necesita.

## Cómo se lanza

**Paso 0, una sola vez.** Las peticiones citan estos archivos y cada tarea sale de `main`, así que tienen que estar guardados en `main` antes de la primera. En Claude Code, en la carpeta principal: `/game-commit docs del tutorial 04`.

**Después, para cada tarea:**
1. Escribe `/game-refine`, un espacio, y pega el bloque entero. Su primera palabra ya es el nombre. Contesta «aprobado» cuando el SPEC te convenza.
2. `/game-implement <tarea>`, si quieres en una sesión nueva. Al acabar, comprueba jugando el «Hecha cuando».
3. `/game-commit <tarea>`.

## Orden y dependencias

| # | Tarea | Depende de | Tamaño | Al acabarla puedes… |
|---|---|---|---|---|
| 1 | `atuendo-rapido` | — | M | alternar caballero y hechicero con la cruceta |
| 2 | `fijar-blancos` | — | M | fijar un cristal y romperlo con el bastón (escena de muestra) |
| 3 | `t4-greybox` | — | M | andar de la cámara del mago a la bajada, en cajas |
| 4 | `kit-drazgo-sello` (arte) | — (en paralelo) | M-L | ver el cristal, el pedestal, la puerta grande y el relieve |
| 5 | `clip-mirar-baston` (arte) | — (en paralelo) | S | ver al caballero mirar el cristal del bastón antes de su primer disparo |
| 6 | `vista-arcana` | 1 | M | ver el puente y el oratorio con la túnica puesta |
| 7 | `t3-cristal-pila` | 1, 2, 5, 6 | M | salir de la cámara rompiendo el cristal con magia |
| 8 | `t4-sala-sello` | 2, 3 | M | resolver el puzle de la puerta |
| 9 | `t4-panoramica` | 3 | M-L | asomarte al mirador (con telones provisionales) |
| 10 | `arte-panoramica-lordania` (arte) | 9 (en paralelo, con el formato de §5.6) | L | ver Lordania entera de noche |
| 11 | `t4-atmosfera` ✅ | 4–10 | M | jugarlo de noche, con su luz, su arte y su sonido |

**Por qué este orden:**
- **De la 1 a la 5 no dependen entre sí:** se pueden lanzar a la vez, cada una en su sesión. La 4 y la 5 son las únicas que abren Blender.
- **La 1 y la 2 son mecánicas de todo el juego.** Por eso van solas y se prueban también en la demo.
- **La 7 cambia código ya terminado** (`t3-derrota-sombrero`). Es la petición corta de cambios del tutorial 03, y por eso cita las dos especificaciones.
- **La 9 y la 10 se reparten** la mecánica y el arte de la panorámica, para no esperar a Blender: la 9 deja la vista funcionando con siluetas planas y la 10 cambia los telones.

---

## 1. `atuendo-rapido`

```
atuendo-rapido Cambio rápido de atuendo con la cruceta, para todo el juego. Lee docs/niveles/tutorial_04_prompt.md §5.1 y §9 (t4_atuendo). Fichas: equipo, interfaz_y_controles, camara_y_fijado.

Alcance:
- Atuendos como datos en Equipo (lista ATUENDOS: caballero = coraza, espada y escudo; hechicero = túnica y bastón). La ruleta es invisible y solo incluye los que tienen todas sus piezas obtenidas: cruceta → al siguiente, ← al anterior (con dos, alternan). Teclado: → y ←. Regla en una clase pura con pruebas unitarias.
- El cambio de fijado deja la cruceta: solo con el stick derecho, y en teclado con la rueda del ratón. Actualiza Controles, la tabla de controles, la chuleta, IconosEntrada (marca nueva {atuendo}, con su icono generado) y textos.csv.
- Cambio de 0,35 s con destello cálido breve (nada blanco) y sonido atuendo_cambio (emisor con nombre y sin grabación si no la hay). No se permite en el aire, atacando, rodando, aturdido, en cinemática ni sin control: se ignora.
- Vida: se conserva el daño recibido y nunca baja de 1. Maná: se conserva. Mira antes qué hace hoy Jugador.equipar() y no dupliques.
- Jugador emite atuendo_cambiado(id) (la usará la vista arcana).
- El menú de equipo sigue en Start, igual.

Fuera de alcance: el aviso del tutorial (va en t3-cristal-pila) y negar el cambio sobre suelo arcano (va en vista-arcana).

Hecha cuando: en la demo alterno caballero y hechicero con la cruceta, con la vida y el maná bien; en el tutorial, antes del sombrero, la cruceta no hace nada; el fijado se cambia con el stick derecho y no con la cruceta. Unitaria de la ruleta y guion atuendo_rapido.
```

## 2. `fijar-blancos`

```
fijar-blancos El fijado sirve también para blancos que no son enemigos, y un cristal drazgo que solo se rompe con fuego. Lee docs/niveles/tutorial_04_prompt.md §5.3, §5.4 y ⑧. Fichas: camara_y_fijado, proyectiles, combate_ataque.

Alcance:
- Contrato «fijable» (como golpeable): punto_fijado(), se_puede_fijar(), alcance_fijado, grupo &"fijables". Enemigo lo cumple; Fijador.a_tiro() busca en el grupo; BolaFuego._objetivo pasa a Node3D con el contrato. Devolucion no cambia.
- CristalDrazgo (cristal_drazgo.tscn): golpeable (la bola del bastón, por impacto o explosión, lo rompe; lo demás rebota con chispas cobalto y señal golpeado_con_acero), fijable, interactuable opcional, pulso, intensificar(), marcar_fijado() (aro cobalto, pulso de 0,8 s, zumbido +3 dB), parpadear(), romper() (fogonazo, pausa de golpe, esquirlas que se deshacen, señal roto). Modelo provisional: una bipirámide cobalto con emisión; el de verdad llega con kit-drazgo-sello.
- Escena de muestra (F6): un cristal a 1,3 m sobre una pila y otro a 3,6 m sobre un pedestal (plinto de 1,3 m), como en §5.4.

Comprueba que no se rompe nada: fijar al jefe a 20 m y al resto a 9 m, lo que está a la espalda cuenta como más lejos, y las devoluciones. Guiones zoom, combate, lateral y muestra_mago_vuelo en verde.

Hecha cuando: en la muestra fijo el cristal alto desde cualquier punto y la bola le llega; sin fijar revienta contra el plinto y el cristal solo parpadea; con la espada, el bajo rebota; el bajo se rompe aunque no lo fije. Guion fijar_cristal.
```

## 3. `t4-greybox`

```
t4-greybox Construye en greybox el tramo 4 del tutorial, «El sello drazgo», como tramo nuevo del mundo continuo. Lee docs/niveles/tutorial_04_prompt.md §1, §2, §3 (tramo 4) y los beats ⑥, ⑦, ⑩ y ⑪ de §4; mira docs/niveles/tutorial_04_mapa.png. Los datos están en docs/niveles/tutorial_04_nivel.json. Fichas: mundo_continuo y escenario_tramos.

Alcance:
- TramoSello («Tramo4») en NivelTutorial, desplazado (188, 0, −115), con MapaSello (datos puros) y su prueba unitaria, como MapaCamara. Costura con la salida del tramo 3 (que aquí acaba en (20, 46)); el dibujo del tramo 4 no se queda las celdas del arco ni de la cámara (§2).
- Suelos y alturas de §2 (escalinata de z = 43 a z = 37). Muros como cajas: 3,5 m al oeste y al norte del pasillo (y el chaflán del relieve), 5 m al norte, noroeste, noreste y oeste de la sala, pretil de 1 m en el resto. Balaustrada del mirador con límite de 3 m. Ladera al este y acantilado al norte.
- Puerta de la sala como caja de 6 × 4,5 m, cerrada, con un atajo de depuración para abrirla; pedestales en caja; relieve como un panel liso del kit. Rocas del mirador.
- Un Marker3D por beat (T4_B06…T4_B11). Sin zonas de enemigos ni checkpoint.
- El FinProvisional pasa del tramo 3 (línea z = 5) al tramo 4 (línea x = 19, de z = 4 a z = 7). Adapta los guiones que hoy llegan al «Continuará…» del tramo 3 (t3_recorrido, t3_sombrero, tutorial_avance…).
- Puntos «sala del sello» y «mirador» en NivelTutorial.AVANCES.

Mide el arranque antes y después: si sube más de 1 s, pregúntame antes de optimizar.

Hecha cuando: con los sellos apagados por atajo, voy andando de la cámara a la bajada sin carga, sin costura y sin atascarme; nada me tapa (el muro norte de la cámara y el marco de la puerta se vuelven transparentes); el relieve se ve de frente al subir los peldaños. Guiones t4_recorrido y t4_limites, con fotos por beat en arte/previews/tutorial_04/greybox/.
```

## 4. `kit-drazgo-sello` (arte)

```
kit-drazgo-sello Las piezas drazgas nuevas del tutorial 04. Lee la ficha arte_reglas, docs/drazgos.md y docs/niveles/tutorial_04_prompt.md §1 (colores), ⑥, ⑦, §5.4 y §5.5; mira docs/niveles/tutorial_04_mapa.png.

Amplía arte/escenario/drazgo/ sin tocar lo que hay y con su mismo lenguaje:
- cristal_drazgo: bipirámide facetada de unos 0,75 m de alto, con núcleo y aristas en materiales separados (cobalto #2A55FF y #8FB0FF), pensada para emisión. Nada blanco.
- pedestal_alto: plinto de 2,4 × 2,4 × 1,3 m con moldura y columna de radio 0,35 hasta 3,0 m, con un remate donde flota el cristal.
- puerta_losa_grande: 6 × 4,5 × 0,8 m, con el sello de 1,6 m centrado a 3,0 m de alto y partido en dos mitades separables (cada una, su propio nodo y material) y un marco de jambas y dintel.
- relieve_baston: un panel de unos 2,4 × 1,6 m para el chaflán del pasillo. Motivo de ⑥, aprobado: figura con túnica larga que apunta un bastón a un cristal sobre un pedestal alto, un trazo del bastón al cristal y, al lado, una puerta con el sello partido. Saca los vértices a un JSON propio, como tutorial_03_grabados.json, para cambiar el motivo sin rehacer el script.
- balaustrada_rota para el mirador: tramos de 2 m, enteros, con huecos y caídos.

El motivo está aprobado. Primero, enséñame el relieve ya tallado desde la cámara del juego, de noche y sin luz propia, y espera mi visto bueno a cómo se lee: tiene que leerse si lo miras y no llamar la atención si no.

Presupuesto: ≤ 2.500 triángulos por pieza y ≤ 1.500 el relieve. Colisión simple aparte, sin cilindros. Añádelas a KitDrazgo.PIEZAS y a la escena de muestra.

Hecha cuando: veo la hoja de vistas de cada pieza y el relieve colocado en la muestra desde la cámara del juego, y doy el visto bueno.
```

## 5. `clip-mirar-baston` (arte)

```
clip-mirar-baston Un clip nuevo del caballero para la primera vez que lanza fuego con el bastón: se lleva el bastón a los ojos y mira su cristal antes de disparar. Lee la ficha arte_reglas (obligatoria antes de animar), docs/caballero.md, docs/hechicero.md y docs/niveles/tutorial_04_prompt.md ③ («Primer fuego»). Ficha de estructura: arte.

El clip:
- Se llama mirar_baston y dura 0,9 s (22 fotogramas a 24 fps). Va en el mismo .glb del caballero, porque lo usa con la túnica y el bastón. Se añade a ANIMS desde el script de Python, nunca editando el .glb.
- Empieza en la pose de reposo con el bastón en la mano. Sube el bastón hasta la altura del yelmo, con el cristal delante de la cara; el yelmo se inclina hacia él y se queda mirándolo un instante (unos 8 fotogramas, con un balanceo leve para que no parezca congelado).
- Acaba en la pose de inicio del clip con el que hoy se lanza la bola del bastón, para que el disparo salga sin salto.
- Marca el fotograma en que el cristal queda delante de la cara (ahí el código lo encenderá) y apúntalo en docs/hechicero.md.
- Comprueba las holguras: el bastón no atraviesa el yelmo, el penacho ni la capa de la túnica.

Primero, enséñame una hoja con tres poses (inicio, cristal ante la cara, final) y un GIF desde la cámara del juego, con la túnica puesta, y espera mi visto bueno.

Hecha cuando: el clip está en el .glb regenerado desde su script, su hoja y su GIF están en arte/previews/ y doy el visto bueno.
```

## 6. `vista-arcana`

```
vista-arcana La vista arcana: lo que solo existe con la túnica puesta. Es una mecánica para todo el juego y su primer uso es el puente y el oratorio de la cámara del mago. Lee docs/niveles/tutorial_04_prompt.md §1, §5.2 y los beats ④ y ⑤; mira docs/niveles/tutorial_04_camara.png. Los datos están en docs/niveles/tutorial_04_camara.json (coordenadas del tramo 3). Fichas: equipo, objetos_y_oro, curacion_y_esperanza, escenario_tramos.

Alcance:
- ConjuntoArcano (Node3D) con modo CON_TUNICA / SIN_TUNICA, activo, fundido de 0,6 s (sombreador de disolución turquesa #5FE3D0, alfa 0,45, fresnel), zumbido propio que suena con o sin túnica, señales revelado y revelado_por_primera_vez (EstadoJuego.vista_arcana_vista). Escucha Jugador.atuendo_cambiado. Nada de static var.
- Sobre suelo arcano se va de mago a la fuerza: el cambio de atuendo se niega con un chisporroteo turquesa y el sonido arcano_niega. Lo que reaparece al quitarse la túnica no choca mientras haya alguien dentro.
- En el tramo 3: el pretil de (28,5, 16,75) a (28,5, 19,25) en SIN_TUNICA; el puente de (28,5, 18) a (33,5, 18) y el oratorio en CON_TUNICA, flotando a +10, con su altar, la llamita (37, 18) y las nueve vasijas con oro. Activo desde mago_negro_vencido (el zumbido empieza en el fotograma 84 de la derrota; al recargar con el jefe vencido, ya activo). Deriva de cámara la primera vez (peso 0,35 hacia (31, 18), 2,5 s, sin quitar el control).
- Sin árboles bajo el oratorio (tapa_lo_pisable y el esparcido).
- Ficha nueva ia/conocimiento/mecanicas/vista_arcana.md (y su entrada en el índice), escrita para reutilizarla en otras zonas.

Hecha cuando: tras vencer al mago oigo un zumbido junto al pretil este; con la túnica aparece el puente, cruzo, rompo las vasijas y cojo la llama; sin túnica no hay nada; encima del puente la cruceta no me deja cambiar; nunca me caigo ni me quedo empotrado. Guion vista_arcana (con fotos con y sin túnica). Enséñame un GIF de la revelación.
```

## 7. `t3-cristal-pila`

```
t3-cristal-pila Cambia el final de la pelea del mago negro: los sellos ya no se apagan al mirar el sombrero, sino al romper con magia el cristal que resurge en la pila. Lee docs/niveles/tutorial_04_prompt.md, beats ①, ② y ③, §5.4, §5.7 y §9; mira docs/niveles/tutorial_04_camara.png. Para lo que ya existe, docs/niveles/tutorial_03_prompt.md ⑨ y ⑩. Fichas: jefe_mago_negro, equipo, interfaz_y_controles. Clases: DerrotaMago, InspeccionSombrero, CombateMagoNegro, AtmosferaCamara, SelloBrasas.

Alcance:
- Fotograma 54: la tercera llamita llega a la pila y resurge el CristalDrazgo (×1,25, centro a 1,3 m, interactuable, fijable a 12 m), en lugar de la llama blanca; LuzPila, ResplandorPila y MotasPila pasan a cobalto. Zumbido del cristal.
- Al cerrar el panel del sombrero: ya no se apagan los sellos; aviso t4_atuendo hasta el primer cambio.
- El cristal: antes del sombrero, t3_bloqueo_salida, giro del caballero y cámara al sombrero y vuelta (sin control, con enfriamiento); después, t4_cristal_examinar al examinarlo y t4_cristal_acero al golpearlo. La bola lo rompe y la onda apaga los sellos, primero el de salida (tiempos de §7).
- Bloqueos suaves en z = 10,9 y en z = 25,7 con las tres conductas de ③.
- Pista de 30 s (t4_atuendo o t4_fijar), parada mientras el caballero pisa un ConjuntoArcano.
- Primer fuego: el gesto de 0,9 s con el clip mirar_baston de clip-mirar-baston (EstadoJuego.primer_fuego_visto): el cristal del bastón se enciende en el fotograma que marca docs/hechicero.md y la bola sale al acabar el clip.
- Indicadores de §5.7 y recarga coherente en cada punto; punto «tras el mago» en NivelTutorial.AVANCES.

Hecha cuando: venzo al mago, resurge el cristal, no salgo sin mirar el sombrero; con la espada no le hago nada; me pongo la túnica, le disparo y caen los dos sellos; si me quedo parado, a los 30 s me sale la pista que toca. Actualiza t3_sombrero y t3_recarga, y añade t4_cristal_pila. GIF del estallido y la onda.
```

## 8. `t4-sala-sello`

```
t4-sala-sello El puzle de la sala del sello: una puerta drazga sostenida por dos cristales que solo se alcanzan fijándolos. Lee docs/niveles/tutorial_04_prompt.md, beats ⑦, ⑧ y ⑨, §5.5, §5.7, §7 y §9; mira docs/niveles/tutorial_04_mapa.png. Fichas: camara_y_fijado, proyectiles, escenario_tramos (PuertaDrazga).

Alcance:
- PuertaDrazga gana abrir_con_atascos() y estremecer(), con valores por defecto que dejan la del tramo 2 igual. La grande, de 6 × 4,5 m, en (29, 11,5) a (35, 11,5), con SelloPuerta (dos mitades) y un HiloLuz desde cada cristal.
- CristalDrazgo CO (26,5, 15) y CE (37,5, 15): ×1,0, centro a 3,6 m, fijables a 14 m, no interactuables, sobre sus pedestales.
- La puerta interactuable: t4_puerta_sellada; la primera vez arranca la cuenta de 60 s; si no se ha fijado ningún cristal, t4_fijar.
- Romper un cristal: su hilo se recoge, su mitad del sello se apaga, la puerta se estremece y el otro cristal se intensifica. Romper los dos: el sello se deshace y la puerta se hunde con sus dos atascos; la cámara se deja llevar hacia ella (peso 0,5) sin quitar el control.
- SalaSello reúne todo; indicadores y recarga de §5.7.

Hecha cuando: entro y entiendo sin texto qué sostiene la puerta; sin fijar, la bola revienta contra el plinto; fijando, rompo los dos en cualquier orden y noto el avance en cada uno; la puerta tarda, se atasca y pesa; si me quedo atascado, al minuto sale la pista. Guion t4_sala_sello (orden CO-CE y CE-CO, y la pista). GIF de la apertura.
```

## 9. `t4-panoramica`

```
t4-panoramica El mirador y la panorámica de Lordania, el cierre del tutorial. Lee docs/niveles/tutorial_04_prompt.md, beats ⑩ y ⑪, §5.6 y §7; mira docs/niveles/tutorial_04_panoramica.png y docs/niveles/tutorial_04_mapa.png. Los lugares, sus rumbos y sus luces están en docs/niveles/tutorial_04_panoramica.json. Fichas: camara_y_fijado (Cine, CamaraIso), acabado_visual.

Alcance:
- Panoramica (hija de Tramo4): Camera3D en perspectiva, guion de la primera vez (tabla de §5.6), corte suave desde la cámara del juego y vuelta, «Contemplar» en (32, 3,3) que lo repite desde 1,8 s (t4_contemplar). EstadoJuego.panoramica_vista.
- Capas: C1 real (copas del bosque bajando la ladera, MultiMesh, visible solo en el plano) y cuatro telones cilíndricos (195°, de −120° a +75°, a 600, 1.500, 3.000 y 5.000 m). Mientras no exista el arte de arte-panoramica-lordania, pon telones provisionales con siluetas planas que sigan el esquema (cada lugar en su rumbo), para ajustar la cámara.
- Luces del poblado como sprites que titilan y el Aullido animado. Disco de luna en el cielo si la del tutorial cae fuera del barrido.
- Todo con visible = false fuera del plano; ≥ 60 fps durante el plano.
- El «Continuará…» de la bajada solo salta con la panorámica vista.

Hecha cuando: al cruzar la puerta el caballero se asoma, la cámara recorre Lordania de la bahía a la Catedral y baja al poblado, y vuelvo a tener el control; puedo repetirla; luego bajo y sale «Continuará…». Guion t4_panoramica con una foto en cada encuadre (A, B y C).
```

## 10. `arte-panoramica-lordania` (arte)

```
arte-panoramica-lordania La maqueta low-poly de Lordania y los telones de la panorámica del tutorial. Lee docs/niveles/tutorial_04_prompt.md §1 (colores) y §5.6, y mira docs/mundo/mapa_lordania.png; mira también docs/niveles/tutorial_04_panoramica.png y usa docs/niveles/tutorial_04_panoramica.json como fuente. Ficha: arte_reglas.

Alcance:
- arte/escenario/lordania/panoramica.py: construye con el JSON una maqueta muy simple, a la distancia y el rumbo de cada lugar, con estas siluetas:
  - el poblado y el cruce, la calzada y las puertas de piedra;
  - la cordillera con su collado, la montaña oculta y el camino real cortado;
  - Galen Lorian y el castillo sobre su risco, asomando por encima del collado;
  - la meseta y el monte de la Catedral, con el volumen del Aullido;
  - el fiordo y la torre de la Atalaya;
  - el pico rojo de los Silvafauces;
  - el valle;
  - la bahía con los mástiles del cementerio y el remolino.
  Nada del interior de las cavernas de los Rumes.
- Render de noche, de cada capa (C2–C5) por separado, como panorámica cilíndrica de −120° a +75° con alfa (≈ 4096 × 1024), con la perspectiva aérea hecha en el color de cada capa. Las luces (poblado, pueblo pesquero, ventanas, la de la Atalaya, el castillo, la neblina violeta de la capital) salen como datos aparte, para los sprites de Godot. Nada de blanco puro.
- Si cambia mapa_lordania, volver a ejecutar el script tiene que bastar.

Primero, enséñame la capa C4 con C5 detrás en una imagen, y espera mi visto bueno a las siluetas.

Hecha cuando: en el juego, en los tres encuadres del guion, reconozco cada sitio del mapa de Lordania y la vista da ganas de ir.
```

## 11. `t4-atmosfera`

```
t4-atmosfera La atmósfera, el arte y el sonido del cierre del tutorial. Lee docs/niveles/tutorial_04_prompt.md §1, §6 y §8 (F8), y docs/niveles/tutorial_04_audio.md; mira docs/niveles/tutorial_04_mapa.png y docs/niveles/tutorial_04_camara.png. Ficha: acabado_visual. Parte de AtmosferaCamara y VegetacionCamara.

Alcance:
- Sustituye las cajas del tramo 4 por las piezas de kit-drazgo-sello (y el modelo del cristal en las tres copias).
- Luz de §6: haces de luna del pasillo y de la sala, antorcha, luces cobalto de los cristales y del sello, brillo turquesa del oratorio, resplandor del valle en el mirador. Sombras solo en la luna.
- Vegetación y paso del tiempo en el pasillo y la sala (nunca sobre la cara del relieve ni en la línea de tiro de los cristales). Partículas: motas cobalto junto a los hilos, turquesa en el oratorio, polvo de la puerta, luciérnagas del mirador.
- Sonido: emisores con nombre y sin grabación para lo que falte, como en el tramo 3. Actualiza docs/niveles/tutorial_04_audio.md con lo que ya suene. No descargues nada sin preguntarme.

Hecha cuando: el pasillo se ve viejo y tranquilo, la sala se entiende de un vistazo y el mirador da ganas de seguir; todo el tramo y la panorámica van a ≥ 60 fps a 1080p (amplía tutorial_rendimiento). Fotos por beat en arte/previews/tutorial_04/.
```
