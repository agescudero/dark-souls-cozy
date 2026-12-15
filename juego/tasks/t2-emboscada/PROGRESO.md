# Progreso — t2-emboscada

## Pasos
- [x] 1. TacticaFlanqueo + prueba_tactica_flanqueo — `scripts/personajes/tactica_flanqueo.gd`, `pruebas/unitarias/prueba_tactica_flanqueo.gd` (rota con el lado invertido: falla)
- [x] 2. Esqueleto: exports, flanqueo, grupo — `scripts/personajes/esqueleto.gd` (estrategia, acoso, lateral, contraparry, arena en verde)
- [x] 3. Datos en MapaRuinas + prueba de zonas — `mapa_ruinas.gd`, `prueba_mapa_ruinas.gd` (rota con F4 en el pilar: falla)
- [x] 4. ③ Patio + t2_patio — `tramo_ruinas_combates.gd` (nuevo), `tramo_ruinas.gd`, `guiones/t2_patio.gd` (rota sin alzarse P2: falla)
- [x] 5. ⑥ Plaza + t2_emboscada — mismo nodo; `llama_esperanza.gd` (`soltar`), `tutorial_combate.gd` (delega), `guiones/t2_emboscada.gd` (rota sin flanqueo / sin grupo: falla)
- [x] 6. Muerte + t2_muerte_plaza (rota sin cancelar el recorrido de F1 / con contador sin zona: falla)
- [x] 7. `apagar()` en t2_recorrido y t2_limites; `pruebas.bat` completo en verde (466 s)
- [x] 8. Fotos en `arte/previews/t2_emboscada/`
- [x] 9. Conocimiento y docs (`tutorial_02_prompt.md`, `tutorial_02_nivel.json`)

## Conocimiento
- Fichas leídas: enemigos, tutorial, personajes, escenario_tramos, escenario_niveles, pruebas
- Fichas actualizadas o creadas: mecanicas/enemigos, mecanicas/tutorial, mecanicas/INDICE, estructura/personajes, estructura/escenario_tramos, estructura/escenario_objetos, estructura/pruebas, estructura/INDICE, `juego/pruebas/LEEME.md`

## Decisiones técnicas tomadas al implementar
- `vista` 14 m en el patio y 10 m en la plaza (`vista_patio`, `vista_plaza`): la entrada del patio está a 13 m de P1.
- F1 antes del trigger está en REPOSO con la IA normal (no inmóvil por guion): a 11 m de la línea del trigger y con `vista` 10 no reacciona.
- F1 recorre su ruta bajo guion y deja de seguirla a 2,5 m del caballero, para no solaparse con él al devolverle el control.
- Cadencia de grupo sin `static var`: cada esqueleto mira el `_t_desde_ataque` de sus compañeros del grupo.
- F4 se coloca con `cambiar_puesto()` justo antes de alzarse; los dos sitios posibles llevan montón de huesos.
- Arranque: `TramoRuinasCombates` tarda ≈ 466 ms en construirse (headless, 6 esqueletos): por debajo del umbral de 1 s.
- Con ventana, los fotogramas de física no van a ritmo real: `t2_emboscada` mide los tajos con los ticks de física.

## Problemas abiertos
- Ninguno. CA14 (equilibrio, «me rodean de verdad») lo valida Álvaro jugando.

## Última sesión
2026-12-15 — implementada; batería entera en verde.
