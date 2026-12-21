# Equipo — mecánica

> Qué lleva puesto el caballero y qué cambia: aspecto, vida, maná, velocidad y arma. **Palabras clave:** equipo,
> vestimenta, coraza, túnica, arma, espada, bastón, defensa, escudo, maná, velocidad, menú de equipo, obtenidas, atuendo, ruleta, cruceta, cambio rápido.

## Qué hace (para el jugador)
- Menú de equipo (Start; I o Tab en teclado) con tres ranuras: **vestimenta** (coraza o túnica, nunca vacía),
  **arma** (nada, espada o bastón) y **defensa** (nada o escudo).
- Espada y escudo solo con coraza; bastón solo con túnica. Al cambiar de vestimenta, lo incompatible se guarda solo.
- **Coraza:** +1 rombo (4). **Túnica:** 3 de maná, recupera 1 cada 3 s; el bastón gasta 1 por bola de fuego.
- Cada pieza frena según su modificador (coraza −20 %, escudo −10 %); en el aire el equipo no frena.
- El aspecto cambia mostrando u ocultando piezas del mismo `.glb`; cada vestimenta trae su capa.
- Solo se puede poner lo obtenido: la demo empieza con todo; el tutorial, solo con la coraza (la espada y el escudo
  se recogen en el campamento; la túnica y el bastón se obtienen inspeccionando el sombrero del mago negro, sin equiparlos: ver [jefe_mago_negro](jefe_mago_negro.md)).

- **Cambio rápido de atuendo** (todo el juego): los atuendos son datos (`Equipo.ATUENDOS`: **caballero** = coraza, espada y escudo; **hechicero** = túnica y bastón). Una ruleta invisible recoge los que tienen todas sus piezas obtenidas: cruceta → (o flecha →) al siguiente y ← al anterior (con dos, alternan; con uno o ninguno no pasa nada). Dura 0,35 s con un destello ámbar y el sonido `atuendo_cambio`; solo se puede libre, en el suelo y con control (en el aire, atacando, rodando, aturdido, herido, en cinemática, se ignora). Si lo puesto no es un atuendo (conjunto montado en el menú), el siguiente cambio pone uno entero. El menú de equipo sigue en Start.
- **Vida al cambiar de equipo** (menú y ruleta, misma regla): se conserva el daño recibido y la vida nunca baja de 1; el daño que ese mínimo se traga se recuerda (`Jugador.dano_oculto`) para que alternar no cure (1/4 → 1/3 → 1/4). El maná se conserva y solo se recupera con la túnica.

## Reglas y números
| Regla | Valor | Dónde |
|---|---|---|
| Velocidad real | `VELOCIDAD_BASE` (3,8) × (1 + suma de modificadores) | `Equipo.factor_velocidad()` |
| Coraza | +1 vida, −0,2 velocidad | catálogo de `Equipo` |
| Túnica | 3 de maná, sin penalización | catálogo de `Equipo` |
| Escudo | −0,1 velocidad | catálogo de `Equipo` |
| Recuperar 1 de maná | 3 s (solo con túnica) | `Jugador.t_mana` |
| Bola de fuego | 1 de maná | `Jugador._soltar_bola()` |
| Cambio de atuendo | 0,35 s; intercambio a los 0,12 s; destello (1,0, 0,72, 0,3, 0,6) | `CambioAtuendo.DURACION`, `T_INTERCAMBIO`, `COLOR_DESTELLO` |
| Vida al cambiar de equipo | `max(1, nuevo máx − daño)` con deuda `oculto` | `VidaPorEquipo.tras_cambio()` |

## Cómo está hecho
- **Equipo = datos:** `Equipo` (reglas puras) y `Pieza` (datos). Añadir una pieza: constante, entrada en
  `_crear_catalogo()` y su id en `OPCIONES`. Subclases solo si una pieza trae comportamiento propio.
- `Jugador.equipar()` y `Jugador.equipar_atuendo()` aplican vida (regla única), maná y velocidad (`_aplicar_equipo()`); la ruleta es `RuletaAtuendos` y el gesto `CambioAtuendo`; `AparienciaJugador.aplicar()` el aspecto; el menú, `Interfaz.abrir_equipo()`.
- Archivos: [equipo](../estructura/equipo.md), [jugador](../estructura/jugador.md), [interfaz](../estructura/interfaz.md).

## Pruebas
- Unitarias `prueba_equipo_y_curas`; guiones `equipo`, `foso`, `t3_sombrero` (se obtienen sin equipar y el menú los ofrece), `atuendo_rapido`.

## Relacionadas
- [proyectiles](proyectiles.md) (bola de fuego), [armas_guardadas](armas_guardadas.md), [movimiento](movimiento.md).

## Más detalle
- `docs/hechicero.md` (la túnica), `docs/caballero.md`.

## Historia
- Tarea `atuendo-rapido`: cambio rápido de atuendo con la cruceta y regla de vida única (el menú pasó de «cura si estaba llena y recorta» a «conserva el daño, mínimo 1»). La vista arcana (otra tarea) usará `atuendo_cambiado(id)` y `puede_cambiar_atuendo()`.
- Tarea `t3-cristal-pila`: en el tutorial, tras el sombrero sale el aviso `t4_atuendo` (fijo hasta el primer cambio con la cruceta; la pista de 30 s lo repite o da `t4_fijar`); el primer disparo con el bastón de la partida lleva el gesto `mirar_baston` (0,9 s; el cristal del bastón se enciende y la bola sale al acabar el clip; `EstadoJuego.primer_fuego_visto`).
- Tarea `vista-arcana`: sobre suelo arcano (puente y oratorio de la cámara de la llama) la cruceta no cambia de atuendo (chisporroteo turquesa y `arcano_niega`) y el menú de equipo no cambia la vestimenta; `Jugador.puede_cambiar_atuendo()` lo mira. Ver [vista_arcana](vista_arcana.md).
