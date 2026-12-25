# Progreso — rendimiento-base

## Pasos
- [x] 1. Medidor y validación de las marcas — `pruebas/piloto/medidor.gd`; 3 ms de espera: proceso +2,96, física/tic +2,99
- [x] 2. Dos guiones, cinco puntos, seis variantes — `guiones/base_rendimiento.gd`, `tutorial_base_rendimiento.gd`; fotos vistas
- [x] 3. Resumen, unitaria y lanzador — `pruebas/rendimiento/`, `unitarias/prueba_rendimiento.gd` (validada rompiendo), `rendimiento.bat`
- [x] 4. Plantillas y `export_presets.cfg` — ensayo completo correcto; la panorámica exportada igual que la del editor
- [ ] 5. Tanda oficial: **Álvaro cierra Godot** y se lanza `rendimiento.bat` (≈ 40 min)
- [ ] 6. `recursos/informe.md` revisado y conclusión sobre los personajes. Parar ahí
- [x] 7. Conocimiento
- [ ] Verificación final (criterios CA2, CA3, CA4 y CA6 dependen de la tanda)

## Conocimiento
- Fichas leídas: `estructura/pruebas.md`, `estructura/herramientas.md`, `estructura/personajes.md`.
- Fichas actualizadas: `pruebas.md`, `herramientas.md`, `estructura/INDICE.md` (palabras clave), `juego/pruebas/LEEME.md`.

## Decisiones técnicas tomadas al implementar
- `medidor.gd` es la base de los dos guiones (extiende `piloto.gd`); las marcas son señales (`process_frame`,
  `physics_frame`, `frame_pre_draw`), sin nodos extra.
- `prueba_salud.nadie_mira_el_reloj_del_pc` admite `medidor.gd`: mide tiempo real.
- Una pasada de calentamiento sin contar, para llenar la caché de sombreadores.
- Sin ventana, los guiones solo comprueban que cada punto se monta.

## Problemas abiertos
- En la foto de la panorámica (vista a la derecha) hay un tronco sobre la balaustrada, igual en editor y exportado:
  preguntar a Álvaro si es a propósito. No es de esta tarea.

## Última sesión
2026-12-24 — primera tanda no válida (caballero vulnerable en la cámara; p99 > 10 % en aldea y cámara). Corregido
(`medidor.gd` repone la invulnerabilidad e invalida si pierde vida; ventanas de 30 s). Falta repetir la tanda con Godot
cerrado.

2026-12-25 — segunda tanda hecha; `recursos/informe.md` con conclusión. `pruebas.bat cambios` en verde. Solo queda CA3
(p99 de cámara y ejército-editor) y CA6 (Álvaro ve las fotos). Álvaro acepta el p99: **implementada**. Siguiente:
`/game-commit rendimiento-base`.
