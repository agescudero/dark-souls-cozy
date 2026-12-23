# Tutorial «El campamento caído» — mecánica

> El nivel tutorial por beats: despertar, armas, sendero, primer combate, cinemática del aliado, memorial y salida.
> **Palabras clave:** tutorial, campamento, despertar, cojear, lamentar, cinemática del despertar, recoger armas, sendero, presagio, claro, llamita, hondonada,
> puente, ruinas, cinemática, aliado, B, K, sala del foso, magos, puerta drazga, memorial, «Continuará…», CP1, CP2, beat, greybox, santuario, patio, plaza,
> emboscada, flanqueo, F1, F4, CP3, arquero, flecha, presagio, salva, rodar, escalinata, galería, E1, E2, G1, G2, CP4.

## Qué hace (para el jugador)
Se elige en el menú de inicio (o `-- --tutorial`). De noche y sin sigilo.
| Beat | Qué pasa |
|---|---|
| ① | Cinemática de ≈ 16 s, una vez por partida y sin poder saltarla (barras de cine): tendido sin armas (2 s con el fundido), despierta, se levanta con dificultad, cojea 2 m hacia la hoguera con la mano izquierda en el pecho/hombro derecho, mira a los caídos, niega con la cabeza y queda en su pose normal; entonces recupera el control y sale «{mover} Moverse». |
| ② ②b | Recoge espada y escudo junto a un cuerpo (Y); 8 cajas con oro en el campamento y 7 más por el sendero hasta el carro y en torno a él. |
| ③ | Desarmado no puede salir; luciérnagas marcan la salida. |
| ④ ⑤ | Sendero: caballeros sentados contra árboles y un carro volcado. |
| ⑥ | Presagio: un esqueleto cruza a lo lejos; se le ve por la arboleda muerta y su último tercio va tapado por abetos. |
| ⑧ ⑨ | En el claro, un esqueleto (sin escudo, lento, aviso largo, con correa) se alza; nada más alzarse sale «Fija al enemigo con {fijar}» (R3) hasta fijarlo (`EstadoJuego.fijar_visto`: una vez por partida) y entonces «{atacar} Atacar» hasta el primer ataque; suelta una llamita. CP1 a la entrada. |
| ⑩ | Desvío opcional al árbol hueco con otra llamita. |
| ⑪ | Choques de espadas lejanos guían por la hondonada y el puente. CP2 al pie de la rampa. |
| ⑫ ⑬ | Cinemática: el aliado azul hace un parry a A (fogonazo de cámara lenta) y B lo mata por la espalda. |
| ⑭ | Combate con B. En cuanto termina la secuencia (con el control devuelto, sin esperar a su tajo) sale la lección del parry (`tut_parry`, sin parar el juego) y se queda hasta hacer uno o que B caiga; si otro aviso la pisa, vuelve a los 0,6 s. Luego, memorial sobre el aliado. |
| ⑮ | Sin memorial no se sale («Presenta tus respetos a los caídos»); formado, se sale por el arco (sale en grande «Ruinas Drazgas» con el sonido `zona_nueva`, una vez), se cruza el derrumbe y se sigue hacia el santuario ([mundo_continuo](mundo_continuo.md)); al cruzar su puerta sale «Continuará…» y carga la demo. |

- Al morir se reaparece en el último memorial formado o, antes, en el inicio del campamento; el mundo se reinicia ([vida_muerte_reaparicion](vida_muerte_reaparicion.md)): el esqueleto del claro vuelve a dormir, B a su puesto (esperando), etc.
- Pendiente de validación de Álvaro: CA4, CA19, CA22 y CA23 del SPEC `tutorial-v1`.

### Santuario de Elanda: patio (③) y plaza (⑥)
- **Patio** (`t2_patio`): P1 con escudo, de pie mirando a la entrada, y P2 sin escudo dormido en un montón de huesos, que
  se alza (1,5 s) la primera vez que el caballero entra en la zona.
- **Plaza** (`t2_plaza`), emboscada: al cruzar la línea z = 27 (x 28–40), F1 (con escudo) rodea la estatua hacia el
  caballero; a los 0,6 s se alzan F2, F3 y F4 (sin escudo) a la vez, uno en cada salida (oeste, este y sur), y acorralan
  ([enemigos](enemigos.md), táctica `ACORRALAR`): avanzan despacio (≈ 0,8 m/s) hacia el caballero, cerrando las tres salidas, y no
  se acercan a menos de 3 m de su salida si eso los aleja del cerco. Cámara a ×1,15 mientras dure. F1 suelta una llamita al morir (los demás, ninguna). Nadie recupera vida al salir de la zona.
- **Muerte:** se reaparece en el último memorial (o en el inicio del campamento); el patio y la plaza vuelven a su estado inicial: P1 y F1 de pie en su puesto con la vida llena, P2, F2, F3 y F4 vuelven a dormir (también los muertos) y el trigger se repite. `TramoRuinasCombates.reiniciar_mundo()`.
| Valor | Dónde |
|---|---|
| `vista` 14 m (patio) / 10 m (plaza); `correa` 14 m desde el centro de la zona | `TramoRuinasCombates.vista_patio`, `vista_plaza`, `correa` |
| F2, F3 y F4 se alzan a los 0,6 s, cada uno en su salida | `retardo_flancos`, `PLAZA_SALIDAS` |
| Zoom ×1,15 en 0,6 s | `zoom_emboscada`, `t_zoom` |
| F1 deja su recorrido a 2,5 m del caballero | `distancia_traspaso` |
- Código: `TramoRuinasCombates` ([escenario_tramos](../estructura/escenario_tramos.md)); puestos en `MapaRuinas`.

### Santuario de Elanda: arqueros (⑧–⑬)
- **⑧ Presagio:** al cruzar la línea x = 46 (z 12,5–16,5), desde la repisa (sin nadie a la vista) sale una flecha que se clava en el poste
  (50,5, 16,6): inofensiva y para siempre. Una sola vez, también tras morir (`EstadoJuego.presagio_t2_visto`).
- **⑨:** dos esqueletos con espada y sin escudo (E1 (67,5, 9,5), E2 (65,5, 12,3), a +5,5) esperan arriba de la rampa y pelean solo si subes; E2 suelta una llamita de esperanza. La repisa tiene 3 vasijas con 8 de oro en total (la recompensa de la cuesta). S1, sin escudo, en el patio. Un seto de abetos (`SETO_REPISA`) tapa el muro de la rampa y la repisa desde el patio, y otra hilera en el hueco con la terraza la tapa desde arriba (`t2_limites` no cuenta estos árboles como estorbo).
- **⑪ Umbral:** al cruzar z = 47,5 (x 83,64–89,64, el ancho de la escalinata), A1–A3 tensan a la vez y sueltan la primera
  salva, sin adelanto y **en tiempo normal** (la cámara lenta se probó y confundía); el aviso «Pulsa {rodar} para rodar y
  esquivar.» se queda hasta la primera voltereta o 8 s. Una voltereta a tiempo la esquiva. Una sola vez (`salva_t2_vista`).
  Si se muere sin haber rodado (`rodar_visto`), el aviso vuelve al entrar en la escalinata.
- **⑩ Pasaje** (del patio del arquero al pie de la escalinata): sin árboles entre la cámara y el camino (`MapaRuinas.tapa_pasaje`) y con rastro de luciérnagas (`MapaRuinasAtmosfera.RASTRO_ESCALINATA`).
- **⑫ Escalinata:** 6 m de ancho (eje x = 86,64), con 2,64 m de muro hasta la galería. Salvas cada 3 s con el caballero en
  ella (1 s tras volver a entrar); el zoom queda **obligado a lejos** (`CamaraIso.forzar_lejos`) mientras quede un arquero,
  también en la galería. G1 (con escudo) baja de (86,64, 21,5) a (86,64, 29) al cruzar z = 34, pegado al suelo, y pelea; con
  el caballero en la galería o D3 (al otro lado del muro) G1 deja de perseguir (`correa` 0) y vuelve a su puesto.
- **La emboscada no se ve desde el patio:** A1–A3 y G2 empiezan **dormidos** (bajo tierra, invisibles) y se alzan al cruzar el umbral z = 47,5 (≈1,5 s, `alzarse()`); la primera salva empieza cuando están de pie (`_alzar_emboscada()`, `_alzando`). Antes se veía la galería entera desde el borde este del patio.
- **Esperanza:** al caer, E2 (repisa) y A2 (de los emboscados) sueltan una llamita de 1 (`LlamitaE2`, `LlamitaA2`; el memorial no los reinicia, no se repite).
- **⑬ Galería y balcón D3:** al entrar por el norte, A1–A3 echan a andar (guionizados, sin tirar) a una línea a lo ancho del
  pasillo en z = 36 (x 80,2 · 78,75 · 77,3), de cara al norte. Con el caballero a más de 9 m de la línea, turnos (uno cada
  2 s en total); a menos, salvas cada 3 s. Cuando llega a 9 m de la línea se alza G3 (con escudo) 6 m detrás de él (norte),
  con montón de huesos: o le planta cara o va a por los arqueros. G2, sin escudo, en (78,5, 27,2). En la terraza nadie
  dispara. Muertos los tres, no hay más tiros.
- **Muerte:** se reaparece en el último memorial; `TramoRuinasArqueros.reiniciar_mundo()` devuelve todo al principio: E1, E2, S1 y G1 de pie en su puesto con la vida llena; A1–A3, G2 y G3 vuelven a dormir; el umbral de la salva y la línea de la galería se repiten (el presagio de la flecha, no).
| Valor | Dónde |
|---|---|
| `vista` 10 m y `correa` 14 m (E1, E2, S1, G1, G2) | `TramoRuinasArqueros.vista`, `correa` |
| Alcance de A1–A3 26 m; aviso 8 s; primera salva al volver a entrar, 1 s | `alcance_galeria`, `t_aviso_rodar`, `retardo_entrada` |
| Marcha a la línea 2,4 m/s; acoso a 9 m (+1,5 de histéresis); G3 a 9 m de la línea y 6 m detrás | `v_marcha`, `radio_acoso`, `histeresis_acoso`, `distancia_g3`, `detras_g3` |
| Salva: 3 s, desfase 0,15 s, adelanto 0,7; turnos: 2 s | `DirectorDisparos` ([enemigos](enemigos.md)) |
- Código: `TramoRuinasArqueros` ([escenario_tramos](../estructura/escenario_tramos.md)); puestos y triggers en `MapaRuinas`.

### Santuario de Elanda: la sala del foso (⑯–⑳)
- **Antes de entrar, la sala está a oscuras** (`SombraFoso`): desde la terraza y la antesala no se ven ni K ni los magos. Se
  levanta mientras la cámara viaja a enmarcar el foso, y no vuelve.
- **⑯ ⑰ Cinemática, una vez** (`EstadoJuego.cinematica_foso_vista`): al cruzar x = 105,5 el caballero anda a (107, 27,5) y
  mira. K, un aliado de capa burdeos `#7A2E2E`, para una bola, devuelve la de M3 alzando el escudo en el último instante
  (destello en el canto) y cae ante tres bolas a la vez. 11,2 s; todos los tiempos, exportados en `SecuenciaFoso`.
- **⑱ Combate:** M1, M2 y M4 al otro lado del foso (z = 15,7), bola de 1 rombo, por turnos cada 2,4 / 2,0 / 1,8 s según
  queden 3 / 2 / 1. Devolver una bola da 1 s más y deshace el conjuro a medias. Solo tiran con el caballero en la sala y
  pasada la línea; 1,5 s de calma tras un rescate del foso. Aviso `t2_devolver` hasta la primera devolución o 10 s;
  `t2_devolver_recordatorio` tras 4 bolas paradas o 3 recibidas. Las columnas cubren.
- **⑲ Cierre:** 2,5 s de silencio, una llamita cruza el foso hasta el caballero (+1) y la puerta se hunde en 3 s. Sobre K,
  memorial de cinta burdeos (id `foso`, orden 7), que se ofrece cuando no quedan magos.
- **⑳** La puerta de salida de la sala del foso, solo se pasa abierta del todo. Tras ella sigue el tramo 3 (pasillo, escalinata y cámara de la llama; ver [mundo_continuo](mundo_continuo.md)): Tras la cámara sigue el tramo 4 (pasillo del relieve, sala del sello y mirador) y el «Continuará…» está ahora en su bajada (⑪, línea x = 19).
- **Morir** devuelve a CP5 sin cinemática: los magos caídos siguen caídos.

## Reglas y números
| Regla | Valor | Dónde |
|---|---|---|
| Fogonazo del parry de la cinemática | 0,3× durante 0,5 s | `SecuenciaRuinas`, `Efectos.camara_lenta()` |
| B espera al caballero (si la escena ya se vio) | 6 m | `SecuenciaRuinas.dist_activar_b` |
| Haces de luna | 4, solo sobre lo que importa o para guiar; los caballeros sentados no llevan | `MapaTutorial.HACES` |
| Rendimiento | ≥ 60 fps a 1080p | guion `tutorial_rendimiento` |
| Cinemática del despertar | `t_tendido` 2 s · `t_toma` 6 s · cojea 2 m a 0,6 m/s · barras fuera 0,5 s antes del final · total ≈ 16 s | `TutorialInicio` (`@export`, `Fase`, `_avanzar_cine`) |
| Clips del despertar (24 fps) | `despertar` 96 · `levantarse_dificil` 96 · `cojear` 36 (bucle a mano) · `lamentar` 72 (acaba en `reposo`); sonidos `despertar_respira` y `despertar_quejido` | `animaciones_v3.py`, `TutorialInicio.SONIDOS_CINE` |

## Cómo está hecho
- Datos puros en `MapaTutorial` (coordenadas del mapa de Álvaro); lo construye `TramoCampamento` (tramo 1 de
  `NivelTutorial`, ver [mundo_continuo](mundo_continuo.md)), que crea
  `TutorialInicio` (① ② ③), `TutorialCombate` (⑥ ⑧ ⑨ ⑩), `SecuenciaRuinas` (⑪–⑮), `AtmosferaTutorial`, decorado
  (`DecoradoTutorial`, `Esparcido`, `CuerpoCaido`) y checkpoints.
- El caballero bajo guion: `Jugador.tomar_control()` / `devolver_control()` y `GuionJugador`. Enemigos: estados
  `DORMIDO` y `GUION`. La escala de tiempo solo la tocan `Efectos.parada/poner_escala/camara_lenta`.
- Los guiones del piloto que empiezan por `tutorial_` o `t2_` juegan el tutorial.
- Archivos: [escenario_niveles](../estructura/escenario_niveles.md), [escenario_tramos](../estructura/escenario_tramos.md), [escenario_objetos](../estructura/escenario_objetos.md), [personajes](../estructura/personajes.md) (`Aliado`).

## Pruebas
- Guiones `tutorial_*` (ver [pruebas](../estructura/pruebas.md)); `tutorial_inicio` cubre la cinemática del despertar; unitaria `prueba_mapa_tutorial` y `prueba_estado` (`despertar_visto`); santuario: `t2_emboscada`, `t2_muerte_plaza`, `t2_salvas`, `t2_galeria`.

## Relacionadas
- [memorial](memorial.md), [vida_muerte_reaparicion](vida_muerte_reaparicion.md), [acabado_visual](acabado_visual.md), [camara_y_fijado](camara_y_fijado.md).

## Historia
- Tarea `tutorial-v1` (fases 1–6), `mejora-tutorial`, `mas-mejoras-tutorial`, `error-puente` (cápsulas), `mecanica-memorial`,
  `caidos-sin-luz` (sin haces sobre los sentados), `t2-mundo-continuo` (tramos y salida por el derrumbe), `t2-emboscada`
  (patio y plaza del santuario), `t2-arqueros` (arqueros, salvas y la lección de rodar).
- Tarea `animacion-despertar`: la cinemática del beat ① (clips propios del caballero, `EstadoJuego.despertar_visto`, barras de cine, no se salta).

## Más detalle
- `docs/niveles/tutorial_01.md` (resumen), `juego/tasks/tutorial-v1/SPEC.md` (diseño completo; solo si hace falta),
  `juego/README.md`, «El nivel tutorial».
- Tarea `t3-ritual-fase1`: la cámara de la llama ya tiene ritual y fase 1 del mago negro (corro de nueve, cinemática, resurrecciones; sellos de fuego de entrada y salida): [jefe_mago_negro](jefe_mago_negro.md). Sin carga ni fundidos.
- Tarea `muerte-souls`: sin checkpoints; muerte y descanso reinician todo el tutorial (cada encuentro, `reiniciar_mundo()`); las llamitas fijas caen una sola vez; reaparece en el inicio hasta formar el memorial del aliado.
- Tarea `t5-atmosfera`: el final del tramo 5 es una escena corta con vistas al poblado antes del «Continuará…» ([mundo_continuo](mundo_continuo.md)).
