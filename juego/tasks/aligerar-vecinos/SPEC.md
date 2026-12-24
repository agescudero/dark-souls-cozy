# Aligerar los vecinos de la aldea

- **Tarea:** `aligerar-vecinos`
- **Estado:** implementada
- **Creada:** 2026-12-21 · **Última revisión:** 2026-12-22

## Petición original

> La aldea de la demo no llega a 60 fps a 1080p, y lo que más pesa son los 21 vecinos.
>
> Datos de partida (tarea kit-poblado, RTX 4060, sin vsync; ver juego/tasks/kit-poblado/recursos/ y el guion
> aldea_rendimiento): en el centro, con zoom normal, hay unos 4.000 draw calls; sin los vecinos, unos 1.200. La sombra
> del sol supone más de la mitad de los draw calls. Los tiempos varían mucho según lo que haga el PC, así que hay que
> medir con el equipo libre y repetir.
>
> Objetivo: ≥ 60 fps (percentil 99 ≤ 16,6 ms) en los tres sitios y los tres zooms, con los 21 vecinos.
>
> Antes de proponer nada, mide de dónde sale el coste de un vecino: número de mallas y materiales, sombras, esqueleto y
> animación, y física y código. Con eso, enséñame las opciones, cuánto ahorra cada una y qué se vería distinto. Por
> ejemplo: juntar las mallas de cada parte del cuerpo, simplificar las sombras o animar menos a los que no se ven.
>
> No puede cambiar: el aspecto de los vecinos en ningún zoom (madera, tejido, sombreros y accesorios); sus animaciones,
> rutinas, reacciones y la muerte; el presupuesto de triángulos ni la norma de arte como código (se cambian los
> scripts, no los .glb).
>
> Si la mejora sirve también para otros personajes (realeza, esqueletos, Rumes), dilo, pero no la apliques sin
> preguntarme.
>
> Hecha cuando: veo una tabla de antes y después, fotos comparadas en los tres zooms en las que no note la diferencia,
> la batería en verde y ≥ 60 fps en la aldea.

## Resumen

Se reduce lo que cuesta dibujar y animar a los 21 vecinos sin que se note: sombra con mallas unidas, piezas unidas por
material y animación a menos ritmo fuera de pantalla. No se toca ningún `.glb` ni script de Blender: la unión se hace al
importar en Godot.

## Experiencia de juego buscada

La misma aldea, igual a la vista, y fluida (≥ 60 fps).

## Alcance

- **Incluye:** A, B, C y D (abajo), solo en los 12 tipos de `juego/arte/aldeano/`; tabla de antes y después; fotos
  comparadas en los tres sitios y zooms.
- **No incluye:** aplicarlo a realeza, esqueletos, Rumes, caballero u otros (serviría seguramente, sin medir: se dice
  en el informe y sería otra tarea); cambiar la sombra del sol, la cámara o el escenario; cambiar el número de vecinos,
  su aspecto, sus clips o su comportamiento; tocar `arte/` (Python/Blender) o los `.glb`.

## Medidas del refinado (2026-12-21/22, RTX 4060, 1920 × 1080, sin vsync)

**Un vecino:** 100–129 mallas de una superficie, 13–16 materiales, 10.700–11.900 triángulos, 4–6 mallas de tela con
piel, 72–157 huesos (solo tela), 19–22 clips, todas las mallas proyectan sombra, una cápsula de física. Ningún clip
anima ni oculta una malla suelta (solo nodos de parte y huesos).

**Centro, zoom normal, vecinos quietos** (órdenes de dibujo, deterministas):

| Variante (maqueta en memoria) | Draws | Mallas unidas de los 21 |
|---|---|---|
| Como ahora | 4.145 | 2.169 sin piel (+ 101 con piel) |
| Sin vecinos | 1.167 | — |
| A | 2.579 | 193 de sombra |
| B | 2.334 | 713 |
| A + B | 1.841 | |
| C | 1.758 | 300 |
| A + C | 1.490 | |

**Tiempo (ms por fotograma, hoy):** vivos 11,5–13,9 · sin animar 8,4–8,7 · sin código ni física ~11 · quietos ~8,2 ·
ocultos ~7,0. La animación es lo más caro (~3 ms); código y física, < 1 ms. Manda la CPU (GPU ~3,7 ms).

**Vecinos en pantalla** (de 21, por zoom cerca/normal/lejos): oeste 4/6/9 · centro 13/14/16 · este 8/9/10.

**Los tiempos no son estables.** `kit-poblado` dio ~30 ms en el centro y 21,8 ms **sin vecinos**; el mismo guion dio el
2026-12-21 11,4–15,5 ms de media y p99 de 14,8–25,5 ms (p99 > 16,6 en 8 de 9 puntos), con 11,9 sin vecinos. Había
procesos de Godot abiertos en ambas sesiones de hoy: ninguna es una medida con el PC libre.

Datos y scripts de usar y tirar en `recursos/`: `desglose.txt`, `mediciones_hoy.txt`, `inspeccionar.gd`, `pistas.gd`,
`medir.gd` (maqueta de A, B y C en memoria: punto de partida), `comparar.gd`, `comparativa.png` (recorte del centro con
zoom normal: arriba «como ahora» y A; abajo B y C; no se distinguen. La maqueta no conserva las coordenadas de textura).

## Diseño

- **A — sombra unida.** Las mallas sin piel dejan de proyectar sombra; por cada parte (nodo padre) una malla
  `SHADOW_CASTING_SETTING_SHADOWS_ONLY` con la misma geometría. La tela con piel sigue como está.
- **B — unir por parte y material.** Las mallas sin piel de un mismo padre y material pasan a ser una.
- **C — una malla por material y vecino.** Las partes pasan a ser huesos (peso 1 por vértice) y las pistas de nodo se
  redirigen a huesos, sin cambiar ni una pose. Sustituye a las mallas de B (B queda como punto de control) y deja la
  sombra de A en una malla por vecino. La tela con piel que ya existe **no se une** (sus coordenadas de textura cambian
  hoy al deformarse, y unirla las fijaría: se vería distinto).
- **D — fuera de pantalla, animar a menos ritmo.** Vecino en `RUTINA`, `IR_A_PUESTO`, `TRABAJANDO` o `CHARLANDO` y
  fuera de pantalla (con margen): su animación avanza a pasos acumulando el tiempo real. Al entrar en pantalla, o en
  cualquier otro estado (reverencia, susto, saludo, huida, herido, muerto), a ritmo completo en el mismo fotograma. El
  código y la física no cambian.

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Ritmo de animación fuera de pantalla | 8 Hz | sí | `Aldeano` (constante) |
| Margen para considerarlo en pantalla | 1,5 m (cubre su sombra) | sí | `Aldeano` (constante) |
| Qué archivos se unen | `res://arte/aldeano/` | sí | `importar_personaje.gd` |

### Casos límite

- **Textura:** unir cambia `VERTEX`, del que salen la veta (`madera.gdshader`, `p_pieza`) y el triplanar de grano, tela
  y relieve. Con C, además, `VERTEX` llega deformado y la textura «nadaría». Las coordenadas y la normal originales de
  cada pieza se guardan por vértice (`CUSTOM0`/`CUSTOM1`) y las leen los sombreadores; el material estándar no sabe
  leerlas, así que los materiales unidos necesitan un sombreador propio que reproduzca `acabar()`. Piezas escaladas
  (`pecho`, `bota`, `cara`) incluidas. Sin `CUSTOM0` (resto de personajes), `madera.gdshader` se comporta como hoy.
- **Materiales especiales:** `*_vacio` y los emisivos conservan su tratamiento.
- **Color de la ropa:** `Aldeano._tenir_ropa()` convierte a `StandardMaterial3D`; con sombreador propio dejaría de teñir
  en silencio. Se adapta, compartiendo material por color en `Recursos`.
- **Filtros de `Animador`:** guardia y brazos filtran por rutas (`/torso`, `hombro_`). Con C cambian las rutas: el
  criterio debe valer para las dos formas, porque `Animador` lo comparten todos los personajes.
- **Niveles de detalle:** las mallas unidas van sin LOD (hoy cada pieza tiene el suyo), para que no se deformen en lejos.
- **Muerte y pausa:** el cuerpo muerto se ve igual; D no altera la pausa.
- **D y los fotogramas:** la lógica lee `anim.fotograma()` (golpes de oficio, fin de clip): a 8 Hz un evento puede
  llegar hasta 0,125 s tarde fuera de pantalla, nunca perderse.
- **Reimportación:** cambiar `importar_personaje.gd` **no** reimporta los `.glb` (ver su cabecera). Hay que forzarlo en
  el worktree y asegurar que también ocurre en la carpeta principal al fusionar (p. ej. cambiando los `.import`).

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Alcance | A, B, C y D | Solo A o A+B | Álvaro |
| Criterio de los 60 fps | PC libre (sin editor de Godot ni nada pesado), 3 pasadas, vale la mediana. Si falla por el escenario y no por los vecinos, se para y se cuenta | Exigirlo con el editor abierto; exigir solo la media | Álvaro |
| Otros personajes | Solo vecinos | Medirlos; aplicarlo a todos | Álvaro |
| Dónde se une | Al importar (`EditorScenePostImport`) | Blender: tocaría los 12 scripts y los `.glb`. Al arrancar: sube el arranque | Claude |
| Sombra del sol | Sin cambios | Menos cortes: cambia el aspecto de todo y apenas ahorra | Claude |
| Orden | A → B → C → D, midiendo tras cada paso; los cuatro se hacen | — | Claude |

## Impacto en lo existente

- `importar_personaje.gd` lo comparten todos los personajes: la unión se limita a `arte/aldeano/`.
- `Animador` lo comparten todos: cambiar sus filtros exige que caballero y enemigos se muevan igual.
- El presupuesto de triángulos no cambia (mismos triángulos; la malla de sombra no es visible y no debe contar: comprobar
  `prueba_salud` y quien cuente triángulos).
- `aldea_rendimiento` escribe en `tasks/kit-poblado/recursos/` y solo comprueba el coste del kit: hay que ampliarlo.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/arte/importar_personaje.gd` (o un script de unión al que llame) | A, B y C |
| `juego/arte/shaders/madera.gdshader` + sombreador nuevo de personaje unido | Leer `CUSTOM0`/`CUSTOM1` |
| `juego/arte/aldeano/*.import` | Forzar la reimportación |
| `juego/scripts/personajes/aldeano.gd` | `_tenir_ropa()`, D |
| `juego/scripts/personajes/animador.gd` | Filtros de guardia y brazos; avance manual para D |
| `juego/pruebas/unitarias/prueba_modelos.gd` | Número de mallas, sombras, poses y color |
| `juego/pruebas/guiones/poblado.gd`, `aldea_rendimiento.gd` | D; 3 pasadas, p99 y carpeta de salida |

## Conocimiento

- **Leer para implementar:** `ia/conocimiento/estructura/personajes.md` (aldeano, animador), `arte.md` (importación y
  sombreadores), `arte_reglas.md`, `pruebas.md`, `ia/conocimiento/mecanicas/npc.md`.
- **Actualizar al terminar:** `arte.md` (unión al importar, sombreador nuevo, reimportación), `personajes.md`
  (estructura del modelo del vecino, animación fuera de pantalla, filtros), `pruebas.md` (comprobaciones nuevas).
- **Corregido durante el refinado:** `estructura/personajes.md` no decía que el vecino es un árbol de partes con mallas
  sueltas.

## Arte y sonido

Sin modelos, animaciones ni sonidos nuevos.

## Plan de implementación

1. Antes de tocar nada: medida base con PC libre (3 pasadas) y fotos de los 3 sitios × 3 zooms con los vecinos
   congelados en una pose repetible, más una segunda tanda igual para saber cuánto cambian solas.
2. A (sombra unida) y su prueba. Medir.
3. Sombreador con coordenadas guardadas y B; `_tenir_ropa()`. Comparar fotos. Medir.
4. C: partes a huesos, pistas redirigidas y filtros de `Animador`; prueba de poses. Comparar fotos. Medir. Si no se puede
   conservar el movimiento o el aspecto, parar y contárselo a Álvaro antes de seguir.
5. D. Medir.
6. Tabla y fotos finales; batería.
7. Actualizar el conocimiento.

## Criterios de aceptación

- [ ] **CA1** — p99 ≤ 16,6 ms en los 9 puntos, con 21 vecinos, mediana de 3 pasadas con PC libre · `aldea_rendimiento`
  - _Pendiente de Álvaro: p99 7,0–7,8 ms (antes 9,8–11,2) en los 9 puntos, pero con el editor de Godot abierto._
  (Álvaro avisa de que el PC está libre antes de medir)
- [x] **CA2** — En el centro, zoom normal, vecinos quietos: ≤ 1.550 draws (antes 4.145) · `aldea_rendimiento`
  - _`aldea_rendimiento` en verde; 1.468 en las fotos (antes, 3.753 en el guion)._
- [x] **CA3** — Por vecino: mallas sin piel ≤ número de sus materiales, una sola de sombra y mismos triángulos visibles ·
  - _`prueba_modelos · vecinos_unidos`; falla si una pieza proyecta sombra por su cuenta._
  `prueba_modelos`
- [x] **CA4** — En los 12 tipos, en todos los clips (fotogramas de muestra), cada vértice queda a ≤ 1 mm de donde estaba ·
  - _`vecinos_unidos`; falla (0,59 m) al quitar la pista de la cabeza._
  `prueba_modelos` contra posiciones de referencia tomadas antes del cambio
- [x] **CA5** — Cada vecino conserva su color de ropa · `prueba_modelos`
  - _Comprobado en el juego (guion `poblado`, y la ropa apagada en `t5_refugiado`), no solo en `prueba_modelos`._
- [ ] **CA6** — Fotos antes/después en 3 sitios × 3 zooms y de cerca (madera, tejido, sombreros, accesorios), con los
  - _Pendiente de Álvaro: `recursos/fotos/`. Cambia 0,05–0,7 % de píxeles, en bordes de sombra (algo más redonda)._
  píxeles que cambian frente a los que cambian solos · Álvaro no nota la diferencia
- [x] **CA7** — Fuera de pantalla la animación avanza a 8 Hz y al entrar, a ritmo completo; rutinas, reacciones y muerte
  - _Guion `poblado`, 22 bien._
  como antes · `poblado`
- [x] **CA8** — Caballero y enemigos con guardia y brazos igual que antes · `pruebas.bat` en verde
  - _Con `pruebas.bat cambios demo` (12 guiones y unitarias, 0 fallos), no la batería completa (norma nueva)._
- [x] **CA9** — El arranque no sube más de 1 s · medida antes y después
  - _3,97 s antes, 3,88 s después (mediana de 5)._
- [ ] **CA10** — Tabla de antes y después (draws, ms, p99, por paso) · `recursos/tabla.md`
  - _`recursos/tabla.md` da antes y después (draws, ms, p99), sin desglose por paso: B y C van en el mismo script._

## Pruebas

Ampliar `prueba_modelos` (CA3–CA5) y el guion `poblado` (CA7); sin guiones nuevos. Romper a propósito: dejar una pieza
sin unir o proyectando sombra; desplazar 1 cm un hueso; anular el tinte; no restaurar el ritmo completo al entrar en
pantalla.

## Riesgos

- **C es lo más delicado y lo que menos ahorra sobre A+B** (unas 350 draws): toca animación, sombreado y un componente
  compartido. Álvaro la incluye sabiéndolo.
- El sombreador propio puede no calcar al `StandardMaterial3D` (triplanar, relieve, contorno): validar pronto, de cerca.
- El p99 puede depender del PC o del escenario más que de los vecinos (ver medidas).

## Preguntas abiertas

- (Ninguna.)

## Historial

- 2026-12-22 — creada y aprobada por Álvaro.
- 2026-12-24 · implementada; quedan CA1 (PC libre) y CA6 (a ojo) de Álvaro, y CA10 sin desglose por paso.
