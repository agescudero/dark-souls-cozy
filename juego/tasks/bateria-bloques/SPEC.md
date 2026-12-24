# Batería de pruebas por bloques

- **Tarea:** `bateria-bloques`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-23 · **Última revisión:** 2026-12-23
- **Depende de:** `bateria-estable` fusionada en `main`. No empezar antes (tocan los mismos archivos).

## Petición original

> Las pruebas se han vuelto a ir de control, y no sé bien qué solucion darle. Propongo esto: Dividirlas por bloques y
> subloques, y que solo se lancen, para cada tarea, los subloques que sean relevantes. Por ejemplo, si estamos jugando
> la parte del terraplen, no tiene sentido correr las pruebas del tutorial (salvo que se toque alguna mecánica
> retroactivamente).

## Resumen

Cada tarea pasa solo las unitarias, un bloque fijo de «humo», los bloques que declare su SPEC y los guiones que pida
el mapa de cobertura. La batería completa solo se lanza cuando Álvaro la pide expresamente.

## Experiencia de juego buscada

No aplica: la tarea no se nota al jugar.

## Alcance

- **Incluye:** bloques en `cobertura.txt`; quitar la caída a batería completa de `cambios`; unitarias que obligan a
  mantener el mapa; volver a medir los tiempos; procedimientos y documentación.
- **No incluye:** acelerar guiones ni arreglar intermitencias (`bateria-estable`); borrar o recortar comprobaciones;
  cambiar el código del juego; los manuales (`extra`).

## Medidas del refinado (2026-12-23)

Completa en `main` 57b62e6, en tiempo real, sin otras baterías (solo el editor abierto): **1170 s, 74 guiones,
0 fallos**; 4456 s sumando guiones. Informe: `recursos/tiempos-2026-12-23.txt`.

- Más lentos: `t5_recorrido` 355 s, `t5_limites` 285, `t2_limites` 133, `t4_sala_sello` 127, `t5_troncos` 126.
- Los 19 guiones `t5_*`: ≈ 39 % del total.
- De las últimas 30 tareas fusionadas (hasta `t5-refugiado`), `cambios` habría lanzado la completa en 27. Causas:
  `sonidos.gd` (11 tareas), `estado_juego.gd` (9), sombreadores (8), `jugador.gd` (7), `enemigo.gd` (5).

## Diseño

**Qué pasa `pruebas.bat cambios [bloque…]`:** unitarias + `humo` + los bloques nombrados + los guiones de las filas
de `cobertura.txt` que encajen con lo cambiado. **Nunca cae a la completa.** Sin cambios que se jueguen (solo
documentación, datos o unitarias) y sin bloques nombrados, solo unitarias, como hoy.

- **Archivo compartido** (filas que hoy son `*`): pasa a `humo`. La zona en la que se trabaja la ponen los demás
  archivos cambiados y los bloques del SPEC.
- **Archivo de `juego/` sin fila:** pasa `humo` y `prueba_salud` falla pidiendo la fila.
- **Mecánica cambiada a propósito** (salto, daño, cámara…): su SPEC nombra los bloques de todo lo que afecta hacia
  atrás.
- **`pruebas.bat <bloque>…`** lanza esos bloques sin mirar cambios. `pruebas.bat` a secas sigue siendo la completa.

Los bloques se definen en `juego/pruebas/cobertura.txt` con líneas `@nombre = guion guion…`; las filas pueden citar
guiones o `@bloques`. Todo guion normal está en exactamente un bloque (además, puede estar en `humo`).

| Bloque | Guiones |
|---|---|
| `humo` | combate, equipo, tutorial_combate1, t2_emboscada, t3_ritual, t5_tablones (≈ 220 s sumados) |
| `combate` | combate, contraparry, bloqueo_fuego, arquero, arena, caida, carrera, fijar_cristal, sigilo |
| `equipo` | equipo, funda, atuendo_rapido, curar, foso |
| `partida` | ajustes, reinicio, memoria, recarga_efectos, muerte_souls, esperanza_enemigos |
| `demo` | zonas, poblado, poblado_rume, muestra_drazgo |
| `t1` | tutorial_inicio, tutorial_combate1, tutorial_ruinas, tutorial_muerte, tutorial_memorial, tutorial_decorado, tutorial_avance |
| `t2.santuario` | t2_limites, t2_emboscada, t2_muerte_plaza, t2_salvas, t2_galeria |
| `t2.foso` | t2_foso_cinematica, t2_foso_devolver, t2_foso_muerte, t2_foso_caida |
| `t3` | t3_ritual, t3_fase1, t3_fase2, t3_fase4, t3_resurreccion, t3_muerte_jefe, t3_derrota, t3_sombrero, t3_recarga, t3_limites, t4_cristal_pila |
| `t4` | t4_recorrido, t4_limites, t4_sala_sello, vista_arcana |
| `t5.mapa` | t5_recorrido, t5_limites |
| `t5.muro` | t5_muro_estocada, t5_muro_fuego, t5_muro_tronco, t5_muro_senda |
| `t5.terraplen` | t5_terraplen, t5_troncos |
| `t5.zarzal` | t5_vado, t5_zarzas, t5_tablones, t5_refugiado |
| `t5.vigia` | t5_cornisa, t5_vigia |
| `t5.explanada` | t5_ejercito_espada, t5_ejercito_fuego, t5_ejercito_memorial, t5_memorial, t5_isla |

Si al implementar hay guiones nuevos, van al bloque de su zona.

Estimación para el terraplén (`humo` + `t5.terraplen`), con los tiempos de arriba y 4 a la vez: ≈ 2 min; con
`t5.mapa`, ≈ 6 min. `bateria-estable` debería bajar ambas.

### Casos límite

- Nombre de bloque que no existe: la tirada falla diciendo los que hay (no se ignora en silencio).
- Fila que cita un bloque o guion inexistente: falla `prueba_salud`.
- Traer `main` a la rama: `cambios` compara desde la base común, así que solo cuenta lo de la tarea; tras resolver
  conflictos se pasa lo mismo.
- Un fallo que aparece en la completa y no en los bloques: se arregla y se añade la fila o el bloque que lo habría
  lanzado.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Archivo compartido | Bloque de la zona + humo | Seguir pasando todo para `jugador` y `enemigo` | Álvaro |
| Batería completa | Solo a petición expresa de Álvaro | Al cerrar un tramo; en segundo plano tras fusionar; en cada fusión | Álvaro |
| Orden | `bateria-estable` primero | Bloques primero; una sola tarea | Álvaro |
| `t5_recorrido` y `t5_limites` | Bloque aparte `t5.mapa` | Meterlos en cada bloque de t5: son los dos más lentos | Claude |
| Formato | Bloques dentro de `cobertura.txt` | Carpetas por bloque: obligaría a mover 74 archivos | Claude |

## Impacto en lo existente

- Cambia la regla de `CLAUDE.md` («la completa al fusionar una tarea en `main`») y la de «`cambios` cae a completa».
- El presupuesto de 10 min de la completa y la regla de no crear guiones nuevos siguen igual.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/pruebas/cobertura.txt` | bloques `@…`; las filas `*` pasan a `@humo` |
| `juego/pruebas/seleccion.gd` | `leer`, `elegir` (bloques, sin completa), `huecos` |
| `juego/pruebas/ejecutar.gd` | `_process` y `_guiones_de_los_cambios`: aceptar nombres de bloque |
| `juego/pruebas/unitarias/prueba_salud.gd` | comprobaciones del mapa y de `seleccion.gd` |
| `CLAUDE.md` | «Batería de pruebas», protocolo y tabla de comandos |
| `ia/comandos/game-commit.md`, `game-implement.md`, `game-refine.md`, `plantilla_spec.md` | sin completa automática; el SPEC declara sus bloques |
| `juego/pruebas/LEEME.md`, `docs/arquitectura.md` (regla de la batería) | lo mismo |

## Conocimiento

- **Leer para implementar:** `ia/conocimiento/estructura/pruebas.md`.
- **Actualizar al terminar:** `pruebas.md` (bloques, cómo se lanza, cuándo va la completa).
- **Corregido durante el refinado:** `pruebas.md` decía que la completa tarda ≈ 10 min; hoy tarda ≈ 20.

## Arte y sonido

No aplica.

## Plan de implementación

1. Comprobar que `bateria-estable` está en `main`; si no, parar.
2. Bloques en `cobertura.txt` y su lectura en `seleccion.gd`, con unitarias.
3. `ejecutar.gd`: bloques por nombre; `cambios` sin caída a completa; `*` → `@humo`.
4. Procedimientos y documentación.
5. Medir cada bloque por separado (`pruebas.bat <bloque>`) y anotarlo en `PROGRESO.md` y `pruebas.md`.

## Criterios de aceptación

- [x] **CA1** — Cambiar solo `sonidos.gd` lanza `humo`, no la completa. · unitaria en `prueba_salud.gd`
- [x] **CA2** — `cambios t5.terraplen` tarda ≤ 3 min. · *última línea de `resultado.txt`*
- [x] **CA3** — Un archivo de `juego/` sin fila hace fallar `prueba_salud`. · unitaria
- [x] **CA4** — Todo guion normal está en exactamente un bloque de zona o mecánica. · unitaria
- [x] **CA5** — Ningún procedimiento ni `CLAUDE.md` manda pasar la completa sin que Álvaro lo pida. · *búsqueda de
  `pruebas.bat` en `ia/`, `docs/`, `CLAUDE.md`*
- [x] **CA6** — Ninguna comprobación desaparece. · *`git diff` de `juego/pruebas/guiones/` vacío*

## Pruebas

En `prueba_salud.gd`. Se rompe cada una a propósito: volver a poner `*` = todo (CA1), dejar un archivo sin fila
(CA3), quitar un guion de su bloque (CA4), nombrar un bloque inventado.

La implementación cambia solo la batería: se valida con las unitarias y los bloques. La completa, solo si Álvaro la
pide.

## Riesgos

- Sin completa periódica, un fallo en una zona antigua puede tardar muchas tareas en verse y costará más localizarlo.
  Álvaro lo asume: la pide cuando quiera.
- Los guiones manuales quedan como están.

## Preguntas abiertas

- Ninguna.

## Historial

- 2026-12-23 — creada.
- 2026-12-23 — aprobada por Álvaro.
- 2026-12-24 — implementada. Los bloques de mecánica se llaman `mec.combate`, `mec.equipo` y `mec.partida`
  (`combate` y `equipo` chocaban con guiones del mismo nombre). `cambios t5.terraplen`: 101 s, 0 fallos (CA2).
