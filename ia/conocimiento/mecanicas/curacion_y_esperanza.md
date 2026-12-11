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

## Reglas y números
| Regla | Valor | Dónde |
|---|---|---|
| Cura / coste | 4 rombos / 1 esperanza | `Curacion.CURA`, `Curacion.COSTE` |
| Gesto | clip `curar`, 17 fotogramas; cura en el 8 | `Curarse.FIN`, `Curarse.EFECTO` |
| Velocidad durante el gesto | 30 % | `Curarse.FACTOR_VEL` |
| Llamita: imán / recogida | 2,5 m / 0,6 m | `LlamaEsperanza.radio_iman`, `radio_recoger` |
| Llamita: espera antes del imán al aparecer | 0,8 s | `LlamaEsperanza.t_antes_iman` |

## Cómo está hecho
- `Curacion` (pura) decide; `Curarse` (componente) lleva el gesto; `EstadoJuego` guarda la esperanza
  (`sumar_esperanza()`, `gastar_esperanza()`, señal `esperanza_cambiada`) y `ContadorEsperanza` la escucha.
- `TutorialCombate.soltar_llamita()` crea llamitas.
- Archivos: [jugador](../estructura/jugador.md), [escenario_objetos](../estructura/escenario_objetos.md) (`LlamaEsperanza`),
  [interfaz](../estructura/interfaz.md), [nucleo](../estructura/nucleo.md).

## Pruebas
- Guion `curar`; unitarias `prueba_curacion`, `prueba_estado_juego`; guion `tutorial_combate1` (llamita).

## Relacionadas
- [memorial](memorial.md): descansar llena la vida sin tocar la esperanza. [interfaz_y_controles](interfaz_y_controles.md).

## Historia
- Tarea `curar-tutorial-esperanza-menus`: curarse, menús del mando (Start equipo, Back pausa).
