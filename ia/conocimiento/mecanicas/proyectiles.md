# Proyectiles — mecánica

> Flechas del arquero y bolas de fuego (del bastón y del esqueleto mago), su explosión y su devolución con el escudo.
> **Palabras clave:** flecha, arquero, bola de fuego, bastón, mago, explosión, maná, proyectil, devolver, rebote, clavar.

## Qué hace (para el jugador)
- **Bola de fuego del bastón** (1 de maná): vuela recta o persigue con suavidad al fijado; explota al chocar o a los
  14 m. Quita 2 a cada enemigo en su radio (1 si la para un escudo, sin tambalearlo), rompe vasijas y cajas de una vez y es lo único que rompe un cristal drazgo ([cristal_drazgo](cristal_drazgo.md)); si apunta a un fijado que no es enemigo, también le llega.
- **Bola del esqueleto mago:** más lenta, se ve venir; quita 2 si acierta (también si estalla a los pies). El escudo la
  para de frente y rodar la esquiva. Parada con **parry o defensa perfecta, sale devuelta**: al fijado si está en el
  cono; si no, al enemigo más cercano en ±60° y ≤ 15 m a la vista; si no, rebota a 45°. Devuelta ya es del caballero
  (blanco dorada, 20,25 m/s = 9 × 2,25 — la bola del bastón normal sigue a 9 m/s —, 2 de daño: mata a su mago).
- **Fuego amigo:** la bola hostil (de un mago o del jefe) estalla al rozar a un esqueleto y quita 2 a cada uno que pille la explosión; no hiere a quien la lanzó ni al jefe.
- **Flecha del arquero:** parábola. Con adelanto, apunta a donde estará el caballero (`PlanDisparos`); rodando se esquiva y la flecha sigue hasta clavarse en el escenario. La del presagio del tutorial es inofensiva y no se desvanece. Si hiere, se queda clavada en el torso 10 s; bloqueada, la mitad de las veces se
  clava en el escudo y si no cae partida. Las flechas solo se bloquean (no hay parry).

## Reglas y números
| Regla | Valor | Dónde |
|---|---|---|
| Bola del bastón: velocidad, alcance, radio, daño | 9 m/s, 14 m, radio 2,5 (1,5 m), 2 (1 si escudo) | `BolaFuego.VEL`, `ALCANCE`, `RADIO`, `DANO`, `DANO_BLOQUEADA` |
| Bola del mago: velocidad, radio, daño | 9 m/s, radio 1 (0,75 m), 2 | `BolaFuego.VEL_HOSTIL`, `RADIO_HOSTIL`, `DANO_HOSTIL` |
| Fuego amigo: daño a esqueletos | 2 | `BolaFuego.DANO_AMIGO` |
| Devolución: cono, alcance, rebote | ±60°, 15 m, 45° | `Devolucion.ANGULO_CONO`, `ALCANCE_BUSQUEDA`, `ANGULO_REBOTE` |
| Mago: cadencia, salida | 3 s, fotograma 12 de `conjurar` | `EsqueletoMago.cadencia`, `F_SOLTAR` |
| Arquero: cadencia, velocidad, gravedad, alcance de tiro | 2 s, 13 m/s, 4, sin límite (0; A1–A3 26 m) | `Arquero.cadencia`, `vel_flecha`, `gravedad_flecha`, `alcance` |
| Flecha clavada | 10 s | `Flecha.DURACION_CLAVADA` |

## Cómo está hecho
- Muro de escudos (`t5-muro-escudos`): una bola que daña a un escudo adelanta la salva de sus arqueros (`DirectorDisparos.adelantar_salva()`, una pendiente como mucho).
- Ambos proyectiles comprueban cada paso de física con un **rayo** (no con un área) para no «saltarse» al objetivo.
- Devolución: `Jugador._resolver_golpe()` ve un `Golpe.rebotable` parado a tiempo → `PARRY`; quien lanzó pide la
  dirección a `Jugador.devolver_proyectil()` → `DevolverProyectil` → `Devolucion` (pura) → `BolaFuego.devolver()`.
- Archivos: [combate](../estructura/combate.md), [jugador](../estructura/jugador.md), [personajes](../estructura/personajes.md) (`Arquero`, `EsqueletoMago`).

## Pruebas
- Guiones `equipo`, `arena`, `arquero`, `bloqueo_fuego`, `memoria`, `t2_salvas`, `t5_vado`; unitarias `prueba_combate`, `prueba_planes`.

## Relacionadas
- [defensa](defensa.md), [equipo](equipo.md) (maná), [sigilo](sigilo.md) (la explosión hace ruido), [enemigos](enemigos.md).
- [jefe_mago_negro](jefe_mago_negro.md): la bola del jefe (alcance, daño y velocidad propios) y su devolución, que sale recta hacia el jefe (no le persigue) y atraviesa esqueletos.

## Historia
- Tarea `bloqueo-fuego`: devolver bolas.
- Tarea `fijar-blancos`: `BolaFuego._objetivo` es un `Node3D` fijable (cristal o enemigo); su golpe lleva `Golpe.TIPO_BOLA`; los fijables cercanos que no alcanza (`eco_explosion`, ≤ 6 m) parpadean. `Devolucion` no cambia.
- Tarea `t2-arqueros`: flecha inofensiva y permanente (presagio) y puntería con adelanto.
- Tarea `mago-negro-jefe`: bolas de jefe con alcance, daño y velocidad propios; la devuelta persigue al jefe y atraviesa a los esqueletos.
- Tarea `t3-fases-vuelo` (ajuste tras jugarla): la devuelta ya NO persigue al jefe (sale recta hacia donde estaba); tras devolver una bola, el escudo se recobra en 0,12 s y baja en 0,07 s (`Jugador.recobro_devolucion`, `bajada_devolucion`) para poder devolver una ráfaga levantando y bajando el escudo.
- Tarea `t3-fases-vuelo`: las bolas del jefe en las fases 2–4 alimentan un `RecordatorioDevolucion` (4 paradas o 3 impactos sin devolver: aviso `t2_devolver_recordatorio`); la bola devuelta le llega aunque eche a volar (probado con parry real en `t3_fase2` y `t3_fase3`).
- Tarea `t3-fases-vuelo` (2.º ajuste): la bola devuelta va un 50 % más rápida (`FACTOR_DEVUELTA`); **fuego amigo**: la bola hostil (de un mago esqueleto o del jefe) estalla al rozar a un esqueleto (`_roza_a_un_esqueleto`, porque son bajos y ella vuela alta) y le quita 2 (`DANO_AMIGO`; 1 en el 2.º ajuste) a cada esqueleto de su explosión; no hiere a quien la lanzó ni al jefe. Prueba: `t3_fase2`, `t3_fase4` y `bloqueo_fuego`.
- Tarea `t3-fases-vuelo` (3.er ajuste): la bola hostil va un 50 % más rápida (`VEL_HOSTIL` 9; el jefe, 9 en fases 1–2 y 10,5 en 3–4), la devuelta otro 50 % sobre la anterior (`FACTOR_DEVUELTA` 2,25 → 20,25 m/s) y el fuego amigo quita 2 (`DANO_AMIGO`).
