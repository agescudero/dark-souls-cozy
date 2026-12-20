# Progreso — muerte-souls

## Pasos
- [x] 1. Reglas puras y estado — `reglas_reinicio.gd` (nuevo), `estado_juego.gd` (memorial_activo, monton, llamitas_fijas, perder_esperanza, dar_esperanza_inicial, recoger_monton, soltar_llamita_fija) — pruebas: `prueba_reglas_reinicio`, `prueba_muerte_souls` (validadas rompiendo la regla y el montón: fallan)
- [x] 2. Montón de esperanza — `monton_esperanza.gd` (nuevo), `llama_esperanza.gd` (`soltar_monton`, `es_monton`), `textos.csv`, `sonidos.gd` + `audio/LEEME.md` (`esperanza_recuperada`) — pruebas: guion `muerte_souls`
- [x] 3. Jugador — `jugador.gd` (`_dejar_monton`, `_reaparecer` por memorial o marcador `reaparicion`, 1 de esperanza, `ReinicioMundo`); `Checkpoint` y todo lo suyo eliminados (`checkpoint.gd`, `EstadoJuego.checkpoint*`, `MapaTutorial/MapaRuinas.CHECKPOINTS`, marcadores)
- [x] 4. `ReinicioMundo` (nuevo) + grupo `reiniciables` + `Destructible` restaurable (se oculta en vez de `queue_free`) + demo (`Nivel` ya no reinicia por su cuenta)
- [x] 5. Tutorial — `reiniciar_mundo()` en `TutorialCombate`, `SecuenciaRuinas`, `TramoRuinasCombates`, `TramoRuinasArqueros`, `SecuenciaFoso`; llamitas fijas una vez; descansar reinicia el mundo
- [x] 6. Jefe — `CombateMagoNegro.reiniciar_mundo()` (ignora el jefe vencido)
- [x] 7. Guiones rehechos — `tutorial_muerte`, `tutorial_reinicio`, `t2_muerte_plaza`; ajustados `memorial`, `tutorial_memorial`, `t2_salvas`, `t2_recorrido`, `t2_foso_devolver`, `t3_muerte_jefe`, `t3_recarga`, `t3_recorrido`, `tutorial_avance`, `tutorial_costura`; nuevo `muerte_souls`
- [x] 8. Conocimiento — fichas de mecánica y estructura, `docs/arquitectura.md`, `cobertura.txt`
- [ ] 9. Verificación final (`pruebas.bat cambios`) y validación de las pruebas rompiendo el código

## Conocimiento
- Fichas leídas: vida_muerte_reaparicion, memorial, nucleo, enemigos, tutorial, jefe_mago_negro, curacion_y_esperanza, objetos_y_oro, escenario_objetos/niveles/tramos.
- Fichas actualizadas: vida_muerte_reaparicion (reescrita), memorial, curacion_y_esperanza, enemigos, tutorial, jefe_mago_negro, mundo_continuo, objetos_y_oro, sonido, INDICE de mecánicas; estructura: nucleo, jugador, escenario_objetos (checkpoint fuera; `ReinicioMundo`, `ReglasReinicio`, `MontonEsperanza` dentro), escenario_niveles, escenario_tramos, pruebas, INDICE.

## Decisiones técnicas tomadas al implementar
- Tras crear un `class_name` nuevo hay que correr `--import` en el worktree para que otros scripts lo vean.
- No usar `git checkout <archivo>` para deshacer una rotura a propósito: borra también el trabajo sin commit.
- **`reinicio_memorial` se queda** (el SPEC decía eliminarlo): hoy significa «lo reinicia su propio encuentro» (enemigos del tutorial) o «lacayo de jefe»; `ReglasReinicio.se_reinicia` lo respeta y añade la regla de zona. Cada encuentro respeta también la zona de un memorial formado con `ReinicioMundo.zona_protegida()`.
- Nuevo `Enemigo.volver_a_dormir()` para los que empiezan bajo tierra (P2, F2–F4, A1–A3, G2, G3, esqueleto del claro).
- Las llamitas que suelta un enemigo llevan la meta `suelta_por_enemigo` (la borra el reinicio); las fijas del tutorial no. Se añade `LlamitaFoso` (la del cierre de la sala del foso) a las fijas; su puerta tampoco se reabre.
- El trigger del umbral de los arqueros pasa a ser local (`salva_disparada`, se repite tras morir); `EstadoJuego.salva_t2_vista` solo recuerda que ya se vio. El presagio de la flecha del poste no se repite (el SPEC lo citaba en las dos tablas; manda «no se repite»).
- Descansar/formar un memorial reinicia el mundo en el tutorial (antes no): `Memorial._descansar()` → `ReinicioMundo.ejecutar()`.
- Si se muere junto al sitio de reaparición, el montón nace dentro del imán y se recoge al instante (aceptable; los guiones se alejan antes de morir).
- «Avanzar» del menú fija `memorial_activo` con id `avance` en vez del checkpoint de orden 7.
- Marcador `Inicio` del tutorial: grupo `reaparicion` y meta `mirar` (Jugador lo orienta hacia B02).

## Problemas abiertos
- Pendiente de validar por Álvaro jugando (CA11) y los números finales de `pruebas.bat cambios`.

## Última sesión
2026-12-20 — pasos 1–8 hechos; faltan la verificación final y rematar guiones (`muerte_souls`, `t2_salvas`, `t2_muerte_plaza`).

## Cierre (2026-12-20)
- Paso 9 hecho: `pruebas.bat cambios` en verde (1 fallo en `pasos`, corregido; `unitarias` en verde después). `muestra_drazgo` cayó una vez por un cierre del motor (-1073741819) y pasó al repetirlo; `t2_muerte_plaza` igual: es intermitente y ajeno a esta tarea.
- Validación rompiendo el código: sin `dar_esperanza_inicial` fallan `muerte_souls` y `tutorial_muerte`; con `Destructible.reiniciar_mundo()` anulado falla «la vasija rota vuelve entera»; con `toca_soltar_fija` siempre verdadero falla «no suelta otra llamita fija». Código restaurado.
- Descubierto al verificar: al caer al vacío el rescate vuelve a `punto_seguro` (antes iba al marcador más cercano, que eran los CP). Corregido en `Jugador._reaparecer`.
- Guiones adaptados al nuevo modelo: `equipo`, `bloqueo_fuego`, `t2_exploracion`, `tutorial_oro` (usan `Destructible.esta_roto()`), `t2_foso_caida`, `t2_foso_muerte`, `t2_galeria`, `pasos`.
- Pendiente: CA11 (Álvaro lo juega).
