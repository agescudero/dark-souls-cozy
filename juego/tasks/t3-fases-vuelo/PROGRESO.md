# Progreso — t3-fases-vuelo

## Pasos
- [x] 1. PlanEsquinas + prueba_plan_esquinas; la muestra lo usa — archivos: personajes/plan_esquinas.gd, muestra_mago_negro.gd — pruebas: prueba_plan_esquinas (validada anulando el salto); `muestra_mago_*` siguen en verde
- [x] 2. BraserosCamara — escenario/braseros_camara.gd — se prueba en t3_fase2 (llamear) y t3_fase3 (violeta); validada quitando `pintar` y `anticipo`
- [x] 3. CamaraIso.duelo()/terminar_duelo()/foco_meta() + t3_camara_duelo — camara_iso.gd, combate_mago_negro.gd (`_empezar_fase1`, `_reiniciar_todo`) — validada con peso del jefe a 0 (66 fuera)
- [x] 4. FasesVueloMago: cambio 1→2 y fase 2; t3_fase2; t3_fase1 y t3_muerte_jefe adaptados (TOPE fuera) — fases_vuelo_mago.gd, lacayos_mago.gd (`pausar_combate`), mago_negro.gd (`quitar_bolas`)
- [x] 5. Cambio 2→3 y fase 3; t3_fase3 (validada quitando el violeta y bajando la velocidad)
- [x] 6. Cambio 3→4 y fase 4; t3_fase4 — lacayos_mago.gd (`alzar_en_corro`, `empezar(..., escoltan)`)
- [x] 7. Recordatorio de devolver (dentro de combate_mago_negro.gd; se prueba en t3_fase2)
- [x] 8. Derrota mínima (`_al_derrotar`, probada en t3_fase4) y morir en fases 2–4 (`t3_muerte_jefe`, 68 comprobaciones; validada quitando `vuelo.parar()`: 6 fallos)
- [x] 9. Recorrido cronometrado y GIFs
- [x] 10. pruebas.bat cambios + conocimiento + verificación

## Conocimiento
- Fichas leídas: las del SPEC (ver su sección «Conocimiento»).
- Fichas actualizadas o creadas: (al final)
- Archivos nuevos: scripts/personajes/plan_esquinas.gd, scripts/escenario/{braseros_camara,fases_vuelo_mago}.gd, pruebas/unitarias/prueba_plan_esquinas.gd, pruebas/guiones/{t3_camara_duelo,t3_fase2,t3_fase3,t3_fase4}.gd

## Decisiones técnicas tomadas al implementar
- **Cámara de duelo: pesos 0,35 / 0,45 / 0,20 y factor ×1,35** (el SPEC decía 0,4 / 0,4 / 0,2 y ×1,3). Medido con la cámara real
  (`t3_camara_duelo`, 7 × 7 posiciones del caballero × 5 del jefe, jefe con sombrero a 3,5 m): con 0,4/0,4/0,2 y ×1,3 fallaban 5 combinaciones
  (el caballero en una esquina y el jefe en la opuesta: se salía por arriba o por la barra); subiendo solo el peso del jefe, 3; hace falta
  ×1,35 (alto visible 14,85 m) además. Son `@export` de `CamaraIso`.
- `CamaraIso.foco_meta()` (nuevo): el foco que persigue `_process`; así se prueba el encuadre sin esperar a la suavización.
- Las esquinas P1–P4 son los braseros (±6 m del centro), no las ±5,5 m de la muestra.
- `FasesVueloMago.azar` es público para que los guiones fijen la semilla (t3_fase3 usa la 5: pasa por las cuatro y con diagonales).
- Las esperas del ciclo son bucles sobre `physics_frame` con token (no `await ha_llegado`: un vuelo cancelado no lo emite y dejaría la corrutina colgada).
- El cambio a la fase 2 hace que el jefe suba al soltar el conjuro (`volar_a(centro, 2,2 m, 0,9 s)`); el primer vuelo del ciclo sale desde ahí.
- La resurrección real dura 10 s (los 7 / 5,5 s del diseño ya se cambiaron en `t3-ritual-fase1`); las pruebas lo usan.
- En un guion, un lambda no puede asignar a una variable local de fuera (captura por valor): se usa una variable del guion.

## Problemas abiertos
- **Para Álvaro, al jugarlo:** cámara de duelo ×1,35 (no ×1,3) y 0,35 / 0,45 / 0,2; duración de las fases (tabla de arriba); la derrota solo hace el clip y desmorona a los esqueletos (la sala queda cerrada: Reiniciar), el resto es `t3-derrota-sombrero`.

## Duración de cada fase jugada por el piloto
Guion `t3_pelea` (piloto: combo de 5 tajos en la fase 1; en las 2–4 escudo en alto, vida llena y devuelve cada bola con probabilidad `T3_DEVUELVE`; no esquiva ni se mueve, así que es una **cota inferior** de lo que tarda una persona y no cuenta el tiempo de los cambios de fase, 2,5 s cada uno). Datos en `recursos/pelea_100.txt` y `pelea_50.txt`:

| Piloto | Fase 1 | Fase 2 | Fase 3 | Fase 4 | Total |
|---|---|---|---|---|---|
| devuelve el 100 % (28 de 28 bolas) | 11 s | 18 s | 10 s | 27 s | 74 s |
| devuelve el 50 % (25 de 39 bolas) | 11 s | 21 s | 12 s | 44 s | 96 s |

Lectura: con la devolución recta (ya sin persecución) el piloto tiene que ir pegado al jefe (a 3 m de su esquina) para que le llegue; así cada fase de vuelo cae en 10–27 s si devuelve todo y en 12–44 s si devuelve la mitad. Una persona real (esquiva, pierde bolas, se coloca peor, huye de los acosadores) tardará más. **Ajustar la vida (o los tiempos) queda para Álvaro tras jugarlo.**

## Última sesión
2026-12-19 — todo hecho; `pruebas.bat cambios` en verde (842 s). Falta `/game-commit t3-fases-vuelo`.

## Ajustes tras jugarla (Álvaro, 2026-12-19)
- **Escudo ágil tras devolver una bola:** `Jugador.recobro_devolucion` 0,12 s (antes el bloqueo duraba 13 fotogramas ≈ 0,43 s) y `bajada_devolucion` 0,07 s (antes 0,25 s). El bloqueo de golpes cuerpo a cuerpo no cambia. Prueba: `muestra_mago_devolver` parte 4 (el escudo baja en < 0,3 s; con los valores antiguos tardaba 0,72 s).
- **La devuelta ya no persigue al jefe:** sale recta hacia donde estaba. `muestra_mago_devolver` parte 1 comprueba que falla si se mueve; `t3_fase2`, `t3_fase3` y `t3_pelea` usan `_pegarse_al_jefe` (el piloto se coloca a 3 m de su esquina).
- **Resurrección de la fase 4 a 16 s** (hilo a 14,5 s, huesos a 9,5 s; Álvaro la fue ajustando de 20 a 12 y por último a 16 s): `LacayosMago.t_en_pie_f4`, `t_hilo_f4`, `t_huesos_f4`; la fase 1 sigue en 10 s. Álvaro dijo «fase 3» pero ahí no hay esqueletos en pie: se aplicó a la fase 4. `t3_fase4` lo comprueba (a 14 s sigue caído, a 17 s está en pie). 3.er ajuste: bolas hostiles ×1,5, devuelta 20,25 m/s, fuego amigo 2.
- **Fallo hallado de paso:** a veces un arquero soltaba su flecha con el jefe ya volando (su `cancelar_tiro` no deshacía un tiro que se estaba tensando). Ahora lo deshace si aún no ha soltado.

## Segundo ajuste tras jugarla (Álvaro, 2026-12-19)
- **Devuelta un 50 % más rápida:** `BolaFuego.FACTOR_DEVUELTA` 1,5 (9 → 13,5 m/s) para cualquier bola devuelta. `muestra_mago_devolver` (parte 4) y `bloqueo_fuego` miden los 13,5.
- **Sin arqueros en la cámara de la llama:** L6 y L7 son ahora magos esqueleto (`MapaCamara.LACAYOS`). Los arqueros del santuario no se tocan.
- **Fuego amigo:** la bola hostil (mago esqueleto o jefe) estalla al rozar a un esqueleto y le quita 1 (también a los de su explosión), salvo a quien la lanzó y al propio jefe. Los esqueletos son bajos y la bola vuela alta, así que el rayo no bastaba: se añadió `_roza_a_un_esqueleto`. Prueba: `muestra_mago_devolver` parte 5.
- Guiones adaptados: `t3_resurreccion` frena los tiros (con fuego amigo, sus bolas mataban a otros esqueletos y cambiaban las cuentas); `muestra_mago_devolver` parte 3 pone el esqueleto delante de la devuelta ya devuelta.
- `t3_pelea` no se ha vuelto a cronometrar con los magos nuevos ni con las bolas más rápidas: los tiempos de arriba son anteriores a este ajuste.
- Se vio un fallo suelto de `equipo` («la bola quita 2 al alcanzado y al de al lado») en una de las pasadas; no se repitió en las dos siguientes ni toca nada de lo cambiado (la bola del bastón no es hostil ni devuelta). A vigilar.
