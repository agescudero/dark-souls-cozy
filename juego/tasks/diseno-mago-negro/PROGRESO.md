# Progreso — diseno-mago-negro

## Pasos
- [x] 1. Modelo quieto — aprobado por Álvaro el 2026-12-12 («Está todo bien») con un cambio ya aplicado: cara de madera negra y ropa con más textura de tela — `arte/personajes/mago_negro/mago_negro_v1.py`, `arte/kit/kit.py`
- [x] 2. Integrado en `animaciones_v3.py`: `reposo`, `caminar`, `correr` — `arte/personajes/mago_negro/clips_mago_negro.py`
- [x] 3. `elevarse`, los cinco `flotar*`, `posarse`
- [x] 4. `lanzar`, `conjuro_grande`, `recibir_dano`, `aturdido`, `reir`
- [x] 5. `derrota` y `sombrero_caido_v1.glb`
- [x] 6. Holguras (todas ≥ 0) y hojas de fotogramas — clips aprobados por Álvaro («Todo bien»)
- [x] 7. Copia, importación, `TELAS`, unitaria (validada: sin `posarse`, piernas sin recoger, sombrero a 10 cm → falla cada caso) y captura `en_la_demo.png`
- [x] 8. Conocimiento al día
- [x] 9. `pruebas.bat` completo en verde (0 fallos, 278 s)

## Conocimiento
- Fichas leídas: `arte`, `arte_reglas`, `herramientas`; `docs/hechicero_oscuro.md`, `docs/mago_enemigo.md`, `docs/hechicero.md`.
- Actualizadas: `INDICE`, `arte`, `arte_reglas`, `documentacion`, `pruebas`; `docs/mago_negro.md` (nueva), `docs/biblia_arte.md`, `docs/mago_enemigo.md`.

## Cambios respecto al SPEC
- Cara de ébano barnizado en vez de hueco sin luz (lo pidió Álvaro: deben parecer juguetes). Telas con trama basta propia.
- El sombrero de la derrota es el de siempre (su pivote se fija en el mundo mientras el cuerpo encoge), no una copia
  `sombrero_suelto`. CA7 se comprueba así: cuerpo a escala < 0,1 al final y sombrero siempre a tamaño 1.
- El sombrero se traga también el bastón. En `correr` no se sujeta el sombrero: el brazo no llega.
- Los clips viven en su propio archivo, no en `animaciones_v3.py`.

## Decisiones técnicas tomadas al implementar
- `kit.tube(estable=True)` (opcional): la sección no gira en curvas cerradas (bufanda y copa salían retorcidas).
- Al exportar, solo este personaje conserva las pistas constantes (`export_optimize_animation_keep_anim_object`): sin
  ello se perdía la escala de las piernas recogidas y en vuelo se veían las botas. Lo cazó la unitaria.
- El cuerpo encoge menos de ×1,5 por fotograma y con una clave por fotograma: si no, el sombrero (que compensa la escala
  de su padre) se hinchaba un 11 % entre claves. También lo cazó la unitaria.
- La encorvadura va en la pose de reposo, no en los clips. Amuletos sin muelles propios.
- Triángulos: 7.194 (límite 8.000).
- CA10: las poses de los 38 clips de rey, hechicero oscuro, mago enemigo, mago y caballero son idénticas a las de `main`.

## Problemas abiertos
- **Para la tarea de la pelea (recogido en `docs/mago_negro.md`):** si tras `derrota` se reutiliza el muñeco
  (reaparece, otro clip), llamar a `reset_physics_interpolation()` en él al cambiar. El proyecto interpola las escalas
  por separado (cuerpo ×0,08, sombrero ×12,5) y, al saltar de golpe, el sombrero sale gigante un instante.
  Reproduciendo `flotar` → `derrota` de corrido no pasa (comprobado a 60 fps).
- Python y Node no están instalados en el PC: para editar por script, el Python de Blender (`5.3/python/bin/python.exe`).

## Última sesión
2026-12-12 — tarea terminada. Siguiente: `/game-commit diseno-mago-negro`.
