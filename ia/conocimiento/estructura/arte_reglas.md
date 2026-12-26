# Reglas de arte: arte como código, convenciones, control de calidad y lecciones

> **Lectura obligatoria antes de modelar, animar o regenerar un `.glb`.** **Palabras clave:** holguras, choques,
> yelmo, escudo, espada, suelo, 24 fps, muelles, ANIMS, triángulos, versión, cápsula.

## Arte como código
1. **La fuente de verdad son los scripts de Python**, no los `.glb`. Nunca edites un `.glb` a mano ni en la interfaz
   de Blender: cambia el script y regenera. Los comandos están en [arte](arte.md).
2. Personaje nuevo: crea `arte/personajes/<nombre>/` y reutiliza `arte/kit/kit.py`. Si una pieza sirve para más de un
   personaje, va al kit. Cada personaje de tela declara sus muelles en `MUELLES` y sus medidas en `medidas()`
   (`animaciones_v3.py`).
3. Versiona: si un cambio es grande, crea `_v4` (o la versión que toque) y deja la anterior hasta que Álvaro la apruebe.
4. Un `.glb` nuevo de personaje debe importarse con `juego/arte/importar_personaje.gd` (en su `.import`).
5. Cuando una refactorización no debe cambiar un modelo, compruébalo con `arte/kit/huella.py`.

## Convenciones técnicas
- Escala 1 unidad = 1 m. Caballero ≈ 0,95 m sin penacho. Origen en los pies.
- En Blender: frente del personaje = −Y, su derecha = −X, arriba = +Z (el glTF lo convierte a +Y arriba).
- Cuerpo: **muñeco articulado** de piezas rígidas colgadas de pivotes vacíos (`Caballero` raíz, `torso`, `cabeza`,
  `pierna_R/L`, `hombro_R/L`, `mano_R/L`, `capa`). Sin rodillas ni codos aún.
- Capa y penacho: mallas con esqueleto (`rig_capa`, `rig_penacho`), pesos calculados por código. Su movimiento
  **no se anima a mano**: se simula con muelles y se hornea en cada clip.
- Animaciones a 24 fps y **en el sitio**: el motor desplaza al personaje.
- Poses por dirección: brazos, hoja y escudo se colocan con vectores (`br`, `esp`, `esc` en `animaciones_v3.py`), en
  marco del personaje o del mundo.
- Estilo y paleta: `docs/biblia_arte.md` (low-poly suavizado: lo hace `kit.py`). Presupuesto de triángulos: ver la tabla de `docs/biblia_arte.md` (Construcción): protagonista 20.000, jefe 18.000, realeza 16.000, común 12.000; tope duro y suelo del 85 % (`PresupuestoTriangulos`).
- **Superficies en el juego:** ningún personaje pasa de 15 órdenes de dibujo (25 el protagonista), contadas tras
  fundirlo (`PresupuestoTriangulos.tope_superficies()`, unitaria `prueba_salud`). Un modelo nuevo entra en
  `ASIGNACION` y se funde solo; lo que el juego oculte, busque o cuelgue, hay que declararlo en `fundir_personaje.gd`.
- Caras: tapadas salvo que haga falta enseñarlas, y entonces el **rostro estándar** (`kit.rostro`; `docs/biblia_arte.md`, «Rostros»).

## Coste y ahorro (obligatorio en toda tarea de arte o de nivel; `presupuesto-rendimiento`)

**Presupuestos** (los hacen cumplir las pruebas; no se suben sin preguntar a Álvaro; detalle en [pruebas](pruebas.md)):

| Qué | Tope | Dónde |
|---|---|---|
| Superficies de un personaje | 15; 25 el protagonista | `PresupuestoTriangulos.tope_superficies()` |
| Superficies de escenario o atrezo | 10 (lo ideal, 1) | `PresupuestoTriangulos.TOPE_ESCENA` |
| Ya pasados, congelados | tronos 40 y 36, memorial 36, atrezo del esqueleto 34, armas rotas 16, sombrero caído 14 | `PresupuestoTriangulos.PENDIENTES_ESCENA` |
| Órdenes de dibujo por punto | aldea 850 · poblado Rume 350 · campamento 1.000 · cámara de la llama 1.100 · ejército 450 · panorámica 100 (nunca > 1.500) | `pruebas/rendimiento/presupuesto.gd` `DRAWS` |
| Percentil 99 a 1080p | < 16,7 ms en la RTX 4060 | `presupuesto.gd` `P99_MAXIMO` |

**Directrices de ahorro:**
1. **Personajes:** muñeco por piezas en Blender, fundido al importar (`fundir_personaje.gd`) con `personaje_comun.tres`.
   En malla aparte solo lo que se oculta, se busca o brilla. Un sombreador propio nuevo es una superficie más.
2. **Escenario y atrezo:** las piezas de una composición se funden en una malla; un material y color por vértice, como
   el kit de poblado (1 superficie).
3. **Lo repetido** (árboles, piedras, matas): `MultiMesh` repartido por celdas con `Trozos`; malla y material de
   `Recursos.obtener()`.
4. **Sombras:** lo pequeño no proyecta (`cast_shadow` apagado); los personajes llevan una sombra unida. Como mucho una
   luz con sombra por zona nueva; las demás, sin sombra.
5. **Mundo continuo:** lo de un tramo cuelga de su nodo para que se pueda dormir; nada global sin devolver.
6. **Ya probado y sin ganancia, no repetir:** agrupar muros sueltos en `MultiMesh`; trocear la vegetación por tramo;
   bajar el filtro de sombra (granula y Álvaro no lo quiere).
7. Una malla fundida no tiene niveles de detalle: suben los triángulos dibujados; respeta el presupuesto de triángulos.

**Declarar el coste:** sección «Coste de rendimiento» del SPEC (`ia/comandos/plantilla_spec.md`).

## Control de calidad (obligatorio antes de enseñar animaciones)
- Ejecuta `comprobar_choques.py` sobre los clips tocados: **todas las holguras deben ser ≥ 0**. Mide escudo–yelmo y
  hoja–cabeza/coraza; con el hechicero, bastón/mangas–rostro/sombrero, bastón–suelo y sombrero–suelo; en personajes sin
  armas (aldeanos, esqueleto mago), manos frente a las mallas reales de cabeza y tronco. Las mallas con esqueleto (ala,
  capa) se miden ya deformadas. No cubre aún otros pares.
- Revisa fotogramas clave renderizados, no solo el GIF a tamaño pequeño.
- Enseña a Álvaro el resultado visual (render, hoja de vistas o GIF) antes de darlo por bueno.

## Lecciones aprendidas (no repetir)
- La cabeza es enorme (≈ 50 % de la altura): **nada de preparaciones por encima del hombro ni molinetes por detrás**;
  los brazos levantados rectos acaban dentro del yelmo. Los tajos van a la altura del pecho y por delante.
- **El escudo nunca va hacia la cara.** La defensa es lateral (cuerpo ladeado, escudo en el flanco).
- Durante los ataques, el escudo se abre al costado y paralelo al cuerpo.
- Revisar solo a ojo dejó pasar cruces de escudo y espada con la cabeza: mide siempre.
- La espada mide casi lo que el caballero: vigila que la punta no atraviese el suelo (al correr, saltar, golpear).
- El caballero ya tiene cruces ocultos (pomo ~2 cm en la coraza, hombreras 3,5–5,7 cm en la gola y el cráneo, cuerpo
  ~7 cm bajo el suelo en `caer_bocabajo`). Al añadir piezas sobre su muñeco, mide lo que **añaden** (exceso sobre el
  cruce que ya existía), no «≥ 0» a secas: ver `docs/capitan.md`, «Holguras».
- **El orden de `ANIMS` importa.** La pose en que queda la escena tras el último clip horneado es el reposo del `.glb`,
  y Godot rellena con él las pistas que un clip no anima (la mano derecha en `lanzar`). Añadir clips al final sacaba la
  bola de fuego del suelo: los clips nuevos van **antes** de `rodar`, `recibir_dano` y `caer_bocabajo`.
- Con piernas rígidas, interpolar de pie a de rodillas mete los pies bajo el suelo: claves cada 3–4 fotogramas, todas
  pegadas al suelo (`arrodillarse`, `incorporarse`).
- **Escala animada (mago negro).** (1) El exportador tira las pistas constantes aunque su valor no sea el de reposo: se
  conservan con `export_optimize_animation_keep_anim_object`. (2) Si un hijo compensa la escala del padre, el padre no
  debe cambiar más de ×1,5 por fotograma, o el hijo se hincha entre claves. (3) Al saltar de clip con esas escalas,
  `reset_physics_interpolation()`; en scripts de captura, `physics_interpolation = false`.
  El (1) vale también para los esqueletos con los clips del descenso: en `jugar_tabas` la raíz y las piernas no
  cambian en todo el clip y salían de pie. El render de Blender no lo enseña: una pose nueva se comprueba en Godot.
- **Cuerpos con otras proporciones (Rumes).** Los clips del caballero no valen tal cual: clips propios
  (`clips_<carpeta>.py`) y las colisiones de los muelles leen `medidas()` (`pierna`, `pie`, `tronco_perfil`). El
  `Animador` estira la marcha según los metros por ciclo: si el paso no mide 1 m, hay que dárselo (`zancadas`) o los
  pies patinan. Un bastón que se apoya se anima por la contera, no por la mano.
- **Grabados en piedra (kit drazgo monumental).** A 14,3 m de alto visible, 2–6 cm de relieve no se leen: se duplicaron
  (4–12 cm, escritos en el JSON, no escondidos en el script) y cada capa lleva un tono más claro cuanto más sale. Sin
  cara trasera y con bisel solo delante, un grabado de ~260 vértices queda en ~840 triángulos. Un suelo inciso
  (`circulo_ritual`, 1–2 cm) solo se lee con **color de contraste** (lunas claras sobre una banda oscura), no con el relieve.
- Un `.glb` del kit nuevo lleva `import_script/path="res://arte/importar_personaje.gd"` en su `.import`, o fallan
  `prueba_mapas_ruinas_escenario` y `prueba_modelos`; si Godot no lo aplica, toca el `.glb` y reimporta.
- Los renders de Blender no llevan la veta ni la trama que pone `importar_personaje.gd`: los materiales se valoran en Godot.
- **Estándar de tejido (decidido por Álvaro el 2026-12-19):** toda prenda de tela de cualquier personaje (túnicas, capas, mangas, bufandas, chales, pañuelos, delantales, remiendos) lleva la trama de lana de `Maderas.TELAS`, y en `TELAS_BASTAS` si es una lana gorda (separación 8–12 mm, visible a la cámara del juego). El material de Blender lleva un nombre propio (`<personaje>_<prenda>`) y se da de alta en ambas listas; cuero, cordel y paja quedan lisos a propósito. Un personaje nuevo no se da por bueno con las telas lisas. Referencia: el granjero y el herrero (`arte/previews/aldeano/godot/dos_en_godot.png`).
- **Presupuesto de triángulos (tarea `mejora-modelos-triangulos`, piloto del caballero).** (1) `kit.DETALLE` se sube **solo mientras se construye** el personaje (`DETALLE` de `caballero_v3.py` y de `hechicero_v2.py`, con `try/finally`): subirlo global cambiaría a todos. (2) El `.glb` del protagonista lleva dos vestimentas; el tope de 20.000 vale **por conjunto** (coraza+armas, túnica+bastón). (3) Una malla más fina da **holguras algo menores sin cambiar la forma** (se muestrean más vértices): compara siempre con el modelo anterior (worktree desprendido de `main` + `comprobar_choques.py`) y mira el **exceso**, no el valor suelto. (4) Los adornos nuevos tienen que caber en la silueta vieja: orejeras, aros del casco, suelas y puños que sobresalían 1–2 cm rompieron escudo–yelmo, tela–piernas y cuerpo–suelo; se corrigieron dejándolos a ras. (5) `min_z()` de `animaciones_v3.py` fija la altura del cuerpo en `rodar` con las mallas del caballero: cambiar el caballero mueve también ese clip del hechicero. (6) Preferencia de Álvaro: **lamas de acero o plata antes que remaches** para gastar triángulos. (7) En la capa del hechicero `cos(7πk/N)` con N = 8 se solapaba con `cos(πk/N)`; se dejó la forma real de siempre (`cos(πk/N)`) para que más columnas no cambien el aspecto.
- **Subir de 7.000 a 12.000–18.000 triángulos (tarea `mejora-modelos-comunes`).** (1) Cada script lleva `DETALLE` con wrapper `construir` → `_construir` y modos `-- contar` (triángulos) o `detalle` (desglose por malla); las telas con piel (faldón, mangas) son cuadrículas fijas que no escalan: `kit.faldon(aros=…)` y `kit.manga(aros=…)` las afinan. (2) Una malla más fina baja el bajo de la túnica: si cruza el suelo, `"suelo_faldon"` en `medidas()` (mago negro 0,065). (3) Mide cada accesorio en todos los clips y compara con el modelo anterior: un adorno suelto en un puño o un aro de manga crea cruces nuevos de 0,2–0,5 cm. (4) Los aldeanos no llevan dedos (mitón, puño cerrado, pulgar de tocón); un puño cerrado demasiado ancho roza la manga. (5) Rendimiento: 80 fps en la aldea con 21 vecinos (`poblado`, solo con ventana) y arranque sin cambio (~5,5 s), sin LOD.
- **Telones y panorámicas (tarea `arte-panoramica-lordania`).** (1) Cilindro verdadero: se renderiza equirrectangular a doble tamaño y se remapea a filas lineales en tan(elevación), o los píxeles no salen cuadrados en el juego. (2) Cada capa lleva el cuerpo **opaco hasta el borde inferior**: un hueco deja ver la capa de detrás. (3) Nunca blanco puro: perspectiva aérea en el color de cada capa, tope 0,90 por canal (`-- comprobar` lo mide). (4) Los picos y lugares **modifican la cresta** del terreno; un cono suelto flota. (5) Un relieve que solo varía con el azimut sale como un telón de cortina: se cizalla el ruido con la distancia para que los espolones sean diagonales. (6) El mar es nivel de agua (`agua.e_max`) y el mirador a 120 m sobre él; las capas lejanas bajan a ese nivel. (7) Las luces no van pintadas en el PNG: salen en `luces.json`. (8) El agua o la tierra no se decide con un corte duro por rumbo: se mezcla en una orilla suave (`agua.orilla`, en grados de cresta) o sale un acantilado vertical falso; `-- comprobar` mide los saltos de color entre columnas vecinas (`SALTO_MAX`).
- **Manos al cuerpo con la cabeza gigante (tarea `animacion-despertar`).** La mano a lo alto del hombro opuesto se mete 10 cm en el cráneo y la gola; agarrar el pecho/hombro por delante (`HOMBRO` = `br(-0.75, -0.5, -0.5)`) y con la cabeza casi recta (`CAB` 3°) queda a ≥ 0. Los clips sin armas se miden con `medir_memorial` (manos–cabeza, manos–suelo, cuerpo–suelo); un balanceo lateral en un clip en el sitio hunde el pie: `suelo: True` en sus claves. Iterar un clip: `SOLO=<clip> PASO=<n>` y `arte/kit/hoja_png.py` (6 s por vuelta; el `.glb` completo, 1 min 40 s).
- **Gestos con cámara isométrica (tarea `clips-esqueleto-descenso`).** (1) Un gesto se valora desde el ángulo con que se ve en
  el nivel: de espaldas apenas asoman los brazos (hay que girar el torso) y un golpe detrás del escudo no se ve (la hoja
  cruza por delante). (2) Las poses con contacto (mano–tronco, boquilla–mandíbula, hoja–escudo) se ajustan antes con una
  búsqueda numérica sobre las holguras que probando a ojo. (3) La interpolación entre dos poses limpias puede atravesar la
  gola: medir todos los fotogramas.
