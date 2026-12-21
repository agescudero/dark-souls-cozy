# Armas guardadas — mecánica

> Guardar espada y escudo (o el bastón) a la espalda y sacarlos; se guardan solas en zonas pobladas.
> **Palabras clave:** funda, guardar, sacar, espalda, cruz baja, cruceta abajo, zona poblada, brazos sueltos, `*_libre`.

## Qué hace (para el jugador)
- Cruceta abajo (↓ en teclado) guarda las armas a la espalda en «cruz baja» y las saca. Solo en estado libre, en el
  suelo y con control. Se puede andar mientras (los clips `sacar` y `guardar` solo mueven los brazos).
- Con las armas guardadas: atacar o defender las **sacan sin atacar ni alzar la guardia**; fijar las saca y sí fija.
  En el aire no se saca nada. Durante la transición se ignoran las pulsaciones.
- Con las armas guardadas se anda con los brazos sueltos (clips `*_libre`, capa contenida).
- **Zona poblada** (NPC no hostiles; en la demo, la aldea, la sala del trono y el poblado Rume): al entrar se guardan solas; aparecer
  dentro (reaparecer, empezar el nivel) las guarda al instante.

## Reglas y números
| Regla | Valor | Dónde |
|---|---|---|
| Sacar | 8 fotogramas (cambio en el 4) | `EstadoFunda.DURACION_SACAR`, `CAMBIO_SACAR` |
| Guardar | 10 fotogramas (cambio en el 6) | `EstadoFunda.DURACION_GUARDAR`, `CAMBIO_GUARDAR` |

## Cómo está hecho
- `EstadoFunda` (pura): estados `FUERA`, `GUARDANDO`, `GUARDADAS`, `SACANDO`. `Funda` la conecta con el botón, el nivel
  (`zona_poblada_en()`, grupo `nivel`) y `AparienciaJugador` (copias `funda_*` del modelo).
- Las copias a la espalda salen de `arte/personajes/caballero/fundas.py`.
- Archivos: [jugador](../estructura/jugador.md), [escenario_niveles](../estructura/escenario_niveles.md) (`Nivel.zona_poblada_en()`).

## Pruebas
- Unitaria `prueba_equipo_y_curas` (tabla de estados); guion `funda`.

## Relacionadas
- [defensa](defensa.md) (sin guardia con las armas guardadas), [npc](npc.md), [memorial](memorial.md) (el ritual las guarda y, al acabar, las saca si iban en la mano).

## Historia
- Tarea `guardar-armas`.

## Más detalle
- `docs/caballero.md`, «Armas guardadas a la espalda».
