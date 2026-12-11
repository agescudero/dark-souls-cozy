# Estructura: equipo (`juego/scripts/equipo/`)

> Lo que lleva puesto el protagonista, como datos y reglas puras (sin motor). **Palabras clave:** equipo, pieza,
> catálogo, ranura, compatibilidad, velocidad, vida extra, maná, obtenidas.

## Archivos

### `equipo.gd` — `Equipo` (RefCounted; puro)
Una pieza por ranura (`VESTIMENTA`, `ARMA`, `DEFENSA`), el catálogo y las reglas: siempre hay vestimenta; espada y
escudo solo con coraza y bastón solo con túnica; al cambiar de vestimenta lo incompatible se guarda solo; solo se puede
poner lo obtenido. Los efectos (vida, maná, aspecto) los aplica `Jugador.equipar()`; el menú está en `Interfaz`.
- **Constantes:** `VELOCIDAD_BASE` (3,8 m/s), `PROPORCION_CAMINAR` (0,4), `MANA_INICIAL`, ids `CORAZA`, `TUNICA`,
  `ESPADA`, `BASTON`, `ESCUDO`, `NADA`, `OPCIONES` (orden del menú), `CATALOGO` (estático, excepción documentada).
- **Entrada:** `datos(id)`, `cambiar(ranura, pieza)`, `siguiente()`, `compatible()`, `factor_velocidad()`,
  `vida_extra()`, `mana_max()`, `arma_es_mele()`, `armado()`, `obtener()`, `empezar_sin_armas()`, `tiene()`.
- **Añadir una pieza:** su constante de id, una entrada en `_crear_catalogo()` y su id en `OPCIONES`.
- **Pruebas:** unitaria `prueba_equipo`; guiones `equipo` y `foso`.
- **Mecánicas:** [equipo](../mecanicas/equipo.md).

### `pieza.gd` — `Pieza` (Resource; datos)
Una pieza como datos: `id`, `nombre`, `descripcion`, `ranura`, `mod_velocidad`, `vida_extra`, `mana`, `requiere`,
`cuerpo_a_cuerpo`. Se crean por código en el catálogo (`Pieza.crear()`), no como `.tres`.
