# Abaratar las sombras sin cambiar la atmósfera

- **Tarea:** `sombras-y-luces`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-25 · **Última revisión:** 2026-12-25

## Petición original

> Reducir lo que cuestan las sombras sin cambiar la atmósfera. Lee la ficha acabado_visual y la medición de
> rendimiento-base.
>
> - Sin sombra propia las piezas pequeñas (hebillas, dedos, detalles).
> - Prueba el alcance y los tramos de la sombra direccional, y las sombras activas de focos fuera de plano.
> - Enséñame cada ajuste por separado, con capturas y lo que ahorra. No toques niebla, glow ni antialias sin preguntarme.
>
> Hecha cuando: apruebo las capturas y la tabla muestra el ahorro.

## Resumen

Se prueban ajustes de sombra de uno en uno, cada uno con capturas antes/después y medida. Solo se quedan en el juego
los que ahorran algo medible y Álvaro aprueba.

## Experiencia de juego buscada

El mismo juego a la vista. Alguna diferencia en el borde de una sombra vale si solo se ve mirando de cerca.

## Alcance

- **Incluye:** el catálogo de ajustes de abajo, en la demo y en el tutorial.
- **No incluye:** niebla, glow, antialias (MSAA), SSAO, resolución de pantalla (preguntar antes si alguno resultara
  necesario); la sombra de la hoguera y de los braseros como ajuste de aspecto (Álvaro no lo eligió); las escenas
  `muestra_*`; un menú de calidad gráfica; cambiar `.glb` o scripts de Blender; abaratar animación o física.

## Situación de partida

- `rendimiento-base` (commit `12ac906`, **anterior a `fundir-personajes`**: hay que repetirla). Apagando todas las
  sombras, exportado en RTX 4060: cámara de la llama 10,84 → 9,40 ms; ejército 10,35 → 9,54; poblado 5,23 → 4,99;
  panorámica 3,78 → 3,66; aldea 5,44 → 5,38. Es el techo en ese equipo.
- En triángulos dibujados las sombras pesan mucho: cámara 7,33 M → 1,57 M sin ellas; ejército 3,89 M → 0,84 M.
- Gráfica integrada: 52–163 ms, casi todo GPU. **Sin medir sin sombras.**
- Luces con sombra hoy: `Sol` (`demo.tscn`) y `Luna` (`tutorial.tscn`), direccionales, alcance 40 m, desenfoque 1,2,
  modo y tramos por defecto; `LunaJugador` (foco que sigue al caballero); `Hoguera`; `Brasero2` y `Brasero3` de las
  ruinas; el haz de la pila, el de la sala del sello y el del ejército.
- Cámara ortográfica a 30 m: el suelo visible queda hasta ≈ 37 m de la cámara. **El alcance casi no puede bajar.**

## Diseño

### Catálogo (cada uno solo, contra la base)

| Id | Ajuste | Valores a probar | Dónde viviría |
|---|---|---|---|
| A1 | Detalle del escenario sin sombra | hiedra, musgo, losas levantadas, piezas menudas; primero inventariar qué proyecta y cuánto pesa | `Vegetacion*`, `Decorado*`, `KitDrazgo` |
| A2 | Detalle de personajes fuera de su sombra | hebillas, dedos, adornos: se dejan fuera de la malla `sombra_unida*` (umbral de tamaño o lista) | `arte/fundir_personaje.gd` |
| B1 | Tramos de la sombra direccional | 4 (hoy), 2, 1 (ortogonal); y reparto de los cortes hacia donde está el suelo (24–37 m) | `Sol`, `Luna` |
| B2 | Alcance | 40 (hoy), 38; más bajo solo si las capturas a zoom lejos lo aguantan | `Sol`, `Luna` |
| C | Sombras de focos que no llegan al plano | ver si apagarlas cambia las órdenes de dibujo | script junto a las atmósferas |
| D | Sin sombra la luna que sigue al caballero | sí / no (queda la de `Luna`) | `AtmosferaTutorial._luna_jugador()` |
| E1 | Resolución del mapa de sombras | direccional y de focos: 4096 (hoy), 2048 | `project.godot`, `[rendering]` |
| E2 | Filtro del borde | el de hoy y uno o dos escalones más baratos | `project.godot`, `[rendering]` |

Todos los valores son ajustables. Los finales los fija la medida y el visto bueno.

### Cuándo se queda un ajuste

- **Ahorra algo medible** en la RTX 4060 o en la integrada: baja los ms medios más que la diferencia entre pasadas,
  o baja la GPU ≥ 0,2 ms (4060) / ≥ 2 ms (integrada).
- **No empeora** el otro equipo ni ningún punto.
- **Álvaro aprueba sus capturas.**

Menos órdenes de dibujo o triángulos se anotan, pero solos no justifican un cambio que se vea.

### Medir y enseñar

- Puntos de `rendimiento-base` (aldea, cámara de la llama, ejército, poblado Rume, panorámica), exportado, 3 pasadas;
  y la integrada con las mismas variantes (hoy `lanzar.gd` solo mide `base` en ella: hay que ampliarlo).
- Cada ajuste es una variante nueva de `piloto/medidor.gd`. Salida con `--salida=` a
  `tasks/sombras-y-luces/recursos/`: **no pisar** el informe de `rendimiento-base`.
- Capturas antes/después por ajuste en los puntos donde actúa, a zoom cerca, normal y lejos, más un recorte del
  caballero. Misma posición y mismo instante (parpadeo de antorchas y partículas quietos o con semilla), para que la
  única diferencia sea la sombra. Fotos tomadas con ventana.
- Se entrega a Álvaro una hoja por ajuste con sus ms, órdenes de dibujo y triángulos.
- Al final, **una medida con todos los aprobados juntos** (los ahorros no se suman) y las capturas del conjunto.

### Casos límite

- La niebla volumétrica usa las sombras para dar forma a los haces: B, D y E pueden cambiarla sin tocar su
  configuración. Mirarlo en las capturas y decirlo.
- Zoom lejos y suelo alto o bajo (mirador, fosos, rampas): ahí se corta antes la sombra direccional.
- Panorámica, «Contemplar» y planos de cine: la cámara mira distinto; comprobar B y C también ahí.
- A1/A2: lo que se oculta o cambia (armas, escudo, atuendos, yelmo) sigue llevando o quitando su sombra como hoy.
  Los cuerpos caídos, memoriales y `MarcaDelatora` leen `cast_shadow`: no romperlos.
- Las mallas fundidas no tienen niveles de detalle: A2 solo ahorra triángulos, no órdenes de dibujo.
- Si ningún ajuste cumple en la 4060, se dice así, sin forzar cambios.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Dónde debe verse el ahorro | RTX 4060 e integrada | Solo un equipo | Álvaro |
| Diferencia visual admitida | Solo mirando de cerca | Ninguna: menos ahorro. Notable: cambia la atmósfera | Álvaro |
| Extras | Sombra de `LunaJugador`; resolución y filtro | Hoguera y braseros: no elegido | Álvaro |
| Piezas pequeñas | Escenario y personajes | Solo uno de los dos | Álvaro |
| Cómo se prueban | Variantes del medidor, sin tocar el juego hasta el visto bueno | Cambiar y revertir a mano: no es repetible | Claude |

## Impacto en lo existente

- La petición habla de piezas sueltas de personajes, pero `fundir-personajes` ya las unió: A2 se hace en la malla de
  solo sombra, al importar.
- Godot ya descarta las luces cuyo volumen no entra en la cámara: C puede no ahorrar nada. Se comprueba y, si es así,
  se documenta y no se programa.
- `arranque-suelo` (borrador) toca el suelo de los tramos, no las sombras.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/pruebas/piloto/medidor.gd`, `juego/pruebas/rendimiento/lanzar.gd` | variantes de sombra; integrada con variantes |
| `juego/tasks/sombras-y-luces/recursos/` | guion de fotos, hojas, informes, tabla |
| `juego/escenas/demo.tscn`, `tutorial.tscn` | `Sol` / `Luna` (B) |
| `juego/project.godot` | `[rendering]` (E) |
| `juego/scripts/escenario/{vegetacion*,decorado*,kit_drazgo,atmosfera_tutorial}.gd` | A1, C, D |
| `juego/arte/fundir_personaje.gd`, `arte/*/*.glb.import` | A2 y reimportación |
| `juego/pruebas/unitarias/prueba_modelos.gd` | sombra de los personajes fundidos |

Solo se tocan los del juego que correspondan a ajustes aprobados.

## Conocimiento

- **Leer para implementar:** `mecanicas/acabado_visual.md`; `estructura/{pruebas,arte,escenario_niveles,escenario_tramos}.md`;
  `estructura/arte_reglas.md` antes de A2. Antecedentes: `tasks/rendimiento-base/recursos/informe.md`,
  `tasks/fundir-personajes/recursos/tabla.md`.
- **Actualizar al terminar:** `mecanicas/acabado_visual.md` (valores de sombra), `estructura/pruebas.md` (variantes),
  `estructura/arte.md` (si entra A2).
- **Corregido durante el refinado:** `mecanicas/acabado_visual.md` (faltaban las filas de sombra direccional y luces con
  sombra).

## Arte y sonido

No aplica.

## Plan de implementación

1. **Base nueva:** variantes `base` y `sin_sombras` en los cinco puntos, RTX 4060 e integrada, con el PC libre y Godot
   cerrado. Contar qué proyecta sombra por punto (para A1 y A2).
2. Variantes en `medidor.gd` para B, C, D y E, y la integrada con variantes en `lanzar.gd`. Medir y fotografiar.
3. A1 y A2 como variantes o copia aparte; medir y fotografiar.
4. **Parada obligatoria:** enseñar a Álvaro cada ajuste (hoja y cifras) y esperar cuáles aprueba.
5. Aplicar solo los aprobados; reimportar si entra A2.
6. Medida y capturas del conjunto; `recursos/tabla.md` con antes y después.
7. Pruebas y conocimiento.

## Criterios de aceptación

- [x] **CA1** — Base nueva en los dos equipos, con y sin sombras · `recursos/base/informe.md`
- [x] **CA2** — Cada ajuste del catálogo tiene cifras y capturas propias, o la razón escrita por la que no las tiene ·
  `recursos/`
- [x] **CA3** — En el juego solo quedan ajustes que cumplen «Cuándo se queda un ajuste» · tabla y diff
- [x] **CA4** — Álvaro aprueba las capturas de cada ajuste aplicado y las del conjunto
- [x] **CA5** — `recursos/tabla.md` muestra antes y después (ms, p99, GPU, órdenes de dibujo, triángulos) en los cinco
  puntos y los dos equipos, sin empeorar ninguno
- [x] **CA6** — Niebla, glow, antialias y SSAO sin cambios · diff
- [x] **CA7** — Los bloques de pruebas en verde · `pruebas.bat cambios`

## Pruebas

**Bloques:** `pruebas.bat cambios @demo @t1 @t2.santuario @t3 @t4 @t5.explanada`; si entra A2, además `@mec.equipo`,
`@mec.combate` y `@t5.vigia`.

Si entra A2, `prueba_modelos` comprueba que la sombra conserva todo lo que no es detalle (romperla quitando el torso).
Los ajustes de configuración (B, C, D, E) se validan con las capturas; no llevan guion nuevo.

## Riesgos

- El ahorro en la 4060 será pequeño (< 1,5 ms como techo) y la diferencia entre pasadas llega al 9 %: puede hacer
  falta subir el número de pasadas para distinguirlo.
- Menos tramos o menos resolución pueden producir sombras dentadas o que «hierven» al moverse la cámara: una foto fija
  no lo enseña. Para B y E, enseñar también un GIF o vídeo corto andando.

## Preguntas abiertas

- (Ninguna.)

## Historial

- 2026-12-25 — creada y aprobada por Álvaro.
- 2026-12-26 — Álvaro prefiere sin grano: E2 fuera; queda E1. La sombra del bosque (fuera del catálogo), probada en todo
  el tutorial y descartada.
