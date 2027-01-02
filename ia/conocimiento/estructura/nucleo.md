# Estructura: núcleo (`juego/scripts/nucleo/`)

> Autoloads (servicios que Godot crea al arrancar y no borra al cambiar de escena) y utilidades comunes.
> **Palabras clave:** autoload, capas, colisión, medidas, radio, efectos, parada, escala de tiempo, recursos, caché,
> sonidos, controles, botones, estado de la partida, arranque, piloto.

Autoloads, en este orden (`project.godot`, sección `[autoload]`): `Controles`, `Sonidos`, `Recursos`, `Arranque`,
`IconosEntrada`, `EstadoJuego`, `Transicion`.

## Archivos

### `controles.gd` — autoload `Controles` (Node)
Registra por código el mapa de entrada (teclado y mando) y lee el movimiento. La cabecera del archivo es la tabla de
botones de referencia (ver [interfaz_y_controles](../mecanicas/interfaz_y_controles.md)).
- **Acciones nuevas** (`atuendo-rapido`): `atuendo_sig` / `atuendo_ant` (cruceta ← →, flechas), `rueda_arriba` / `rueda_abajo` (rueda del ratón; las leen `Jugador` (fijado) y `CamaraIso` (zoom) como evento); `fijar_izq` / `fijar_der` solo en el stick derecho.
- **Entrada:** `movimiento()`, `derecho_vertical()`, `mirada()` (la vista libre del mirador: stick izquierdo / WASD + stick derecho, x derecha, y arriba, zona muerta 0,18); construcción del mapa a partir de «# --- Construcción del mapa».
- **Pruebas:** unitaria `prueba_interfaz`.

### `sonidos.gd` — autoload `Sonidos` (Node; 477 l.)
Sonidos por evento: usa los archivos de `juego/audio/<evento>/` si hay y, si no, un provisional sintetizado.
Sala del sello (`t4-sala-sello`): `hilo_luz` y `puerta_grande_hunde` (bucles), `hilo_recoge`, `sello_mitad_apaga`, `sello_deshace`, `puerta_estremece`.
Vista arcana (`vista-arcana`): `zumbido_arcano` (bucle, coral etéreo con `_coral()`), `arcano_aparece`, `arcano_desaparece` (el anterior, al revés: `_inversa()`) y `arcano_niega`. `Efectos.chispas_arcano()` son sus chispas turquesa.
- **Entrada:** `reproducir(evento, pos, volumen_db)`, `reproducir_bucle(evento, padre, …)`, `crear_emisor(evento, padre, …)` (3D sin bucle), `callar()`,
  `salir(codigo)` (cierre ordenado: espera a soltar los bucles), `archivos_reales(evento)`.
- **Señales:** `reproducido(evento)` — cada sonido que suena (lo escuchan las pruebas).
- **Secciones:** a partir de «# --- Provisionales sintetizados», una función por sonido provisional.
- **Mecánicas:** [sonido](../mecanicas/sonido.md).

### `recursos.gd` — autoload `Recursos` (Node)
Caché de mallas, materiales y formas repetidas. Existe para no tener estado en `static var` (ver CLAUDE.md, «Memoria»).
- **Entrada:** `obtener(clave, crear: Callable)`, `cuantos()`.
- **Reloj de juego:** `ahora_ms()` — al jugar es el del PC; en las pruebas con reloj simulado (`fps_fijos`, lo pone `Arranque` con `--reloj-fijo=`) cuenta fotogramas. La lógica mide el tiempo con él.
- **Reloj del PC en microsegundos:** `reloj_pc_us()`, para presupuestar trabajo dentro de un fotograma (`MontajeTramos`); no para la lógica del juego.
- **Pruebas:** guion `memoria`.

### `arranque.gd` — autoload `Arranque` (Node)
La muestra del kit drazgo (`ESCENA_MUESTRA`) la cargan los guiones `muestra_*`, la del mago negro (`ESCENA_MUESTRA_MAGO`), ninguno ya (solo F6), y la de los cristales (`ESCENA_MUESTRA_CRISTAL`), el guion `fijar_cristal`; abiertas sueltas (F6) no saltan al menú
(`se_queda()`).
Lee la línea de comandos: `-- --tutorial` o `-- --demo` se saltan el menú de inicio; `-- --piloto --guion=<nombre>`
añade el piloto automático a la escena (y lo vuelve a añadir al recargarla). Con `--piloto` fija la semilla del azar.
- **Entrada:** `escena_inicial(args)`.
- **Lo usan:** la batería de pruebas ([pruebas](pruebas.md)).

### `iconos_entrada.gd` — autoload `IconosEntrada` (Node)
Convierte las marcas de botón de los textos (`{atacar}`, `{bloquear}`, `{atuendo}`…) en iconos BBCode. Hoy fuerza la familia XBOX.
- **Entrada:** `formatear(texto)`, `formatear_para(texto, familia)`, `ruta_icono(nombre, familia)`.
- **Señales:** `familia_cambiada(familia)`.
- **Pruebas:** unitaria `prueba_interfaz`.

### `estado_juego.gd` — autoload `EstadoJuego` (Node)
- `carga_gradual` (`carga-por-proximidad`): los niveles se montan por proximidad; cierto al jugar, falso con `--piloto` o `--script` salvo que el guion lo pida. `reiniciar_partida()` no lo toca.
- `ejercito_vencido` (`t5-ejercito`): cayeron los ocho del descenso; solo lo borra `reiniciar_partida()`.
Lo que la partida recuerda aunque cambie o se recargue la escena: esperanza, oro, memorial activo (dónde reaparecer), montón de esperanza dejado al morir, llamitas fijas ya soltadas,
indicadores de lo ya visto (también el presagio, la primera salva y la primera voltereta del tutorial 02: `presagio_t2_visto`, `salva_t2_vista`, `rodar_visto`) y memoriales formados. `reiniciar_partida()` lo pone todo a cero. `cinematica_mago_vista`: la cinemática del mago negro ya se vio (la segunda vez, entrada corta). `mago_negro_vencido` y `sombrero_inspeccionado` (`t3-derrota-sombrero`): al recargar la cámara de la llama, qué queda como la dejó la derrota. `cristal_pila_roto` (`t3-cristal-pila`): el cristal de la pila ya estalló (sellos apagados, pila vacía); `primer_fuego_visto`: el gesto de mirar el bastón antes del primer disparo, una vez por partida. `titulo_descenso_visto` (`t5-titulo-caido`): ya salió el nombre del tramo 5.
- `t4-sala-sello`: `cristal_sello_oeste_roto`, `cristal_sello_este_roto` y `puerta_sello_abierta` (la sala del sello se monta según ellos al recargar).
- Sueltos de `pulido-tutorial`: `fijar_visto` (el aviso «Fija al enemigo» sale una vez por partida).
- Suelto de `animacion-despertar`: `despertar_visto` (la cinemática del despertar sale una vez por partida; `reiniciar_partida()` la devuelve).
- `vista-arcana`: `vista_arcana_vista` (la primera revelación de un conjunto arcano `CON_TUNICA` ya ocurrió; una vez por partida; a cero en `reiniciar_partida()`).
- **Entrada:** `sumar_esperanza()`, `gastar_esperanza()`, `sumar_oro()`, `gastar_oro()`, `fijar_memorial_activo()`,
  `memorial_activo_en()`, `perder_esperanza()`, `dar_esperanza_inicial()`, `recoger_monton()`, `hay_monton_en()`, `descartar_monton()`, `soltar_llamita_fija()`, `formar_memorial()`, `memorial_formado()`, `giro_memorial()`, `reiniciar_partida()`.
  Sorteo de esperanza: `muertes_sin_esperanza` (contador global del seguro; solo «Reiniciar» lo pone a 0),
  `sortear_esperanza(probabilidad, jefe)` (síncrono, usa `SorteoEsperanza`) y `fijar_semilla(n)` (guiones).
  `avance` (punto al que salta el tutorial desde la opción «Avanzar» del menú; `NivelTutorial.aplicar_avance()` lo consume).
- **Señales:** `esperanza_cambiada(total)`, `oro_cambiado(total, cambio)`, `monton_cambiado`.
- **Pruebas:** unitarias `prueba_estado`.
- **Mecánicas:** [curacion_y_esperanza](../mecanicas/curacion_y_esperanza.md), [objetos_y_oro](../mecanicas/objetos_y_oro.md),
  [vida_muerte_reaparicion](../mecanicas/vida_muerte_reaparicion.md), [memorial](../mecanicas/memorial.md).

### `transicion.gd` — autoload `Transicion` (Node)
Cambiar de escena con fundido, «Cargando...» y barra (`menu-inicio`): lectura en segundo plano y, en un `NivelPorTramos`, sus tramos iniciales (todos si no es gradual), uno por fotograma y con la escena parada. Con `--piloto`, `real = false`: cambios directos salvo que el guion lo pida.
- **Entrada:** `empezar(ruta)` (menú), `reiniciar()` (pausa y R; pone la partida a cero).
- **Señales:** `negro_completo`, `paso(progreso)`, `terminada`.
- **Pruebas:** guiones `tutorial_carga`, `reinicio`.

### `reglas_carga.gd` — `ReglasCarga` (función estática)
`progreso(lectura, tramos_hechos, tramos)`: pasos iguales de la barra. **Pruebas:** unitaria `prueba_carga`.

### `capas.gd` — `Capas` (constantes)
Capas de colisión con nombre: `ESCENARIO` (1), `JUGADOR` (2), `DESTRUCTIBLES` (4), `ESCOMBROS` (8), `ENEMIGOS` (16),
`NEUTRALES` (32), `LIMITES` (64, las paredes invisibles), `CRISTALES` (128, los cristales drazgos); combinadas, `GOLPEABLES` (con los cristales), `SUELO` y `ANDAR` (escenario y
límites: la máscara de quien camina). Los mismos nombres están en `project.godot`. Nunca números sueltos.

### `medidas.gd` — `Medidas` (constantes y función estática)
Radios en «personajes»: `Medidas.radio(n)` = 0,25 + 0,5·n m.

### `efectos.gd` — `Efectos` (Object; funciones estáticas)
Efectos compartidos. **Único sitio que toca la escala de tiempo.** Todo lo que crea se borra solo.
- **Entrada:** `parada()` (congelación de impacto), `poner_escala()`, `camara_lenta()`, `sacudir()`, `destello()`,
  `brillo()`, `estrellas()`, `luz_esperanza()`, `chispas()`, `chispas_cobalto()`, `polvo()`, `humo()`, `onda()`, `halo_critico()`,
  `etiqueta()`.
- **Pruebas:** guiones `memoria` y `recarga_efectos`.
