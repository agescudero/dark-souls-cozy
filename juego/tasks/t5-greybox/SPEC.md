# Tramo 5 «El Descenso de los Caídos» en greybox

- **Tarea:** `t5-greybox`
- **Estado:** implementada
- **Creada:** 2026-12-21 · **Última revisión:** 2026-12-21

## Petición original

> Construye en greybox el tramo 5, «El Descenso de los Caídos», como tramo nuevo del mundo continuo. Lee
> docs/niveles/tutorial_05_prompt.md §1, §2, §3 y §8 (F1), y mira docs/niveles/tutorial_05_mapa.png y sus tres
> ampliaciones. Los datos están en docs/niveles/tutorial_05_nivel.json. Fichas: mundo_continuo, movimiento y
> escenario_tramos.
>
> Alcance:
> - TramoDescenso («Tramo5») en NivelTutorial, desplazado (184, 0, −295), con MapaDescenso (datos puros) y su prueba
>   unitaria. Costura con la bajada del tramo 4; resuelve de quién son las celdas (§2).
> - PRIMERO, un solo escalón de roca de 0,8 m como prueba: con el salto, con la rejilla del terreno y con un esqueleto
>   parado en el borde. Enséñamelo antes de hacer los demás.
> - Alturas de §2, cortes con cara vertical, rampas, rocas para saltar, piedras del vado, tronco de la zanja y hoyo
>   destapado.
> - El arroyo, con rescate sin daño (dano_caida = 0). La isla arcana, visible y sólida de momento, para poder medirla.
> - Bosque más despejado que en los otros tramos: árboles sueltos, con la pared invisible en el límite (§2,
>   «Límites»). Ninguno tapa lo pisable.
> - Un Marker3D por beat (T5_B01…T5_B14) y las zonas de enemigos, vacías.
> - FinProvisional pasa del tramo 4 a la línea z = 2,5. Adapta los guiones que hoy llegan al de la bajada
>   (t4_recorrido, tutorial_avance…).
> - Los cuatro puntos del menú «Avanzar», con túnica y bastón (§5.9).
> - La panorámica del mirador también oculta este tramo.
>
> Mide el arranque antes y después: si sube más de 1 s, pregúntame antes de optimizar.
>
> Hecha cuando: bajo del mirador al último recodo sin carga ni costura; hago todos los saltos obligatorios con coraza y
> con túnica; puedo volver al principio desde cualquier sitio, sin quedarme encerrado; nada me tapa y noto que voy
> cuesta abajo. Guiones t5_recorrido y t5_limites, con fotos por beat en arte/previews/tutorial_05/greybox/.

## Resumen

Se construye en cajas el tramo que baja del mirador a las puertas del poblado, como quinto tramo del mundo continuo.
No tiene enemigos ni mecánicas nuevas. Sirve para decidir si el relieve funciona: saltos, sensación de bajada y
visibilidad.

## Experiencia de juego buscada

Sales del mirador andando y el monte se abre: árboles sueltos, desniveles que caen al este, un arroyo que corre hacia
donde vas. Saltar es fácil de leer (cortes verticales de roca) y fallar no castiga. El borde del camino se ve antes de
chocar con él.

## Alcance

- **Incluye:** terreno, alturas, cortes, rampas, rocas y piedras, tronco de la zanja, hoyo destapado, arroyo con
  rescate, isla y puente sólidos, bosque despejado con árboles inclinados, orla de matas y piedras en el límite, tinte
  provisional por altura, marcadores de beat, zonas de enemigos vacías, «Continuará…» nuevo, cuatro avances del menú,
  dos guiones y una unitaria.
- **No incluye:** enemigos (salvo el de prueba, que solo existe dentro de un guion), memoriales, rótulo, vasijas,
  luces, sonidos, partículas, zarzas, tablones, troncos rodantes, cuñas, cuerno, vista arcana, altar y refugiado. Son
  de `t5-titulo-caido` a `t5-atmosfera` (`docs/niveles/tutorial_05_tareas.md`).

## Diseño

Fuente de coordenadas: `docs/niveles/tutorial_05_nivel.json` (`transitable`, `agua`, `desniveles`, `objetos`,
`cotas`, `beats`). Especificación: `docs/niveles/tutorial_05_prompt.md` §2, §3 y §8 (F1). Mapas:
`docs/niveles/tutorial_05_mapa.png` y `_sur`, `_centro`, `_norte` (no se copian a `recursos/`: ya están versionados).
**Todo en coordenadas locales del tramo**; mundo = local + (184, 0, −295); desde el tramo 4, x₅ = x₄ + 4 y
z₅ = z₄ + 180. Mapa de 84 × 190 m.

### Alturas (Y)

| Zona | Y |
|---|---|
| Entrada / claro del caído | +11,5 → +11 / +11 |
| Bancales A / B / zanja / C | +10,2 / +9,4 / **+8,5** (cambio: era +8,4) / +9 |
| Rampa de servicio | +11 → +9 |
| Cornisa / corrillo | +9 / +7,2 |
| Barranquera | +7,2 → +6 |
| Campo de los troncos | +6 (oeste) → +5,2 (este); pie de las rocas +6 |
| Terraplén, puente e isla | +9 |
| Paso y explanada del ejército | +5,2 → +4,6; la explanada baja a +3,6 al norte |
| Orillas del vado / agua / lecho | +2,8 / +1,8 / +1,0 |
| Zarzal / hoyo | +2,2 / +0,8 |
| Rellano del muro / senda alta / retaguardia | +2 / +4,4 / +1,4 |
| Último recodo | +1,4 → 0 |

La garganta baja en rampa de +2 (z = 23) a +1,4 (z = 12). Hacia el norte, ninguna rampa pasa de 12°.

### Cortes, rocas y piezas

- **El terreno es una rejilla de 0,5 m.** En un desnivel, la cota cambia en la celda del **lado alto** de la línea y
  una caja de roca cubre esa celda entera, con la cara vertical en la línea del JSON y la tapa a ras del suelo alto.
  Modelo: el muro de contención del tramo 2 (`CampoRuinas._retocar()`).
- Desniveles (`desniveles` del JSON): claro → A, (15,2, 174,6)–(16, 167), **en diagonal**; A → B, x = 21,5; B → zanja,
  x = 27,5; zanja → C, x = 30,5; cornisa → corrillo, x = 38; terraplén → campo, x = 37; senda alta, x = 56,9.
- **Uniones de formas:** dos formas pisables contiguas se solapan 0,5 m o más (si comparten arista, el límite invisible
  cierra el paso; ver el comentario de `MapaSello.FORMAS`).
- Rocas de salto (cajas, cara vertical): pie del terraplén, 2,2 × 2,2 m, (43, 110,4) a +6,8, (40,2, 109,4) a +7,7 y
  (37,3, 109,8) a +8,5; piedras del vado, 1,6 m a +2,8, (45, 70,8), (46,4, 68,4), (44,8, 66,1); roca del hoyo, 1,4 m
  en (62,9, 49,4), 0,9 m sobre el suelo; senda, 2 m, (52,2, 28,6) a +2,9 y (50,6, 25,4) a +3,8.
- Rocas de cobertura (`tipo: roca` del JSON, con colisión): campo, umbral y rellano. Árbol hueco del refugiado: un
  cilindro provisional en (78,3, 41,2), radio 1,5.
- **Tronco de la zanja** en (29, 166,6): cruza de B (+9,4) a C (+9). La colisión es una caja de tapa plana de ~0,8 m de
  ancho (nunca cilindro); lo que se ve, un cilindro.
- **Hoyo** (64–69 × 47,5–51,5), destapado, con una piedra de 0,7 m pegada a la pared norte para salir.

### Cambios de geometría respecto al JSON

Se anotan también en `tutorial_05_prompt.md` (§2 y §3) y en el JSON.

1. **El campo llega hasta el pie del terraplén** (x = 37, solapando la base; decisión de Álvaro): se salta abajo por
   todo el borde. Subir, solo por las tres rocas.
2. **La senda alta se une a la garganta por detrás del muro:** un rellano pisable a la altura de la garganta,
   x de 56,2 a 58,5 y z de 12,5 a 15,2, con la cara del corte en x = 56,9. **No** se abre más al sur que z = 15,2: el
   jugador rodearía a los escudos (z = 16 a 21,5).
3. **Zanja a +8,5:** así volver a B es un salto de 0,9 m, no de 1,0.

### Arroyo y rescate

- Trazado de `agua` del JSON (2,2 m; remanso 5,4 m; salida 2,6 m). La superficie baja con el recorrido:
  (22, 150) +7 → (27, 120) +5 → (30, 94) +3 → (39,5, 69,5) +1,8 → (52, 67,8) +1,8 → (84, 75) +0,5. El terreno se
  rebaja bajo el agua. No se pisa fuera del vado.
- **Vado:** zona pisable de x = 42 a 50 entre las dos orillas (z = 64,4 a 72,4), con lecho a +1,0 y agua en toda ella;
  paredes invisibles a los lados.
- **Rescate:** hoy `Jugador` solo rescata con `global_position.y < −6`. Se añade al contrato
  `Tramo.cota_rescate(p) -> float` (por defecto −6) y `NivelPorTramos.cota_rescate_en(p)`; el tramo 5 da +1,5 en el
  vado. `dano_caida()` = 0. `suelo_seguro()` es falso en el vado (piedras incluidas) y a menos de 1 m de él.

### Bosque, límite y lectura de la bajada

- Árboles sueltos: se criba el reparto con `estorba_arbol()` (criterio determinista por posición, sin consumir `rng`);
  quedan ~55 % (ajustable). Pared invisible como en los demás tramos.
- **Orla del límite** (decisión de Álvaro): matas y piedras bajas, de menos de 1 m y sin colisión, a lo largo del borde
  por fuera. No en los cortes ni sobre el agua.
- **Árboles inclinados** 5–10° ladera abajo (decisión de Álvaro), solo en este tramo: gancho nuevo en `Tramo` que por
  defecto no inclina y no cambia el bosque de los otros.
- **Tinte por altura** (decisión de Álvaro, provisional): el suelo de este tramo se aclara arriba y se oscurece abajo.
  Parámetro de `suelo_tutorial.gdshader`, apagado por defecto. Lo quita `t5-atmosfera`.
- Al sur y al este de lo pisable nada pasa de 1 m; el talud alto, solo al oeste.

### Costura con el tramo 4

- `Tramo5` va **el último** de la lista.
- **Celdas:** `MapaSello.MAPA` no se recorta (cambiaría el bosque ya aprobado del tramo 4). `Tramo` gana
  `cede(p) -> bool` (por defecto falso), que `NivelPorTramos.dueno()` respeta solo en la primera pasada (la de los
  dibujos); `TramoSello` cede x₄ < 14 (x₅ < 18), al oeste de su bajada.
- El camino de entrada empieza en x = 21 (1 m de solape con la bajada).
- `TramoSello.tapa_lo_pisable()` y la del tramo 5 miran lo pisable de **todo el nivel**, como
  `TramoCamara.tapa_lo_pisable()`: los árboles del tramo 4 pueden tapar la entrada.
- La ladera al norte del mirador pasa a ser del tramo 5: el acantilado será menos profundo. Capturarlo.

### «Continuará…», avances y panorámica

- `FinProvisional` en `Tramo5`, segmento z = 2,5 de x = 60 a 64, **sin** `puerta` ni `permitido`: la panorámica salta
  en la puerta del mirador, que es paso obligado. Desaparecen `MapaSello.FIN_A/FIN_B` y `TramoSello.fin`;
  `TramoSello.apagar()` solo apaga la panorámica y `TramoDescenso.apagar()` el «Continuará…».
- Avances nuevos, mirando al norte: `descenso` (11, 176), `ejercito` (55, 114), `vado` (42, 82), `muro` (61, 40). Llegan
  como `mirador` (jefe vencido, sellos apagados, puerta abierta, túnica y bastón) y con `panoramica_vista`. Textos
  `menu_avance_*` en `datos/textos.csv`; si el submenú no cabe, dos columnas.
- La panorámica ya oculta todo nodo `Tramo` que no sea el suyo: solo hay que comprobarlo y mirar la captura.

### Zonas y marcadores

- `zona_en()` devuelve `t5_corrillo`, `t5_barranquera`, `t5_troncos`, `t5_ejercito`, `t5_vado`, `t5_zarzal` y
  `t5_muro` según `tutorial_05_prompt.md` §3. El resto, incluida la isla, `&""`.
- `Marker3D` `T5_B01`…`T5_B14`: (17, 185,5) (8,5, 172) (29, 166,6) (41,2, 152,8) (48,2, 143) (46, 125) (40,2, 109,4)
  (27,2, 120) (45, 92) (46,4, 68,4) (62, 45,4) (77, 42,6) (60, 21,5) (62, 4).

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Árboles que quedan tras la criba | 55 % | sí | `TramoDescenso` |
| Inclinación de los árboles | 5–10° | sí | `TramoDescenso` |
| Fuerza del tinte por altura | ±15 % de luminosidad | sí | material del tramo |
| Cota de rescate en el vado | +1,5 | sí | `MapaDescenso` |

### Casos límite

- Caer al agua desde cualquier piedra u orilla: fundido y vuelta a la orilla de la que se venía, sin perder rombos.
- Zanja y hoyo: siempre se sale saltando.
- Huecos entre rocas (0,6–1,1 m) y detrás de ellas: la cápsula no puede quedar atrapada.
- Morir en el tramo (hoy solo posible en el guion de prueba): reaparición de siempre; no hay memorial ni marcador
  propios hasta `t5-titulo-caido`.
- F9 y los avances anteriores siguen igual.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Bajar del terraplén | Se salta por todo el borde | Borde cerrado | Álvaro |
| Límite del bosque despejado | Matas y piedras bajas | Solo pared invisible; más árboles | Álvaro |
| Leer la bajada | Árboles inclinados y tinte por altura | Solo relieve | Álvaro |
| Zanja | +8,5 | +8,4: salto de 1,0 m, en el límite del salto | Claude, avisado |
| Unión de la senda alta | Rellano estrecho detrás del muro | Ensanchar toda la garganta: se rodea el muro | Claude, avisado |
| Celdas de la costura | `Tramo.cede()` | Recortar `MapaSello.MAPA`: cambia el bosque del tramo 4 | Claude |
| Rescate del agua | Cota por tramo | Hueco sin suelo hasta −6: caída de 8 m bajo el agua | Claude |
| «Continuará…» | Sin condiciones | Mantener `panoramica_vista`: ya es paso obligado | Claude |

## Impacto en lo existente

- El rescate por cota toca `jugador.gd` (la batería `cambios` pasará todo).
- Guiones que usan `nivel.sello.fin` o `MapaSello.FIN_*`: `t4_recorrido`, `tutorial_avance`, `tutorial_ruinas`,
  `tutorial_memorial`, `t2_foso_devolver`; unitaria `prueba_mapas_camara_sello`.
- `ConstructorBosque` y `suelo_tutorial.gdshader` son comunes: los ganchos nuevos no cambian los otros tramos.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/scripts/escenario/mapa_descenso.gd`, `campo_descenso.gd`, `tramo_descenso.gd`, `decorado_descenso.gd` (nuevos) | Datos, relieve, tramo y cajas |
| `juego/scripts/escenario/nivel_tutorial.gd` | `Tramo5`, atajo `descenso`, `AVANCES` |
| `juego/scripts/escenario/tramo.gd`, `nivel_por_tramos.gd` | `cede()`, `cota_rescate()`, inclinación |
| `juego/scripts/escenario/constructor_bosque.gd` | Inclinación de los árboles |
| `juego/scripts/escenario/tramo_sello.gd`, `mapa_sello.gd` | Quitar el «Continuará…», `cede()`, `tapa_lo_pisable()` |
| `juego/scripts/personajes/jugador.gd` | Cota de rescate |
| `juego/arte/shaders/suelo_tutorial.gdshader` | Tinte por altura |
| `juego/escenas/menu_inicio.tscn`, `juego/datos/textos.csv` | Cuatro botones |
| `juego/pruebas/unitarias/prueba_mapas_descenso.gd`, `juego/pruebas/guiones/t5_recorrido.gd`, `t5_limites.gd` | Nuevos |
| `juego/pruebas/cobertura.txt` y los guiones del apartado anterior | Adaptar |
| `docs/niveles/tutorial_05_prompt.md`, `tutorial_05_nivel.json` | Los tres cambios de geometría |

## Conocimiento

- **Leer para implementar:** `mecanicas/mundo_continuo.md`, `mecanicas/movimiento.md`,
  `mecanicas/vida_muerte_reaparicion.md`, `estructura/escenario_tramos.md`, `estructura/pruebas.md`.
- **Actualizar al terminar:** `escenario_tramos` (tramo 5, `cede`, `cota_rescate`; quitar el «Continuará…» del 4),
  `mundo_continuo` (tabla de desplazamientos, alturas, fin y avances), `vida_muerte_reaparicion` (rescate),
  `interfaz_y_controles` (avances), `pruebas` (guiones nuevos).
- **Corregido durante el refinado:** nada.

## Arte y sonido

Solo greybox: cajas con el material de piedra que ya usan los otros tramos. Sin modelos, clips ni sonidos.

## Plan de implementación

1. **Medir el arranque** antes de tocar nada («NivelTutorial: construido en N ms» con `--verbose`, mediana de 3).
2. `MapaDescenso`, `CampoDescenso` y `TramoDescenso` con **solo** la entrada, el claro y el bancal A; `cede()` y
   costura.
3. **El escalón de prueba** (claro → A, 0,8 m, en diagonal): caja, salto de subida y bajada con coraza y con túnica, y
   un esqueleto puesto por un guion en el borde alto y otro en el bajo. Comprobar que no se cae (`_hay_suelo_delante`
   solo ve 0,6 m por debajo), que no se hunde en la roca y qué pasa al atacarse a través del escalón.
4. **PARAR.** Enseñar a Álvaro capturas y GIF, decirle cómo jugarlo desde el worktree y esperar su visto bueno.
5. El resto de la geometría por zonas, de sur a norte, con la unitaria creciendo a la vez; `Tramo5` completo.
6. Arroyo, vado y cota de rescate.
7. Bosque despejado, inclinación, orla y tinte.
8. «Continuará…», guiones antiguos, avances del menú y marcadores.
9. `t5_recorrido` y `t5_limites` con sus fotos; `cobertura.txt`.
10. Medir el arranque otra vez. **Si sube más de 1 s, preguntar a Álvaro antes de optimizar.**
11. Documentos del nivel y fichas de conocimiento.

## Criterios de aceptación

- [ ] **CA1** — Álvaro ha visto el escalón de prueba antes de hacerse los demás. · Capturas y GIF; él lo aprueba.
- [ ] **CA2** — Del mirador a ⑭ andando y saltando, sin carga, hueco ni pared en la costura. · `t5_recorrido`;
  unitaria (altura continua en x = 21).
- [ ] **CA3** — Saltos con coraza y con túnica: las tres piedras del vado, las tres rocas del terraplén, las dos de la
  senda (incluido caer al rellano final), los bancales, la zanja y el hoyo. · `t5_recorrido`.
- [ ] **CA4** — Unitaria: alturas de la tabla, rampas ≤ 12°, escalones de subida ≤ 0,9 m, huecos obligatorios
  ≤ 1,5 m, zonas, marcadores, dueño de las celdas. · `prueba_mapas_descenso`.
- [ ] **CA5** — Desde cualquier zona se vuelve al claro y al mirador; no hay dónde quedarse encerrado. · `t5_limites`.
- [ ] **CA6** — Caer al agua devuelve a la orilla sin perder rombos; el arroyo no se cruza fuera del vado. ·
  `t5_limites`.
- [ ] **CA7** — Ni árboles ni relieve tapan lo pisable (también la entrada frente al tramo 4). Excepciones admitidas: la
  mitad sur del hoyo y el paso momentáneo tras una roca. · `t5_limites`, fotos; Álvaro.
- [ ] **CA8** — «Continuará…» en z = 2,5 y ya no en la bajada; los cuatro avances llegan con túnica y bastón. ·
  `t5_recorrido`, `tutorial_avance`.
- [ ] **CA9** — La panorámica no enseña el tramo 5. · `t4_recorrido` y captura.
- [ ] **CA10** — Se nota la bajada y el límite se lee. · Fotos por beat; Álvaro jugando.
- [ ] **CA11** — Arranque medido antes y después. · Cifras en `PROGRESO.md`.
- [ ] **CA12** — `pruebas.bat cambios` en verde.

## Pruebas

- Unitaria `prueba_mapas_descenso`: CA2 y CA4. Guiones `t5_recorrido` (CA2, CA3, CA8 y fotos) y `t5_limites`
  (CA5–CA7), cortos: la batería completa sigue en ≤ 10 min. Fotos por beat en `arte/previews/tutorial_05/greybox/`.
- Se rompe a propósito para validarlas: una piedra del vado desplazada 1 m; la cota de rescate a −6; un solape de
  formas a 0; la criba de `tapa_lo_pisable` desactivada; `FinProvisional` fuera de sitio.

## Riesgos

- **Arranque:** el dibujo de 84 × 190 m más 15 m de margen son unos 100.000 vértices de rejilla, unas cuatro veces el
  tramo 4, en una sola malla. Es probable superar 1 s; también conviene mirar los fps (`pruebas.bat extra`).
- Saltos justos: las rocas de la senda (hueco ~1,2 m subiendo 0,9) dejan poco margen. Si fallan en el guion, acercarlas
  y anotarlo.
- Cortes en diagonal sobre rejilla: el escalón de prueba lo destapa pronto.

## Preguntas abiertas

- (ninguna)

## Historial

- 2026-12-21 — creada.
