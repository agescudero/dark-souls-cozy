# Cámara y fijado — mecánica

> La cámara isométrica, el zoom, fijar enemigo y los recursos de cine. **Palabras clave:** cámara, isométrica,
> ortográfica, zoom, encuadre, fijar, lock-on, objetivo, marca, cambiar de fijado, enfocar, toma, sacudida, cinemática.

## Qué hace (para el jugador)
- Cámara **isométrica ortográfica** (sin perspectiva, como un diorama): girada 45° y bajada ~35°, sigue al caballero
  con suavizado y se adelanta un poco hacia donde va. Con un enemigo fijado, el encuadre se desplaza hacia él.
- **Zoom** en tres niveles: cerca (más a nivel), normal y lejos (más cenital). Solo cambia la vista. Con el stick derecho ↑ ↓, Re Pág / Av Pág o la rueda (esta solo sin enemigo fijado).
- **Sala del foso** (santuario): la cámara pasa sola a lejos y no deja acercarse; al salir vuelve el zoom que había.
  Un combate puede sostenerlo (`EncuadreZona.sostener`, `CamaraIso.forzar_lejos`); lo usará `t2-sala-foso`.
- **Fijar enemigo o cristal:** también se fijan los «fijables» que no son enemigos ([cristal_drazgo](cristal_drazgo.md)), cada uno con su alcance; fija el más cercano (lo que está a la espalda cuenta como más lejos), marca ▼ encima; con fijado
  se anda de lado mirándole y los ataques apuntan a él. Se cambia con el stick derecho a un lado o con la rueda del ratón (solo con algo fijado: sin fijado, la rueda hace zoom); la cruceta ya no (cambia de atuendo); se
  suelta al morir el fijado o alejarse.
- **Duelo contra el jefe** (cámara de la llama): el encuadre se abre ×1,35 y el foco es 35 % caballero + 45 % jefe + 20 % centro de la sala; sustituye al peso del fijado (no se suman) y se apaga en la derrota o al morir. **En la derrota** (`t3-derrota-sombrero`): la cámara se centra en el mago con el zoom más cercano (`CamaraIso.forzar_nivel`) durante la caída y, en el fotograma 84, vuelve suave al caballero en zoom normal y libre. Es lo que mantiene al jefe (a 2,2 m) y al caballero a la vista en cualquier esquina.
- Sacudidas al golpear, recibir o aterrizar fuerte.
- **Cinemáticas:** tomas desde un punto, enfocar un punto y volver, barras negras y desaturado ([interfaz_y_controles](interfaz_y_controles.md)).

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
- `CamaraIso` (encuadre, zoom, tomas: `toma_desde()`, `enfocar(punto, s, peso := 1.0)` (con peso 0,5 el encuadre queda a medias con el caballero: la apertura de la puerta del sello), `enfocar_nodo()` (sigue a un nodo), `volver_al_jugador()`); `Fijador` (componente del
  jugador); `Efectos.sacudir()`; `Cine` (barras y desaturado).
- Archivos: [escenario_niveles](../estructura/escenario_niveles.md) (`CamaraIso`), [jugador](../estructura/jugador.md)
  (`Fijador`), [interfaz](../estructura/interfaz.md) (`Cine`), [nucleo](../estructura/nucleo.md) (`Efectos`).

## Pruebas
- Guiones `zonas`, `combate`, `ajustes`, `fijar_cristal`, `t3_limites`, `t3_derrota` (zoom cercano sobre el mago y vuelta al caballero).

## Historia
- Tarea `zoom`: tres niveles con el stick derecho.
- Tarea `atuendo-rapido`: `fijar_izq` / `fijar_der` solo en el stick derecho; la rueda del ratón (`rueda_arriba` / `rueda_abajo`, leída como evento) cambia de objetivo con un enemigo fijado (`Fijador.rueda()`) y, si no, hace zoom (`CamaraIso._unhandled_input`).
- Tarea `fijar-blancos`: el fijado pasa a un contrato «fijable» (`punto_fijado()`, `se_puede_fijar()`, `alcance_fijado`, grupo `fijables`): sirve para enemigos y para el cristal drazgo; `Fijador.objetivo` y `Jugador.fijado` son `Node3D`.
- Tarea `t3-fases-vuelo`: cámara de duelo (`CamaraIso.duelo`, `foco_meta`). Con la cámara real no cabían los extremos con 0,4 / 0,4 / 0,2 y ×1,3: salió 0,35 / 0,45 / 0,2 y ×1,35.
