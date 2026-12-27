# Interfaz y controles — mecánica

> El mapa de botones, el HUD, los menús (inicio, pausa, equipo) y los textos en pantalla. **Palabras clave:** botón,
> cargando, barra de carga, pantalla de carga, transición, fundido, mando, teclado, ratón, Xbox, PlayStation, HUD, rombos, maná, menú, pausa, equipo, inicio, mensaje, aviso, panel,
> texto, traducción, icono de botón, chuleta, rótulo de zona, título de zona.

## Mapa de botones (fuente: cabecera de `Controles`)
| Acción | Mando (Xbox) | Teclado / ratón |
|---|---|---|
| Mover | stick izquierdo | W A S D (Ctrl: andar) |
| Saltar | A | Espacio |
| Esquivar (corta: voltereta; mantenida: correr) | B | Mayús |
| Atacar | X o RB | J o clic izquierdo |
| Defender | RT | K o clic derecho |
| Fijar enemigo | R3 | Q o clic central |
| Cambiar de atuendo | cruceta ← → | ← → |
| Cambiar de fijado | stick derecho a un lado | rueda del ratón (con un enemigo fijado) |
| Guardar / sacar armas | cruceta ↓ | ↓ |
| Zoom | stick derecho arriba / abajo | Re Pág / Av Pág o rueda (sin enemigo fijado) |
| Mirar (vista libre del mirador, «Contemplar») | stick izquierdo o derecho | W A S D |
| Salir de la vista libre | B | Retroceso o Mayús |
| Interactuar | Y (si hay algo delante) | E |
| Curarse | Y | F |
| Confirmar (paneles) | A | Espacio o Intro |
| Volver (cerrar menús) | B | Retroceso |
| Menú de equipo | Start | I o Tab |
| Pausa | Back / Select | Esc o P |
| Reiniciar | (desde la pausa) | R |

## Qué hace (para el jugador)
- **HUD:** rombos de vida (arriba a la izquierda), barra de maná con la túnica, esperanza (arriba a la derecha), oro
  (abajo a la derecha, solo cuando hay motivo) y una chuleta de controles abajo a la izquierda (oculta en el tutorial).
- **Menú de inicio:** elegir tutorial o demo (`-- --tutorial` / `-- --demo` se lo saltan).
- **Al moverse entre opciones** suena un «tic» (`menu_mover`): al cambiar el foco o pasar el ratón; no al abrir el menú ni el submenú.
- **Respuesta al elegir** (`menu-inicio`): suena `empezar_partida`, el botón destella en dorado, el resto se apaga y la pantalla funde a negro con «Cargando...» y una barra abajo a la derecha; el nivel entra fundiendo desde negro. «Reiniciar» (pausa o R) usa la misma pantalla, sin sonido. Durante la carga no cuenta ninguna pulsación.
- **Pausa:** continuar, reiniciar…; al cerrarla se ignoran los botones un instante para no atacar ni saltar sin querer.
- **Menú de equipo:** las tres ranuras ([equipo](equipo.md)); muestra también el oro.
- **Textos:** aviso abajo (no bloquea, p. ej. «{mover} Moverse»), mensaje narrativo arriba, aviso flotante sobre lo que
  se puede usar y panel modal que pausa y espera *confirmar*. Las marcas `{accion}` salen como iconos de botón. Marcas: mover, atacar, bloquear, interactuar, confirmar, saltar, rodar, volver, equipo, pausa, curar, **fijar** (R3 / Q; icono `r3.svg` generado por `generar_iconos.gd`) y **atuendo** (cruceta ← →, icono `cruceta_lr.svg`; en teclado ← →).
- **Cine:** barras negras y desaturado para cinemáticas.
- **Rótulo de zona:** al llegar a un sitio con nombre, el nombre en grande con un filete a cada lado, sin pausar ni quitar
  el control, con un golpe grave (`zona_nueva`). Espera a que no haya mensaje, panel, cinemática ni fundido; en pausa se
  oculta. Salen «Ruinas Drazgas» y «El Descenso de los Caídos», una vez por partida ([interfaz](../estructura/interfaz.md)).

## Reglas y números
| Regla | Valor | Dónde |
|---|---|---|
| Zona muerta de los sticks | 0,18 (cambiar de fijado y zoom: 0,5, un paso por golpe) | `Controles` |
| Iconos | familia Xbox forzada | `IconosEntrada` |
| Barras de cine | entran y salen en 0,4 s | `Cine` |
| Rótulo de zona: espera / entra / queda / sale | 0,35 / 0,8 / 2,4 / 1,0 s | `RotuloZona.T_*` |
| Parpadeo del botón / destellos | 0,6 s / 4 | `MenuInicio.T_PARPADEO`, `DESTELLOS` |
| Retardo / fundido a negro desde el menú | 0,4 s / 1,2 s | `Transicion.RETARDO_MENU`, `FUNDIDO_MENU` |
| Fundido de «Reiniciar» / de entrada | 0,4 s / 0,5 s | `Transicion.FUNDIDO_REINICIAR`, `FUNDIDO_ENTRADA` |
| «Cargando...», mínimo | 0,6 s | `Transicion.MINIMO_CARGANDO` |
| Barra | 320 × 8 px a 40 px de los bordes | `PantallaCarga.BARRA`, `MARGEN` |

## Cómo está hecho
- `Controles` registra las acciones por código (teclas por posición física: valen en teclado español).
- `Interfaz` escucha señales del jugador y de `EstadoJuego`; sus componentes: `Mensajes`, `ContadorEsperanza`,
  `ContadorOro`, `Cine`. Con Y, `Interfaz` decide entre interactuar y curarse.
- Textos en `juego/datos/textos.csv`; iconos generados por `utilidades/generar_iconos.gd`.
- Archivos: [nucleo](../estructura/nucleo.md) (`Controles`, `IconosEntrada`), [interfaz](../estructura/interfaz.md),
  [herramientas](../estructura/herramientas.md) (textos).

## Pruebas
- Unitarias `prueba_interfaz`, `prueba_carga`; guiones `ajustes`, `reinicio`, `equipo`, `atuendo_rapido`, `tutorial_carga`.

## Relacionadas
- [camara_y_fijado](camara_y_fijado.md), [curacion_y_esperanza](curacion_y_esperanza.md), [objetos_y_oro](objetos_y_oro.md).
- [jefe_mago_negro](jefe_mago_negro.md): la barra del jefe (`BarraJefe`) y el botón «Avanzar» del menú de inicio.

## Historia
- Tarea `curar-tutorial-esperanza-menus`: Start equipo, Back pausa, reiniciar fuera del mando.
- Tarea `menu-inicio`: respuesta al elegir en el menú y pantalla de carga con barra (también en «Reiniciar»).
- Tarea `contemplar-libre`: la vista libre del mirador usa el stick (izquierdo o derecho) / WASD para mirar y B para salir; pista `t4_contemplar_pista` abajo.
- Tarea `atuendo-rapido`: la cruceta y las flechas pasan a cambiar de atuendo; el fijado, solo con el stick derecho y la rueda (contextual); chuleta y marca `{atuendo}` al día.
- Tarea `t5-titulo-caido`: el rótulo de zona pasa de `Mensajes` a `RotuloZona` (filetes, espera y pausa).
- Tarea `t3-cristal-pila`: textos `t4_atuendo`, `t4_examinar`, `t4_cristal_examinar`, `t4_cristal_acero`, `t4_fijar` (avisos y mensajes del cristal de la pila) y `menu_avance_tras_mago` (punto «Tras el mago negro» del submenú Avanzar).
- Tarea `t5-greybox`: cuatro puntos más en «Avanzar» (`menu_avance_descenso`, `_ejercito`, `_vado`, `_muro`), con túnica y bastón.
