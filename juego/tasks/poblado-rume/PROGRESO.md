# Progreso — poblado-rume

## Pasos
- [x] 1. Greybox jugable — archivos: `nivel.gd`, `decorado.gd`, `poblado_rume.gd` (nuevo), `demo.tscn` — pruebas: guion `poblado_rume` (nuevo), `prueba_zonas_pobladas`, `prueba_suelos_demo` — **planta aprobada por Álvaro**
- [x] 2. `PenumbraRume` — archivos: `penumbra_rume.gd` (nuevo), `demo.tscn` — pruebas: `prueba_penumbra_rume` (nueva), guion `poblado_rume` (`_luz()`)
- [x] 3. Piezas en Blender — archivos: `arte/escenario/poblado_rume/poblado_rume_v1.py` (nuevo) — vistas en `arte/previews/poblado_rume/` — **piezas aprobadas por Álvaro**
- [x] 4. Piezas en el juego — archivos: `juego/arte/poblado_rume/` (nuevo), `raiz.gdshader` (nuevo), `poblado_rume.gd`, `penumbra_rume.gd`
- [x] 5. Rumes trasladados — archivos: `demo.tscn`; sus pruebas pasan del guion `trono` al `poblado_rume`
- [x] 6. Capturas (`arte/previews/poblado_rume/juego/`) y rendimiento: 190 fps — **conjunto aprobado por Álvaro**
- [x] 7. Actualizar el conocimiento
- [x] 8. Verificación final: batería completa, 0 fallos (298 s)
- [x] 9. Añadido de Álvaro: savia con latido y copos — archivos: `raiz.gdshader`, `poblado_rume.gd`, `atmosfera_tutorial.gd` (`_quad` → `quad`, compartido) — **aprobado por Álvaro**

## Conocimiento
- Fichas leídas: niveles_demo, acabado_visual, npc, escenario_niveles, escenas, arte, arte_reglas, pruebas, herramientas; `docs/rumes.md`.
- Fichas actualizadas o creadas: niveles_demo, npc, acabado_visual, armas_guardadas, escenario_niveles, escenas, arte, pruebas, personajes y los dos índices;
  `docs/rumes.md`, `juego/README.md`, `juego/pruebas/LEEME.md`.

## Decisiones técnicas tomadas al implementar
- La planta vive en `PobladoRume` como cajas de choque, que se quedan; lo que se ve de ellas es provisional
  («Greybox» al final del archivo) y se cambia por las piezas de Blender en el paso 4.
- Casa 1 en (−9,7, 13,9) y casa 2 en (−15,7, 19,6). La 1, 0,3 m más al este que en el SPEC, para dejar 0,9 m ante la rampa.
- Las casas chocan hasta 2,6 m aunque se vean de 2,1: si no, desde su tejado se saltarían las paredes.
- Rampa recta de 2,9 m (17°) pegada a la pared norte; el primer tramo de arriba sigue recto: al girar asomaba una
  esquina sobre la rampa y era un escalón que no se podía subir.
- Árbol-raíz: cápsula, no cilindro.
- El islote de (−7,2, 14,0) se mueve a (−17,5, 5,5), no se quita: quitarlo cambiaría el azar de todo el decorado.
- Pruebas validadas rompiendo: hueco cerrado, rampa a 50°, sin `POBLADAS`, sin el tope sur, sin copiar el `Environment`, sin restaurar el relleno y con la penumbra metida en la cripta.
- `PenumbraRume` trabaja sobre una copia del `Environment`: el de la escena queda en la caché y saldría oscurecido al recargar.
- Las piezas llevan UV y la oclusión en el color del vértice: `madera_decorado` saca la veta de la posición en el mundo y en
  raíces curvas se rompería. En el paso 4 hace falta un sombreador nuevo, `raiz.gdshader` (el SPEC lo permite).
- Suelo: una lámina con anillos de tocón alrededor del árbol, sobre los bloques de `Nivel`.
- Penumbra final: sol 0,4, relleno 0,2, ambiente `#5C7A6E` a 1,1 (los iniciales dejaban la plaza negra). La niebla de altura sube y
  se vuelve negra: tapa el agua sin tener que rodear la plaza de roca.
- 37.024 triángulos. La mujer, en (−8,95, 15,2): delante de la casa 1 cortaba el paso a la rampa.
- El guion tomaba la luz de referencia después de entrar y no cazaba una luz sin restaurar: ahora la toma antes.
- Savia: bordes de una malla de Voronoi en el sombreador, sin tocar las piezas. El azar no usa `sin()`: la tarjeta da valores algo
  distintos en cada bucle y salían manchas blancas. El latido sale del árbol.

## Problemas abiertos
- `juego/tareas/recursos/mapa_lordania.png.import` aparece sin versionar al importar: es del mapa que ya estaba en `main`,
  no de esta tarea.

## Última sesión
2026-12-14 — terminada y aprobada por Álvaro («Está todo perfecto»).
