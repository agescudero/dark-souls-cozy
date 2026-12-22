# Progreso — t5-zarzal

## Pasos
- [x] 1. Traer `main` con `t5-tabas-vigia`.
- [x] 2. `Zarza` y las tres del claro — `zarza.gd`, `zarzal_descenso.gd`, `bola_fuego.gd` (`_explotar_hostil`).
- [x] 3. Dormidos — `zarzal_descenso.gd`, `Enemigo.morir_asomando()`; `t5_zarzas` (y `t5_vigia` cuenta sus siluetas).
- [x] 4. `TablonesPodridos`, `tablones_descenso`, sonidos.
- [x] 5. Vasijas y llamita del hoyo; guion `t5_tablones`.
- [x] 6. Capturas (sin GIF).
- [x] 7. Conocimiento (también `enemigos`, `vista_arcana`, `personajes`).

## Conocimiento
- Fichas actualizadas o creadas: `mecanicas/zarzas_y_tablones` (nueva), índice, `estructura/escenario_tramos`,
  `estructura/pruebas`, `juego/pruebas/LEEME.md`.

## Decisiones técnicas tomadas al implementar
- La zarza atravesable va en `Capas.CRISTALES`; la del rincón, además, `LIMITES`.
- Una bola lanzada desde dentro prende la zarza por proximidad (`Zarza._physics_process`).
- `TramoDescenso.apagar()` retira todo el zarzal (hoyo abierto y paso libre para los otros guiones).
- En los guiones hay que dar las piezas con `equipo.obtener()` antes de equiparlas.
- Gancho para los dormidos: señal `Zarza.prendida`.

## Última sesión
2026-12-22 — implementada entera. Batería completa: un fallo esperado en `t5_vigia` (siluetas), corregido y pasado aparte;
después, `t5_zarzas`, `t5_tablones` y unitarias en verde. Sin commit.
