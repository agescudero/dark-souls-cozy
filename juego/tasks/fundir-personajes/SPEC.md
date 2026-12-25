# Fundir las piezas de todos los personajes

- **Tarea:** `fundir-personajes`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-25 · **Última revisión:** 2026-12-25

## Petición original

> Todos los personajes del juego pasan de cientos de piezas a unas pocas, sin cambiar su aspecto. Lee las fichas
> arte_reglas, arte, personajes y acabado_visual, y la medición de rendimiento-base.
>
> - Una solución común para todos, no una por modelo: en el script que los genera o al cargarlos. Compara las dos y
>   proponme una.
> - Junta por material; si se puede, color por vértice y un material compartido.
> - Quedan aparte las piezas que se muestran, ocultan o cambian (armas, escudo, yelmo, atuendos, sombrero) y las que
>   brillan o usan otro sombreador.
> - Revisa el código que recorre las MeshInstance3D de un personaje (destellos, tintes, desvanecidos).
> - Presupuesto: 15 superficies por personaje, 25 el caballero.
> - Primero solo un aldeano: enséñame capturas y medición y espera mi visto bueno.
>
> Hecha cuando: todos cumplen el presupuesto, las animaciones y los cambios de atuendo se ven igual y la batería pasa.

## Resumen

Al importar cada `.glb` de personaje, Godot une sus piezas en pocas mallas con piel y un material compartido que lleva
color y acabado en cada vértice. Se amplía lo que `aligerar-vecinos` ya hace con los 12 aldeanos. No cambia ningún
`.glb` ni script de Blender.

## Experiencia de juego buscada

El mismo juego a la vista, con menos órdenes de dibujo donde hay muchos personajes.

## Alcance

- **Incluye:** los personajes de `juego/arte/{aldeano,arquero,caballero,capitan,curandero,esqueleto,esqueleto_mago,
  esqueleto_sin_escudo,hechicero_oscuro,mago_negro,realeza,rume,sacerdote}/*_animado.glb`, y adaptar el código que usa
  sus piezas sueltas.
- **No incluye:** tocar `arte/` (Python) o los `.glb`; escenario, atrezo (`atrezo_esqueleto`, `sombrero_caido`,
  `armas_rotas`); abaratar animaciones o física; cambiar el presupuesto de triángulos.

## Situación de partida (medido 2026-12-25, `recursos/contar.gd`)

| Personaje | Superficies | Rigs de tela |
|---|---|---|
| Aldeanos (ya unidos) | 18–21 + 1 de sombra | 3–5 |
| Esqueletos y arquero | 121–142 | 1 |
| Realeza, curandero, hechicero oscuro, mago negro, sacerdote | 62–134 | 4–7 |
| Rumes | 157–162 | 4–5 |
| Capitán | 246 | 2 |
| Caballero (con las ocultas) | 321 | 10 |

`rendimiento-base` (ahorro de ms quitando los personajes del todo, techo de lo que se puede ganar aquí): ejército 58 %,
aldea 34 %, cámara de la llama 29 %, poblado Rume y panorámica 12 %. Órdenes de dibujo en la cámara: 3.370, 556 sin
personajes. Animar cuesta aparte (24–40 %) y unir no lo quita.

## Diseño

### Dónde se une
En la importación (`importar_personaje.gd` → `unir_personaje.gd`). Sin coste de arranque.

### Qué se une
- **Piezas rígidas:** las partes (`torso`, `cabeza`, `mano_R`…) pasan a huesos de `Huesos`; una malla por **grupo**.
- **Tela:** se unen las mallas de un mismo esqueleto de tela (mismo `Skin` y transformación). No se funden
  esqueletos. Sigue proyectando la textura con la posición deformada, como hoy (no usa `CUSTOM0`): se ve igual.
  `capa_tela` y `penacho` del caballero y del capitán no se mezclan con lo que no se tiñe: hoy `Aliado` y
  `CuerpoCaido` tiñen por nombre exacto, y el resultado tiene que ser el mismo.
- **Material compartido:** un solo recurso (p. ej. `arte/personaje_comun.tres`) para todo lo liso, **incluida la
  madera**. Por vértice: color, rugosidad, metal, especular, fuerza del relieve, contorno, capa de detalle (poro,
  tejido o hebras) y su escala, hueco negro (`*_vacio`), y especie de madera (dos colores, anillos, contraste,
  oscurecer). Ojo: el color de vértice no pasa solo de sRGB a lineal como `source_color`.
- **Aparte, con su material:** lo que brilla (emisivo) y cualquier otro sombreador. Se unen entre sí si son del mismo
  material y grupo.
- **Tintes** (ropa del vecino, ropa apagada del refugiado, capa del aliado y de los cuerpos, cuerpo caído apagado): por
  parámetro de instancia del sombreador (marca en el vértice de qué es «ropa» o «capa»), no copiando materiales.

### Grupos que quedan separados
Un grupo es una malla propia que se puede mostrar, ocultar o buscar. Las mallas que el código busca por nombre
conservan ese nombre.

| Personaje | Grupos además del cuerpo y la tela | Regla |
|---|---|---|
| Caballero | coraza, yelmo, túnica, sombrero, espada, bastón, `baston_cristal`, escudo, `escudo_borde`, tres `funda_*` | La de `AparienciaJugador._clasificar_piezas()` (la mano va con su arma, como hoy); yelmo = coraza bajo `cabeza` |
| Esqueletos | `pupila*`; `escudo_borde`; cada mano; lo que la silueta no enseña (`MarcaDelatora.SIN_HUESO`) | Separar de modo que `ArmasDejadas` y la silueta oculten exactamente lo de hoy |
| Arquero | además, `flecha_mano` | |
| Mago negro | sombrero, bastón, grimorio | |
| Hechicero oscuro | bastón y `llama` | |
| Vecinos, realeza, Rumes, demás | solo lo que algún script oculte o busque | Revisar con `grep` al llegar a cada uno |

| Parámetro | Valor | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Presupuesto de superficies | 15; caballero 25. Cuenta todas las superficies del modelo, ocultas incluidas; no la malla de solo sombra | no | `PresupuestoTriangulos` (o junto a él) |
| Qué archivos se unen | lista explícita mientras dure el piloto; al final, todos los `*_animado.glb` de `ASIGNACION` | sí | `importar_personaje.gd` |

### Casos límite
- **Anclas:** una malla con piel no se mueve como nodo. La flecha clavada en el escudo (`punto_anclaje`), la luz del
  cristal (`encender_cristal`), `LuzLlama` y cualquier `global_position` o hijo colgado de una pieza necesitan un ancla
  `Node3D` bajo un `BoneAttachment3D`, con la transformación que tenía la pieza.
- **Partes buscadas por nombre** (`find_child("mano_R")`, `"torso"`, `"cabeza"`…): un `BoneAttachment3D` con ese nombre
  por cada parte que se busque. Escribir en él **no** mueve el hueso: quien posa partes posa el hueso.
- **`Animador`:** las capas de guardia y brazos filtran por rutas (`/torso`, `hombro_`, `rig_capa`). Con huesos hay que
  filtrar por el hueso y sus descendientes. Lo comparten todos: mismas poses antes y después.
- **`CuerpoCaido`:** posa piernas, cabeza y hombros; calcula la caja de colisión con las mallas sin piel (con todo unido
  saldría la caja por defecto); oculta por nombre; apaga materiales; `armas_enteras()` copia las mallas de las manos
  (los vértices ya van en los ejes de su parte). `tutorial_inicio.gd` (≈ l. 231) carga el mismo modelo: revisarlo.
- **`MontonHuesos`:** copia las mallas de cada parte del esqueleto sin escudo; tendrá que sacar los triángulos por hueso.
- **`MarcaDelatora`:** oculta por principio de nombre. **`ArmasDejadas`:** oculta lo que cuelga de las manos.
- **Destellos y desvanecidos** (`Efectos.destello/brillo`, `CambioAtuendo`, `Refugiado.transparency`): funcionan sobre
  mallas enteras; `brillo` del canto exige que `escudo_borde` siga siendo su propia malla.
- **`PresupuestoTriangulos.conjuntos()`** reparte coraza y túnica por nombre y padre: pasar a grupos.
- **`AparienciaJugador._preparar_mallas()`** duplica materiales y pone la capa visual 2: con el material compartido no
  hay que duplicar (los tintes van por instancia), pero la capa 2 sigue.
- **Sombra:** una malla de solo sombra para lo que siempre está; cada grupo que se oculta proyecta la suya (o ninguna
  visible de más). Sin niveles de detalle en las mallas unidas (sombras algo más redondas, ≈ 3 px; como los vecinos).
- **Mago negro:** pistas de escala (ver `arte_reglas`, «Escala animada»).
- **Reimportar:** cambiar el script no reimporta. Cambiar `nodes/root_name` en los `.import` afectados. Godot puede
  reescribir los `.import` de `arte/texturas/` sin mipmaps: `git checkout -- juego/arte/texturas` y reimportar.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Dónde se une | Al importar | Scripts de Blender: ~11 generadores, animaciones y holguras, y regenerar todos los `.glb`. En cada arranque: sube el arranque | Álvaro |
| Piloto | Un aldeano **y un esqueleto** (con escudo) antes de seguir | Solo el aldeano: ya está casi unido y no enseña ni ganancia ni riesgos | Álvaro |
| Partes como huesos | Sí | Una malla por parte (conserva nodos, menos código): el caballero daría ~30 y el mago negro ~18 | Claude |
| Madera | Dentro del material compartido (rama del sombreador), aunque hoy sea otro sombreador | Aparte: los esqueletos, que son de madera, doblarían grupos y rozarían las 15 | Claude (vetable) |
| Yelmo | Grupo propio, aunque hoy ningún código lo oculta | Dentro de la coraza: la petición lo cita | Álvaro |
| Cuerpos caídos y montón de huesos | Se adaptan para leer el modelo unido | Importar una segunda copia sin unir: duplica recursos | Claude |

## Impacto en lo existente

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/arte/importar_personaje.gd`, `unir_personaje.gd` | grupos, color por vértice, tela, anclas, material compartido |
| `juego/arte/shaders/personaje_unido.gdshader` (y `madera.gdshader` como referencia), material compartido nuevo | |
| `juego/arte/*/*.glb.import` | forzar la reimportación |
| `juego/arte/presupuesto_triangulos.gd` | conjuntos por grupo; presupuesto de superficies |
| `juego/scripts/personajes/animador.gd` | filtros de guardia y brazos |
| `juego/scripts/personajes/{apariencia_jugador,cambio_atuendo,enemigo,esqueleto,arquero,aldeano,refugiado,aliado,armas_dejadas,marca_delatora,luz_llama,esqueleto_mago,mago_negro}.gd` | mallas, anclas y tintes |
| `juego/scripts/escenario/{cuerpo_caido,monton_huesos,tutorial_inicio,combate_mago_negro}.gd` | modelo unido |
| `juego/pruebas/unitarias/prueba_modelos.gd`, `prueba_salud.gd` | superficies, poses, colores |
| guiones `contraparry equipo funda poblado t5_cornisa t5_ejercito_memorial t5_memorial t5_refugiado t5_vigia tutorial_decorado tutorial_inicio recarga_efectos` | los que miran mallas o materiales por nombre |

## Conocimiento

- **Leer para implementar:** `estructura/{arte,arte_reglas,personajes,jugador,escenario_objetos,pruebas}.md`,
  `mecanicas/acabado_visual.md`; `equipo.md` y `vida_muerte_reaparicion.md` al llegar al caballero y a los cuerpos.
  Antecedente: `juego/tasks/aligerar-vecinos/SPEC.md` (CA3–CA8).
- **Actualizar al terminar:** `estructura/arte.md` (unión, grupos, material compartido), `estructura/personajes.md`
  (modelo sin nodos de parte, anclas), `estructura/jugador.md`, `estructura/escenario_objetos.md`, `arte_reglas.md`
  (regla: personaje nuevo dentro del presupuesto de superficies), `pruebas.md`.
- **Corregido durante el refinado:** nada.

## Arte y sonido

Sin modelos, animaciones ni sonidos nuevos.

## Plan de implementación

1. **Base, antes de tocar nada:** con el PC libre, puntos `aldea`, `camara_llama` y `ejercito` de `rendimiento-base`
   (órdenes de dibujo, ms, p99; 3 pasadas), arranque, y fotos repetibles de aldeano y esqueleto (cerca y zoom normal).
2. Material compartido y unión con color por vértice; aplicarlo solo a `aldeano_granjero`. Comparar fotos.
3. Grupos, anclas, `Animador` y código de esqueletos; aplicarlo a `esqueleto_v1`. Comprobar clips, parry (brillo del
   canto), dejar y tomar las armas, silueta, montón de huesos (no cambia aún: usa el sin escudo).
4. **Parada obligatoria:** enseñar a Álvaro capturas antes/después y la medición de los dos, y **esperar su visto
   bueno**. Sin él no se sigue.
5. Resto de aldeanos y los otros tres esqueletos y arquero (incluye `MontonHuesos`).
6. Caballero (equipo, fundas, atuendos, cuerpos caídos, aliado).
7. Realeza, capitán, sacerdote, curandero, hechicero oscuro, mago negro y Rumes.
8. Borrar el camino antiguo de unión, medir otra vez, arranque, fotos de todos y batería.
9. Actualizar el conocimiento.

Cada paso deja el juego funcionando: solo se unen los archivos de la lista.

## Criterios de aceptación

- [x] **CA1** — Cada personaje ≤ 15 superficies y el caballero ≤ 25 (definición de la tabla) · `prueba_salud`
- [x] **CA2** — En cada modelo y clip (fotogramas de muestra), cada vértice queda a ≤ 1 mm de donde estaba sin unir,
  también con las capas de guardia y brazos · `prueba_modelos` (ampliar `vecinos_unidos`)
- [x] **CA3** — Mismos triángulos visibles, y cada vértice conserva color y acabado de su material · `prueba_modelos`
- [x] **CA4** — Los cambios de atuendo y arma, fundas, sombrero, armas dejadas y silueta enseñan lo mismo que hoy ·
  guiones `equipo`, `funda`, `atuendo_rapido`, `t5_vigia`, `t3_sombrero`
- [x] **CA5** — Destellos, tintes, desvanecido, flecha clavada, luz del cristal y de la llama como hoy · guiones y captura
- [ ] **CA6** — Capturas antes/después de todos, de cerca y a zoom normal · Álvaro no nota la diferencia
- [x] **CA7** — Tabla de antes y después (órdenes de dibujo, ms, p99) en los tres puntos, sin empeorar ninguno ·
  `recursos/tabla.md`
- [x] **CA8** — El arranque no sube más de 1 s · medida antes y después
- [x] **CA9** — Visto bueno de Álvaro al piloto antes del paso 5 · Álvaro

## Pruebas

**Bloques:** casi todos, porque toca a todos los personajes:
`pruebas.bat cambios @mec.combate @mec.equipo @mec.partida @demo @t1 @t2.santuario @t2.foso @t3 @t4 @t5.mapa @t5.muro
@t5.terraplen @t5.zarzal @t5.vigia @t5.explanada`. En el piloto basta `pruebas.bat cambios @mec.combate @demo @t5.vigia`.

Sin guiones nuevos: se amplían `prueba_modelos`, `prueba_salud` y los guiones citados. Romper a propósito: dejar un
grupo sin unir (superficies), mover 1 cm un hueso, quitar el filtro de guardia, anular un tinte, dejar la flecha sin
ancla, unir el canto del escudo con el escudo.

## Riesgos

- El material compartido puede no calcar el `StandardMaterial3D` (color lineal, unshaded, relieve): validarlo en el
  piloto, de cerca.
- El sombreador hace más trabajo por píxel (tres texturas de detalle y madera): medir la GPU.
- La ganancia tiene techo (ver «Situación de partida»); en la aldea será pequeña porque ya estaba unida.
- Si algún personaje no cabe en el presupuesto sin cambiar el aspecto, parar y contárselo a Álvaro.

## Preguntas abiertas

- (Ninguna.)

## Historial

- 2026-12-25 — creada y aprobada por Álvaro (con la madera en el material compartido y la batería por bloques).
