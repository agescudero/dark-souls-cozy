# NPC — mecánica

> Personajes no hostiles: aldeanos, los que pasean por la sala del trono y el aliado del tutorial.
> **Palabras clave:** NPC, aldeano, reverencia, susto, huir, rey, reina, corrupción, capitán, sacerdote, curandero,
> hechicero oscuro, corte, pasear, deambular, aliado, neutral.

## Qué hace (para el jugador)
- **Aldeanos** (aldea; variantes con sombrero y con bufanda): pasean despacio alrededor de su sitio.
  - Con la **coraza**, si el caballero se acerca, hacen una reverencia con un «hum»; con la **túnica**, se asustan con
    un «uoooh». Una vez por encuentro.
  - Al primer golpe huyen, y los vecinos cercanos con ellos. Con 2 golpes mueren y el cuerpo se queda.
- **Sala del trono** (el «probador» de personajes): pasean sin hacer nada más el rey y la reina, antes y después de la
  corrupción, el capitán de la guardia y la corte (alto sacerdote, curandero y hechicero oscuro, que flota y lleva una
  llama violeta que ilumina). No reciben golpes ni se pueden fijar; el caballero choca con ellos.
- **Aliado** (tutorial): el caballero azul de la cinemática de las ruinas; un actor sin IA cuyo cuerpo acaba siendo el
  memorial.

## Reglas y números
| Regla | Valor | Dónde |
|---|---|---|
| Radio de reverencia / susto | 3 (1,75 m) | `Aldeano.RADIO_SALUDO` |
| Vecinos que huyen con él | ≤ 6 m del ataque | `Aldeano.RADIO_ALARMA` |
| Vida del aldeano | 2 | `Aldeano.vida_maxima` |
| Paseo / huida | 0,55 / 2,4 m/s, radio de paseo 1,3 m | `Aldeano.vel_paseo`, `vel_huida`, `radio_paseo` |
| Capa de colisión | `NEUTRALES` | `Capas` |

## Cómo está hecho
- `Aldeano` (estados `RUTINA, REVERENCIA, SUSTO, HUIDA, HERIDO, MUERTO`; contrato golpeable), `Deambulante`
  (`PARADO`, `CAMINANDO`, `CORRIENDO`; sin contrato golpeable), `Aliado` (lo mueve `SecuenciaRuinas`), `LuzLlama`.
- Todos usan el mismo muñeco y clips del caballero (la realeza y la corte, solo `reposo`, `caminar`, `correr`; los
  aldeanos añaden `reverencia` y `asustarse`). Caras: rostro estándar; pieles de madera.
- Archivos: [personajes](../estructura/personajes.md), [escenas](../estructura/escenas.md), [arte](../estructura/arte.md).

## Pruebas
- Guiones `aldea`, `trono`, `juguetes`.

## Relacionadas
- [armas_guardadas](armas_guardadas.md) (zonas pobladas), [niveles_demo](niveles_demo.md), [acabado_visual](acabado_visual.md).

## Más detalle
- `docs/aldeano.md`, `docs/realeza.md`, `docs/capitan.md`, `docs/sacerdote.md`, `docs/curandero.md`, `docs/hechicero_oscuro.md`.
