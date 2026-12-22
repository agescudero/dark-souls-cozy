# Progreso — t5-tabas-vigia

## Pasos
- [x] 1. Arranque de partida: `NivelTutorial: construido en 6787 ms` (mediana de 3, headless).
- [x] 2. Sorpresa del ataque en caída y `distraido`, con unitarias.
- [x] 3. Tabas en el corrillo y `t5_cornisa`.
- [x] 4. `PartidaTabas` (GIF).
- [x] 5. Vigía, cuerno, antorcha, dormidos, encuentro y `t5_vigia`.
- [x] 6. Dormidos delatables (capturas).
- [x] 7. Reposo de lejanos; `apagar()`; `cobertura.txt`.
- [x] 8. Arranque después.
- [x] 9. Actualizar el conocimiento.
- [x] 10. Verificación final.

## Conocimiento
- Fichas leídas: sigilo, enemigos, combate_ataque, vista_arcana, estructura/personajes, estructura/escenario_tramos (tramo 5), estructura/pruebas.
- Fichas actualizadas o creadas: sigilo, enemigos, combate_ataque, vista_arcana, los dos índices, estructura/personajes,
  escenario_tramos, pruebas y arte; `docs/niveles/tutorial_05_prompt.md` y `tutorial_05_nivel.json`.

## Decisiones técnicas tomadas al implementar
- La sorpresa de la caída dura hasta el final de la ventana del tajo (`CAIDA_IMPACTO + 2`, ≈ 0,1 s más que la onda): el
  mandoble puede acertar un fotograma o dos después de la onda y, si no, ya habrían oído el aterrizaje.
- El modelo sin escudo no trae `conjurar`: para tocar el cuerno se usa `bloquear`.

- Tabas en (40,6, 154) y (42, 152,8); trigger del vigía en z = 147, x 45,4–49,6 (ver el Historial del SPEC).
- La silueta deja fuera armas, armadura, ropa y los huecos de la cara: con ellos era una mancha.
- El tutorial empieza solo con la coraza: los guiones conceden la túnica y el bastón. `t5_recorrido` hacía sus saltos
  «con túnica» con coraza; ahora los hace con túnica y siguen pasando (19 de 19).

## Roturas a propósito (todas fallaron y se restauraron)
Sorpresa de la caída; `distraido` (regla y puestos); vigía que no reanuda; alzados con vista 7; dormidos sin volver a
dormir; silueta sin mirar la túnica; reposo desactivado; trigger antiguo (unitaria). Poner `reinicio_memorial = true` al
vigía **no** hace fallar nada: el encuentro lo repone igual, porque actúa después del reinicio general.

## Arranque (CA11)
Antes: 6787 ms. Los encuentros añaden 0,47 s medidos con el equipo cargado por otras sesiones (arranque total ×3), así
que en reposo será menos. Por debajo del umbral de 1 s. No hay medida limpia del total de «después».

## Verificación final (`pruebas.bat cambios`, completa, con otras sesiones usando el equipo)
- Pasada 1: un fallo en `tutorial_combate1` (aviso de fijar, un fotograma tras levantarse). Sola, 43/43 dos veces, y verde en la pasada 2.
- Pasada 2: `esperanza_enemigos` (1) y `t3_recarga` (cierre de Godot, código -1073741819). `t3_recarga`, 6/6 en verde por
  la batería; `esperanza_enemigos`, verde en la pasada 1 y en 2 de 3 repeticiones (en la otra, al caballero lo matan a
  mitad del guion). No se ha comprobado si `main` falla igual.

## Problemas abiertos (fallos intermitentes, por analizar)
Se fusionó en `main` el 2026-12-22 con estos fallos, por decisión de Álvaro. Ninguna batería completa salió limpia.

**A. `esperanza_enemigos` falla a ratos.** No se ha comprobado si `main` falla igual sin esta tarea, que sí cambia
`jugador.gd` y `enemigo.gd`.
- Comprobaciones vistas fallar: «el caballero muere y reaparece (14.0 s)»; en la última batería, «la segunda llamita no
  repite el mensaje (esperanza 0, «», estado 5, vida 0, montón { "escena": "res://escenas/demo.tscn", "posicion":
  (1.2, 0.0, 0.680323), "valor": 2 }, llamas 1)» (69 bien, 1 fallo). En otra pasada, al caballero lo matan a mitad.
- Frecuencia al repetirlo solo: 3 de 4 en verde (antes, 2 de 3).

**B. Godot se cierra al arrancar un guion (código -1073741819).** Visto en `t3_recarga`, `t3_derrota` y `t3_ritual`
(este, a los 4 s, «el guion no llegó al final», 0 comprobaciones). Repetidos solos: 6/6, 5/5 y 5/5 en verde. No es el
cierre **al salir** ya descrito en `juego/pruebas/LEEME.md`: aquí el guion no llega a ejecutarse.

**Otros, vistos antes:** `tutorial_ruinas` («A cae entre 0,2 y 0,4 s…», 0,44 s; 4 repeticiones en verde).
`tutorial_combate1` (aviso de fijar) tenía causa en el propio guion y quedó corregido.

**Al fusionar `clips-tabas-vigia` (2026-12-22):** ya usan `jugar_tabas` y `tocar_cuerno`. En su batería,
`t3_derrota` se cerró una vez con el fallo B (4 de 4 en verde al repetirlo) y `sigilo` falló una vez («el vigía se
alerta por su grupo entre 0,25 y 0,5 s después», 0,22 s; 4 de 4 en verde; no comparado con `main`).

**Pendiente de probar jugando:** CA1 (salto sobre las tabas) y CA6 (perseguir al vigía).

## Última sesión
2026-12-22 — implementada y fusionada en `main`.
