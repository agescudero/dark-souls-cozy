# Sigilo — mecánica

> Enemigos desprevenidos que se alertan por vista, oído o golpe, y el golpe furtivo de doble daño.
> **Palabras clave:** sigilo, desprevenido, alerta, «!», vista, cono, línea de visión, ruido, oído, furtivo,
> vistazos, vigía, cripta, calma, distraído, tabas, cuerno, ataque en caída.

## Qué hace (para el jugador)
- En la demo, los esqueletos empiezan **desprevenidos**: en su puesto, ojos casi apagados, sin perseguir ni atacar.
- Se alertan si:
  - **ven** al caballero: cono de ±60° y alcance; columnas y muros tapan;
  - **le oyen:** andar no suena; trotar, rodar y aterrizar, radio 8; correr (y la estocada), 12; la explosión de su
    bola de fuego, 8;
  - **les golpea.**
- Al alertarse uno: «!» y un chasquido, y su zona entera 0,3 s después.
- El primer golpe a un desprevenido hace **el doble** (golpe furtivo) y alerta siempre al grupo.
- Vuelven a la calma (y a su orientación) cuando el caballero sale de su zona.
- Conducta desprevenida por enemigo: **estático** o **vistazos** (alterna la mirada con un crujido de aviso antes del
  giro peligroso). Deambular, más adelante.
- **La cripta** (oeste de las ruinas, entrada por el pasillo inicio → ruinas) es el anexo de prueba: un esqueleto
  quieto de espaldas a la entrada y un vigía con vistazos.
- **Distraídos** (los que juegan a las tabas en el tramo 5): ven a 1,5 m y oyen a la mitad de distancia.
- **El ataque en caída sorprende** (en todo el juego): desde que alza la espada hasta que pega el tajo, los desprevenidos
  ni le ven ni le oyen; el aterrizaje se oye a partir de ahí. Saltar sin atacar sí se oye.
- En el tutorial solo usan el sigilo los dos de las tabas y el vigía del tramo 5 ([enemigos](enemigos.md)).

## Reglas y números
| Regla | Valor | Dónde |
|---|---|---|
| Cono de visión | ±60° | `Percepcion.SEMIANGULO`, `Enemigo.semiangulo_vista` |
| Por debajo de esta velocidad no hace ruido | 1,3 × andar | `Percepcion.UMBRAL_SIGILO` |
| Ruido de trotar, rodar, aterrizar | radio 8 (4,25 m) | `Percepcion.RUIDO_TROTE`, `RUIDO_RODAR`, `RUIDO_ATERRIZAJE` |
| Ruido de correr y estocada | radio 12 (6,25 m) | `Percepcion.RUIDO_CARRERA` |
| Ruido de la explosión de su bola | radio 8 | `Percepcion.RUIDO_EXPLOSION` |
| Golpe furtivo | × 2 | `Percepcion.MULT_FURTIVO` |
| Distraído: vista / oído | 1,5 m / × 0,5 | `Percepcion.DISTRAIDO_VISTA`, `DISTRAIDO_OIDO`; `Enemigo.distraido` |
| Caída: indetectable hasta | fotograma 14 del mandoble | `Jugador.indetectable()` |
| Retraso del resto de la zona | 0,3 s | `Vigilancia.RETRASO_GRUPO` |
| Ojos desprevenido | 25 % del brillo | `Vigilancia.BRILLO_DESPREVENIDO` |
| Vistazos: base, aviso, alterna | 4 s, 0,6 s, 2,5 s | `Enemigo.t_vistazo_*` |

## Cómo está hecho
- Reglas puras en `Percepcion` (ve, oye, ruido, daño furtivo) y `ConductaVistazos` (reloj del vigía); el componente
  `Vigilancia` de `Enemigo` las aplica (rayo para la línea de visión). `Jugador.ruido_radio()` dice cuánto ruido hace;
  `Enemigo.ruido_en()` avisa de un ruido puntual (la explosión).
- Por enemigo: `Enemigo.sigilo` (false = siempre alerta), `conducta`, `alcance_vista`, `mirada_alterna_grados`.
- El piloto quita el sigilo a los enemigos colocados a mano en guiones que no lo prueban.
- Archivos: [combate](../estructura/combate.md) (`Percepcion`), [personajes](../estructura/personajes.md) (`Vigilancia`,
  `ConductaVistazos`, `Enemigo`), [escenario_niveles](../estructura/escenario_niveles.md) (la cripta en `Nivel`).

## Pruebas
- Guiones `sigilo` y `t5_cornisa` (distraídos y caída); unitaria `prueba_combate`.

## Relacionadas
- [enemigos](enemigos.md), [movimiento](movimiento.md) (qué hace ruido), [combate_ataque](combate_ataque.md).

## Historia
- Tarea `sigilo`.
- Tarea `t5-tabas-vigia`: distraídos y la sorpresa del ataque en caída (Álvaro: en todo el juego).

## Más detalle
- `docs/esqueleto.md`, «Sigilo: desprevenidos y golpe furtivo».
