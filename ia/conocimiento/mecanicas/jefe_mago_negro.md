# El mago negro, jefe — mecánica

> El primer jefe: vuela, lanza bolas que se devuelven, se aturda y cae. Vive suelto en una escena de muestra
> (`muestra_mago_negro.tscn`) y, desde `t3-ritual-fase1`, en la cámara de la llama del tramo 3 (ritual y fase 1).
> **Palabras clave:** jefe, mago negro, fases, barra de jefe, vuelo, ráfaga, aturdir, derrota, sombrero, avanzar.

## Qué hace (para el jugador)
- **Barra del jefe** abajo al centro («El mago negro»): 40 de vida, marcas en 30, 20 y 10, latido al cruzarlas, rastro
  dorado al bajar; al vaciarse se oculta 1 s después.
- **Fase 1** (40–31): a ras de suelo, una bola cada 8 s (la primera a los 4 s). Un tajo le **aturde 3 s**: le entra todo
  hasta **5 golpes**; el quinto le despide 3 m y corta el aturdimiento. Al recuperarse es invulnerable y **se retira en
  1,2 s** al puesto (B1, B2, B3) más alejado del caballero.
- **Fase 2** (30–21): vuela a 2,2 m de esquina en esquina (en orden), apunta 0,5 s y lanza una bola por esquina; se salta
  la esquina si el caballero está a menos de 4 m. **Fase 3** (20–11): esquina al azar, **ráfaga de 3** bolas a 7 m/s cada
  0,65 s; los braseros se vuelven violetas. **Fase 4** (10–1): igual, más lento (vuelo 1,3 / 1,7 s, quieto 2,0 s).
- **Cambio de fase:** a 30, 20 y 10 (el daño que sobra se pierde): 2,5 s invulnerable (los golpes rebotan con chispas), vuela
  al centro y hace `conjuro_grande`.
- **Devolver:** su bola (1 de daño; 6 m/s en fases 1–2, 7 m/s en 3–4; 24 m de alcance) se devuelve con parry o defensa
  perfecta. La devuelta **persigue siempre al mago** (9 m/s, giro 6) aunque se mueva, **atraviesa a los esqueletos hiriéndoles
  2** y sigue. Daño al jefe: tajo 1, ataque en caída 2, devuelta 2 (1 la 2.ª y 3.ª de la misma ráfaga); un golpe de otra clase
  hasta 2. Las tres de una ráfaga se pueden devolver seguidas.
- **Se le fija a 20 m** (al resto de enemigos, a 9 m). Un aro naranja en el suelo marca dónde está mientras vuela.
- **Derrota:** clip de 84 fotogramas (rayo + explosión en 6, 14, 22 y 32; última explosión en 54; el sombrero toca el suelo en
  66) y en el 84 el cuerpo se cambia por `sombrero_caido_v1.glb` (sin interacción).
- **Muestra (F6):** sala de 16 × 16 m con 4 braseros, zoom «lejos» forzado, sin cámara del templo ni esqueletos. La variable
  `ciclo` (FASE_1…FASE_4) fija el ciclo que repite; la barra y los cambios de fase siguen la vida real.
- **Menú «Avanzar»:** abre el tutorial ya arriba de la escalinata del tramo 3 (ante la cámara de la llama), con espada y escudo,
  5 de esperanza y ese punto como checkpoint (orden 7). Los demás puntos se añaden a `NivelTutorial.AVANCES`.

## El ritual y la fase 1 en la cámara de la llama (`t3-ritual-fase1`)
- **Corro:** al entrar, nueve esqueletos (L1–L3 de a pie, L4–L5 escoltas, L6–L7 arqueros, L8–L9 magos) rodean al mago, de espaldas y quietos, mientras la pila arde; el sello de salida arde desde el principio. No reaccionan hasta cruzar el umbral (z = 25).
- **Cinemática (6,6 s, solo la primera vez):** el mago apaga la pila con un hilo hasta su farolillo, se gira, se eleva y los nueve giran la cabeza; se llena la barra y arde el sello de entrada (no se puede salir). Las veces siguientes, entrada corta de 1 s con control.
- **Fase 1:** L1–L3 acosan, L4–L5 escoltan al mago (pelean si el caballero está a menos de 4,5 m de él), L6–L9 tiran por turnos desde sus puestos. Un solo fuego a la vez: la bola del jefe espera (máx. 3 s) a que no haya tirador tirando ni proyectiles en el aire. Primeros tiros de los tiradores a los 7 s.
- **Resurrección:** cada caído deja un anillo de cuenta; a los 6 s sus huesos, a los 8,5 s un rayo violeta fino del bastón y a los 10 s se alza con la vida llena (sortea esperanza otra vez). **Herir al mago pone todas las cuentas a 0**: rompe los hilos y hunde al que se estaba alzando. Tras 3 resurrecciones o 25 s sin herirle sale el aviso «ve a por él».
- **A 30 de vida:** los esqueletos en pie se desmoronan (sin esperanza), el mago queda invulnerable en el centro y el jugador, encerrado (Reiniciar o morir).
- **Morir:** al reaparecer, la sala vuelve entera al corro (jefe de espaldas con la vida llena); al volver a cruzar, entrada corta.

## Reglas y números
| Regla | Valor | Dónde |
|---|---|---|
| Vida / por fase / tope por aturdimiento | 40 / 10 / 5 | `FasesJefe` |
| Daño: tajo, caída, devuelta (1.ª / siguientes de la ráfaga), otro | 1, 2, 2 / 1, ≤ 2 | `FasesJefe.golpear()` |
| Altura de vuelo; aturdido; retirada; cambio de fase | 2,2 m; 3 s; 1,2 s; 2,5 s | `MagoNegro`, `MuestraMagoNegro` |
| Vuelo: arco lateral 1,2 m, subida 0,4 m, suavizado «smootherstep» | — | `PlanVuelo` |
| Bola del jefe: daño, vel., alcance; devuelta | 1, 6–7 m/s, 24 m; 9 m/s, giro 6 | `BolaFuego` (`dano_hostil`, `vel_hostil`, `alcance`, `persigue_a_origen`) |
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
- Unitarias `prueba_cuentas_resurreccion`, `prueba_plan_escolta`; guiones `t3_ritual`, `t3_fase1`, `t3_resurreccion`, `t3_muerte_jefe`.
- Unitarias `prueba_fases_jefe`, `prueba_barra_jefe`, `prueba_plan_vuelo`; guiones `muestra_mago_vuelo` (vuelo suave, clips, fijado a 20 m),
  `muestra_mago_devolver` (persecución, ráfaga seguida, atraviesa esqueletos), `muestra_mago_aturdir` (fase 1), `muestra_mago_fases`
  (cambios de fase, derrota, sombrero) y `tutorial_avance`.

## Relacionadas
[proyectiles](proyectiles.md), [defensa](defensa.md), [enemigos](enemigos.md), [camara_y_fijado](camara_y_fijado.md),
[interfaz_y_controles](interfaz_y_controles.md). Diseño: `docs/mago_negro.md`, `docs/niveles/tutorial_03_prompt.md` §5, §7.

## Historia
- Tarea `mago-negro-jefe` (2026-12): el jefe suelto en la muestra, sin el combate completo del tramo 3. Tiempos de vuelo aprobados
  por Álvaro viendo el GIF. El encuadre no se toca: salirse de plano al alejarse es parte de la mecánica.
- Tarea `t3-ritual-fase1` (2026-12): ritual interrumpido y fase 1 en la cámara de la llama; tiempos de la cinemática y resurrección cortada aprobados por Álvaro viendo los GIF (hilo como rayo fino e inestable). Falta (otra tarea): fases 2–4 en la sala y la derrota.
