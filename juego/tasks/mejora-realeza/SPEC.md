# Mejora de la realeza: ropas que se mueven como tela, estándar de rostros y tronos de madera

- **Tarea:** `mejora-realeza`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-08 · **Última revisión:** 2026-12-08

## Petición original

> Me gusta el resultado, pero quiero darle un poco más de naturalidad al rey y la reina. Sus ropas son muy rigidas,
> tanto los faldones de la túnica como las mangas de la reina. Deberían ser más flexibles y naturales.
> Sobre los rostros, me gusta como ha quedado, este debería ser el estandar a partir de ahora cuando sea necesario
> representar el rostro de algún personaje.
> Los tronos son de ladrillo, deberían ser tronos de madera, propios de la realeza

(El nombre llegó como `MEJORA_REALEZA`; normalizado a `mejora-realeza`.)

## Resumen

Las cuatro variantes de la realeza (`rey`, `rey_oscuro`, `reina`, `reina_oscura`, ver `docs/realeza.md`) pasan a
tener ropas que se leen y se mueven como tela. Cambian los faldones del manto del rey y la falda de la reina, las
mangas de los dos y la capa del rey: más blandos, con más articulaciones y con pliegues en la forma. Se corrige
además el defecto conocido de la carrera. Las caras de la realeza quedan como **estándar de rostro** del proyecto y
su código pasa al kit. Los tronos de la sala del trono dejan de ser cajas de piedra: se modelan en madera oscura con
oro y terciopelo.

## Experiencia de juego buscada

En la sala del trono, al verlos pasear, la ropa acompaña al cuerpo con retraso y vaivén: el bajo de la falda ondea
al andar y se abre al correr, las mangas acampanadas se balancean con los brazos y la capa flota detrás. Quietos,
los pliegues del bajo ya dicen «tela» y no «campana de plástico». Nada exagerado: tela pesada de corte, no seda al
viento. Los tronos tienen que leerse como muebles regios desde la cámara isométrica: respaldo alto con remates,
oro en los filos y un cojín del color de cada monarca.

## Alcance

- **Incluye:**
  - Faldones del manto (rey) y falda (reina): más cadenas y más huesos, muelles más blandos y pliegues ondulados en el bajo.
  - Mangas acampanadas de la reina y mangas del manto del rey (bajo las hombreras), ahora con muelles y con pliegues en el bajo.
  - Capa del rey más suelta: más cadenas, más blanda y con pliegues verticales.
  - Corrección del defecto de la carrera: el manto del rey se arrugaba por delante y los zapatos de la reina asomaban atravesando la tela.
  - Nuevas medidas de holgura en `comprobar_choques.py`: tela contra piernas y mangas contra manos.
  - El estilo de rostro de la realeza como estándar en `docs/biblia_arte.md`; su código pasa a `arte/kit/kit.py`.
  - Dos tronos de madera (rey y reina) modelados por código en Blender, que sustituyen a los cuatro bloques de piedra `trono_*` de `Nivel.BLOQUES`.
- **No incluye:**
  - Que la realeza se siente en los tronos: necesita un clip `sentarse` y lógica de ir al trono. Posible tarea futura.
  - Cambiar el pelo, la corona, los colores o la cara de la realeza: el rostro gusta tal cual.
  - Clips nuevos: siguen solo `reposo`, `caminar` y `correr`.
  - Tocar al hechicero o a otros personajes. El hechicero también usa `rig_faldon` y debe seguir exactamente igual.
  - Rehacer el estrado, las columnas o el resto de la sala.

## Diseño

### Tela (Blender: `arte/personajes/realeza/realeza_v1.py` → v1.2, y `animaciones_v3.py`)

Todo se hornea en los clips, como hasta ahora: los muelles los simula `animaciones_v3.py` en `cadenas()` y se graban
en cada clip.

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Cadenas del faldón / falda | 16 (antes 10) | sí | `realeza_v1.FALDON_CADENAS`; `cadenas()` cuenta las cadenas del rig, sin número fijo |
| Huesos por cadena del faldón | 3 (antes 2) | sí | `realeza_v1._faldon` |
| Rigidez del faldón (de la raíz a la punta) | `[0, 0.12, 0.06, 0.035]` (antes `[0, 0.2, 0.12]`) | sí | `animaciones_v3.cadenas()` (solo realeza) |
| Amortiguación / gravedad / arrastre del faldón | 0,11 / 0,6 / 0,5 | sí | ídem |
| Puntos por aro del faldón | 48 (antes 24), para que quepan los pliegues | sí | `_faldon` |
| Pliegues del bajo | rey 12 y reina 14, de amplitud radial 0 en la cintura → 1,2 cm en el bajo (onda senoidal) | sí | `_faldon(pliegues=, amplitud=)` |
| Mangas de la reina | campana con piel: 6 cadenas × 2 huesos por manga (`rig_manga_R/L`, colgados de `hombro_R/L`) y 6 pliegues en el bajo | sí | nuevo `_manga()` en `realeza_v1.py` |
| Mangas del rey | misma función `_manga()`, más corta y algo acampanada, bajo la hombrera; 6 × 2 | sí | ídem |
| Rigidez de las mangas | `[0, 0.15, 0.08]`, amortiguación 0,1, gravedad 0,5 | sí | `cadenas()` |
| Capa del rey | 5 cadenas × 3 huesos (antes 3 × 3), rigidez ×0,7 respecto a la actual, ondas verticales de 0,8 cm | sí | `_capa` y `cadenas()` |
| Suelo mínimo de las juntas del faldón | 0,04 m (`SUELO_FALDON`, ya existe) | sí | `animaciones_v3.py` |
| Presupuesto de triángulos | ≤ 7.000 por variante (hoy, rey 6.512); son personajes secundarios | sí | lo imprime `realeza_v1.py` |

**Colisiones de la tela** (`animaciones_v3.py`):

- **Faldón:** sigue chocando con el tronco y con las cápsulas de las piernas. Las cápsulas se ajustan a las medidas
  reales de la realeza: piernas y escarpes del rey, zapatos de la reina. Así el bajo deja de arrugarse hacia dentro
  por delante al correr y los zapatos ya no atraviesan la tela. **Sí pueden asomar por debajo del bajo** al adelantar
  el pie, como al andar con un vestido largo.
- **Mangas:** chocan con una cápsula del brazo y con la caja de la mano, para no meterse en ellos, y con el tronco.
- **Capa:** la colisión actual con el tronco (`radio_tronco`) y con el suelo.

### Estándar de rostros (`docs/biblia_arte.md`, `kit.py`)

- **Regla:** las caras siguen **tapadas por defecto** (yelmo, capucha, sombrero, calavera). Cuando un personaje
  necesite enseñar el rostro, se hace como la realeza, que es el estándar:
  - cabeza en elipsoide más estrecho que hondo y más alto que ancho (`CARA_S = (0,86, 0,92, 1,07)` sobre el radio del rostro);
  - **sin ojos ni boca**;
  - pinceladas de sombra gruesas (≈ 3,4 cm), finas al empezar y al acabar: una L invertida a cada lado (de la sien a la nariz bajo la ceja, y bajando por el lado de la nariz) y una casi recta más baja que marca la barbilla;
  - color de la sombra: la piel oscurecida (≈ ×0,7 en personajes «sanos»; más honda en corrompidos o criaturas, ×0,4);
  - excepción: ojos que brillan, solo en corrompidos o criaturas.
- **Código:** `_en_cabeza`, `_pincelada` y `_rostro` pasan de `realeza_v1.py` a `arte/kit/kit.py` (CLAUDE.md, «Arte
  como código», regla 3: una pieza que sirve a más de un personaje va al kit). Se parametrizan con el centro, el radio,
  la escala, el material de piel, el material de sombra y un material opcional de ojos. `realeza_v1.py` los llama
  desde el kit y la realeza no cambia ni un vértice.

### Tronos (Blender + Godot)

| Parámetro | Valor | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Script | `arte/escenario/trono/trono_v1.py` (variantes `rey`, `reina`; vistas en `arte/previews/trono/`) | no | nuevo |
| Exportados | `arte/exportados/trono/trono_{rey,reina}_v1.glb` → copia en `juego/arte/trono/` (con `import_script/path` a `importar_personaje.gd`, para el mismo acabado) | no | nuevo |
| Huella del trono del rey | 0,9 m de ancho × 1,0 m de fondo; asiento a 0,45 m sobre el estrado; respaldo hasta 1,6 m sobre el estrado | sí | `trono_v1.py` |
| Huella del trono de la reina | 0,9 × 1,0 m; asiento a 0,42 m; respaldo hasta 1,45 m (algo más bajo que el del rey) | sí | ídem |
| Madera | oscura, tallada: `#2E1F17` con vetas `#3B2A1F` | sí | ídem |
| Oro | el de la realeza sabia: `#D2A23A`, metálico | sí | ídem |
| Terciopelo (cojín y paño del respaldo) | rey azul real `#1F3F99`; reina cobalto `#1F48C8` | sí | ídem |
| Formas | respaldo alto con remate superior (rey: rombo, su emblema; reina: perfil de corona gótica), dos pináculos con bola dorada, brazos con postes torneados, patas con garra o voluta, filos dorados y cojín mullido | detalles, sí | ídem |
| Triángulos | ≤ 2.000 por trono | sí | ídem |
| Escenas | `juego/escenas/trono_rey.tscn` y `trono_reina.tscn`: `StaticBody3D` en la capa `Capas.ESCENARIO`, con dos cajas de colisión (asiento y respaldo) y el .glb como hijo | no | nuevas |
| Colocación | sobre el estrado, donde estaban los bloques: rey en x 7,5–8,4 y reina en x 8,8–9,7, con el respaldo contra z −3,0 y el asiento hacia +z. El suelo del estrado está a y = 0,3 | no | `demo.tscn`, nodo `SalaDelTrono/Tronos` (o hijo del nodo `Realeza`) |

Los cuatro bloques `trono_rey_asiento`, `trono_rey_respaldo`, `trono_reina_asiento` y `trono_reina_respaldo` salen de
`Nivel.BLOQUES`.

### Casos límite

- **El caballero salta encima del trono:** se apoya en la caja del asiento, como antes. No hay animación de sentarse.
- **Un deambulante choca con el trono:** el trono está en la capa del escenario, así que lo esquiva o se para. Su
  `paso_libre()` ya sirve.
- **Personajes que no usan estas piezas:** el hechicero y el caballero conservan sus cadenas tal cual. `cadenas()`
  solo aplica los valores nuevos cuando el rig viene de la realeza (`REALEZA_SI`), y el número de cadenas se lee del
  rig, no de una constante.
- **Clip `reposo`:** con la tela más blanda no debe quedar temblando. La amortiguación tiene que dejarla quieta
  antes del final del clip. Se ve en los fotogramas renderizados.
- **Variantes oscuras:** el faldón harapiento del rey corrompido mantiene su bajo desigual, ahora sumado a los
  pliegues. La capa harapienta, igual.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Alcance de la naturalidad | Blandas + pliegues en faldón, falda, mangas de los dos y capa del rey | Solo más blandas (quietas seguirían pareciendo campanas); solo faldón y mangas de la reina (Álvaro quiso más piezas) | Álvaro |
| Defecto de la carrera | Se arregla en esta tarea, midiendo tela contra piernas | Dejarlo para otra tarea (es el mismo sistema y al ablandar empeoraría) | Álvaro |
| Estilo de los tronos | Madera oscura tallada, oro y terciopelo del color de cada monarca; el del rey, algo más alto | Madera clara sencilla (menos solemne); gótica negra (choca con la pareja sabia) | Álvaro |
| Estándar de rostros | Caras tapadas por defecto; cuando se vea el rostro, el de la realeza | Caras descubiertas como norma general | Álvaro |
| Cómo se hacen los tronos | Modelo por código en Blender (kit) y .glb, con colisión de cajas en Godot | Bloques biselados del nivel (no dan brazos torneados, remates ni cojín) | Claude |
| Código del rostro | Al kit (`kit.py`) | Dejarlo en `realeza_v1.py` (un estándar debe poder usarlo cualquier personaje) | Claude |
| Número de cadenas en `cadenas()` | Se lee del rig (como ya se hace con el pelo) | Constante fija (rompería al hechicero, que tiene 10) | Claude |
| Versión del script | `realeza_v1.py` evoluciona a v1.2 sin crear `_v2` | Crear `realeza_v2.py` (CLAUDE.md lo pide para cambios grandes de algo aprobado; la v1 está aprobada «en lo que gusta», pero la forma de las piezas no cambia, solo su construcción y su tela). **Implementador:** guarda una copia de los .glb actuales en `arte/exportados/<variante>/anterior/` hasta que Álvaro valide | Claude |
| Sentarse en los tronos | Fuera de alcance | Incluirlo (clip y lógica nuevos: tarea propia) | Claude, propuesto a Álvaro |

## Impacto en lo existente

- `arte/personajes/realeza/realeza_v1.py`: `_faldon` (pliegues, 16 × 3, 48 puntos), nuevo `_manga`, `_capa` (5 × 3,
  ondas), uso del rostro desde el kit, docstring con la v1.2.
- `arte/kit/kit.py`: `en_cabeza`, `pincelada` y `rostro` (nombres públicos, sin guion bajo).
- `arte/personajes/caballero/animaciones_v3.py`:
  - `cadenas()`: el faldón, la capa y las mangas cuentan sus cadenas desde el rig, con valores propios para la realeza;
  - colisiones nuevas de las mangas;
  - cápsulas de las piernas ajustadas a la realeza;
  - registro de `rig_manga_R`/`rig_manga_L` en la lista de rigs que se animan.
- `arte/personajes/caballero/comprobar_choques.py`: medidas nuevas de tela contra piernas y mangas contra manos (con las mallas ya deformadas).
- `arte/escenario/trono/trono_v1.py`: nuevo, con las vistas en `arte/previews/trono/`.
- `juego/arte/realeza/*.glb`: regenerados. `juego/arte/trono/*.glb` y `.import`: nuevos.
- `juego/escenas/trono_rey.tscn` y `trono_reina.tscn`: nuevas. `juego/escenas/demo.tscn`: instancia los tronos.
- `juego/scripts/escenario/nivel.gd`: quitar los cuatro bloques `trono_*` de `BLOQUES` (el archivo tiene finales de línea CRLF).
- `juego/pruebas/guiones/trono.gd`: comprobación de los tronos (ver «Pruebas»).
- `juego/pruebas/unitarias/prueba_escenario.gd` (`modelos_con_acabado`): encuentra los .glb solo; pasará de 13 a 15 modelos.
- Docs:
  - `docs/biblia_arte.md`: estándar de rostros, ampliando la excepción ya escrita en «Caras siempre tapadas»;
  - `docs/realeza.md`: v1.2, tela, cadenas, triángulos y holguras;
  - `CLAUDE.md`: estado, comando del trono y la carpeta `trono` en la lista de copias de .glb;
  - `juego/README.md`: árbol de la escena con los tronos;
  - `juego/pruebas/LEEME.md`: fila de `trono` ampliada.
- **Contradicción resuelta:** la regla «caras siempre tapadas» de la biblia sigue en pie. Este estándar es el «cómo»
  de la excepción.

## Arte y sonido

- Se regeneran los .glb de las cuatro variantes con `reposo`, `caminar` y `correr`:
  `blender --background --python arte/personajes/caballero/animaciones_v3.py -- personaje <variante>`.
- **Holguras** (CLAUDE.md, «Control de calidad»): `comprobar_choques.py -- personaje <variante> reposo caminar correr`.
  - Todas ≥ 0: manos frente a cabeza y tronco (ya existe).
  - Nuevas: tela del faldón (deformada) frente a piernas y zapatos, y mangas (deformadas) frente a las manos.
- **Fotogramas para enseñar:**
  - hoja de la carrera y del paseo de cada pareja (de lado, `AZIMUT=200`, y de espaldas, `AZIMUT=150`);
  - vistas fijas `frente`, `juego` y `espalda` de las cuatro variantes;
  - vistas de los dos tronos;
  - captura en el juego de la sala con los tronos.
- Sin sonido nuevo.

## Plan de implementación

1. **Rostro al kit.** Mover `en_cabeza`, `pincelada` y `rostro` a `kit.py` y llamarlos desde `realeza_v1.py`.
   Regenerar las vistas y comprobar a ojo que las caras no cambian. Actualizar la biblia de arte con el estándar.
2. **Faldón v1.2.** Pliegues, 48 puntos y 16 × 3. En `cadenas()`, leer las cadenas del rig y poner los valores de la
   realeza. Comprobar que el hechicero sigue igual: su .glb y sus holguras, sin cambios.
3. **Medidas nuevas** en `comprobar_choques.py`: tela contra piernas. Ajustar las cápsulas de las piernas hasta que
   den ≥ 0 en `caminar` y `correr`; con eso se corrige el defecto de la carrera.
4. **Mangas** con `_manga()` (reina y rey), sus colisiones y su medida contra las manos.
5. **Capa** del rey: 5 × 3, más blanda, con ondas.
6. Exportar las cuatro variantes, guardando copia de los .glb anteriores. Holguras ≥ 0. Hojas de fotogramas. Copiar al juego y `--import`.
7. **Tronos:** `trono_v1.py`, vistas, exportar, copiar con su `.import`, escenas `.tscn`, quitar los bloques de
   `nivel.gd`, instanciar en `demo.tscn` y sacar capturas.
8. Ampliar el guion `trono`, romperlo a propósito, actualizar la documentación y lanzar `pruebas.bat` hasta verla en verde.

## Criterios de aceptación

- [x] **CA1** — Faldón y falda de las cuatro variantes con 16 cadenas × 3 huesos y pliegues en el bajo (12 en el rey, 14 en la reina). · *Cómo se comprueba:* `realeza_v1.py` imprime cadenas y triángulos; vistas `frente` y `juego`.
  ✔ 16 × 3 y pliegues 12 / 14 en `realeza_v1._faldon`; vistas `arte/previews/realeza/hoja_v1_2.png`.
- [x] **CA2** — Mangas de la reina y del rey con muelles (`rig_manga_R/L`) que se balancean con los brazos al andar y al correr. · *Cómo se comprueba:* hoja de fotogramas de `caminar` y `correr`; lo valida Álvaro.
  ✔ `rig_manga_R/L` (6 × 2); `arte/previews/realeza/carrera_tela_hoja.png` y `paseo_tela_hoja.png`.
- [x] **CA3** — Capa del rey con 5 cadenas, más suelta. · *Cómo se comprueba:* hoja de `correr` de espaldas.
  ✔ 5 cadenas (`CAPA_CADENAS`), rigidez ×0,7; `carrera_tela_hoja.png`, fila 2 (de espaldas).
- [x] **CA4** — Defecto de la carrera corregido: el manto del rey no se mete hacia dentro por delante y ningún zapato atraviesa la falda. Pueden asomar por debajo del bajo. · *Cómo se comprueba:* holgura nueva tela–piernas ≥ 0 en `caminar` y `correr`, más la hoja de `correr` de lado.
  ✔ tela–piernas en `correr`: rey +1,4 cm, reina +3,5 cm (antes −4,3 y −5,7); `carrera_tela_hoja.png`. Causa de fondo: zancada (ver PROGRESO).
- [x] **CA5** — Todas las holguras ≥ 0 en las cuatro variantes y en los tres clips (manos–cabeza/tronco, tela–piernas, mangas–manos). · *Cómo se comprueba:* `comprobar_choques.py`.
  ✔ todas ≥ 0 en las cuatro variantes y los tres clips (tabla en `docs/realeza.md`).
- [x] **CA6** — En `reposo`, la tela queda quieta antes del final del clip (sin temblor). · *Cómo se comprueba:* comparar los dos últimos fotogramas renderizados de `reposo`, sin diferencias visibles.
  ✔ tela relativa al torso entre los fotogramas 47 y 48 de `reposo`: ≤ 0,5 mm.
- [x] **CA7** — El hechicero no cambia: su `.glb` y su informe de holguras son los mismos de antes. · *Cómo se comprueba:* regenerar el hechicero y comparar las holguras con las anteriores; `pruebas.bat` en verde.
  ✔ holguras del caballero/hechicero idénticas; .glb con las 20 animaciones iguales canal a canal (dif. ≤ 1e-5), mismas mallas (la exportación de Blender no es idéntica byte a byte, ver PROGRESO).
- [x] **CA8** — Cada variante ≤ 7.000 triángulos y cada trono ≤ 2.000. · *Cómo se comprueba:* lo imprimen los scripts.
  ✔ rey 6.960, rey corrompido 6.636, reinas 6.748; tronos 1.592 y 1.664.
- [x] **CA9** — El rostro vive en `kit.py` y las caras de la realeza son idénticas a las de la v1.1. · *Cómo se comprueba:* vista `cara` antes y después, más `docs/biblia_arte.md` con el estándar escrito.
  ✔ `kit.rostro`; vista `cara` del rey y la reina idéntica píxel a píxel (dif. máx. 1/255); estándar en `docs/biblia_arte.md`, «Rostros».
- [x] **CA10** — Los tronos son de madera oscura, con oro y cojín de terciopelo (rey azul real y más alto; reina cobalto); los bloques de piedra ya no están. · *Cómo se comprueba:* vistas de `trono_v1.py`, captura en el juego del estrado y guion `trono`.
  ✔ `arte/previews/trono/hoja_v1.png`, captura `arte/previews/realeza/juego_v1_2/04_tronos.png`; guion `trono` («ya no quedan tronos de piedra»).
- [x] **CA11** — Los tronos tienen colisión: el caballero no los atraviesa y puede subirse al asiento. · *Cómo se comprueba:* guion `trono`.
  ✔ guion `trono`: rayo sobre el asiento a su altura y caballero subido sin atravesar el respaldo (validado rompiendo).
- [x] **CA12** — `pruebas.bat` en verde, sin `ERROR` ni fugas. · *Cómo se comprueba:* la batería.
  ✔ `pruebas.bat`: TODO BIEN, 0 fallos (memoria, con el cierre brusco conocido repetido por la batería).
- [ ] **CA13** — Álvaro ve la ropa natural y los tronos regios. · *Cómo se comprueba:* lo valida Álvaro con las hojas y capturas.

## Pruebas

- **Guion `trono` (ampliado):**
  - existen los dos tronos en la sala (nodos `TronoRey` y `TronoReina`);
  - un rayo vertical sobre el centro de cada asiento choca a la altura del asiento (estrado 0,3 + asiento ≈ 0,45 / 0,42 m, con ±5 cm de margen);
  - el caballero, empujado contra el respaldo desde delante durante 1 s, no lo atraviesa: su z no pasa de la cara delantera del respaldo;
  - ya no existe ningún bloque `trono_*` en `Nivel.BLOQUES`.

  Se valida rompiendo a propósito, una cosa cada vez: quitar la colisión del asiento (falla el rayo) y no instanciar la reina (falla la existencia).
- **`comprobar_choques.py`:** las medidas nuevas se validan rompiéndolas a propósito. Bajar el radio de las cápsulas
  de las piernas a 0,03 debe dar una holgura negativa en `correr`; quitar la colisión de las mangas debe dar negativa
  en mangas–manos.
- **`prueba_escenario.modelos_con_acabado`:** sin cambios de código. Debe encontrar los dos .glb de los tronos con su
  acabado; si les faltara el `import_script`, fallaría (comprobarlo quitándoselo un momento).

## Riesgos

- **Tela más blanda que tiembla o se cuela en las piernas.** Se mitiga con las medidas nuevas y con la amortiguación.
  Si hiciera falta, se sube la rigidez del primer hueso.
- **Más huesos y más mallas con piel:** 16 × 3 + 12 + 15 + pelo ≈ 140 huesos por personaje, y cuatro personajes en
  pantalla. El coste en Godot debería ser bajo, pero hay que comprobar en la captura que no hay tirones. Si los hubiera,
  se bajan las cadenas del faldón a 12.
- **Romper al hechicero** al tocar `cadenas()` (comparte `rig_faldon`). Lo cubre CA7.
- **Lentitud de simulación al exportar:** más cadenas hacen la exportación más lenta. Es aceptable.

## Preguntas abiertas

- (Ninguna que cambie lo que se construye.)

## Historial

- 2026-12-08 — implementada (ver PROGRESO.md: zancada de la realeza al 45 %, primer hueso del faldón más firme, presupuesto de 7.000 cumplido bajando resolución de piezas menores). Falta CA13: lo valida Álvaro.
- 2026-12-08 — aprobada por Álvaro (sin preguntas abiertas).
- 2026-12-08 — creada (refinada con Álvaro: alcance «todo y más piezas», arreglo de la carrera incluido, tronos de
  madera oscura y oro, rostros tapados por defecto con el de la realeza como estándar).
