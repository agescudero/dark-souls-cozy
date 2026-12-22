# Cinco clips del esqueleto para «El Descenso de los Caídos»

- **Tarea:** `clips-esqueleto-descenso`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-22 · **Última revisión:** 2026-12-22

## Petición original

> Cuatro clips nuevos del esqueleto. Lee la ficha arte_reglas (obligatoria antes de animar), docs/esqueleto.md y
> docs/niveles/tutorial_05_prompt.md, beats ④, ⑤, ⑥ y ⑬.
>
> - jugar_tabas: en cuclillas, bucle con dos variantes (lanzar y protestar).
> - tocar_cuerno: se lleva el cuerno a la mandíbula y sopla, 0,8 s, con el fotograma del soplido marcado.
> - empujar: empuja un tronco con las dos manos, con el fotograma de soltar marcado.
> - golpear_escudo: golpea el escudo con la espada, 0,5 s, encadenable tres veces.
>
> Se añaden desde el script de Python, nunca editando el .glb. Comprueba holguras: la cabeza es enorme. Primero,
> enséñame una hoja con las poses clave y un GIF de cada uno desde la cámara del juego, y espera mi visto bueno.
>
> Hecha cuando: los cuatro están en el .glb regenerado, con su hoja y su GIF en arte/previews/, y doy el visto bueno.

Añadido en el refinado (Álvaro): un quinto clip, `golpear_suelo` (el ejército del beat ⑨).

## Resumen

Cinco animaciones nuevas para el esqueleto de espada y escudo, más el atrezo que necesitan (armas dejadas en el suelo y
cuerno). Es **solo arte**: el juego las usará en las tareas del tramo 5 (`t5-tabas-vigia`, `troncos-rodantes`,
`t5-ejercito`, `t5-muro-escudos`), que aquí no se tocan.

## Experiencia de juego buscada

Esqueletos con vida propia, «dark souls cozy»: travieso, nunca gore. Cada gesto se tiene que leer desde la cámara
isométrica (inclinación 35,264°, azimut 45°, alto visible 8,5 m), con gestos amplios de torso, cabeza y brazos.

## Alcance

- **Incluye:** los clips `jugar_tabas`, `jugar_tabas_lanzar`, `jugar_tabas_protestar`, `tocar_cuerno`, `empujar`,
  `golpear_escudo`, `golpear_suelo` en `esqueleto_v1_animado.glb`; atrezo (espada clavada, escudo apoyado, cuerno);
  holguras; hoja y GIF; comprobación unitaria; fichas.
- **No incluye:** scripts, escenas ni lógica del juego (mostrar u ocultar armas, soltar troncos, sonidos, cambiar los
  clips provisionales); las tabas, el poste del cuerno y el tronco del juego (en las vistas, sustitutos); rodillas en el
  modelo; clips para las otras variantes (arquero, sin escudo, mago).

## Diseño

Todos a 24 fps, en el sitio, para la variante «espada». «Fotogramas» = valor `n` de `ANIMS`: en un bucle dura `n/24` s;
en uno suelto, `(n−1)/24` s (como los demás). Fotogramas clave iniciales, ajustables en el visto bueno.

| Clip | Fotogramas | Bucle | Gesto | Fotograma marcado (constante) |
|---|---|---|---|---|
| `jugar_tabas` | 48 | sí | Sentado, piernas abiertas hacia delante, tabas en medio; respira, mira las tabas | — |
| `jugar_tabas_lanzar` | 30 | no | Recoge con la derecha, agita y lanza entre las piernas; asoma a ver. Empieza y acaba en la pose base | `F_LANZAR_TABAS` = 14 |
| `jugar_tabas_protestar` | 30 | no | Echa la cabeza atrás y abre los brazos (sin subirlos sobre el hombro), señala las tabas, palmada al suelo. Empieza y acaba en la pose base | `F_PROTESTA` = 8 (el chasquido) |
| `tocar_cuerno` | 20 (0,79 s) | no | Levanta el cuerno a la mandíbula (1–8), sopla hinchando el pecho (9–16), lo baja | `F_SOPLIDO` = 9 |
| `empujar` | 24 | no | Se agacha, apoya las dos manos en el tronco, carga el peso y da el empujón; se endereza | `F_SOLTAR_TRONCO` = 14 |
| `golpear_escudo` | 13 (0,5 s) | no | Desde la guardia, la hoja golpea la cara del escudo por delante y vuelve. Fotograma 1 = 13 = pose de `guardia`: tres seguidos sin salto | `F_GOLPE_ESCUDO` = 7 |
| `golpear_suelo` | 13 (0,5 s) | no | De pie y formado, alza la hoja a la altura del pecho y la descarga por delante: la punta toca el suelo y vuelve al reposo | `F_GOLPE_SUELO` = 8 |

**Armas fuera de las manos** (`jugar_tabas*`, `tocar_cuerno`, `empujar`): la espada queda clavada y el escudo apoyado en
el suelo a su lado; al alertarse vuelven a las manos. El clip anima las manos vacías. El cambio (ocultar las mallas de
las manos y mostrar el atrezo) lo programa cada tarea del tramo.

### Contrato con las tareas del tramo

- **Nombres de clip y fotogramas marcados:** los de la tabla. Quedan en `docs/esqueleto.md`; cada script del juego pone
  su constante (como `F_SOLTAR` en `esqueleto_mago.gd`).
- **Atrezo** `arte/exportados/esqueleto/atrezo_esqueleto_v1.glb` (copia en `juego/arte/esqueleto/`): nodos
  `espada_clavada` y `escudo_apoyado`, colocados respecto al origen del esqueleto (se instancia con su misma
  transformación; una sola disposición que no estorbe a ninguno de los tres gestos), y `cuerno` (origen en el punto de
  agarre; la misma pieza cuelga del poste y va en la mano del clip, con su transformación local documentada).
- **Vigía:** al llegar al poste **se gira hacia el corrillo (sur)** y sopla mirando a quien le persigue.
- **Tabas:** las dos van cara a cara con `jugar_tabas`; el juego dispara `lanzar` en una y `protestar` en la otra cada
  3–5 s.
- **Leñero:** el tronco (0,5 m de diámetro, eje a 0,25 m) está quieto hasta `F_SOLTAR_TRONCO`. La distancia del origen
  del esqueleto al eje la fija esta tarea al medir (orientativa: 0,45–0,55 m) y se anota en `docs/esqueleto.md`. Ojo:
  `tutorial_05_prompt.md` ⑥ separa al leñero (x = 34,4) y la salida del tronco (x = 36,3) 1,9 m; `troncos-rodantes`
  tendrá que acercar uno al otro.

### Casos límite

- Alertado, golpeado o muerto a mitad de un gesto: el motor funde a otro clip; ningún clip necesita salida propia.
- `golpear_escudo` encadenado ×3: sin salto entre repeticiones (misma pose en 1 y 13, también la capa).

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Armas al jugar, soplar y empujar | En el suelo a su lado | Que desaparezcan (se nota el truco); no soltarlas (empujar y soplar no se leen) | Álvaro |
| Postura de las tabas | Sentado, piernas abiertas | De rodillas (parece un rezo); añadir rodillas (cambia el modelo y todos los clips). Sustituye al «en cuclillas» pedido | Álvaro |
| Soplido del vigía | Girado hacia el corrillo | Mirando al poste: casi de espaldas, el cuerno queda tapado | Álvaro |
| Golpe de suelo del ejército | Quinto clip `golpear_suelo` | Dejarlo con un tajo sin daño | Álvaro |
| Variantes de las tabas | Bucle base + dos clips sueltos | Dos bucles: el juego no podría marcar el ritmo de 3–5 s | Claude |
| Atrezo | `.glb` aparte, hecho aquí | Mallas dentro del esqueleto: se verían en todos hasta que el código las ocultara | Claude |
| Vistas para el visto bueno | Renders de Blender con la elevación y el ángulo de la cámara del juego | Capturas en Godot: exigen exportar antes de aprobar | Claude |

## Impacto en lo existente

- `arte_reglas`: los clips nuevos van en `ANIMS` **antes** de `rodar`, `recibir_dano` y `caer_bocabajo` (el reposo del
  `.glb` sale del último). Export solo con `PERSONAJE == "esqueleto"`: los demás `.glb` no se regeneran.
- `golpear_suelo` no está en la lista de clips de `tutorial_05_prompt.md` §6 ni en `tutorial_05_tareas.md`.
- Ningún clip existente ni mecánica cambia.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `arte/personajes/caballero/animaciones_v3.py` | Funciones de los 7 clips y sus constantes, filas en `ANIMS`, atrezo y sustitutos (tronco, tabas) en `renderizar()` |
| `arte/personajes/caballero/comprobar_choques.py` | Medidas nuevas del esqueleto (ver «Arte y sonido») |
| `arte/personajes/esqueleto/esqueleto_v1.py` | Sacar espada y escudo a funciones reutilizables, sin cambiar el modelo (`huella.py`) |
| `arte/personajes/esqueleto/atrezo_esqueleto_v1.py` | **Nuevo:** espada clavada, escudo apoyado, cuerno |
| `arte/exportados/esqueleto/`, `juego/arte/esqueleto/` | `.glb` regenerado y atrezo (con `importar_personaje.gd` en su `.import`) |
| `juego/pruebas/unitarias/prueba_modelos.gd` | Comprobación de los clips y nodos nuevos |
| `arte/previews/esqueleto/` | Hoja y GIF por clip |
| `docs/esqueleto.md`, `docs/niveles/tutorial_05_prompt.md` (§6), `tutorial_05_tareas.md` | Clips, fotogramas, distancia al tronco, quinto clip |

## Conocimiento

- **Leer para implementar:** `ia/conocimiento/estructura/arte_reglas.md` (obligatoria), `estructura/arte.md`,
  `estructura/herramientas.md`, `estructura/pruebas.md`; `docs/esqueleto.md`.
- **Actualizar al terminar:** `estructura/arte.md` (script de atrezo, clips nuevos; palabras clave: tabas, cuerno,
  empujar, atrezo), `estructura/INDICE.md` si cambian las palabras clave, `arte_reglas.md` si sale alguna lección. No
  hay ficha de mecánica nueva: nada se ve aún en el juego.
- **Corregido durante el refinado:** nada.

## Arte y sonido

- **Poses:** por dirección (`br`, `esp`, `esc`), como el resto. Brazos cortos y sin codos, cabeza enorme: nada por
  encima del hombro; el cuerno salva con su curva la distancia de la mano a la mandíbula (≈ 0,3 m, ajustable).
- **Sentado:** raíz baja y piernas adelante y abiertas; claves pegadas al suelo (`suelo`), capa apoyada sin atravesarlo.
- **Holguras** (todos los fotogramas, ≥ 0 salvo contacto buscado; si un cruce ya existe en `reposo`, se mide el exceso):
  - tabas: manos–cabeza/torso, cuerpo y capa–suelo, piernas–capa, armas del suelo–cuerpo;
  - cuerno: cuerno–calavera (la boquilla toca la mandíbula, ±0,5 cm), manos–cabeza/torso, armas del suelo–cuerpo;
  - empujar: tronco–cabeza, coraza y piernas; manos–tronco en contacto (±1 cm) hasta soltar; armas–tronco;
  - golpear_escudo: escudo–calavera, hoja–cabeza/coraza/suelo, hoja–escudo en contacto en `F_GOLPE_ESCUDO` (±1 cm);
  - golpear_suelo: hoja–cabeza/coraza, escudo–calavera, punta–suelo ±1 cm en `F_GOLPE_SUELO` y ≥ 0 antes.
- **Triángulos:** el esqueleto no cambia (10.888); el atrezo, lo mínimo (espada y escudo son sus mismas mallas).
- **Sonidos:** ninguno.
- **Vistas:** hoja de poses clave y un GIF por clip (tabas: las dos enfrentadas; `golpear_escudo`: ×3 seguidos), con
  inclinación 35,264° y el personaje orientado como en el nivel. Ángulo de la cámara respecto a su frente: tabas,
  casi de frente una y de espaldas la otra; cuerno y golpear_escudo, 45° por su izquierda; empujar, 45° por su derecha;
  golpear_suelo, de frente. Comprobar el signo del azimut de `kit.camera` con un render antes de fiarse. Sin Pillow:
  GIF con un codificador propio en el Python de Blender, en el scratchpad (como en `clip-mirar-baston`), sin descargar
  nada.

## Plan de implementación

1. Extraer espada y escudo en `esqueleto_v1.py` (huella idéntica) y crear `atrezo_esqueleto_v1.py`.
2. Animar los clips (`SOLO=<clip>`, sin exportar) y ampliar `comprobar_choques.py` hasta dejar las holguras en verde.
3. Hoja y GIF de cada uno en `arte/previews/esqueleto/`. **Parar y esperar el visto bueno de Álvaro.** Iterar.
4. Con el visto bueno: exportar `.glb` y atrezo, copiar a `juego/arte/esqueleto/`, `--import`.
5. Comprobación en `prueba_modelos.gd`, rompiéndola a propósito; `pruebas.bat cambios`.
6. Actualizar docs y conocimiento.

## Criterios de aceptación

- [x] **CA1** — `esqueleto_v1_animado.glb` trae los 7 clips con la duración de la tabla y conserva los anteriores. ·
  *Cómo:* `prueba_modelos`
  *Evidencia:* `prueba_modelos · clips_del_descenso` (rota a propósito: falla).
- [x] **CA2** — El atrezo tiene `espada_clavada`, `escudo_apoyado` y `cuerno`. · *Cómo:* `prueba_modelos`
  *Evidencia:* `prueba_modelos · atrezo_del_esqueleto` (rota a propósito: falla).
- [x] **CA3** — Holguras de «Arte y sonido» cumplidas en los 7. · *Cómo:* `comprobar_choques.py -- personaje esqueleto <clips>`
  *Evidencia:* `comprobar_choques.py`. Con excepciones aceptadas por Álvaro: ≤ 5 mm con el ribete de la gola; sentado, faldón y bolsas hasta 15 cm bajo el suelo y capa hasta 5,4 cm.
- [x] **CA4** — `golpear_escudo` encadena ×3 sin salto. · *Cómo:* prueba (pose inicial = final) y GIF
  *Evidencia:* prueba de pose inicial = final y `golpear_escudo.gif`.
- [x] **CA5** — El modelo del esqueleto no cambia. · *Cómo:* `huella.py` antes y después
  *Evidencia:* `huella.py` idéntica en las cuatro variantes.
- [x] **CA6** — Hoja y GIF de cada clip en `arte/previews/esqueleto/`, aprobados **antes** de exportar. · *Cómo:* Álvaro
  *Evidencia:* `arte/previews/esqueleto/`; visto bueno de Álvaro el 2026-12-22, antes de exportar.
- [x] **CA7** — Batería en verde. · *Cómo:* `pruebas.bat cambios`
  *Evidencia:* `pruebas.bat cambios` cayó a la completa: un fallo de tiempos en `t3_fase4` (57 guiones), que solo pasa 21/21.

## Pruebas

En `prueba_modelos.gd`: clips del esqueleto (nombre y duración), pose inicial = final en `golpear_escudo`, nodos del
atrezo. Romper: quitar un clip de `ANIMS`, cambiar una duración, renombrar un nodo, y ver cada fallo.

## Riesgos

- Manos al tronco y cuerno a la mandíbula con brazos tan cortos y esa cabeza: puede pedir inclinar mucho el torso o
  alargar el cuerno.
- La capa al sentarse puede atravesar el suelo o las piernas (muelles).
- `prueba_salud` puede exigir dar de alta el `.glb` de atrezo (categoría de triángulos, ficha de estructura).
- Las tareas del tramo tienen ya worktrees abiertos (no leídos): comprobar que ninguna haya creado otro cuerno u otros
  nombres de clip.

## Preguntas abiertas

- (Ninguna.)

## Historial

- 2026-12-22 — creada. Álvaro decide armas en el suelo, sentado en vez de cuclillas, vigía girado y quinto clip.
- 2026-12-22 — aprobada por Álvaro.
- 2026-12-22 — implementada. Desviaciones: clips en `clips_esqueleto.py`; `golpear_escudo` es bucle de 12 (mismos 0,5 s); tronco a 0,45 m; la protesta tuerce el torso y el golpe de escudo cruza por delante de su cara (iteración aprobada).
