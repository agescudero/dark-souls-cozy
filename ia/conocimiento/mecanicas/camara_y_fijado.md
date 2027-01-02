# Cámara y fijado — mecánica

> La cámara isométrica, el zoom, fijar enemigo y los recursos de cine. **Palabras clave:** cámara, isométrica,
> ortográfica, zoom, encuadre, fijar, lock-on, objetivo, marca, cambiar de fijado, enfocar, toma, sacudida, cinemática.

## Qué hace (para el jugador)
- Cámara **isométrica ortográfica** (sin perspectiva, como un diorama): girada 45° y bajada ~35°, sigue al caballero
  con suavizado y se adelanta un poco hacia donde va. Con un enemigo fijado, el encuadre se desplaza hacia él.
- **Zoom** en tres niveles: cerca (más a nivel), normal y lejos (más cenital). Solo cambia la vista. Con el stick derecho ↑ ↓, Re Pág / Av Pág o la rueda (esta solo sin enemigo fijado).
- **Sala del foso** (santuario): la cámara pasa sola a lejos y no deja acercarse; al salir vuelve el zoom que había.
  Un combate puede sostenerlo (`EncuadreZona.sostener`, `CamaraIso.forzar_lejos`); lo usará `t2-sala-foso`. El muro de escudos del tramo 5 (`t5-muro-escudos`) pide lejos ×1,15 (`MuroEscudos.zoom`) mientras dura.
- **Fijar enemigo o cristal:** también se fijan los «fijables» que no son enemigos ([cristal_drazgo](cristal_drazgo.md)), cada uno con su alcance; fija el más cercano (lo que está a la espalda cuenta como más lejos), marca ▼ encima; con fijado
  se anda de lado mirándole y los ataques apuntan a él. Se cambia con el stick derecho a un lado o con la rueda del ratón (solo con algo fijado: sin fijado, la rueda hace zoom); la cruceta ya no (cambia de atuendo); se
  suelta al morir el fijado o alejarse.
- **Duelo contra el jefe** (cámara de la llama): el encuadre se abre ×1,35 y el foco es 35 % caballero + 45 % jefe + 20 % centro de la sala; sustituye al peso del fijado (no se suman) y se apaga en la derrota o al morir. **En la derrota** (`t3-derrota-sombrero`): la cámara se centra en el mago con el zoom más cercano (`CamaraIso.forzar_nivel`) durante la caída y, en el fotograma 84, vuelve suave al caballero en zoom normal y libre. Es lo que mantiene al jefe (a 2,2 m) y al caballero a la vista en cualquier esquina.
- Sacudidas al golpear, recibir o aterrizar fuerte.
- **Cinemáticas:** tomas desde un punto, enfocar un punto y volver, barras negras y desaturado ([interfaz_y_controles](interfaz_y_controles.md)).

- **El ejército (`t5-ejercito`):** lejos ×1,2 mientras están en marcha o sueltos, el caballero en la explanada y quedan ≥ 2 (`Ejercito._encuadrar()`).

## Reglas y números
| Regla | Valor | Dónde |
|---|---|---|
| Alto visible normal | 8,5 m | `CamaraIso.tamano` |
| Inclinación / giro | 35,264° / 45° | `CamaraIso.inclinacion`, `azimut` |
| Zoom cerca / lejos (alto visible, inclinación) | (6,5 m, 28°) / (11 m, 40°) | `CamaraIso.ZOOM_CERCA`, `ZOOM_LEJOS` |
| Peso del fijado en el encuadre | 0,4 | `CamaraIso.peso_fijado` |
| Duelo: pesos caballero / jefe / centro, factor | 0,35 / 0,45 / 0,2, ×1,35 | `CamaraIso.peso_duelo_*`, `factor_duelo` |
| Alcance para fijar | 9 m (20 m el jefe: `Enemigo.alcance_fijado`; 12 y 14 m los cristales; 0 = el del caballero) | `Jugador.alcance_fijar`, `Fijador.alcance_de()` |
| Penalización por estar a la espalda | × 1,6 | `Fijador.PENALIZA_ESPALDA` |

## Cómo está hecho
- `CamaraIso` (encuadre, zoom, tomas: `toma_desde()`, `enfocar(punto, s, peso := 1.0)` (con peso 0,5 el encuadre queda a medias con el caballero: la apertura de la puerta del sello), `enfocar_nodo()` (sigue a un nodo), `volver_al_jugador()`, `asomar()` (va y vuelve sola), `soltar_enfoque()`); `Fijador` (componente del
  jugador); `Efectos.sacudir()`; `Cine` (barras y desaturado).
- Archivos: [escenario_niveles](../estructura/escenario_niveles.md) (`CamaraIso`), [jugador](../estructura/jugador.md)
  (`Fijador`), [interfaz](../estructura/interfaz.md) (`Cine`), [nucleo](../estructura/nucleo.md) (`Efectos`).
- **Reaparecer suelta cualquier encuadre** (`Jugador._reaparecer()` → `soltar_enfoque()`, antes de `reaparecio`).
- **Lo que mueva algo global (cámara, ambiente) no puede depender de una espera o un tween de un nodo de un tramo:** el tramo puede estar dormido (`ActivacionTramos`) y la señal llega igual, pero la vuelta no.

## El plano de la panorámica (t4-panoramica)
Un plano de cine dentro del mismo escenario (tutorial 04, ⑩): al cruzar el trigger (z = 9,5 del tramo 4), `Panoramica` quita el control, pone barras y bloquea el menú; el caballero anda (3 m/s) a la balaustrada (32, 3,6); la cámara del juego se abre (`forzar_lejos(&"panoramica")` + `ajustar_zoom(1,15)`) y, con un **fundido a negro de 0,3 s** (`Interfaz.fundido`; ortográfica y perspectiva no se mezclan), pasa a una `Camera3D` en **perspectiva** (fov 43° vertical, near 0,1, far 6.000) en **tercera persona cercana**: 3,8 m detrás y 2,7 m de alto (cabeza y hombros del caballero en primer término), **orbitando** a su alrededor (pivote a 1 m) según rumbo y cabeceo, así que siempre ocupa el mismo sitio y se vuelve hacia donde se mira; al salir queda mirando al norte. Mientras manda esa cámara nada se vuelve transparente (`CamaraIso.sin_transparencias`). Barre de −80° (bahía) a +40° (Catedral y luna) con `smootherstep`, vuelve a −5° con cabeceo −14° (poblado) y, a los 14,0 s, corta de nuevo a `CamaraIso` (`make_current()` + `saltar_a_objetivo()`) y devuelve el control. Mientras dura, los demás tramos y los árboles reales del tramo 4 están `visible = false`; fuera del plano, todo lo de la panorámica también. «Contemplar» (`Interactuable` en (32, 3,3), `t4_contemplar`) ya **no repite el plano**: abre la **vista libre** (`contemplar-libre`): `ENTRADA` → fundido → `LIBRE`, con la misma cámara de vista, telones, luces y Aullido, mirando al poblado (rumbo −5°, cabeceo −14°). La mirada la lleva `MiradaLibre` (inercia, topes blandos amortiguados sin rebote) con `Controles.mirada()` (stick izquierdo / WASD y stick derecho): 35 °/s en rumbo y 20 °/s en cabeceo, cabeceo −14°…+8°, rumbo de ≈ −83° a ≈ +38° a 16:9 (los límites se recalculan con el aspecto: el encuadre nunca sale del arte de −120°…+75°; entran el pueblo pesquero y el cementerio a la izquierda y la Catedral con su Aullido a la derecha), la bajada (el suelo al oeste de x = 21,5 del tramo, `libre_recorte_x`) no se dibuja mientras dura, para ver la bahía entera (shader `suelo_tutorial`, `recorte_oeste`); barras de cine y la pista «Mirar · Volver» abajo. Se sale con **B** (`volver`; en teclado Retroceso y Mayús = `rodar`) pasados 0,5 s, con el fundido de siempre; `saltar` y `atacar` ya no cortan; con la pausa abierta B solo cierra la pausa. La primera vez no se puede cortar. Si el caballero muere en pleno plano (solo depuración) o se sale del árbol, se restaura todo.
- Números (todos `@export` de `Panoramica`): `fov`, `altura_ojos` 2,7, `retroceso` 3,8, `altura_pivote` 1, `paralaje` 0, `copas` 7000, `velocidad_paseo` 3, `t_asomado` 1,8 (tope `t_tope_paseo` 5), `t_abre` 0,6, `t_corte` 0,3, `t_a` 2,4, `t_barrido` 7,2, `t_vuelta` 2,0, `t_fin` 14,0, `rumbo_a/b/c` −80 / 40 / −5, `cabeceo_ab` **11** (el esquema decía +4°, pero con las barras de cine la luna a +27° no entraba), `cabeceo_c` −14, `t_ignorar_corte` 0,5; vista libre: `libre_vel_rumbo` 35, `libre_vel_cabeceo` 20, `libre_respuesta` 8, `libre_cabeceo_min/max` −14 / +8. La lógica de tiempo y poses del plano es `GuionPanoramica` (pura) y la de la vista libre `MiradaLibre` (pura).
- Archivos: [escenario_tramos](../estructura/escenario_tramos.md) («La panorámica del mirador»).

## Pruebas
- Guion `t4_recorrido` (el plano entero, fotos A/B/C, y la vista libre: arranque, topes, salida con B, pausa, fotos de los extremos), unitaria `prueba_guion_panoramica` (`libre_*`), `tutorial_avance` (el atajo «mirador»), unitaria `prueba_guion_panoramica`.
- Guiones `zonas`, `combate`, `ajustes`, `fijar_cristal`, `t3_limites`, `t3_derrota` (zoom cercano sobre el mago y vuelta al caballero).

## Historia
- Tarea `zoom`: tres niveles con el stick derecho.
- Tarea `error-cambio-equipo`: `asomar()` y `soltar_enfoque()`; reaparecer deja la cámara sobre el caballero.
- Tarea `contemplar-libre`: «Contemplar» abre una vista libre sobre raíles (sale con B) en vez de repetir el plano guionado.
- Tarea `atuendo-rapido`: `fijar_izq` / `fijar_der` solo en el stick derecho; la rueda del ratón (`rueda_arriba` / `rueda_abajo`, leída como evento) cambia de objetivo con un enemigo fijado (`Fijador.rueda()`) y, si no, hace zoom (`CamaraIso._unhandled_input`).
- Tarea `fijar-blancos`: el fijado pasa a un contrato «fijable» (`punto_fijado()`, `se_puede_fijar()`, `alcance_fijado`, grupo `fijables`): sirve para enemigos y para el cristal drazgo; `Fijador.objetivo` y `Jugador.fijado` son `Node3D`.
- Tarea `t4-panoramica`: el plano de la panorámica (cámara de vista en perspectiva, fundido a negro, «Contemplar»); `GuionJugador.caminar_a(p, velocidad)` admite una velocidad.
- Tarea `t3-fases-vuelo`: cámara de duelo (`CamaraIso.duelo`, `foco_meta`). Con la cámara real no cabían los extremos con 0,4 / 0,4 / 0,2 y ×1,3: salió 0,35 / 0,45 / 0,2 y ×1,35.
- Tarea `mejoras-mirador`: la vista del mirador pasa a tercera persona con órbita y un bosque denso tapa donde acaba el arte.
