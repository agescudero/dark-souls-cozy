# Cristal drazgo y blancos fijables — mecánica

> Un cristal flotante que solo rompe el fuego del bastón y que hay que fijar para acertarlo si está alto. **Palabras clave:**
> cristal, drazgo, fijable, blanco, fijar cristal, bola, rebote, acero, sello, plinto, pila, hilo, puerta sellada, sala del sello, intensificar.

## Qué hace (para el jugador)
- **Se rompe solo con fuego:** la bola del bastón (por impacto o por explosión) lo rompe: fogonazo cobalto, pausa de golpe,
  esquirlas que se deshacen. La espada rebota (el caballero retrocede, chispas cobalto) y no le hace nada.
- **Fijarlo:** se fija como un enemigo (botón de fijar, cambio con la cruceta o el stick derecho), con la ▼ encima. Fijado, el
  cristal late cada 0,8 s, saca un aro cobalto de 0,9 m y su zumbido sube 3 dB. La bola fijada sale apuntando en 3D y le llega
  aunque esté a 3,6 m; sin fijar, la bola corre a 0,35 m del suelo.
- **El bajo** (centro a 1,3 m, sobre una pila) se rompe aunque no se fije: la explosión de la bola contra la pila lo alcanza.
  **El alto** (centro a 3,6 m, sobre un plinto de 1,3 m) solo se rompe fijándolo: sin fijar, la bola revienta contra el plinto
  (a más de 1,5 m del cristal) y el cristal solo parpadea.
- **Intensificar:** un cristal puede pasar a latir cada 1,0 s, con brillo ×1,6, zumbido +3 dB y su hilo más grueso (×1,5; en la sala del sello,
  cuando el otro cristal se rompe: ver `SalaSello` en [escenario_tramos](../estructura/escenario_tramos.md)).

- **El de la pila de la cámara de la llama (`t3-cristal-pila`):** resurge del suelo de la pila al vencer al mago negro (sube en 1,2 s; hasta entonces no se puede golpear ni fijar ni examinar) y se examina con `t4_examinar`; antes del sombrero lleva al caballero a mirarlo (ver [jefe_mago_negro](jefe_mago_negro.md)); al romperlo, la onda cobalto apaga los sellos. El estallido es suave: pausa de 0,1 s, sin temblor de cámara.
## Reglas y números
| Regla | Valor | Dónde |
|---|---|---|
| Alcance de fijado: cristal bajo / alto | 12 m / 14 m (enemigo 9 m, jefe 20 m) | `CristalDrazgo.alcance_fijado`, `Fijador.alcance_de()` |
| Latido normal / fijado / intensificado | 2,0 s / 0,8 s / 1,0 s (brillo ×1,6) | `periodo_pulso`, `PULSO_FIJADO`, `PULSO_INTENSO`, `BRILLO_INTENSO` |
| Zumbido: radio / subida al fijar | 10 m / +3 dB | `RADIO_ZUMBIDO`, `DB_FIJADO` |
| Choque | esfera de 0,6 m × escala, capa `Capas.CRISTALES` | `RADIO_CHOQUE` |
| Subida al resurgir / latido fuerte | 1,2 s / ×2 de brillo y +3 dB, 2 latidos | `CristalDrazgo.surgir`, `latir_fuerte` |
| Parpadeo por explosión cercana | explosión a ≤ 6 m que no lo alcanza | `BolaFuego.ALCANCE_ECO` |
| Zona vedada junto al plinto (muestra) | 0,9 m | `MuestraCristal.MARGEN_PLINTO` |

## Cómo está hecho
- **Contrato «fijable»** (como «golpeable»): `punto_fijado()`, `se_puede_fijar()`, `alcance_fijado` y el grupo `&"fijables"`.
  Opcionales: `altura_marca` (dónde va la ▼) y `marcar_fijado(bool)`. Lo cumplen `Enemigo` y `CristalDrazgo`; `Fijador` y
  `BolaFuego` trabajan con cualquier `Node3D` que lo cumpla.
- **Golpeable:** `recibir_golpe(golpe)` rompe con `Golpe.TIPO_BOLA` / `TIPO_BOLA_DEVUELTA` y devuelve `HERIDO`; con todo lo demás
  devuelve `BLOQUEADO` (así `Jugador` ya hace rebotar al caballero) y emite `golpeado_con_acero`.
- **Línea de tiro:** la bola nace a ~0,5 m por delante del caballero. Pegado al plinto (< ~0,9 m de su cara) nace dentro o
  choca con él y su explosión no llega al cristal; por eso el nivel debe dejar un anillo vedado (en la muestra, un muro
  invisible de capa `LIMITES`, que la bola atraviesa).
- Archivos: [escenario_objetos](../estructura/escenario_objetos.md) (`CristalDrazgo`, `MuestraCristal`),
  [jugador](../estructura/jugador.md) (`Fijador`), [combate](../estructura/combate.md) (`BolaFuego`, `Golpe`).

## Pruebas
- Guion `fijar_cristal` (más `zonas`, `combate` y `t3_fase2` para el fijado de enemigos).

## Relacionadas
- [camara_y_fijado](camara_y_fijado.md), [proyectiles](proyectiles.md), [combate_ataque](combate_ataque.md).

## Historia
- Tarea `t3-cristal-pila`: el cristal de la pila (surgir, examinar, acero, onda y sellos) y `CristalDrazgo.lista`, `surgir`, `latir_fuerte`.
- Tarea `t4-sala-sello`: los dos cristales altos CO y CE de la sala del sello con sus hilos y su mitad del sello (`SalaSello`): romper uno recoge su hilo, apaga su mitad, hace ceder la puerta 5 cm e intensifica al otro (`CristalDrazgo.intensificar()`); `fijado_alguna_vez` alimenta la pista de 60 s; un bordillo de piedra a 0,9 m de cada plinto (con un muro invisible fino en él) marca hasta dónde se llega: más cerca la bola fijada no pasa del plinto. Al estallar el cristal de la pila, la cámara se va a las llamas de la salida, las ve retirarse y vuelve al caballero.
- Tarea `fijar-blancos`: contrato «fijable», `CristalDrazgo` con modelo provisional y escena de muestra (F3 del tutorial 04).
  Los hilos, la puerta y el sello llegaron con `t4-sala-sello`; el modelo definitivo, con `t4-atmosfera`.
- Tarea `t4-atmosfera`: el modelo del kit (`cristal_drazgo`, 0,75 m) en la pila, CO y CE; luz cobalto de 4 m en la sala (`CristalDrazgo.alcance_luz`).
