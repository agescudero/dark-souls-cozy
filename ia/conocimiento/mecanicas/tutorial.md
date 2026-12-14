# Tutorial «El campamento caído» — mecánica

> El nivel tutorial por beats: despertar, armas, sendero, primer combate, cinemática del aliado, memorial y salida.
> **Palabras clave:** tutorial, campamento, despertar, recoger armas, sendero, presagio, claro, llamita, hondonada,
> puente, ruinas, cinemática, aliado, B, memorial, «Continuará…», CP1, CP2, beat, greybox.

## Qué hace (para el jugador)
Se elige en el menú de inicio (o `-- --tutorial`). De noche y sin sigilo.
| Beat | Qué pasa |
|---|---|
| ① | Despierta tendido; se levanta al moverse o a los 4 s («{mover} Moverse»). |
| ② ②b | Recoge espada y escudo junto a un cuerpo (Y); 4 cajas con oro. |
| ③ | Desarmado no puede salir; luciérnagas marcan la salida. |
| ④ ⑤ | Sendero: caballeros sentados contra árboles y un carro volcado. |
| ⑥ | Presagio: un esqueleto cruza a lo lejos. |
| ⑧ ⑨ | En el claro, un esqueleto (sin escudo, lento, aviso largo, con correa) se alza; sale «{atacar} Atacar» hasta el primer ataque; suelta una llamita. CP1 a la entrada. |
| ⑩ | Desvío opcional al árbol hueco con otra llamita. |
| ⑪ | Choques de espadas lejanos guían por la hondonada y el puente. CP2 al pie de la rampa. |
| ⑫ ⑬ | Cinemática: el aliado azul hace un parry a A (fogonazo de cámara lenta) y B lo mata por la espalda. |
| ⑭ | Combate con B sin ayudas; luego, memorial sobre el aliado. |
| ⑮ | Sin memorial no se sale («Presenta tus respetos a los caídos»); formado, se sale por el arco, se cruza el derrumbe y se sigue hacia el santuario ([mundo_continuo](mundo_continuo.md)); al cruzar su puerta sale «Continuará…» y carga la demo. |

- Al morir se reaparece en el último checkpoint; los enemigos vivos de esa zona vuelven a su puesto.
- Pendiente de validación de Álvaro: CA4, CA19, CA22 y CA23 del SPEC `tutorial-v1`.

## Reglas y números
| Regla | Valor | Dónde |
|---|---|---|
| Fogonazo del parry de la cinemática | 0,3× durante 0,5 s | `SecuenciaRuinas`, `Efectos.camara_lenta()` |
| B espera al caballero (si la escena ya se vio) | 6 m | `SecuenciaRuinas.dist_activar_b` |
| Haces de luna | 4, solo sobre lo que importa o para guiar; los caballeros sentados no llevan | `MapaTutorial.HACES` |
| Rendimiento | ≥ 60 fps a 1080p | guion `tutorial_rendimiento` |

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
- Guiones `tutorial_*` (ver [pruebas](../estructura/pruebas.md)); unitaria `prueba_mapa_tutorial`.

## Relacionadas
- [memorial](memorial.md), [vida_muerte_reaparicion](vida_muerte_reaparicion.md), [acabado_visual](acabado_visual.md), [camara_y_fijado](camara_y_fijado.md).

## Historia
- Tarea `tutorial-v1` (fases 1–6), `mejora-tutorial`, `mas-mejoras-tutorial`, `error-puente` (cápsulas), `mecanica-memorial`,
  `caidos-sin-luz` (sin haces sobre los sentados), `t2-mundo-continuo` (tramos y salida por el derrumbe).

## Más detalle
- `docs/niveles/tutorial_01.md` (resumen), `juego/tasks/tutorial-v1/SPEC.md` (diseño completo; solo si hace falta),
  `juego/README.md`, «El nivel tutorial».
