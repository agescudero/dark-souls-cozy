# Progreso — t3-ritual-fase1

## Pasos
- [x] 1. MapaCamara (corro, puestos, umbral, sellos) + `EstadoJuego.cinematica_mago_vista` — archivos: mapa_camara.gd, estado_juego.gd — pruebas: prueba_mapa_camara.corro_y_puestos (validada moviendo L1)
- [x] 2. CuentasResurreccion — cuentas_resurreccion.gd — prueba_cuentas_resurreccion (validada subiendo t_hilo)
- [x] 3. PlanEscolta + EscoltaMago + `Esqueleto.vel_regreso` — plan_escolta.gd, escolta_mago.gd, esqueleto.gd — prueba_plan_escolta (validada cambiando el radio)
- [x] 4. SelloBrasas — sello_brasas.gd; se prueba dentro de t3_ritual (arde, bloquea, cierra el paso)
- [x] 5. Enemigo.alzarse_de_huesos/cancelar_alzarse/restablecer + HiloResurreccion — enemigo.gd, hilo_resurreccion.gd (se prueba en t3_resurreccion, paso 9)
- [x] 6. CombateMagoNegro + LacayosMago + CinematicaMago; TramoCamara los crea (`apagar_combate()` para los guiones de recorrido) — combate_mago_negro.gd, lacayos_mago.gd, cinematica_mago.gd, tramo_camara.gd, mago_negro.gd (`reposar`, `manotazo`, `punto_baston`), piloto_camara.gd (base de los guiones t3_) — pruebas: t3_ritual
- [x] 7. Cinemática y entrada corta; guion t3_ritual completo (29 comprobaciones; validado quitando `despegar` y el sello). GIF: recursos/cinematica.gif — **PARADA 1: enseñar el GIF a Álvaro y esperar su visto bueno de los tiempos**
- [x] 8. Fase 1 (papeles, bola, un solo fuego, herir al mago) — `DirectorDisparos.bloqueado`, `Flecha.en_vuelo()`, `espera_primeros_tiros` 7 s; guion t3_fase1 (22 comprobaciones; validado cambiando la cadencia y quitando el bloqueo)
- [x] 9. Resurrecciones con hilo (rayo fino inestable) y anillo, aviso; guion t3_resurreccion (19 comprobaciones; validado quitando `cancelar_alzarse`). GIF: recursos/resurreccion_cortada.gif — **PARADA 2: enseñar el GIF a Álvaro**
- [x] 10. Tope a 30; muerte y reinicio; guion t3_muerte_jefe
- [x] 11. pruebas.bat cambios + rendimiento
- [x] 12. Actualizar el conocimiento
- [x] 13. Verificación final

## Conocimiento
- Fichas leídas: mecanicas/{enemigos,jefe_mago_negro,vida_muerte_reaparicion,memorial,curacion_y_esperanza}, estructura/{escenario_tramos,pruebas}.
- Fichas por actualizar al terminar: ver «Conocimiento» del SPEC. Archivos nuevos hasta ahora: personajes/{cuentas_resurreccion,plan_escolta,escolta_mago}.gd, pruebas/unitarias/{prueba_cuentas_resurreccion,prueba_plan_escolta}.gd (prueba_conocimiento fallará hasta ponerlos en estructura/personajes.md y pruebas.md).

## Decisiones técnicas tomadas al implementar
- Primera vez en el worktree: `--import` hace falta también cuando se añade un `class_name` nuevo (si no, la prueba «no compila»).
- Escoltas: no hay modo nuevo en `Esqueleto`; `EscoltaMago` mueve su puesto (`cambiar_puesto`) y su `ancla_correa` al mago, con `correa` = 4,5 m; solo se añadió `Esqueleto.vel_regreso`.

## Problemas abiertos
- (ninguno)

## Última sesión
2026-12-19 — pasos 1–7 hechos. PARADA 1: GIF en `juego/tasks/t3-ritual-fase1/recursos/cinematica.gif`. Siguen 8–13 (fase 1 con papeles y bola, resurrecciones con GIF, tope y muerte, verificación y fichas).

## Notas de la implementación (hasta el paso 7)
- `CinematicaMago` lleva los tiempos exportados de ④ (el SPEC decía en `CombateMagoNegro`); `LacayosMago` lleva los de las resurrecciones (7 / 5,5 s, vista 20 m, tiros). `CombateMagoNegro`: bola, aviso, vuelo a B1.
- El mago en el corro no tiene objetivo (de espaldas) y es invulnerable; se le puede fijar desde lejos (esta_vivo), inocuo.
- El hilo sale de la mano derecha del mago + 0,7 m (`MagoNegro.punto_baston()`); si el hueso `mano_R` no existe usa la mano izquierda.
- Anillo de cuenta desde la caída; el montón de huesos aparece a los 4,2 s (cuerpo ya hundido).
- Los guiones que recorren la cámara llaman a `nivel.camara.apagar_combate()` (t3_recorrido ya); `t3_limites` usa `apagar()`.
- Para hacer el GIF: `Godot_console.exe --path juego --resolution 1280x720 res://escenas/tutorial.tscn -- --piloto --guion=t3_ritual --capturas=<dir>` y `Gif.java` (javax.imageio) del scratchpad.
- Herir al mago pone **todas** las cuentas a 0 (CA7): el que estaba alzándose se hunde (queda DORMIDO bajo tierra) y su cuenta vuelve a empezar (otros 7 s); mientras se siga hiriendo al mago, no se levanta.
- El hilo de resurrección es un rayo de tres hebras finísimas (cinta que mira a la cámara, desviaciones renovadas cada 0,055 s), a petición de Álvaro tras la parada 1.
- «Proyectil en vuelo» no cuenta las flechas clavadas (`Flecha.en_vuelo()`): `CombateMagoNegro.proyectiles_en_vuelo()`.
- El piloto apaga `suelta_esperanza` en los lacayos (existen al arrancar); `t3_resurreccion` lo compara con `sorteo_de_escena` y lo vuelve a poner.
