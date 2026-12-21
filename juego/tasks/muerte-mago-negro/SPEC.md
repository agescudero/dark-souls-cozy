# Muerte del mago negro: cámara que lo sigue y encogimiento visible

- **Tarea:** `muerte-mago-negro`
- **Estado:** implementada
- **Creada:** 2026-12-21 · **Última revisión:** 2026-12-21

## Petición original

> Hay que corregir algunas cosas en la secuencia de muerte del mago negro.
> Cuando muere y empieza a sufrir explosiones, la cámara no se centra en él, y suele quedar un poco fuera de plano. Llegado a este momento, la cámara debería dejarle a él en el centro, hasta que se complete la secuencia, y luego centrarse de nuevo en el caballero.
> Tras las detonaciones no veo que se esté usando la animación de muerte, en la que se encoge y se absorbe dentro de su sombrero, que ya teníamos hecha, debería acabar así, y solo entonces, el sombrero cae al suelo.

## Resumen

La derrota del mago (`DerrotaMago` + `MagoNegro.derrotar()`) enfoca un punto fijo a ras de suelo, mientras el mago vuela a 2,2 m y se desliza hacia él: queda arriba y medio fuera de plano. Se hace que la cámara **siga al mago en vivo** hasta que el sombrero toca el suelo, se quede un momento en el sombrero y vuelva al caballero. Además, el encogimiento dentro del sombrero (clip `derrota`, fotogramas 40–54, que ya existe) se hace visible con **cámara lenta 0,3×** durante esos fotogramas.

## Experiencia de juego buscada

Tras el último golpe: impactos y explosiones con el mago en el centro de la pantalla; después, en cámara lenta, se encoge y el sombrero se lo traga; luego el sombrero cae y rebota; una pausa de ~1 s mirándolo y la cámara vuelve suave al caballero (que puede ya inspeccionarlo).

## Alcance

- **Incluye:** seguimiento en vivo de la cámara; cámara lenta durante el encogimiento; pausa antes de volver al caballero; prueba nueva que lo mide.
- **No incluye:** cambiar el clip `derrota` ni regenerar `.glb` (descartado: «alargar el clip en Blender»); cambiar la explosión del fotograma 54 (se deja como está; Álvaro lo valora jugando); cambiar el reparto de llamitas, el sombrero inspeccionable ni los sellos.

## Diseño

**Diagnóstico (leído en el código):**
- `DerrotaMago.empezar()` llama `cam.enfocar(punto_caida, 0.5)`: el punto es del suelo (+0,45 m). El mago sale de 2,2 m de altura y su `y` no baja hasta el fotograma 54 (`MagoNegro.derrotar()`, tramo `f >= F_ULTIMA_EXPLOSION`), y en planta se desliza durante los fotogramas 0–40. Con zoom CERCA queda arriba del encuadre.
- El encogimiento es `F_TRAGA = 40` → `F_CAE = 54` (`arte/personajes/mago_negro/clips_mago_negro.py`): 14 fotogramas = 0,58 s en el aire, fuera de plano; la cámara lenta actual (0,3× durante 0,6 s reales) se gasta en los primeros ~4 fotogramas.

**Cambios:**
1. **Seguimiento:** `CamaraIso` gana `enfocar_nodo(nodo, duracion, desfase)`: igual que `enfocar`, pero `_enfoque` se recalcula cada fotograma desde la posición del nodo (+ desfase vertical). `DerrotaMago.empezar()` lo usa con el mago y un desfase que deje su cuerpo (no sus pies) en el centro (valor inicial: +0,7 m, ajustable); sigue al sombrero cuando el cuerpo se cambia por él (fotograma 84; el modelo del mago sigue siendo el mismo nodo, así que basta con seguir a `mago` hasta ese momento y luego al sombrero o su posición final).
2. **Cámara lenta del encogimiento:** `MagoNegro` emite una señal nueva `encogimiento_empieza` al llegar al fotograma 40. `DerrotaMago` la recibe y llama `Efectos.camara_lenta(arbol, 0.3, 14 / 24 / 0.3 ≈ 1,95 s reales)`; termina sola al llegar al 54 (es la regla de siempre: solo `Efectos` toca la escala de tiempo). La cámara lenta del golpe final se queda igual (0,6 s reales).
3. **Pausa y vuelta:** en el fotograma 84 (`_al_caer_el_sombrero`) el sombrero queda inspeccionable como hasta ahora (`bloqueo`, aviso, brillo, braseros, fin de invulnerabilidad del caballero); la cámara se queda **~1,0 s** sobre el sombrero y entonces hace `soltar_nivel`, zoom NORMAL y `volver_al_jugador(1,5)`.

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Altura del foco sobre el mago | +0,7 m | sí | `DerrotaMago` (`@export var altura_foco`) |
| Escala de tiempo del encogimiento | 0,3× (≈ 1,95 s reales) | sí | `DerrotaMago` (`escala_encoge`) |
| Pausa antes de volver al caballero | 1,0 s | sí | `DerrotaMago` (`t_pausa_sombrero`) |
| Resto (enfoque 0,5 s, vuelta 1,5 s, zoom CERCA) | sin cambios | sí | `DerrotaMago` |

### Casos límite

- **El caballero muere durante la secuencia:** hoy está invulnerable hasta el 84, no cambia. Muere durante la pausa de 1 s: reaparece en el memorial; la tarea pendiente de la pausa no debe volver a mover una cámara ya reiniciada (comprobar que el combate sigue en estado `DERROTA` y que sigue válida).
- **Pausa del juego:** el seguimiento va en `_process` de la cámara; la pausa de 1 s con `esperar()` (nunca `create_timer` directo).
- **Recarga con el jefe vencido** (`al_recargar`): no se reproduce la secuencia; sin cambios.
- **Zoom/fijado:** el seguimiento sustituye al foco del jugador con `peso_enfoque`, como ya hacía `enfocar`; el zoom sigue bloqueado hasta soltarlo.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Cuándo vuelve la cámara | Tras ~1 s mirando el sombrero | Al caer o al 84 sin pausa: no deja leer el resultado | Álvaro |
| Cómo se ve el encogimiento | Cámara lenta 0,3× durante los fotogramas 40–54 | Alargar el clip en Blender (regenerar `.glb`, tocar tiempos) | Álvaro |
| Explosión del fotograma 54 | Como está | Quitar humo / adelantarla; Álvaro valora jugando si tapa | Álvaro |
| Cámara sigue en vivo, no a un punto | Seguir al nodo mago | Subir el punto fijo a 2,2 m: el deslizamiento de 0–40 lo sacaría igualmente | Claude |
| Cuerpo en el centro | Foco +0,7 m | Foco a los pies: lo deja arriba | Claude |

## Impacto en lo existente

- `t3_derrota` (comprueba `cam.enfocando()`, nivel CERCA al principio y NORMAL tras el 84) debe ampliarse: la vuelta ahora llega ~1 s después del 84.
- Cámara lenta anidada: la del golpe final (0,6 s) acaba mucho antes del 40; no se solapan.
- Regla de código: solo `Efectos` toca la escala de tiempo (se cumple). Una sola variable de seguimiento en la cámara, sin `static var`.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/scripts/escenario/camara_iso.gd` | `enfocar_nodo()`; `_process` recalcula `_enfoque` si hay nodo; `volver_al_jugador`/`enfocar` lo sueltan |
| `juego/scripts/escenario/derrota_mago.gd` | `empezar()`, `_al_caer_el_sombrero()`, nuevos `@export`, cámara lenta del encogimiento |
| `juego/scripts/personajes/mago_negro.gd` | señal `encogimiento_empieza` en `derrotar()` (fotograma 40, constante `F_ENCOGE`) |
| `juego/pruebas/guiones/t3_derrota.gd` | mide centrado y cámara lenta (ver Criterios) |
| `ia/conocimiento/mecanicas/jefe_mago_negro.md` y `camara_y_fijado.md` | actualizar |

## Conocimiento

- **Leer para implementar:** `mecanicas/jefe_mago_negro.md` (sección Derrota), `mecanicas/camara_y_fijado.md`, `estructura/escenario_*.md` / `personajes.md` (dominios de `camara_iso`, `derrota_mago`, `mago_negro`).
- **Actualizar al terminar:** `jefe_mago_negro.md` (la derrota: cámara que sigue, cámara lenta del encogimiento, pausa de 1 s), `camara_y_fijado.md` (`enfocar_nodo`), y la ficha de estructura de `camara_iso` si lista funciones.
- **Corregido durante el refinado:** nada (las fichas coinciden con el código).

## Arte y sonido

No aplica: se usa el clip `derrota` tal cual (fotogramas 40–54 encogimiento, 54–66 caída del sombrero). Sin sonidos nuevos.

## Plan de implementación

1. `CamaraIso.enfocar_nodo()` + prueba unitaria/guion mínimo de que el encuadre sigue al nodo.
2. Señal `encogimiento_empieza` en `MagoNegro.derrotar()`.
3. `DerrotaMago`: seguimiento, cámara lenta del encogimiento, pausa de 1 s y vuelta.
4. Ampliar `t3_derrota`; romper el código a propósito (volver al punto fijo; quitar la señal) y ver fallar la prueba.
5. Capturas/GIF de la secuencia con el piloto para enseñar a Álvaro (mago centrado en 6, 22, 40, 54, 66).
6. `pruebas.bat cambios` en verde; actualizar el conocimiento.

## Criterios de aceptación

- [x] **CA1** — Del golpe final al fotograma 66, la proyección del mago en pantalla queda a menos de 15 % del alto del centro y dentro de plano · *guion `t3_derrota` (muestreo cada 6 fotogramas con `unproject_position`)*.
- [x] **CA2** — Durante los fotogramas 40–54, `Engine.time_scale` ≈ 0,3 y fuera de ellos vuelve a lo anterior · *guion `t3_derrota`*.
- [x] **CA3** — La cámara empieza a volver al caballero ≈ 1 s después del 84 y termina con zoom NORMAL libre y `peso_enfoque` 0 · *guion `t3_derrota`*.
- [ ] **CA4** — Al encogerse (fotograma 50) la escala del modelo es claramente menor que en el 40 · *guion `t3_derrota`*. (sin medida automática: la escala va en los huesos; se valida en capturas y jugando)
- [ ] **CA5** — Se ve bien: mago centrado, encogimiento legible, sombrero cae tras él · *captura/GIF y Álvaro jugando*.

## Pruebas

`t3_derrota` ampliado (CA1–CA4); `t3_sombrero` y `t3_recarga` deben seguir verdes. Validación rompiendo: dejar `enfocar(punto_caida)` y comprobar que CA1 falla; quitar la señal y comprobar que CA2 falla.

## Riesgos

- El 54 con humo puede seguir tapando el final; se valora en CA5 (si es así, se retoma la opción «sin humo»).
- `Engine.time_scale` 0,3 con guiones de prueba: ajustar los tiempos de espera del piloto (tiempo reloj, no de juego).

## Preguntas abiertas

- Ninguna.

## Historial

- 2026-12-21 — creada y aprobada por Álvaro.
- 2026-12-21 — implementada. CA1–CA3 cubiertas por `t3_derrota` (rotas a propósito y falladas); CA4 y CA5 las valida Álvaro jugando.
