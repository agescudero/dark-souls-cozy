# Progreso — curar-tutorial-esperanza-menus

## Pasos
- [x] 1. Llamita del desvío a 1 — archivos: `tutorial_combate.gd`, `llama_esperanza.gd` (comentario) — pruebas:
  `tutorial_combate1` (valor 1, total 2; falló con el valor 2)
- [x] 2. Ruinas sin lección; fogonazo a 0,5 s — archivos: `secuencia_ruinas.gd`, `estado_juego.gd`, `datos/textos.csv` —
  pruebas: `tutorial_ruinas` (vigila escala base, desaturado y avisos en todo el combate con B; mide el fogonazo en
  tiempo real), `prueba_estado_juego`, `prueba_textos`. Rotas a propósito: fogonazo a 0,25 s y `poner_escala(0.5)` al
  soltar a B → fallan las dos comprobaciones.
- [x] 3. Botones de menú — archivos: `controles.gd`, `interfaz.gd` (chuleta y comentarios), `iconos_entrada.gd`,
  `utilidades/generar_iconos.gd` (+ `ui/iconos/xbox/start.svg`, `back.svg`) — pruebas: `prueba_controles` (nueva),
  `prueba_iconos`, `prueba_proyecto`, guiones `equipo`, `tutorial_inicio`, `reinicio`. Todas fallaron contra el mapa
  viejo.
- [x] 4. Reglas de curación y `EstadoJuego.gastar_esperanza` — archivos: `personajes/curacion.gd` (nueva, pura),
  `estado_juego.gd` — pruebas: `prueba_curacion` (nueva), `prueba_estado_juego`. Rotas a propósito (sin tope al
  máximo, «vida llena» con `>`, gastar sin comprobar) → 9 fallos.
- [x] 5. Clip `curar` — archivos: `arte/personajes/caballero/animaciones_v3.py`, `.glb` regenerado y copiado a
  `juego/arte/caballero/` — holguras ≥ 0 (escudo–yelmo 2,6 cm; hoja–suelo 8,7 cm, la del reposo; túnica: bastón–rostro
  6,3 cm, capa–mangas 1,7 cm). Hojas: `arte/previews/caballero/curar_hoja.png`, `curar_mago_hoja.png`.
- [x] 6. Componente de curación — archivos: `personajes/curarse.gd` (nuevo componente), `jugador.gd` (estado `CURAR`,
  señal `curar_sin_esperanza`, clip en `CLIPS_ACCION`, `en_recuperacion`), `interfaz.gd` (Y/F contextual),
  `contador_esperanza.gd` (`parpadear`), `efectos.gd` (`luz_esperanza`, sacada de `LlamaEsperanza`), `sonidos.gd`
  (`curar`, `curar_no`), `audio/LEEME.md` — pruebas: guion `curar` (nuevo), `tutorial_inicio` (Y interactúa y no cura).
  Rotos a propósito (cura al empezar, gesto con vida llena, curar antes que interactuar) → fallan `curar` (4) y
  `tutorial_inicio` (7).
- [x] 7. Verificación final — `pruebas.bat` en verde (150 s); capturas en `arte/previews/curar_tutorial/` (`curar`,
  `tutorial_ruinas`); docs: `CLAUDE.md`, `juego/README.md`, `docs/caballero.md`, `juego/pruebas/LEEME.md`,
  `juego/audio/LEEME.md`, historial de `tutorial-v1/SPEC.md`. El fogonazo no se mide con `--capturas` (guardar la
  foto en mitad lo descuadra): solo en la batería.

## Decisiones técnicas tomadas al implementar
- Curarse cuenta como brecha (`Jugador.en_recuperacion()` = true en `CURAR`): los esqueletos que esperan una brecha
  atacan al verte curarte. Coherente con «curarse expone» del SPEC.
- La hoja del clip `curar` va hacia fuera y casi horizontal (como al andar), no hacia atrás: hacia atrás, al pasar del
  reposo a la pose, la punta atravesaba el suelo (−17 cm en el fotograma 4).
- El destello blanco de la esperanza pasa a `Efectos.luz_esperanza()` (lo usan la llamita y la cura; sin duplicar).
- `Curarse.intentar()` ignora la pulsación si el jugador no está en `LIBRE` y en el suelo, o justo tras cerrar un menú
  (`_t_sin_entrada`): Y no hace nada, sin sonido.
- La demo empieza con coraza (máximo 4): el guion `curar` compara con `vida_max()`.
- Las señales `Esqueleto.ataque_empezado` y `golpe_resuelto` (las usaba solo la lección) se dejan: no cuestan nada y
  sirven para el sonido o la F5.
- `PlayStation`: pausa «Create» (Share en PS4), equipo «Options».

## Problemas abiertos
- Cierre brusco intermitente del motor al salir de algún guion (código −1073741819; en la batería de base le pasó a
  `trono`, en otra a `acoso`). Pasan todas sus comprobaciones y repetidos salen bien. Ya existía antes de esta tarea.

## Última sesión
2026-12-09 — terminada. Falta que Álvaro la valide jugando (CA13) y `/game-commit curar-tutorial-esperanza-menus`.
