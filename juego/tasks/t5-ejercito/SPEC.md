# El ejército y el segundo caído (tutorial 05, ⑨)

- **Tarea:** `t5-ejercito`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-22 · **Última revisión:** 2026-12-22

## Petición original

> Ocho espadachines que marchan en formación y cargan, y el caballero al que mataron, que será el segundo memorial. Lee
> docs/niveles/tutorial_05_prompt.md, beat ⑨, §5.4, §5.9 y §7. Fichas: enemigos, proyectiles, camara_y_fijado, memorial,
> vida_muerte_reaparicion.
>
> Alcance:
> - FormacionMarcha, clase pura con pruebas (puestos, giro, cuándo rompe filas), y el nodo que la aplica.
> - Trigger en z = 98; ojos, golpe de espada y marcha a 1,6 m/s. Rompen filas a 6 m, si una bola da a alguno o si les
>   hieren.
> - Dos anillos (1,4 y 2,8 m); uno ataca a la vez, cada 0,5 s.
> - Vida 3, decidido: no la bajes. La bola del bastón, sin cambios.
> - Vista y correa de 22 m. Encuadre lejos ×1,2. Reinicio con ReinicioMundo.
> - suelta_esperanza = true en los ocho.
> - El segundo caído en (46,5, 83,8), con capa y penacho ocre #8A6A2A por override, sus dos montones de huesos y su
>   Memorial (id ejercito, cinta ocre), disponible al caer el último.
> - EstadoJuego.ejercito_vencido: vencidos, no vuelven nunca, ni al morir ni al descansar, con el memorial formado o sin
>   formar. Con alguno en pie, vuelven los ocho.
>
> Hecha cuando: los veo venir en bloque; con la espada los mermo retrocediendo y rodando; con la túnica, dos bolas al
> grupo tumban a varios; no se amontonan ni se quedan parados; formo el memorial y, si muero más adelante, reaparezco en
> él y los ocho no están; ≥ 60 fps. Guiones t5_ejercito_espada, t5_ejercito_fuego y t5_ejercito_memorial (también sin
> formarlo). GIF de la marcha.

## Resumen

En la explanada del tramo 5, ocho esqueletos sin escudo esperan formados en bloque. Al acercarse el caballero encienden
los ojos, golpean el suelo, marchan juntos y rompen filas para rodearle. Detrás yace el caballero ocre al que mataron:
con los ocho vencidos (que ya no vuelven) es el segundo memorial del tramo.

## Experiencia de juego buscada

- **Vértigo al verlos, gusto al deshacerlos.** Es el momento de poder del tramo, no un muro.
- Espada y fuego son dos peleas distintas: con espada, retroceder, rodar y mermarlos; con túnica, reventar el bloque con
  una o dos bolas antes de que se abra.
- Se lee: ojos → un golpe seco → pasos al unísono → se abren. Al rodear, **una sola espada en el aire cada vez**, una
  detrás de otra sin pausa apreciable (≈ 1 golpe por segundo).

## Alcance

- **Incluye:** `FormacionMarcha` (pura) y su nodo; los ocho; golpe de aviso, marcha, rotura de filas, anillos,
  recomposición tras huir; encuadre; `EstadoJuego.ejercito_vencido`; el caído ocre con sus armas, dos montones de huesos,
  un haz de luna pequeño sobre él y su memorial; unitaria y tres guiones; GIF; actualizar el doc del nivel, el JSON y las
  fichas.
- **No incluye:** la luna grande de (46, 92) y sus sombras, sonidos grabados y ambiente (`t5-atmosfera`); clips nuevos de
  Blender; descargar procesos de zonas lejanas (§5.9, se hará cuando haya más enemigos); el vado; cambiar la bola, la
  vida, el escudo o las reglas de muerte.

## Diseño

Coordenadas **locales del tramo 5** (mundo: x + 184, z − 295).

### La formación

- Ocho `esqueleto_sin_escudo` (la columna «Espada» de la tabla de enemigos del doc; vida 3). Zona `t5_ejercito`,
  `sigilo = false`, `vista = correa = 22`, ancla de correa en (46, 92), `reinicio_memorial = false`,
  `suelta_esperanza = true`.
- **Bloque compacto** (cambia las coordenadas del doc): centro en (46, 87), rumbo inicial al sureste (+X, +Z). Las filas
  van **perpendiculares al rumbo** (en pantalla, horizontales y de cara a la cámara). Puestos locales (lateral, fondo),
  con fondo positivo hacia delante:
  - primera fila: lateral −2,1, −0,9, 0,3, 1,5; fondo +0,6;
  - segunda fila: lateral −1,5, −0,3, 0,9, 2,1; fondo −0,6.
- Con menos de ocho (recomposición): delante `ceil(n/2)`, detrás el resto, misma separación de 1,2 m y centrados.
- **Por qué 1,2 m:** la explosión (radio 1,5 m + cápsula de 0,25) alcanza centros a ≤ ~1,7 m. Con los 3 m del doc, una
  bola solo daba a uno. Con 1,2 m, una bola bien puesta alcanza hasta 5.

### Estados del encuentro

| Estado | Qué se ve | Pasa a |
|---|---|---|
| `ESPERA` | Formados, quietos, ojos casi apagados | `AVISO` si el caballero está en `t5_ejercito` con z ≤ 101 |
| `AVISO` | Los dieciséis ojos se encienden a la vez; todos descargan `atacar_5_golpe_final` contra el suelo (sin dañar), un solo golpe sonoro (≈ 1,2 s) | `MARCHA` al acabar el clip |
| `MARCHA` | El bloque avanza a 1,6 m/s, girando hacia el caballero ≤ 40°/s; paso al unísono | `SUELTOS` |
| `SUELTOS` | Cada uno pelea como espadachín, con anillos | `REGRESO` |
| `REGRESO` | El caballero salió de la zona: vuelven andando (1,6 m/s) a los puestos recompactados | `ESPERA` al llegar todos |

- **Romper filas** (`AVISO`, `MARCHA` o `REGRESO` → `SUELTOS`): algún esqueleto a ≤ 6 m del caballero estando este en la
  zona, o cualquiera pierde vida (bola, explosión, espada). También si le hieren en `ESPERA`, antes de cruzar la línea.
- **Huida** (`AVISO`, `MARCHA` o `SUELTOS` → `REGRESO`): el caballero, vivo, lleva ≥ 1,5 s fuera de `t5_ejercito`.
  Conservan el daño (no se curan). Desde `ESPERA` se repiten golpe y marcha con los que queden (decisión de Álvaro).
- En formación **son golpeables y sólidos** (no usar `guionizar()`, que les quita la capa). No atacan.
- **Anillos:** al romper, los cuatro más cercanos al caballero acechan a 1,4 m (`dist_acecho`); el resto, a 2,8 m. Cuando
  cae uno del anillo interior, el más cercano del exterior baja a 1,4 m.
- **Ataques:** `grupo_ataque = &"ejercito"`, `cadencia_grupo = 0,5`, `paciencia = (0, 0,3)`. El turno único de
  `Esqueleto._turno` ya impide dos a la vez; con paciencia corta, al acabar un tajo empieza el siguiente.

### Vencerlos

- `EstadoJuego.ejercito_vencido = true` en el instante en que muere el octavo (aunque el caballero haya muerto ya y sea
  una bola en vuelo). Vencido, no se crean (al cargar la escena) ni reviven (`reiniciar_mundo()`), con o sin memorial.
- Con alguno en pie, al morir o descansar en cualquier memorial vuelven **los ocho** a `ESPERA` con vida llena.
- `reiniciar_partida()` lo pone a `false`.

### El segundo caído

- `CuerpoCaido` en (46,5, 83,8) con **capa y penacho `#8A6A2A`** sin el oscurecido de `apagado()` (el resto del cuerpo,
  apagado como los demás), conservando la trama de tejido. Espada y escudo enteros al lado (`armas_enteras`, como el de
  la demo). Sin nombre.
- Dos **montones de huesos** en (44,6, 83,7) y (48,3, 84,2): cráneo y huesos sueltos hechos por código con las mallas del
  esqueleto; no sólidos, sin IA ni golpeables, sin sangre.
- **Haz de luna** pequeño (1,8 m de radio) sobre el cuerpo, sin sombra, no blanco.
- `Memorial` id `ejercito`, `color_cinta = #8A6A2A`. Visible el cuerpo desde el principio; el aviso sale solo con la zona
  sin enemigos vivos (regla de siempre). Está dentro de la explanada (su borde norte queda a ≈ 1,5 m).

### Encuadre

`forzar_lejos(&"t5_ejercito")` + `ajustar_zoom(1.2, 0.8)` mientras el estado no sea `ESPERA`, el caballero esté en la zona
y queden **2 o más** vivos. Al caer a 1, huir o reiniciar, se suelta (`ajustar_zoom(1.0, 0.8)`), sin repetir llamadas
cada fotograma.

### Valores

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Línea de activación | z = 101 | sí | nodo del ejército |
| Separación lateral / fondo / desfase | 1,2 / 1,2 / 0,6 m | sí | `FormacionMarcha` / export del nodo |
| Marcha / giro | 1,6 m/s / 40°/s | sí | export |
| Distancia a la que rompen filas | 6 m | sí | export |
| Anillos / plazas interiores | 1,4 y 2,8 m / 4 | sí | export |
| Cadencia de grupo / paciencia | 0,5 s / 0–0,3 s | sí | export |
| Tiempo fuera para dar por huida | 1,5 s | sí | export |
| Vida / vista / correa | 3 / 22 / 22 m | vida **no** | instancia |
| Encuadre | lejos × 1,2 | sí | export |

### Casos límite

- El caballero muere a mitad: en el negro vuelven los ocho a `ESPERA`, se suelta el encuadre; el montón de esperanza
  queda donde cayó (hay que volver a pasar por ellos).
- Sale por el norte (hacia el vado) y vuelve: los puestos están cerca del borde, así que romperá filas casi enseguida.
- Vuelve durante `REGRESO`: si se acerca a 6 m o les hiere, `SUELTOS`; si no, terminan de formar y repiten el aviso.
- Queda uno: forma solo, sin encuadre abierto.
- Pausa y menú de equipo: nada especial. Cambiar de atuendo en plena pelea sigue permitido.
- Esperanza: sortean en cada muerte; si el caballero muere y repite, pueden volver a soltar (igual que el resto).
- Avances «vado» y «muro» del menú: el ejército **no** se marca vencido.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Separación del bloque | 1,2 m | 3 m (doc): una bola solo daba a uno. 1,5 m: solo tres | Álvaro |
| Ritmo de ataque | Encadenados, nunca dos espadas a la vez | Solapados cada 0,5 s: demasiado duro | Álvaro |
| Línea de activación | z = 101 (unos 5 s de marcha) | z = 98 (≈ 3 s); romper a 4 m | Álvaro |
| Si huye | Vuelven a formar y repiten la marcha | Pelear sueltos | Álvaro |
| Con o sin escudo | Sin escudo (tabla del doc) | Con escudo: la bola quitaría 1 y harían parry | Claude, avisado |
| Golpe contra el suelo | Clip existente `atacar_5_golpe_final` | Clip nuevo en Blender: innecesario | Claude |
| Daño antes de cruzar la línea | Les despierta | Invulnerables: se notaría raro | Claude |
| Armas del caído | Enteras, como el de la demo | Rotas | Claude |
| Tres guiones nuevos | Los pedidos, cortos (≤ 40 s cada uno) | Uno solo: cada uno necesita equipo y recargas distintas | Álvaro (petición) |

## Impacto en lo existente

- **`t5_recorrido` y `t4_recorrido`** cruzan la explanada: con el ejército puesto les atacaría. Deben apagarlo (marcar
  `ejercito_vencido` antes de cargar, o una entrada en `TramoDescenso.apagar()`). Revisar también `t5_limites`,
  `tutorial_avance` y `tutorial_rendimiento`.
- **Cadencia de grupo:** un tajo dura ≈ 1 s y el turno es único, así que 0,5 s no cambia el ritmo por sí solo; lo marca
  la paciencia corta.
- **Batería:** la norma es no sumar guiones y el presupuesto es 10 min; son tres guiones nuevos. Medir y decirlo al
  terminar; si se pasa, proponer a Álvaro fundir espada y fuego.
- **`t5-titulo-caido`** (en paralelo) pone otro caído con capa de color en este tramo. Antes de tocar `CuerpoCaido`,
  mirar si `main` ya trae el tinte de capa o un haz y reutilizarlo; quien se fusione después concilia.
- **`Esqueleto`** está en ~556 líneas: la marcha en formación, con un gancho mínimo; si crece, componente aparte.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/scripts/personajes/formacion_marcha.gd` (nuevo) | Pura: puestos(n), giro y avance, transiciones de estado, reparto de anillos |
| `juego/scripts/escenario/ejercito.gd` (nuevo) | Nodo: crea los ocho, aplica la formación, encuadre, vencido, grupo `reiniciables` |
| `juego/scripts/escenario/monton_huesos.gd` (nuevo) | Los dos montones |
| `juego/scripts/personajes/esqueleto.gd` | Gancho «en formación» en `_comportamiento()`; clip `atacar_5_golpe_final` en `_clips_accion()` |
| `juego/scripts/escenario/cuerpo_caido.gd` | Tinte opcional de capa y penacho (`_apagar_materiales()`) |
| `juego/scripts/escenario/tramo_descenso.gd`, `mapa_descenso.gd` | Montar ejército, caído, memorial y haz (como `Nivel._caido_de_inicio()`); datos (puestos, línea, caído, huesos) |
| `juego/scripts/nucleo/estado_juego.gd` | `ejercito_vencido` y `reiniciar_partida()` |
| `juego/scripts/nucleo/sonidos.gd` | `marcha_huesos` (emisor mudo). El golpe usa un sonido metálico existente |
| `juego/pruebas/…`, `cobertura.txt` | Unitaria, tres guiones, ajustes a los que cruzan el tramo, sitio en `tutorial_rendimiento` |
| `docs/niveles/tutorial_05_prompt.md`, `tutorial_05_nivel.json` | ⑨, §5.4 y §7: bloque de 1,2 m, línea en z = 101, recomposición (los PNG del mapa no se regeneran) |

## Conocimiento

- **Leer para implementar:** mecánicas `enemigos`, `proyectiles`, `camara_y_fijado`, `memorial`,
  `vida_muerte_reaparicion`; estructura `personajes`, `escenario_tramos` (solo «El tramo 5»), `escenario_objetos`,
  `nucleo`, `pruebas`.
- **Actualizar al terminar:** `enemigos` (el ejército; palabras «ejército, formación, marcha», también en el índice),
  `memorial` (el de `ejercito`), `camara_y_fijado` (encuadre), `vida_muerte_reaparicion` (vencido),
  `estructura/personajes`, `escenario_tramos`, `escenario_objetos`, `nucleo`, `pruebas`.
- **Corregido durante el refinado:** `mecanicas/enemigos` (la cadencia de grupo menor que un tajo no tiene efecto).

## Arte y sonido

Sin Blender: clip existente para el golpe, tinte por override (no se editan `.glb`), montones por código. Comprobar en
render que el ocre se lee en la penumbra y conserva la trama. Sonidos: `marcha_huesos` mudo hasta `t5-atmosfera`.

## Plan de implementación

1. `FormacionMarcha` con `prueba_formacion_marcha` (puestos, giro, rotura, huida, anillos).
2. `ejercito_vencido` (con `prueba_estado`) y el caído ocre, huesos, haz y memorial en el tramo; captura.
3. Nodo del ejército: ocho en `ESPERA`, aviso y marcha; apagarlo en los guiones que cruzan el tramo.
4. Rotura, anillos, ataques, encuadre, vencido y reinicio.
5. Huida y recomposición.
6. Guiones, GIF (fotogramas a `recursos/`, con `.gdignore`), arranque antes/después, fps.
7. Doc del nivel, JSON y conocimiento.

## Criterios de aceptación

- [x] **CA1** — Esperan en bloque de 1,2 m; no se mueven con z > 101 y al cruzarla hay ojos, un golpe y marcha a 1,6 m/s
  girando ≤ 40°/s, sin perder el puesto más de 0,3 m. · unitaria + `t5_ejercito_espada` — evidencia: `prueba_formacion_marcha` y `t5_ejercito_espada` en verde
- [x] **CA2** — Rompen filas a 6 m, al recibir una bola y al ser heridos (también antes de la línea). · unitaria + guiones — evidencia: unitaria, `t5_ejercito_espada` (6 m y herido antes de la línea) y `t5_ejercito_fuego`
- [x] **CA3** — Nunca dos en `ATAQUE` a la vez; con el caballero quieto, ≥ 4 ataques en 6 s; cuatro a 1,4 m y el resto a
  2,8 m; al caer uno interior otro ocupa su sitio. · `t5_ejercito_espada` — evidencia: `t5_ejercito_espada`
- [x] **CA4** — No se amontonan (ningún par a < 0,45 m) ni se quedan parados fuera de su anillo más de 2 s. · `t5_ejercito_espada` — evidencia: `t5_ejercito_espada`, con la separación añadida (`hueco_minimo`)
- [x] **CA5** — Con coraza se les vence retrocediendo y rodando. · piloto (`t5_ejercito_espada`) y Álvaro jugando — evidencia: el piloto los vence sin morir (curándose); **falta que Álvaro lo juegue**
- [x] **CA6** — Con túnica, dos bolas al bloque tumban **al menos 3**. · `t5_ejercito_fuego` — evidencia: `t5_ejercito_fuego`: caen 5 con dos bolas, fijando
- [x] **CA7** — Huir ≥ 1,5 s: los vivos vuelven, se recompactan, conservan daño y repiten la marcha. · `t5_ejercito_espada` — evidencia: `t5_ejercito_espada`
- [x] **CA8** — Vencidos sin formar el memorial: ni al morir ni al descansar vuelven. Con uno en pie: vuelven los ocho con
  vida 3. · `t5_ejercito_memorial` — evidencia: `t5_ejercito_memorial`
- [x] **CA9** — El memorial solo se ofrece con los ocho caídos; formado, se muere y se reaparece en él sin ejército;
  cinta ocre. · `t5_ejercito_memorial` — evidencia: `t5_ejercito_memorial`
- [x] **CA10** — Encuadre lejos ×1,2 con 2 o más, y se suelta con 1, al huir y al morir. · `t5_ejercito_espada` — evidencia: `t5_ejercito_espada`
- [x] **CA11** — Los ocho con `suelta_esperanza`. · `t5_ejercito_espada` — evidencia: `t5_ejercito_espada`
- [x] **CA12** — ≥ 60 fps con los ocho a 1080p y el arranque no sube más de 1 s. · `pruebas.bat extra` (`tutorial_rendimiento`) — evidencia: 122–130 fps a 1080p con los ocho (30–77 con otras sesiones probando a la vez); arranque: menos de 0,2 s con y sin ellos
- [x] **CA13** — GIF de la marcha y captura del caído ocre. · Álvaro los ve — evidencia: `recursos/marcha.gif` y `recursos/caido_cerca.png`; pendientes de que Álvaro los vea

## Pruebas

- `prueba_formacion_marcha` (nueva), `prueba_estado`, `prueba_mapas_descenso` (puestos, huesos y caído en zona pisable y en
  `t5_ejercito`).
- `t5_ejercito_espada`, `t5_ejercito_fuego`, `t5_ejercito_memorial` (nuevos, en `cobertura.txt`).
- **Romper a propósito:** separación a 3 m (cae CA6); distancia de rotura a 0 (CA2); quitar el turno único (CA3); no
  marcar `ejercito_vencido` (CA8); `reinicio_memorial = true` (CA8); no soltar el zoom (CA10).

## Riesgos

- Encadenar tajos sin pausa puede resultar duro con 3 rombos (túnica) rodeado: ajustar `paciencia`, no la vida.
- Al girar, los puestos de los extremos corren más que el bloque: dejar que caminen hasta 2,3 m/s para no perderlo.
- La bola alcanza hasta 14 m: con dos o tres bolas desde lejos puede que la marcha apenas se vea (rompen al primer
  impacto). Es el comportamiento pedido.
- El ocre apagado por la noche puede leerse marrón.

## Preguntas abiertas

- (Ninguna.)

## Historial

- 2026-12-22 — creada y aprobada por Álvaro.
- 2026-12-22 — implementada; `pruebas.bat cambios` (batería completa) en verde. Añadido sobre el diseño: separación mínima entre los sueltos y el guion de fuego fija antes de lanzar.
