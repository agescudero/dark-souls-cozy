# Progreso — estatua-elanda-variantes

## Pasos
- [x] 1. Referencia de la original (huella y capturas) — `juego/utilidades/hoja_estatuas.gd`
- [x] 2. Parámetro de variante — `arte/escenario/estatua_diosa/estatua_diosa_v1.py`
- [x] 3. `musgo` y `rota` — `variantes_estatua.py`, los dos `.glb`
- [x] 4. Sombreador, clases y escenas — `piedra_tallada.gdshader`, `estatua_diosa.gd`, `estatua_rota.gd`, 2 `.tscn`
- [x] 5. Unitaria — `prueba_estatua_diosa` (`musgo`, `rota`, `rota_sin_trozos`); rota a propósito (musgo en el rostro,
  trozo renombrado, clave de `Recursos` compartida)
- [x] 6. Hoja de vistas — `arte/previews/estatua_diosa/variantes/hoja.png` — **falta el visto bueno de Álvaro**
- [x] 7. Conocimiento y documentos
- [x] Verificación final: `pruebas.bat` en verde (0 fallos, 436 s)

## Conocimiento
- Fichas leídas: `arte_reglas`, `arte`, `escenario_objetos`, `acabado_visual`, `pruebas`.
- Fichas actualizadas: `arte`, `escenario_objetos`, `escenas`, `pruebas`, `herramientas`, `documentacion`,
  `acabado_visual` y los dos índices; `docs/estatua_diosa.md`, `docs/biblia_arte.md`, `tutorial_02_prompt.md` §5.6.

## Decisiones técnicas tomadas al implementar
- Trozos sin musgo por altura (`musgo_hasta = -10`): en el suelo les habría cubierto la cara.
- Musgo pintado a manchas (ruido fino): liso parecía pintura.
- Rotura con triangulación irregular, escalones bruscos (1,70–1,89 m) y la mella hacia la cámara; llega hasta las
  tiras del faldellín (por dentro dejaba una rendija y parecía hueca). El cinturón se va con la mitad de arriba.

## Problemas abiertos
- De noche, en el estudio de capturas, la figura queda casi negra (también la original): revisar en `t2-atmosfera`.

## Última sesión
2026-12-14 — terminada. Falta que Álvaro apruebe la hoja y `/game-commit estatua-elanda-variantes`.

## 2026-12-15 — cambios tras ver la primera hoja
- [x] `musgo` invadida (`naturaleza_estatua.py`, 19.712 triángulos, límite 22.000) y `rota` con corte en diagonal
  (pecho y brazo alto en pie; cae el brazo bajo; 8.150). Sustituye a lo dicho arriba sobre el corte por la cintura.
- Pruebas nuevas rotas a propósito (planta en la cara, llama en el brazo equivocado). `pruebas.bat`: 0 fallos (425 s).
  La original, idéntica (huella, `.glb` y píxeles).
- Visto bueno de Álvaro a la hoja (2026-12-15).
