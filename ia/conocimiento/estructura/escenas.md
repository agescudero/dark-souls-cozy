# Estructura: escenas (`juego/escenas/`)

> Las `.tscn` del juego y los nodos que se nombran desde el código o las pruebas. **Palabras clave:** escena, tscn,
> nodo, instancia, demo, tutorial, menú de inicio, escena principal.

Escena principal (`project.godot`, `run/main_scene`): `menu_inicio.tscn`. Los niveles se construyen casi enteros por
código (`Nivel`, `NivelTutorial`); en la `.tscn` solo van los nodos que se colocan a mano.

## Niveles

### `demo.tscn` — la demo con todo lo hecho
Raíz `Demo`. Nodos: `Entorno` (WorldEnvironment), `Sol` y `Relleno` (luces), `Nivel` (`nivel.gd`), `PobladoAldea` (`poblado_aldea.gd`), `Aldeanos` (21 vecinos), `PobladoRume` (`poblado_rume.gd`), `PenumbraRume` (`penumbra_rume.gd`), `Destructibles`
(vasijas y cajas por zona: `Vasija1…`, `VasijaInicio1…`, `VasijaAldea1…`), `Reaparicion` (Marker3D: `Comienzo`,
`EntradaRuinas`, `AntesDelFoso`, `TrasElFoso`, `Cima`, `Aldea`, `AntesDeLaArena`, `SalaDelTrono`, `Cripta`, `PobladoRume`),
`Jugador`, `Esqueleto`, `Esqueleto2`, `Esqueleto3`, `Arquero`, `Cripta/Quieto`, `Cripta/Vigia`, `Aldeanos/…`,
`Arena/SinEscudo1…5`, `Arena/MagoIzq`, `Arena/MagoDer`, `Camara` (`camara_iso.gd`), `Interfaz` (`interfaz.gd`),
`Vineta/Sombra` (`vineta.gdshader`), `Realeza/Rey|Reina|ReyOscuro|ReinaOscura`, `Guardia/Capitan`,
`Corte/Sacerdote|Curandero|HechiceroOscuro`, `Rumes/Anciano|Mujer|Artesano`, `Tronos/TronoRey|TronoReina`, `EstatuaDiosa`.
- Los marcadores de `Reaparicion` son los puntos de salida que usan el piloto y los guiones.
- **Mecánicas:** [niveles_demo](../mecanicas/niveles_demo.md).

### `tutorial.tscn` — «El campamento caído»
Raíz `Tutorial`: `Entorno`, `Luna`, `Nivel` (`nivel_tutorial.gd`, que construye el resto), `Jugador`, `Camara`,
`Interfaz`, `Vineta/Sombra`. **Mecánicas:** [tutorial](../mecanicas/tutorial.md).

### `muestra_drazgo.tscn` — muestra del kit drazgo (`muestra_drazgo.gd`)
Raíz `MuestraDrazgo`: `Entorno`, `Luna`, `Jugador`, `Camara`; las piezas se ponen por código. Nada del juego lleva aquí. Abierta suelta (F6) no salta al menú: `Arranque.se_queda()`.

### `cristal_drazgo.tscn` y `muestra_cristal.tscn` — el cristal y su muestra
`cristal_drazgo.tscn`: un `StaticBody3D` con `cristal_drazgo.gd` (todo lo demás se construye por código). `muestra_cristal.tscn`: `Entorno`, `Luna`, `Jugador`, `Camara`, `Interfaz` y `muestra_cristal.gd`; abierta suelta (F6) no salta al menú.

### `menu_inicio.tscn` — menú de inicio (`menu_inicio.gd`)
Botones con metadato `escena` (tutorial o demo) y el submenú `Avances` (oculto), con un botón por salto.

## Personajes (una escena por personaje, instanciada en los niveles)
| Escena | Script | Modelo (`juego/arte/…`) |
|---|---|---|
| `jugador.tscn` | `jugador.gd` | `caballero/` |
| `esqueleto.tscn` | `esqueleto.gd` | `esqueleto/` |
| `esqueleto_sin_escudo.tscn` | `esqueleto.gd` (`con_escudo = false`) | `esqueleto_sin_escudo/` |
| `arquero.tscn` | `arquero.gd` | `arquero/` |
| `esqueleto_mago.tscn` | `esqueleto_mago.gd` | `esqueleto_mago/` |
| `aldeano_granjero.tscn`, `aldeano_lenador.tscn`, `aldeano_panadera.tscn`, `aldeano_herrero.tscn`, `aldeano_pescador.tscn`, `aldeano_pastora.tscn`, `aldeano_anciana.tscn`, `aldeano_nino.tscn`, `aldeano_nina.tscn`, `aldeano_mercader.tscn`, `aldeano_tabernera.tscn`, `aldeano_guardia.tscn` (cada una con su perfil de `datos/aldeanos/<tipo>.tres`) | `aldeano.gd` | `aldeano/` |
| `rey.tscn`, `reina.tscn`, `rey_oscuro.tscn`, `reina_oscura.tscn` | `deambulante.gd` | `realeza/` |
| `capitan.tscn` | `deambulante.gd` | `capitan/` |
| `sacerdote.tscn`, `curandero.tscn`, `hechicero_oscuro.tscn` | `deambulante.gd` (el hechicero, con `LuzLlama`) | `sacerdote/`, `curandero/`, `hechicero_oscuro/` |
| `rume_anciano.tscn` | `deambulante.gd` (con `gestos`) | `rume/` |
| `rume_mujer.tscn`, `rume_artesano.tscn` | `figurante.gd` | `rume/` |
| `aliado.tscn` | `aliado.gd` | `caballero/` |

## Objetos
- `flecha.tscn` (`flecha.gd`), `llama_esperanza.tscn` (`llama_esperanza.gd`).
- `estatua_elanda_musgo.tscn` (`EstatuaDiosa`) y `estatua_elanda_rota.tscn` (`EstatuaRota`): variantes de Elanda para
  el santuario, con su caja; ninguna escena del juego las instancia todavía.
- `estatua_diosa.tscn`: estatua de la diosa (`estatua_diosa.gd`, modelo `juego/arte/estatua_diosa/`) con una caja de
  colisión hasta arriba; se instancia en cualquier nivel.
- `trono_rey.tscn`, `trono_reina.tscn`: `StaticBody3D` con el modelo (`juego/arte/trono/`) y dos cajas de colisión, sin script.
- `node_3d.tscn`: escena vacía que nadie usa (sobrante; se puede borrar).
- `mago_negro.tscn`: el jefe (`MagoNegro`, capa de enemigos, cápsula, `alcance_fijado` 20, modelo `juego/arte/mago_negro/`). `muestra_mago_negro.tscn`: la muestra del jefe (`muestra_mago_negro.gd`, jugador e `Interfaz`).
