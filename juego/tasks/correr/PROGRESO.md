# Progreso — correr

## Pasos
- [x] 1. Pulsación corta o mantener — archivos: nuevo `scripts/personajes/pulsacion_esquivar.gd` (pura); `jugador.gd`
  (`esquivar`, la voltereta se carga al soltar en `_leer_botones`; descartada con `_t_sin_entrada`) — pruebas:
  `prueba_pulsacion_esquivar` (4 casos), validada con el umbral a 0. `estrategia`, `recorrido` y `tutorial_limites` en verde.
- [x] 2. Carrera con los clips actuales — archivos: nuevo `scripts/personajes/carrera.gd` (componente); `jugador.gd`
  (`carrera`, velocidad máxima en `_estado_libre`, fijado sin girar corriendo, proporción del salto, `parar()` fuera de
  LIBRE) — pruebas: guion nuevo `carrera` (CA1–CA5, 13 comprobaciones). Validadas rompiendo: factor 1,0; sin cortar con la
  guardia; sin proporción en el salto (la distancia no lo cazaba: el control en el aire lleva a 3,8 m/s enseguida; se
  añadió la velocidad al despegar); corriendo mirando al fijado.
- [x] 3. Clip `esprintar` — archivos: `animaciones_v3.py` (`esprintar()`, 12 fotogramas, inclinado 22°, VIENTO 6,5; solo
  el caballero), `animador.gd` (tercer punto 2,0 de la mezcla de marcha si el modelo trae el clip; `cambiar_velocidades`
  con la velocidad de carrera; zancada hasta 2,4 m; `marcha` de solo lectura) — holguras: escudo–yelmo 2,3; hoja–cuerpo
  5,7; hoja–suelo 19,0; escudo–capa 9,9; con la túnica todo ≥ 0 salvo tela–piernas −3,4 y caída–bota −0,4 (ver
  «Problemas abiertos») — pruebas: `carrera` comprueba que se ve `esprintar` (coraza y túnica); validada quitando el punto.
  Hojas: `arte/previews/caballero/esprintar_hoja.png`, `correr_perfil.png`.
- [x] 4. Clip `ataque_carrera` — archivos: `animaciones_v3.py` (`ataque_carrera()`, 20 fotogramas, impacto en el 6;
  zancadas cortas para que la bota no asome por la túnica), `comprobar_choques.py` (par nuevo escudo–capa, con la capa ya
  deformada) — holguras (todas ≥ 0): escudo–yelmo 4,6; hoja–cuerpo 3,1; hoja–suelo 8,7; escudo–capa 3,1; túnica:
  tela–piernas 0,3, mangas–cara 1,7, caída–piernas 3,2. Hoja: `arte/previews/caballero/ataque_carrera_hoja.png`,
  `correr_perfil.png` (perfil, fila de abajo). `.glb` exportado, copiado a `juego/arte/caballero/` e importado.
- [x] 5. Estocada en carrera — archivos: `carrera.gd` (constantes de la estocada, `puede_estocada`, `empezar_estocada`,
  `estado_estocada`, `golpe_estocada`), `jugador.gd` (estado `ESTOCADA`, `CLIPS_ACCION`, `en_recuperacion`, rama de la
  espada en `_estado_libre`; corriendo, la dirección a plena intensidad), `golpe.gd` (`rompe_guardia`, `GUARDIA_ROTA`),
  `esqueleto.gd` (`_romper_guardia`, `T_GUARDIA_ROTA`) — pruebas: guion `carrera` CA6–CA9 (+ stick a 0,4), 26
  comprobaciones. Validadas rompiendo: `t_min_carrera` 0; zona centrada en el caballero (le da al de detrás); sin
  `rompe_guardia` (rebota y no aturde); cancelable desde el impacto; sin empuje; corriendo con la dirección analógica.
- [x] 6. Chuleta y documentación — `interfaz.gd`, `juego/README.md` (controles y mecánica), `docs/caballero.md` (clips),
  `docs/esqueleto.md`, `pruebas/LEEME.md` (fila `carrera`), `CLAUDE.md`.
- [x] 7. Verificación final — `pruebas.bat` completo: 0 fallos (153 s). CA1–CA10 y CA13 marcados; CA11 y CA12 para
  Álvaro. Capturas del juego: `arte/previews/caballero/correr_juego/`. Chuleta acortada (la línea del mando se salía).

## Decisiones técnicas tomadas al implementar
- La espada pide la coraza (y el bastón, la túnica): con la túnica no hay estocada en carrera. Las holguras de
  `ataque_carrera` con la túnica se dejan ≥ 0 igualmente (el muñeco es el mismo).
- La estocada vive en `Carrera` (componente) y usa ayudas internas del Jugador (`_aplicar_golpe`, `_golpe_espada`,
  búferes), como el resto del ataque; el Jugador solo añade el estado `ESTOCADA`.
- Corriendo, la velocidad no depende de cuánto se incline el stick (ni de Ctrl): «gana correr» del SPEC.
- Un esqueleto alcanzado por la estocada con la guardia alzada devuelve `Golpe.GUARDIA_ROTA` (nuevo): cuenta como
  acierto para la parada de impacto, sin rebote.
- El botón cuenta como pulsado también si está «recién pulsado»: una pulsación más corta que un fotograma de física
  (la del piloto, o un toque muy rápido) no se perdía antes y no debe perderse ahora.

## Problemas abiertos
- `esprintar` con la túnica: tela–piernas −3,4 cm (fotograma 1) y caída–bota −0,4 cm (fotograma 7). Es la misma causa que
  la excepción aceptada en `correr` (−3,2): la túnica va fija al cinturón y la punta de la bota sube hasta la cintura.
  Acortar la zancada (55° → 42°) no lo arregla (−3,3). Se pide a Álvaro que la acepte como la de `correr`.

## Última sesión
2026-12-09 — implementada. Pendiente de Álvaro: CA11 (se lee bien jugando), CA12 (la voltereta se siente igual) y
aceptar la excepción de la túnica en `esprintar`.
