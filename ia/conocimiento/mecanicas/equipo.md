# Equipo — mecánica

> Qué lleva puesto el caballero y qué cambia: aspecto, vida, maná, velocidad y arma. **Palabras clave:** equipo,
> vestimenta, coraza, túnica, arma, espada, bastón, defensa, escudo, maná, velocidad, menú de equipo, obtenidas.

## Qué hace (para el jugador)
- Menú de equipo (Start; I o Tab en teclado) con tres ranuras: **vestimenta** (coraza o túnica, nunca vacía),
  **arma** (nada, espada o bastón) y **defensa** (nada o escudo).
- Espada y escudo solo con coraza; bastón solo con túnica. Al cambiar de vestimenta, lo incompatible se guarda solo.
- **Coraza:** +1 rombo (4). **Túnica:** 3 de maná, recupera 1 cada 3 s; el bastón gasta 1 por bola de fuego.
- Cada pieza frena según su modificador (coraza −20 %, escudo −10 %); en el aire el equipo no frena.
- El aspecto cambia mostrando u ocultando piezas del mismo `.glb`; cada vestimenta trae su capa.
- Solo se puede poner lo obtenido: la demo empieza con todo; el tutorial, solo con la coraza (la espada y el escudo
  se recogen en el campamento; la túnica y el bastón se obtienen inspeccionando el sombrero del mago negro, sin equiparlos: ver [jefe_mago_negro](jefe_mago_negro.md)).

## Reglas y números
| Regla | Valor | Dónde |
|---|---|---|
| Velocidad real | `VELOCIDAD_BASE` (3,8) × (1 + suma de modificadores) | `Equipo.factor_velocidad()` |
| Coraza | +1 vida, −0,2 velocidad | catálogo de `Equipo` |
| Túnica | 3 de maná, sin penalización | catálogo de `Equipo` |
| Escudo | −0,1 velocidad | catálogo de `Equipo` |
| Recuperar 1 de maná | 3 s (solo con túnica) | `Jugador.t_mana` |
| Bola de fuego | 1 de maná | `Jugador._soltar_bola()` |

## Cómo está hecho
- **Equipo = datos:** `Equipo` (reglas puras) y `Pieza` (datos). Añadir una pieza: constante, entrada en
  `_crear_catalogo()` y su id en `OPCIONES`. Subclases solo si una pieza trae comportamiento propio.
- `Jugador.equipar()` aplica vida, maná y velocidad; `AparienciaJugador.aplicar()` el aspecto; el menú, `Interfaz.abrir_equipo()`.
- Archivos: [equipo](../estructura/equipo.md), [jugador](../estructura/jugador.md), [interfaz](../estructura/interfaz.md).

## Pruebas
- Unitaria `prueba_equipo`; guiones `equipo`, `foso`, `t3_sombrero` (se obtienen sin equipar y el menú los ofrece).

## Relacionadas
- [proyectiles](proyectiles.md) (bola de fuego), [armas_guardadas](armas_guardadas.md), [movimiento](movimiento.md).

## Más detalle
- `docs/hechicero.md` (la túnica), `docs/caballero.md`.
