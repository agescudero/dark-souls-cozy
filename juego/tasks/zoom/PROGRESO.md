# Progreso — zoom

## Pasos
- [x] 1. Acciones `zoom_cerca` / `zoom_lejos` (Re Pág / Av Pág, rueda, stick derecho ↑ ↓ con zona muerta 0,5) en `Controles`, y `Controles.derecho_vertical()` (eje dominante) — archivos: `scripts/nucleo/controles.gd`, `pruebas/unitarias/prueba_proyecto.gd` — validado quitando la tecla de `zoom_lejos`.
- [x] 2. `CamaraIso`: enum `Zoom` (CERCA, NORMAL, LEJOS), `nivel`, `encuadre()`, `acercar()` / `alejar()`, transición exponencial (`RAPIDEZ_ZOOM` 7,5/s ≈ 95 % en 0,4 s) de `size` e `inclinacion_actual`, modo `manual` — archivos: `scripts/escenario/camara_iso.gd`, `pruebas/guiones/trono.gd` (activa `manual`).
- [x] 3. `Fijador`: eje dominante al cambiar de fijado; `radio_refijar()` con `cam.tamano` (encuadre normal) — archivo: `scripts/personajes/fijador.gd`.
- [x] 4. Guion `zoom` (31 comprobaciones) y capturas en `arte/previews/zoom/` — validado rompiendo extremos, «recién pulsado», eje dominante (fijador y cámara), radio, pausa, transición y lectura de la rueda.
- [x] 5. Ayuda en pantalla (`interfaz.gd`) y documentación (`juego/README.md`, `CLAUDE.md`, `juego/pruebas/LEEME.md`).
- [x] 6. `pruebas.bat` completo en verde.

## Decisiones técnicas tomadas al implementar
- El enum se llama `CamaraIso.Zoom` y no `Nivel`: `Nivel` ya es la clase global del escenario.
- La rueda del ratón no queda «recién pulsada» para `Input.is_action_just_pressed` (pulsa y suelta en el mismo instante): se lee en `_unhandled_input` de la cámara, solo para `InputEventMouseButton`. Teclas y stick, por estado en `_process`.
- El guion `zoom` empieza en la zona de inicio: en las ruinas los esqueletos mataban a veces al caballero durante la primera parte y la prueba de fijado fallaba de forma intermitente. Para probar el eje dominante se congelan los esqueletos (`PROCESS_MODE_DISABLED`, siguen en el grupo) y se fija directamente al más cercano.

## Problemas abiertos
- Ninguno. Falta CA12 (Álvaro jugando).

## Última sesión
2026-12-08 — terminada; falta la validación de Álvaro.
