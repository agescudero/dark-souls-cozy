# La cámara se queda colgada en el Descenso al cambiar de equipo

- **Tarea:** `error-cambio-equipo`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-27 · **Última revisión:** 2026-12-27

## Petición original

> Error grave en el descenso de los caidos. Al cambiar de equipo (suele pasar avanzando un poco en la zona), el alter ego
> se queda como en otra zona, bajo tierra, y se rompe la partida. Si mueres, al resucitar también pasan cosas raras,
> aunque a veces se recupera.

## Resumen

No se mueve el caballero: se queda desplazada la cámara. El asomo de la primera vez de la vista arcana (hacia el
oratorio de la cámara del mago) se dispara desde cualquier sitio, y su vuelta la programa un nodo de un tramo que,
lejos, está dormido. Se arregla para que solo ocurra en la cámara del mago, vuelva siempre y reaparecer la suelte.

## Experiencia de juego buscada

Cambiar de atuendo lejos de la cámara del mago no mueve la cámara nunca. Dentro de ella, igual que hoy: la primera vez se
asoma al oratorio (peso 0,35, ida 0,8 s, 2,5 s en total, vuelta 1,0 s) sin quitar el control. Al reaparecer, la cámara
está siempre sobre el caballero.

## Alcance

- **Incluye:** las tres medidas del apartado «Diseño» y sus comprobaciones.
- **No incluye:** cambiar el aspecto del asomo, la mecánica de la vista arcana, la activación de tramos ni el menú
  «Avanzar» (su estado de partida se queda como está).

## Diseño

### Diagnóstico (confirmado al implementar: peso 0,35 y foco a 35 m)

1. `ArcanoCamara` (hijo del tramo 3) escucha `revelado_por_primera_vez` y llama a `_derivar_camara()`. Las señales
   llegan aunque el tramo esté dormido (`ActivacionTramos`, `PROCESS_MODE_DISABLED`).
2. `_derivar_camara()` hace `CamaraIso.enfocar(oratorio, 0.8, 0.35)` y luego `await esperar(2.5)` para volver.
   `ArcanoCamara.esperar()` es un tween **de ese nodo**: con el tramo dormido no avanza, así que `volver_al_jugador()`
   no se llama. El tween de la ida es de la cámara y sí avanza: `peso_enfoque` se queda en 0,35.
3. El foco queda al 35 % del camino entre el caballero y el oratorio (mundo ≈ (219, 10, −53)); el Descenso está en z de
   −295 a −105, o sea decenas de metros de desvío.
4. `saltar_a_objetivo()` (reaparecer) no toca `peso_enfoque`: morir no lo arregla. Si el caballero o el foco quedan a
   menos de 45 m del tramo 3, este despierta, el tween acaba y «se recupera».
5. Con «Avanzar» → Descenso, Ejército, Vado o Muro, `aplicar_avance()` (aplazado) pone la túnica antes de que el
   `ConjuntoArcano` haya enlazado con el jugador: `vista_arcana_vista` queda en falso y el primer cambio
   caballero → hechicero dispara el asomo. Álvaro confirma que le pasó llegando con «Avanzar». Jugando seguido, el primer
   asomo se gasta en la propia cámara (hace falta la túnica para romper el cristal de la pila).

### Arreglo

1. **El asomo solo en la cámara del mago:** `ArcanoCamara._derivar_camara()` no hace nada si el caballero no está en la
   cámara (`MapaCamara.zona_en()` de su posición local al tramo, como `CristalPila._process`). La marca
   `vista_arcana_vista` se gasta igual (se pone en `ConjuntoArcano`, sin cambios).
2. **La vuelta la programa la cámara:** método nuevo en `CamaraIso` (p. ej. `asomar(punto, ida, peso, total, vuelta)`)
   que encadena ida, espera y vuelta en el tween `_t_enfoque`. `ArcanoCamara` deja de usar `await esperar()` para esto
   (si `esperar()` queda sin uso, se borra). Efecto añadido: si otra cinemática enfoca durante el asomo, mata el tween y
   el asomo ya no le quita la cámara a los 2,5 s.
3. **Red de seguridad al reaparecer:** método en `CamaraIso` que suelta el enfoque al instante (mata `_t_enfoque`,
   `_nodo_enfoque = null`, `peso_enfoque = 0`); `Jugador._reaparecer()` lo llama junto a `saltar_a_objetivo()`, con la
   pantalla en negro y **antes** de emitir `reaparecio` (quien quiera encuadrar después sigue pudiendo). Vale para morir
   y para caer al vacío.

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Zona del asomo | `MapaCamara.zona_en() != &""` | sí | `ArcanoCamara._derivar_camara()` |
| Peso, ida, total, vuelta | 0,35 · 0,8 s · 2,5 s · 1,0 s (sin cambios) | sí | `ArcanoCamara.deriva_*` |

### Casos límite

- Cambio de vestimenta desde el menú de equipo: mismo camino (`equipo_cambiado`), mismo resultado.
- Morir durante el asomo: reaparecer suelta la cámara y el tween muerto no la vuelve a mover.
- Abrir el menú de equipo o la pausa a mitad del asomo: se comporta como hoy.
- `derivas` solo cuenta los asomos que de verdad ocurren.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Cuándo asomarse | Solo en la cámara del mago | Quitar el asomo: Álvaro quiere conservarlo | Álvaro |
| Marca si no toca asomarse | Se gasta | Dejarlo pendiente: obliga a cambiar `ConjuntoArcano` para quien ya ha pasado de largo | Claude |
| Vuelta del asomo | Tween de la cámara | Excluir el tramo 3 del sueño: cuesta rendimiento | Claude |
| Marcar `vista_arcana_vista` en «Avanzar» | No | Con la regla de zona ya no hace falta | Claude |

## Impacto en lo existente

Ninguna mecánica cambia salvo el asomo. `reaparecio` lo escuchan `encuentro_vado`, `tramo_ruinas_magos` y la muestra del
mago; soltar el enfoque antes de emitirla no les afecta.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/scripts/escenario/arcano_camara.gd` | `_derivar_camara()`: regla de zona y asomo de la cámara; `esperar()` si queda sin uso |
| `juego/scripts/escenario/camara_iso.gd` | asomo con vuelta propia; soltar el enfoque al instante |
| `juego/scripts/personajes/jugador.gd` | `_reaparecer()`: soltar el enfoque |
| `juego/pruebas/guiones/t5_isla.gd` | comprobaciones nuevas (ver «Pruebas») |
| `juego/pruebas/cobertura.txt` | añadir `t5_isla` a la fila de `arcano_camara` |

## Conocimiento

- **Leer para implementar:** `mecanicas/vista_arcana.md`, `mecanicas/camara_y_fijado.md`, `estructura/pruebas.md`.
- **Actualizar al terminar:** `vista_arcana.md` (el asomo solo en la cámara; historia), `camara_y_fijado.md` (asomo con
  vuelta propia; reaparecer suelta el enfoque) y la lección: **lo que afecte a algo global (cámara, ambiente) no puede
  depender de un tween de un nodo de un tramo, que puede estar dormido**.
- **Corregido durante el refinado:** `vista_arcana.md`, líneas duplicadas en «Montar otra vista en otra zona».

## Arte y sonido

No aplica.

## Coste de rendimiento

No aplica (sin arte ni niveles).

## Plan de implementación

1. **Reproducir primero:** escribir las comprobaciones en `t5_isla` y verlas fallar con el código actual. **Si pasan, el
   diagnóstico está mal: parar y contárselo a Álvaro.**
2. Regla de zona y vuelta del asomo en la cámara.
3. Soltar el enfoque al reaparecer.
4. Fila de `cobertura.txt`, conocimiento y batería por bloques.

## Criterios de aceptación

- [x] **CA1** — Con la vista de la cámara del mago activa, `vista_arcana_vista` en falso, el caballero en el Descenso y el
  tramo 3 dormido, cambiar a hechicero deja `peso_enfoque` en 0 (a los 0,5 s y a los 4 s). · guion `t5_isla`
- [x] **CA2** — Reaparecer con un enfoque puesto (forzado con `enfocar(punto lejano, 0.1, 0.35)`) deja `peso_enfoque` en 0
  y el foco sobre el caballero. · guion `t5_isla`
- [x] **CA3** — En la cámara del mago el asomo sigue igual: ocurre una vez, sin quitar el control, y vuelve. · guion
  `vista_arcana`
- [x] **CA4** — Álvaro: «Avanzar» → Descenso, caballero ↔ hechicero varias veces avanzando por la zona, y morir: la
  cámara no se desvía. · Álvaro jugando

## Pruebas

**Bloques:** `pruebas.bat cambios t4 t5.explanada mec.partida`.

Se rompe a propósito: quitando la regla de zona (cae CA1) y quitando la suelta al reaparecer (cae CA2).

## Riesgos

- «Cosas raras al resucitar» se explica por la cámara colgada. Si tras el arreglo Álvaro ve otra cosa (enemigos,
  posición del caballero), es otra tarea.

## Preguntas abiertas

- (Ninguna.)

## Historial

- 2026-12-27 — creada y aprobada por Álvaro.
- 2026-12-27 — implementada. CA1 y CA2 en `t5_isla` (fallaban antes del arreglo y al romper cada protección); CA3 en `vista_arcana`; `pruebas.bat cambios t4 t5.explanada mec.partida` en verde. CA4, validado por Álvaro jugando.
