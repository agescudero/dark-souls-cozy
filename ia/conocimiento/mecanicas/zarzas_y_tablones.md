# Zarzas que arden y tablones que ceden — mecánica

> El zarzal del tramo 5 (beat ⑪): zarzas que solo arden con fuego y un hoyo secreto bajo tablas podridas.
> **Palabras clave:** zarza, zarzal, arder, quemar, tablones, tablas podridas, hoyo, secreto, rincón, llamita del hoyo.

## Qué hace (para el jugador)
- **Zarzas secas (tres):** solo les afecta el fuego (bola del bastón, devuelta o explosión de un mago). Arden 1,5 s,
  quitan 1 (una vez por quema, el escudo no lo para) a quien las toque y dejan un lecho de ceniza con tocones quemados, brasas (≈ 5 s) y un hilo de humo (≈ 6 s; la que el mundo deja ya quemada sale fría). La espada no les hace nada: en la
  que **cierra el paso** al rincón rebota; las otras dos se atraviesan andando y solo sueltan ramitas, sin frenar el brazo.
  Vuelven con el mundo (morir o descansar), salvo la que cierra el paso cuando el refugiado ya está a salvo
  (`Zarza.no_vuelve`, [npc](npc.md)).
- **Tablones:** se pisan como suelo, crujen y sueltan polvo; por un hueco se ve la luz de la llamita. Solo los rompe el
  **ataque en caída** (en llano el salto no llega: desde la roca de al lado). Se quedan rotos toda la partida.
- **Hoyo (1,4 m, sin daño):** tres vasijas (3, 2 y 3 monedas) y una llamita (valor 1), **una por partida**. Con las
  tablas enteras no se rompe ni se recoge nada. Se sale por una piedra. Monedas, llamitas o montón que estuvieran sobre
  las tablas caen al fondo.
- **Esqueletos:** se paran en el borde; un empujón los tira y se quedan abajo.
- **Dos dormidos** (bajo las dos zarzas que no cierran el paso): esqueletos sin escudo, vida 3, con sorteo de
  esperanza. Se alzan con el caballero a menos de 3 m (por el centro del camino no despiertan). Si su zarza arde **antes de que estén de pie**, asoman medio cuerpo, se desmoronan y queda un montoncito; ya
  en pie, el fuego solo les quita 1 si la tocan. Morir o descansar los devuelve a dormir.

## Reglas y números
| Regla | Valor | Dónde |
|---|---|---|
| Zarzas: centro, radio, cierra | (57,6, 44,6) 1,5 · (65,6, 40,8) 1,5 · (70,6, 43,6) 1,4 cierra | `MapaDescenso.ZARZAS` |
| Arder / daño | 1,5 s / 1 | `Zarza.t_ardiendo`, `dano` |
| Ceniza: radio, brasas, humo | radio × 0,85; 5 s; 4 s + 2 s | `MallasDescenso.ceniza()`, `Zarza.T_BRASAS`, `T_HUMO`, `T_HUMO_SUBE` |
| Dormidos: se alzan a | 3 m en planta | `ZarzalDescenso.distancia_alzar` |
| Asomar antes de desmoronarse | 0,6 s | `Enemigo.morir_asomando()` |
| Vasijas y llamita del hoyo | 3, 2, 3 monedas | `MapaDescenso.VASIJAS_HOYO`, `LLAMITA_HOYO` |
| Hueco por el que se ve la luz | (67,4, 48,5) | `MapaDescenso.HOYO_HUECO` |
| Crujido: enfriamiento | 0,6 s | `TablonesPodridos.ENFRIA_CRUJIDO` |
| Activar lo de abajo tras romperse | 0,6 s | `ZarzalDescenso.T_ACTIVAR` |

## Cómo está hecho
- `Zarza` y `TablonesPodridos` cumplen el contrato golpeable y miran `Golpe.tipo`; `ZarzalDescenso` los monta.
- La explosión hostil no pasa por `Golpe.tipo`: avisa al grupo `quemables` (`Zarza.alcanzada_por_fuego`).
- Dormidos: `ZarzalDescenso` los crea, escucha `Zarza.prendida` (`Enemigo.morir_asomando()`, luego `MontonHuesos`) y los
  reinicia él (`volver_a_dormir()`); lejos, los para `RitmoPersonajes`.
- `EstadoJuego.tablones_descenso`; la llamita se marca **al recogerla** (`llamita_fija_soltada` / `soltar_llamita_fija`).
- Archivos: [escenario_tramos](../estructura/escenario_tramos.md).

## Pruebas
- Guiones `t5_zarzas` y `t5_tablones`; unitarias `prueba_mapas_descenso` y `prueba_estado`.

## Relacionadas
- [combate_ataque](combate_ataque.md) (ataque en caída), [proyectiles](proyectiles.md), [objetos_y_oro](objetos_y_oro.md).

## Historia
- Tarea `t5-zarzal`: zarzas, tablones, hoyo y los dos dormidos.
- Tarea `pulir-descenso`: la ceniza deja de ser un disco; los dormidos ya no se delatan con la túnica.
