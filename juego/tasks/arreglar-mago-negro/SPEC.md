# Arreglar las resurrecciones del mago negro (cuenta propia por esqueleto)

- **Tarea:** `arreglar-mago-negro`
- **Estado:** implementada
- **Creada:** 2026-12-20 · **Última revisión:** 2026-12-20

## Petición original

> Ahora mismo, las resurrecciones del mago negro a los esqueletos ocurren todas de golpe. La idea es que cada esqueleto tenga su propia cuenta de resurrección. El mago negro no puede resucitar a un esqueleto hasta que haya pasado su tiempo de resurrección, y cada esqueleto tiene el suyo. Si el mago negro recibe un golpe, todas las cuentas se reinician.

## Resumen

Hoy cada caído ya tiene su cuenta, pero todas duran lo mismo (10 s en la fase 1, 16 s en la 4). Por eso los que caen juntos se alzan juntos, y herir al mago, que pone todas las cuentas a 0, los alza a todos a la vez. Cada caída sortea ahora **su propia duración** de resurrección. Las cuentas siguen siendo independientes y herir al jefe sigue poniéndolas a 0, pero como cada una dura distinto, los esqueletos se alzan escalonados.

## Experiencia de juego buscada

Las resurrecciones llegan una a una, en tandas pequeñas y desiguales, no en oleada. El jugador puede priorizar y limpiar a los que se alzan antes. Herir al mago sigue siendo la forma de ganar tiempo, pero ya no «sincroniza» a todos.

## Alcance

- **Incluye:** duración de resurrección sorteada por esqueleto en cada caída; hilo y huesos derivados de esa duración; escala ×1,6 en la fase 4; pruebas.
- **No incluye:** el alzado de los nueve en el corro al entrar en la fase 4 (`alzar_en_corro`), que sigue siendo simultáneo y es un momento de guion. Tampoco cambia el aviso «ve a por él», ni la vida o el daño del jefe.

## Diseño

Reglas:
1. Al caer un lacayo (`_al_morir`) se sortea su duración total `T` entre `t_min` y `t_max`. En la fase 4 se multiplica por `factor_f4`.
2. Su cuenta corre desde la caída. No se alza antes de `T`.
3. El hilo violeta sale en `T − 1,5 s` (el `t_alzarse` actual de 1,5 s no cambia) y el montón de huesos aparece cuando se ha cumplido el 60 % de `T`.
4. Herir al jefe (`herir_jefe`) pone **todas las cuentas a 0** y rompe los hilos. **Conservan la duración ya sorteada**, solo se reinicia el reloj. Se sortea otra vez solo cuando cae de nuevo.
5. Pausa, vaciado y cambios de fase se comportan como hoy.

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Duración mínima (fase 1) | 6 s | sí | `LacayosMago.t_en_pie_min` (`@export`) |
| Duración máxima (fase 1) | 14 s | sí | `LacayosMago.t_en_pie_max` |
| Factor de la fase 4 | ×1,6 | sí | `LacayosMago.factor_f4` (sustituye a `t_en_pie_f4`, `t_hilo_f4` y `t_huesos_f4`) |
| Hueco entre hilo y en pie | 1,5 s | sí | `LacayosMago.t_hilo_antes` (sustituye a `t_hilo`) |
| Huesos | 60 % de `T` | sí | `LacayosMago.fraccion_huesos` (sustituye a `t_huesos`) |

### Casos límite

- Dos esqueletos que caen a la vez pueden sortear casi lo mismo. Es aceptable, pero el sorteo evita que dos caídas de la misma tanda tengan una diferencia de menos de 1 s: si la nueva queda a menos de 1 s de otra cuenta activa, se desplaza +1 s (máximo `t_max`, y si no cabe, se deja tal cual).
- Muerte del caballero, desmoronar todos, cambio de fase y `alzar_en_corro`: igual que hoy (`vaciar`, `pausar`).
- Un esqueleto que cae por segunda vez sortea una duración nueva.
- Si un esqueleto cae con el combate inactivo (`activo` falso) no se crea cuenta, como hoy.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Origen del tiempo | Sorteado en cada caída | Fijo por esqueleto (más legible) y por tipo (escalona menos) | Álvaro |
| Hilo | Solo cambia el total; el hilo sale 1,5 s antes de alzarse | Escalar todo el proceso | Álvaro |
| Fase 4 | `alzar_en_corro` sigue en bloque | Alzarlos escalonados | Álvaro |
| Fase 4 más lenta | Duraciones ×1,6 (la proporción actual 16/10) | Mismos tiempos en todas las fases | Álvaro |
| Rango 6–14 s | Cubre la media actual (10 s) con dispersión suficiente | — | Claude (ajustable) |
| Herir al jefe conserva la duración | Es solo un reinicio del reloj, como pide la petición | Volver a sortear al herir | Claude |
| Separación mínima de 1 s | Evita que dos caídas casi simultáneas se alcen a la vez | Sin separación: puede salir casi a la vez | Claude |

## Impacto en lo existente

- `CuentasResurreccion.t_en_pie` y `t_hilo` pasan de globales a por id (`alta(id, total, hilo_antes)`); `prueba_cuentas_resurreccion` y `t3_resurreccion` asumen 10 s y 8,5 s y se adaptan.
- `lacayos_mago.gd`: `empezar()` deja de fijar tiempos globales y las `@export` `t_en_pie`, `t_hilo`, `t_huesos` y sus `_f4` se sustituyen por los parámetros de arriba. `Enemigo.t_alzarse` pasa a ser fijo (1,5 s).
- `progreso()` se sigue normalizando por la duración propia, así el anillo del suelo funciona igual.
- Ficha `jefe_mago_negro.md` (texto de «Resurrección», «Fase 4») y sus líneas de `personajes.md` y `escenario_tramos.md`.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/scripts/personajes/cuentas_resurreccion.gd` | `alta(id, total, hilo_antes)`, duración por id, `progreso` y `avanzar` con la duración propia |
| `juego/scripts/escenario/lacayos_mago.gd` | `_al_morir` (sorteo), `empezar` (fase 1 o 4), `_physics_process` (huesos por fracción), parámetros |
| `juego/pruebas/unitarias/prueba_cuentas_resurreccion.gd` | duraciones distintas por id, herir conserva la duración |
| `juego/pruebas/` guion `t3_resurreccion` (y `t3_fase4` si asume 16 s) | Tiempos escalonados |

## Conocimiento

- **Leer para implementar:** `mecanicas/jefe_mago_negro.md`, `estructura/personajes.md` (`CuentasResurreccion`), `estructura/escenario_tramos.md` (líneas 149 y 167), `estructura/pruebas.md`.
- **Actualizar al terminar:** `jefe_mago_negro.md` (resurrección: duración propia 6–14 s; fase 4 ×1,6), `personajes.md`, `escenario_tramos.md`, `pruebas.md`.
- **Corregido durante el refinado:** nada.

## Arte y sonido

No aplica.

## Plan de implementación

1. `CuentasResurreccion`: duración por id con valores por defecto compatibles; prueba unitaria nueva.
2. `LacayosMago`: sortear en `_al_morir`, parámetros nuevos y huesos por fracción; quitar los `_f4`.
3. Adaptar `t3_resurreccion` y `t3_fase4`.
4. Actualizar el conocimiento.
5. `pruebas.bat cambios` en verde.

## Criterios de aceptación

- [x] **CA1** — Dos esqueletos caídos a la vez con duraciones distintas se alzan en momentos distintos. · *Unitaria* `prueba_cuentas_resurreccion`.
- [x] **CA2** — Ninguno se alza antes de su duración, y el hilo sale 1,5 s antes. · *Unitaria.*
- [x] **CA3** — Herir al jefe pone todas las cuentas a 0 conservando cada duración, y se alzan escalonados. · *Unitaria* y guion `t3_resurreccion`.
- [x] **CA4** — Las duraciones sorteadas están en [6, 14] s en la fase 1 y [9,6, 22,4] s en la 4. · *Unitaria* con generador fijado.
- [x] **CA5** — Tras `alzar_en_corro` siguen alzándose los nueve a la vez. · *Guion* `t3_fase4`.
- [ ] **CA6** — Se siente escalonado y justo. · *Lo valida Álvaro jugando.*

## Pruebas

Unitarias y guiones de arriba. Se validan rompiendo a propósito: duración global para todos y herir al jefe que vuelva a sortear.

## Riesgos

- Una duración corta (6 s) con el hilo y los huesos puede quedarse sin tiempo de verse. Es el motivo de la fracción del 60 %.
- Los guiones asumen tiempos fijos y pueden hacerse inestables: el generador debe poder fijarse.

## Preguntas abiertas

- Ninguna.

## Historial

- 2026-12-20 — creada.
- 2026-12-20 — implementada (pruebas en verde; CA6 pendiente de Álvaro).
