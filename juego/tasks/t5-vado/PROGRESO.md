# Progreso — t5-vado

## Pasos
- [x] 1. `MapaDescenso` (puestos, línea) y unitaria `puestos_del_vado`.
- [x] 2. `EncuentroVado`, `DirectorDisparos.no_tapan`, `apagar()`.
- [x] 3. Cámara de lejos.
- [x] 4. Muerte al agua (`enemigo.gd`), sitio de la llamita (`aparicion_esperanza.gd`, `TramoDescenso.suelo_seguro`).
- [x] 5. Guion `t5_vado` (23/23, estable en 4 tiradas), `cobertura.txt`.
- [x] 6. Capturas del cruce (`arte/previews/tutorial_05/vado/v3/`).
- [x] 7. Documento del nivel y fichas.
- [x] Verificación final: `pruebas.bat cambios` (58 guiones) y repetición de los afectados.

Archivos nuevos: `juego/scripts/escenario/encuentro_vado.gd`, `juego/pruebas/guiones/t5_vado.gd`.

## Conocimiento
- Fichas leídas: enemigos, proyectiles, vida_muerte_reaparicion, escenario_tramos, personajes, combate, pruebas.
- Fichas actualizadas: enemigos (+ índice), proyectiles, vida_muerte_reaparicion, escenario_tramos, pruebas, `pruebas/LEEME.md`.

## Decisiones técnicas tomadas al implementar
- `jugador.gd` no se toca: en `BLOQUEADO`, `esta_vivo()` es falso y ya no recibe golpes (el guion lo comprueba).
- En vez de `exige_linea`, `DirectorDisparos.no_tapan`: solo se ignora al del escudo. Sin línea ninguna, M1 mataba a M2.
- La línea del combate es «en `t5_vado` y z ≤ 76», sin trigger aparte.
- `TramoDescenso.suelo_seguro()` veta además lo no pisable a ≤ 6 m del vado: la llamita caía en el cauce, inalcanzable.

## Comportamiento a validar jugando
- Al pasar corriendo junto a M2, una bola de M1 puede matarlo (fuego amigo, como en el resto del juego).

## Problemas abiertos
- `tutorial_combate1` falla 1 comprobación (aviso «Fija al enemigo»); falla igual con los scripts del juego de la base (9313be1).
- `esperanza_enemigos` falló 2 en la batería y pasa 70/70 solo: intermitente con carga.
- `main` ha avanzado (`t5-titulo-caido` fusionada): puede haber choques al guardar.

## Última sesión
2026-12-22 — implementado y cerrado, con la cámara desplazada hacia los magos. Siguiente: `/game-commit t5-vado`.