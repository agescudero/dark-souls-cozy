# NPC — mecánica

> Personajes no hostiles: aldeanos, los que pasean por la sala del trono y el aliado del tutorial.
> **Palabras clave:** NPC, refugiado, niño, árbol hueco, ofrecer esperanza, aldeano, reverencia, susto, huir, rey, reina, corrupción, capitán, sacerdote, curandero,
> hechicero oscuro, corte, pasear, deambular, aliado, neutral, rume, raza, anciano, artesano, orejas, barba, trenzas, gesto.

## Qué hace (para el jugador)
- **Aldeanos** (aldea; 12 tipos, 21 vecinos): cada uno con su oficio y sus puestos, charlan por parejas, descansan y comen según fases «de pega»; reaccionan al caballero según lo que lleve puesto (`docs/aldeano.md`).
  - Con la **coraza**, si el caballero se acerca, hacen una reverencia con un «hum»; con la **túnica**, se asustan con
    un «uoooh». Una vez por encuentro.
  - Al primer golpe huyen, y los vecinos cercanos con ellos. Con 2 golpes mueren y el cuerpo se queda.
- **El refugiado** (tramo 5, beat ⑫; `t5-refugiado`): un niño dentro de un árbol hueco, tras la zarza que cierra el
  rincón ([zarzas_y_tablones](zarzas_y_tablones.md)). Tiembla (clip de miedo) y solloza. No se le puede herir ni fijar y
  los enemigos no le ven. «Ofrecer esperanza» cuesta 1: una llamita vuela hasta él, hace una reverencia, da las gracias y
  se va andando al norte hasta perderse de vista; queda a salvo en el acto y ni él ni su zarza vuelven. Sin esperanza:
  «toc», parpadea el contador y «Está demasiado asustado para moverse». Sin ayudarle, morir o descansar lo repone todo.
  Junto a él, Y ofrece en vez de curar.
- **Sala del trono** (el «probador» de personajes): pasean sin hacer nada más el rey y la reina, antes y después de la
  corrupción, el capitán de la guardia y la corte (alto sacerdote, curandero y hechicero oscuro, que flota y lleva una
  llama violeta que ilumina). No reciben golpes ni se pueden fijar; el caballero choca con ellos.
- **Rumes** (raza subterránea; viven en el poblado Rume, tarea `poblado-rume`): el **anciano** pasea con su cayado y, al pararse, a veces
  saluda, habla o hace magia (solo el gesto, sin efectos); la **mujer** y el **artesano** respiran sin moverse del sitio.
- **Aliado** (tutorial): el caballero azul de la cinemática de las ruinas; un actor sin IA cuyo cuerpo acaba siendo el
  memorial.

## Reglas y números
| Regla | Valor | Dónde |
|---|---|---|
| Radio de reverencia / susto | 3 (1,75 m) | `Aldeano.RADIO_SALUDO` |
| Vecinos que huyen con él | ≤ 6 m del ataque | `Aldeano.RADIO_ALARMA` |
| Vida del aldeano | 2 | `Aldeano.vida_maxima` |
| Paseo / huida | 0,55 / 2,4 m/s, radio de paseo 1,3 m | `Aldeano.vel_paseo`, `vel_huida`, `radio_paseo` |
| Paseo del anciano Rume | 0,5 / 1,6 m/s, radio 1,5 m, corre 1 de cada 10 tramos | `rume_anciano.tscn` (`Deambulante.vel_caminar`, `vel_correr`, `radio_paseo`, `prob_correr`) |
| Gesto al empezar una pausa | 50 % (solo si tiene `gestos`) | `Deambulante.prob_gesto`, `gestos` |
| Metros por ciclo de marcha | 1 / 2 (anciano Rume, 0,5 / 1,07) | `Deambulante.zancadas` → `Animador.zancadas` |
| Capa de colisión | `NEUTRALES` | `Capas` |
| Refugiado: coste / vuelo de la llamita / paso al irse | 1 / 0,9 s / 1,2 m/s | `Refugiado.COSTE`, `T_VUELO`, `VEL` |
| Refugiado: anda antes de poder desaparecer / sollozo | 4 m / 44 m desde la cámara | `Refugiado.MINIMO_ANDADO`, `ALCANCE_SOLLOZO` |
| Refugiado: puesto y ruta | (77, 42,6) → (75, 24) | `MapaDescenso.REFUGIADO`, `RUTA_REFUGIADO` |

## Cómo está hecho
- `Aldeano` (estados `RUTINA, REVERENCIA, SUSTO, HUIDA, HERIDO, MUERTO, IR_A_PUESTO, TRABAJANDO, CHARLANDO, SALUDANDO`; `PerfilAldeano`, `PlanRutina`, `Puesto`, `VidaAldea`; contrato golpeable), `Deambulante`
  (`PARADO`, `CAMINANDO`, `CORRIENDO`, `GESTO`; sin contrato golpeable), `Figurante` (quieto, `reposo` en bucle), `Aliado` (lo mueve `SecuenciaRuinas`), `LuzLlama`.
- Todos usan el mismo muñeco y clips del caballero (la realeza y la corte, solo `reposo`, `caminar`, `correr`; los
  aldeanos añaden `reverencia` y `asustarse`); los Rumes tienen otras proporciones y clips propios (`clips_rume.py`). Caras: rostro estándar; pieles de madera.
- `Refugiado` (no es un `Aldeano`: caso de guion) y `RefugioDescenso`, que lo pone y lo repone; el estado, en
  `EstadoJuego.refugiado_descenso`.
- Archivos: [personajes](../estructura/personajes.md), [escenas](../estructura/escenas.md), [arte](../estructura/arte.md).

## Pruebas
- Guiones `poblado`, `poblado_rume` (los Rumes), `equipo`, `t5_refugiado`. Unitaria `prueba_modelos`.

## Relacionadas
- [armas_guardadas](armas_guardadas.md) (zonas pobladas), [niveles_demo](niveles_demo.md), [acabado_visual](acabado_visual.md).

## Más detalle
- `docs/aldeano.md`, `docs/realeza.md`, `docs/capitan.md`, `docs/sacerdote.md`, `docs/curandero.md`, `docs/hechicero_oscuro.md`, `docs/rumes.md`.
