# Objetos de poblado: tarea

Decorado para las aldeas sin perder fotogramas. El bloque se pega tal cual detrás de `/game-refine`.

- **Dónde está:** en el repo, `docs/mundo/kit_poblado_tareas.md`; en el proyecto de Claude, `diseno/kit_poblado_tareas.md`.
- **Depende de:** `aldea-v2` (adaptar el poblado; ver `poblados_tareas.md`). Si aún no está hecha, se puede construir el kit y su escena de muestra, y dejar la colocación para después.
- **No incluye:** lo que aparece por grados en `aldea-ilumina` (humo, flores, faroles, ropa tendida, banderines, pozo con cubo).
- Los presupuestos son una propuesta inicial, para ajustar con las mediciones.

## `kit-poblado` (arte)

```
kit-poblado Objetos de decorado para las aldeas que den sensación de lugar habitado sin bajar los fotogramas. Lee la ficha arte_reglas, la ficha acabado_visual y juego/tasks/aldea-v2/SPEC.md (si existe), y mira cómo están montados el kit de arte/escenario/drazgo/ y la Vegetacion de los tramos del tutorial.

Objetivo: que la aldea parezca vivida, con historias pequeñas, y que siga yendo a ≥ 60 fps a 1080p.

Antes de modelar nada, mide la aldea actual en los tres zooms: tiempo de fotograma (con vsync desactivado), draw calls, triángulos y memoria de vídeo. Esos números son la línea base.

Alcance, en arte/escenario/poblado/, generado por script como los demás kits:
- Pequeñas (≤ 150 triángulos): cesta, cántaro, taburete, herramientas apoyadas, haz de leña, piedras sueltas, matas de hierba.
- Medianas (≤ 500): barril, pila de leña, banco, saco apilado, valla (tramo entero y roto), poste indicador, abrevadero, tajo con hacha.
- Grandes (≤ 1.500): carro volcado o aparcado, puesto de mercado vacío, telar u horno de pan.
- Agrúpalas en 5 o 6 composiciones (rincón del leñador, puesto, patio de casa, etc.) para que no parezcan esparcidas al azar.

Reglas de rendimiento (obligatorias):
- Un solo material compartido para todo el kit, con color por vértice. Sin texturas propias.
- Usa escenario.gdshader o uno compatible, para que las piezas ganen color con la aldea (aldea-ilumina).
- Las piezas repetidas, con MultiMeshInstance3D.
- Sin luces nuevas, sin partículas y sin animaciones ni _process por objeto.
- Las pequeñas no proyectan sombra ni tienen colisión. En medianas y grandes, colisión de caja simple, solo si se puede chocar con ellas.
- visibility_range en las pequeñas, comprobando que no se vean aparecer en ningún zoom.
- Como máximo 40.000 triángulos y 30 draw calls más que la línea base en la aldea.

Reglas de juego y lectura:
- Paleta fría y apagada. Nada blanco puro (es de la esperanza).
- Ninguna pieza se puede confundir con las vasijas o cajas que se rompen.
- No tapan pasillos, garitas de los guardias, el corro de velas de la estatua, el rincón del desesperanzado ni los sitios reservados para aldea-ilumina.
- Nada importante queda oculto con la cámara isométrica.

Primero enséñame una hoja de vistas del kit y una composición en el juego desde la cámara, y espera mi visto bueno antes de poblar la aldea.

Hecha cuando: veo la escena de muestra y la aldea decorada, con fotos en los tres zooms en arte/previews/poblado/; una tabla con las mediciones antes y después; ≥ 60 fps; el recorrido de la aldea sigue sin atascos; y doy el visto bueno.
```
