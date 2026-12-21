# Progreso — t3-cristal-pila

## Pasos
- [x] 1. EstadoJuego (`cristal_pila_roto`, `primer_fuego_visto`) + textos `t4_*` + `menu_avance_tras_mago` — `estado_juego.gd`, `textos.csv`
- [x] 2. `AtmosferaCamara.pila_cobalto` / `pila_apagada` — `atmosfera_camara.gd`, `mapa_camara_atmosfera.gd`
- [x] 3. `CristalPila` (surge, examinar/golpe, vuelta al sombrero, estallido→onda→sellos, `t4_atuendo`, pista) — `cristal_pila.gd`, `onda_cristal.gd`, `pista_cristal.gd`, `cristal_drazgo.gd` (`surgir`, `lista`, `latir_fuerte`)
- [x] 4. `BloqueosCamara` (z = 10,9 y z = 25,7) — `bloqueos_camara.gd`, `mapa_camara.gd`
- [x] 5. `DerrotaMago` reescrita (sin bloqueos ni sellos al cerrar el panel; recarga por tabla) y `CombateMagoNegro.llama_llego`
- [x] 6. Primer fuego — `primer_fuego.gd`, `jugador.gd`, `apariencia_jugador.gd`
- [x] 7. Sonidos `cristal_surge` y `onda_cristal`
- [x] 8. Guion `t4_cristal_pila` (57 ✓) y unitarias `prueba_pista_cristal`, `prueba_primer_fuego`
- [x] 9. Actualizar `t3_sombrero`, `t3_recarga`, `t3_derrota`, `tutorial_avance`; punto «tras el mago» en AVANCES y en el menú
- [x] 10. Guiones que disparan el bastón: `primer_fuego_visto = true`
- [x] 11. Validar rompiendo a propósito; GIF; fichas; `pruebas.bat cambios`

## Conocimiento
- Fichas leídas: jefe_mago_negro, cristal_drazgo, equipo, escenario_tramos (derrota, sello, atmósfera), escenario_objetos (cristal), pruebas.

## Decisiones técnicas tomadas al implementar
- `CristalDrazgo.lista` (falso mientras surge: ESQUIVADO, no fijable, no examinable) y señal `listo`.
- El estallido ya no sacude la cámara y la pausa de golpe pasa a 0,1 s (§5.4 del SPEC); la onda es solo visual (`OndaCristal`) y cada sello espera distancia / 8 m/s.
- Los bloqueos saltan al **cruzar la línea hacia fuera** (no por franja): así quien llega desde el memorial de K por la entrada abierta no rebota.
- `CombateMagoNegro.llama_encendida` pasa a `llama_llego`.
- La recarga conserva el sombrero a la vista aunque esté inspeccionado (como antes).

## Problemas abiertos
- Ninguno por ahora.

## Última sesión
2026-12-21 — pasos 1–8 hechos; guion nuevo en verde; faltan los guiones antiguos, el punto del menú y la verificación.
