# Estructura: escenario — tramos (`juego/scripts/escenario/`, el mundo continuo)

> Cómo se construye y se compone un nivel por tramos dentro de una sola escena. **Palabras clave:** tramo, mundo
> continuo, costura, proximidad, montaje, zona nueva, desplazamiento, terreno, rejilla, límites invisibles, bosque, esparcido, santuario,
> foso, rampa, ladera.

## Base y composición

### `tramo.gd` — `Tramo` (Node3D)
Contrato de un tramo, en **coordenadas locales** (su origen es el desplazamiento): cada subclase sobrescribe lo suyo.
- **Entrada:** datos (`desplazamiento()`, `mapa()`, `margen()`, `transitable()`, `altura()`, `altura_pisable()`,
  `zona_en()`, `suelo_en()`), aspecto (`color_suelo()`, `material_suelo()`), ganchos del bosque y del esparcido
  (`arboles_fijos()`, `arboles_forzados()` (abetos con copa que se plantan siempre: el seto de la repisa), `admite_arbol()`, `estorba_arbol()`, `arbol_muerto()`, `objetos_solidos()`,
  `admite_esparcido()`, `esparcido_hasta()`), relieve (`altura_fondo()`, `hueco()` y `caja_hueco()` para suelos que
  faltan, `suelo_seguro()`, `dano_caida()`) y `pasos_suelo()` / `construir_bosque()` / `pasos_esparcido()`.
- **Montaje** (`carga-por-proximidad`): el tramo no construye en `_ready`, sino en `pasos() -> Array[Callable]` (cada
  paso, idealmente < 8 ms; uno que devuelva un `Array` antepone esos subpasos, y su lambda se declara así, no `-> void`).
  `avanzar_montaje()` da uno; `montar()`, todos. Señal `terminado`, `montado`, `aplazado`. `recursos()` lista las escenas
  y modelos que instancia, para leerlos en segundo plano. **Un tramo nuevo declara los dos.** A medias está oculto y sin
  procesar.

### `nivel_por_tramos.gd` — `NivelPorTramos` (Node3D)
La lista de tramos y la conversión mundo ↔ local. Compone lo pisable (máximo), la altura (continua) y el dueño de cada
celda (orden de la lista y `mapa()`). Grupos `mapa` y `nivel`.
- **Carga por partes** (`menu-inicio`): `por_partes`, `separar_tramos()`, `anadir_tramo(t)`, `completar()`, señal `completado` (ya se puede jugar); las subclases hacen en `_al_completar()` lo que necesite los tramos iniciales.
- **Proximidad** (`carga-por-proximidad`): con `gradual` (`EstadoJuego.carga_gradual`: al jugar; con el piloto o `--script`, no) `iniciales()` son el primer tramo (pone al caballero como empieza la partida) y los que estén a < 45 m de `punto_de_aparicion()`; el resto lo monta `MontajeTramos`. **Quien hable con un tramo que puede estar lejos llama antes a `asegurar(t)`.**
- **Entrada:** `agregar_tramo()`, `zona_en()`, `suelo_en()`, `zona_poblada_en()` (false), `tramo_en()`, `dueno()`,
  `muestra()`, `vecindad()`, `transitable()`, `altura()`, `altura_pisable()`, `color_suelo()`, `suelo_seguro()`.

### `reglas_activacion.gd` — `ReglasActivacion` (RefCounted; reglas puras; `solo-lo-que-se-ve`)
Qué se duerme por lejanía (y qué toca montar: `urgente()`, `siguiente()`): `distancia_a_rect()`, `tramo_dormido()` (45/40 m, 2 s de espera, nunca en combate) y `ritmo()` de un personaje (`Ritmo`: completo, reducido fuera de pantalla, quieto a más de 40/38 m). **Pruebas:** `prueba_planes`.

### `activacion_tramos.gd` — `ActivacionTramos` (Node; hijo interno de `NivelPorTramos`; `solo-lo-que-se-ve`)
Duerme (ocultos y `PROCESS_MODE_DISABLED`) los tramos lejos del caballero y de donde mira la cámara; espera 2 s y no duerme si hay un `Enemigo.en_combate()`. Con `Tramo.bloquea_activacion()` (la panorámica) no toca nada. Al despertar, se hace visible y vuelve a procesar al tic siguiente (no todo en un fotograma). **Entrada:** `dormido(t)`, `NivelPorTramos.activacion`.

### `montaje_tramos.gd` — `MontajeTramos` (Node; hijo interno de `NivelPorTramos`; `carga-por-proximidad`)
Mientras se juega, monta el tramo pendiente más cercano a menos de `ReglasActivacion.MONTAR_TRAMO` (80 m): pide sus `recursos()` y su horneado en segundo plano y da pasos hasta `PRESUPUESTO_MS` (4 ms) por fotograma; al acabar queda dormido. A menos de 45 m sin estar entero, lo termina de golpe con aviso y lo cuenta en `forzados`. **Pruebas:** `tutorial_carga`.

### `acompana_caballero.gd` — `AcompanaCaballero` (Node3D; lo crea `AtmosferaTutorial`, cuelga del nivel)
`LunaJugador` y el viento del campamento: siguen al caballero por todo el nivel, con el tramo 1 dormido o no.

## Constructores (los usan los tramos)

### `horneado.gd` — `Horneado` y `terreno_horneado.gd` — `TerrenoHorneado` (Resource; `arranque-suelo`)
El relieve, la rejilla y las mallas del suelo, los límites y el reparto del bosque salen siempre igual: se guardan en
`juego/datos/horneado/` (un `.res` por tramo, en LFS, e `indice.json` con la firma) y al arrancar solo se leen. La firma
junta la lista de tramos y los fuentes de `Horneado.PREFIJOS`; si no coincide o falta algo, se calcula como antes y sale
un aviso. **Tras cambiar un mapa o un constructor: `hornear.bat`** (si no, falla `prueba_horneado`). En el juego
exportado no se comprueba la firma. **Ojo:** un dato nuevo que salga de montar el suelo o el bosque tiene que ir también
en `TerrenoHorneado`; un fuente nuevo que cambie el terreno, en `PREFIJOS`. En el tramo, `Tramo.cocido()`; en el nivel,
`usar_horneado`, `horneado_de()` y `ficha_tramos()`.
- **Entrada:** `Horneado.leer()`, `guardar()`, `firma()`.

### `trozos.gd` — `Trozos` (RefCounted; `solo-lo-que-se-ve`)
Reparte lo repetido en celdas de 25 m del mundo (`LADO`), un `MultiMeshInstance3D` por celda (`nombre`, `nombre_1`...: se buscan por prefijo). **Entrada:** `celdas()` (pura), `multimallas()`. Lo usan `ConstructorBosque` y `Esparcido`. **Pruebas:** `prueba_planes`, `tutorial_decorado`.

### `constructor_terreno.gd` — `ConstructorTerreno` (RefCounted)
Rejilla de 0,5 m alineada en el mundo: malla «Terreno», colisión «SueloColision» (en trozos de 8.000 triángulos) y «Limites» invisibles (capa
`Capas.LIMITES`: los personajes chocan, las flechas pasan). En un hueco sin suelo no hay malla, colisión ni pared. Fuera
de `vecindad()` mide con los datos del tramo (es casi todo el mundo y ahorra segundos).
- **Entrada:** `construir()` (con lo horneado, `pasos_de_lectura()`; si no, `_medir()`, `_malla()`, `_limites()`), `punto()`, `s_en()`,
  `s_propio_en()`, `h_en()`.

### `constructor_bosque.gd` — `ConstructorBosque` (RefCounted)
Muros de árboles y bosque de fondo («Troncos», `Arboles*`). Reparte con lo pisable del propio tramo y **filtra
después** (`_se_queda()`): filtrar dentro del reparto cambiaría las variantes de todo el bosque.
- **Entrada:** `construir()`: `_repartir()` (lo que se hornea, con el estado del azar) y `_dibujar()` (los nodos).

### `esparcido.gd` — `Esparcido` (Node3D)
Piedrecitas, hojas y matas con `MultiMeshInstance3D`, según la distancia a lo transitable; semilla fija.

## Los tramos del tutorial

### `tramo_campamento.gd` — `TramoCampamento` (Tramo), «Tramo1», posición (0, 0, 0)
El tutorial de `MapaTutorial`: puente, agua, bosque, rocas, objetos y un `Marker3D` por beat (el de «Inicio» es el sitio de reaparición hasta formar un memorial: grupo `reaparicion`, meta `mirar`). Crea `TutorialInicio`,
`TutorialCombate`, `SecuenciaRuinas`, `AtmosferaTutorial`.
- **Secciones:** «Puente y agua», «Bosque», «Rocas, objetos y marcadores».

### `tramo_ruinas.gd` — `TramoRuinas` (Tramo), «Tramo2», posición (74, 0, −55,5)
El santuario de Elanda : suelo, `DecoradoRuinas`, `VegetacionRuinas`, `AtmosferaRuinas` (atajo `atmosfera`), bosque, esparcido, un `Marker3D` por beat (`T2_B01`…`T2_B20`), los combates (`TramoRuinasCombates`, atajo `combates`), los arqueros (`TramoRuinasArqueros`, atajo `arqueros`),
la sala del foso (`SecuenciaFoso`, atajo `foso`), su `PuertaDrazga` (atajo `puerta`); ya no lleva el «Continuará…» (está en el tramo 4). Su dibujo (`MapaRuinas.MAPA`) mide 125 de ancho: acaba donde empieza el del tramo 3. Caer aquí quita `dano_caida_vacio`. Lo pisable y la altura salen de `campo()` (un `CampoRuinas`, calculado al primer uso).
- **Entrada:** el contrato de `Tramo`.


### `tramo_ruinas_combates.gd` — `TramoRuinasCombates` (Node3D; hijo de `Tramo2`, lo crea `TramoRuinas`)
Los combates del santuario: ③ patio (P1, P2) y ⑥ plaza (F1–F4), con sus triggers, el recorrido de F1, las tres salidas de la plaza (F2 oeste, F3 este, F4 sur) y el cerco que cierran,
el zoom ×1,15, la llamita de F1 (fija) y `reiniciar_mundo()` (todo vuelve a su estado inicial al morir o descansar). Modelo: `TutorialCombate`.
- **Entrada:** `apagar()` (los guiones `t2_limites` y `t2_limites` juegan sin enemigos), `crear()` (estática: pone un enemigo del tutorial en su puesto; también la usa `TramoRuinasArqueros`; toma la altura de `MapaRuinas`, así que solo sirve en el tramo 2); estado público `p1`…`f4`,
  `patio_activado`, `plaza_activada`, `combate_activo`; todos los valores, exportados.
- **Secciones:** «Construcción» (`_crear_patio()`, `_crear_plaza()`), «Bucle» (`_physics_process()`, `_mover_ruta()`,
  `_sacar_f4()`, `_vigilar_zoom()`).
- **Pruebas:** guiones `t2_emboscada`, `t2_muerte_plaza`. **Mecánicas:** [tutorial](../mecanicas/tutorial.md).

### `tramo_ruinas_arqueros.gd` — `TramoRuinasArqueros` (Node3D; hijo de `Tramo2`, lo crea `TramoRuinas`, atajo `arqueros`)
Los arqueros del santuario: ⑧ presagio (trigger x = 46, sale una flecha de la repisa al poste), ⑨ E1, E2 (con espada, en la repisa; E2 suelta esperanza) y S1, ⑪ umbral (trigger
z = 47,5: primera salva sin adelanto y en tiempo normal, aviso `t2_rodar`), ⑫ salvas con el director, G1 (trigger z = 34,
recorrido guionizado pegado al suelo; deja de perseguir con el caballero en la galería) y zoom lejos obligado mientras quede
un arquero (escalinata y galería), ⑬ A1–A3 se reagrupan en una línea al entrar en la galería (marcha guionizada), turnos
(salvas a menos de 9 m de la línea) y G3, que se alza detrás del caballero; G2. Crea los enemigos con
`TramoRuinasCombates.crear()`. Gobierna un `DirectorDisparos` (A1–A3): salva en la forma «escalinata», turnos/salvas en «galeria» y «d3».
- **Entrada:** `apagar()` (los guiones sin enemigos), estado público `a0`, `s1`, `a1`…`a3`, `g1`…`g3`, `director`, `agrupados`, `g3_alzado`,
  `presagio_disparado`, `salva_disparada`, `g1_activado`, `zoom_activo`, `aviso_visible`; valores exportados.
- **Secciones:** «Bucle» (`_physics_process()`), «⑧ Presagio», «⑪ Umbral», «Aviso de rodar», «⑫ ⑬ Salvas, turnos, línea de arqueros y zoom»
  (`_gobernar_director()`, `_modo_acoso()`, `_vigilar_zoom()`, `_mover_ruta()`, `_vigilar_g1()`, `_agrupar()`/`_mover_marcha()`,
  `_vigilar_g3()`/`_alzar_g3()`), `_alzar_emboscada()` (A1–A3 y G2 dormidos hasta el umbral), `reiniciar_mundo()`.
- **Pruebas:** guiones `t2_salvas`, `t2_galeria`. **Mecánicas:** [tutorial](../mecanicas/tutorial.md), [enemigos](../mecanicas/enemigos.md).

### `mapa_ruinas.gd` — `MapaRuinas` (RefCounted; datos puros, coordenadas locales)
Los datos de `docs/niveles/tutorial_02_nivel.json`: `FORMAS` (polígonos, discos y caminos), `PENDIENTES`, `RAMPA`,
`FOSO`, muros, pilares, columnas, árboles, `BEATS`, `PUESTOS_ARQUEROS` y los puestos de los
combates (`PATIO_*`, `PLAZA_*`, `PLAZA_SALIDAS`) y de los arqueros (`PRESAGIO_ORIGEN`, `REPISA_E1`, `REPISA_E2`, `PATIO_S1`, `ESCALINATA_*`, `GALERIA_G2`, triggers `PRESAGIO_TRIGGER_*`, `SALVA_TRIGGER_*`).
- **Entrada:** `transitable()`, `altura()`, `forma_en()`, `zona_en()`, `suelo_en()`, `en_foso()`, `altura_escalinata()`,
  `altura_rampa()`, `alto_muro_reten()`, `admite_arbol()`, `tapa_desvio()`.
- **Secciones:** formas, muros y piezas, puntos, consultas; la rampa en zigzag, al final.

### `campo_relieve.gd` — `CampoRelieve` (RefCounted)
El relieve de un tramo en una rejilla de 0,5 m: distancia a lo pisable y altura. Fuera de lo pisable es una ladera que cae y **nunca
tapa** a quien está detrás (se recorre de noroeste a sureste, como mira la cámara). Las filas se miden en un solo hilo (repartidas en hilos no tardaban menos y cerraban el motor). Es la parte común: cada
subclase da sus formas y alturas (`_lista_formas()`, `_altura_forma()`, `_techo()`, `_es_pendiente()`, `_levanta_ladera()`, `_alto_ladera()`, `_es_costura()`, `_retocar()`) y llama a `calcular()`.
- **Entrada:** `s()`, `h()`, `losas()`.

### `campo_ruinas.gd` — `CampoRuinas` (CampoRelieve)
El relieve del tramo 2 a partir de `MapaRuinas`: la costura «entrada» sin ladera, la rampa, el muro de contención de la escalinata y el borde del foso.

### `campo_camara.gd` — `CampoCamara` (CampoRelieve)
El relieve del tramo 3 a partir de `MapaCamara`.

### `encuadre_zona.gd` — `EncuadreZona` (Node)
Zona en la que la cámara se pone de lejos y no deja acercarse (hoy, la sala del foso: `TramoRuinas.encuadre_foso`).
- **Entrada:** `sostener(activo)`: la mantiene aunque el caballero salga (un combate con gente viva).

### `decorado_ruinas.gd` — `DecoradoRuinas` (RefCounted)
Lo que tiene colisión, vestido con el kit drazgo (`KitDrazgo`): muros del atrio y del foso, arco, muro de contención,
pilares (columna del kit a 2/3), columnas rotas, troncos, poste, relieve, jambas, braseros y antorchas (`solidos`). Llama a `EscalerasRuinas` y `MuroRetenRuinas`.

### `desvios_ruinas.gd` — `DesviosRuinas` (Node3D)
Lo que premia explorar el santuario: las estatuas de Elanda E1–E5 (con musgo, `EstatuaDiosa`, salvo E2 y E3, `EstatuaRota`; con su
«Observar» en E1–E4), las ocho vasijas y las dos llamitas, según `MapaRuinas.ESTATUAS`, `VASIJAS` y `LLAMITAS`. El
«Observar» de una estatua en zona de enemigos se apaga mientras quede alguno en pie (`Memorial.vivos()`).
- **Entrada:** `solidos` (huella de las estatuas), `_observar()`. **Pruebas:** guion `t2_limites`.

### `fin_provisional.gd` — `FinProvisional` (Node3D)
Segmento que, al llegar a él, saca «Continuará…» y carga la demo (`a`, `b`, `escena_siguiente`, tiempos; `cruzado`; `puerta` opcional: si la hay, no salta hasta que esté abierta).
Hoy está al final del tramo 5 (⑭, línea z = 2,5, `MapaDescenso.FIN_A`/`FIN_B`; `TramoDescenso.fin`, sin `puerta` ni `permitido`). `permitido` (`Callable` opcional, `() -> bool`): si da falso no salta.

### `secuencia_foso.gd` — `SecuenciaFoso` (Node3D; hijo de `Tramo2`, lo crea `TramoRuinas`, atajo `foso`)
La sala del foso: ⑯ trigger y encuadre, ⑰ la escena de K contra los magos (guion con esperas; todos los tiempos
exportados), crea a K y a M1–M4, pone en marcha `TramoRuinasMagos` y hace ⑲ (llamita, puerta, memorial de K).
- **Entrada:** `apagar()` (guiones que la cruzan probando otra cosa: sin actores y con la puerta abierta), estado público
  `k`, `magos`, `combate`, `memorial`, `en_cinematica`, `llamita`. **Señales:** `cinematica_terminada`, `magos_derrotados`,
  `cierre_terminado`, `memorial_listo`; `reiniciar_mundo()` (los magos vuelven con la vida llena si K no está enterrado).
- **Secciones:** «⑯ ⑰ La cinemática» (`_cinematica()`, `_guion()`), «⑲ El cierre» (`_cierre()`, `_montar_memorial()`).
- **Pruebas:** guiones `t2_foso_cinematica`, `t2_foso_devolver`, `t2_foso_muerte`. **Mecánicas:** [tutorial](../mecanicas/tutorial.md).

### `tramo_ruinas_magos.gd` — `TramoRuinasMagos` (Node3D; hijo de `SecuenciaFoso`)
⑱: gobierna el `DirectorDisparos` de los magos (cuándo corre, calma tras devolver o tras un rescate, borrar bolas al
morir), los avisos `t2_devolver` y `t2_devolver_recordatorio` y el zoom lejos mientras quede un mago.
- **Entrada:** `preparar(magos, jugador, interfaz, encuadre, recien)`, `apagar()`; valores exportados.
- **Usa:** `RecordatorioDevolucion`. **Pruebas:** guiones `t2_foso_devolver`, `t2_foso_muerte`.

### `puerta_drazga.gd` — `PuertaDrazga` (Node3D; hija de `Tramo2` y de `TramoSello`)
La losa drazga que se hunde: la de la salida del santuario (pieza `puerta_losa`, fina en X: se gira) y la grande de la sala del sello (`pieza = PIEZA_GRANDE`: `puerta_losa_grande` con `Marco` fijo, `Losa` que se hunde con `SelloIzq`/`SelloDer`, `CentroSello` y los choques del marco y de la losa; no se gira, el frente va a +Z). `losa` es el nodo que baja (en la grande, un envoltorio de la `Losa` de la pieza). Cerrada tiene colisión, que se mantiene hasta el final de la apertura.
- **Entrada:** `abrir()` (= `abrir_con_atascos(t_abrir, [])`, 3 s), `abrir_con_atascos(segundos, atascos)` (cada atasco `[fracción, pausa]`; `segundos` es solo movimiento, las pausas se suman; sacudida, polvo y sonido en cada tirón; señal `atasco(indice)`), `estremecer(cm, segundos)` (cede `cm` cm, acumulativo; señal `estremecida`), `abrir_ya()` (corta una apertura en curso), `esta_abierta`, `abriendose`, `es_grande()`, `centro_sello`, `sello_izq`, `sello_der`, `marco`. **Estática pura:** `progreso(t, segundos, atascos)` (fracción hundida; sinusoidal entre atascos, parada en cada uno) y `duracion_total()`. **Señales:** `abierta`. **Pruebas:** guiones `t2_foso_devolver`, `t4_sala_sello`; unitaria `prueba_jefe` (`apertura_*`).

### `sala_sello.gd` — `SalaSello` (Node3D; hija de `TramoSello`; `t4-sala-sello`)
El puzle de la sala del sello (tutorial 04 ⑦–⑨): monta los cristales CO (26,5, 15) y CE (37,5, 15) del tramo 4 (`cristal_drazgo.tscn` ×1,0, centro a 3,6 m, alcance 14 m, no interactuables) sobre los pedestales del decorado, un `HiloLuz` de cada uno al `CentroSello` de la puerta, el `SelloPuerta`, el borde de los pilares (un bordillo bajo de piedra, solo visual, a 0,9 m del plinto, y justo en él un muro invisible fino de capa `LIMITES`, 4 cajas por plinto: más cerca la bola fijada revienta contra el plinto, medido en el guion) y el interactuable de la puerta (`t4_abrir`, radio 1,8 m, a 1,3 m delante). `leer_puerta()`: `t4_puerta_sellada` y la primera vez arranca la cuenta de 60 s (`PistaSello`; sin ningún cristal fijado sale `t4_fijar` 8 s, una vez). `_al_romper(lado)`: hilo recogido (0,4 s), mitad apagada (0,6 s), la puerta cede 5 cm en 0,6 s, el otro cristal se intensifica (`intensificar()` y su hilo ×1,5), indicador en `EstadoJuego`. Al romper el segundo, `_abrir()`: cámara a la puerta (`enfocar(.., 1,0 s, peso 0,5)`, sin quitar el control), pausa de 0,6 s, `SelloPuerta.deshacer(1,0)`, `abrir_con_atascos(7,0, [[0,3, 0,5], [0,65, 0,7]])` y `volver_al_jugador(1,2)`; `EstadoJuego.puerta_sello_abierta`. Se monta según `EstadoJuego` (cristal roto = sin cristal ni hilo y su mitad apagada; los dos rotos o puerta abierta = hundida y sin sello). Todos los tiempos, `@export`.
- **Entrada:** `puerta` (la pone `TramoSello`), `cristales[OESTE/ESTE]`, `hilos`, `sello`, `interactuable`, `pista`, `leer_puerta()`, `abrir_ya()` (avance «mirador» y F9), `abriendose`, `punto_cristal(lado)`, `lecturas`, `avisos_pista`, `vedados`. **Señales:** `puerta_abierta`, `cristal_roto(lado)`. **Pruebas:** guion `t4_sala_sello`.

### `sello_puerta.gd` — `SelloPuerta` (Node3D) y `hilo_luz.gd` — `HiloLuz` (Node3D) (`t4-sala-sello`)
`SelloPuerta`: las dos mitades del sello cobalto de la puerta grande (`SelloIzq` = lado de CO, `SelloDer` = lado de CE; cada una con su material, copia del del kit) (`t4-atmosfera`: lleva `luz`, una `LuzSello` cobalto sin sombra a 3,0 m, 5 m, que baja con cada mitad apagada y se va al deshacerse). Laten con el periodo y el brillo de su cristal (`periodo_izq/der`, `brillo_izq/der`, los pone `SalaSello`). **Entrada:** `montar(izq, der)`, `apagar_mitad(lado, segundos)` (con 0 s, ya apagada y sin sonido), `deshacer(segundos)` (fogonazo, motas, se ocultan; `deshecho_del_todo`), `deshacer_ya()`, `izq_encendida`, `der_encendida`, `deshecho`. `HiloLuz`: rayo fino (0,05 m) del cristal al sello con un pulso por segundo; extremos globales con `unir(cristal, puerta)`. (`t4-atmosfera`: lleva `Motas`, 10 `CPUParticles3D` cobalto a lo largo del hilo que se paran al recogerse.) **Entrada:** `engordar(factor)`, `recoger(segundos)` (el extremo del cristal se retrae hacia la puerta y se borra; señal `recogido`), `extremo_visible()`, `factor`, `recogiendose`. **Pruebas:** guion `t4_sala_sello`.

### `pista_sello.gd` — `PistaSello` (RefCounted; regla pura; `t4-sala-sello`)
La cuenta de 60 s de la sala: `empezar()` (la primera lectura de la puerta; releer no reinicia), `avanzar(delta, alguno_fijado, puerta_abierta)` devuelve `true` una sola vez si toca y no se fijó ningún cristal. **Pruebas:** unitaria `prueba_jefe` (`sello_*`), guion `t4_sala_sello`.

### `sombra_foso.gd` — `SombraFoso` (MeshInstance3D; hija de `SecuenciaFoso`)
La oscuridad sobre la sala del foso hasta que empieza la cinemática: pasada a pantalla completa
(`arte/shaders/sombra_foso.gdshader`) que ennegrece lo que cae dentro de dos cajas. Un muro más alto no sirve: la cámara
está de ese lado y taparía al caballero.
- **Entrada:** `levantar(s)`, `oscuridad_en(p)` (estática, la misma cuenta que el sombreador). **Pruebas:** guion `t2_foso_cinematica`.

## El tramo 3, «La cámara de la llama»

### `tramo_camara.gd` — `TramoCamara` (Tramo), «Tramo3», posición (188, 0, −71)
El pasillo tras la puerta drazga del foso, la escalinata, la cámara del jefe (octógono de 16 × 16 m) y la salida: suelo (`CampoCamara`), `DecoradoCamara`, bosque, esparcido, un `Marker3D` por beat (`T3_B01`…`T3_B10`). Va antes que el tramo 4 en la lista: en la costura sus celdas ganan a las del tramo 4 (`MapaSello.MAPA` acaba en z = 46) y las del tramo 2 le ceden las suyas (`MapaRuinas.MAPA` acaba en x = 11 de aquí). Zona de enemigos `t3_camara` (solo la cámara). Un árbol que se pondría entre la cámara de juego y lo pisable se criba (`tapa_lo_pisable()`).
- **Entrada:** el contrato de `Tramo`; `apagar()` (= `apagar_combate()`), `campo()`. `tapa_lo_pisable()` mira lo pisable de todo el nivel (el pasillo del tramo 4 empieza donde acaba su salida). Crea también la vista arcana (`arcano`: `ArcanoCamara`, antes del combate) y los dos `SelloBrasas`, la noche (`atmosfera`: `AtmosferaCamara`, antes que el combate; y `VegetacionCamara`) y el `CombateMagoNegro` (`combate`, `sello_entrada`, `sello_salida`; `atmosfera.vincular()` los enlaza); `apagar_combate()` lo desconecta (guiones de recorrido).

### `combate_mago_negro.gd` — `CombateMagoNegro` (Node3D; hijo de `TramoCamara`)
El director de toda la pelea (`reiniciar_mundo()`: si el caballero murió en pleno combate y el jefe no está vencido, todo desde la fase 1): estados `ESPERA` (umbral z = 25), `CINEMATICA`, `ENTRADA` (entrada corta de 1 s si ya se vio), `FASE1`, `CAMBIO` (2,5 s entre fases), `FASE2`–`FASE4` (vuelo) y `DERROTA`. Reloj de la bola de la fase 1 (8 s; espera a un solo fuego: `fuego_libre()`), aviso `t3_ve_a_por_el` (solo fase 1), retirada tras herir, **cámara de duelo** (`camara.duelo()` desde `_empezar_fase1`), **recordatorio de devolver** en las fases 2–4 (`RecordatorioDevolucion`, `t2_devolver_recordatorio`), bloqueo del director de tiros según el estado (`_bucle_vuelo`), derrota (`_al_derrotar`, `punto_de_caida()`: clip, esqueletos desmoronados, caballero sin poder ser herido) y reinicio absoluto al reaparecer. Hijos: `Cinematica`, `MagoNegro`, `Lacayos`, `FasesVuelo` y `Derrota`. **Entrar por:** `_cruzado`, `_bucle_fase1`, `_bucle_vuelo`, `_al_cambiar_fase`, `_al_terminar_cambio`, `_al_derrotar`, `recargar_vencido`, `_reiniciar_todo`. Con `mago_negro_vencido` la recarga no repite nada (`recargar_vencido`: sin jefe ni esqueletos, la sala como la dejó la derrota). Ayudantes de la derrota: `farolillo_global()`, `ocultar_farolillo()`, `llama_a_la_pila()` (la llamita vuela a la pila y, al llegar, se esconde y sale la señal `llama_llego`: resurge el cristal, no se enciende la llama blanca); el hijo `Derrota` (`DerrotaMago`) lleva el resto. **Pruebas:** `t3_ritual`, `t3_fase1`, `t3_fase2`, `t3_fase4`, `t3_resurreccion`, `t3_muerte_jefe`, `t3_limites`, `t3_derrota`, `t3_sombrero`, `t3_recarga`.

### `lacayos_mago.gd` — `LacayosMago` (Node)
Los nueve esqueletos (`MapaCamara.LACAYOS`: espada, escudo y magos; sin arqueros): corro, marcha a los puestos, `DirectorDisparos` por turnos, dos `EscoltaMago`, cuentas y `HiloResurreccion` de cada caído, `herir_jefe`, `desmoronar_todos`. `t3-fases-vuelo`: `pausar_combate()` (cambio de fase), `alzar_en_corro()` (los nueve se alzan a la vez en el corro y al terminar `empezar(espera_tiros_f4, false)`: L4 y L5 acosan, intervalo de tiro `intervalo_tiro_f4`; señal `alzados_en_corro`). **Pruebas:** `t3_resurreccion`, `t3_fase1`, `t3_fase4`.


### `fases_vuelo_mago.gd` — `FasesVueloMago` (Node; hijo de `CombateMagoNegro`)
Los cambios de fase y los ciclos de vuelo de las fases 2–4 (`t3-fases-vuelo`). `cambiar(fase)`: 2,5 s con el jefe invulnerable y sin fuego (vuela a la pila, `conjuro_grande`; al soltarlo, → 2: los esqueletos se desmoronan y sube a 2,2 m; → 3: braseros violeta y temblor; → 4: los nueve se alzan en el corro). Ciclos: fase 2 en orden con una bola por esquina; fases 3 y 4 al azar sin repetir con ráfaga de tres; en la 4, `hueco_de_tiro` (L6–L9 solo tiran ahí). Las esquinas son los braseros (`MapaCamara.BRASEROS`) y las elige `PlanEsquinas`. Todo con un «token» que cancela lo viejo (`parar()`, `detener()`). Tiempos y velocidades, todos `@export` por grupo.
- **Entrada:** `construir(combate)`, `cambiar(fase)`, `parar()`, `detener()`. **Estado público:** `fase`, `hueco_de_tiro`, `esquina`, `historial`, `disparos`, `azar` (semilla para los guiones), `braseros`. **Señales:** `cambio_empezado`, `cambio_terminado`, `esquina_elegida`, `bola_soltada`.
- **Pruebas:** `t3_atmosfera`, `t3_fase2`, `t3_fase4`, `t3_muerte_jefe`.

### `braseros_camara.gd` — `BraserosCamara` (RefCounted)
Los cuatro braseros de la cámara (las luces `LuzBrasero1…4` que pone `AtmosferaCamara`): `pintar(violeta, segundos)`, `llamear(i, tras)` (sube su luz antes de llegar el jefe), `bajar(segundos, fracción)` (el final: naranja débil; `bajo`) y `reiniciar(segundos := 0)` (también lo usa la derrota para volver a naranja).
- **Pruebas:** `t3_fase2` (llamear), `t3_fase4` (violeta), `t3_muerte_jefe` (vuelven a naranja), `t3_atmosfera` (bajar).

### `cinematica_mago.gd` — `CinematicaMago` (Node)
La cinemática de ④ (tiempos exportados, 6,6 s) y la `entrada_corta()`. **Pruebas:** `t3_ritual`.

### `sello_brasas.gd` — `SelloBrasas` (Node3D)
Pared de fuego que bloquea a los personajes (`Capas.LIMITES`) y no a los proyectiles: `encender`, `apagar`, `apagar_al_centro(segundos)` (de las puntas al centro: el cierre de ⑩), `esta_bloqueando`. **Pruebas:** `t3_ritual`, `t3_muerte_jefe`, `t3_sombrero`.

### `hilo_resurreccion.gd` — `HiloResurreccion` (Node3D)
Anillo de cuenta, montón de huesos y rayo violeta fino e inestable (tres hebras que se rehacen cada 0,055 s) del bastón al caído: `poner_progreso`, `conectar_hilo`, `romper`, `quitar`. **Pruebas:** `t3_resurreccion`.

### `mapa_camara.gd` — `MapaCamara` (RefCounted; datos puros, coordenadas locales)
Datos de `docs/niveles/tutorial_03_nivel.json`: `FORMAS` (pasillo, escalinata, cámara, salida), `MUROS` (línea, grosor, alto: 5 m al norte y al oeste, 1 m al sur y al este, 2,5 m junto al pasillo), pila, columnas, media columna, braseros, arco, antorcha, vasija, `BEATS`, `DESPLAZAMIENTO`, `MAPA`.
- `vista-arcana`: `MUROS` parte el pretil este en dos (el tramo de (28,5, 16,75) a (28,5, 19,25) lo pone `ConjuntoArcano`) y `ARCANO_*` reúne los datos del puente, el oratorio, el altar, la llamita, las vasijas y su oro, los pilares, la deriva y el zumbido; `huellas_arcanas()` y `en_huella_arcana(p, margen)` son las consultas (árboles, esparcido, `pisa`).
- **Entrada:** `transitable()`, `altura()`, `altura_escalinata()`, `zona_en()`, `suelo_en()`, `losas()`, `admite_arbol()`.

### `decorado_camara.gd` — `DecoradoCamara` (RefCounted)
Los muros del pasillo, donde el suelo es llano, son piezas del kit (`muro_alto_2`, una `hornacina` en `NICHOS`); en la rampa quedan en caja. Lo que tiene colisión: muros como cajas partidas en piezas de 2 m (siguen la escalinata), pila y media columna (prismas), columnas rotas, braseros, arco y panel de relieve del kit drazgo, mástil de la antorcha y vasija vacía. `t3-atmosfera`: los muros de 5 m no llevan malla de caja, los viste `_monumental()` con el kit (`MONUMENTALES`: muros, contrafuertes; `GRABADOS`: los cinco, colgados del `Hueco`; media columna, `pila_ritual`, `circulo_ritual`); la colisión es la de siempre. Los pretiles y los muros del pasillo siguen en caja con `_pretil()`, aislado para cambiarlo por una pieza propia del kit (tarea pendiente). La luz y la llama de la pila son de `AtmosferaCamara`.
- **Entrada:** `construir()`, `solidos`.

### `atmosfera_camara.gd` — `AtmosferaCamara` (`Atmosfera`; hija de `Tramo3`, antes que el combate)
La noche de la cámara y de su pasillo (`t3-atmosfera`): dos lunas sin sombra en el pasillo y la escalinata, polvo en la luna (`PolvoPasillo`), chispas de la antorcha (`ChispasAntorcha`) y luciérnagas fuera del pretil; haz de luna sobre la pila (la única luz con sombra; el brasero P3 la perdió para llegar a 60 fps) y haz de la salida (apagado hasta que cae el sello de salida), braseros `LuzBrasero1…4` y `LuzAntorcha` (`LuzParpadeo`), la llama blanca `LlamaPila` (la mueve y esconde `CombateMagoNegro`, que la busca por nombre), `LuzPila` y `ResplandorPila` (en lo alto de la escalinata) que laten cada 4 s y se apagan con la llama, `MotasPila`, luciérnagas tras el arco y los emisores (`brasas`, `viento`; `CantoRitual` mudo). Al caer el jefe (`mago.derrotado`, enlazado en `vincular()`) calla el ambiente y baja los braseros (`BraserosCamara.bajar`). No toca la niebla volumétrica: `AtmosferaRuinas` ya la deja en 0,006 a esa altura.
- **Entrada:** `vincular(sello_salida, combate)`, `callar_ambiente()` (heredada), `pila_cobalto(s)` / `pila_apagada(s)` / `esta_pila_cobalto()` (el cristal de la pila sustituye a la llama blanca: luz, resplandor y motas a cobalto, latido de 2,0 s; al romperlo, a oscuras; `t3-cristal-pila`); estado público `luz_pila`, `luz_escalinata`, `llama_pila`, `motas`, `haz_pila`, `haz_salida`.
- **Pruebas:** guion `t3_atmosfera`, `tutorial_rendimiento`. **Mecánicas:** [acabado_visual](../mecanicas/acabado_visual.md).

### `vegetacion.gd` — `Vegetacion` (Node3D; base) y `vegetacion_camara.gd` — `VegetacionCamara` (hija de `Tramo3`)
`VegetacionCamara` también viste el pasillo y la escalinata (`RAICES_PASILLO`, `HIEDRA_PASILLO`, `LOSAS_PASILLO`, `SILLARES_PASILLO`, `Musgo`: sillares bajos en el borde del camino, nunca tapan el panel de relieve). `Vegetacion` reúne lo común de `VegetacionRuinas` y `VegetacionCamara`: `_tubo` (raíces y ramas), `_mata`, `_multi` (`MultiMeshInstance3D`), materiales (`madera_decorado`, `copa`) y mallas (`_malla_sillar`, un cubo de lado 1, también es de la base desde `t4-atmosfera`). `VegetacionCamara`: `Raices`, `Hiedra`, `Losas` (levantadas junto a los muros) y `Derrumbe` (junto al arco, por fuera), todo sin colisión y fuera del suelo de la pelea. **Ojo:** tipa a su padre como `Tramo`, nunca `TramoCamara` (el ciclo entre scripts deja fugas al cerrar).
- **Pruebas:** `t3_atmosfera`; unitaria `prueba_mapas_camara_sello`.

### `mapa_camara_atmosfera.gd` — `MapaCamaraAtmosfera` (RefCounted; datos puros)
Haces, fuegos (cuál lleva sombra), pila y resplandor, partículas, emisores (con y sin grabación), raíces, hiedra, losas y derrumbe de la cámara. `admite_estorbo(p)`: dentro de la sala solo a menos de 1 m del borde.
- **Pruebas:** `prueba_mapas_camara_sello`.

## El tramo 4, «El sello drazgo»

### `tramo_sello.gd` — `TramoSello` (Tramo), «Tramo4», posición (188, 0, −115)
El pasillo del relieve, la escalinata, la sala del sello, el mirador y el arranque de la bajada (tarea `t4-greybox`; vestido con el kit y de noche en `t4-atmosfera`): suelo (`CampoSello`), `DecoradoSello`, `AtmosferaSello` (`atmosfera`), `VegetacionSello`, bosque, esparcido, un `Marker3D` por beat (`T4_B06`…`T4_B11`) y la `Panoramica` (`t4-panoramica`). Su dibujo (`MapaSello.MAPA = Rect2(0, 0, 48, 46)`) acaba donde empieza el del tramo 3 (que va antes y gana donde se solapan; la salida del tramo 3 llega a (20, 46) y el pasillo empieza en z = 47). Sin zonas de enemigos ni checkpoint. Un árbol que se pondría entre la cámara de juego y lo pisable se criba (`tapa_lo_pisable()`, mirando el eje y los dos lados de la copa).
- **Entrada:** el contrato de `Tramo`; `panoramica`, `sala` (la `SalaSello`), `atmosfera` (la `AtmosferaSello`), `puerta` (la `PuertaDrazga` de la sala; `abrir_ya()` es el atajo de los guiones), `apagar()` (desactiva la panorámica), `campo()`.

### `mapa_sello.gd` — `MapaSello` (RefCounted; datos puros, coordenadas locales)
Datos de `docs/niveles/tutorial_04_nivel.json`: `FORMAS` (salida del tramo 3, pasillo, escalinata, sala, umbral, mirador, bajada; se solapan ≥ 0,5 m en cada unión porque el límite invisible sigue la línea «distancia = 0»), `MUROS` (línea, grosor, alto: 2,56 m —`muro_alto` del kit— al oeste y al norte del pasillo, 5 m al norte, noroeste, noreste y oeste de la sala, pretil de 1 m en el resto y en la balaustrada del mirador), `PUERTA`/`PUERTA_TAM` (6 × 4,5 × 0,8 m), `PEDESTALES`, `ROCAS`, `RELIEVE`, `BEATS`, `FIN_A`/`FIN_B`, `RUTA` (recorrido de referencia de los guiones), `AVANCE_SALA`/`AVANCE_MIRADOR` (32, 10,4: justo tras la puerta), `PANORAMICA_A/B` (trigger z = 9,5, x de 29 a 35), `ASOMO` (32, 3,6), `CONTEMPLAR` (32, 3,3), `DESPLAZAMIENTO`, `MAPA`.
- **Entrada:** `transitable()`, `altura()`, `altura_escalinata()`, `forma_en()`, `zona_en()` (siempre vacía), `suelo_en()`, `losas()`, `admite_arbol()`.

### `campo_sello.gd` — `CampoSello` (CampoRelieve)
El relieve del tramo 4 a partir de `MapaSello` (`salida3` es la costura, sin ladera). Al norte del mirador y al este de la sala la ladera cae como en los demás tramos; el límite invisible lo pone `ConstructorTerreno` (4 m sobre el suelo, ≥ 3 m).

### `decorado_sello.gd` — `DecoradoSello` (RefCounted)
Todo con piezas del kit drazgo (`t4-atmosfera`): una caja de choque por cada pieza de 2 m de muro (siguen la escalinata) y encima la pieza estirada al largo y al grosor de la caja —`muro_alto_2` en el pasillo (2,56 m), `muro_bajo_2` en los pretiles, `balaustrada_entera_2` en el mirador, y en la escalinata también estirada en alto hasta la misma coronación—; los muros de 5 m de la sala los viste `_monumental()` (`MONUMENTALES`: `muro_monumental_4/2` lisos y `contrafuerte_monumental`, sin grabados; la colisión es la de las cajas); dos `balaustrada_caida_2` por fuera del mirador (`ESCOMBROS`, sin choque); los dos pedestales (`pedestal_alto`: plinto de 2,4 × 1,3 m y columna); las rocas del mirador; el relieve (`relieve_baston`, 2,7 m, sin choque ni luz, mirando al sureste); el mástil de la antorcha (`DecoradoTutorial.antorcha`, en `MapaSelloAtmosfera.ANTORCHA`) y la puerta grande cerrada (`PuertaDrazga` con la pieza `puerta_losa_grande`, a lo largo de X). Los cristales, los hilos y el sello son de `SalaSello`; la luz, de `AtmosferaSello`.
- **Entrada:** `construir()`, `solidos`, `puerta`.

### `atmosfera_sello.gd` — `AtmosferaSello` (`Atmosfera`; hija de `Tramo4`; `t4-atmosfera`)
La noche del pasillo, la sala y el mirador (grupos `…_sello`, nodos `Haces`, `LucesCalidas`, `Sonido`): haz de luna de la escalinata (`haz_escalinata`, sin sombra) y de la sala (`haz_sala`: **la única luz con sombra del tramo**), `LuzAntorcha` (`LuzParpadeo`, en `luz_antorcha`) con sus `ChispasAntorcha`, `ResplandorValle` (`luz_valle`: cálido tenue bajo la balaustrada), `Polvo1/2` (en los haces), `PolvoPuerta` (cae despacio ante la losa), `Luciernagas1` (hacia la bajada) y los emisores: con evento (`BrasasAntorcha`, `VientoPasillo`, `VientoMirador`) y mudos (`VientoAcantilado`, `ValleLejano`, `GoteoPasillo`). Las luces cobalto de los cristales (`CristalDrazgo.alcance_luz` = 4 m en la sala, la pone `SalaSello`) y del sello (`SelloPuerta.luz`), las motas de los hilos (`HiloLuz`) y el brillo turquesa del oratorio (`ArcanoCamara`) son de sus dueños. No toca la niebla.
- **Entrada:** `haz_sala`, `haz_escalinata`, `luz_antorcha`, `luz_valle`, `callar_ambiente()` (heredada), `emisores`. Usa de la base `_pm_motas`, `_pm_polvo`, `_pm_brasas`, `_pm_luciernagas`, `quad()`.
- **Pruebas:** `t4_recorrido` (`_noche`), `t4_sala_sello`, `tutorial_rendimiento`; unitaria `prueba_mapas_camara_sello`. **Mecánicas:** [acabado_visual](../mecanicas/acabado_visual.md).

### `vegetacion_sello.gd` — `VegetacionSello` (`Vegetacion`; hija de `Tramo4`; `t4-atmosfera`)
`Raices`, `Hiedra`, `Losas`, `Sillares` y `Musgo` del pasillo, la sala y el mirador, sin colisión; los datos de `MapaSelloAtmosfera` llevan la altura relativa al suelo de cada punto (`_absoluto()` la suma). Nada a menos de 1,2 m del relieve, ni dentro de la sala a más de 1 m del borde ni en la línea de tiro. **Ojo:** tipa a su padre como `Tramo`, nunca `TramoSello` (ciclo entre scripts: fuga al cerrar). **Pruebas:** `t4_recorrido`, unitaria `prueba_mapas_camara_sello`.

### `mapa_sello_atmosfera.gd` — `MapaSelloAtmosfera` (RefCounted; datos puros, coordenadas locales)
`HACES` / `HAZ_SOMBRA`, `FUEGOS` y `ANTORCHA` (27,6, 33,4: mástil exento delante del muro; a más de 6 m del relieve), luces (`ALCANCE_LUZ_CRISTAL` 4 m, `SELLO_*`, `VALLE`), partículas (`POLVO`, `POLVO_PUERTA`, `MOTAS_HILO`, `LUCIERNAGAS`, `BRASAS_ANTORCHA`), sonido (`EMISORES`, `EMISORES_MUDOS`), `RAICES`, `HIEDRA`, `LOSAS`, `SILLARES`, `MUSGO` y las zonas vedadas (`cerca_del_relieve()`, `en_linea_de_tiro()`, `admite_estorbo()`).
- **Pruebas:** `prueba_mapas_camara_sello`.

## La panorámica del mirador (`t4-panoramica`, tutorial 04 ⑩)

### `panoramica.gd` — `Panoramica` (Node3D; hija de `Tramo4`, la crea `TramoSello`)
El plano de cine de Lordania y «Contemplar». Máquina de estados en `_process` (`Estado`: `INACTIVO`, `PASEO`, `ENTRADA`, `PLANO`, `LIBRE`, `SALIDA`; se congela con la pausa): el trigger (`_physics_process`, segmento z = 9,5, una vez y solo con control y sin `panoramica_vista`), `_precargar()` (a ≤ `distancia_precarga` = 20 m del trigger pide en hilo las 5 texturas del arte y las retiene: el plano pasa de ≈ 200 a ≈ 50 ms al construirse), `_empezar()` (quita el control, barras, menú bloqueado, `EstadoJuego.panoramica_vista`, construye todo al primer plano: cámara de vista, telones, cielo, `BosquePanoramica`, luces y Aullido), `_entrar()` (cámara del juego lejos, centro de los telones), `_poner_pose()` y `_poner_pose_libre()` → `_colocar_camara()` (órbita en tercera persona y orienta al caballero), `_transparencias()` (apaga el «no tapar al caballero» en la cámara de vista), `_mostrar(vista)` (cámara actual, visibilidades y ocultar los demás tramos, el viento del caballero (su luz se queda) y los `Arboles*` del propio), `_salir()`/`_terminar()`/`_restaurar()` (también desde `_exit_tree()` y al morir el caballero). `repetir()` es el de «Contemplar» y abre la **vista libre** (`contemplar-libre`): sin paseo ni cambiar el estado, `ENTRADA` → fundido → `_empezar_libre()` (crea `MiradaLibre` en `rumbo_c`/`cabeceo_c`, pone la pista `t4_contemplar_pista` con `mostrar_aviso(…, 3600)`), `LIBRE` en `_process` (`_libre.fijar_limites(_semicampo())`, `actualizar(delta, Controles.mirada())`, `_poner_pose_libre()`), y `_salir()`/`_restaurar()` ocultan la pista; `_input()` corta (`_cortado`) con `volver`/`rodar` (B, Retroceso, Mayús) pasados `t_ignorar_corte` desde que empieza la vista libre, y `saltar`/`atacar` ya no. Exportados `libre_*` (grupo «Vista libre»). `_recortar_bajada()` (desde `_ocultar_otros_tramos`) pone `recorte_oeste` en el material del `Terreno` mientras dura la vista libre: el suelo de la bajada no se dibuja y se ve la bahía entera. Cámara `CamaraVista` (con sus propios `CameraAttributesPractical`: `desenfoque_distancia`/`transicion`/`cantidad`, para no heredar el desenfoque lejano de 40 m del tutorial) creada perezosamente (si entrase al árbol antes que la de `CamaraIso`, Godot la haría la actual).
- **Entrada:** `repetir()`, `apagar()`, `en_curso`, `estado`, `tg` (tiempo del guion), `es_primera`, `camara_vista`, `_libre` (la `MiradaLibre`), `contemplar`, `telones`, `cielo`, `bosque`, `luces`, `aullido`; señales `empezada`, `terminada`; todos los valores `@export`.
- **Secciones:** «Trigger», «El plano», «C1: el bosque…», «Luces lejanas y Aullido». **Pruebas:** `t4_recorrido`, `tutorial_avance`, `tutorial_rendimiento`. **Mecánicas:** [camara_y_fijado](../mecanicas/camara_y_fijado.md), [acabado_visual](../mecanicas/acabado_visual.md).

### `bosque_panoramica.gd` — `BosquePanoramica` (Node3D; hijo de `Panoramica`, `mejoras-mirador`)
El bosque C1 de la vista: `construir(lista)` monta `pinos` y `redondas` (dos `MultiMeshInstance3D`, mallas `_facetada()` con el tono en los vértices, material común sin sombreado ni niebla, color por instancia). **Pruebas:** `t4_recorrido`; los sitios, unitaria `prueba_guion_panoramica`.

### `guion_panoramica.gd` — `GuionPanoramica` (RefCounted; lógica pura)
Tiempo → fase (`PASEO`, `ABRE`, `BARRIDO`, `VUELTA`, `QUIETA`, `FIN`) y pose: `rumbo()`, `cabeceo()`, `lateral()` (`smootherstep`), `pose()`, `duracion()`; estáticas `suave()`, `direccion(rumbo, cabeceo)` (0° = norte, + = este), `orbita()` (dónde va la cámara rodeando al caballero) y `punto_en_cilindro()`. **Pruebas:** unitaria `prueba_guion_panoramica`.

### `mirada_libre.gd` — `MiradaLibre` (RefCounted; lógica pura)
La vista libre del mirador (`contemplar-libre`): rumbo y cabeceo de la cámara de vista, con inercia y topes blandos. `actualizar(dt, entrada)` (entrada x = derecha, y = arriba; velocidad objetivo × máx., la real se le acerca con `1 − exp(−respuesta·dt)`; cerca del tope la objetivo baja con ganancia `respuesta/4` = amortiguación crítica, sin rebote), `fijar_limites(semi_campo)` (rumbo −120°…+75° menos el semicampo y `MARGEN_ARTE`; si no cabe, un punto), estática `semicampo(fov, aspecto)`, `lateral()` (paralaje −1…+1 m con `suave`). Valores: 35 °/s en rumbo, 20 °/s en cabeceo, respuesta 8, cabeceo −14°…+8°. **Pruebas:** unitaria `prueba_guion_panoramica` (`libre_*`).

### `mapa_panoramica.gd` — `MapaPanoramica` (RefCounted; datos puros)
Los 16 lugares del JSON (`LUGARES`: rumbo, capa, tipo de silueta provisional, tamaño, color), `DISTANCIAS`, `HORIZONTE`, `COLORES`, `COLLADO_*`, `LUNA`, y las constantes del arte (`ARTE_ELEV_MIN` −15°, `ARTE_ELEV_MAX` 30,24°, `ARTE_ELEV_PROLONGA` −40°, `LUZ_HALO`, `RUTA_LUCES`); `horizonte(capa, rumbo)`, `poligonos(id)` (siluetas provisionales en rumbo/elevación), `luces()` (las 69 de `res://arte/panoramica/luces.json`: `id`, `tipo` ""/humo/neblina, rumbo, elevación, capa, color con la intensidad en el alfa, `ancho`/`alto` en °, fase y frecuencia; la neblina trae rangos y es un parche; sin el JSON, ninguna), `copas(asomo, ojo, n)` (C1 en locales del tramo: lista de `Arbol`; constantes `ELEV_*`, `COPA_*`, `PARTE_REDONDAS`). **Pruebas:** unitaria `prueba_guion_panoramica`.

### `telon_panoramica.gd` — `TelonPanoramica` (MeshInstance3D)
Un telón (C2…C5), el cielo (`&"cielo"`: estrellas y luna) o el Aullido (`&"aullido"`: la malla del arte a la distancia de C3 × 0,99, sin material propio: se lo pone `Panoramica`), de 195° de radio la distancia de su capa. `construir()` perezoso: la textura `res://arte/panoramica/c<N>.png` (`ruta_textura()`; la sacó `panoramica.py`, 4096 × 1024) con `malla_con_arte()` (−120°…+75° × −15°…+30,24°, filas repartidas **por tan(elevación)** como el PNG, y una tira de −15° a −40° que repite la última fila para que no quede hueco bajo el arte), o, si falta, la malla de siluetas provisionales; `con_arte` dice cuál. Material sin sombreado, sin niebla ni escritura de profundidad, `render_priority` de atrás adelante. Ángulos exactos (esfera, no tangentes de cilindro).
## La noche del santuario

### `atmosfera_ruinas.gd` — `AtmosferaRuinas` (`Atmosfera`; hija de `Tramo2`)
Haces de luna, antorchas y braseros, luciérnagas, nieblas locales, niebla volumétrica por altura (sobre una copia del
`Environment`), fogonazo de presagio hasta la cinemática del foso y emisores de sonido (algunos mudos). Al caer el último
mago, `TramoRuinas` la manda callar.
- **Entrada:** `callar_ambiente()`, `densidad_en()` (estática), estado público `fogonazos`, `fogonazo`, `explosiones`, `entorno`; valores exportados.
- **Secciones:** «Luz», «Partículas y nieblas locales», «Sonido». **Pruebas:** guiones `t2_atmosfera`, `tutorial_rendimiento`.

### `vegetacion_ruinas.gd` — `VegetacionRuinas` (`Vegetacion`; hija de `Tramo2`)
Raíces, hiedra, arbustos y árboles entre losas: mallas por código en `MultiMesh`, sin colisión.

### `escaleras_ruinas.gd` — `EscalerasRuinas` (RefCounted)
Los escalones que se ven sobre las cuatro rampas (se sigue pisando la rampa): huellas planas en lajas, generadas a partir
de `MapaRuinas.altura_forma()`. Sombreador `arte/shaders/piedra_ruina.gdshader` (grietas y musgo, color por vértice).
- **Entrada:** `tramos()`, `escalones()`, `malla()`, `material()`; `CONTRAHUELLA`. **Pruebas:** guion `t2_atmosfera`.

### `muro_reten_ruinas.gd` — `MuroRetenRuinas` (RefCounted)
Coronación en ruinas del muro de contención: sillares rotos, derrumbes (`DERRUMBES`) y piedras, sin colisión. Mismo sombreador.


### `mapa_ruinas_atmosfera.gd` — `MapaRuinasAtmosfera` (RefCounted; datos puros)
Posiciones y valores de luces, fuegos, partículas, emisores y vegetación del santuario.

## Pruebas y mecánicas
- Unitarias `prueba_mapas_camara_sello`, `prueba_mapas_ruinas_escenario`; guiones `t2_limites`, `t2_emboscada`, `t2_muerte_plaza`, `t2_salvas`, `t2_galeria`, `t2_foso_cinematica`, `t2_foso_devolver`, `t2_foso_muerte`, `t2_foso_caida`, `t3_limites` (manuales: `tutorial_rendimiento`, `t2_atmosfera`), `t4_recorrido`, `t4_limites`, `t4_sala_sello`.
- [mundo_continuo](../mecanicas/mundo_continuo.md), [tutorial](../mecanicas/tutorial.md). El resto del escenario:
  [escenario_niveles](escenario_niveles.md).


### `derrota_mago.gd` — `DerrotaMago` (Node; hijo de `CombateMagoNegro`)
El final del combate (⑨ y ⑩, `t3-derrota-sombrero`; reescrito en `t3-cristal-pila`: los bloqueos y el cristal viven en sus componentes). `empezar(punto_caida)`: `mago_negro_vencido`, cámara lenta (`Efectos.camara_lenta`), cámara que sigue al mago en vivo con zoom `CERCA` (`forzar_nivel`, `enfocar_nodo`, foco +`altura_foco`); `_al_encogerse` (fotograma 40, señal `MagoNegro.encogimiento_empieza`: cámara lenta `escala_encoge` hasta el 54); `_romper_farolillo` (fotograma 54: dos `LlamaEsperanza` de valor 1 con `volar_a` al caballero y la tercera a la pila con `combate.llama_a_la_pila`; al llegar, `combate.llama_llego` y `CristalPila.surgir`); `_al_caer_el_sombrero` (fotograma 84: `InspeccionSombrero.preparar`, braseros a naranja, el caballero ya puede ser herido; tras `t_pausa_sombrero` s mirando el sombrero, cámara de vuelta al caballero en zoom normal); `_al_cerrar_panel` (solo avisa a `CristalPila.al_cerrar_panel`: los sellos ya no se apagan aquí); `al_morir_caballero` (tras vencer, abre la entrada); `al_recargar()` (monta la sala según los indicadores y `CristalPila.al_recargar`). Todos los tiempos, `@export`.
- **Entrada:** `empezar`, `al_recargar`, `inspeccion`, `cristal_pila`, `bloqueos_camara`, `llamitas`, `sombrero_listo`. **Señal:** `sellos_apagados` (la reenvía de `CristalPila`: el de salida ya está apagado).
- **Pruebas:** `t3_derrota`, `t3_sombrero`, `t3_recarga`, `t4_cristal_pila`.

### `inspeccion_sombrero.gd` — `InspeccionSombrero` (Node; hijo de `DerrotaMago`)
El ritual de inspeccionar el sombrero: `preparar(sombrero)` le pone `Interactuable` (`t3_inspeccionar`) y `BrilloUsable`; `usar()` guarda las armas, anda al puesto (`ReglasMemorial.puesto_formar`), `arrodillarse`, `hurgar`, `incorporarse` y el panel `t3_tunica`; al cerrarlo `equipo.obtener(TUNICA/BASTON)` (no equipa), `EstadoJuego.sombrero_inspeccionado` y `panel_cerrado`. Patrón de `Memorial.usar()` sin túmulo ni fundido.
- **Entrada:** `preparar()`, `quitar()`, `usar()`; `fase` y `en_ritual` (los lee el piloto). **Señales:** `panel_cerrado`, `terminada`. **Pruebas:** `t3_sombrero`, `t3_recarga`.

### `cristal_pila.gd` — `CristalPila` (Node; hijo de `DerrotaMago`; `t3-cristal-pila`, tutorial 04 ①–③)
El cristal drazgo de la pila de la cámara de la llama: `surgir(animar)` (al llegar la tercera llamita, `llama_llego`: instancia `cristal_drazgo.tscn` ×1,25, centro a 1,3 m, interactuable `t4_examinar`, alcance 12 m, sube 1,2 s desde dentro de la pila y `AtmosferaCamara.pila_cobalto`); `_al_examinar` y `_al_acero` según `sombrero_inspeccionado` (antes: `t3_bloqueo_salida` + giro del caballero 0,4 s + cámara al sombrero 0,6 + 1,0 + 0,6 s sin control, enfriamiento 6 s; después: `t4_cristal_examinar` y `t4_cristal_acero` cada 4 s); `_al_romper` (`cristal_pila_roto`, `OndaCristal` a 8 m/s, `apagar_al_centro(1,2)` de cada sello cuando le llega la onda: primero la salida, `pila_apagada`); `_asomar_a_la_salida()` (al estallar, la cámara se va a las llamas de la salida —`enfocar`, 0,8 s—, espera a que se apaguen y 0,6 s más, y vuelve al caballero en 0,8 s, sin quitarle el control); `al_cerrar_panel()` (aviso fijo `t4_atuendo` hasta `atuendo_cambiado` y empieza `PistaCristal`); `_process` (aviso de vuelta si otro lo tapó y cuenta de la pista dentro de la cámara y fuera de un `ConjuntoArcano`); `al_recargar()`. Todos los tiempos, `@export`.
- **Entrada:** `surgir`, `al_cerrar_panel`, `al_recargar`, `cristal`, `pista`, `onda`, `vueltas`, `mensajes_vuelta`, `avisos_acero`, `avisos_pista`, `tipo_pista`, `cambio_atuendo_visto`. **Señales:** `cristal_listo`, `cristal_roto`, `sellos_apagados`. **Pruebas:** `t4_cristal_pila`, `t3_derrota`, `t3_recarga`, `t3_sombrero`.

### `bloqueos_camara.gd` — `BloqueosCamara` (Node; hijo de `DerrotaMago`)
Los dos bloqueos suaves de z = 10,9 (salida) y z = 25,7 (entrada, de x = 18 a 22): saltan al **cruzar la línea hacia fuera** (así se entra sin rebotar por la entrada abierta de la recarga), con paso atrás guionizado de 1,2 m. Tres conductas según `EstadoJuego`: antes del sombrero (aviso `t3_bloqueo_salida` 3 s), sombrero hecho y cristal entero (sin texto; `CristalDrazgo.latir_fuerte`, una vez cada 5 s) y cristal roto (desactivados). Valen desde `sombrero_listo`. **Entrada:** `activos()`, `bloqueos`, `reacciones`, `carrera`. **Pruebas:** `t4_cristal_pila`, `t3_sombrero`.

### `onda_cristal.gd` — `OndaCristal` (Node3D)
El anillo cobalto del estallido: corre por el suelo a `velocidad` (8 m/s) hasta `radio_maximo` (12 m) y se desvanece en los últimos 3 m. Solo se ve (sin colisión ni capa). **Entrada:** `velocidad`, `radio`. **Pruebas:** `t4_cristal_pila`.

### `pista_cristal.gd` — `PistaCristal` (RefCounted; regla pura)
La cuenta de 30 s de la cámara: `avanzar(delta, en_camara, sobre_arcano, cristal_roto, ya_cambio_atuendo)` devuelve `t4_atuendo` / `t4_fijar` una sola vez; `pisa_arcano(arbol, quien)` pregunta al grupo `&"arcanos"` (método `pisa(quien)`: el gancho para `ConjuntoArcano`). **Pruebas:** unitaria `prueba_jefe`, guion `t4_cristal_pila`.


## La vista arcana (`vista-arcana`; mecánica en [vista_arcana](../mecanicas/vista_arcana.md))

### `conjunto_arcano.gd` — `ConjuntoArcano` (Node3D; grupo `&"arcanos"`)
Un contenedor cuyo `contenido` existe solo con la túnica (`CON_TUNICA`) o es lo que la vista arcana quita (`SIN_TUNICA`, el pretil). Fundido de `fundido` s (0,6) con el sombreador `arcano.gdshader` (`vestir(malla, suelo)`); colisión y proceso del `contenido` se apagan con `process_mode` desde el progreso 0,5; zumbido `zumbido_arcano` mientras `activo`; escucha `Jugador.atuendo_cambiado` y `equipo_cambiado`. No se esfuma bajo los pies de nadie y lo que reaparece espera a que salgan de su huella.
- **Entrada:** `activo`, `modo`, `huellas`, `y_suelo`, `origen_barrido`, `punto_zumbido`, `contenido`, `vestir(malla, glifos)`, `pisa(quien)`, `ocupado()`, `progreso`, `con_colision`. **Señales:** `revelado`, `revelado_por_primera_vez`, `colision_cambiada(activa)`.
- **Pruebas:** guion `vista_arcana`; reglas en `prueba_arcano`.

### `ruina_arcana.gd` — `RuinaArcana` (RefCounted; mallas puras y deterministas, sin estado)
La ruina espectral de lo arcano (`sala-magica`): `pilar(alto, semilla)` (fuste de 7 caras con la cabeza rota), `muro(largo, alto, grosor, semilla)` (pretil de sillares mellados), `altar(lado, alto)` y `losa(poli, abiertas, y, semilla)` (suelo de un polígono convexo con reborde, jirones hasta `FUERA` 0,4 m y canto colgante; las aristas `abiertas` enlazan con otro suelo). Escriben en UV2 cuánto se deshace (x) y el reborde (y), que lee `arcano.gdshader`. Solo dibujan: las colisiones las pone `VistaArcana`. **Pruebas:** unitaria `prueba_arcano`.

### `reglas_arcano.gd` — `ReglasArcano` (RefCounted; reglas puras, sin estado)
`existe(sin_tunica, con_tunica, activo)`, `avanzar(progreso, objetivo, delta, duracion)` (el fundido, invertible a medias), `con_colision(progreso)`, `en_huella(p, poligono, margen)`, `pisa(p, y_pies, huellas, y_suelo)`; `MARGEN_HUELLA` 0,3 m y `ALTO_PIES` 1,5 m. **Pruebas:** unitaria `prueba_arcano`.

### `arcano_camara.gd` — `ArcanoCamara` (Node3D; hijo de `Tramo3`, atajo `TramoCamara.arcano`)
Monta con `MapaCamara.ARCANO_*` el `pretil` (`SIN_TUNICA`), el `puente` (`CON_TUNICA`: suelo del puente y del oratorio, mallas de `RuinaArcana` (losas, pretiles mellados, pilares rotos), paredes invisibles de 3 m, altar, `llamita`, nueve `vasijas` con oro, luz turquesa violácea, volutas y niebla a ras de suelo) y el `tapon` (pared invisible que cierra el paso del borde de la cámara mientras no hay puente). `activar()` lo enciende (la derrota en el fotograma 84, `NivelTutorial.aplicar_avance()` y la recarga con el jefe vencido); la primera revelación, solo con el caballero en la cámara (`MapaCamara.zona_en()`), lleva la cámara (`deriva_*` → `CamaraIso.asomar()`, sin quitar el control; `derivas` cuenta las veces).
- **Entrada:** `activar()`, `esta_activo()`, `pretil`, `puente`, `tapon`, `vasijas`, `llamita`, `derivas`; la cinemática de la primera revelación, `_derivar_camara()` → `_cinematica()`. **Pruebas:** guion `vista_arcana`.

### Ganchos del paso de límites (`tramo.gd`, `constructor_terreno.gd`, `tramo_camara.gd`)
`Tramo.caja_paso()` y `Tramo.paso_limites(p)` (por defecto sin paso): `ConstructorTerreno._limites()` no levanta los trozos de pared invisible cuyo punto medio cae en un paso; el terreno y su suelo no cambian (a diferencia del `hueco`). `TramoCamara` lo usa en la boca del puente (x 27–29, z 16,6–19,4) y filtra los árboles y el esparcido con `MapaCamara.en_huella_arcana()` (`estorba_arbol`, `tapa_lo_pisable`, `admite_esparcido`).

### `vista_arcana_base.gd` — `VistaArcana` (Node3D; base de `ArcanoCamara` y `ArcanoIsla`)
Lo común de montar un puente arcano y su plataforma: `_losa()`, `_plataforma()`, `_pretiles()`, `_pilares()`, `_limite_plataforma()`, `_limite_puente()`, `_vasijas()`, `_luz()`, `_motas()`, `_niebla()`, `_tapon()`, `_enlazar_tapon()`. La hija rellena `prefijo`, `altura`, `grueso`, `ancho_puente` y `boca`. **Entrada:** `puente`, `tapon`, `vasijas`, `luz`.

## El tramo 5, «El Descenso de los Caídos» (`t5-greybox`)

### `tramo_descenso.gd` — `TramoDescenso` (Tramo), «Tramo5», posición (184, 0, −295)
La bajada del mirador al poblado, en greybox; monta el campo de los troncos (`troncos`) y en la explanada, el ejército (`Ejercito`, [escenario_objetos](escenario_objetos.md)). `apagar()` quita los troncos, el «Continuará…», el vado y el ejército. `suelo_seguro()` veta el agua del vado (y 1 m) y, a ≤ 6 m, todo lo que no es pisable (el cauce). El último de la lista; el tramo 4 le cede su dibujo al oeste (`Tramo.cede()`, `MapaSello.CEDE_OESTE`). Sus árboles y los del tramo 4 miran lo pisable de todo el nivel.

### `tramo_descenso_troncos.gd` — `TramoDescensoTroncos` (Node3D; hijo de `Tramo5`, atajo `TramoDescenso.troncos`; `troncos-rodantes`)
El campo de los troncos (⑥ ⑦): L1 y L2 (leñeros, `vista = 0` hasta sacar la espada), A1–A4 con su `DirectorDisparos` por turnos, E1–E4 (con escudo, en fila con `PatrullaCarril`; la `fila` (reloj y alerta) la lleva el tramo) y la `CunaTronco`. Empieza al pisar `t5_troncos` al oeste de `TRONCOS_X_INICIO`; fuera de la zona se pausa. `_primer_turno()` hace que el primero apunte (`ReglasTronco.conviene_esperar`, `elegir_calle`), `_empujar()` da a cada leñero su ritmo y `_gesto()` prepara el `TroncoRodante` 0,8 s; `_vigilar_leneros()` los arma (terraplén o heridos). Fuerza el encuadre lejos (`forzar_lejos(&"t5_troncos")`). Al soltar la cuña, `_soltar_el_mio()` hace mortal tu tronco para la franja, encuadra a medias el atropello y `_vigilar_atropello()` lo suelta.
- **Entrada:** `apagar()`, `enemigos()`, `reiniciar_mundo()`; estado público `l1`, `l2`, `a1`, `a2`, `arqueros`, `escudos`, `en_la_franja()`, `puesto_de_franja()`, `fila`, `director`, `cuna`, `iniciado`, `armados`, `turnos`, `preparados`; valores exportados. **Pruebas:** guiones `t5_troncos`, `t5_terraplen`. **Mecánicas:** [troncos_rodantes](../mecanicas/troncos_rodantes.md).

### `tronco_rodante.gd` — `TroncoRodante` (Node3D), `cuna_tronco.gd` — `CunaTronco` (StaticBody3D) y `reglas_tronco.gd` — `ReglasTronco` (pura)
`TroncoRodante`: quieto hasta `rodar()` (o `avisar(s)`: cruje y rueda a los `s`); va de `desde` a `hasta` siguiendo `suelo` (cae si se acaba), golpea una vez a cada uno y se rompe al final o contra `rocas`; señales `golpeo(quien, resultado)` y `roto`. Sin física: reutilizable en cualquier calle recta. `CunaTronco`: golpeable en capa `CRISTALES` (no estorba ni se fija) con el tronco quieto y su choque; `golpes` (3, uno fuerte vale 2) → `soltado`; bola de fuego → `quemado`; `reponer()`; `solo_de_frente`: la espada no la alcanza desde el otro lado del tronco. `ReglasTronco`: `toca()`, `elegir_calle()`, `conviene_esperar()`, `golpes_de_cuna()`, `choca_roca()`, `UMBRAL_SALTO`. **Pruebas:** unitarias `prueba_combate`, `prueba_mapas_descenso`; guiones `t5_troncos`, `t5_terraplen`.

### `entrada_descenso.gd` — `EntradaDescenso` (Node3D; hijo de `TramoDescenso`, `entrada`)
La entrada del tramo (`t5-titulo-caido`): el rótulo al cruzar `MapaDescenso.TITULO` hacia el oeste, el caído verde con su
`Memorial` (`descenso`) y la vasija del bancal C (`CAIDO`, `CAIDO_GIRO`, `VASIJA`, `VASIJA_ORO`). **Pruebas:** guion `t5_memorial`.

### `encuentro_vado.gd` — `EncuentroVado` (Node3D), hijo del tramo 5 (`t5-vado`)
M1, M2 y el del escudo, su `DirectorDisparos` (turnos, `cadencia`, `no_tapan` = el escudo), la línea z = `MapaDescenso.VADO_TRIGGER_Z`, la cámara de lejos (`EncuadreZona` sin rectángulo, solo `sostener()`) y desplazada hacia los magos (`CamaraIso.enfocar()`, `peso_encuadre`, `_encuadrar()`) y el reinicio. **Entrada:** `_physics_process()`, `reiniciar_mundo()`, `apagar()`.

### `muro_escudos.gd` — `MuroEscudos` (Node3D; hijo de `TramoDescenso`, `muro`)
El beat ⑬ (`t5-muro-escudos`): crea los tres esqueletos, los cuatro arqueros, el mago de la senda alta (`MURO_MAGO`; conjura entre salvas, `_tiros_del_mago()`) y el `DirectorDisparos` de los arqueros, aplica `FormacionMuro`, pone el tope que no deja cruzar la línea, adelanta la salva con cada bola, encuadra lejos ×1,15 y se reinicia con `ReinicioMundo`. **Entrada:** `_physics_process`, `_formar`, `_frenar`, `_disparos`, `_recomponer`, `reiniciar_mundo()`, `apagar()`. Su tronco de 3 m con la cuña delante (`CunaTronco.lado` = 1 y `solo_de_frente`; `TroncoRodante.revienta_en_escudos` y `avisar()`), en `MapaDescenso.MURO_TRONCO`: `_soltar_tronco()`, `_reponer_tronco()`. **Pruebas:** guiones `t5_muro_estocada`, `t5_muro_fuego`, `t5_muro_tronco`, `t5_muro_senda`.

### `mapa_descenso.gd` — `MapaDescenso` (datos puros), `campo_descenso.gd` — `CampoDescenso` (CampoRelieve) y `decorado_descenso.gd` — `DecoradoDescenso`
Formas, alturas y **cortes** (`CORTES`: el terreno cambia de cota por detrás de la línea, en el lado alto, y una caja de roca lo tapa con la cara en la línea). El contrato de `Tramo` suma `cede()`, `cota_rescate()` e `inclinacion_arbol()`. **Pruebas:** `prueba_mapas_descenso` (todo desnivel de lo pisable tiene su roca; se va y se vuelve a todas partes), guiones `t5_recorrido` y `t5_limites` (y `t5_vado`).

### `refugio_descenso.gd` — `RefugioDescenso` (Node3D, `TramoDescenso.refugio`), `arbol_refugio.gd` — `ArbolRefugio`
El rincón del refugiado (⑫, `t5-refugiado`): `RefugioDescenso` crea el `Refugiado` si no está a salvo y lo repone con
`ReinicioMundo`; `apagar()` lo retira. `ArbolRefugio` genera el tocón hueco (malla por código, boca, choque de cajas en
U); lo coloca `DecoradoDescenso._arbol_hueco()` con `MapaDescenso.ARBOL_HUECO`, `ARBOL_RADIO` y `BOCA_ARBOL`. La ruta de
huida (`RUTA_REFUGIADO`) despeja árboles (`distancia_huida()`). **Pruebas:** guion `t5_refugiado`, `prueba_mapas_descenso`.

### `encuentros_descenso.gd` — `EncuentrosDescenso` (Node3D, hijo «Encuentros» del tramo 5), `cuerno.gd` — `Cuerno`
Los encuentros del tramo 5 desde los datos de `MapaDescenso` (`TABA_*`, `VIGIA*`, `RUTA_VIGIA`, `TRIGGER_VIGIA_*`, `CUERNO`,
`ANTORCHA`, `DORMIDOS`): las tabas, el vigía, los dormidos, la antorcha y el trigger. Reinicia él (grupo `reiniciables`) al
vigía, el cuerno y los dormidos. Los encuentros siguientes del tramo se añaden aquí. `Cuerno`: `alza`, `sonar()`, `reponer()`,
señal `cuerno_tocado`. `EncuentrosDescenso.enemigos`: las tabas, el vigía y los dormidos (de su reposo lejano se encarga `RitmoPersonajes`).
`TramoDescenso.apagar()` los retira (guiones que prueban otra cosa). **Pruebas:** guiones `t5_cornisa` y `t5_vigia`.

### `arcano_isla.gd` — `ArcanoIsla` (VistaArcana; hija de `Tramo5`, atajo `TramoDescenso.arcano`)
El puente y la isla que solo existen con la túnica ([mecánica](../mecanicas/vista_arcana_isla.md)), con `MapaDescenso.ARCANO_*`. **Entrada:** `puente`, `tapon`, `vasijas`, `altar`, `objeto_pendiente`. **Pruebas:** guion `t5_isla`.

### `zarzal_descenso.gd` — `ZarzalDescenso`, `zarza.gd` — `Zarza`, `tablones_podridos.gd` — `TablonesPodridos` (`t5-zarzal`)
El zarzal (⑪), hijo de `TramoDescenso` (`zarzal`; `apagar()` lo retira). `ZarzalDescenso` monta las zarzas, los tablones, las vasijas y la llamita del hoyo desde `MapaDescenso`, y los dos dormidos (que reinicia él). **Entrada:** `zarzas`, `tablones`, `vasijas`, `llamita`; `Zarza.recibir_golpe()`, `prender()`, `alcanzada_por_fuego()`, señal `prendida`; al consumirse ardiendo, `Zarza` añade `Rescoldo` (brasas y humo que se borran solos); `TablonesPodridos.recibir_golpe()`, `encima()`, señal `roto_ahora`. **Mecánica:** `mecanicas/zarzas_y_tablones.md`.

### `atmosfera_descenso.gd` — `AtmosferaDescenso` (`Atmosfera`; `TramoDescenso.atmosfera`) y `mapa_descenso_atmosfera.gd` — `MapaDescensoAtmosfera` (`t5-atmosfera`)
La noche del tramo 5: cuatro haces (el quinto, sobre el caído ocre, es de `Ejercito`; sombra solo en `HAZ_SOMBRA`, el del ejército), las luces de los tres braseros (la pieza la pone `DecoradoDescenso._braseros()`; la antorcha, `EncuentrosDescenso`), luz ambiente que sube hasta +15 % al bajar (`factor_ambiente()`, restaurada fuera del tramo), luciérnagas, chispas, `NieblaVado` y los emisores (`emisores` suenan; `mudos`, con nombre y sin `stream`). No toca la niebla volumétrica. Datos, en `MapaDescensoAtmosfera`. **Pruebas:** unitaria `prueba_mapas_descenso`, guion `t5_recorrido` (`_noche`).

### `vegetacion_descenso.gd` — `VegetacionDescenso` (`Vegetacion`; `TramoDescenso.vegetacion`; `t5-atmosfera`)
El suelo que dibuja la bajada: `regueros` (surcos anchos con grava que se juntan ladera abajo), hierba peinada en manchas alargadas (`MultiMesh` por bandas de 30 m) y raíces medio enterradas, sin colisión; datos y `ladera_abajo()` en `MapaDescensoAtmosfera`. La espuma del arroyo la pone `DecoradoDescenso._espuma()` (`arte/shaders/espuma.gdshader`; `agua.gdshader` tiene ahora `rugosidad` y `especular`, que el descenso baja).

### `poblado_lejos.gd` — `PobladoLejos` (`TramoDescenso.poblado`) y `mallas_descenso.gd` — `MallasDescenso` (`t5-atmosfera`)
`PobladoLejos`: las cuatro hondonadas del poblado (`MapaDescensoAtmosfera.POBLADO`: mirador, centro, radio, hondo, luces, tamaño, casas, humos): fondo oscuro, luces en un `MultiMesh` (`arte/shaders/farol_lejano.gdshader`), un resplandor `OmniLight3D`, casas y humo, sin colisión. El rebaje lo hace `CampoDescenso` con `hundido()`, y `en_hondonada()` deja sin árboles ni hierba lo que las taparía. `MallasDescenso` (mallas puras, solo dibujan): `roca()` (cajas de los cortes y piedras que se pisan), `mata()` (orla), `zarza()` y `ceniza()` / `material_ceniza()` (lo que deja una zarza: cuadrícula descolocada, borde en grano, ≤ 600 triángulos). La orilla la pone `DecoradoDescenso._orilla()`. **Pruebas:** unitaria `prueba_mapas_descenso` (`prueba_el_poblado`).
El terraplén del tramo 5 tiene curvas las esquinas del norte (`MapaDescenso.TERRAPLEN`, `_esquina_quitada()`, cortes `terraplen_curva_…`, con muro de 0,5 m); la del este es cerrada porque se aterriza en ella desde `roca_pie_3`. `DecoradoDescenso._canto()` pone peñascos sin colisión en el canto de todos los cortes.

### `remate_descenso.gd` — `RemateDescenso` (`TramoDescenso.remate`; `t5-atmosfera`)
El remate de ⑭: calla el viento en el último recodo (`ZONA`, `Z_SILENCIO`) y, como paso previo de `FinProvisional` (`antes`, `mostrar()`), deja al caballero a salvo mirando al norte, abre la cámara y la lleva al poblado (`t_viaje` 2 s, `t_quieta` 4 s) antes del «Continuará…». **Pruebas:** guion `t5_recorrido` (`_remate`, `_poblado`).
