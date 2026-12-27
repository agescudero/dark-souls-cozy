# Estructura: pruebas (`juego/pruebas/`)

> La batería, la base de las unitarias, el piloto automático y qué cubre cada guion. **Palabras clave:** prueba,
> batería, unitaria, guion, piloto, resultado, comprobación, rendimiento, fuga.

**Cómo se lanza:** `pruebas.bat` (todo menos los manuales, ≈ 7 min; **solo si la pide Álvaro**) · `pruebas.bat rendimiento` (con ventana: dibujo y p99) · `pruebas.bat extra` (solo los 8 guiones manuales: `t3_pelea`, `tutorial_rendimiento`, `aldea_rendimiento`, `base_rendimiento`, `tutorial_base_rendimiento` y los tres `*_atmosfera`; miden fps, tiempos o se miran a ojo. **Ojo:** `ejecutar.gd` lanza todos los guiones con `--headless`, así que por esta vía no hay fps ni órdenes de dibujo; para medir se lanza Godot con ventana a mano o `rendimiento.bat`) · `pruebas.bat unitarias` (30 s) · `pruebas.bat cambios <bloques>` (humo,
esos bloques y lo que toca lo cambiado; ver abajo) · `pruebas.bat <bloque>…` · `pruebas.bat <guion> <guion>…` ·
`pruebas.bat secuencial` · `real` (en tiempo real) · `paralelo=<n>`. Sale con 0 si todo va bien. **Lee el informe en `juego/pruebas/resultado.txt`**, no la salida
de la consola. Detalle (incluido el cierre brusco conocido de Godot 4.7.2 sin ventana): `juego/pruebas/LEEME.md`.

## Presupuesto de rendimiento (`presupuesto-rendimiento`)
- **Superficies:** `prueba_salud` (personajes; escenario y atrezo, todo `.glb` de `arte/`).
- **Órdenes de dibujo:** pasada **con ventana** (1920 × 1080), después de los guiones y de uno en uno: rápida
  (ventanas de 3 s, una pasada) en la batería completa y en `cambios` si toca `Seleccion.PREFIJOS_VENTANA` (arte,
  escenas, `scripts/escenario`, `project.godot`, los topes); completa (`pruebas.bat rendimiento`: ventanas enteras,
  3 pasadas, mediana) con el **p99** además. Topes y veredicto en `pruebas/rendimiento/presupuesto.gd`
  (`DRAWS`, `P99_MAXIMO` 16,7 ms, `juzgar()`); un tope es lo medido × 1,25, nunca > 1.500.
- El p99 solo falla en la RTX 4060 y sin otro Godot abierto; si no, avisa con «⚠». La ventana sin abrir, minimizada o
  con menos de 1920 × 1080 es un fallo.

## Infraestructura
- `ejecutar.gd`: el ejecutor. Corre las unitarias y lanza un proceso por guion (`EN_PARALELO` = 8); lee las líneas
  «✓ / ✗ / RESULTADO»; cuenta como fallo cualquier `ERROR` de Godot y cualquier fuga al cerrar.
- **Reloj simulado** (`--fixed-fps 60`, salvo los manuales y `real`): cada fotograma vale 1/60 s y el motor corre todo lo que puede. En guiones y juego las duraciones se miden con `Recursos.ahora_ms()`, nunca con `Time.get_ticks_*` (lo vigila `prueba_salud`). `limite_s()` cuenta tiempo simulado; aparte, el ejecutor corta a los 900 s de reloj (`LIMITE_RELOJ_S`). El azar sale igual en cada tirada (`Arranque.SEMILLA_PRUEBAS`).
- **Orden y cola:** los guiones se lanzan de más a menos duración según la última tirada (`user://duraciones_bateria.json`, `Seleccion.ordenar`). Una tirada de más de 4 guiones hace cola (`_pedir_turno`, puerto 47831): una sola a la vez en el PC; la espera no cuenta en el total. **Lanzarla en segundo plano**, que puede pasar de 10 min.
- `seleccion.gd` y `cobertura.txt`: la opción `cambios` del ejecutor. `cobertura.txt` define los **bloques**
  (`@nombre = guiones`) y el mapa «prefijo de ruta → guiones y `@bloques`». Nunca cae a la batería completa: lo compartido
  pide `@humo`. Guion nuevo: a un bloque y a sus filas; archivo nuevo de `juego/`: fila (lo exige `prueba_salud`).
  `seleccion.gd` es la lógica pura (`bloques`, `leer`, `elegir`, `sin_fila`, `huecos`).
- `preparar.gd`: paso previo de `pruebas.bat`; reimporta el proyecto si falta registrar algún `class_name`.
- `prueba.gd`: base de las unitarias (como una clase de JUnit): cada método `prueba_*` es un caso.
- `piloto/piloto.gd`: base de los guiones (`limite_s()`: 240 s antes de darse por colgado; un guion largo lo amplía). Juega sin nadie a los mandos; utilidades para moverse, saltar, atacar,
  pulsar botones, comprobar (`comprobar()`), terminar y quitar el sigilo a los enemigos colocados a mano.
  Lo añade el autoload `Arranque` con `-- --piloto --guion=<nombre>`.
- `piloto/piloto_camara.gd`: base de los guiones `t3_*` (los `t4_*` van con `piloto.gd` y su `_mundo()` del tramo 4; `Arranque.PREFIJOS_TUTORIAL` los juega en el tutorial) (preparar la cámara de la llama, `_andar_local`, `_hasta`, `_matar`, `_golpear_al_mago`, `_cruzar_a(fase)`, `_esperar_cerca`, `_guardia_contra_el_jefe`).
- `piloto/piloto_ejercito.gd`: base de los `t5_ejercito_*` (tutorial con el tramo 5, coordenadas locales, esperar un estado, morir).
- `piloto/piloto_muro.gd`: base de los guiones `t5_muro_*` (`_preparar`, `_activar`, `_equipar`, `_estocada`, `_tras_la_salva`, `_vencer_con_espada`, `_sin_morir`).
- `datos/ruta_tutorial.gd`: recorrido de referencia del tutorial (de ① a ⑮).
- `piloto/medidor.gd`: base de los guiones `*base_rendimiento`: cronometra un punto (proceso y física con marcas propias; CPU de render y GPU del motor), aplica una variante (`sin_personajes`, `ocultos`, `sin_animar`, `sin_sombras`, `media_resolucion`, `sin_lejanos` (quita del árbol los tramos a más de 45 m); `espera_proceso` y `espera_fisica` validan las marcas; las de sombra, en `variantes_sombra.gd`) y escribe una línea JSON (`--salida=`). Además: `--ciclo=v,v` (alterna variantes en rondas sobre el punto montado), `--fotos=<carpeta>` (fotos en vez de medir; con `--ciclo`, solo esas variantes), `--paseo=<s>` (anda, para `--write-movie`) e `--inventario=` (quién proyecta sombra).
- `piloto/piloto.gd` `_vigilar_saltos()` / `_comprobar_sin_saltos()` (`solo-lo-que-se-ve`): en `t4_recorrido`, `t5_recorrido` y `poblado`, falla si algo a la vista está dormido o a saltos.
- `piloto/variantes_sombra.gd`: ajustes de sombra que se aplican y deshacen en marcha (`aplicar`, `aplicar_reversible`, `restaurar`, `inventario`); `antes` = mapas de 4096 y `SOFT_LOW`.
- `piloto/fotos_sombra.gd`: congela la escena y fotografía base, control y cada variante en los tres zooms; `diferencias.jsonl`.
- `rendimiento/lanzar.gd` (lo lanza `rendimiento.bat`, raíz del repo, con Godot cerrado; `rendimiento-base`): exporta (preset `Medicion` de `juego/export_presets.cfg`), lanza cada punto en un proceso aparte, tres pasadas, y escribe `tasks/rendimiento-base/recursos/informe.md`. Opciones: `--pasadas=`, `--solo=`, `--sin-exportar`, `--sin-integrada`, `--sin-editor`, `--variantes=` (con ellas la integrada mide las mismas), `--ciclo`, `--salida=`, `--segundos=`, `--ocupado`. Las cuentas (medianas, diferencia, qué limita) están en `rendimiento/resumen.gd`.
- Los guiones que empiezan por `tutorial_` o `t2_` juegan el tutorial; los `muestra_`, la escena de muestra; los demás, la demo.

## Unitarias (`unitarias/`)
| Prueba | Qué cubre |
|---|---|
| `prueba_kit_drazgo` | `KitDrazgo`: modelos, planta, altura, triángulos, choque sin cilindros, materiales que se desvanecen, nodos `Hueco` y `Fuego`, que cada grabado cabe en el campo de su muro (`grabados_encajan`) y, del sello (`kit-drazgo-sello`): cristal de dos materiales cobalto sin blanco, pedestal (nodo `Cristal` a 3,6 m, plinto y columna de radio 0,35 sin cilindros), puerta grande (nodos, mitades del sello con material propio, `ChoqueLosa` aparte) y el JSON del relieve |
| `prueba_rendimiento` | Las cuentas de la medición base (`rendimiento/resumen.gd`): mediana, diferencia entre pasadas, qué limita y si son los personajes; y el presupuesto (`rendimiento/presupuesto.gd`): topes, veredicto de dibujo y p99 |
| `prueba_salud` | Salud del proyecto: todos los scripts compilan con tipos obligatorios, cada archivo del juego y del arte sale en su ficha de `ia/conocimiento/estructura/`, `cobertura.txt` sin guiones sueltos ni inexistentes, cada guion en un bloque, cada archivo de `juego/` con fila y selección de guiones por cambios (`seleccion.gd`), y `PresupuestoTriangulos` (topes y suelo por categoría; cada `.glb` de personaje) |
| `prueba_interfaz` | Mapa de botones (`Controles`: pausa, equipo, Y, atuendo en cruceta y flechas, fijado solo en stick y rueda), `IconosEntrada` y `datos/textos.csv` (claves, traducciones y marcas de botón) |
| `prueba_modelos` | Tabla `Maderas` y acabado de `importar_personaje.gd` (tejido sin costuras), personajes fundidos (tope de superficies, mismos triángulos, cada vértice en su sitio con su color y acabado, y las mismas poses que el `.glb` sin fundir: ≤ 1 mm, 5 en esqueletos), montón de huesos, clips y duraciones de los Rumes, `PenumbraRume.cantidad()`, `Animador.apoyos_cruzados()` y suelo pisado, y `EstatuaDiosa` (modelo, estados, musgo, rota) |
| `prueba_equipo_y_curas` | `Equipo` y `Pieza` (catálogo, compatibilidad, velocidad, vida y maná, radios), `Equipo.ATUENDOS` y `RuletaAtuendos`, `VidaPorEquipo`, `Curacion` y `EstadoFunda` |
| `prueba_formacion_muro` | `FormacionMuro`: estados, golpes de escudo, cerrar filas, rotura, tope, puestos de los arqueros, huida y recomposición |
| `prueba_estado` | `EstadoJuego` (esperanza, oro, checkpoints, reiniciar), muerte tipo Souls, `ReglasReinicio`, `ReglasMemorial`, `SorteoEsperanza` y `CuentasResurreccion` |
| `prueba_formacion_marcha` | `FormacionMarcha`: puestos (1–8 y 16), lo que alcanza una bola, giro, activación, rotura, huida, anillos y `TacticaCerco` (papeles, puntos, segundo atacante) |
| `prueba_combate` | `Devolucion` (cono, elección, rebote), `PulsacionEsquivar`, `Percepcion` y `ConductaVistazos`, `TacticaFlanqueo` |
| `prueba_planes` | `PlanVuelo`, `PlanEsquinas`, `PlanEscolta`, `PlanDisparos` y `PlanRutina` |
| `prueba_jefe` | `FasesJefe` (umbrales 30/20/10, daño por tipo, tope de 5), `BarraJefe`, clips y duraciones del mago negro (final de `derrota` = `sombrero_caido_v1.glb`) y `RecordatorioDevolucion`, `PistaCristal` (toca a los 30 s, una vez, solo en la cámara) y `PrimerFuego` (gesto solo la primera vez, cristal en el fotograma 8, clip de 22) |
| `prueba_guion_panoramica` | `t4-panoramica`: `GuionPanoramica` (fases, poses de A/B/C, barrido monótono y suave, paralaje, direcciones), los 16 lugares de `MapaPanoramica` en su rumbo y capa, siluetas dentro del telón, collado, luces (las 69 de `luces.json`: 40 cálidas en el poblado, 3 + 9, humo y neblina sin titileo, ninguna blanca), que las texturas del arte existan con el nombre que se carga, la malla con arte (−15°…+30,24°, v lineal en tan, prolongación) y copas de C1, y la vista libre (`MiradaLibre`: arranque, inercia, topes blandos y duros, límites por aspecto 16:9 / 21:9 / 4:3 que dejan ver el pueblo pesquero y la Catedral, paralaje) |
| `prueba_arcano` | `vista-arcana`: `ReglasArcano` (qué existe según el modo, el atuendo y `activo`; fundido de 0,6 s e inversión a medias; colisión desde el progreso 0,5; huella con margen; `pisa` con la altura de los pies); `RuinaArcana`: determinismo, medidas y triángulos |
| `prueba_carga` | `ReglasCarga` (pasos de la barra) y la campanada `empezar_partida` (duración, sin saturar, sin chasquido) |
| `prueba_mapas_camara_sello` | `MapaCamara` y `CampoCamara`, `MapaCamaraAtmosfera`, `MapaSello` y `CampoSello` (alturas, beats, muros, nada tapa, sin escalones ni cuestas), la costura entre tramos y `MapaSelloAtmosfera` (una sola luz con sombra, nada vegetal sobre el relieve ni en la línea de tiro) |
| `prueba_mapas_descenso` | `MapaDescenso`: alturas, cortes, ningún desnivel sin roca, beats y que se vaya y se vuelva a todas partes |
| `prueba_mapas_ruinas_escenario` | `MapaRuinas` y `CampoRuinas`, y `Geometria` y `Decorado` (cajas biseladas, rocas, árboles en rincones, modelos con acabado, `elegir_interactuable`, zonas pobladas) |
| `prueba_mapa_tutorial` | `MapaTutorial` |

## Regla para que la batería no vuelva a crecer
- Una tarea nueva **no crea un guion por defecto**: añade sus comprobaciones al guion de su zona o mecánica (o a la unitaria de su tema). Guion nuevo solo si necesita un escenario o una configuración que ningún existente tiene, y se dice en el SPEC.
- Medidas, fps y capturas van a los manuales (`MANUALES` en `ejecutar.gd`, `pruebas.bat extra`), nunca a la batería normal.
- No se escribe en un guion lo que una unitaria ya verifica sobre los mismos datos. Los guiones se funden no: cada uno asume una escena recién cargada (ver `LEEME.md`); si dos se parecen, se borra el redundante.

## Guiones (`guiones/`)
| Guion | Qué cubre |
|---|---|
| `ajustes` | Menú de pausa con teclado, foco al morir el fijado, machacar parry |
| `poblado` | Los 21 vecinos con oficios: clips y puestos de cada perfil, reparto con aforo, charlas por parejas, reacciones y muerte sueltan el puesto, nadie sale de la aldea ni se engancha; el decorado del kit comparte material (sin luces ni procesos, lo pequeño sin sombra) y el caballero cruza la aldea; cada uno con su color de ropa; fuera de pantalla se anima a 8 Hz; con ventana, ≥ 60 fps con los 21 a la vista |
| `arena` | Esqueleto sin escudo y esqueleto mago |
| `arquero` | Flecha clavada y flechas paradas con el escudo |
| `bloqueo_fuego` | Devolver bolas de fuego |
| `caida` | Ataque en caída |
| `carrera` | Voltereta frente a correr; estocada |
| `combate` | Fijar, cambiar de fijado, parry, defensa perfecta y remate |
| `contraparry` | Parry de los esqueletos al atacar |
| `atuendo_rapido` | Cambio rápido de atuendo en la demo: alternar, 0,35 s, vida y maná, casos ignorados (aire, ataque, rodar, aturdido, cinemática), cruceta sin fijado, rueda contextual |
| `curar` | Curarse con esperanza |
| `esperanza_enemigos` | Sorteo de esperanza al morir en la demo: los 13 enemigos, seguro, recogida, revivir, morir_ya, dos a la vez, foso, pilares, jefe, mensaje de la primera llamita |
| `equipo` | Menú, reglas, maná, bola de fuego y velocidad |
| `foso` | Saltar el foso con cada equipo; caer en la demo no quita vida |
| `funda` | Guardar y sacar las armas |
| `fijar_cristal` | Fijar blancos que no son enemigos (muestra de los cristales): jefe 20 m y resto 9 m, espalda cuenta más lejos, el cristal alto se fija y se rompe desde 6 puntos (hasta 13,4 m), sin fijar la bola revienta contra el plinto y solo parpadea, la espada rebota en el bajo, el bajo se rompe sin fijar, latido, aro y zumbido, romperse una sola vez, esquirlas borradas, anillo vedado |
| `memoria` | Todo lo creado en juego se borra; esperas |
| `muestra_drazgo` | Muestra del kit drazgo: arco, rampa, puerta cerrada, columna y, al este, el rincón de la cámara (se llega andando, no atraviesa el muro monumental ni la pila, pisa el círculo) y el del sello (no atraviesa pedestal, puerta grande ni balaustrada entera; pasa por el hueco de la rota); con `--capturas`, fotos |
| `tutorial_avance` | Submenú «Avanzar» del menú (abrir, saltos, volver, textos) y `NivelTutorial.aplicar_avance()` con `camara`, `sala_sello` y `mirador`: su sitio, equipo, 5 de esperanza, checkpoint, sellos apagados y puerta |
| `tutorial_carga` | La pantalla de carga de verdad (`menu-inicio`): menú → tutorial (campanada, parpadeo, negro a 1–2 s, barra por tramos, nada se mueve ni suena, nivel igual que de golpe, cada personaje a su altura y el mago negro en el suelo de su cámara (`error-jefe`), despertar), «Avanzar», demo y «Reiniciar» con pulsaciones descartadas; con `--capturas`, dos fotos |
| `poblado_rume` | Túnel y plaza de ida y vuelta, armas guardadas, rampa y mirador, saltos contra todos los bordes; la penumbra y su vuelta atrás; los Rumes (gestos, figurantes, el anciano no sale); savia y copos; fps en la plaza con ventana |
| `aldea_rendimiento` (manual) | Aldea de la demo: ms, p99 (≤ 16,6 ms, mediana de 3 pasadas), draw calls (≤ 1550 en el centro con vecinos quietos), triángulos y memoria de vídeo en tres sitios × tres zooms, con y sin el kit, y desglose; escribe en `tasks/aligerar-vecinos/recursos/`; `--etiqueta=`, `--capturas=`, `--muestra=x,z` (solo fotos) |
| `base_rendimiento` (manual) | Medición base, demo: `aldea` y `poblado_rume` (`piloto/medidor.gd`); sin ventana solo comprueba el montaje |
| `tutorial_base_rendimiento` (manual) | Medición base, tutorial: `campamento`, `ejercito`, `camara_llama` y `panoramica` |
| `recarga_efectos` | Recargar en mitad de efectos no da errores |
| `reinicio` | «Reiniciar» y la tecla R |
| `sigilo` | Desprevenidos, vista, oído, alerta, furtivo (en la cripta) |
| `zonas` | Zonas y pasillos; nadie sigue por un pasillo |
| `tutorial_atmosfera` (manual) | Atmósfera (F6a) |
| `tutorial_combate1` | Presagio, umbral, combate 1, llamita |
| `t2_atmosfera` (manual) | Santuario de noche: kit drazgo y Elandas puestas, haces y luces (sombras), niebla por altura, luz de conjuro, fogonazo, emisores y silencio; con `--capturas` (y ventana), una foto por beat y la luminancia del foso |
| `t2_limites` | Santuario: bordes, foso, flechas desde la galería, ni troncos ni límites en lo pisable |
| `t3_atmosfera` (manual, `extra`) | Cámara de la llama de noche (`t3-atmosfera`): muros del kit sin cajas, cinco grabados en su `Hueco`, vegetación, ≤ 2 luces con sombra, pila y resplandor que se apagan con la llama, emisores con nombre (cántico mudo), derrota (braseros bajos, ambiente callado, haz de la salida). Con `--capturas`, una foto por beat y fase |
| `t3_limites` | Cámara de la llama: bordes, ni troncos ni límites ni árboles en lo pisable, ningún muro ni árbol tapa desde la cámara y se ven las cuatro esquinas con el encuadre de combate |
| `t5_muro_estocada` | El muro (`t5-muro-escudos`): espera, tres golpes, avance, firme, salvas cada 3 s, no se cruza la línea, a lo loco se muere, y se gana con la estocada |
| `t5_muro_fuego` | El muro: esperanza, encuadre, cerrar filas, huida y reinicio; tres bolas tumban los escudos, no llegan a los arqueros y cada una trae su salva |
| `t5_muro_tronco` | El muro: la cuña de su tronco, delante (desde detrás no; el fuego sí, desde el sur; cruje, arrolla quieto y no saltando; huir o morir lo reponen), 2 a los tres escudos y guardia rota, revienta sin llegar a los arqueros |
| `t5_muro_senda` | El muro: el mago tira entre salvas; por las dos rocas a la senda, matarlo, caer sobre un arquero y romper el muro por detrás |
| `t5_recorrido` | El tramo 5 (`t5-greybox`): el escalón de 0,8 m (corte limpio, esqueletos en el borde), los 24 saltos con coraza y túnica, el tramo entero ida y vuelta, el «Continuará…» y fotos por beat |
| `t5_cornisa` | Tramo 5 ④ (`t5-tabas-vigia`): los de las tabas no oyen trotar (sin distraer, sí), juegan, saltar sin atacar alerta, el ataque en caída mata a uno de un golpe furtivo (también cayendo encima) y el reinicio; con `--capturas`, fotogramas de la partida |
| `t5_vigia` | Tramo 5 ⑤: corriendo se le alcanza y no suena; trotando o dejándole, toca y los tres se alzan y acuden; tropieza y sigue; siluetas con la túnica; reinicio a media carrera y a medio alzar; reposo a más de 40 m; con `--capturas`, fotos |
| `t5_troncos` | El campo de los troncos (`troncos-rodantes`): el tronco (calle, caída, daño, salto, voltereta, guardia rota), turnos de los leñeros, cruce sin reaccionar (coraza y túnica), flechas (cadencia y extremo este), rocas y la patrulla de la franja (`zona-troncos`); fotos `salto_*` |
| `t5_terraplen` | Las tres rocas, los leñeros arriba, la cuña, el atropello y su encuadre, el fuego y el reinicio; fotos `atropello_*` |
| `t5_limites` | Los límites del tramo 5: no se sale andando ni saltando, el vado rescata sin daño, ni árboles ni orla en el camino y nada lo tapa |
| `t5_ejercito_espada` | El ejército a espada: espera, aviso, marcha, rotura a 6 m, el cerco, anillos y tajos de dos en dos, huida, morir y vencerlos |
| `t5_ejercito_fuego` | Dos bolas al bloque: rompen filas y caen ≥ 3 |
| `t5_ejercito_memorial` | El caído ocre y el memorial; vencidos no vuelven (sin formarlo y formado); con uno en pie, los dieciséis |
| `t5_isla` | La isla arcana (`t5-isla-arcana`): volumen del zumbido arriba y abajo, sin túnica no se pasa, ponerse y quitarse la túnica en la boca, cruzar, bordes, vasijas y oro, altar, primera vez, árboles y recarga; la primera túnica lejos de la cámara del mago no mueve la cámara (tramo 3 dormido) y reaparecer suelta el encuadre |
| `t5_memorial` | La entrada del tramo 5 (`t5-titulo-caido`): el título solo hacia el oeste y una vez, oculto en pausa y esperando a un mensaje; el caído verde y su memorial; la vasija con 3 monedas; morir y reaparecer en él; recarga con el túmulo |
| `t5_vado` | El vado (`t5-vado`): puestos, la línea, turnos de 2,6 s, rescate y respiro, bola devuelta, cruce a saltos y hasta el zarzal, fuego amigo, el del escudo no cruza y al agua se desmorona (llamita en la orilla), reinicio al morir |
| `t4_recorrido` | Tramo 4 (`t4-greybox`; `t4-atmosfera`: `_noche()` = una sola luz con sombra, ninguna blanca, sin cajas de muro, relieve del kit, partículas, vegetación y emisores con nombre y mudos): de la salida de la cámara a la bajada andando; la puerta de la sala cerrada no se cruza y, con `abrir_ya()`, sí; seis marcadores; sin checkpoint nuevo; «Continuará…» en el último recodo del tramo 5 (la bajada ya no lo es) y la demo con la esperanza y el oro; con `--capturas`, una foto por beat. `t4-panoramica`: la panorámica entera (trigger z = 9,5, asomo, la primera vez no se corta, cámara de vista en perspectiva, telones/cielo/copas a la vista, telones, Aullido y las 69 luces con el arte definitivo (no siluetas) y los demás tramos ocultos, fotos A/B/C, duración, restauración, no se repite sola, «Contemplar» abre la vista libre (cámara de vista, pista, arranque −5°/−14°, saltar y atacar no salen, giro con `Input.action_press` hasta los topes —entran la Catedral con su Aullido y el pueblo pesquero y el encuadre no sale del arte—, fotos de los dos extremos, con la pausa B solo la cierra, B sale, todo vuelve y la pista se oculta; la duración por reloj solo sin `--capturas`) y el «Continuará…» que exige haberla visto |
| `t4_limites` | Tramo 4: F9 (apaga los sellos y abre la puerta), bordes, ni troncos ni límites ni árboles en lo pisable, límite del mirador ≥ 3 m, ningún muro ni árbol tapa salvo el marco de la puerta (piedra del kit); con `--capturas`, el relieve al subir y el marco al salir |
| `t3_ritual` | Cámara de la llama, ritual (`t3-ritual-fase1`): los nueve y el mago quietos en el corro, sello de salida ardiendo; cruzar z = 25 lanza la cinemática (6,6 s: pila apagada, giro, elevación, barra, sello de entrada), sin control ni menú; después fase 1, entrada cerrada y cada uno en su puesto. Con `--capturas`, un fotograma cada 0,2 s |
| `t3_fase1` | fase 1: bola cada 8 s, nunca dos tajos ni dos proyectiles en vuelo, tiran por turnos, L1–L3 acosan y L4–L5 escoltan, herir al mago (aturdido, retirada a B3 con escoltas) y cambio a la fase 2 a 30 (invulnerable 2,5 s, nueve desmoronados al soltar el conjuro, vuelo) |
| `t3_resurreccion` | anillo, huesos (6 s), hilo (8,5 s) y alzado a los 10 s (guion con duración fijada a 10 s); herir al mago corta el alzado y reinicia la cuenta; aviso «ve a por él»; esperanza. Con `--capturas`, la resurrección cortada |
| `t3_muerte_jefe` | morir en fase 1, en pleno cambio a 30 y en las fases de vuelo 2, 3 y 4: reaparece fuera y la sala vuelve entera al corro (jefe lleno de espaldas, sin barra, sin duelo de cámara, braseros naranja); al volver, entrada corta sin cinemática |
| `t3_fase2` | fase 2 (`t3-fases-vuelo`): cambio de 2,5 s (invulnerable, sin fuego, los nueve se desmoronan, sube a 2,2 m), esquinas en orden (la primera, la más lejana), una bola cada 3,6 s, salto a < 4 m, el brasero llamea 0,5 s antes, recordatorio de devolver y una bola devuelta de verdad que le llega y quita 2 |
| `t3_fase4` | fase 4 y derrota: los nueve se alzan en el corro, L1–L5 acosan, L6–L9 solo tiran en el hueco entre ráfagas (nunca dos fuegos), cuentas de resurrección, y a 0 de vida clip de derrota, esqueletos desmoronados y fin del duelo |
| `t3_derrota` | la derrota del mago (`t3-derrota-sombrero`): último golpe en cámara lenta 0,3× × 0,6 s, cámara al mago con zoom cercano y de vuelta al caballero en zoom normal en el fotograma 84; los nueve desmoronados sin esperanza; rayos en 6, 14, 22 y 32, explosión en 54, golpe del sombrero en 66 y cambio en 84; dos llamitas al caballero (+2) y la tercera a la pila, de donde resurge el cristal drazgo (sin llama blanca); braseros naranja, barra fuera, sellos ardiendo y sombrero usable |
| `t3_sombrero` | el sombrero y la salida: aviso y brillo solo desde el 84; con los sellos ardiendo «Continuará…» no salta ni plantado en su línea; bloqueo suave en z = 10,9 (aviso, paso atrás, sin repetir antes de 3 s); andar, arrodillarse, hurgar, incorporarse y panel `t3_tunica`; túnica y bastón obtenidos al cerrar, coraza, espada y escudo puestos y el menú los ofrece; al cerrar el panel los sellos NO se apagan y no se sale con el cristal entero (`t3-cristal-pila`) |
| `t4_cristal_pila` | el cristal de la pila (`t3-cristal-pila`, tutorial 04 ①–③): resurge en el fotograma 54 (×1,25, centro 1,3 m, fijable a 12 m; ni golpeable ni fijable mientras sube; pila a cobalto, sin llama blanca); antes del sombrero, examinarlo o golpearlo da `t3_bloqueo_salida`, giro y cámara al sombrero sin control (enfriamiento 6 s); al cerrar el panel los sellos no se apagan y sale `t4_atuendo`; después `t4_cristal_examinar` y `t4_cristal_acero` (cada 4 s, la espada no lo daña); bloqueos de z = 10,9 y z = 25,7 sin texto; pista (se para fuera de la cámara y sobre un nodo del grupo `arcanos`; `t4_atuendo` o `t4_fijar`); gesto del primer fuego (`mirar_baston`, cristal del bastón en el fotograma 8, bola a ≈ 1,05 s); la bola rompe el cristal, la cámara se va a las llamas de la salida y vuelve al caballero sin quitarle el control, y la onda apaga primero la salida (≈ 0,8 s) y luego la entrada (≈ 1,2 s); con `--capturas` guarda los fotogramas del GIF |
| `t4_sala_sello` | la sala del sello (`t4-sala-sello`, tutorial 04 ⑦–⑨; cuatro pasadas con recargas; `t4-atmosfera`: luz de 4 m de cada cristal, luz del sello que baja con cada mitad y se va al deshacerse, motas de los hilos): puerta grande y dos cristales altos (×1,0, centro 3,6 m, 14 m, no interactuables) con sus hilos y el sello partido; bordillo a 0,9 m de cada pilar (se llega hasta él y, fijando, la bola rompe el cristal desde ahí, en los cuatro lados); leer la puerta (`t4_puerta_sellada`) y la pista de 60 s (solo si no se fijó ninguno, una vez); sin fijar la bola revienta contra el plinto; fijando, cada cristal roto recoge su hilo, apaga su mitad, hace ceder la puerta 5 cm e intensifica al otro (orden CO-CE y CE-CO); la apertura: ≈ 1,6 s hasta hundirse, ≈ 8,2 s con dos atascos (al 30 % de 0,5 s y al 65 % de 0,7 s), cámara con peso 0,5 y control del caballero, losa sin choque al final; recargas con solo CO roto y con los dos rotos; con `--capturas` guarda los fotogramas del GIF |
| `vista_arcana` | la vista arcana (`vista-arcana`, tutorial 04 ④ y ⑤; una pasada de ≈ 55 s con el jefe vencido por el piloto): zumbido apagado hasta el fotograma 84 de la derrota y no antes; pretil y tapón antes de la túnica; con la túnica, puente y pretil (existe y choca / se esfuma), deriva de cámara de peso 0,35 sin quitar el control y una sola primera vez; cruzar el puente y el oratorio sin caerse; cruceta y menú de equipo negados encima del puente (una vez por enfriamiento); nueve vasijas con su oro, monedas y llamita; paredes invisibles; cambio forzado sobre el puente y en la boca (el puente espera, el pretil no choca con quien está dentro); sin túnica no hay nada; recarga con el jefe vencido; árboles. Con `--capturas`: fotos con y sin túnica y fotogramas para el GIF |
| `t3_recarga` | recargar con el jefe vencido (cuatro pasadas): morir tras vencer no reinicia la sala y deja la entrada abierta; vencido sin inspeccionar (sin jefe ni esqueletos, sombrero en (20, 19,7) con aviso y brillo, cristal flotando sobre la pila cobalto, salida ardiendo, entrada abierta, bloqueos en pie); vencido e inspeccionado (túnica y bastón otra vez, salida aún ardiendo con el cristal entero); con `cristal_pila_roto` (sellos apagados, sin bloqueos, pila vacía y a oscuras; `Reiniciar` a cero) |
| `t3_pelea` (manual) | la pelea entera de la fase 1 a la derrota jugada por el piloto (`T3_DEVUELVE` = fracción de bolas que devuelve) y cronometrada por fase; vuelca los tiempos en `juego/tasks/t3-fases-vuelo/recursos/pelea_<%>.txt` |
| `t2_emboscada` | Santuario ⑥: el trigger z = 27 (una vez), F1 por su recorrido, F2, F3 y F4 alzándose a la vez a los 0,6 s en las tres salidas (oeste, este, sur) y cerrando el cerco despacio (≈ 0,8 m/s), zoom ×1,15, un solo atacante, ≥ 0,9 s entre miembros, algún tajo por el lado, sin recuperar vida fuera de la zona, llamita solo de F1 |
| `t2_muerte_plaza` | Santuario ⑥: morir con F1 en su recorrido y F4 sin salir (CP3, vivos a su puesto, trigger una vez); el contador de F4 solo corre en la plaza; morir con F4 fuera: muertos siguen muertos, vivos de pie y con vida llena |
| `t2_foso_cinematica` | Santuario ⑯⑰: cruzar la línea lanza la escena de K una sola vez; al acabar, M3 caído, K tendido en la plataforma y tres magos en pie |
| `t2_foso_devolver` | Santuario ⑱–⑳: turnos, bola de 1, columna, avisos, devolver las tres, calma tras devolver, llamita, puerta, memorial de K (con su esquina sin atasco) y salida |
| `t2_foso_muerte` | Santuario ⑱: morir a mitad devuelve a CP5 sin cinemática, con los magos caídos aún caídos y sin conjuros hasta cruzar |
| `t2_foso_caida` | Santuario ⑱: caer al foso quita un rombo sin empujón; con el último, muerte y CP5; un cadáver que cae o morir en el fundido del rescate reaparecen una sola vez |
| `t2_salvas` | Santuario ⑪⑫: la primera salva en tiempo normal (sin cámara lenta), el aviso de rodar, una voltereta la esquiva, salvas cada 3 s (un rombo como mucho), zoom lejos obligado, G1 baja pegado al suelo al cruzar z = 34, y la muerte (CP4, G1 a su puesto, el aviso vuelve si no rodó) |
| `t2_galeria` | Santuario ⑬: los arqueros se reagrupan en línea sin tirar, turnos de 2 s en total y salvas al acercarse, G1 sin correa tras el muro, G3 se alza detrás del caballero, la muerte lo devuelve todo a su sitio, el arquero tapado espera, `grupo_derrotado`, D3; G2 en su puesto |
| `tutorial_decorado` | Sin cajas de greybox a la vista; tiendas y estandarte con trama de tela (`lona`) |
| `tutorial_inicio` | Cinemática del despertar (fases, sin poder saltarla, ≈ 16 s, barras, control al final, una sola vez), recoger armas, salida |
| `tutorial_memorial` | Memorial sobre el aliado |
| `tutorial_muerte` | Muerte tipo Souls en el tutorial: reaparece en el inicio, montón, el esqueleto del claro vuelve a dormir, llamita fija una vez, B espera |
| `muerte_souls` | Muerte tipo Souls en la demo: montón grande, 1 al reaparecer, segunda muerte, recogerlo (sonido y mensaje), sin esperanza |
| `tutorial_rendimiento` (manual) | ≥ 60 fps a 1080p (con ventana): tramo 1, santuario, foso, cámara de la llama (cinco sitios y la pelea en sus cuatro fases, con los diez en pie en la 1 y la 4) y tramo 4 (`t4-atmosfera`, `--solo_t4`: cinco sitios, la apertura de la puerta, el mirador y la vista libre de «Contemplar») |
| `tutorial_ruinas` | De las ruinas al final del camino nuevo |
| `t5_zarzas` | Zarzas (`t5-zarzal`): la espada no las daña (rebota solo en la del rincón), la del rincón cierra andando y saltando, prenden con la bola (también desde dentro y con la de un mago), 1 de daño una vez a caballero y esqueleto, vuelven con el mundo; con `--capturas`, fotos; los dos dormidos (delatados por la túnica, a 3 m, muerte asomando, reinicio) |
| `t5_tablones` | Tablones y hoyo (`t5-zarzal`): aguantan andar, saltar, espada y fuego, nada de abajo se toca, la caída desde la roca los rompe, llamita y vasijas, salida por la piedra, esqueleto que solo cae empujado, reinicio |
| `t5_refugiado` | El niño del árbol hueco (`t5-refugiado`): miedo y sollozo, ni espada ni fuego, el tronco no se atraviesa, sin y con esperanza, la marcha fuera de cuadro y qué vuelve al morir; `--capturas` |
