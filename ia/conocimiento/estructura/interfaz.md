# Estructura: interfaz (`juego/scripts/interfaz/`)

> La capa 2D: vida, maná, contadores, mensajes, cine y menús. Escucha señales; nadie del juego la llama para avisar.
> **Palabras clave:** interfaz, HUD, rombos, maná, contador, esperanza, oro, mensaje, aviso, panel, cine, barras,
> desaturado, pausa, menú de equipo, menú de inicio.

## Archivos

### `interfaz.gd` — `Interfaz` (CanvasLayer; 492 l.)
Vida y maná (con 2 rombos o menos, la primera vez, el aviso «Cúrate con Y»: `_avisar_curar`), chuleta de controles (oculta en el tutorial), fundido a negro, menú de pausa y menú de equipo. Crea los
componentes `ContadorEsperanza`, `ContadorOro`, `Mensajes` y `Cine`, y delega en ellos. Escucha las señales del
jugador (vida, maná, muerte, sin maná). También escucha `EstadoJuego.esperanza_cambiada` para el mensaje de la primera llamita (`_al_cambiar_esperanza`, `esperanza_01`, una vez; vale en tutorial y demo).
- **Entrada:** `mensaje()`, `poner_negro()`, `fundido()`, `mostrar_aviso()`, `mostrar_mensaje_narrativo()`,
  `mostrar_panel()`, `pausar(si)`, `abrir_equipo(si)`; accesos `mensajes()`, `contador_oro()`, `contador_esperanza()`, `cine()`.
- **Secciones:** «# --- Textos del tutorial», «# --- Pausa», «# --- Equipo».
- **Pruebas:** guiones `ajustes`, `equipo`, `reinicio`.
- **Mecánicas:** [interfaz_y_controles](../mecanicas/interfaz_y_controles.md).

### `mensajes.gd` — `Mensajes` (Control; componente de `Interfaz`)
Los textos: aviso abajo (no bloquea), mensaje narrativo arriba (no bloquea), aviso flotante sobre un interactuable y
panel modal que pausa y espera *confirmar*. Todo pasa por `IconosEntrada.formatear()`.
- **Entrada:** `mostrar_aviso()`, `ocultar_aviso()`, `mostrar_mensaje_narrativo()`, `mostrar_flotante(objetivo)`,
  `mostrar_panel(texto, estilo)`, `panel_abierto()`, `entrada_panel()`; consultas para pruebas `aviso_visible()`,
  `narrativo_visible()`, `flotante_visible()`, `texto_panel()`; `narrativo_en_marcha()` (también mientras entra).
- **Señales:** `panel_cerrado`.

### `rotulo_zona.gd` — `RotuloZona` (Control; componente de `Interfaz`, `Interfaz.rotulo_zona()`)
El nombre de una zona en grande (84 px, hueso, a 0,3 de la altura) con un filete a cada lado. `PROCESS_MODE_PAUSABLE`: en
pausa o menú se oculta y se congela. Espera mientras haya mensaje narrativo, panel, barras de cine, fundido o pausa
(`debe_esperar()`, estática); `zona_nueva` suena al salir de verdad.
- **Entrada:** `mostrar(clave)` (desde fuera, `Interfaz.mostrar_rotulo_zona(clave)`); para pruebas `texto_visible()`,
  `esperando()`.
- **Lo usan:** `SecuenciaRuinas` («Ruinas Drazgas») y `EntradaDescenso` («El Descenso de los Caídos»).
- **Pruebas:** unitaria `prueba_interfaz`, guiones `t5_memorial` y `tutorial_ruinas`.

### `contador_esperanza.gd` — `ContadorEsperanza` (Control; componente de `Interfaz`)
Arriba a la derecha: llama blanca y número. Oculto hasta la primera llamita; late al subir y parpadea sin esperanza.
Escucha `EstadoJuego.esperanza_cambiada`.
- **Entrada:** `parpadear()`, `texto()`.
- **Mecánicas:** [curacion_y_esperanza](../mecanicas/curacion_y_esperanza.md).

### `contador_oro.gd` — `ContadorOro` (Control; componente de `Interfaz`)
Abajo a la derecha. Visible si hay motivo: el oro cambió (3 s), zona poblada con oro, menú de equipo abierto o
`pedir_visible()` (para comerciantes).
- **Entrada:** `debe_verse()`, `menu_equipo(abierto)`, `pedir_visible(motivo, si)`, `texto()`.
- **Mecánicas:** [objetos_y_oro](../mecanicas/objetos_y_oro.md).

### `cine.gd` — `Cine` (Control; componente de `Interfaz`)
Barras negras (entran y salen en 0,4 s) y desaturado del mundo con un sombreador de pantalla (`desaturar.gdshader`).
- **Entrada:** `barras(si)`, `barras_puestas()`, `desaturar(cantidad, segundos)`, `desaturado()`.
- **Mecánicas:** [camara_y_fijado](../mecanicas/camara_y_fijado.md), [tutorial](../mecanicas/tutorial.md).

### `menu_inicio.gd` — `MenuInicio` (Control; escena `escenas/menu_inicio.tscn`, escena principal)
Elige tutorial o demo; cada botón con destino lleva en su metadato `escena` adónde va. «Avanzar» (`Caja/Avanzar`) abre el submenú `Avances` (un botón por salto: `AvanceCamara`, `AvanceTrasMago`, `AvanceSala`, `AvanceMirador`, `AvanceDescenso`, `AvanceEjercito`, `AvanceVado`, `AvanceMuro`, y `Volver`; `ui_cancel` también regresa). `_tic` (sonido al moverse). Al elegir: `_ir` (sonido y `Transicion.empezar`) y `_responder` (destellos y desvanecido).

### `pantalla_carga.gd` — `PantallaCarga` (CanvasLayer 100; la crea y borra `Transicion`)
Negro, «Cargando...» y barra; se queda todas las pulsaciones (por eso va como último hijo de la raíz).
- **Entrada:** `fundir()`, `mostrar_carga()`, `poner()`; para pruebas `progreso()`, `negro()`, `carga_visible()`.

### `barra_jefe.gd` — `BarraJefe` (Control; la crea `Interfaz`, `Interfaz.barra_jefe()`)
La barra de un jefe, genérica: `mostrar(nombre, maxima, marcas)`, `poner(vida)`, `ocultar(tras)`, `vincular(fuente, nombre, marcas)` (escucha `vida_cambiada` y `derrotado`).
Se dibuja con `_draw`; relleno de 0,8 s, rastro dorado, latido al cruzar una marca. `avanzar(delta)` es el paso que prueban las unitarias (`prueba_jefe`).
El texto del nombre sale de `textos.csv` (`t3_jefe`). **Mecánicas:** [jefe_mago_negro](../mecanicas/jefe_mago_negro.md).

`menu_inicio.gd`: los botones del submenú de «Avanzar» (`menu_avance_camara`, `menu_avance_sala`, `menu_avance_mirador`, `menu_volver`): su metadato `avance` se guarda en `EstadoJuego.avance` y `NivelTutorial.aplicar_avance()` lo aplica.
