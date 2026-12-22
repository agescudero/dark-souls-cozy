# Curación y esperanza — mecánica

> La esperanza (llamitas blancas) como recurso para curarse. **Palabras clave:** curar, curarse, esperanza, llamita,
> rombos, Y, F, gesto, contador, «toc».

## Qué hace (para el jugador)
- **Llamitas de esperanza:** pequeñas llamas blancas que flotan; con el caballero cerca vuelan hacia él y se recogen
  (tintineo, luz blanca, vibración). En el tutorial las sueltan a mano algunos esqueletos al morir; en la demo, los enemigos las sueltan al azar (ver «Sorteo»). Lo blanco puro es solo de
  la esperanza.
- **Curarse** con Y (F en teclado; si hay un interactuable delante, Y interactúa): gasta 1 esperanza y cura 4 rombos
  (hoy, llena la vida). El gesto deja expuesto: se anda al 30 % y no se ataca, rueda, salta, corre ni alza la guardia.
  Un golpe antes del momento de la cura lo corta **sin gastar**.
- Con la vida llena o sin esperanza no hay gesto: un «toc» (y sin esperanza el contador parpadea).
- **Dar esperanza:** al refugiado del árbol hueco se le ofrece 1 ([npc](npc.md)); es el único gasto que no es curarse.
- **Contador** arriba a la derecha, oculto hasta la primera llamita. **Al morir** la esperanza queda en un montón (llamita grande) donde se cayó y se reaparece con 1; recoger el montón la devuelve («Has recuperado la esperanza»), morir antes de recogerlo la pierde ([vida_muerte_reaparicion](vida_muerte_reaparicion.md)). Se conserva al pasar a la demo.
- **Aviso «Cúrate con Y»:** la primera vez en toda la partida que quedan 2 rombos o menos (en cualquier zona), sale abajo 6 s
  (se quita al curarse). Dice «Cúrate con Y. Necesitas esperanza»: quien pierde vida antes de tener llamitas sabe por qué Y no cura. «Reiniciar» lo rearma.

## Reglas y números
| Regla | Valor | Dónde |
|---|---|---|
| Cura / coste | 4 rombos / 1 esperanza | `Curacion.CURA`, `Curacion.COSTE` |
| Gesto | clip `curar`, 17 fotogramas; cura en el 8 | `Curarse.FIN`, `Curarse.EFECTO` |
| Velocidad durante el gesto | 30 % | `Curarse.FACTOR_VEL` |
| Llamita: imán / recogida | 2,5 m / 0,6 m | `LlamaEsperanza.radio_iman`, `radio_recoger` |
| Llamita: espera antes del imán al aparecer | 0,8 s | `LlamaEsperanza.t_antes_iman` |
| Montón de la muerte | llamita ×1,7 con luz grande, sin espera, valor = lo llevado; al reaparecer se tiene 1 | `LlamaEsperanza.soltar_monton()`, `MontonEsperanza`, `ReglasReinicio` |
| Aviso «Cúrate»: con ≤ 2 rombos, una vez; dura 6 s | `Curacion.VIDA_AVISO`, `Interfaz.T_AVISO_CURAR`, `EstadoJuego.curar_visto` |

## Cómo está hecho
- `Curacion` (pura) decide; `Curarse` (componente) lleva el gesto; `EstadoJuego` guarda la esperanza
  (`sumar_esperanza()`, `gastar_esperanza()`, señal `esperanza_cambiada`) y `ContadorEsperanza` la escucha.
- `LlamaEsperanza.soltar()` crea llamitas (`TutorialCombate.soltar_llamita()` la envuelve con sus coordenadas).
- El mensaje de la primera llamita (`esperanza_01`, una vez: `EstadoJuego.esperanza_vista`) lo saca `Interfaz._al_cambiar_esperanza()`,
  en el tutorial y en la demo.
- Archivos: [jugador](../estructura/jugador.md), [escenario_objetos](../estructura/escenario_objetos.md) (`LlamaEsperanza`),
  [interfaz](../estructura/interfaz.md), [nucleo](../estructura/nucleo.md).

## Sorteo de esperanza al morir (tarea `esperanza-enemigos`)
- Cada enemigo con `suelta_esperanza = true` sortea al morir (golpe, daño a través del escudo o caída al vacío), también si ya
  había muerto y lo revivieron. Las muertes de guion (`morir_ya()`) ni sortean ni cuentan. Hay premio si `tirada < prob_esperanza`,
  si es `jefe` (siempre) o si ya van 4 muertes seguidas sin premio (seguro); con premio el contador vuelve a 0, sin él suma 1.
- El sorteo es síncrono en `Enemigo._morir()`: con varias muertes a la vez (bola de fuego) cada una ve el contador que dejó la
  anterior. La llamita aparece cuando el cuerpo ha parado (≥ 0,8 s, como mucho 2,5 s), en el suelo bajo el cuerpo (también
  sobre un pilar) o, si cayó a un foso o al vacío, en el punto pisable más cercano (suelo, ≥ 0,3 m del borde, sin veto de `suelo_seguro`).
- Activo en los 13 enemigos de la demo; apagado en el tutorial (sus llamitas fijas siguen a mano; el tramo 3 lo encenderá en su sala).
  El piloto lo apaga en todos los guiones (azar); `esperanza_enemigos` lo enciende.

| Regla | Valor | Dónde |
|---|---|---|
| Probabilidad: sin escudo / con escudo / arquero / mago / jefe | 25 % / 30 % / 30 % / 50 % / 100 % | `Enemigo.prob_esperanza` en cada escena; `jefe` |
| Muertes sin premio antes del seguro | 4 | `SorteoEsperanza.MAX_SIN_PREMIO` |
| Contador (global; solo «Reiniciar» lo pone a 0) | 0 | `EstadoJuego.muertes_sin_esperanza` |
| Valor de la llamita / la de un jefe | 1 / 3 | `Enemigo.cantidad_esperanza`, `cantidad_esperanza_jefe` |
| Espera hasta aparecer: mínima / máxima | 0,8 s / 2,5 s | `AparicionEsperanza.ESPERA_MIN`, `ESPERA_MAX` |
| Margen al borde / radio de búsqueda | 0,3 m / 8 m | `AparicionEsperanza.MARGEN_BORDE`, `RADIO_BUSQUEDA` |
| Llamita grande (jefe): escala, luz | ×1,7; 5 m / 1,8 | `LlamaEsperanza.ESCALA_GRANDE`, `ALCANCE_GRANDE`, `ENERGIA_GRANDE` |

Con un solo tipo, el seguro sube la tasa real a ≈ 33 % (base 25 %), ≈ 36 % (30 %) y ≈ 52 % (50 %). Desde el pie de un pilar el
imán no coge una llamita que está arriba: hay que subir.

## Pruebas
- Unitarias `prueba_estado`; guion `esperanza_enemigos`.
- Guion `curar` (también el aviso «Cúrate»); unitarias `prueba_equipo_y_curas`, `prueba_estado`; guion `tutorial_combate1` (llamita).

## Relacionadas
- [memorial](memorial.md): descansar llena la vida sin tocar la esperanza. [interfaz_y_controles](interfaz_y_controles.md).

## Historia
- Tarea `t5-refugiado`: se puede dar 1 de esperanza al niño del tramo 5.
- Tarea `curar-tutorial-esperanza-menus`: curarse, menús del mando (Start equipo, Back pausa).
- Tarea `t2-emboscada`: aviso «Cúrate con Y» con poca vida, una vez.
- Tarea `esperanza-enemigos`: los enemigos de la demo sueltan esperanza al morir (sorteo con seguro); el mensaje de la primera llamita pasa a `Interfaz`.
- Tarea `t3-derrota-sombrero`: el farolillo del mago negro suelta dos llamitas de valor 1 al caballero (`volar_a`, 1,8 s) y la tercera vuelve a la pila; la derrota no sortea ([jefe_mago_negro](jefe_mago_negro.md)).
- Tarea `t3-ritual-fase1`: los nueve esqueletos del mago negro sortean esperanza al morir y de nuevo tras resucitar (`suelta_esperanza`, 0,25–0,5 según tipo).
- Tarea `muerte-souls`: la esperanza ya no se conserva al morir: queda en un montón y se reaparece con 1.
- Tarea `vista-arcana`: una llamita fija (valor 1) sobre el altar del oratorio arcano de la cámara de la llama; solo existe con la túnica puesta ([vista_arcana](vista_arcana.md)).
