# El mago negro, jefe — mecánica

> El primer jefe: vuela, lanza bolas que se devuelven, se aturda y cae. Vive suelto en una escena de muestra
> (`muestra_mago_negro.tscn`) y, desde `t3-ritual-fase1` y `t3-fases-vuelo`, en la cámara de la llama del tramo 3 (ritual y las cuatro fases).
> **Palabras clave:** jefe, mago negro, fases, barra de jefe, vuelo, ráfaga, aturdir, derrota, sombrero, avanzar.

## Qué hace (para el jugador)
- **Barra del jefe** abajo al centro («El mago negro»): 40 de vida, marcas en 30, 20 y 10, latido al cruzarlas, rastro
  dorado al bajar; al vaciarse se oculta 1 s después.
- **Herido flotando:** un golpe que no aturde ni mata, con el mago en vuelo, reproduce `recibir_dano` (18 fotogramas) y sigue volando; los golpes durante el clip no lo reinician.
- **Fase 1** (40–31): a ras de suelo, una bola cada 8 s (la primera a los 4 s). Un tajo le **aturde 3 s**: le entra todo
  hasta **5 golpes**; el quinto le despide 3 m y corta el aturdimiento. Al recuperarse es invulnerable y **se retira en
  1,2 s** al puesto (B1, B2, B3) más alejado del caballero.
- **Fase 2** (30–21): vuela a 2,2 m de esquina en esquina (en orden), apunta 0,5 s y lanza una bola por esquina; se salta
  la esquina si el caballero está a menos de 4 m. **Fase 3** (20–11): esquina al azar, **ráfaga de 3** bolas a 10,5 m/s cada
  0,65 s; los braseros se vuelven violetas. **Fase 4** (10–1): igual, más lento (vuelo 1,3 / 1,7 s, quieto 2,0 s).
- **Cambio de fase:** a 30, 20 y 10 (el daño que sobra se pierde): 2,5 s invulnerable (los golpes rebotan con chispas), vuela
  al centro y hace `conjuro_grande`.
- **Devolver:** su bola (1 de daño; 9 m/s en fases 1–2, 10,5 m/s en 3–4; 24 m de alcance) se devuelve con parry o defensa
  perfecta. La devuelta sale **recta hacia donde está el mago en ese instante, sin perseguirle** (20,25 m/s, un 50 % más que los 13,5 de antes): si ya vuela a otra esquina, falla, así que hay que estar cerca de él y devolverla a tiempo. **Atraviesa a los esqueletos hiriéndoles
  2** y sigue. Daño al jefe: tajo 1, ataque en caída 2, devuelta 2 (1 la 2.ª y 3.ª de la misma ráfaga); un golpe de otra clase
  hasta 2. Las tres de una ráfaga se pueden devolver seguidas.
- **Se le fija a 20 m** (al resto de enemigos, a 9 m). Un aro naranja en el suelo marca dónde está mientras vuela.
- **Derrota:** clip de 84 fotogramas (rayo + explosión en 6, 14, 22 y 32; última explosión en 54; el sombrero toca el suelo en
  66) y en el 84 el cuerpo se cambia por `sombrero_caido_v1.glb`, que se inspecciona (ver «Derrota» más abajo).
- **Muestra (F6):** sala de 16 × 16 m con 4 braseros, zoom «lejos» forzado, sin cámara del templo ni esqueletos. La variable
  `ciclo` (FASE_1…FASE_4) fija el ciclo que repite; la barra y los cambios de fase siguen la vida real.
- **Menú «Avanzar»:** abre el tutorial ya arriba de la escalinata del tramo 3 (ante la cámara de la llama), con espada y escudo,
  5 de esperanza y ese punto como sitio de reaparición. Otro punto, «Tras el mago negro»: dentro de la cámara con el jefe vencido, el sombrero sin inspeccionar y el cristal ya surgido. Los demás puntos se añaden a `NivelTutorial.AVANCES`.

## El ritual y la fase 1 en la cámara de la llama (`t3-ritual-fase1`)
- **Corro:** al entrar, nueve esqueletos (L1–L3 de a pie, L4–L5 escoltas, L6–L9 magos esqueleto: sin arqueros, porque a esa distancia no se ve venir la flecha) rodean al mago, de espaldas y quietos, mientras la pila arde; el sello de salida arde desde el principio. No reaccionan hasta cruzar el umbral (z = 25).
- **Cinemática (6,6 s, solo la primera vez):** el mago apaga la pila con un hilo hasta su farolillo, se gira, se eleva y los nueve giran la cabeza; se llena la barra y arde el sello de entrada (no se puede salir). Las veces siguientes, entrada corta de 1 s con control.
- **Fase 1:** L1–L3 acosan, L4–L5 escoltan al mago (pelean si el caballero está a menos de 4,5 m de él), L6–L9 tiran por turnos desde sus puestos. Un solo fuego a la vez: la bola del jefe espera (máx. 3 s) a que no haya tirador tirando ni proyectiles en el aire. Primeros tiros de los tiradores a los 7 s.
- **Resurrección:** cada caído deja un anillo de cuenta; cada uno **sortea su propia duración** al caer (6–14 s, `LacayosMago.t_en_pie_min`/`max`): al 60 % salen sus huesos, 1,5 s antes del final un rayo violeta fino del bastón y al cumplirse se alza con la vida llena. Dos caídas no acaban a menos de 1 s una de otra si cabe (sortea esperanza otra vez). **Herir al mago pone todas las cuentas a 0**: rompe los hilos y hunde al que se estaba alzando. Tras 3 resurrecciones o 25 s sin herirle sale el aviso «ve a por él».
- **Cambio de fase** (a 30, 20 y 10; `FasesVueloMago.cambiar`): 2,5 s con el jefe invulnerable y sin fuego (los golpes rebotan); vuela al centro, `conjuro_grande` y, al soltarlo: → **fase 2**, los esqueletos en pie se desmoronan (sin esperanza) y él sube a 2,2 m; → **fase 3**, la cámara tiembla y los cuatro braseros pasan a violeta; → **fase 4**, los nueve se alzan a la vez en el corro del ritual (L4 y L5 ya no escoltan: acosan).

## Las fases 2–4 en la cámara de la llama (`t3-fases-vuelo`)
- **Esquinas** = los cuatro braseros P1 (14, 12), P2 (26, 12), P3 (26, 24), P4 (14, 24) a 2,2 m. **Fase 2:** en orden (la primera, la más alejada del caballero), vuelo 1,7 s, bola a 6 m/s y quieto 1,4 s (ciclo 3,6 s). **Fase 3:** al azar sin repetir (con diagonales), vuelo 1,1 s (1,5 en diagonal), ráfaga de tres a 7 m/s cada 0,65 s, quieto 1,0 s (≈ 4 s). **Fase 4:** igual con vuelo 1,3 / 1,7 s y 2,0 s de hueco.
- **Se salta** la esquina que tenga al caballero a menos de 4 m. **Aviso:** el brasero de destino llamea 0,5 s antes de que llegue; además, el aro naranja bajo el jefe.
- **Fase 4, un solo fuego a la vez:** los cuatro magos (L6–L9) tiran **solo en el hueco** (desde que la última bola del jefe se ha resuelto hasta que echa a volar); el jefe espera a que nadie esté preparando un tiro antes de cada ráfaga (máx. 3 s). L1–L5 pelean siempre. Las resurrecciones vuelven (duraciones ×1,6 en esta fase: 9,6–22,4 s; 6–14 s en la fase 1; `factor_f4`) y herir al jefe pone las cuentas a 0.
- **Recordatorio de devolver** (fases 2–4): con 4 bolas paradas sin devolver o 3 impactos, sale el aviso `t2_devolver_recordatorio` 4 s; devolver una lo reinicia. No hay aviso «ve a por él» fuera de la fase 1.
- **Cámara de duelo** (desde que empieza la fase 1 hasta la derrota): encuadre ×1,35 y foco 35 % caballero + 45 % jefe + 20 % centro de la sala; sustituye al peso del fijado ([camara_y_fijado](camara_y_fijado.md)). Medido con la cámara real: el jefe (a 2,2 m, con sombrero) y el caballero salen siempre en pantalla, con el 10 % de abajo libre para la barra.
<<<<<<< HEAD
- **Derrota** (vida 0, `t3-derrota-sombrero`): cámara lenta 0,3× durante 0,6 s reales; la cámara deja el duelo, **sigue al mago en vivo** (cuerpo en el centro) con zoom cercano hasta el sombrero, y el encogimiento dentro del sombrero (fotogramas 40–54) va en cámara lenta 0,3× (≈ 1,95 s reales); clip de 84 fotogramas hasta el punto de caída (2 m hacia el centro desde la esquina más cercana); todos los esqueletos se desmoronan a la vez sin soltar esperanza; el caballero no puede ser herido hasta el fotograma 84. **Fotograma 54:** el farolillo se rompe: dos llamitas (valor 1) vuelan al caballero (1,8 s, +2 de esperanza; la derrota no sortea) y la tercera vuelve a la pila y la enciende. **66:** golpe del sombrero. **84:** el sombrero queda con aviso «Inspeccionar» y `BrilloUsable`, los braseros vuelven a naranja, 1 s después la cámara vuelve suave al caballero en zoom normal (libre) y la barra ya se ha ido. Los sellos siguen ardiendo.
- **El sombrero (⑨ y ⑩):** inspeccionarlo es obligatorio. Antes, el bloqueo suave de z = 10,9 (de x = 18 a 22) saca «Algo arde todavía bajo el sombrero.» (3 s, sin repetirse antes) y el caballero da solo 1,2 m hacia atrás. Y / E: guarda las armas, anda al puesto, `arrodillarse`, `hurgar`, `incorporarse` y panel «Has obtenido la túnica y el bastón de mago.»; al cerrarlo se **obtienen** (no se equipan) y los dos sellos se apagan en 1,2 s de las puntas al centro. «Continuará…» salta solo con el sello de salida apagado.
- **Recarga con el jefe vencido:** `mago_negro_vencido` y `sombrero_inspeccionado` (`EstadoJuego`): sin jefe ni esqueletos; sombrero en (20, 19,7) con aviso y salida ardiendo (entrada abierta) o, ya inspeccionado, sin brillo, sellos apagados y túnica y bastón concedidos otra vez. Morir tras vencer no reinicia la sala y abre la entrada.
=======
- **Derrota** (vida 0, `t3-derrota-sombrero`): cámara lenta 0,3× durante 0,6 s reales; la cámara deja el duelo, se centra en el mago y fuerza el zoom cercano; clip de 84 fotogramas hasta el punto de caída (2 m hacia el centro desde la esquina más cercana); todos los esqueletos se desmoronan a la vez sin soltar esperanza; el caballero no puede ser herido hasta el fotograma 84. **Fotograma 54:** el farolillo se rompe: dos llamitas (valor 1) vuelan al caballero (1,8 s, +2 de esperanza; la derrota no sortea) y la tercera vuelve a la pila y, al llegar, **resurge el cristal drazgo** (sube en 1,2 s, ×1,25, centro a 1,3 m, interactuable y fijable a 12 m; la pila pasa a cobalto y zumba), no la llama blanca. **66:** golpe del sombrero. **84:** el sombrero queda con aviso «Inspeccionar» y `BrilloUsable`, los braseros vuelven a naranja, la cámara vuelve suave al caballero en zoom normal (libre) y la barra ya se ha ido. Los sellos siguen ardiendo.
- **El sombrero (⑨ y ⑩):** inspeccionarlo es obligatorio. Antes, los bloqueos suaves de z = 10,9 y z = 25,7 (de x = 18 a 22, al cruzar la línea hacia fuera) sacan «Algo arde todavía bajo el sombrero.» (3 s, sin repetirse antes) y el caballero da solo 1,2 m hacia atrás. Y / E: guarda las armas, anda al puesto, `arrodillarse`, `hurgar`, `incorporarse` y panel «Has obtenido la túnica y el bastón de mago.»; al cerrarlo se **obtienen** (no se equipan), sale el aviso `t4_atuendo` («{atuendo} Cambiar de atuendo», fijo hasta el primer cambio con la cruceta) y los sellos **siguen ardiendo**: se apagan al romper el cristal de la pila (ver «El cristal de la pila»). «Continuará…» salta solo con el sello de salida apagado.
- **El cristal de la pila (`t3-cristal-pila`):** antes del sombrero, examinarlo o golpearlo da `t3_bloqueo_salida`, gira al caballero hacia el sombrero (0,4 s) y la cámara va y vuelve (0,6 + 1,0 + 0,6 s, sin control, enfriamiento 6 s). Después del sombrero: examinarlo saca `t4_cristal_examinar`; la espada (también el golpe de caída) rebota y saca `t4_cristal_acero` (cada 4 s). Con sombrero hecho y cristal entero, los bloqueos dan un paso atrás sin texto y el cristal late fuerte (cada 5 s). Una bola del bastón lo rompe (fogonazo, pausa de 0,1 s, esquirlas; sin temblor): una onda cobalto corre a 8 m/s y apaga cada sello al tocarlo (1,2 s), primero el de salida (≈ 0,8 s) y luego el de entrada (≈ 1,2 s); la pila queda vacía y a oscuras. Pista: a los 30 s dentro de la cámara (parada fuera de ella y sobre un `ConjuntoArcano`), `t4_atuendo` o `t4_fijar` una sola vez.
- **Recarga con el jefe vencido:** `mago_negro_vencido`, `sombrero_inspeccionado` y `cristal_pila_roto` (`EstadoJuego`): sin jefe ni esqueletos; sombrero en (20, 19,7) con aviso o, ya inspeccionado, sin brillo y con túnica y bastón concedidos otra vez; el cristal flota sobre la pila cobalto con la salida ardiendo (entrada abierta) hasta que se rompe; con `cristal_pila_roto`, sellos apagados y la pila vacía. Morir tras vencer no reinicia la sala y abre la entrada.
>>>>>>> main
- **Morir** en cualquier fase: la sala vuelve entera al corro (braseros naranja, duelo apagado, bolas a 9 m/s).
- **Morir:** al reaparecer, la sala vuelve entera al corro (jefe de espaldas con la vida llena, fase 1; `CombateMagoNegro.reiniciar_mundo()`, que se ignora con el jefe vencido); al volver a cruzar, entrada corta. El jefe y sus lacayos no se reinician con el reinicio general del mundo (`reinicio_memorial = false`).

## Reglas y números
| Regla | Valor | Dónde |
|---|---|---|
| Vida / por fase / tope por aturdimiento | 40 / 10 / 5 | `FasesJefe` |
| Daño: tajo, caída, devuelta (1.ª / siguientes de la ráfaga), otro | 1, 2, 2 / 1, ≤ 2 | `FasesJefe.golpear()` |
| Altura de vuelo; aturdido; retirada; cambio de fase | 2,2 m; 3 s; 1,2 s; 2,5 s | `MagoNegro`, `MuestraMagoNegro` |
| Vuelo: arco lateral 1,2 m, subida 0,4 m, suavizado «smootherstep» | — | `PlanVuelo` |
| Bola del jefe: daño, vel., alcance; devuelta | 1, 9–10,5 m/s, 24 m; 20,25 m/s, recta | `BolaFuego` (`dano_hostil`, `vel_hostil`, `alcance`, `persigue_a_origen`) |
| Ráfaga: bolas y separación | 3, 0,65 s | `MagoNegro.lanzar_rafaga()` |
| Alcance de fijado propio | 20 m (jefe); 0 = el del caballero (9 m) | `Enemigo.alcance_fijado`, `Fijador.alcance_de()` |

## Cómo está hecho
- Reglas puras: `FasesJefe` (vida, fases, tope) y `PlanVuelo` (curva y elección del clip). `MagoNegro` extiende `Enemigo` pero
  lleva su propio `_physics_process` (sin gravedad: vuela por `PlanVuelo`; mira siempre al caballero) y emite las señales que
  usa quien lo gobierna (`MuestraMagoNegro`: ciclos, cambio de fase, derrota). `BarraJefe` es genérica: `vincular(fuente, nombre, marcas)`.
- Los clips del modelo no tienen bucle: `MagoNegro` rebobina `flotar*` y `aturdido`. La bola sale de `mano_L`.
- El golpe trae `tipo` e `id_rafaga` (`Golpe.TIPO_*`) para que `FasesJefe` reparta el daño.
- Estructura: [personajes](../estructura/personajes.md), [combate](../estructura/combate.md), [interfaz](../estructura/interfaz.md),
  [escenario_objetos](../estructura/escenario_objetos.md), [escenas](../estructura/escenas.md).

## Pruebas
- Unitarias `prueba_cuentas_resurreccion`, `prueba_plan_escolta`, `prueba_plan_esquinas`; guiones `t3_ritual`, `t3_fase1`, `t3_resurreccion`, `t3_muerte_jefe`, `t3_fase2`, `t3_fase3`, `t3_fase4`, `t3_camara_duelo`. Final: `t3_derrota`, `t3_sombrero`, `t3_recarga`, `t4_cristal_pila` (y `prueba_estado_juego`).
- Unitarias `prueba_fases_jefe`, `prueba_barra_jefe`, `prueba_plan_vuelo`; guiones `muestra_mago_vuelo` (vuelo suave, clips, fijado a 20 m),
  `muestra_mago_devolver` (persecución, ráfaga seguida, atraviesa esqueletos), `muestra_mago_aturdir` (fase 1), `muestra_mago_fases`
  (cambios de fase, derrota, sombrero) y `tutorial_avance`.

- Tarea `t3-cristal-pila` (2026-12): los sellos ya no se apagan al mirar el sombrero sino al romper con magia el cristal que resurge en la pila; bloqueos de z = 10,9 y 25,7; pista de 30 s; punto «tras el mago» del menú Avanzar.
## Relacionadas
[proyectiles](proyectiles.md), [defensa](defensa.md), [enemigos](enemigos.md), [camara_y_fijado](camara_y_fijado.md),
[interfaz_y_controles](interfaz_y_controles.md). Diseño: `docs/mago_negro.md`, `docs/niveles/tutorial_03_prompt.md` §5, §7.

## Historia
- Tarea `mago-negro-jefe` (2026-12): el jefe suelto en la muestra, sin el combate completo del tramo 3. Tiempos de vuelo aprobados
  por Álvaro viendo el GIF. El encuadre no se toca: salirse de plano al alejarse es parte de la mecánica.
- Tarea `t3-ritual-fase1` (2026-12): ritual interrumpido y fase 1 en la cámara de la llama; tiempos de la cinemática y resurrección cortada aprobados por Álvaro viendo los GIF (hilo como rayo fino e inestable).
- Tarea `t3-fases-vuelo` (2026-12): cambios de fase, fases 2–4 en la sala, cámara de duelo, recordatorio de devolver y derrota mínima. El duelo salió con ×1,35 y 0,35 / 0,45 / 0,2 (no ×1,3 y 0,4 / 0,4 / 0,2) porque con la cámara real no cabían las esquinas opuestas. Falta (otra tarea): el final y el sombrero (`t3-derrota-sombrero`).
- Ajuste tras jugarla (`t3-fases-vuelo`): la devuelta va a 13,5 m/s (`BolaFuego.FACTOR_DEVUELTA` 1,5); L6 y L7 pasan de arqueros a magos esqueleto (`MapaCamara.LACAYOS`); **fuego amigo**: las bolas de los magos y del jefe quitan 2 (3.er ajuste; antes 1) a cualquier esqueleto al que rocen o alcance su explosión (menos a quien la lanza y al propio jefe), así que se puede colocar a los acosadores en su trayectoria. 3.er ajuste: bolas hostiles ×1,5 (9 y 10,5 m/s), devuelta 20,25 m/s, fuego amigo 2, resurrección de la fase 4 a 16 s.
- Tarea `arreglar-mago-negro` (2026-12): cada esqueleto caído sortea su duración de resurrección (6–14 s, ×1,6 en la fase 4) en vez de 10/16 s iguales para todos; herir al jefe reinicia los relojes pero conserva cada duración, así se alzan escalonados. El alzado de los nueve en el corro de la fase 4 sigue siendo simultáneo.
- Tarea `t3-derrota-sombrero` (2026-12): derrota completa (cámara lenta, zoom cercano y vuelta al caballero, farolillo con dos llamitas al caballero y una a la pila), sombrero inspeccionable (túnica y bastón obtenidos, no equipados), sellos que se apagan al cerrar el panel, bloqueo suave, indicadores `mago_negro_vencido` y `sombrero_inspeccionado` y recarga coherente. El «empujón» del bloqueo es un paso atrás guionizado: un empuje físico se suma a la marcha y no devolvía a quien mantenía el stick al norte. La entrada se abre al morir tras vencer, o no se podría volver al sombrero.
<<<<<<< HEAD
- Tarea `muerte-mago-negro` (2026-12): en la derrota la cámara sigue al mago en vivo (antes enfocaba un punto del suelo y el mago, a 2,2 m, quedaba medio fuera de plano), el encogimiento del sombrero (40–54) va en cámara lenta y la vuelta al caballero espera 1 s sobre el sombrero. La explosión del 54 se dejó como estaba.
=======
- Tarea `t3-cristal-pila` (2026-12): los sellos ya no se apagan al mirar el sombrero sino al romper con magia el cristal que resurge en la pila; bloqueos de z = 10,9 y 25,7; pista de 30 s; punto «tras el mago» del menú Avanzar.
>>>>>>> main
