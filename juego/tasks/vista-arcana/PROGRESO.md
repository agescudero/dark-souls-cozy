# Progreso — vista-arcana

## Pasos
- [x] 1. Reglas puras y unitaria — `reglas_arcano.gd`, `prueba_arcano.gd`
- [x] 2. `EstadoJuego.vista_arcana_vista` y sonidos — `estado_juego.gd`, `sonidos.gd`, `prueba_estado.gd`
- [x] 3. Sombreador y `ConjuntoArcano` — `arcano.gdshader`, `conjunto_arcano.gd`
- [x] 4. Negación — `jugador.gd`, `cambio_atuendo.gd`, `interfaz.gd`, `efectos.gd`
- [x] 5. Datos `ARCANO_*` — `mapa_camara.gd` (falta su unitaria en `prueba_mapas_camara_sello`)
- [x] 6. `ArcanoCamara` — `arcano_camara.gd`, `tramo_camara.gd`, `decorado_camara.gd` (el pretil sale de `MUROS`)
- [x] 7. Límites — `tramo.gd` (`caja_paso`, `paso_limites`), `constructor_terreno.gd`, tapón
- [x] 8. Activación y recarga — `derrota_mago.gd`, `nivel_tutorial.gd` (avances)
- [x] 9. Árboles y esparcido — `tramo_camara.gd`
- [x] 10. Deriva de cámara — `arcano_camara.gd`
- [x] 11. Guion `vista_arcana` (58 comprobaciones en verde) y `cobertura.txt`; `arranque.gd` (prefijo `vista_arcana` = tutorial)
- [x] 12. GIF de la revelación — `recursos/revelacion.gif`
- [x] 13. Conocimiento (`prueba_salud` en verde)

## Conocimiento
- Fichas leídas: equipo, objetos_y_oro, curacion_y_esperanza, escenario_tramos, pruebas (mecánicas y estructura)
- Fichas actualizadas o creadas: `mecanicas/vista_arcana.md` (nueva) + índice, equipo, objetos_y_oro, curacion_y_esperanza, mundo_continuo, jefe_mago_negro; estructura: escenario_tramos, jugador, nucleo, arte, pruebas, índice; `juego/pruebas/LEEME.md`

## Decisiones técnicas tomadas al implementar
- `activo` falso deja `SIN_TUNICA` existiendo (el pretil es el muro de siempre).
- El suelo del puente nace en x = 28,0 (borde de la cámara), no en 28,5.
- Apagar `contenido.process_mode` saca a los cuerpos del espacio físico sin tocar su estado.
- El «paso» de los límites es un gancho nuevo del tramo (descartado `hueco()`: quita malla y suelo).
- El emisor del zumbido se para con `stop()` (con `stream_paused` el autoplay lo desbloquea).
- Prefijo `vista_arcana` añadido a `Arranque.PREFIJOS_TUTORIAL`.
- Avances «tras_mago», «sala_sello» y «mirador» activan la vista (la bandera `mago_negro_vencido` se pone después de crear el tramo).

## Mutaciones (CA: validar rompiendo el código)
Ver el resultado final en la conversación; se probaron M1–M6.

## Problemas abiertos
-

## Última sesión
2026-12-21 — guion en verde; faltan mutaciones, unitaria de datos, `pruebas.bat cambios`, fotos y GIF.
