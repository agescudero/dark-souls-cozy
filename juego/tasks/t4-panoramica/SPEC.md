# El mirador y la panorámica de Lordania (cierre del tutorial)

- **Tarea:** `t4-panoramica`
- **Estado:** implementada
- **Creada:** 2026-12-21 · **Última revisión:** 2026-12-21

## Petición original

> El mirador y la panorámica de Lordania, el cierre del tutorial. Lee docs/niveles/tutorial_04_prompt.md, beats ⑩ y ⑪,
> §5.6 y §7; mira docs/niveles/tutorial_04_panoramica.png y docs/niveles/tutorial_04_mapa.png. Los lugares, sus rumbos y
> sus luces están en docs/niveles/tutorial_04_panoramica.json. Fichas: camara_y_fijado (Cine, CamaraIso), acabado_visual.
>
> Alcance:
> - Panoramica (hija de Tramo4): Camera3D en perspectiva, guion de la primera vez (tabla de §5.6), corte suave desde la
>   cámara del juego y vuelta, «Contemplar» en (32, 3,3) que lo repite desde 1,8 s (t4_contemplar).
>   EstadoJuego.panoramica_vista.
> - Capas: C1 real (copas del bosque bajando la ladera, MultiMesh, visible solo en el plano) y cuatro telones cilíndricos
>   (195°, de −120° a +75°, a 600, 1.500, 3.000 y 5.000 m). Mientras no exista el arte de arte-panoramica-lordania, pon
>   telones provisionales con siluetas planas que sigan el esquema (cada lugar en su rumbo), para ajustar la cámara.
> - Luces del poblado como sprites que titilan y el Aullido animado. Disco de luna en el cielo si la del tutorial cae
>   fuera del barrido.
> - Todo con visible = false fuera del plano; ≥ 60 fps durante el plano.
> - El «Continuará…» de la bajada solo salta con la panorámica vista.
>
> Hecha cuando: al cruzar la puerta el caballero se asoma, la cámara recorre Lordania de la bahía a la Catedral y baja al
> poblado, y vuelvo a tener el control; puedo repetirla; luego bajo y sale «Continuará…». Guion t4_panoramica con una foto
> en cada encuadre (A, B y C).

Referencias en `recursos/`: `tutorial_04_panoramica.png` (esquema de composición: léelo, es la guía de los rumbos),
`tutorial_04_panoramica.json` (los 16 lugares con rumbo, capa y luces; **es la fuente de los datos**) y
`tutorial_04_mapa.png` (el tramo 4).

## Resumen

Al cruzar la puerta ya abierta de la sala del sello, el caballero anda hasta la balaustrada y arranca un plano de cine
dentro del mismo escenario: una `Camera3D` en **perspectiva** barre Lordania de noche, de la bahía (−80°) a la Catedral
(+40°…+59°), vuelve y baja a las luces del poblado, y devuelve el control. Un interactuable «Contemplar» la repite. La
vista se compone con el bosque real que baja la ladera (C1) y cuatro telones cilíndricos **provisionales** de siluetas
planas, en el formato que esperará el arte definitivo (`arte-panoramica-lordania`). El «Continuará…» de la bajada solo
salta con la panorámica vista.

## Experiencia de juego buscada

Es la recompensa del tutorial: pasas de pasillos y salas cerradas a un acantilado abierto, de noche, y se te enseña todo
lo que viene. Debe sentirse **quieto y solemne**: sin música nueva ni texto, solo viento, la cámara que se abre y el
mundo entero. Primero el mar y el pueblo pesquero a la izquierda, luego el barrido hacia Galen Lorian (violeta
enfermizo), la Catedral con su Aullido y la luna, y por fin el calor de las luces del poblado, adonde vas a bajar. Cuando
vuelve el control, la balaustrada está justo delante y «Contemplar» te deja repetirlo. «Blanco puro, ninguno»: las luces
son cálidas, frías o violetas.

## Alcance

- **Incluye:**
  - `Panoramica` (hija de `TramoSello`): el trigger, el guion de cámara, el corte a perspectiva y de vuelta, las barras de
    cine, el interactuable «Contemplar» y `EstadoJuego.panoramica_vista`.
  - La clase pura `GuionPanoramica` (tiempo → posición, rumbo y cabeceo de la cámara) y los datos `MapaPanoramica`
    (lugares, capas, luces), con unitaria.
  - C1 (MultiMesh de copas) y cuatro telones provisionales **de malla** (polígonos planos, sin texturas).
  - Luces del poblado y de otros lugares (MultiMesh con titileo en el sombreador), el Aullido animado y el disco de luna.
  - `FinProvisional.permitido` ligado a «panorámica vista».
  - Mover `AVANCE_MIRADOR` a (32, 10,4) y adaptar los guiones que cruzan el tramo.
- **No incluye:**
  - El arte definitivo de los telones (`arte-panoramica-lordania`, tarea aparte): aquí solo se deja el **contrato** (ver
    «Arte y sonido») y el cargador que prefiere la textura si existe.
  - Sonido nuevo (viento y luciérnagas son de `t4-atmosfera`) ni el resplandor cálido sobre la balaustrada (§6, también
    suyo).
  - La puerta y su sello (`t4-sala-sello`, en paralelo): aquí la puerta se abre con `abrir_ya()` / F9 / el atajo.
  - Cambiar la luz direccional del tutorial (viene del noroeste; el disco de luna va a +26°, y no se mueve la luz, como
    manda §5.6).
  - La bajada al poblado real (otro diseño): el `FinProvisional` sigue siendo temporal.

## Diseño

### Guion (los tiempos, `@export`)

`t = 0` es el momento en que el caballero cruza la línea del trigger. Cambios respecto a la tabla de §5.6, decididos con
Álvaro: **cabeceo +4° en A y B** (el texto decía −4°, pero así lo dibuja el esquema y así caben la luna y la Catedral).

| t (s) | Qué pasa |
|---|---|
| 0,0 | Trigger: `tomar_control()`, `Cine.barras(true)`, `interfaz.menu_bloqueado = true`, `EstadoJuego.panoramica_vista = true`. El caballero anda (`GuionJugador.caminar_a`) hasta (32, z 3,6) y se gira al norte |
| 1,8 | Hora de «asomado». Si aún no ha llegado espera hasta 3,0 s (tope) y sigue. La cámara del juego sube y se abre en 0,6 s (`ajustar_zoom` y alejarse a `ZOOM_LEJOS`); corte suave de 0,3 s a la cámara de vista |
| 2,4 | Encuadre **A**: la bahía, rumbo −80°, cabeceo +4° |
| 2,4–9,6 | Barrido de −80° a +40° con suavizado (`smootherstep`), y desplazamiento lateral de 2 m (de −1 a +1 m en X) para dar paralaje |
| 9,6–11,6 | Rumbo de vuelta a −5° y cabeceo de +4° a −14°: el poblado |
| 11,6–14,0 | Encuadre **C**: quieta sobre las luces del poblado |
| 14,0 | Corte a la cámara del juego (0,3 s), fuera barras, `devolver_control()`, `menu_bloqueado = false` |

- **El encuadre B** es el del final del barrido (t = 9,6): rumbo +40°, cabeceo +4°, Catedral y luna.
- **Cámara de vista:** `Camera3D` con `projection = perspective`, `fov = 43°` vertical (≈ 70° horizontal en 16:9), `near`
  0,1 y `far` 6.000 m. Posición: la del caballero + 1,6 m de alto y 2 m **detrás** (hacia el sur, +Z local) + el
  desplazamiento lateral. `look` por rumbo (0° = norte = −Z, positivo hacia el este) y cabeceo (positivo = arriba).
- **Corte suave = fundido a negro de 0,3 s** (0,15 a negro, cambio de cámara, 0,15 a claro), con `Interfaz.fundido()`.
  La ortográfica y la perspectiva no se mezclan en Godot. La vuelta, igual. Decisión de Claude.
- **«Contemplar»** (`Interactuable` en (32, z 3,3), aviso `t4_contemplar` = «{interactuar} Contemplar», radio 1,75 m por
  defecto): repite el guion **desde t = 1,8 s** (sin el paseo; el caballero ya está asomado y solo se gira al norte).
  Dura 12,2 s. No cambia `panoramica_vista`.
- **Saltar** (decidido por Álvaro): la **primera vez no se puede cortar** (14 s enteros). Al repetirla con «Contemplar»,
  una pulsación de `saltar`, `rodar` o `atacar` la corta: corte a la cámara del juego y control de vuelta. Se ignora en
  los primeros 0,5 s de la repetición (que no cuente la pulsación con que se interactuó).
- **Con la cámara de vista activa:** `Camera3D.current` en ella; la de `CamaraIso` queda desactivada (`current = false`)
  sin dejar de seguir; al volver se reactiva con `saltar_a_objetivo()` para que no «viaje».
- **Fuera del plano, todo `visible = false`:** cámara de vista, C1, los cuatro telones, las luces, el Aullido y el disco
  de luna. **Mientras dura, los demás tramos del nivel pasan a `visible = false`** (para que la perspectiva no enseñe las
  ruinas ni la cámara de la llama) y vuelven al acabar. Si en las fotos A/B/C se sigue viendo algo ajeno, se oculta
  también (decisión de implementación, anotarla en la ficha).

### Capas

Cilindro con eje vertical en la posición de la cámara de vista **al asomarse** (el punto de asomo, sin el paralaje: así el
paralaje lo da el desplazamiento de la cámara y los telones lejanos casi no se mueven).

| Capa | Qué es | Distancia | Contenido provisional (siluetas planas) |
|---|---|---|---|
| C0 | Geometría real del mirador | 2–10 m | Ya existe (balaustrada, rocas, caballero) |
| C1 | **Real**: copas del Bosque Profundo bajando la ladera | 20–150 m | `MultiMesh` de ~1.200 copas (conos bajos), unshaded oscuro |
| C2 | Telón | 600 m | Valle y cueva (−74°), poblado (−5°), cruce (−3°) |
| C3 | Telón | 1.500 m | Fiordo, Atalaya, pueblo pesquero, cementerio, meseta, Catedral, puertas de piedra |
| C4 | Telón | 3.000 m | Cordillera con collado, montaña oculta, camino real cortado, pico rojo |
| C5 | Telón | 5.000 m | Galen Lorian y el castillo sobre su risco, cordilleras lejanas |
| — | Cielo | — | Color de fondo del tutorial, estrellas (puntos), disco de luna |

- **Qué lugar va en qué capa y a qué rumbo:** el JSON de `recursos/` (campos `rumbo` y `capa`; atención, el JSON dice
  C2…C5 y el esquema coincide). Los lugares se **transcriben a constantes de `MapaPanoramica`** (como se hizo con
  `MapaSello` desde `tutorial_04_nivel.json`); Godot no lee `docs/` en ejecución.
- **Telón:** sector de cilindro de **195° (de −120° a +75°)**, radio la distancia de la capa, **vertical de −25° a +30°**
  (55°; con 4096 × 1024 px son ≈ 21 px/° en horizontal y ≈ 18,6 px/° en vertical, casi cuadrados). `visible = false`
  fuera del plano; material unshaded, sin escritura de profundidad, con `render_priority` de atrás adelante (C5 primero).
- **Silueta provisional:** cada lugar es un polígono relleno en coordenadas (rumbo°, elevación°) proyectado al cilindro de
  su capa, con el color de la capa (más lejos = más azul y más claro, para separar la niebla). Una franja de horizonte
  ondulada por capa (determinista, sin azar) hace de cordillera. Sin textura: **no cuesta arranque**.
- **Cargador con contrato:** si existe `res://arte/panoramica/telon_c<N>.png` (RGBA), el telón usa esa textura en vez de la
  malla de siluetas. La tarea de arte solo tiene que dejar esos archivos (ver «Arte y sonido»). Sin esos PNG, malla.
- **C1:** polar alrededor del punto de asomo: distancia 20–150 m, rumbo −120°…+75° (más densas cerca), altura
  `y_asomo − pendiente·(d − 8)` con `pendiente_ladera = 0,32` (≈ 18°, ajustable) más ruido determinista de ±1,5 m; copas
  de 3–6 m. No se coloca nada en el dibujo de los tramos (`MapaSello.MAPA` + margen) ni dentro de 20 m. Un solo
  `MultiMeshInstance3D` (una llamada de dibujo), `Recursos.obtener()` para malla y material.

### Luces, Aullido y luna

- **Luces:** ~40 en el poblado (−5°, C2), 3 en el cruce, algunas en el pueblo pesquero, una ventana violeta-rosa en la
  Atalaya, una luz fría en lo alto del castillo, pocas violeta enfermizo en Galen Lorian, ventanas frías en la Catedral
  (cuántas y dónde, en el JSON). Un `MultiMesh` de quads con *billboard* y sombreador `unshaded` aditivo: el titileo va en
  el sombreador (`sin(TIME·f + fase)` con fase y frecuencia por instancia en `INSTANCE_CUSTOM`). Colores: cálido
  `#FFB45A`, frío `#9FC4FF`, violeta `#9A6BFF`. **Nada blanco puro.**
- **Aullido:** un quad grande sobre la Catedral (+59°, C3) con sombreador de ruido desplazado (`NoiseTexture2D` pequeña,
  128²) azul pálido `#9FB4D8` y alfa baja; deriva lenta. Sin partículas.
- **Luna:** la del tutorial es solo un foco direccional, así que **no hay disco en el cielo**: se pinta uno de **+26° de
  rumbo y 27° de altura**, 2,4° de diámetro, azul pálido `#C8D8F0` (no blanco) con un halo suave, en el telón del cielo.
  Sin tocar la luz del juego.

### Estado, trigger y bajada

- **`EstadoJuego.panoramica_vista`** (bool, a `false` en `reiniciar_partida()`): se pone a `true` **al empezar** el plano.
  Si se recarga o se reaparece, no se repite sola. «Contemplar» sí.
- **Trigger:** segmento z = 9,5 de x = 29 a x = 35 (locales del tramo 4), una sola vez; solo con el caballero con control
  y `not panoramica_vista`. Se comprueba cada `_physics_process` como `FinProvisional` (distancia al segmento ≤ 0,5 m).
- **`FinProvisional.permitido`** = `func() -> bool: return EstadoJuego.panoramica_vista`. La `puerta` abierta sigue
  siendo condición (ya está).
- **`NivelTutorial.AVANCES[&"mirador"]`**: `MapaSello.AVANCE_MIRADOR` pasa de (32, 8) a **(32, 10,4)**, justo tras la
  puerta, para que el atajo llegue al trigger. La ficha `mundo_continuo` y los guiones se actualizan.
- **`TramoSello.apagar()`** también desactiva la panorámica (`Panoramica.process_mode = DISABLED`), como ya hace con
  `fin`: los guiones que cruzan el tramo probando otra cosa no la disparan.

### Casos límite

- **Pausa (Esc) durante el plano:** se congela (todo con `create_tween()` del nodo, no `get_tree().create_timer()`; esperas
  con `await esperar(s)`, patrón de `cristal_pila.gd:266`). El menú de equipo está bloqueado (`menu_bloqueado`).
- **Muerte:** no hay peligro en el tramo 4. Si aun así ocurre (depuración) durante el plano, el plano se cancela y se
  restauran cámara, barras, visibilidades y control.
- **Reiniciar partida / cambiar de escena en pleno plano:** el nodo muere con la escena; la restauración va en
  `_exit_tree()` (visibilidades, `Cine.barras(false)`, escala de tiempo intacta: no se toca).
- **Entrar al trigger rodando o con la espada fuera:** se quita el control igual; las armas no cambian.
- **Armas guardadas:** no se tocan (el mirador no es zona poblada).
- **Teclado y mando:** igual. «Saltar la repetición» con las tres acciones; con teclado: Espacio, Shift, J.
- **Repetir mientras ya corre:** el interactuable se desactiva (`activo = false`) durante el plano y se reactiva al acabar.
- **Resolución y barras:** el campo de visión vertical es el de la pantalla; las barras de cine lo recortan visualmente.
  Se comprueba en las fotos.
- **Rendimiento:** ≥ 60 fps durante el plano (MultiMesh + 4 mallas + 2 `MultiMesh` de luces/aullido; sin sombras propias).
  Se mide en `tutorial_rendimiento` (manual). El arranque no debe subir (todo es perezoso: se construye al primer plano
  o al `_ready` con `visible = false` y sin texturas); se mide antes y después: si sube más de 1 s, preguntar a Álvaro.

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Vertical de la cámara de vista | 43° | sí | `Panoramica.fov` |
| Altura y retroceso de la cámara de vista | 1,6 m / 2,0 m | sí | `Panoramica.altura_ojos`, `retroceso` |
| Paseo / asomado / abre y corte | 1,8 s (tope 3,0) / 0,6 s / 0,3 s | sí | `Panoramica.t_asomado`, `t_abre`, `t_corte` |
| Barrido | −80° → +40° en 7,2 s (de 2,4 a 9,6 s) | sí | `Panoramica.rumbo_a/b`, `t_barrido` |
| Cabeceo A/B → C | +4° → −14° | sí | `Panoramica.cabeceo_ab`, `cabeceo_c` |
| Vuelta al poblado / quieta / fin | 9,6–11,6 s a rumbo −5° / hasta 14,0 s | sí | `Panoramica.rumbo_c`, `t_fin` |
| Desplazamiento lateral | 2 m (−1 → +1) | sí | `Panoramica.paralaje` |
| Telones: arco / distancias / vertical | 195° (−120…+75°) / 600, 1.500, 3.000, 5.000 m / −25…+30° | sí (las distancias) | `MapaPanoramica.ARCO`, `CAPAS` |
| C1: copas / distancia / pendiente | 1.200 / 20–150 m / 0,32 | sí | `Panoramica.copas`, `pendiente_ladera` |
| Luna: rumbo / altura / diámetro | +26° / 27° / 2,4° | sí | `MapaPanoramica.LUNA` |
| Cortar la repetición: ignora al principio | 0,5 s | sí | `Panoramica.t_ignorar_corte` |

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Cabeceo de A y B | +4° (esquema) | −4° del texto: la luna (+27°) nunca entra | Álvaro |
| Saltar la panorámica | Solo al repetirla con «Contemplar» | Nunca / también la 1.ª vez: la 1.ª es la recompensa | Álvaro |
| Pruebas | Unitaria + ampliar `t4_recorrido` + fps en `tutorial_rendimiento`; sin guion nuevo | Guion `t4_panoramica`: la batería no debe crecer | Álvaro |
| Atajo «mirador» | A (32, 10,4), para que dispare el trigger | Dejarlo en (32, 8) y marcar vista: el atajo no probaría la panorámica | Álvaro |
| Telones provisionales | Mallas de polígonos planos, sin textura | Texturas generadas en GDScript: 16 Mpx al arrancar rompe el límite de 1 s | Claude |
| Contrato con el arte | `res://arte/panoramica/telon_c<N>.png` RGBA, 195°, −25…+30°; el cargador la prefiere | Cambiar código al llegar el arte | Claude |
| Corte suave | Fundido a negro de 0,3 s | Mezcla de cámaras: ortográfica y perspectiva no se mezclan | Claude |
| Resto del mundo durante el plano | Los demás tramos a `visible = false` | Dejarlos: la perspectiva enseñaría las ruinas | Claude |
| Luces y Aullido | `MultiMesh` aditivo con titileo en el sombreador y quad con ruido desplazado | Nodos `Sprite3D` sueltos y partículas: más coste | Claude |
| Luna | Disco pintado en el cielo, la luz no se toca | Mover la luz direccional: cambiaría todo el tutorial | Claude (§5.6) |
| Asomado | Espera a que llegue (tope 3,0 s) en vez de 1,8 s fijos | Tiempo fijo: si no llega, la cámara sube con él a medio andar | Claude |

## Impacto en lo existente

- **`FinProvisional`:** ya tiene `permitido`; solo se usa. Su ficha dice «sin uso hoy»: se corrige.
- **`AVANCE_MIRADOR`** cambia: lo usan `NivelTutorial.AVANCES`, `t4_recorrido`, `tutorial_avance` y la ficha `mundo_continuo`.
- **`t4_recorrido`:** en `DESDE_LA_PUERTA` cruza la línea z = 9,5 y ahora salta la panorámica: tiene que esperarla
  (esperar a `Panoramica.en_curso == false`, con tope), comprobar el estado y seguir hasta el «Continuará…». `t4_limites`
  y los guiones que cruzan el tramo usan `TramoSello.apagar()`, que ya silencia `fin` y ahora también la panorámica.
- **`CamaraIso`:** hace falta `ajustar_zoom`/`forzar_lejos` y volver con `saltar_a_objetivo()`; si no basta, se añade un
  método pequeño (`activar(si)` que gestiona `current`). Ficha `camara_y_fijado` lo recoge.
- **Conflicto de fusión con `t4-sala-sello`** (en paralelo): toca `TramoSello`, `EstadoJuego`, `textos.csv`, `fin_provisional` y
  `tutorial_04`. Mis cambios son **aditivos** (líneas nuevas, un nodo hijo, un campo) para que `/game-commit` los concilie
  sin tocar lo suyo.
- **Mundo continuo:** no hay carga, pantalla ni `change_scene`. La panorámica es un plano dentro del mismo escenario.
- **Arte (reglas y presupuesto):** no hay modelos nuevos; el presupuesto de triángulos es solo de personajes.
- **Memoria:** malla, materiales y formas con `Recursos.obtener()`; nada en `static var`; todo se libera con el nodo.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/scripts/escenario/panoramica.gd` (nuevo) | `Panoramica` (Node3D): construcción de capas, trigger, guion, restauración |
| `juego/scripts/escenario/guion_panoramica.gd` (nuevo) | Clase pura `GuionPanoramica`: `pose(t) -> Dictionary` (posición, rumbo, cabeceo) y fases |
| `juego/scripts/escenario/mapa_panoramica.gd` (nuevo) | Datos puros: lugares, rumbos, capas, luces, luna |
| `juego/scripts/escenario/telon_panoramica.gd` (nuevo) | `TelonPanoramica`: malla de siluetas o textura, sector de cilindro |
| `juego/arte/shaders/luces_lejanas.gdshader`, `aullido.gdshader` (nuevos) | Titileo aditivo y ruido desplazado |
| `juego/scripts/escenario/tramo_sello.gd` | `_ready()`: crear la `Panoramica`, conectar `fin.permitido`; `apagar()` |
| `juego/scripts/escenario/mapa_sello.gd` | `AVANCE_MIRADOR` = (32, 10,4); sitio de «Contemplar» (32, 3,3) |
| `juego/scripts/escenario/camara_iso.gd` | solo si hace falta un método para ceder la cámara |
| `juego/scripts/nucleo/estado_juego.gd` | `panoramica_vista` y su reinicio en `reiniciar_partida()` |
| `juego/datos/textos.csv` | `t4_contemplar` = «{interactuar} Contemplar» |
| `juego/pruebas/unitarias/prueba_guion_panoramica.gd` (nuevo) | Fases y poses del guion; datos de `MapaPanoramica` |
| `juego/pruebas/guiones/t4_recorrido.gd` | Espera y comprueba la panorámica; fotos A/B/C con `--capturas` |
| `juego/pruebas/guiones/tutorial_rendimiento.gd` | Un tramo que mide fps durante el plano |
| `juego/pruebas/cobertura.txt` | Filas de los archivos nuevos |

## Conocimiento

- **Leer para implementar:** `mecanicas/camara_y_fijado.md` (CamaraIso, Cine, cinemáticas), `mecanicas/acabado_visual.md`
  (luz de noche, color: nada de blanco puro), `mecanicas/mundo_continuo.md` (tramo 4 y la bajada),
  `estructura/escenario_tramos.md` («El tramo 4», `FinProvisional`), `estructura/interfaz.md` (`Cine`, `Interfaz.fundido`),
  `estructura/nucleo.md` (`EstadoJuego`), `estructura/pruebas.md`.
- **Actualizar o crear al terminar:**
  - `estructura/escenario_tramos.md`: `Panoramica`, `GuionPanoramica`, `MapaPanoramica`, `TelonPanoramica`; corregir
    «`permitido` sin uso hoy» y `AVANCE_MIRADOR`.
  - `mecanicas/camara_y_fijado.md`: el plano de la vista (cámara en perspectiva, corte a negro, «Contemplar»).
  - `mecanicas/mundo_continuo.md`: el mirador y la panorámica; el «Continuará…» ya exige verla.
  - `mecanicas/acabado_visual.md`: telones, luces lejanas, Aullido y luna.
  - Índices de mecánicas y de estructura (palabras clave: panorámica, telón, mirador, Contemplar, Aullido).
  - `juego/pruebas/cobertura.txt`.
  - `docs/niveles/tutorial_04_prompt.md` §5.6: cabeceo +4° y el contrato de los telones.
- **Corregido durante el refinado:** nada (no he tocado fichas; las dos erratas de arriba las corrige la implementación).

## Arte y sonido

- **Arte definitivo:** tarea `arte-panoramica-lordania`. **Nota (2026-12-21, `arreglo-panoramica`): el contrato final es `c2.png … c5.png`, −15°…+30,24° con filas lineales en tan, y las luces y el Aullido salen del arte; lo de abajo es el contrato original y ya no rige.** **Contrato para que sus telones se enchufen sin tocar código:**
  - `juego/arte/panoramica/telon_c2.png` … `telon_c5.png` y `telon_cielo.png`;
  - RGBA, ≈ 4096 × 1024, proyección **cilíndrica** de 195° (−120° a +75°, rumbo 0 = norte, positivo al este) y de **−25° a
    +30°** de elevación;
  - sin blanco puro en ninguna luz;
  - las luces del poblado van **aparte**, como datos (el JSON): no se pintan en el telón.
- **Sonido:** no aplica (es de `t4-atmosfera`).
- Referencias: `recursos/tutorial_04_panoramica.png` y `.json`.

## Plan de implementación

1. `MapaPanoramica` (datos transcritos del JSON) y `GuionPanoramica` con su unitaria: que el barrido, las fases y las
   poses salgan bien antes de tocar el motor.
2. `EstadoJuego.panoramica_vista`, `textos.csv` y `AVANCE_MIRADOR`.
3. `TelonPanoramica` y las cuatro capas de siluetas; C1 con el `MultiMesh`; todo `visible = false`. Cámara de vista
   sola en una escena de ensayo para ajustar el encuadre.
4. `Panoramica`: el trigger, el guion (paseo, abrir, corte a negro, barrido, vuelta, corte) y la restauración;
   «Contemplar» y el corte de la repetición. Enlazar `fin.permitido` y `TramoSello.apagar()`.
5. Luces, Aullido y luna con sus sombreadores.
6. Ampliar `t4_recorrido` (espera, estado, control devuelto, repetición, «Continuará…») con fotos A/B/C con `--capturas`, y el
   tramo de fps de `tutorial_rendimiento`. Validar rompiendo a propósito.
7. `pruebas.bat cambios`; mirar las fotos con Álvaro y ajustar valores.
8. Actualizar el conocimiento (fichas, índices, `cobertura.txt`, `docs/niveles/tutorial_04_prompt.md` §5.6).

## Criterios de aceptación

- [ ] **CA1** — Cruzar z = 9,5 con la puerta abierta quita el control, pone barras y el caballero anda hasta (32, 3,6) y se
  asoma · *Cómo se comprueba:* `t4_recorrido`.
- [ ] **CA2** — El plano dura 14,0 s (±0,1) y termina con el control devuelto, sin barras, con la cámara del juego activa
  y el menú desbloqueado · *Cómo se comprueba:* `t4_recorrido`.
- [ ] **CA3** — `GuionPanoramica.pose(t)`: rumbo −80° en 2,4 s, +40° en 9,6 s, −5° en 11,6 s; cabeceo +11° en A y B (era +4°; ver PROGRESO), −14°
  desde 11,6 s; desplazamiento lateral de 2 m; monótono y suave · *Cómo se comprueba:* unitaria `prueba_guion_panoramica`.
- [ ] **CA4** — Una foto en cada encuadre: A (t = 2,4 s, bahía y pueblo pesquero), B (t = 9,6 s, Catedral con Aullido y luna) y
  C (t = 13,0 s, luces del poblado) · *Cómo se comprueba:* `t4_recorrido --capturas` (`arte/previews/tutorial_04/panoramica/`)
  y Álvaro las mira.
- [ ] **CA5** — Cada lugar del JSON está en su rumbo (±1°) y en su capa · *Cómo se comprueba:* unitaria sobre `MapaPanoramica`
  y las fotos.
- [ ] **CA6** — Fuera del plano, todo lo de la panorámica está `visible = false` y los demás tramos recuperan su
  visibilidad al acabar (también si se cancela) · *Cómo se comprueba:* `t4_recorrido`.
- [ ] **CA7** — `panoramica_vista` se pone al empezar, se reinicia en `reiniciar_partida()` y no se repite sola al
  recargar · *Cómo se comprueba:* `t4_recorrido` + unitaria del estado.
- [ ] **CA8** — «Contemplar» en (32, 3,3): aviso `t4_contemplar`, repite desde 1,8 s (12,2 s), no cambia el estado, y una
  pulsación (tras 0,5 s) la corta; la primera vez no se puede cortar · *Cómo se comprueba:* `t4_recorrido`.
- [ ] **CA9** — El «Continuará…» no salta sin `panoramica_vista`; con ella, tras la bajada, sí, conservando esperanza y oro ·
  *Cómo se comprueba:* `t4_recorrido`.
- [ ] **CA10** — El atajo «mirador» deja al caballero ante el trigger y la panorámica salta al avanzar · *Cómo se
  comprueba:* `tutorial_avance`.
- [ ] **CA11** — ≥ 60 fps durante el plano y el arranque no sube más de 1 s · *Cómo se comprueba:* `tutorial_rendimiento`
  (manual, `pruebas.bat extra`).
- [ ] **CA12** — Se ve bien, solemne y sin blanco puro · *Cómo se comprueba:* lo valida Álvaro jugando.
- [ ] **CA13** — Sin `ERROR` de Godot ni fuga de memoria; `prueba_salud` verde con los archivos nuevos en su ficha ·
  *Cómo se comprueba:* `pruebas.bat cambios`.

## Pruebas

- **Nueva unitaria** `prueba_guion_panoramica.gd`: fases y poses (CA3), lugares de `MapaPanoramica` (CA5).
  **Se rompe a propósito:** cambiar el tiempo del barrido y un rumbo del JSON, y ver que falla.
- **`t4_recorrido`** (ampliado, sin guion nuevo; la batería no crece): CA1, CA2, CA4, CA6–CA9. **Se rompe a propósito:**
  quitar `fin.permitido` (el «Continuará…» salta sin verla), no restaurar la visibilidad y no devolver el control.
- **`tutorial_rendimiento`** (manual): tramo con fps durante el plano (CA11).
- **`tutorial_avance`:** el atajo nuevo (CA10).
- `t4_limites` y los guiones que cruzan el tramo siguen en verde gracias a `TramoSello.apagar()`.

## Riesgos

- **Fusión con `t4-sala-sello`:** archivos compartidos; mantener los cambios aditivos y avisar en `/game-commit`.
- **La perspectiva puede enseñar lo que la ortográfica ocultaba** (ruinas, tramo 3, muros): por eso se ocultan los demás
  tramos y se revisa en las fotos.
- **Niebla volumétrica y glow** del tutorial pueden teñir los telones o manchar las luces: si pasa, los telones llevan
  `unshaded` y niebla propia, y se ajusta el glow solo durante el plano (anotar en la ficha).
- **Profundidad en 6.000 m:** los telones transparentes sin escritura de profundidad y orden por `render_priority`; si hay
  parpadeos, se sube `near`.
- **Presupuesto de arranque** (norma de mundo continuo): se construye todo perezoso y sin texturas.
- **Mando y teclado:** la pulsación de «cortar» no debe coincidir con la de «Contemplar» (0,5 s de guarda).

## Preguntas abiertas

- Ninguna que cambie lo que se construye. Valores por defecto aceptados: pendiente de la ladera de C1 (0,32), color y
  tamaño de la luna y del Aullido, 1.200 copas.

## Historial

- 2026-12-21 — creada. Respuestas de Álvaro: cabeceo +4° en A y B, cortar la repetición, pruebas dentro de
  `t4_recorrido`, atajo «mirador» tras la puerta.
- 2026-12-21 — aprobada por Álvaro.
- 2026-12-21 — implementada: ver PROGRESO.md (desviaciones: cabeceo A/B +11°, cámara 2,2 m / 1,6 m, paseo a 3 m/s, pendiente de C1 0,9). Pendientes de Álvaro: CA4 y CA12.
