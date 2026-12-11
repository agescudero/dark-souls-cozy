# Progreso — fallo-memoria-materiales

## Pasos
- [x] 1. Reproductor y base — `juego/pruebas/guiones/recarga_efectos.gd`. La traza de una tirada fallida de `memoria`
  señalaba `Sonidos.salir` → `unload_current_scene`: el error sale al **descargar** la escena, no al recargarla.
- [x] 2. Hipótesis (8 tiradas cada una, encendiendo solo ese efecto con `--caso=`):

  | Caso | Tiradas con error |
  |---|---|
  | todos los efectos (base, 6 vueltas) | 8 de 8 |
  | H1: estrellas del caballero | 0 de 8 |
  | H2: brillo del canto | 0 de 8 |
  | H3: destello del caballero | **8 de 8** |
  | `memoria` antes del arreglo (medidas de la tarea `pasos`) | 7 de 52 |

- [x] 3. Arreglo — `juego/scripts/nucleo/efectos.gd`: `_superponer(mallas, mat)` pone el `material_overlay`, lo quita
  en `tree_exiting` de cada malla (una sola vez) y devuelve la función que lo quita al acabar el tween (y desconecta).
  Lo usan `destello` y `brillo`.
- [x] 4. Verificación:

  | Guion | Tiradas con error |
  |---|---|
  | `recarga_efectos` (6 vueltas) | 0 de 16 y 0 de 40 |
  | `memoria` | 0 de 40 |
  | `reinicio` | 0 de 16 |
  | `tutorial_reinicio` | 0 de 16 |

  Roturas a propósito:
  - sin conectar `tree_exiting`: 8 de 8 con el error (ya con 3 vueltas);
  - sin desconectar al acabar: falla «no deja conexiones colgadas» (56 → 112).

  `pruebas.bat`: TODO BIEN (dos veces).
- [x] 5. Docs — `docs/arquitectura.md` (regla 9 de memoria) y `juego/pruebas/LEEME.md` (fila del guion y nota del
  hallazgo).

## Decisiones técnicas tomadas al implementar
- El reproductor baja de 6 a 3 vueltas: recargar muchas veces favorece el otro fallo conocido, el cierre brusco al
  apagar (2 de 40 con 6 vueltas). Con 3 sigue cazando el error 8 de 8.
- `mejora-esqueletos` no creó el fallo: lo hizo frecuente. En `memoria`, tras la recarga, los esqueletos golpean al
  caballero, cada golpe enciende un destello de 0,2 s, y el cierre caía a veces dentro.
- Explicación probable: al descargar la escena, el material del efecto moría antes que la instancia de la malla en el
  servidor de render ficticio. Quitándolo al salir del árbol, la malla lo suelta mientras aún está viva.

## Problemas abiertos
- (ninguno)

## Última sesión
2026-12-10 — implementada y batería en verde. Siguiente paso: `/game-commit fallo-memoria-materiales`.
