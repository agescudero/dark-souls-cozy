# Progreso — esqueletos-segunda-mitad-descenso

## Pasos
- [x] 1. Cuña delante y aviso — `cuna_tronco.gd`, `tronco_rodante.gd`, `muro_escudos.gd` — `t5_muro_tronco`
- [x] 2. Mago del muro — `muro_escudos.gd`, `mapa_descenso.gd` — `t5_muro_senda`
- [x] 3. Ejército a 16 — `ejercito.gd`, `mapa_descenso.gd` — `t5_ejercito_*`, `prueba_formacion_marcha`
- [x] 4. Cerco — `tactica_cerco.gd` (nuevo), `ejercito.gd`, `esqueleto.gd` — unitaria y `t5_ejercito_espada`
- [x] 5. Dos atacantes — `esqueleto.gd` — unitaria y `t5_ejercito_espada`
- [x] 6. Rendimiento — `presupuesto.gd`: ejercito 450 → 650 (512 medidas, p99 12,2 ms)
- [x] 7. Doc del nivel y fichas y capturas
- [x] Verificación final: `pruebas.bat cambios t5.explanada t5.muro t5.terraplen`, 29 guiones, 0 fallos

## Conocimiento
- Fichas leídas: enemigos, troncos_rodantes, personajes, escenario_tramos, pruebas, arte_reglas.
- Actualizadas: enemigos, troncos_rodantes, personajes, escenario_tramos, escenario_objetos, pruebas,
  `juego/pruebas/LEEME.md`, `docs/niveles/tutorial_05_prompt.md`.

## Decisiones técnicas tomadas al implementar
- `CunaTronco.solo_de_frente`: la espada alcanzaba la cuña por encima del tronco desde detrás; el choque asoma por el
  sur para que la bola de fuego no dé antes en el tronco.
- Alas a ±100/123/147/170° (el SPEC decía 175: las dos puntas se habrían pisado detrás).
- Marcha: giro 25°/s (antes 40) y `VEL_PUESTO` 4 m/s; con 9 m de frente las puntas no llegaban a su puesto.
- Hueco mínimo entre soldados 0,8 m (antes 0,65): con 16 se metían unos en otros.
- Centro del ejército en (46, 88), un metro más al sur, para no pisar el caído.
- La gracia de 0,9 s del caballero: el segundo tajo (0,5 s después) solo hiere si el primero se paró o se esquivó.
- `t5_muro_fuego` quita al mago (su bola corta el conjuro); el resto de guiones del muro lo conservan.

## Problemas abiertos
- (Ninguno.)

## Última sesión
2026-12-27 — implementada; pendiente de que Álvaro lo juegue y de `/game-commit`.
