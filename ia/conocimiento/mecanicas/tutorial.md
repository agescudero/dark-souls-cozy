# Tutorial «El campamento caído» — mecánica

> El nivel tutorial por beats: despertar, armas, sendero, primer combate, cinemática del aliado, memorial y salida.
> **Palabras clave:** tutorial, campamento, despertar, recoger armas, sendero, presagio, claro, llamita, hondonada,
> puente, ruinas, cinemática, aliado, B, memorial, «Continuará…», CP1, CP2, beat, greybox, santuario, patio, plaza,
> emboscada, flanqueo, F1, F4, CP3.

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

### Santuario de Elanda: patio (③) y plaza (⑥)
- **Patio** (`t2_patio`): P1 con escudo, de pie mirando a la entrada, y P2 sin escudo dormido en un montón de huesos, que
  se alza (1,5 s) la primera vez que el caballero entra en la zona.
- **Plaza** (`t2_plaza`), emboscada: al cruzar la línea z = 27 (x 28–40), F1 (con escudo) rodea la estatua hacia el
  caballero; a los 0,6 s se alzan F2 y F3 (sin escudo) y flanquean ([enemigos](enemigos.md)); a los 5 s de tiempo en la
  plaza se alza F4 (sin escudo) junto al pilar sur más lejano al caballero, para cerrarle la retirada. Cámara a ×1,15
  mientras dure. F1 suelta una llamita al morir (los demás, ninguna). Nadie recupera vida al salir de la zona.
- **Muerte:** se reaparece en CP3; los muertos siguen muertos, los vivos vuelven de pie a su puesto con la vida llena (F1,
  si iba por su recorrido, lo deja), los que no se habían alzado siguen dormidos, el trigger no se repite y F4 sale
  cuando se cumplen sus 5 s en la plaza (el contador solo corre con el caballero vivo y dentro).
| Valor | Dónde |
|---|---|
| `vista` 14 m (patio) / 10 m (plaza); `correa` 14 m desde el centro de la zona | `TramoRuinasCombates.vista_patio`, `vista_plaza`, `correa` |
| F2 y F3 se alzan a los 0,6 s; F4, a los 5 s | `retardo_flancos`, `retardo_f4` |
| Zoom ×1,15 en 0,6 s | `zoom_emboscada`, `t_zoom` |
| F1 deja su recorrido a 2,5 m del caballero | `distancia_traspaso` |
- Código: `TramoRuinasCombates` ([escenario_tramos](../estructura/escenario_tramos.md)); puestos en `MapaRuinas`.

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
- Guiones `tutorial_*` (ver [pruebas](../estructura/pruebas.md)); unitaria `prueba_mapa_tutorial`; santuario: `t2_patio`, `t2_emboscada`, `t2_muerte_plaza`.

## Relacionadas
- [memorial](memorial.md), [vida_muerte_reaparicion](vida_muerte_reaparicion.md), [acabado_visual](acabado_visual.md), [camara_y_fijado](camara_y_fijado.md).

## Historia
- Tarea `tutorial-v1` (fases 1–6), `mejora-tutorial`, `mas-mejoras-tutorial`, `error-puente` (cápsulas), `mecanica-memorial`,
  `caidos-sin-luz` (sin haces sobre los sentados), `t2-mundo-continuo` (tramos y salida por el derrumbe), `t2-emboscada`
  (patio y plaza del santuario).

## Más detalle
- `docs/niveles/tutorial_01.md` (resumen), `juego/tasks/tutorial-v1/SPEC.md` (diseño completo; solo si hace falta),
  `juego/README.md`, «El nivel tutorial».
