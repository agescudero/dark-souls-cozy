# Vista arcana — mecánica

> Lo que solo existe con la túnica puesta (o lo que ella hace desaparecer). Mecánica para todo el juego; su primer uso es el
> puente y el oratorio de la cámara de la llama; el segundo, [la isla del tramo 5](vista_arcana_isla.md). **Palabras clave:** arcano, vista arcana, conjunto arcano, túnica, puente
> etéreo, oratorio, pretil, zumbido, disolución, delatable, dormidos, silueta, niebla, ruina espectral, piedra fantasma, distorsión, turquesa, violeta, suelo arcano, negar el cambio de atuendo.

## Qué hace (para el jugador)
- Tras vencer al mago negro (fotograma 84 de la derrota) suena junto al pretil este de la cámara un **zumbido** etéreo (coral
  aireado, otro timbre que el del cristal). Es la única pista: mirando no hay nada.
- Con la **túnica** puesta, el pretil de (28,5, 16,75)–(28,5, 19,25) se esfuma y el **puente** (de (28, 18) a (33,5, 18)) y el
  **oratorio** (octógono de 7 × 7 m, a +10) se forman como niebla en 0,6 s, del muro hacia fuera. Son una
  **ruina espectral** translúcida, turquesa con remolinos violetas que fluyen despacio: losas irregulares con las juntas como vetas
  de luz, niebla debajo y a ras, el fondo deformado al mirar a través, bordes deshilachados, pretiles mellados y pilares rotos.
  En el oratorio:
  un altar con una **llamita** de esperanza (valor 1) y **nueve vasijas** con oro (2–4 monedas cada una). Sin túnica no hay nada
  de eso (ni las monedas sueltas ni la llamita) y el pretil vuelve a ser un muro.
- La primera vez que ocurre en la partida, **si el caballero está en la cámara del mago**, hay una cinemática corta: el caballero se para, la cámara se centra en la entrada del puente (4,5 s en total), sale «Puedes ver nuevos caminos con la visión de un mago.» y vuelve. En una partida normal la primera vez es siempre en esa sala (el bastón pide la túnica y las salidas se abren con él); desde otra zona (atajos de «Avanzar») no pasa nada y se gasta igual.
- **Sobre suelo arcano se va de mago a la fuerza:** la cruceta (y el cambio de vestimenta del menú de equipo) no cambian; chisporroteo
  turquesa y sonido `arcano_niega` (como mucho cada 0,4 s). Así nadie se cae ni queda empotrado. Es la norma de la mecánica, no un texto.
- Nunca se cae uno ni se queda empotrado: lo arcano no se esfuma bajo los pies de nadie y lo que reaparece (el pretil) no choca con
  quien está dentro hasta que salga.

- **La túnica delata a los dormidos** marcados como delatables (hoy, los tres del cuerno y los dos del zarzal, en el tramo 5): a 12 m o menos se
  ve bajo tierra la silueta de sus huesos, turquesa y con un pulso de 2 s. No se les puede golpear; se apaga al alzarse.
  Es aparte de `ConjuntoArcano`: componente `MarcaDelatora` (`Enemigo.delatable`), sombreador `silueta_arcana`.

## Reglas y números
| Regla | Valor | Dónde |
|---|---|---|
| Fundido | 0,6 s (invertible a medias) | `ConjuntoArcano.fundido` |
| Delatar dormidos: distancia / pulso / fundido | 12 m / 2 s / 0,6 s | `MarcaDelatora.ALCANCE`, `periodo` del sombreador, `FUNDIDO` |
| Colores | vetas #5FE3D0, piedra #1F6E78, violeta #6E4FC4 (≈ 1/3) | `arte/shaders/arcano.gdshader` (`color`, `color_hondo`, `color_violeta`) |
| Alfa de la piedra | 0,35–0,7 (más en vetas, reborde y costados) | ídem (`alfa_min`, `alfa_max`) |
| Losas y flujo | 0,8 m; 0,1 m/s | ídem (`tam_losa`, `flujo`) |
| Deformación del fondo | 0,006 (UV de pantalla), solo suelos | ídem (`distorsion`) |
| Jirones del borde | hasta 0,4 m por fuera; reborde claro de 0,28 m por dentro | `RuinaArcana.FUERA`, `REBORDE` |
| Colisión del conjunto | desde el progreso 0,5 del fundido | `ReglasArcano.con_colision()` |
| Qué existe | `CON_TUNICA`: activo y con túnica; `SIN_TUNICA`: salvo activo y con túnica | `ReglasArcano.existe()` |
| Suelo pisado | en planta, huella + 0,3 m; pies hasta 1,5 m sobre el suelo | `ReglasArcano.MARGEN_HUELLA`, `ALTO_PIES`, `pisa()` |
| Alguien dentro (al reaparecer) | huella + 0,3 m; entre −1 y +3 m del suelo | `ConjuntoArcano.ocupado()`, `ALTO_DENTRO` |
| Zumbido | 9 m **desde el caballero** (no la cámara, que es el oyente); entero en el 35 % del radio; bucle `zumbido_arcano` | `ConjuntoArcano.radio_zumbido`, `punto_zumbido`, `ReglasArcano.volumen_zumbido()` |
| Negación del cambio | enfriamiento 0,4 s (reloj real) | `Jugador.ENFRIA_NIEGA`, `negar_arcano()` |
| Cinemática de la primera vez | peso 1,0 hacia (31, 18); ida 0,8 s, total 3,5 s, vuelta 1,0 s; sin control 4,5 s | `ArcanoCamara.deriva_*`, `_cinematica()` |
| Dibujo de las losas | 1,5 cm sobre la colisión (el terreno se mete bajo la boca y parpadeaba) | `VistaArcana.ALZADO_LOSA` |
| Oro de las vasijas | 3,2,4,2,3,4,2,3,2 (25) | `MapaCamara.ARCANO_ORO` |
| Pared invisible | 3 m, capa `LIMITES`, borde del oratorio y lados del puente | `MapaCamara.ARCANO_ALTO_LIMITE` |
| Árboles | ninguno a menos de 2 m de la huella; la huella cuenta como pisable a +10 en `tapa_lo_pisable()` | `MapaCamara.ARCANO_MARGEN_ARBOL` |

## Cómo está hecho
- **`ConjuntoArcano`** (Node3D, grupo `&"arcanos"`): lo suyo cuelga de `contenido`. Existir = `contenido` visible y con su proceso
  `anuncia_primera_vez` = falso: ese conjunto no marca `vista_arcana_vista` (uno activo desde el principio anularía la
  deriva de cámara del mago). El volumen del zumbido lo pone él (`_oir()`), sin `max_distance`.
  activo (apagarlo saca a sus cuerpos del espacio físico y para sus procesos sin tocar el estado de juego: una vasija rota sigue rota).
  Modo `CON_TUNICA` / `SIN_TUNICA`, `activo` (con la vista apagada nada `CON_TUNICA` existe y lo `SIN_TUNICA` es el mundo de siempre).
  Lee `jugador.equipo.vestimenta == TUNICA` al oír `atuendo_cambiado` **y** `equipo_cambiado` (el menú también cambia de túnica).
  Al arrancar o recargar se pone ya en su estado (sin fundido, sin sonido, sin deriva). Señales: `revelado`, `revelado_por_primera_vez`
  (`EstadoJuego.vista_arcana_vista`, solo `CON_TUNICA`), `colision_cambiada(activa)`.
- **Mallas** `RuinaArcana` (puras y deterministas, en `Recursos`): solo dibujan; las colisiones siguen siendo cajas y el prisma del oratorio.
- **Sombreador** `arcano.gdshader`: se forma como niebla desde `origen` (mundo); con progreso 1 queda la piedra fantasma. Lee UV2
  (jirones, reborde). Con `suelo` = 1 compone él mismo el fondo deformado (`ALPHA` 1, `render_priority` −1) y descarta con la
  profundidad las muestras más cercanas (sin fantasmas del caballero); los transparentes que queden detrás de un suelo no se ven a través.
  `vestir(malla, suelo)` pone el material arcano propio; lo demás (vasijas, piedra) recibe un velo (`material_overlay`) solo durante el fundido.
- **Seguridad simétrica:** lo que se esfuma no lo hace mientras `pisa(jugador)`; lo que reaparece espera a que `ocupado()` sea falso.
- **Cinemática:** `_derivar_camara()` solo la deja pendiente; `_physics_process` la empieza con el caballero `LIBRE` y en el suelo (no corta el cambio de atuendo y, con el menú de equipo abierto, espera a que se cierre). La vuelta del control va en un tween de `ArcanoCamara`, no en el de la cámara. En pausa se congela, salvo el mensaje (la interfaz sigue).
- **Negar:** `Jugador.puede_cambiar_atuendo()` = libre y `not sobre_suelo_arcano()`; `CambioAtuendo.intentar()` distingue «se ignora» de «se niega»
  (`negar_arcano()`: `Efectos.chispas_arcano` + `arcano_niega`); `Interfaz._cambiar_pieza()` niega la vestimenta con `puede_cambiar_vestimenta()`.
- **Límites del terreno:** el puente nace donde el terreno levanta su pared invisible. `Tramo.caja_paso()` / `paso_limites()` dejan sin pared ese
  tramo del borde (el terreno y su colisión no cambian) y `ArcanoCamara` pone un **tapón** (capa `LIMITES`) que cierra el paso mientras el puente
  no existe (se apaga con `colision_cambiada`). Con el puente, sus propias paredes (arcanas) cierran los lados.
- **Montar otra vista en otra zona:** (1) datos de planta en el `Mapa…` del tramo; (2) un nodo hijo del tramo que herede de
  `VistaArcana` (losas, plataforma, pretiles, pilares, límites, tapón, vasijas, luz y niebla), como `ArcanoCamara` o
  `ArcanoIsla`; cree su `ConjuntoArcano` (`huellas`, `y_suelo`, `origen_barrido`, `punto_zumbido`) y cuelgue todo de
  `contenido` (mallas con `vestir`); (3) `activo` cuando toque; (4) si cruza el borde de lo pisable,
  `caja_paso()`/`paso_limites()` y `_tapon()`; (5) árboles y esparcido fuera de la huella (`estorba_arbol`,
  `tapa_lo_pisable`, `admite_esparcido`). Los objetos de dentro van como hijos de `contenido` (las monedas que caen se
  quedan dentro).
- Archivos: `ConjuntoArcano`, `ReglasArcano`, `VistaArcana`, `ArcanoCamara`, `ArcanoIsla`, `RuinaArcana` → [escenario_tramos](../estructura/escenario_tramos.md); `Jugador`, `CambioAtuendo` → [jugador](../estructura/jugador.md);
  sonidos y `EstadoJuego` → [nucleo](../estructura/nucleo.md); sombreador → [arte](../estructura/arte.md).

## Pruebas
- Unitaria `prueba_arcano` (`ReglasArcano`: modos, fundido e inversión, huella con margen y altura; `RuinaArcana`: determinismo,
  medidas y ≤ 2.000 triángulos; datos de `MapaCamara.ARCANO_*` en `prueba_mapas_camara_sello`).
- Guion `vista_arcana` (con `--capturas`: fotos con y sin túnica y fotogramas para el GIF): zumbido en el fotograma 84, losa sobre el suelo en la boca, puente y pretil con y sin túnica, tapón, cinemática
  (control, cámara, mensaje, pausa y menú), cruzar y no caerse, negación (cruceta y menú) sobre el puente, vasijas, oro y llamita, cambio forzado sobre el puente y en el pretil,
  recarga activa, árboles.

## Relacionadas
- [equipo](equipo.md): atuendos y cambio rápido (`atuendo_cambiado`). [objetos_y_oro](objetos_y_oro.md) y [curacion_y_esperanza](curacion_y_esperanza.md): las vasijas y la llamita del oratorio.
- [mundo_continuo](mundo_continuo.md): el tramo 3. [jefe_mago_negro](jefe_mago_negro.md): la derrota que la activa.

## Historia
- Tarea `error-cambio-equipo`: la deriva solo ocurre en la cámara del mago. Se disparaba desde cualquier zona (p. ej. tras «Avanzar») y, con el tramo 3 dormido, la vuelta (un tween de `ArcanoCamara`) no llegaba: la cámara quedaba desplazada. Ahora la vuelta va en el tween de la cámara (`CamaraIso.asomar()`).
- Tarea `t5-tabas-vigia`: la túnica delata a los dormidos (guion `t5_vigia`).
- Tarea `t5-zarzal`: también a los dos dormidos del zarzal (guion `t5_zarzas`).
- Tarea `vista-arcana`: la mecánica y su primer uso (el puente y el oratorio de la cámara). Decisión de Álvaro: fundido de 0,6 s (no 1,0 s) y negar también la vestimenta del menú de equipo.
  El SPEC está en `juego/tasks/vista-arcana/`.

- Tarea `sala-magica`: de cajas turquesa con rejilla («ciberespacio») a ruina espectral. Álvaro eligió piedra fantasma (no niebla ni
  agua), formas de ruina y turquesa con violeta. La isla arcana del tramo 5 hereda el aspecto.

- Tarea `zonas-magicas`: la primera revelación pasa de una deriva suave sin quitar el control a una cinemática con mensaje (decisión de Álvaro), y se arregla el parpadeo de la primera losa. Texto `arcano_vision_mago`.

## Más detalle
- `docs/niveles/tutorial_04_prompt.md`, §5.2 (vista arcana) y beats ④ y ⑤; `docs/niveles/tutorial_04_camara.png` y `.json`.
