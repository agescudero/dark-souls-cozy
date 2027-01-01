# Progreso — zonas-magicas

## Pasos
- [x] 1. Parpadeo: reproducido y arreglado — `vista_arcana_base.gd` (`ALZADO_LOSA`) — pruebas: `vista_arcana` (losa sobre el suelo)
- [x] 2. Cinemática y mensaje — `arcano_camara.gd`, `textos.csv` y `textos.es.translation` — pruebas: `vista_arcana`
- [x] 3. Guiones y capturas — `t4_cristal_pila.gd` espera a recuperar el control; `recursos/` (GIF, cinemática, boca antes y después)
- [x] 4. Conocimiento
- [x] Verificación final: `pruebas.bat cambios t3 t4 vista_arcana t5_isla`, 0 fallos

## Conocimiento
- Fichas leídas: mecanicas/vista_arcana, mecanicas/tutorial
- Fichas actualizadas: mecanicas/vista_arcana, mecanicas/INDICE, estructura/pruebas, estructura/escenario_tramos; juego/pruebas/LEEME.md

## Decisiones técnicas tomadas al implementar
- La cinemática espera a que el caballero esté `LIBRE` y en el suelo: quitar el control al instante cortaba el cambio de atuendo.
- Un texto nuevo necesita reimportar (`--import`) para regenerar `textos.es.translation`; el guion comprueba la frase, no la clave.

## Problemas abiertos
- Si se pausa durante la cinemática, el mensaje se consume en la pausa (como todos los mensajes narrativos).
- La isla del tramo 5 comparte el alzado de 1,5 cm: pasa `t5_isla`, no se ha mirado a ojo.

## Última sesión
2027-01-01 — terminada; falta que Álvaro la pruebe y `/game-commit zonas-magicas`.
