# Greybox del tramo 2: «El santuario de Elanda»

- **Tarea:** `t2-greybox`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-14 · **Última revisión:** 2026-12-14

## Petición original

> Construye en greybox todo el tramo 2 del tutorial, «El santuario de Elanda», sobre el Tramo2 que dejó t2-mundo-continuo.
> Lee docs/niveles/tutorial_02_prompt.md §2 (coordenadas, alturas, regla de verticalidad, muros del lado de la cámara,
> peldaños como rampas, límites) y §3 (zonas), y recorre §4 para saber qué hay en cada sitio. Los datos están en
> docs/niveles/tutorial_02_nivel.json: pásalos a MapaRuinas como datos puros, con su prueba unitaria como
> prueba_mapa_tutorial.
>
> Alcance:
> - Suelos a su altura (tabla de §2), con rampas donde hay escalinatas: escalinata 1 (33, 40) → (33,5, 32,5); bajada de
>   la hornacina (40,5, 50,5) → (47,5, 56); rampa del arquero (69,5, 22,5) → (73,5, 17) → (71,5, 12,5); escalinata grande
>   de z = 50,5 (Y +2,5) a z = 18,5 (Y +8,5). Peldaños solo pintados.
> - Muros drazgos como cajas: los de la puerta del atrio, el muro de contención entre la galería y la escalinata
>   (83, 19,5) → (83, 49,5) con su pretil de 0,6 m, y los de la sala del foso (bajos los del sur y el este).
> - El foso sin fondo, de x = 104 a x = 119,5 y de z = 15 a z = 20: al caer por debajo de Y −6 actúa el rescate que ya
>   existe.
> - Bosque y límites invisibles alrededor, como en el tramo 1; nunca se ve el vacío salvo en el foso.
> - Árboles, pilares, columnas, arco, poste, relieve y puerta-losa como primitivas, en sus coordenadas.
> - Un Marker3D por beat (T2_B01…T2_B20), CP3 (33,5, 32,5), CP4 (82, 51,7) y CP5 (101,2, 23) con orden 4, 5 y 6, y las
>   zonas de enemigos t2_patio, t2_plaza, t2_arquero, t2_escalinata y t2_foso (§3).
> - Mueve aquí el «Continuará…» provisional: trigger en la línea x = 122, de z = 25,5 a z = 29,5 (⑳), tras la puerta, que
>   de momento queda abierta.
>
> Hecha cuando: voy del campamento a ⑳ sin carga en 3–4 minutos sin enemigos, sin atascarme ni escaparme; ningún muro o
> terraza me tapa; si me caigo al foso vuelvo al borde (el rombo de daño llega en t2-sala-foso). Fotos desde la cámara de
> juego en cada beat, en arte/previews/tutorial_02/greybox/. Guiones nuevos t2_recorrido y t2_limites.

## Resumen

Se levanta el santuario entero sobre `TramoRuinas`: suelos a su altura, rampas, muros, foso, bosque en ladera,
obstáculos como primitivas, marcadores, checkpoints y zonas, sin enemigos ni objetos de juego. El «Continuará…» pasa a
⑳. Es la base sobre la que se construyen las tareas `t2-*` siguientes, así que la geometría tiene que dejar pasar ya las
flechas y las vistas que ellas necesitan.

## Experiencia de juego buscada

Se sale del bosque del tramo 1 y se **sube** por terrazas sin ninguna carga; cada subida va hacia el fondo de la pantalla
y nada de lo alto tapa al caballero. El santuario es una colina tragada por el bosque. Se lee por dónde se va (losas y
caminos frente a ladera con árboles) y se ven promesas: el balcón D3 desde el pasaje.

## Alcance

- **Incluye:** todo lo de la petición; además, peanas provisionales para las estatuas E1–E5 (ocupan sitio y el recorrido
  debe contar con ellas), la capa de colisión de límites (ver Diseño) y la construcción en segundo plano si hace falta.
- **No incluye:** enemigos, K, vasijas, llamitas, arbustos, interactuables y sus textos (`t2-desvios-estatuas`,
  `t2-emboscada`, `t2-arqueros`, `t2-sala-foso`); antorchas, braseros, haces de luna, niebla, partículas y sonido
  (`t2-atmosfera`); el kit drazgo y las estatuas definitivas; el daño al caer al foso; el aumento de zoom de la plaza y
  la escalinata.

## Diseño

Coordenadas **locales** del tramo (mundo = local + (74, 0, −55,5)). La fuente es `docs/niveles/tutorial_02_nivel.json`,
con los **dos cambios** de abajo (rampa y muro).

### Lo pisable y las alturas

Las formas son las de `transitable` del JSON (caminos, claros, polígonos), incluida «salida jefe» como camino pisable de
4 m hasta x = 126 (su final lo cierra un límite). Alturas:

| Zona | Y |
|---|---|
| Z5 entrada, atrio, camino al patio, Z6 patio | +0,5 |
| D1 bajada | de +0,5 a −0,5 a lo largo del camino (40,5, 50,5) → (44, 54,5) → (47,5, 56) |
| D1 hornacina | −0,5 |
| Escalinata 1 | de +0,5 (z = 40) a +2,5 (z = 32,5) |
| Z7, D2 (cornisa y balcón), Z8 paso y patio, Z9 | +2,5 |
| Z8 rampa | de +2,5 a +5,5 (ver abajo) |
| Z8 repisa | +5,5 |
| Z10 escalinata | de +2,5 (z = 50,5) a +8,5 (z = 18,5), lineal en z |
| Z10 galería, D3, Z11 terraza y antesala, Z12 plataforma, salida | +8,5 |
| Z12 galería de los magos | +9 |

- Donde dos formas se solapan mandan las que tienen pendiente (rampa, escalinata 1, bajada). Entre celdas pisables
  vecinas no puede haber un escalón (como mucho 0,15 m cada 0,1 m, como `prueba_tramos`).
- **Cambio 1, rampa del arquero** (la del JSON queda tapada en un 34–39 % por la terraza y la galería): pasa a
  **(69, 24) → (70,5, 17,5) → (63, 12,8)**, 3 m de ancho. La altura está a +2,5 mientras va dentro del patio, sube de
  forma lineal por el recorrido desde que sale del patio hasta que entra en la repisa (≈ 10,3 m, ≈ 16,2°) y sigue a
  +5,5. En el codo no puede quedar escalón (el método por distancia a la polilínea da un salto de 0,5 m en la cara
  interior: interpolar por tramos o redondear el codo). Si hay que retocar las coordenadas, mandan los criterios CA2 y CA3.
- **Cambio 2, muro de contención** (con la cara alta enrasada a +8,5 las flechas de A1–A3 solo alcanzarían un 8–18 % de
  la escalinata): es un muro de x = 81,2 a 84,8 y de z = 19,5 a 49,5 cuya **cara alta baja con la escalinata**:
  Y = min(altura de la escalinata en esa z + 0,6; 8,5). Ese 0,6 es el pretil; no hay otro. La galería queda arriba, como
  un balcón sobre él. Es un prisma inclinado (colisión convexa) o cajas escalonadas de ≤ 0,5 m de largo. Tampoco va
  pretil en el borde este de la galería.

### Alrededores (ladera con bosque)

- Fuera de lo pisable el terreno **sigue la altura del suelo pisable cercano** y desciende con suavidad, con árboles en la
  ladera. No hay cortados a Y 0 alrededor de las terrazas.
- **Tope de la ladera:** nunca sube tanto que tape a alguien que esté al noroeste (altura ≤ suelo de ese punto +
  distancia en la diagonal × tan 35,264°).
- Donde dos niveles se tocan sin ladera posible (p. ej. galería sobre muro, D3 sobre el pasaje), la pared es vertical y
  lisa, mirando a la cámara. Bajo el muro de contención el terreno va a la altura de la escalinata.
- Nunca se ve el vacío salvo en el foso (también con el zoom lejos).
- **Pasillos sin troncos** (las flechas chocan con ellos): la línea (66, 11) → (50,5, 16,6) del presagio y de la repisa
  al patio de Z8. Ningún árbol en el foso.

### Foso

- Rectángulo x 104–119,5, z 15–20: **sin malla de suelo, sin colisión y sin límite invisible** en sus bordes con la
  plataforma y la galería de los magos. `ConstructorTerreno` necesita saber dónde no hay suelo (gancho del `Tramo`,
  p. ej. `hay_suelo(p)`), y para los límites ese rectángulo cuenta como pisable.
- Paredes del foso: caras verticales oscuras desde los bordes hasta Y −10. No se ve un fondo.
- Caer: actúa el rescate actual (`Jugador._reaparecer(false)` al pasar de Y −6).
- **Último suelo seguro:** hoy `punto_seguro` se guarda en cualquier sitio pisado, también al filo, y podría devolverte
  al borde y volver a caer. El nivel contesta `suelo_seguro(p)` (por defecto, sí) y el tramo 2 dice que no a menos de
  1,0 m del foso. La demo no cambia.
- No se puede saltar a la galería de los magos (5 m; el salto recorre ≈ 2,2 m): se comprueba.

### Muros y primitivas (todos con `liso.gdshader`, que se desvanece si tapa)

| Qué | Dónde | Alto / forma |
|---|---|---|
| Muros de la puerta del atrio (ancho 1,4) | (5,5–9,2, 54,5) y (15,8–19,5, 54,5) | 2,5 m; están al sur del atrio y se apoyan en el desvanecido |
| Arco ciclópeo | (9,2, 54,5) – (15,8, 54,5) | dos jambas y un dintel; paso libre ≥ 4 m |
| Sala del foso, norte (ancho 0,9) | z = 5,8, x 103,5–120 | 2,5 m |
| Sala del foso, sur y este | (120, 5,8→25,5), (120, 29,5→34,6), z = 34,6 | 1 m |
| Sala del foso, oeste | x = 103,5, z 5,8–25,6 y 29,4–34,6 | 1 m (queda entre la cámara y la antesala) |
| Puerta-losa (abierta) | (119,5, 25,5) – (119,5, 29,5) | jambas de 1,9 m y la losa hundida, enrasada con el suelo |
| Pilares (con colisión, > 1,5 m) | atrio-patio, plaza, patio de Z8 y terraza, según `objetos` del JSON | caja |
| Columnas rotas de cobertura | (107,5, 26) y (115,5, 26,5), radio 0,8 | cilindro visible; colisión **no cilíndrica para el caballero**: caja u octógono convexo |
| Árboles sueltos | (18,2, 51,8) y (32,5, 44,5) | tronco con colisión y copa |
| Poste | (50,5, 16,6) | madera, 1,4 m |
| Relieve | (74,5, 46,2) – (80,5, 48,8) | panel de 2 m en la pared norte del pasaje |
| Peanas de estatua | E1–E5, según el JSON | caja alta; E2 y E3, a media altura |
| Peldaños | escalinata 1, rampa, escalinata grande, bajada | **solo pintados** (franjas); la colisión es la rampa |

El derrumbe de la entrada ya lo ponen las rocas del tramo 1: no se duplica.

### Límites y capas

Los límites de `ConstructorTerreno` están hoy en `Capas.ESCENARIO`, y el rayo de `Flecha` chocaría con ellos: ninguna
flecha saldría de la galería ni de la repisa. Se crea `Capas.LIMITES` (capa 7, valor 64; con su nombre en
`project.godot`), los límites pasan a ella (también los del tramo 1) y la añaden a su máscara todos los que andan
(caballero, enemigos, neutrales y, si hoy chocan con límites, escombros y monedas). Los proyectiles no.

### Marcadores, checkpoints, zonas y salida

- `Marker3D` `T2_B01`…`T2_B20` en las `ancla` de `beats` del JSON, a la altura del suelo.
- Checkpoints (radio 3 m), mirando hacia donde se sigue: CP3 (33,5, 32,5), orden 4, al norte; CP4 (82, 51,7), orden 5,
  al este; CP5 (101,2, 23), orden 6, al sur.
- `zona_en()`: `t2_patio` (Z6), `t2_plaza` (Z7), `t2_arquero` (patio, rampa y repisa de Z8; no el paso),
  `t2_escalinata` (escalinata, galería y D3), `t2_foso` (plataforma y galería de los magos); el resto, `&""`.
- `suelo_en()`: piedra y losas → `&"piedra"`; musgo (bajada, D2) → `&"tierra"`. `color_suelo()` pinta losas donde el
  JSON dice `losas`.
- «Continuará…»: `FIN_A` = (122, 25,5), `FIN_B` = (122, 29,5).

### Arranque

Hoy «NivelTutorial: construido en» ≈ 5,55 s; con el santuario se estima ≈ 10 s. Orden de trabajo:
1. Medir antes (tres pasadas de `tutorial_rendimiento --verbose` con ventana).
2. Construir y optimizar los constructores sin cambiar el resultado (p. ej. rejilla más gruesa en el margen que no se pisa).
3. Si aun así sube **más de 1 s**: **construir el santuario en segundo plano** (decidido por Álvaro): los datos del
   terreno, el bosque y el esparcido se calculan en `WorkerThreadPool` mientras se juega en el campamento y los nodos se
   crean en el hilo principal, repartidos. El tramo 2 avisa cuando está listo; el caballero no puede llegar antes (el
   camino de entrada se construye al arrancar, y una partida o una prueba que empiece en el tramo 2 espera). Sin
   fundidos ni pantallas de carga, y sin tirones visibles (ningún fotograma > 50 ms por esto).

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Ancho y coordenadas de la rampa | 3 m, ver arriba | sí | `MapaRuinas` |
| Pretil sobre la escalinata | 0,6 m | sí | `MapaRuinas` |
| Muros altos / bajos | 2,5 / 1,0 m | sí | `MapaRuinas` |
| Margen del suelo seguro junto al foso | 1,0 m | sí | `MapaRuinas` |
| Radio de checkpoint | 3 m | sí | `MapaRuinas` |

### Casos límite

- Correr, saltar o rodar hacia el foso desde el borde: cae y vuelve a la plataforma, sin bucle.
- Morir por otra causa no puede pasar (no hay enemigos); «Reiniciar» vuelve al campamento.
- Volver andando del santuario al tramo 1: se puede, sin costuras.
- El salto (0,94 m) sobre muros de 1 m: el límite invisible (4 m) está delante; no se sube encima.
- Armas guardadas: el tramo no tiene zonas pobladas.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Rampa del arquero tapada | Moverla al oeste | Recortar la terraza (se vería el interior del terreno); retranquear terraza y galería (cambia más el mapa) | Álvaro |
| Coordenadas exactas de la rampa | (69, 24) → (70,5, 17,5) → (63, 12,8) | (68,5, 22) → (71, 17,5) → (69, 12,5), la primera propuesta: contando que dentro del patio no sube, quedaba a más de 20° | Claude, confirmado por Álvaro al aprobar |
| Flechas y muro de la galería | El muro baja con la escalinata | Galería hasta el borde (poco margen); flechas por elevación (más difíciles de leer) | Álvaro |
| Alrededores | Ladera con bosque | Terrazas de piedra a la vista (muchas cajas grises) | Álvaro |
| Arranque si sube > 1 s | Construir en segundo plano | Guardar terreno y bosque calculados (se desfasan); aceptar 10 s | Álvaro |
| Duración | La del mapa; «3–4 min» lo valida Álvaro jugando | Agrandar el mapa. La ruta principal mide ≈ 225 m, ≈ 1 min al trote; con desvíos, algo más | Claude, confirmado por Álvaro al aprobar |
| Capa propia para los límites | `Capas.LIMITES` | Excluirlos en cada rayo de proyectil | Claude |
| Peanas de estatua en el greybox | Sí | Dejar el hueco vacío: el recorrido cambiaría luego | Claude |

## Impacto en lo existente

- El diseño (`tutorial_02_prompt.md` §3 y su JSON) pedía la rampa y el muro de otra forma: se actualizan los dos textos
  (§0.4 del propio documento). `tutorial_02_mapa.png` queda desfasado en esos dos puntos (sale de la skill de diseño de
  niveles): se anota en el prompt.
- `tutorial_costura` deja de esperar «Continuará…» al final del camino de entrada; eso pasa a `t2_recorrido`.
  `prueba_tramos.prueba_derrumbe_abierto` cambia en lo de `FIN_A`/`FIN_B`.
- El bosque del margen del tramo 1 que caiga en el mapa nuevo lo filtra el mecanismo existente; `prueba_tramo_1_intacto`
  sigue valiendo.
- D3 se ve desde el pasaje (z ≈ 34–46) con la cámara de juego: la «promesa» de ⑩ se mantiene.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/scripts/escenario/mapa_ruinas.gd` | Todos los datos del santuario; `transitable()`, `altura()`, zonas, suelos, foso, `MAPA` = Rect2(0, 0, 127, 67) |
| `juego/scripts/escenario/tramo_ruinas.gd` | Muros, primitivas, peldaños, marcadores, checkpoints, ganchos del bosque; si pasa de ~400 líneas, el decorado a `decorado_ruinas.gd` |
| `juego/scripts/escenario/tramo.gd` | Ganchos `hay_suelo()`, `suelo_seguro()` |
| `juego/scripts/escenario/constructor_terreno.gd` | Hueco sin suelo ni límite; límites en `Capas.LIMITES`; (si hace falta) cálculo separado de la creación de nodos |
| `juego/scripts/escenario/{constructor_bosque,esparcido,nivel_por_tramos,nivel_tutorial}.gd` | `suelo_seguro()`; construcción diferida |
| `juego/scripts/personajes/jugador.gd` | `punto_seguro` consulta al nivel (junto a `_t_suelo > 0.25`) |
| `juego/scripts/nucleo/capas.gd`, `juego/project.godot`, `juego/escenas/*.tscn` de personajes | `Capas.LIMITES` y máscaras |
| `juego/pruebas/unitarias/prueba_mapa_ruinas.gd` (nueva), `prueba_tramos.gd` | Ver Pruebas |
| `juego/pruebas/guiones/t2_recorrido.gd`, `t2_limites.gd` (nuevos), `tutorial_costura.gd` | Ver Pruebas |
| `docs/niveles/tutorial_02_prompt.md`, `tutorial_02_nivel.json` | Rampa y muro |

## Conocimiento

- **Leer para implementar:** `mecanicas/mundo_continuo.md`, `mecanicas/tutorial.md`,
  `mecanicas/vida_muerte_reaparicion.md`, `estructura/escenario_tramos.md`, `estructura/escenario_niveles.md`,
  `estructura/nucleo.md`, `estructura/pruebas.md`; `docs/arquitectura.md` §7.
- **Actualizar o crear al terminar:** `mundo_continuo` (tabla de números, «Continuará…» en ⑳, construcción en segundo
  plano si se hace), `tutorial` (⑮ y el santuario), `escenario_tramos` (archivos, ganchos, foso), `nucleo` (capa
  `LIMITES`), `pruebas` (unitaria y guiones nuevos), `vida_muerte_reaparicion` (CP3–CP5, suelo seguro); índices con las
  palabras santuario, foso, rampa, ladera.
- **Corregido durante el refinado:** nada.

## Arte y sonido

Sin modelos ni sonidos nuevos: primitivas con `liso.gdshader` y el suelo y bosque del tramo 1.

## Plan de implementación

1. Importar el proyecto en el worktree, batería en verde y medir arranque y fps.
2. `MapaRuinas` completo y `prueba_mapa_ruinas` (datos puros, sin motor).
3. `Capas.LIMITES` y máscaras; `tutorial_limites` en verde.
4. Terreno: alturas, ladera y hueco del foso; `suelo_seguro`.
5. Muros, primitivas, peldaños, bosque con sus pasillos libres.
6. Marcadores, checkpoints, zonas y «Continuará…» en ⑳; adaptar `tutorial_costura` y `prueba_tramos`.
7. Guiones `t2_recorrido` y `t2_limites`; fotos por beat en `arte/previews/tutorial_02/greybox/`.
8. Medir arranque y fps; optimizar y, si hace falta, construcción en segundo plano.
9. Actualizar el diseño (prompt y JSON) y el conocimiento.

## Criterios de aceptación

- [x] **CA1** — Del campamento a ⑳ se anda sin carga, fundido ni atasco, se visitan D1, D2 y D3 y sale «Continuará…»
  con esperanza y oro. · guion `t2_recorrido` (anota el tiempo, no falla por él)
  **Evidencia:** `t2_recorrido` 7/7: 174 s andando con los tres desvíos; guarda CP3–CP5, «Continuará…» y demo con esperanza y oro.
- [x] **CA2** — Suelos a su altura, sin escalones entre celdas pisables y ninguna pendiente > 16,5°; los 20 beats y los
  3 checkpoints, en lo pisable (salvo ⑱, en la galería de los magos). · `prueba_mapa_ruinas`
  **Evidencia:** `prueba_mapa_ruinas` en verde. Con la rampa en zigzag, no la del JSON antiguo.
- [x] **CA3** — Ningún suelo ni muro alto queda entre la cámara y un punto pisable (lo de `liso` que se desvanece no
  cuenta). · `prueba_mapa_ruinas` (marcha en la diagonal de la cámara) y fotos
  **Evidencia:** `prueba_mapa_ruinas · nada_tapa` en verde y revisión de las fotos.
- [x] **CA4** — No se sale de lo pisable andando, corriendo, saltando ni rodando, ni se cruza a la galería de los
  magos. · guion `t2_limites`
  **Evidencia:** `t2_limites`: 27 bordes; falla al quitar `LIMITES` de la máscara.
- [x] **CA5** — Caer al foso devuelve a la plataforma, a ≥ 1 m del borde, sin bucle y sin perder vida. · `t2_limites`
  **Evidencia:** `t2_limites`: andando, saltando y rodando; falla con `suelo_seguro` siempre cierto.
- [x] **CA6** — Una flecha lanzada desde A1–A3 alcanza puntos de toda la escalinata (≥ 90 % de una rejilla de blancos)
  y la del presagio llega al poste. · `t2_limites` (lanzando `Flecha` de verdad)
  **Evidencia:** `t2_limites`: A1–A3 al 100 % y la flecha del presagio. Arqueros al canto de la galería (x 80,6).
- [x] **CA7** — `zona_en()`, `suelo_en()` y los órdenes 4, 5 y 6 son los de la tabla. · `prueba_mapa_ruinas`
  **Evidencia:** `prueba_mapa_ruinas · zonas_y_suelos`.
- [x] **CA8** — Ningún tronco ni límite dentro de lo pisable. · `t2_limites`
  **Evidencia:** `t2_limites`.
- [x] **CA9** — Arranque ≤ antes + 1 s; ≥ 60 fps en plaza, escalinata y foso. · `tutorial_rendimiento` ampliado
  **Sin cumplir del todo:** +1,03 / +0,98 / +1,02 s frente a `HEAD` en medidas alternadas (5,56 → 6,57 s). Los fps sí: 170–180 en los seis sitios. Álvaro lo acepta así (2026-12-14): sin carga en segundo plano.
- [ ] **CA10** — Una foto por beat desde la cámara de juego, sin vacío fuera del foso. · `t2_recorrido --capturas`; las
  revisa Álvaro
  fotos en `arte/previews/tutorial_02/greybox/` (`hoja_1.png`, `hoja_2.png`); ⑱ se hace colocando al caballero. Pendiente de la revisión de Álvaro.
- [ ] **CA11** — Álvaro lo recorre: 3–4 min explorando, nada le tapa, no se atasca. · Álvaro jugando

## Pruebas

- `prueba_mapa_ruinas` (nueva): CA2, CA3, CA7; además, el muro de contención sigue la escalinata + 0,6. Romper: poner la
  rampa del JSON antiguo (debe fallar CA3) y quitar el rellano del codo (CA2).
- `t2_recorrido` (nuevo): CA1, CA10. Romper: un pilar en mitad del pasaje.
- `t2_limites` (nuevo): CA4, CA5, CA6, CA8. Romper: quitar `LIMITES` de la máscara del caballero, `suelo_seguro`
  siempre cierto y el muro enrasado a 8,5.
- Siguen en verde `tutorial_*`, `memorial` y toda la batería (`pruebas.bat`).

## Riesgos

- El terreno es un campo de alturas: los cortados salen como paredes estiradas de 0,5 m. Si se ven mal, tapar con cajas.
- La construcción en segundo plano añade complejidad y condiciones de carrera en las pruebas; solo si la medida lo pide.
- Cambiar la capa de los límites afecta al tramo 1: lo cubre `tutorial_limites`.
- El bosque nuevo puede bajar los fps (un `MultiMesh` por variante y tramo, sin recorte por zonas).
- Las alturas de oclusión y de flechas salen de un cálculo sobre el JSON, no del juego: CA3 y CA6 lo confirman.

## Preguntas abiertas

- (Ninguna.)

## Historial

- 2026-12-14 — creada.
- 2026-12-14 — aprobada por Álvaro; en curso.
- 2026-12-14 — implementada; batería completa en verde. Desviaciones en `PROGRESO.md`; CA9 en el límite, CA10 y CA11 por
  validar.
- 2026-12-14 — a petición de Álvaro, el foso pasa de 5 a 3,35 m de hueco (la galería de los magos se acerca).
- 2026-12-14 — a petición de Álvaro, ampliación: en la sala del foso la cámara se fija en «lejos» (con enganche para
  mantenerlo mientras queden magos).
- 2026-12-14 — a petición de Álvaro, los magos pasan a 1 m del filo (solo diseño y marcador ⑱).
