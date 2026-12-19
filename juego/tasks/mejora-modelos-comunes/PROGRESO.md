# Progreso — mejora-modelos-comunes

## Pasos
- [x] 1. Medir por piezas (mago negro: 7.194 → con DETALLE 3 = 8.474; lo grande es cuadrícula, no DETALLE)
- [x] 2. Fase 1, mago negro (pendiente de aprobación de Álvaro): 15.816 triángulos (ala 5°/9 aros, túnica 16 pliegues/11 aros, forro, copa SUB 3,
      mangas 24×6, bufanda, runas, collar, engarces del bastón). Hecho: holguras ≥ 0 (suelo_faldon 0,065), .glb, reimportado, fuera de PENDIENTES, prueba_presupuesto en verde; t2_emboscada falló una vez en la batería completa y pasó al repetirla (flaky, ajena)
- [x] 3. Fase 2, esqueletos ×4 (pendiente de aprobación de Álvaro): espada 10.888, arquero 11.134, sin escudo 10.888, mago 11.080; DETALLE 3.5, capa 11×17, cráneo con dientes/pómulos/suturas, costillas curvas, láminas, escudo/espada/arco/carcaj/daga detallados. Holguras sin exceso (capa 1,5 cm más cerca del cuerpo: escudo–capa en atacar_4 −0,7 frente a −1,1 cm de main); .glb copiados, reimportado, fuera de PENDIENTES, unitarias en verde
- [x] 4. Fase 3, hechicero oscuro (pendiente de aprobación de Álvaro): 6.848 → 11.446; DETALLE 3, faldón 20 pliegues×11 aros, mangas 30×6, esclavina 60 puntos, borlas en 4 picos, anillos del bastón; holguras ≥ 0; bastón corregido (el bastón atravesaba la manga derecha): agarre desplazado 3,5 cm hacia fuera y 1,2 cm adelante, guante 1,2 cm, bastón más abierto (-0,4;-0,1;1), puño de manga 0,1 m; .glb copiado, reimportado, fuera de PENDIENTES; unitarias en verde
- [x] 5. Fase 4, aldeanos ×12 (pendiente de aprobación de Álvaro): 10.686–11.864 triángulos; manos muñón (mitón, puño cerrado y pulgar-tocón); DETALLE 3, falda con más filas en herrero/pastora/niño y menos en mercader, 12 `_x_<oficio>` con cosas colgadas; holguras iguales a main salvo ≤0,3 cm en tela–piernas (malla más fina); .glb copiados, reimportado, fuera de PENDIENTES; unitarias en verde
- [ ] 6. Fase 5, Rumes ×3
- [ ] 7. Medir poblado (CA4); LOD solo si falla
- [ ] 8. Actualizar conocimiento
- [ ] 9. Verificación final

## Conocimiento
- Fichas leídas: arte_reglas, arte, docs/aldeano, docs/rumes (parcial), docs/biblia_arte (presupuesto)
- Fichas actualizadas o creadas: (pendiente)

## Decisiones técnicas tomadas al implementar
- `kit.faldon(aros=7)` y `kit.manga(aros=4)`: parámetros opcionales nuevos (defecto = comportamiento anterior) para subir filas sin tocar a los demás.
- Con `kit.DETALLE` solo no basta: las telas con piel (ala, túnica, forro, mangas) son cuadrículas fijas; se suben sus constantes.
- «Accesorios flotantes» del SPEC era solo una idea: se sustituyen por runas en la túnica, collar de huesecillos y engarces del bastón (los flotantes exigirían animarlos en 16 clips).

## Problemas abiertos
- Ninguno.

## Última sesión
2026-12-19 — Fases 1-3 aprobadas; fase 4 hecha y esperando aprobación; siguiente: fase 5 (Rumes).

## Estado al guardar (intermedio)
- Fases 1–5 modeladas, exportadas y reimportadas; `PENDIENTES` ya sin ninguno de los 20 modelos. Rumes: 11.102 / 11.256 / 11.514.
- Pendiente: CA4 (fps y arranque del poblado con 21 vecinos; LOD solo si falla), actualizar fichas y `docs/` (aldeano, rumes, mago negro, esqueleto, hechicero, `arte.md`, `arte_reglas.md`), `pruebas.bat cambios`, SPEC a `implementada`.

## Cierre
- CA4: 80 fps con los 21 vecinos (guion `poblado`, ahora con medida de fps en ventana); arranque 5,3–6,0 s frente a 5,2–5,9 s antes. Sin LOD.
- Fichas y `docs/` al día; SPEC `implementada`.
- `pruebas.bat cambios`: 1 fallo, `tutorial_combate1` («en cuanto está de pie sale «Atacar»»). Falla igual con los `.glb` de `main` (670b62d) puestos: no viene de esta tarea.
