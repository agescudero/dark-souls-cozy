# Progreso — t4-sala-sello

## Pasos
- [x] 1. Estado y textos — `estado_juego.gd` (3 indicadores), `textos.csv` (`t4_abrir`, `t4_puerta_sellada`) — prueba: `prueba_jefe` (reinicio)
- [x] 2. `PuertaDrazga`: `abrir_con_atascos`, `estremecer`, pieza grande, `progreso()` puro — pruebas: `prueba_jefe` (`apertura_*`), `t2_foso_devolver`
- [x] 3. `SelloPuerta`, `HiloLuz`, seis sonidos en `sonidos.gd`
- [x] 4. `CristalDrazgo.fijado_alguna_vez`; `CamaraIso.enfocar(.., peso)`
- [x] 5. `DecoradoSello`: `pedestal_alto` y `puerta_losa_grande` del kit
- [x] 6. `SalaSello` + `PistaSello` (unitaria `prueba_jefe`, `sello_*`)
- [x] 7. Avances «sala_sello»/«mirador» con túnica y bastón puestos; `mirador` rompe los dos cristales (`SalaSello.abrir_ya`)
- [x] 8. Guion `t4_sala_sello` (4 pasadas, 57 comprobaciones); validado rompiendo a propósito: sin `intensificar`, sin `estremecer`, sin anillo vedado y sin atascos → 8 fallos
- [x] 9. GIF de la apertura (`apertura_puerta.gif`, fuera del repo por tamaño: 19 MB; ver el informe)
- [ ] 10. `pruebas.bat cambios` en verde
- [x] 11. Conocimiento (fichas)

## Conocimiento
- Fichas leídas: cristal_drazgo, camara_y_fijado (parte), escenario_tramos (tramo 4, PuertaDrazga), nucleo, mundo_continuo.
- Fichas actualizadas o creadas: `estructura/escenario_tramos.md` (PuertaDrazga, SalaSello, SelloPuerta/HiloLuz, PistaSello, DecoradoSello, TramoSello), `estructura/nucleo.md`, `estructura/pruebas.md`, `juego/pruebas/LEEME.md`, `estructura/INDICE.md`, `mecanicas/cristal_drazgo.md`, `mecanicas/camara_y_fijado.md`, `mecanicas/mundo_continuo.md`, `mecanicas/INDICE.md`.

## Decisiones técnicas tomadas al implementar
- `PuertaDrazga.losa` sigue siendo un `MeshInstance3D` (sin malla): en la grande envuelve a la `Losa` de la pieza del kit, así `t2_atmosfera` y `t4_limites` la leen igual.
- Los nodos de la pieza grande se buscan con `find_child` (cuelgan del modelo del `.glb`, no de la raíz de la pieza).
- El progreso del hundimiento es una función estática pura (`PuertaDrazga.progreso`), movida en `_process` (no con tween) para que se pare en los atascos y la pruebe una unitaria.
- `SelloPuerta`: las mitades comparten origen (el centro del sello), así que el guion mide su lado por la caja de sus mallas. Cada mitad duplica el material del kit (es compartido por todos).
- Sin fijar nada hace falta el anillo vedado: se copió el de `MuestraCristal` (4 cajas de capa `LIMITES` por plinto).
- Si se recarga con los dos cristales rotos pero la puerta sin abrir (a mitad de la apertura), la sala nace abierta (si no, quedaría sellada para siempre).
- Para probar en ventana: `--resolution 640x360` hace que los fotogramas del GIF salgan a ≈ 13 por segundo (a 1280×720 la lectura de la imagen los deja a ≈ 9).

## Problemas abiertos
- El GIF no está en el repo (19 MB): `C:\Users\agesc\AppData\Local\Temp\claude\s\859981568550\scratchpad\apertura_puerta.gif`.

## Última sesión
2026-12-21 — implementado; falta la batería `pruebas.bat cambios` y el cierre.
