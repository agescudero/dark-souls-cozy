# Progreso — t4-panoramica

## Pasos
- [x] 1. `MapaPanoramica` y `GuionPanoramica` + unitaria — `scripts/escenario/mapa_panoramica.gd`, `guion_panoramica.gd` — `unitarias/prueba_guion_panoramica.gd` (validada rompiendo `t_b` y el rumbo de la Catedral)
- [x] 2. `EstadoJuego.panoramica_vista` (+ reinicio, + unitaria `prueba_estado`), `textos.csv` (`t4_contemplar`), `MapaSello.AVANCE_MIRADOR` (32, 10,4) y constantes `PANORAMICA_A/B`, `ASOMO`, `CONTEMPLAR`
- [x] 3. `TelonPanoramica` (`telon_panoramica.gd`) con cuatro telones y el cielo; C1 con `MultiMesh`; todo `visible = false` fuera del plano
- [x] 4. `Panoramica` (`panoramica.gd`): trigger, guion, restauración, «Contemplar», corte de la repetición; enlazada en `TramoSello` (`fin.permitido`, `apagar()`); `GuionJugador.caminar_a(p, velocidad)`
- [x] 5. Luces lejanas y Aullido (`arte/shaders/luces_lejanas.gdshader`, `aullido.gdshader`) y luna en el cielo
- [x] 6. `t4_recorrido` ampliado (panorámica entera, fotos A/B/C, «Contemplar», «Continuará…» que exige verla), `tutorial_avance` (atajo), `tutorial_rendimiento` (`--solo_t4`: 180 fps a 1080p)
- [x] 7. `pruebas.bat cambios` en verde (607 s); fotos hechas
- [x] 8. Conocimiento: fichas (`escenario_tramos`, `camara_y_fijado`, `acabado_visual`, `mundo_continuo`), índices, `arte.md`, `pruebas.md`, `LEEME`, `cobertura.txt`, `docs/niveles/tutorial_04_prompt.md` §5.6

## Conocimiento
- Fichas leídas: `estructura/escenario_tramos.md`, `mecanicas/INDICE.md`
- Fichas actualizadas: las del paso 8

## Decisiones técnicas tomadas al implementar (desviaciones del SPEC marcadas con ⚠)
- Los telones se proyectan con ángulos exactos (esfera, no tangentes de cilindro): las elevaciones del JSON valen tal cual.
- ⚠ **Cabeceo de A y B: +11° (SPEC: +4°).** Con las barras de cine (11 % arriba y abajo) y 43° de vertical, a +4° el borde alto del encuadre llega a ≈ +21° y la luna (+27°) nunca entraba; con +11° entra. Es un `@export` (`cabeceo_ab`).
- ⚠ **Cámara de vista a 2,2 m de alto y 1,6 m detrás (SPEC: 1,6 / 2,0).** Con 1,6 / 2,0 el pretil de la balaustrada (1 m) tapaba hasta −10° y escondía el poblado (−9…−13°).
- ⚠ **Paseo a 3 m/s y asomado esperando a que llegue (tope 5 s).** A su paso de caminar (1,5 m/s) el caballero tardaría ≈ 6 s en recorrer los 5,9 m de z = 9,5 a 3,6, no 1,8 s. `GuionJugador.caminar_a` admite ahora una velocidad (`Panoramica.velocidad_paseo`). El plano dura ≈ 14,6 s en la primera vez (2,4 s de paseo + 12,2 s desde el asomado) y 12,2 s en la repetición.
- ⚠ **C1 con pendiente 0,9 (SPEC: 0,32).** Con 0,32 las copas llegaban hasta el horizonte y tapaban todo el valle; con 0,9 quedan por debajo de −20°.
- Durante el plano también se ocultan los `Arboles*` reales del tramo 4 (SPEC: «si se sigue viendo algo ajeno, se oculta»): enormes en perspectiva.
- Los colores de telones, luna y luces se bajaron: el mapa de tonos filmic de la escena multiplica ≈ 3 veces el brillo de lo `unshaded`. Los sombreadores propios llevan `fog_disabled` (la niebla volumétrica los teñía de azul).
- La cámara de vista se crea al primer plano (no en `_ready`): si entrase al árbol antes que `CamaraIso`, Godot la haría la actual.
- Arranque medido: `NivelTutorial: construido` 4,8 s antes y 4,7 s después (sin cambio).
- Para el CA2: la duración se mide desde el asomado (12,2 s ±0,5 en la prueba).

## Problemas abiertos
- Ninguno técnico. CA4/CA12 los valida Álvaro mirando las fotos y jugando.

## Última sesión
2026-12-21 — implementado y probado `t4_recorrido`; falta la batería `cambios` completa y enseñar las fotos.