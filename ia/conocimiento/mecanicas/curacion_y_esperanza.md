# Curación y esperanza — mecánica

> La esperanza (llamitas blancas) como recurso para curarse. **Palabras clave:** curar, curarse, esperanza, llamita,
> rombos, Y, F, gesto, contador, «toc».

## Qué hace (para el jugador)
- **Llamitas de esperanza:** pequeñas llamas blancas que flotan; con el caballero cerca vuelan hacia él y se recogen
  (tintineo, luz blanca, vibración). En el tutorial las sueltan algunos esqueletos al morir. Lo blanco puro es solo de
  la esperanza.
- **Curarse** con Y (F en teclado; si hay un interactuable delante, Y interactúa): gasta 1 esperanza y cura 4 rombos
  (hoy, llena la vida). El gesto deja expuesto: se anda al 30 % y no se ataca, rueda, salta, corre ni alza la guardia.
  Un golpe antes del momento de la cura lo corta **sin gastar**.
- Con la vida llena o sin esperanza no hay gesto: un «toc» (y sin esperanza el contador parpadea).
- **Contador** arriba a la derecha, oculto hasta la primera llamita. La esperanza se conserva al morir y al pasar a la demo.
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
| Aviso «Cúrate»: con ≤ 2 rombos, una vez; dura 6 s | `Curacion.VIDA_AVISO`, `Interfaz.T_AVISO_CURAR`, `EstadoJuego.curar_visto` |

## Cómo está hecho
- `Curacion` (pura) decide; `Curarse` (componente) lleva el gesto; `EstadoJuego` guarda la esperanza
  (`sumar_esperanza()`, `gastar_esperanza()`, señal `esperanza_cambiada`) y `ContadorEsperanza` la escucha.
- `TutorialCombate.soltar_llamita()` crea llamitas.
- Archivos: [jugador](../estructura/jugador.md), [escenario_objetos](../estructura/escenario_objetos.md) (`LlamaEsperanza`),
  [interfaz](../estructura/interfaz.md), [nucleo](../estructura/nucleo.md).

## Pruebas
- Guion `curar` (también el aviso «Cúrate»); unitarias `prueba_curacion`, `prueba_estado_juego`; guion `tutorial_combate1` (llamita).

## Relacionadas
- [memorial](memorial.md): descansar llena la vida sin tocar la esperanza. [interfaz_y_controles](interfaz_y_controles.md).

## Historia
- Tarea `curar-tutorial-esperanza-menus`: curarse, menús del mando (Start equipo, Back pausa).
- Tarea `t2-emboscada`: aviso «Cúrate con Y» con poca vida, una vez.
