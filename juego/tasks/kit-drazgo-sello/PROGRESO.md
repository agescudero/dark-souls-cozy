# Progreso — kit-drazgo-sello

## Pasos
- [x] 1. `leer_motivo(id, fichero)` y `docs/niveles/tutorial_04_relieve.json` — archivos: `tallas.py`, el JSON
- [x] 2. `sello.py`: cristal y pedestal — 228 y 1.888 triángulos
- [x] 3. `puerta_losa_grande` — 2.386 triángulos (tope 2.500); `fundir(nombre, nodos)` en `poblado_rume_v1.py`
- [x] 4. `relieve_baston` — 399 triángulos en total (tope 1.500)
- [x] 5. balaustradas — 916 / 564 / 352
- [x] 6. `.glb` exportados, copiados a `juego/arte/drazgo/` e importados (con `importar_personaje.gd`), `hoja_sello.png`
- [x] 7. `KitDrazgo` (`PIEZAS`, `CRISTALES`, `ChoqueLosa`, `centrado`) y `prueba_kit_drazgo` (rotas a propósito: cristal
  blanco, radio de la columna y alto de la losa; las tres fallaron y se restauró el código)
- [x] 8. Muestra: rincón del sello y fotos (`arte/previews/drazgo/muestra/16..20_*.png`)
- [ ] 9. Enseñar a Álvaro la hoja de vistas y el relieve en la muestra; ajustar con su feedback
- [x] 10. Conocimiento (fichas) — pendiente solo `pruebas.bat cambios` final

## Conocimiento
- Fichas leídas: arte_reglas, arte, escenario_objetos, pruebas, `docs/drazgos.md`, `tutorial_04_prompt` §1/⑥/⑦/5.4/5.5
- Fichas actualizadas: `arte.md` (sello.py, hoja_sello, fundir con nodos), `escenario_objetos.md` (39 piezas, `CRISTALES`,
  `ChoqueLosa`, rincón del sello), `pruebas.md` y `juego/pruebas/LEEME.md` (unitaria y guion), `docs/drazgos.md`

## Decisiones técnicas tomadas al implementar
- `fundir()` de `poblado_rume_v1.py` gana el parámetro opcional `nodos` (no cambia nada si no se usa) para sacar partes
  separables de una misma pieza; la puerta usa la propiedad de objeto `nodo`.
- El sello es una **runa orca** (decidido por Álvaro tras ver el primero, demasiado simple): aro de cinco espinas en gancho por mitad y un tridente de colmillos con púas y garra sobre un eje en punta; sin bisel, por triángulos (puerta: 2.162). El del relieve es la misma runa en pequeño.
- Losa de la puerta con un **campo liso** de 2,2 × 2,1 m para el sello en vez de un rehundido circular.
- `CentroSello` cuelga de la raíz, no de la losa.
- `balaustrada_caida_2` con planta de 2 × 0,7 m (los escombros no cabían en 0,5) y `balaustrada_huecos_2` con un hueco de
  0,8 m (con 0,6 el caballero no cabía por él).
- `prueba_kit_drazgo`: `_caja_en()` mide las mallas en el marco de la pieza (los nodos del sello cuelgan desplazados);
  `centrado` exime del «apoya en el suelo»; `CUERPOS` para la puerta (dos cuerpos de choque).
- Muestra: el límite este del rincón de la cámara (x = 42,5) se sustituye por el suelo y los límites del rincón del sello.
- Foto del relieve: el caballero a su derecha y a 3 m de la cara (como al subir los peldaños), no delante.

## Problemas abiertos
- **Legibilidad del relieve en Godot** (criterio de Álvaro): en la cámara del juego se lee peor que en la maqueta de
  Blender (la piedra de noche lo oscurece). Opciones, que decide Álvaro: subir los salientes del JSON (4/8/12 → 6/12/18 cm) o
  engrosar el bastón y el trazo.
- El trazo del relieve sigue algo rígido.

## Última sesión
2026-12-20 — todo hecho salvo el visto bueno de Álvaro y la batería `pruebas.bat cambios` final.
