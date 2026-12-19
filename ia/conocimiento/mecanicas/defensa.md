# Defensa — mecánica

> Escudo en alto, bloqueo, parry con contraataque, defensa perfecta y el parry que hacen los esqueletos.
> **Palabras clave:** escudo, guardia, bloquear, parry, defensa perfecta, aturdido, contraparry, rompe guardia, machacar.

## Qué hace (para el jugador)
- **Guardia:** con escudo y en el suelo, mantener *defender* alza el escudo y se avanza a la mitad de velocidad.
  Al soltar, el escudo tarda en bajar y sigue cubriendo mientras baja. Sin escudo (o con las armas guardadas) no hay
  guardia: *defender* saca las armas.
- **Bloqueo:** un golpe que llega de frente con la guardia alzada se para: empujón corto, chispas y clip `bloquear`.
- **Parry:** con la guardia alzada y *defender* pulsado, *atacar* nunca ataca: abre una ventana de parry. Si en ella
  llega un espadazo de un enemigo, el caballero lo desvía y contraataca al instante (con el bastón, solo desvía y aturde).
  Si la ventana se agota sin golpe, un «tac» y un rato sin parry. Machacar el botón no sirve.
- **Defensa perfecta:** alzar el escudo, **desde abajo del todo**, justo antes del golpe: el enemigo rebota y queda
  aturdido; el caballero ni se mueve. Machacar *defender* solo bloquea.
- **Lo que no se para:** golpes por el flanco o la espalda e imbloqueables. Las flechas solo se bloquean.
  Las bolas de fuego paradas con parry o defensa perfecta salen devueltas ([proyectiles](proyectiles.md)).
- **Los esqueletos con escudo** se cubren de frente; al empezar a atacar, hacen parry a los espadazos de frente hasta
  su impacto (brilla el canto del escudo, sin sonido) y el caballero queda aturdido. Por la espalda les entra todo; la
  estocada en carrera les rompe la guardia y el ataque en caída es imbloqueable.

## Reglas y números
| Regla | Valor | Dónde |
|---|---|---|
| Velocidad con guardia | 50 % | `Jugador.factor_guardia` |
| Arco que cubre el escudo del caballero | ±80° | `Jugador.angulo_bloqueo` |
| Bajada del escudo al soltar (sigue cubriendo) | 0,25 s | `Jugador.bajada_guardia` |
| Ventana de parry | 0,3 s | `Jugador.ventana_parry` |
| Sin parry tras fallar o machacar | 0,75 s | `Jugador.enfriamiento_parry` |
| Ventana de defensa perfecta (desde que se alza) | 0,2 s | `Jugador.ventana_perfecta` |
| Contraataque del parry | golpe 4 del combo, 2 de daño, imbloqueable, traspié 1,1 m en 0,7 s | `Jugador._parry()` |
| Aturdimiento por defensa perfecta | 2 s, sin daño | `Jugador._defensa_perfecta()` → `Enemigo.aturdir()` |
| Arco que cubre el escudo del esqueleto | ±75° | `Esqueleto.angulo_escudo` |
| Caballero aturdido por el parry del esqueleto | 1 s | `Esqueleto.T_ATURDIDO_PARRY`, componente `Aturdimiento` |
| Esqueleto con la guardia rota | 1 s | `Esqueleto.T_GUARDIA_ROTA` |

## Cómo está hecho
- Todo pasa por el contrato golpeable: `Jugador.recibir_golpe()` → `_resolver_golpe()` decide, en este orden,
  esquivado → bola devuelta → parry → defensa perfecta → bloqueo → herido, y devuelve un resultado de `Golpe`.
- La guardia no es un estado: es un modificador de `_estado_libre()` (`guardia_alta`, `_t_bajada`). El estado
  `BLOQUEO` solo dura la reacción a un golpe parado (`_estado_bloqueo()`).
- El reloj de la defensa perfecta (`_t_desde_guardia`) solo arranca si *defender* se pulsa con el escudo abajo del todo.
- El parry del esqueleto está en `Esqueleto` (`parry_al_atacar`, señal `parry_hecho`); el aturdimiento del caballero,
  en el componente `Aturdimiento` (estado `ATURDIDO`).
- Archivos: [jugador](../estructura/jugador.md) (`Jugador`, `Aturdimiento`, `DevolverProyectil`),
  [personajes](../estructura/personajes.md) (`Enemigo.aturdir()`, `Esqueleto`), [combate](../estructura/combate.md) (`Golpe`).

## Pruebas
- Guion `combate`: parry, defensa perfecta y remate al aturdido.
- Guion `guardia_bajada`: el escudo baja despacio y machacar *defender* no da defensas perfectas.
- Guion `ajustes`: machacar el parry.
- Guion `contraparry`: parry del esqueleto al atacar, espalda, estocada y caída.
- Guiones `estrategia`, `acoso` y `arquero`: bloqueo de frente, espalda y flechas en el escudo.
- Guion `bloqueo_fuego` y unitaria `prueba_devolucion`: bolas devueltas.

## Relacionadas
- [combate_ataque](combate_ataque.md): el contraataque usa el golpe 4 del combo; `Golpe.rompe_guardia` e `imbloqueable`.
- [enemigos](enemigos.md): cuándo se cubren y atacan los esqueletos.
- [proyectiles](proyectiles.md): qué pasa con flechas y bolas paradas.
- [armas_guardadas](armas_guardadas.md): con las armas guardadas no hay guardia.
- [jefe_mago_negro](jefe_mago_negro.md): devolver las bolas del jefe (parry o defensa perfecta; las tres de una ráfaga seguidas).

## Historia
- Tarea `revisa-parry`: ventana de parry, enfriamiento y «tac» al fallar.
- Tarea `mejora-esqueletos`: parry de los esqueletos al atacar y estado `ATURDIDO` del caballero.
- Tarea `bloqueo-fuego`: devolver bolas de fuego con parry o defensa perfecta.
- Tarea `parry-esqueleto`: el escudo baja en 0,25 s, la defensa perfecta exige el escudo abajo del todo y el parry del
  esqueleto ya no suena.

## Más detalle
- `docs/esqueleto.md`, «Comportamiento en la demo».
- `docs/caballero.md`, «Aturdido».
