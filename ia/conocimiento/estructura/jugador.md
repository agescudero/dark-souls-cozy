# Estructura: el jugador (`juego/scripts/personajes/`, parte del caballero)

> `Jugador` y los componentes que crea en `_ready()` para no pasar de ~600 líneas por tema. **Palabras clave:**
> jugador, caballero, protagonista, estado, componente, fijador, apariencia, carrera, voltereta, curarse, aturdido,
> funda, guion, interacción, pasos.

Escena: `juego/escenas/jugador.tscn`. Base: `Personaje` ([personajes](personajes.md)).

## Archivos

### `jugador.gd` — `Jugador` (extends `Personaje`; 1266 l.: **nunca leerlo entero**)
Movimiento, salto, voltereta, combo, guardia, parry, defensa perfecta, daño, muerte, reaparición, equipo, maná y bola
de fuego. Máquina de estados `Estado`: `LIBRE, RODAR, ATAQUE, BLOQUEO, HERIDO, MUERTO, BLOQUEADO, LANZAR, CAIDA,
GUION, ESTOCADA, CURAR, ATURDIDO, ATUENDO`. Los parámetros de diseño son `@export` agrupados (Movimiento, Salto, Voltereta,
Combate) al principio del archivo.
- **Señales:** `vida_cambiada`, `murio`, `mana_cambiado`, `equipo_cambiado`, `sin_mana`, `levantado`,
  `reaparecio(revivido)`, `curar_sin_esperanza`, `parry_fallido`, `proyectil_devuelto`, `golpe_recibido(resultado)`,
  `atuendo_cambiado(id)` (a mitad del cambio rápido de atuendo).
- **Secciones** (busca la línea `# --- <nombre>`):
  - «Entrada»: `_direccion_entrada()`, `_leer_botones()`.
  - «Estados»: `_estado_libre()` (guardia incluida), `_intentar_parry()`, `_cambiar()`, `_saltar()`, `_empezar_rodar()`,
    `_estado_rodar()`, `_empezar_ataque()`, `_estado_ataque()`, `_golpe_espada()`.
  - «Ataque en caída»: `puede_atacar_en_caida()`, `_empezar_caida()`, `_estado_caida()`, `_onda_caida()`;
    también `ruido_radio()`, `esta_vivo()`, `aturdir()`.
  - «Recibir golpes»: `recibir_golpe()`, `_resolver_golpe()`, `_bloquear()`, `_parry()`, `_defensa_perfecta()`,
    `_devolver_proyectil()`, `devolver_proyectil()`, `punto_anclaje()`.
  - «Fijar enemigo»: `ignorar_entrada()`, `_mirar_fijado()`, `_estado_bloqueo()`, `_estado_herido()`, `_morir()`.
  - «Física común»: `_aplicar_gravedad()`, `_tras_mover()`, `_aterrizar()`, `_reaparecer()`, `_dejar_monton()` (muerte-souls: la esperanza queda en un montón al empezar a morir; al reaparecer: 1 de esperanza, `ReinicioMundo`).
  - «Guion»: `tomar_control()`, `devolver_control()`, `con_control()`, `entrada_movimiento()`, `obtener_y_equipar()`.
  - «Equipo»: `vida_max()`, `equipar()`, `equipar_atuendo(id)`, `_aplicar_equipo()` (regla única de vida: `VidaPorEquipo`, con `dano_oculto`), `_aplicar_velocidad()`, `_recargar_mana()`; `puede_cambiar_atuendo()` (junto a `_puede_funda()`) y `_unhandled_input()` (la rueda cambia de fijado si hay uno).
  - «Bastón»: `_empezar_lanzar()`, `_estado_lanzar()`, `_soltar_bola()`. El primer disparo de la partida lleva el gesto `mirar_baston` (`_estado_gesto_fuego`, reglas en `PrimerFuego`: 22 fotogramas, el cristal del bastón se enciende en el 8 y sigue con `lanzar` desde su fotograma 6; `EstadoJuego.primer_fuego_visto`).
- `primer_fuego.gd` — `PrimerFuego` (RefCounted, reglas puras): `debe_hacerse(visto, mana)`, `toca_encender(f)`, `terminado(f)` y las constantes del clip. **Pruebas:** unitaria `prueba_jefe`, guion `t4_cristal_pila`.
- **Mecánicas:** casi todas; empieza por la ficha de la mecánica, no por este archivo.

## Componentes (RefCounted salvo que se diga; los crea `Jugador`)

### `fijador.gd` — `Fijador`
Fijar enemigo o cualquier blanco «fijable» (contrato: `punto_fijado()`, `se_puede_fijar()`, `alcance_fijado`, grupo `&"fijables"`; opcionales `altura_marca` y `marcar_fijado(bool)`): a quién, cambiar con el stick derecho (`fijar_izq`, `fijar_der`) o la rueda del ratón (`rueda()`), soltar al morir, borrarse o
alejarse, marca ▼.
- **Entrada:** `actualizar(puede_fijar)`, `a_tiro()` (recorre el grupo `fijables`), `mas_cercano()`, `siguiente(sentido)`, `rueda(sentido)`, `alcance_de(blanco)`, `radio_refijar()`; `objetivo` es un `Node3D` (el setter llama a `marcar_fijado` del anterior y del nuevo; un blanco borrado cuenta como nada). `Jugador.fijado` es ese mismo `Node3D`.
- **Pruebas:** guiones `combate`, `ajustes`, `fijar_cristal`. **Mecánicas:** [camara_y_fijado](../mecanicas/camara_y_fijado.md).

### `apariencia_jugador.gd` — `AparienciaJugador`
Solo lo visual: enseña u oculta piezas del equipo, armas a la espalda (nodos `funda_*`), sombra bajo los pies y
punto donde se clavan las flechas. El modelo llega fundido: cada malla dice su pieza de equipo en la meta
`categoria` (la tela, por el prefijo `mago_`); las armas guardadas siguen siendo nodos.
- **Entrada:** `aplicar(equipo)`, `poner_en_espalda(si)`, `en_espalda()`, `mallas(pieza)`, `mallas_espalda(pieza)`,
  `punto_anclaje(en_escudo)`, `encender_cristal(bool)` / `cristal_encendido()` (el cristal del bastón en el gesto del primer fuego: luz naranja y malla emisiva).
- **Mecánicas:** [equipo](../mecanicas/equipo.md), [armas_guardadas](../mecanicas/armas_guardadas.md).

### `pulsacion_esquivar.gd` — `PulsacionEsquivar` (pura)
El botón de esquivar: pulsación corta (< 0,25 s) = voltereta al soltar; mantenido = correr.
- **Entrada:** `actualizar(pulsado, delta)`, `descartar()`. **Pruebas:** unitaria `prueba_combate`.
- **Mecánicas:** [movimiento](../mecanicas/movimiento.md).

### `carrera.gd` — `Carrera`
Correr (botón mantenido, en el suelo, sin guardia) y estocada en carrera.
- **Entrada:** `vel_carrera()`, `pedida(dir)`, `actualizar()`, `parar()`; «# --- Estocada en carrera»:
  `puede_estocada()`, `empezar_estocada()`, `estado_estocada()`, `golpe_estocada()`.
- **Pruebas:** guion `carrera`. **Mecánicas:** [movimiento](../mecanicas/movimiento.md), [combate_ataque](../mecanicas/combate_ataque.md).

### `curacion.gd` — `Curacion` (pura) y `curarse.gd` — `Curarse`
`Curacion`: cuánto cura y cuándo se puede (`motivo()`, `vida_tras_curar()`) y cuándo enseñar «Cúrate con Y» (`debe_avisar()`). `Curarse`: el gesto `curar` y su corte.
- **Entrada:** `Curarse.intentar()`, `Curarse.estado_curar()`.
- **Pruebas:** unitaria `prueba_equipo_y_curas`; guion `curar`. **Mecánicas:** [curacion_y_esperanza](../mecanicas/curacion_y_esperanza.md).

### `aturdimiento.gd` — `Aturdimiento`
El caballero aturdido por el parry de un esqueleto: sin control, guardia baja, retroceso corto, pose congelada y estrellas.
- **Entrada:** `empezar(origen, segundos)`, `estado_aturdido()`, `actualizar()`, `aturdido()`.
- **Pruebas:** guion `contraparry`. **Mecánicas:** [defensa](../mecanicas/defensa.md).

### `devolver_proyectil.gd` — `DevolverProyectil`
Reúne candidatos (enemigos vivos y si se ven con un rayo) y aplica la regla pura `Devolucion`.
- **Entrada:** `direccion(desde, llegada)`. **Mecánicas:** [proyectiles](../mecanicas/proyectiles.md).

### `estado_funda.gd` — `EstadoFunda` (pura) y `funda.gd` — `Funda`
`EstadoFunda`: estados `FUERA`, `GUARDANDO`, `GUARDADAS`, `SACANDO` y sus reglas. `Funda`: la conecta con el botón
`guardar_armas`, el nivel (zona poblada, grupo `nivel`) y la apariencia.
- **Entrada:** `EstadoFunda.pedir()`, `avanzar()`, `permite_guardia()`, `marcha_libre()`, `al_cambiar_zona()`;
  `Funda.actualizar()`, `pedir()`, `cancelar()`, `aparecer(poblada)`, `zona_poblada()`, `guardadas()`.
- **Pruebas:** unitaria `prueba_equipo_y_curas`; guion `funda`. **Mecánicas:** [armas_guardadas](../mecanicas/armas_guardadas.md).

### `guion_jugador.gd` — `GuionJugador`
Lo que hace el caballero sin control (estado `GUION`): tenderse, levantarse y andar solo hasta un punto.
- **Entrada:** `tumbar()`, `esta_tendido()`, `levantarse(ritmo)`, `caminar_a(p)`, `en_destino()`, `actualizar()`.
- **Mecánicas:** [tutorial](../mecanicas/tutorial.md), [memorial](../mecanicas/memorial.md).

### `interaccion.gd` — `Interaccion`
Qué `Interactuable` tiene elegido (el más cercano delante) y activarlo. Quien decide cuándo se interactúa es `Interfaz`.
- **Entrada:** `actualizar(puede)`, `interactuar()`. **Señales:** `cambiado(elegido)`.
- **Mecánicas:** [objetos_y_oro](../mecanicas/objetos_y_oro.md).

### `pasos_jugador.gd` — `PasosJugador`
Sonido de pasos (con la señal `pisada` del `Animador`) y de aterrizajes; lo que se pisa lo dice el nivel (`suelo_en()`).
- **Entrada:** `actualizar()`, `aterrizar(t_aire)`, `suelo_en(p)`.
- **Pruebas:** unitaria `prueba_modelos`; guion `carrera`. **Mecánicas:** [sonido](../mecanicas/sonido.md).

### `cambio_atuendo.gd` — `CambioAtuendo`
El cambio rápido de atuendo (tarea `atuendo-rapido`): estado `ATUENDO` de 0,35 s (`DURACION`); a los 0,12 s (`T_INTERCAMBIO`) cambia el equipo
con una sola aplicación de efectos (`Jugador.equipar_atuendo()`), destello ámbar (`COLOR_DESTELLO`, nada blanco; antes, un brillo que sube
en las piezas viejas), sonido `atuendo_cambio` y la señal `atuendo_cambiado(id)`. Frena al caballero y vacía los búferes. Lo que toca (qué atuendo) lo
decide `RuletaAtuendos`; el permiso, `Jugador.puede_cambiar_atuendo()` (libre, en el suelo, con control, vivo): si no, la pulsación se ignora.
- **Entrada:** `intentar(sentido)` (+1 / −1; lo llama `Jugador._physics_process` con `atuendo_sig` / `atuendo_ant`), `estado_atuendo(delta, dir)`.
- `vista-arcana`: `intentar()` distingue «se ignora» (aire, atacando…: `puede_cambiar_atuendo_libre()`) de «se niega» (sobre suelo arcano: `sobre_suelo_arcano()` → `negar_arcano()`, chisporroteo turquesa y `arcano_niega`, enfriamiento `Jugador.ENFRIA_NIEGA` 0,4 s). `puede_cambiar_atuendo()` = libre y no sobre suelo arcano; `puede_cambiar_vestimenta()` lo usa el menú de equipo (`Interfaz._cambiar_pieza()`).
- **Pruebas:** guiones `atuendo_rapido` y `atuendo_rapido`. **Mecánicas:** [equipo](../mecanicas/equipo.md).
