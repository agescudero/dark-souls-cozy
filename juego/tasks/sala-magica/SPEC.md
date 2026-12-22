# Las salas arcanas: de holograma a ruina espectral

- **Tarea:** `sala-magica`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-22 · **Última revisión:** 2026-12-22

## Petición original

> Las salas que solo son visibles como mago, ahora mismo parece que están en el ciberpespacio. No da la sensación de
> estare entrando en un pasaje mágico, sino en algo futurista. Hay que cambiarlo, darle un efecto etereo en vez de
> tramas ortogonales, una distorsion.

## Resumen

Se cambia **el aspecto** de lo arcano (hoy: el puente y el oratorio de la cámara de la llama): de cajas turquesa con
rejilla a una **ruina espectral** de piedra antigua, translúcida, en turquesa y violeta, con niebla, bordes que se
deshilachan y el fondo deformado al mirar a través. La mecánica no cambia.

## Experiencia de juego buscada

«Estoy pisando un lugar que existió y que solo la magia me deja ver». Antiguo, quieto y un poco vivo: todo se mueve
despacio, como humo o agua, nunca como una interfaz. Nada de líneas rectas regulares, barridos, parpadeos ni neón.
Sigue leyéndose de un vistazo por dónde se puede andar.

Causas del aspecto actual (capturas en `juego/tasks/vista-arcana/recursos/03_con_tunica_puente.png` y `04_puente.png`):
rejilla alineada con los ejes (`glifos` en `arcano.gdshader`), cajas y prismas de aristas limpias con pilares como
barras, turquesa plano y uniforme sin luz, y nada que se mueva.

## Alcance

- **Incluye:** el sombreador de lo arcano; las mallas visibles de `ArcanoCamara` (suelo del puente y del oratorio,
  pretiles, pilares, altar); niebla y motas; que la materialización de 0,6 s tenga forma de niebla y no de borde limpio.
- **No incluye:** cambios de planta, colisiones, límites invisibles, objetos (vasijas, llamita, oro), reglas de
  `ReglasArcano`, sonidos, deriva de cámara, duración del fundido ni las chispas turquesa de «cambio negado».
  El pretil de piedra real que se esfuma (`PretilArcano`) sigue siendo de piedra: solo se deshace con el efecto nuevo.
  No se toca ninguna otra zona ni otra tarea.

## Diseño

### Suelo: piedra fantasma (puente y oratorio)
- **Losas irregulares** de 0,6–1,0 m, generadas en el sombreador en coordenadas del mundo (tipo Voronoi con las juntas
  torcidas por ruido). Ninguna junta recta larga ni alineada con los ejes.
- Las juntas son vetas de luz tenue; la losa, translúcida y desigual (zonas densas y zonas casi huecas).
- **Color:** turquesa dominante (≈ 2/3) con remolinos violetas que derivan despacio. Sin zonas planas.
- **Ondulación** lenta del dibujo (deformación por ruido animado). La malla **no** se desplaza: los pies no flotan ni se
  hunden.
- **Distorsión:** se ve el fondo deformado a través del suelo (textura de pantalla con desplazamiento por ruido).

### Niebla
- Jirones bajo las losas y unos pocos a ras de suelo (≤ 0,15 m de alto: no tapan las piernas del caballero).
- Las motas actuales pasan de esferas turquesa a volutas suaves turquesa y violeta, más lentas.

### Formas: ruina espectral
- **Pilares:** fustes de 6–8 caras, algo irregulares, con la cabeza rota en dientes. Mismas posiciones y alturas de
  `MapaCamara.ARCANO_PILARES`; caben en el 0,35 × 0,35 m actual (±0,05 m).
- **Pretiles del oratorio:** sillares con la cresta mellada (0,3–0,6 m de alto), algún hueco pequeño que no llegue al suelo.
- **Altar:** bloque de piedra tallada de la misma planta y altura (la llamita no cambia de sitio).
- **Bordes del suelo:** se deshilachan en jirones hasta 0,4 m **por fuera** de la huella; dentro de la huella el suelo es
  macizo a la vista, con un reborde algo más claro que marca dónde acaba lo pisable.
- **Cuerpo de la piedra:** alfa más baja hacia abajo, para que pretiles y pilares parezcan nacer de la niebla.

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Turquesa | #5FE3D0 (vetas) y #1F6E78 (fondo de losa) | sí | uniforms de `arcano.gdshader` |
| Violeta | #6E4FC4 | sí | ídem |
| Alfa del suelo | 0,35–0,70 según la zona | sí | ídem |
| Tamaño de losa | 0,6–1,0 m | sí | ídem |
| Velocidad del flujo | 0,05–0,15 m/s | sí | ídem |
| Fuerza de la distorsión | 0,006 (en UV de pantalla) | sí | ídem |
| Deshilachado exterior | 0,4 m | sí | ídem / malla |
| Fundido | 0,6 s (no cambia) | no | `ConjuntoArcano.fundido` |

### Casos límite
- **Caballero u objetos opacos delante o sobre el suelo:** la distorsión descarta las muestras de la textura de pantalla
  que estén más cerca que el fragmento (con la profundidad), para no arrastrar «fantasmas» de su silueta.
- **Transparentes detrás del suelo** (motas, bruma del nivel): la textura de pantalla no los recoge; si desaparecen a la
  vista, mezclar por alfa normal y aplicar la distorsión solo como capa tenue.
- **Sin túnica / vista apagada:** no se ve nada, como hoy. **Recarga con el jefe vencido:** aparece ya formado, sin fundido.
- **Pausa:** el flujo puede seguir moviéndose (usa `TIME`); es solo adorno.
- **Tramado `no_tapar`:** se mantiene en pretiles y pilares.
- **Mallas sin parámetros propios** con este sombreador (velo de vasijas durante el fundido; en `tarea/t5-greybox`,
  cualquier conjunto sin suelo): deben verse bien con los valores por defecto (sin losas ni deshilachado).

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Material del suelo | Piedra fantasma | Niebla pura (no se ve dónde acaba); agua de luz (ondas al pisar: más trabajo) | Álvaro |
| Formas | Ruina espectral | Solo bordes difusos (seguiría geométrico); sin pretiles ni pilares | Álvaro |
| Color | Turquesa y violeta | Solo turquesa apagado; blanco azulado (se confunde con la esperanza) | Álvaro |
| Cómo hacer las formas | Mallas generadas por código, deterministas, en `Recursos` | Modelos de Blender o piezas del kit drazgo: `columna_rota` mide 1,7 m de planta y no encaja en pilares de 0,35 m | Claude |
| Ondulación | Solo en color, alfa y fondo | Mover vértices del suelo: los pies flotarían | Claude |
| Firma de `ConjuntoArcano.vestir(malla, bool)` | Se conserva (el `bool` pasa a significar «es suelo») | Cambiarla: la usa también `tarea/t5-greybox` | Claude |

## Impacto en lo existente

- El violeta se parece al halo del fuego de los magos (lo arcano era solo turquesa según `docs/niveles`). Aceptado: es
  suelo quieto, no un proyectil, y el turquesa sigue dominando.
- `tarea/t5-greybox` (sin fusionar) añade una isla arcana y una marca de huesos con el mismo `ConjuntoArcano` y
  sombreador: heredan el aspecto. No se toca su rama; al fusionar la segunda de las dos, comprobar la isla con captura.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/arte/shaders/arcano.gdshader` | Losas, flujo turquesa/violeta, distorsión, deshilachado, disolución con forma de niebla; fuera la rejilla |
| `juego/scripts/escenario/arcano_camara.gd` | `_suelo_puente`, `_suelo_oratorio`, `_bordes_oratorio`, `_pilares`, `_altar_y_llamita`, `_luz_y_motas`, `_pieza`, `_borde`: mallas nuevas, mismas colisiones; niebla |
| `juego/scripts/escenario/conjunto_arcano.gd` | `vestir`, `_material` (parámetro de suelo) y su doc |
| `juego/scripts/escenario/ruina_arcana.gd` (nuevo) | Generador puro de las mallas (pilar roto, pretil mellado, bloque, losa con falda deshilachada) |
| `juego/pruebas/unitarias/prueba_arcano.gd`, `juego/pruebas/guiones/vista_arcana.gd` | Comprobaciones nuevas |

## Conocimiento

- **Leer para implementar:** `ia/conocimiento/mecanicas/vista_arcana.md`; en `ia/conocimiento/estructura/`,
  `escenario_tramos.md` (sección «La vista arcana»), la fila de `arcano.gdshader` de `arte.md`, y `pruebas.md`.
- **Actualizar al terminar:** `vista_arcana` (aspecto, colores, fila «Color y alfa»; palabras clave: niebla, ruina
  espectral, distorsión), su fila del índice de mecánicas, `escenario_tramos` (`ruina_arcana.gd`), `arte` (sombreador),
  `pruebas` (qué cubre ahora).
- **Corregido durante el refinado:** nada.

## Arte y sonido

Sin modelos de Blender ni `.glb`. Sin sonidos nuevos. Las mallas generadas, de baja densidad (≤ 2.000 triángulos en
total el conjunto), low-poly con sombreado plano como el resto del mundo.

## Plan de implementación

1. Capturas «antes» con el guion `vista_arcana --capturas`.
2. Sombreador: losas, color y flujo; quitar la rejilla. Captura y GIF.
3. Distorsión del fondo y disolución con forma de niebla. Comprobar que no arrastra siluetas.
4. `RuinaArcana` y su unitaria; sustituir las mallas en `ArcanoCamara` sin tocar colisiones.
5. Niebla, motas y bordes deshilachados.
6. Comprobaciones en `vista_arcana`; romperlas a propósito. Enseñar a Álvaro capturas antes/después y un GIF en
   movimiento; ajustar valores.
7. Actualizar el conocimiento.
8. `pruebas.bat cambios`.

## Criterios de aceptación

- [ ] **CA1** — No queda ninguna rejilla ni junta recta regular; las losas son irregulares. · captura y Álvaro
  - Evidencia: sin rejilla y losas de Voronoi giradas (`recursos/despues_puente.png`); falta el visto bueno de Álvaro.
- [ ] **CA2** — Se ve turquesa dominante con violeta, en movimiento lento, y el fondo se deforma a través del suelo. · GIF y Álvaro
  - Evidencia: `recursos/ruina.gif`; falta el visto bueno de Álvaro.
- [x] **CA3** — Pilares rotos, pretiles mellados y bordes deshilachados; ningún pilar ni pretil visible es un `BoxMesh`. · guion `vista_arcana` y captura
  - Evidencia: `vista_arcana` («ni pilares ni pretiles arcanos son cajas») y `recursos/despues_puente.png`.
- [ ] **CA4** — Se distingue de un vistazo dónde acaba lo pisable y el caballero se lee bien sobre el suelo. · captura y Álvaro jugando
  - Evidencia: reborde claro en las capturas; falta que Álvaro lo juegue.
- [x] **CA5** — El caballero no deja «fantasmas» en la distorsión. · captura de cerca sobre el puente
  - Evidencia: captura ampliada sobre el puente, sin halo alrededor del caballero.
- [x] **CA6** — Colisiones, límites, tapón, negación y fundido como antes. · `vista_arcana` y `prueba_arcano` en verde sin relajar nada
  - Evidencia: `vista_arcana` y `prueba_arcano` en verde sin cambiar comprobaciones anteriores.
- [x] **CA7** — El generador da la misma malla cada vez, dentro de las medidas y con ≤ 2.000 triángulos en total. · `prueba_arcano`
  - Evidencia: `prueba_arcano` (`ruina_determinista`, `ruina_medidas`, `ruina_triangulos`), rompiendo semilla y radio.
- [ ] **CA8** — Sin fugas ni `ERROR`; el arranque no sube más de 1 s. · `pruebas.bat cambios`
  - Evidencia: sin `ERROR` ni fugas en la batería completa; el arranque y los fps no se han medido aparte.

## Pruebas

- `prueba_arcano`: determinismo, medidas (pilar dentro de 0,4 × 0,4 m, altura pedida ± 0,05) y triángulos. Romper:
  semilla aleatoria; radio del pilar doblado.
- `vista_arcana`: las mallas de pilares y pretiles no son `BoxMesh`; el suelo lleva el material de suelo. Romper: volver
  a `_caja` en un pilar; vestir el suelo sin el parámetro.

## Riesgos

- El gusto: «etéreo» se valida a ojo; los valores son ajustables y puede haber una segunda ronda.
- La textura de pantalla en materiales transparentes puede ordenar mal con vasijas, motas o bruma (ver casos límite).
- Demasiada translucidez sobre un fondo oscuro puede esconder el borde: el reborde claro es obligatorio.

## Preguntas abiertas

- (Ninguna.)

## Historial

- 2026-12-22 — creada y aprobada por Álvaro.
- 2026-12-22 — implementada. Batería completa: un fallo intermitente en `tutorial_combate1` (aviso de fijar), verde al repetirlo dos veces.
