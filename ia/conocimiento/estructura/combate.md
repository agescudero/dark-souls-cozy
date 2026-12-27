# Estructura: combate (`juego/scripts/combate/`)

> Lo que viaja entre quien golpea y quien recibe: el objeto `Golpe`, los proyectiles y las reglas puras de devolución
> y percepción. **Palabras clave:** golpe, golpeable, daño, proyectil, flecha, bola de fuego, devolver, percepción, ruido.

## Archivos

### `golpe.gd` — `Golpe` (RefCounted; datos puros, como un DTO)
Un golpe: origen, fuerza, daño y propiedades. Define el **contrato golpeable** (`recibir_golpe(golpe) -> StringName`)
y sus resultados: `ESQUIVADO`, `BLOQUEADO`, `PARRY`, `HERIDO`, `GUARDIA_ROTA`. Tipos de golpe (`tipo`): `TIPO_TAJO`, `TIPO_CAIDA`, `TIPO_BOLA` (la bola del bastón; rompe cristales), `TIPO_BOLA_DEVUELTA`, `TIPO_OTRO`.
- **Campos:** `dano`, `dano_bloqueado`, `fuerza`, `rompe_guardia`, `imbloqueable`, `cuerpo_a_cuerpo`, `rebotable`,
  `empuje_m`, `duracion_empuje`, `atacante`.
- **Entrada:** `Golpe.new(origen, fuerza, dano)`, `Golpe.golpeables_en(mundo, centro, radio_m, mascara)`.
- **Lo usan:** todo lo que golpea o recibe golpes (`Jugador`, `Enemigo` y subclases, `Aldeano`, `Destructible`,
  `BolaFuego`, `Flecha`, `Carrera`).
- **Mecánicas:** [combate_ataque](../mecanicas/combate_ataque.md), [defensa](../mecanicas/defensa.md).

### `bola_fuego.gd` — `BolaFuego` (Node3D)
Bola de fuego del bastón y del esqueleto mago. Vuela recta (o persigue con suavidad al fijado), comprueba cada paso
con un rayo y explota al chocar o al llegar a su alcance: 2 de daño en su radio, rompe vasijas y cajas, y hace ruido
para el sigilo. Si la del mago se para con parry o defensa perfecta, sale devuelta y pasa a ser del caballero.
- **Entrada:** `lanzar()` (del caballero; el blanco es cualquier fijable `Node3D`; el golpe de su explosión lleva `TIPO_BOLA`; avisa con `eco_explosion()` a los fijables que no alcanza a <= `ALCANCE_ECO` 6 m), `lanzar_hostil()` (del mago; antes, `dano_hostil` y `vel_hostil`), `doblar_en(paso, blanco)` (recta hasta «paso» y de ahí al blanco), `lanzar_guion()` / `estallar_guion()` (cinemáticas), señal `resuelta(resultado)`, `devolver(dir, altura)`, `_explotar()`,
  `_explotar_hostil()`.
- **Usa:** `Golpe`, `Percepcion`, `Medidas`, `Efectos` · **Lo usan:** `Jugador`, `EsqueletoMago`.
- **Pruebas:** guiones `equipo`, `arena`, `bloqueo_fuego`, `memoria`.
- **Mecánicas:** [proyectiles](../mecanicas/proyectiles.md).

### `flecha.gd` — `Flecha` (Node3D; escena `escenas/flecha.tscn`)
Flecha del arquero en parábola, con un rayo en cada paso de física. Herido: se clava en el torso 10 s. Bloqueada:
la mitad de las veces se clava en el escudo y si no cae partida. En el escenario, se clava donde dé.
- **Entrada:** `lanzar(inicio, vel, gravedad, tirador, inofensiva, permanente)` (inofensiva: solo choca con el escenario; permanente: no se desvanece ni la borra el memorial; ambas, para el presagio del tutorial), `_clavar()`, `_romper()`.
- **Lo usan:** `Arquero` (y, a través suyo, `DirectorDisparos`).
- **Pruebas:** guiones `arquero`, `t2_salvas`.
- **Mecánicas:** [proyectiles](../mecanicas/proyectiles.md).

### `devolucion.gd` — `Devolucion` (RefCounted; pura)
Adónde sale una bola devuelta: al fijado si es válido; si no, al enemigo válido más cercano (cono de ±60°, ≤ 15 m, a la
vista); si no, rebote a 45°. Quién se ve lo decide `DevolverProyectil` con un rayo y se lo pasa como dato.
- **Entrada:** `valido()`, `elegir()`, `rebote()`.
- **Lo usan:** `DevolverProyectil` (componente de `Jugador`).
- **Pruebas:** unitaria `prueba_combate`.
- **Mecánicas:** [proyectiles](../mecanicas/proyectiles.md), [defensa](../mecanicas/defensa.md).

### `recordatorio_devolucion.gd` — `RecordatorioDevolucion` (RefCounted; pura)
Cuenta bolas de mago paradas y recibidas para saber cuándo recordarle al caballero que se devuelven; devolver una pone
la cuenta a cero.
- **Entrada:** `anotar(resultado)`, `toca()`, `reiniciar()`.
- **Lo usa:** `TramoRuinasMagos`. **Pruebas:** unitaria `prueba_jefe`.
- **Mecánicas:** [proyectiles](../mecanicas/proyectiles.md), [tutorial](../mecanicas/tutorial.md).

### `percepcion.gd` — `Percepcion` (RefCounted; pura, sin estado)
Reglas del sigilo: qué ve y qué oye un enemigo, cuánto ruido hace el caballero y cuánto daña un golpe furtivo. El
ruido va en «personajes» (`Medidas`); `RUIDO_NADA` es silencio, no radio 0.
- **Entrada:** `en_cono()`, `oye()`, `ruido_jugador()`.
- **Lo usan:** `Vigilancia` y `Enemigo` (detección), `Jugador.ruido_radio()`, `BolaFuego` (ruido de la explosión).
- **Pruebas:** unitaria `prueba_combate`.
- **Mecánicas:** [sigilo](../mecanicas/sigilo.md).

### Cambios de la tarea mago-negro-jefe
- `Golpe`: `tipo` (`TIPO_TAJO`, `TIPO_CAIDA`, `TIPO_BOLA_DEVUELTA`, `TIPO_OTRO`) e `id_rafaga`; `Jugador` marca tajo, caída y parry.
- `BolaFuego`: `alcance`, `giro_persecucion`, `dano_hostil`, `vel_hostil` por bola; `persigue_a_origen` (la devuelta de un jefe sale recta hacia quien la
  lanzó, `devolver()`/`_tocar_jugador()`) y atraviesa a los enemigos hiriéndoles (`_herir_de_paso`, `DANO_DE_PASO` 2). La bola de un jefe rayo a rayo ve a los Fuego amigo (`t3-fases-vuelo`): la bola hostil estalla al rozar a un esqueleto (`_roza_a_un_esqueleto`) y su explosión (`_explotar_hostil`) le quita `DANO_AMIGO` 1; la devuelta va a `VEL` × `FACTOR_DEVUELTA` 1,5.
  enemigos por `Capas.ENEMIGOS` y vuela hacia el pecho del jefe (sube si está en el aire). **Mecánicas:** [jefe_mago_negro](../mecanicas/jefe_mago_negro.md).
