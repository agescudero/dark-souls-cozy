# Correr y estocada en carrera

- **Tarea:** `correr`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-09 · **Última revisión:** 2026-12-09

## Petición original

> Vamos a añadir una mecánica de correr. El botón de esquivar, si se pulsa una vez es un esquive, si se mantiene
> pulsado sirve para correr. La velocidad de carrera no debe ser muy grande, similar a la que se consigue ahora si el
> personaje va saltando sin parar.
>
> (Al refinar) Una pulsación corta, de menos de unos 0,25 s, es voltereta, y si mantienes, corres. Para la velocidad,
> acepto tu propuesta [1,4 × la velocidad del equipo]. Adelante con el ataque en carrera. No hace más daño, pero sí lanza
> hacia atrás al enemigo en radio 1. La animación será una estocada, proyectando la espada hacia delante y el escudo
> hacia atrás. Este ataque solo está disponible con espada (no con bastón). Adelante con el clip nuevo de carrera.

## Resumen

El botón de esquivar (B / ◯ / Mayús) pasa a tener dos usos: pulsación corta = voltereta (al soltar), mantenerlo =
correr a 1,4 × la velocidad del equipo. Corriendo con espada, atacar lanza una **estocada en carrera**: 1 de daño, empuja
1,5 m hacia atrás a quien alcance delante y rompe la guardia de los que se cubren. Dos clips nuevos del caballero:
`esprintar` y `ataque_carrera`.

## Experiencia de juego buscada

- Correr es para recorrer, no para huir sin coste: un poco más rápido que trotar, «como ir saltando sin parar». Se nota
  sobre todo con coraza, que hoy se siente lenta.
- Se ve: el caballero se inclina hacia delante, zancada larga, capa y pluma muy al viento, polvo en los pies.
- La estocada en carrera es una embestida: el caballero se lanza con la espada por delante y el escudo atrás,
  se desliza por la inercia y quien la recibe sale despedido. Tiene una recuperación clara en la que se le puede
  castigar: no sustituye al combo, abre peleas o saca de encima a un esqueleto que se cubre.
- La voltereta sigue respondiendo igual de bien a una pulsación normal (sale al soltar, unos 0,1 s después).

## Alcance

- **Incluye:**
  - voltereta al soltar una pulsación corta; carrera al mantener;
  - velocidad de carrera por equipo;
  - estocada en carrera solo con espada, con ruptura de guardia;
  - clips `esprintar` y `ataque_carrera` del caballero (los usa también la túnica, que comparte muñeco);
  - polvo en los pies al correr (propuesta de Claude: efecto existente `Efectos.polvo`);
  - chuleta de controles de la demo actualizada;
  - pruebas y documentación.
- **No incluye:**
  - aguante o resistencia (correr no se agota);
  - salto más largo en carrera (el salto mide lo mismo que ahora);
  - ataque en carrera con bastón o sin arma;
  - enseñar la carrera en el tutorial (cuando se quiera, en otra tarea; aquí solo la chuleta de la demo);
  - clips de carrera para otros personajes (capitán, corte, esqueletos, aldeanos: siguen con sus clips);
  - sonidos nuevos (se usan `espadazo`, `impacto` y `bloqueo_espada`).

## Diseño

### Botón de esquivar: pulsación corta o mantener

- Al **pulsar**, empieza a contar el tiempo de pulsación. No pasa nada todavía.
- Al **soltar antes de `umbral_carrera`** (0,25 s): es una voltereta. Se carga el búfer de voltereta
  (`_t_buffer_rodar = buffer_entrada`, como hoy al pulsar), así que funcionan igual que ahora el búfer, el encadenado
  tras un ataque (`f > impacto`) y la cancelación de una voltereta con otra.
- Al **pasar de `umbral_carrera` con el botón pulsado**: es carrera. Soltar después ya no hace voltereta.
- La lógica de «corta o mantenida» va en una clase pura con pruebas unitarias (`PulsacionEsquivar`, en
  `scripts/personajes/` o `scripts/nucleo/`): recibe pulsado/soltado y delta y devuelve `VOLTERETA`, `CARRERA` o nada.
- Se cuenta en tiempo de juego (con la pausa, no avanza). Con `_t_sin_entrada > 0` (tras volver de un menú) se
  descarta la pulsación en curso.

### Carrera

- Se corre si a la vez: el botón está mantenido (ya es `CARRERA`), el stick o las teclas piden movimiento
  (`dir.length() > 0.2`), estado `LIBRE`, en el suelo y **sin guardia** (alzar el escudo corta la carrera).
- Velocidad: `vel_carrera = vel_correr × FACTOR_CARRERA` (1,4). Con coraza y escudo (factor 0,7): 2,66 → 3,72 m/s; con
  túnica sin escudo (factor 1,0): 3,8 → 5,32 m/s. Se recalcula al cambiar de equipo (donde hoy se recalcula `vel_correr`).
- Aceleración y frenada: las de ahora (`acel_suelo`, `frenada_suelo`).
- **Con enemigo fijado:** mientras corre mira hacia donde va (no hace paso lateral ni marcha atrás), sin perder el
  fijado; al dejar de correr vuelve a mirarle.
- **Salto desde la carrera:** mide lo mismo que uno normal. Al despegar, la velocidad horizontal pasa a la base en la
  misma proporción que hoy, pero tomando como «máxima» la de carrera: `hv *= VELOCIDAD_BASE / vel_carrera` cuando se
  despega corriendo (y la regla actual, `maxf(1, VELOCIDAD_BASE / vel_correr)`, si no). Si al aterrizar sigue el botón
  mantenido, sigue corriendo.
- Polvo: una nube pequeña de `Efectos.polvo` en los pies cada 0,25 s mientras corre (ajustable).
- Animación: la mezcla de locomoción gana un tercer punto, `esprintar`, entre `vel_correr` y `vel_carrera`
  (`Animador`: reposo ↔ caminar ↔ correr ↔ esprintar, mezcla continua según la velocidad real).

### Estocada en carrera

- Se lanza al pulsar atacar (con el búfer de ataque de siempre) si: arma = espada, en el suelo, corriendo desde hace
  al menos `t_min_carrera` (0,3 s) y sin guardia. Con bastón, atacar lanza la bola de fuego como siempre; sin arma, nada;
  con espada y menos de 0,3 s corriendo, el golpe 1 del combo normal.
- Clip `ataque_carrera` (24 fps): preparación hasta el 3, impacto en el 6, golpe activo del 5 al 8, duración 20.
- Movimiento: conserva la velocidad de carrera hasta el impacto y desde ahí se frena hasta pararse en el fotograma 10
  (embestida que se desliza ~1 m).
- **No encadena** con el combo. No se puede cancelar con voltereta ni salto antes del fotograma 16 (recuperación
  castigable de unos 0,42 s tras el golpe activo). Desde el 16, voltereta, salto o moverse lo cortan, como en el combo.
- Zona de golpe: **solo delante**, una esfera de radio `Medidas.radio(1)` (0,75 m) centrada a `Medidas.radio(1)` por
  delante del caballero, a 0,4 m de altura. Cada objetivo, un solo golpe.
- Golpe: daño 1 (como un golpe normal), cuerpo a cuerpo, con empuje de 1,5 m en 0,5 s (`Golpe.empuje_m`,
  `duracion_empuje`) y un campo nuevo `Golpe.rompe_guardia = true`.
- **Contra quien se cubre** (esqueleto con escudo con la guardia alzada y el golpe de frente): no le hace daño, pero le
  rompe la guardia: queda aturdido 1 s (estrellas y ojos casi apagados, como tras la defensa perfecta) y retrocede
  1,5 m (`Enemigo.aturdir(origen, 1.0, 1.5, 0.5)`). El caballero **no rebota** (no hay `_rebotar`). Suena
  `bloqueo_espada` con chispas.
- Contra quien no se cubre (esqueletos sin escudo, de espaldas, magos, arquero, aldeanos): 1 de daño, su reacción de
  daño de siempre y el empuje de 1,5 m. Vasijas y cajas: se rompen como con cualquier golpe.
- Al acertar: parada de impacto y sacudida como un golpe del combo de fuerza 1,4.

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Umbral pulsación corta / mantener | 0,25 s | sí | `PulsacionEsquivar` (`@export` en `Carrera`) |
| Factor de velocidad de carrera | 1,4 × `vel_correr` | sí | `Carrera.FACTOR_CARRERA` |
| Tiempo mínimo de carrera para la estocada | 0,3 s | sí | `Carrera.t_min_carrera` |
| Clip `ataque_carrera`: preparación / impacto / activo / fin | 3 / 6 / 5–8 / 20 fotogramas | sí (con el clip) | `Carrera` (tabla como `Jugador.COMBO`) |
| Sin cancelar hasta | fotograma 16 | sí | `Carrera` |
| Zona de golpe | esfera de radio 1 (0,75 m) a radio 1 por delante, a 0,4 m | sí | `Carrera`, `Medidas.radio(1)` |
| Daño | 1 | sí | `Carrera` |
| Empuje | 1,5 m en 0,5 s | sí | `Carrera` |
| Aturdimiento al romper la guardia | 1 s | sí | `Carrera` |
| Frenada tras el impacto | hasta parar en el fotograma 10 | sí | `Carrera` |
| Polvo al correr | cada 0,25 s | sí | `Carrera` |

### Casos límite

- **Mantener sin mover el stick:** ni corre ni, al soltar tras 0,25 s, hace voltereta.
- **Mantener desde antes** (durante un ataque, una voltereta, en el aire, en guardia): en cuanto se cumplan las
  condiciones de carrera, corre. Una pulsación corta durante una voltereta (soltada a tiempo) la encadena como hoy.
- **Soltar la guardia con el botón de esquivar mantenido:** vuelve a correr.
- **Golpeado mientras corre:** la reacción de daño de siempre corta la carrera; si sigue mantenido al recuperarse,
  vuelve a correr.
- **Pausa, menú de equipo o muerte a mitad:** la pulsación se descarta; al volver no hay voltereta fantasma. Reiniciar:
  todo a cero.
- **Durante la estocada en carrera el caballero muere o le golpean:** se corta como cualquier ataque.
- **Bordes y fosos:** correr hacia un foso se cae igual que trotando; la estocada en carrera no impide caer por un
  borde (sigue la física de siempre).
- **Tutorial:** se puede correr (el control existe en todo el juego), pero no se enseña. Las escenas que quitan el
  control (`GUION`) ignoran la pulsación.
- **Teclado:** Mayús mantenido = correr; Ctrl sigue siendo caminar. Con Ctrl y Mayús a la vez gana correr.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Cuándo sale la voltereta | Al soltar una pulsación < 0,25 s | Al pulsar, y correr al mantener tras la voltereta (sin retraso en el esquive, pero sin poder correr sin rodar) | Álvaro |
| Velocidad de carrera | 1,4 × la del equipo | Fija a 3,8 m/s (con túnica no haría nada) | Álvaro (propuesta de Claude) |
| Salto en carrera | Mide lo mismo que uno normal | Más largo (habría que rehacer fosos y pilares) | Álvaro |
| Estocada contra escudo | Sin daño, rompe la guardia, aturde 1 s y empuja 1,5 m | Bloqueo normal con rebote | Álvaro («un instante»: Claude fija 1 s; la defensa perfecta son 2 s) |
| Alcance del empuje | Solo delante, radio 1 | Alrededor, como la onda del ataque en caída | Álvaro |
| Empuje y disponibilidad | 1,5 m; tras 0,3 s corriendo; recuperación ~0,42 s | 2,5 m (demasiado: tira de los pilares); sin carrera previa | Álvaro |
| Aguante | Sin aguante | Barra de resistencia (no existe el sistema; fuera de la demo) | Claude |
| Dónde va el código | Componente `Carrera` (hijo del Jugador, como `Fijador`) + clase pura `PulsacionEsquivar` | Dentro de `jugador.gd` (ya tiene 991 líneas; la regla es ~600) | Claude |
| Fijado y carrera | Corre mirando hacia donde va y conserva el fijado | Correr de lado mirando al fijado (la zancada de carrera no sirve de lado) | Claude |
| Polvo al correr | Sí, `Efectos.polvo` cada 0,25 s | Nada (se leería peor la carrera desde la isométrica) | Claude (propuesta; se puede quitar) |
| Clips nuevos | Solo en el caballero (con la túnica) | En todos los que reutilizan clips del caballero (capitán, corte): no corren en el juego | Claude |

## Impacto en lo existente

- `scripts/personajes/jugador.gd`: `_leer_botones` (la voltereta ya no se carga al pulsar, sino desde
  `PulsacionEsquivar` al soltar), `_estado_libre` (velocidad máxima de carrera, orientación con fijado), `_saltar`
  (proporción con `vel_carrera`), recálculo de velocidades al cambiar de equipo, `CLIPS_ACCION` (`ataque_carrera`),
  nuevo estado `ATAQUE_CARRERA` (o el que decida la implementación) delegado en `Carrera`. Lo nuevo va a `Carrera`
  para no engordar `jugador.gd`.
- Nuevos: `scripts/personajes/carrera.gd` (componente), `scripts/personajes/pulsacion_esquivar.gd` (pura).
- `scripts/personajes/animador.gd`: tercer punto de mezcla `esprintar` y velocidades de referencia
  (`cambiar_velocidades` con la de carrera).
- `scripts/combate/golpe.gd`: campo `rompe_guardia`.
- `scripts/personajes/esqueleto.gd` (`recibir_golpe`): si está cubierto y `golpe.rompe_guardia`, aturdir en vez de
  parar; devuelve `Golpe.BLOQUEADO` (o un resultado nuevo si hace falta) sin que el jugador rebote.
- `scripts/interfaz/interfaz.gd`: chuleta («B rodar (mantener: correr)», «Shift rodar (mantener: correr)», «corriendo +
  atacar = estocada en carrera»).
- `arte/personajes/caballero/animaciones_v3.py`: clips `esprintar` y `ataque_carrera` (22 clips en el `.glb` del
  caballero); `VIENTO` de `esprintar` ≈ 6,5 m/s². `comprobar_choques.py`: par nuevo **escudo–capa** (ya deformada).
- `arte/exportados/caballero/caballero_v3_animado.glb` y su copia en `juego/arte/caballero/` (con `--import`).
- Pruebas: `estrategia` y `recorrido` usan `_rodar_hacia` (pulsar y soltar en un fotograma: sigue valiendo, pero la
  voltereta sale un fotograma después). `tutorial_limites` alterna saltar y rodar: revisar que siga pasando. Nueva
  unitaria y nuevo guion (ver «Pruebas»).
- Docs: `docs/caballero.md` (tabla de clips, la carrera y la estocada en carrera), `juego/README.md` (controles),
  `juego/pruebas/LEEME.md` (guion nuevo), `CLAUDE.md` (estado y controles).
- Otras specs: `tutorial-v1` está en curso (F5 y F6). No se tocan sus archivos salvo la chuleta común; el tutorial
  oculta la chuleta.

## Arte y sonido

### Clip `esprintar` (bucle, 12 fotogramas ≈ 0,5 s por ciclo; dos zancadas)

- Torso inclinado ~15° hacia delante (la cabeza grande se adelanta: vigilar que no tape la espada), zancada más
  larga y alta que `correr`, brazos con más vaivén pero **nunca por encima del hombro**.
- Espada baja y arrastrada hacia atrás, como en `correr`, con la punta **por encima del suelo** en todo el ciclo.
- Escudo al costado, paralelo al cuerpo; **nunca hacia la cara**.
- Viento relativo mayor que en `correr` (≈ 6,5 m/s² en `VIENTO`): capa y pluma muy atrás.
- Con la túnica y el bastón (mismo clip): medir bastón–suelo, mangas y bastón–rostro y sombrero–suelo.
- Empieza con la misma pierna que `caminar` y `correr`, para que la mezcla no cruce las piernas.

### Clip `ataque_carrera` (sin bucle, 20 fotogramas)

- 0–3: recoge la espada a la altura del pecho, el cuerpo se adelanta (preparación corta: viene con la inercia).
- 4–6: estocada: brazo de la espada estirado **al frente, a la altura del pecho** (no por encima del hombro), hoja
  horizontal; brazo del escudo **hacia atrás**, escudo detrás del costado y paralelo al cuerpo. Impacto en el 6.
- 7–10: se mantiene la estocada mientras se desliza.
- 11–20: vuelve a la pose de reposo (empieza y acaba en reposo, como los golpes del combo).
- Holguras ≥ 0 en: escudo–yelmo, hoja–cabeza/coraza, hoja–suelo y **escudo–capa** (par nuevo). Mide lo que añade sobre
  los cruces que ya existían (`CLAUDE.md`, lecciones).
- Hoja de fotogramas en `arte/previews/caballero/` (esprintar y ataque_carrera), vista lateral e isométrica.

### Sonido

- Estocada en carrera: `espadazo` al lanzarla; `impacto` al herir; `bloqueo_espada` con chispas al romper una guardia.
- Carrera: sin sonido propio (no hay pasos aún en el juego).

## Plan de implementación

1. **Pulsación corta o mantener.** `PulsacionEsquivar` (pura) con su unitaria; el Jugador carga la voltereta al soltar.
   El juego funciona igual que antes (sin carrera todavía). Batería en verde.
2. **Carrera con los clips actuales.** Componente `Carrera`: velocidad 1,4×, condiciones, fijado, salto con la proporción
   nueva, polvo. Animación provisional: `correr` a más velocidad. Guion `carrera` (velocidades, voltereta, salto).
3. **Clip `esprintar`.** En `animaciones_v3.py`, choques (caballero y túnica), hoja de fotogramas, `.glb`, importación;
   tercer punto de mezcla en `Animador`.
4. **Clip `ataque_carrera`.** Poses, par escudo–capa en `comprobar_choques.py`, holguras, hoja de fotogramas, `.glb`.
5. **Estocada en carrera.** Estado de ataque en `Carrera`, zona de golpe, `Golpe.rompe_guardia`, aturdimiento en
   `Esqueleto`; ampliación del guion `carrera`.
6. **Chuleta y documentación.**
7. **Verificación final:** todos los CA, batería completa, capturas y GIF.

## Criterios de aceptación

- [x] **CA1** — Una pulsación de menos de 0,25 s hace la voltereta al soltar; mantener 0,25 s o más no la hace, ni al
  soltar. · *Cómo se comprueba:* unitaria `prueba_pulsacion_esquivar.gd` + guion `carrera`.
- [x] **CA2** — Mantenido y moviéndose, corre a 1,4 × su velocidad: con coraza y escudo, 3,72 m/s (± 0,1); con túnica
  sin escudo, 5,32 m/s (± 0,1). Sin mover el stick no corre. · *Cómo se comprueba:* guion `carrera`.
- [x] **CA3** — Alzar la guardia corta la carrera; soltarla con el botón mantenido vuelve a correr. · *guion `carrera`*.
- [x] **CA4** — Un salto desde la carrera mide lo mismo que uno trotando (± 5 %), con coraza y con túnica. ·
  *guion `carrera`*.
- [x] **CA5** — Con enemigo fijado, corre mirando hacia donde va y conserva el fijado; al parar vuelve a mirarle. ·
  *guion `carrera`*.
- [x] **CA6** — Corriendo con espada ≥ 0,3 s, atacar lanza la estocada en carrera; con menos de 0,3 s, el golpe 1 del
  combo; con bastón, la bola de fuego. · *guion `carrera`*.
- [x] **CA7** — La estocada en carrera hace 1 de daño a un esqueleto sin escudo delante y lo empuja 1,5 m (± 0,2);
  uno detrás del caballero no recibe nada. · *guion `carrera`*.
- [x] **CA8** — Contra un esqueleto con la guardia alzada de frente: sin daño, aturdido ~1 s (estrellas) y empujado
  1,5 m (± 0,2); el caballero no rebota. · *guion `carrera`*.
- [x] **CA9** — La estocada en carrera no encadena con el combo ni se cancela antes del fotograma 16. · *guion `carrera`*.
- [x] **CA10** — `esprintar` y `ataque_carrera` sin cruces nuevos: holguras ≥ 0 (o sin exceso sobre los cruces que ya
  existían) en escudo–yelmo, hoja–cabeza/coraza, hoja–suelo y escudo–capa; `esprintar` también con la túnica
  (bastón–suelo, mangas/bastón–rostro, sombrero–suelo). · *`comprobar_choques.py`*.
  → esprintar: escudo–yelmo 2,3, hoja–cuerpo 5,7, hoja–suelo 19,0, escudo–capa 9,9; túnica: bastón–suelo 4,1,
  mangas/bastón–rostro 5,0, sombrero–suelo 49,5. ataque_carrera: 4,6 / 3,1 / 8,7 / 3,1 y todo ≥ 0 con la túnica. Nota:
  esprintar con la túnica da tela–piernas −3,4 y caída–bota −0,4 (no exigidos aquí; misma causa que la excepción de
  `correr`, −3,2): aceptado por Álvaro (2026-12-09).
- [x] **CA11** — La carrera y la estocada se ven bien y se leen desde la cámara del juego. · *hoja de fotogramas + GIF
  del piloto + Álvaro jugando*.
  → hojas `arte/previews/caballero/esprintar_hoja.png`, `ataque_carrera_hoja.png`, `correr_perfil.png`; capturas del
  juego en `arte/previews/caballero/correr_juego/` (corriendo, estocada, guardia rota). Validado por Álvaro (2026-12-09).
- [x] **CA12** — La voltereta se siente igual de rápida en combate. · *Álvaro jugando*. → validado por Álvaro (2026-12-09).
- [x] **CA13** — `pruebas.bat` en verde, sin `ERROR` de Godot ni fugas. · *`pruebas.bat`*. → 0 fallos (2026-12-09).

## Pruebas

- **Unitaria nueva `prueba_pulsacion_esquivar.gd`:** pulsación de 0,1 s → voltereta al soltar; 0,3 s → carrera a los
  0,25 s y nada al soltar; soltar y volver a pulsar; descartar (menú). *Romper:* umbral a 0 → falla «0,1 s es voltereta».
- **Guion nuevo `carrera`** (demo, zona de inicio y ruinas): CA1–CA9, con coraza y con túnica (cambiando el equipo con
  `Equipo` en el guion). *Romper:* factor 1,0 (CA2 falla); no cortar con la guardia (CA3); sin la proporción en el
  salto (CA4); estocada sin exigir 0,3 s (CA6); zona de golpe alrededor (CA7, el de detrás); sin `rompe_guardia`
  (CA8, rebota y no aturde); cancelable desde el impacto (CA9).
- **Existentes:** `estrategia`, `recorrido`, `tutorial_limites` y el resto, en verde.
- **Arte:** `comprobar_choques.py -- esprintar ataque_carrera` y `-- render mago esprintar` con su comprobación.

## Riesgos

- **Retraso del esquive:** la voltereta sale al soltar (≈ 0,1 s en una pulsación normal). Si Álvaro lo nota en
  combate, la alternativa es bajar el umbral a 0,2 s o volver a «voltereta al pulsar y carrera tras ella».
- **Escudo hacia atrás contra la capa:** la capa cuelga justo detrás; puede hacer falta abrir el brazo del escudo hacia
  el costado trasero o bajar el escudo. Se mide con el par nuevo.
- **Mezcla de tres velocidades:** con túnica, `vel_correr` (3,8) y `vel_carrera` (5,32) separan bien; con coraza
  (2,66 → 3,72) también. Si el clip `esprintar` resbala los pies, ajustar la zancada a la velocidad media.
- **`jugador.gd` grande:** si `Carrera` necesita mucho acceso interno del Jugador, exponer lo justo (como hace
  `Fijador`), sin duplicar lógica de golpes (`_golpear`, `_aplicar_golpe`).

## Preguntas abiertas

- Ninguna que cambie lo que se construye. Valor por defecto aceptado al refinar: «aturde un instante» = 1 s (ajustable).

## Historial

- 2026-12-09 — creada y aprobada por Álvaro.
- 2026-12-09 — implementada (`/game-implement correr`): CA1–CA10 y CA13 con el guion `carrera` (26 comprobaciones) y las
  holguras; CA11 y CA12, a validar por Álvaro jugando. Con la túnica no hay estocada (la espada pide la coraza).
- 2026-12-09 — Álvaro da el visto bueno a CA11, CA12 y a la excepción de la túnica en `esprintar`.
