# Combate: ataque — mecánica

> Cómo hace daño el caballero: combo de 5, ataque en caída, estocada en carrera y el contrato golpeable.
> **Palabras clave:** atacar, combo, tajo, estocada, golpe final, encadenar, caída, mandoble, onda, carrera, daño,
> empuje, rebote, golpe furtivo, golpeable, imbloqueable, rompe guardia.

## Qué hace (para el jugador)
- **Combo de 5** con la espada: cada golpe sirve suelto; pulsando entre el impacto y el fin de la ventana se encadena el
  siguiente. Con fijado apunta al fijado; si no, hacia donde se empuja el stick. Contra un escudo de frente, rebota.
- **Ataque en caída** (armas cuerpo a cuerpo): tras un salto propio y a ≥ 0,95 m del suelo, atacar en el aire alza la
  espada y al aterrizar asesta un mandoble vertical: 2 de daño, **imbloqueable**, con onda de radio 1.
- **Estocada en carrera** (solo espada, tras ≥ 0,3 s corriendo): 1 de daño, empuje de 1,5 m solo hacia delante y,
  contra un escudo alzado, **rompe la guardia** (aturde 1 s sin daño). No encadena ni se cancela antes del fotograma 16.
- **Bastón:** lanza bolas de fuego en vez de golpear ([proyectiles](proyectiles.md)).
- Un golpe a un enemigo desprevenido hace **el doble** ([sigilo](sigilo.md)). El ataque en caída **sorprende**: hasta que
  pega, los desprevenidos no le ven ni le oyen (4 de daño: mata a un esqueleto).

## Reglas y números
| Regla | Valor | Dónde |
|---|---|---|
| Combo: clip, preparación, impacto, fin de ventana, duración (fotogramas), avance (m), fuerza | ver tabla en `docs/caballero.md`, «Combo de 5 ataques» | `Jugador.COMBO` |
| Daño de cada golpe del combo | 1 (fuerza 1,0 · 1,0 · 1,0 · 1,4 · 2,0) | `Jugador.COMBO`, `_golpe_espada()` |
| Esfera de golpe de la espada | radio 0,6 m a 0,65 m por delante | `Jugador.RADIO_ESPADA`, `ALCANCE_ESPADA` |
| Ataque en caída | 2 de daño, onda radio 1, altura mínima 0,95 m | `Jugador.CAIDA_DANO`, `CAIDA_RADIO`, `ALTURA_PERSONAJE` |
| Estocada | impacto en f. 6, empuje 1,5 m en 0,5 s, cancelable desde f. 16 | `Carrera.ESTOCADA_*` |
| Romper la guardia | aturde 1 s sin daño | `Golpe.rompe_guardia`, `Esqueleto.T_GUARDIA_ROTA` |
| Golpe que rompe vasija y caja de una vez | fuerza ≥ 1,5 | `Golpe.ROMPE_DE_UNA`, `Destructible` |
| Golpe furtivo | × 2 | `Percepcion.MULT_FURTIVO` |

## Cómo está hecho
- **Contrato golpeable:** quien golpea crea un `Golpe` y llama a `recibir_golpe(golpe)` de lo que haya en la esfera
  (`Golpe.golpeables_en()`); recibe `ESQUIVADO`, `BLOQUEADO`, `PARRY`, `HERIDO` o `GUARDIA_ROTA` y reacciona (rebote,
  parada de impacto y sacudida con `Efectos`). Cada objetivo recibe un solo golpe por ataque.
- `Jugador._empezar_ataque()` / `_estado_ataque()` / `_golpear()` / `_aplicar_golpe()`; caída en la sección «Ataque en
  caída»; estocada en `Carrera`.
- Archivos: [jugador](../estructura/jugador.md), [combate](../estructura/combate.md) (`Golpe`).

## Pruebas
- Guiones `carrera` (combo contra vasijas), `combate` (rebote), `caida`, `carrera` (estocada), `contraparry`.

## Relacionadas
- [defensa](defensa.md): el contraataque del parry es el golpe 4 del combo; los esqueletos hacen parry al atacar.
- [enemigos](enemigos.md), [objetos_y_oro](objetos_y_oro.md): quién recibe los golpes.

## Historia
- Tarea `fijar-blancos`: el contrato golpeable también lo cumple el cristal drazgo ([cristal_drazgo](cristal_drazgo.md)): la espada, la estocada y la onda de la caída reciben `BLOQUEADO` (el caballero rebota) y no lo rompen.
- Tarea `t5-tabas-vigia`: la sorpresa del ataque en caída (`Jugador.indetectable()`).
- Tarea `mejora-esqueletos`: estocada y caída entran por la espalda; guion `contraparry`. Tarea `correr`: estocada en
  carrera. Tarea `sigilo`: golpe furtivo.

## Más detalle
- `docs/caballero.md`, «Combo de 5 ataques» (tabla de fotogramas).
