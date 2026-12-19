# Proyectiles — mecánica

> Flechas del arquero y bolas de fuego (del bastón y del esqueleto mago), su explosión y su devolución con el escudo.
> **Palabras clave:** flecha, arquero, bola de fuego, bastón, mago, explosión, maná, proyectil, devolver, rebote, clavar.

## Qué hace (para el jugador)
- **Bola de fuego del bastón** (1 de maná): vuela recta o persigue con suavidad al fijado; explota al chocar o a los
  14 m. Quita 2 a cada enemigo en su radio (1 si la para un escudo, sin tambalearlo) y rompe vasijas y cajas de una vez.
- **Bola del esqueleto mago:** más lenta, se ve venir; quita 2 si acierta (también si estalla a los pies). El escudo la
  para de frente y rodar la esquiva. Parada con **parry o defensa perfecta, sale devuelta**: al fijado si está en el
  cono; si no, al enemigo más cercano en ±60° y ≤ 15 m a la vista; si no, rebota a 45°. Devuelta ya es del caballero
  (blanco dorada, 9 m/s, 2 de daño: mata a su mago).
- **Flecha del arquero:** parábola. Con adelanto, apunta a donde estará el caballero (`PlanDisparos`); rodando se esquiva y la flecha sigue hasta clavarse en el escenario. La del presagio del tutorial es inofensiva y no se desvanece. Si hiere, se queda clavada en el torso 10 s; bloqueada, la mitad de las veces se
  clava en el escudo y si no cae partida. Las flechas solo se bloquean (no hay parry).

## Reglas y números
| Regla | Valor | Dónde |
|---|---|---|
| Bola del bastón: velocidad, alcance, radio, daño | 9 m/s, 14 m, radio 2,5 (1,5 m), 2 (1 si escudo) | `BolaFuego.VEL`, `ALCANCE`, `RADIO`, `DANO`, `DANO_BLOQUEADA` |
| Bola del mago: velocidad, radio, daño | 6 m/s, radio 1 (0,75 m), 2 | `BolaFuego.VEL_HOSTIL`, `RADIO_HOSTIL`, `DANO_HOSTIL` |
| Devolución: cono, alcance, rebote | ±60°, 15 m, 45° | `Devolucion.ANGULO_CONO`, `ALCANCE_BUSQUEDA`, `ANGULO_REBOTE` |
| Mago: cadencia, salida | 3 s, fotograma 12 de `conjurar` | `EsqueletoMago.cadencia`, `F_SOLTAR` |
| Arquero: cadencia, velocidad, gravedad, alcance de tiro | 2 s, 13 m/s, 4, sin límite (0; A1–A3 26 m) | `Arquero.cadencia`, `vel_flecha`, `gravedad_flecha`, `alcance` |
| Flecha clavada | 10 s | `Flecha.DURACION_CLAVADA` |

## Cómo está hecho
- Ambos proyectiles comprueban cada paso de física con un **rayo** (no con un área) para no «saltarse» al objetivo.
- Devolución: `Jugador._resolver_golpe()` ve un `Golpe.rebotable` parado a tiempo → `PARRY`; quien lanzó pide la
  dirección a `Jugador.devolver_proyectil()` → `DevolverProyectil` → `Devolucion` (pura) → `BolaFuego.devolver()`.
- Archivos: [combate](../estructura/combate.md), [jugador](../estructura/jugador.md), [personajes](../estructura/personajes.md) (`Arquero`, `EsqueletoMago`).

## Pruebas
- Guiones `equipo`, `arena`, `arquero`, `bloqueo_fuego`, `memoria`, `t2_presagio`, `t2_salvas`; unitarias `prueba_devolucion`, `prueba_plan_disparos`.

## Relacionadas
- [defensa](defensa.md), [equipo](equipo.md) (maná), [sigilo](sigilo.md) (la explosión hace ruido), [enemigos](enemigos.md).
- [jefe_mago_negro](jefe_mago_negro.md): la bola del jefe (alcance, daño y velocidad propios) y su devolución, que persigue al jefe y atraviesa esqueletos.

## Historia
- Tarea `bloqueo-fuego`: devolver bolas.
- Tarea `t2-arqueros`: flecha inofensiva y permanente (presagio) y puntería con adelanto.
- Tarea `mago-negro-jefe`: bolas de jefe con alcance, daño y velocidad propios; la devuelta persigue al jefe y atraviesa a los esqueletos.
