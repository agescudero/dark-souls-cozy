# El puente y la isla que solo existen con la túnica (tramo 5, beat ⑧)

- **Tarea:** `t5-isla-arcana`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-22 · **Última revisión:** 2026-12-22

## Petición original

> El puente y la isla que solo existen con la túnica. Lee docs/niveles/tutorial_05_prompt.md, beat ⑧. Ficha:
> vista_arcana («Montar otra vista en otra zona»).
>
> Alcance:
> - ConjuntoArcano con el puente, la isla, sus límites, siete vasijas con oro y el altar. Zumbido en (30,8, 118,4).
>   Tapón en el borde del terraplén y sin árboles debajo.
> - El altar, vacío, con un Marker3D «ObjetoPendiente»: sin Interactuable ni brillo.
> - Activo desde el principio del tramo. La deriva de cámara de la primera vez ya se usó en la cámara del mago: aquí, no.
>
> Hecha cuando: arriba del terraplén oigo el zumbido; con la túnica cruzo y rompo las vasijas; sin ella no hay nada; no
> me caigo ni me quedo empotrado. Guion t5_isla.

## Resumen

El secreto del beat ⑧: desde el terraplén del campo de los troncos, con la túnica, aparecen un puente al oeste y una
isla flotante con siete vasijas de oro y un altar vacío. Hoy el greybox pone ahí suelo real (la isla a +9 y una
«pasarela» maciza), así que se cruza sin túnica: eso se quita.

## Experiencia de juego buscada

Recompensa para quien tomó la altura, y un respiro. La única pista es el zumbido, que se oye **arriba** y no desde el
campo. Sin túnica, desde el borde se ve una hondonada vacía hasta el arroyo. Con ella, la ruina espectral (la misma de
la cámara del mago) se forma como niebla desde el terraplén hacia la isla. Sin textos.

## Alcance

- **Incluye:** `ConjuntoArcano` con puente, isla, límites arcanos, siete vasijas, altar y adornos (pretiles mellados,
  pilares rotos, luz, volutas y niebla); tapón; hondonada; sin árboles, orla ni esparcido en la huella; zumbido audible
  (arreglo en `ConjuntoArcano`, que también arregla el de la cámara del mago); guion `t5_isla`.
- **No incluye:** el objeto del altar, `Interactuable` o brillo en él, llamita en la isla, textos, enemigos, deriva de
  cámara, marca de los dormidos (`t5-tabas-vigia`), atmósfera del tramo (`t5-atmosfera`), revisar el volumen de los
  demás sonidos en bucle.

## Diseño

Coordenadas **locales del tramo 5** (metros; X este, Z sur). Mundo: X + 184, Z − 295.

- **Puente:** de (30,5, 120) a (24, 120), 2,5 m de ancho, a +9 (`MapaDescenso.PUENTE`, `ALTURA_TERRAPLEN`). La losa y
  la colisión empalman con el borde del terraplén (x = 30) sin escalón ni rendija.
- **Isla:** `MapaDescenso.ISLA` (octógono de 12 × 12 m), a +9. Losas de 0,3 m, colisión de prisma, como el oratorio.
- **Límites arcanos:** paredes invisibles de 3 m (capa `LIMITES`) en todo el borde de la isla menos la boca del puente
  (lado este, x = 24) y a los dos lados del puente, hasta x = 30.
- **Tapón:** pared invisible (capa `LIMITES`) en el borde oeste del terraplén, en la boca; existe mientras no existe el
  puente (`colision_cambiada`). El tramo abre ahí su pared de terreno con `caja_paso()` / `paso_limites()`.
- **Hondonada:** bajo la huella del puente y de la isla, con al menos 2 m de margen, el terreno queda **a +6 o menos**
  (3 m o más por debajo), con laderas suaves y sin escalones raros hacia el arroyo. El terreno pisable no cambia.
- **Vasijas (7):** (16,4, 115,2), (19,8, 115,2), (22,6, 118,2), (22,6, 122), (19,8, 124,8), (16,4, 124,8), (13,2, 123,2).
  Oro, en ese orden: 3, 2, 4, 3, 2, 4, 3 (21 monedas).
- **Altar:** en (15, 120), 0,9 × 0,9 m y 0,7 m de alto (`RuinaArcana.altar`), macizo. Encima, `Marker3D`
  `ObjetoPendiente`, hijo del contenido del conjunto, en (15, 9,7, 120).
- **Zumbido:** en (30,8, 118,4), a +10. Se oye **según la distancia al caballero**, no a la cámara: pleno cerca, nada a
  partir de 7 m (distancia 3D). Así suena en el terraplén y no desde el campo (el punto más cercano queda a unos 8 m).
- **Activo:** `activo = true` desde que se monta el tramo, con túnica o sin ella.
- **Primera vez:** este conjunto **no** emite `revelado_por_primera_vez` ni marca `EstadoJuego.vista_arcana_vista`
  (si no, ponerse la túnica en cualquier sitio antes del mago anularía su deriva de cámara).
- **Aspecto:** `vestir()` con `arcano.gdshader`, mallas `RuinaArcana`. El barrido parte de la boca (30, 9, 120) y llega
  al extremo de la isla (alcance ≈ 19 m). Luz turquesa violácea, volutas y niebla a ras, como en el oratorio.
- **Negar el atuendo:** sin código nuevo; sale de `ConjuntoArcano.pisa()`.
- **Pasos y altura:** sobre el puente y la isla, `suelo_en()` = piedra y `altura_pisable()` = +9.

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Ancho del puente | 2,5 m | sí | `MapaDescenso` |
| Alto de los límites | 3 m | sí | `MapaDescenso` |
| Cota máxima de la hondonada | +6 | sí | `MapaDescenso` / `CampoDescenso` |
| Oro por vasija | 3,2,4,3,2,4,3 | sí | `MapaDescenso` |
| Alto del altar | 0,7 m | sí | `MapaDescenso` |
| Radio del zumbido (al caballero) | 7 m (cámara del mago: 9 m) | sí | `ConjuntoArcano.radio_zumbido` |
| Margen sin árboles | 2 m | sí | `MapaDescenso` |

### Casos límite

- **Ponerse la túnica pegado a la boca** (contra el tapón): el puente se solidifica sin tener que retroceder. Ojo:
  `ocupado()` ensancha la huella 0,3 m y, si alcanza a quien está en el terraplén, la colisión no se enciende nunca
  mientras no se aparte. Ajustar dónde empieza la huella o el tapón.
- **Quitársela pegado a la boca, en el terraplén:** el tapón vuelve sin dejar al caballero dentro.
- **Cambiarla sobre el puente o la isla** (cruceta o menú): se niega, con chispas y `arcano_niega`.
- **Saltar** contra cualquier borde, o desde el terraplén junto a la boca: no se sale.
- **Quitarse la túnica con monedas sin recoger:** desaparecen con el conjunto y siguen ahí al volver.
- **Vasijas rotas:** se comportan como las del oratorio (fundido y reinicio del mundo).
- **Recarga o «Avanzar» con la túnica puesta:** el conjunto aparece ya formado, sin fundido ni sonido.
- **Túnica puesta lejos (otros tramos):** se revela sin que se oiga nada allí y sin mover la cámara.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Qué se ve sin túnica | Hondonada vacía hasta el arroyo | Con maleza: disimula más, más trabajo | Álvaro |
| Desde dónde se oye | Solo arriba | Que asome abajo (9 m) | Álvaro |
| Deriva de cámara | No hay | — | Álvaro |
| «Primera vez» | La isla no la cuenta (opción en `ConjuntoArcano`) | Activar el conjunto al entrar en el tramo: no evita el problema al volver atrás | Claude |
| Zumbido | `ConjuntoArcano` ajusta el volumen por distancia al caballero, como `Sonidos.reproducir()` y `EmisorChoques` | `AudioListener3D` en el caballero: cambia todos los sonidos del juego | Claude |
| Montaje | Base común `VistaArcana` (losa, borde, pieza, cuerpo, partículas) de la que heredan `ArcanoCamara` y `ArcanoIsla` | Copiar `ArcanoCamara`: duplica | Claude |
| Guion | `t5_isla` nuevo (lo pide Álvaro) | Ampliar `vista_arcana`: monta otro tramo | Álvaro |

## Impacto en lo existente

- **El greybox cruza sin túnica:** fuera `puente` e `isla` de `MapaDescenso.FORMAS` y de `altura_forma()`; fuera la caja
  `pasarela` de `DecoradoDescenso`, `PASARELA`, `CAUCE_PASARELA`, `en_pasarela()` y el material `&"arcano"`.
- `prueba_mapas_descenso` (usa `en_pasarela` y el recorrido a todas partes) y `t5_recorrido` (anda hasta (18, 120) y
  (27,2, 120)) hay que adaptarlos: la isla sale de su recorrido. El marcador `T5_B08` se queda en (27,2, 120), a +9.
- **Zumbido de la cámara del mago:** el oyente es la cámara, a 30 m (`CamaraIso.distancia`), y el emisor corta a 9 m
  (`max_distance`); deducido del código, no se oye nunca. El arreglo es común y lo hace audible. No comprobado de oído.
- **Árboles:** la huella cuenta como pisable a +9 en `estorba_arbol` / `tapa_lo_pisable`; además, margen de 2 m.
- **Orla y esparcido:** ni matas ni piedras en la boca ni en la huella.
- **Tareas en paralelo** (`t5-titulo-caido`, `troncos-rodantes`, `t5-tabas-vigia`, `t5-ejercito`) tocan
  `mapa_descenso.gd`, `tramo_descenso.gd`, `decorado_descenso.gd`, `prueba_mapas_descenso`, `t5_recorrido` y
  `cobertura.txt`: al fusionar, conservar lo de ambas.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/scripts/escenario/vista_arcana_base.gd` (nuevo, `VistaArcana`) | Lo común sacado de `arcano_camara.gd` |
| `juego/scripts/escenario/arcano_camara.gd` | Hereda de la base; sin cambios de comportamiento |
| `juego/scripts/escenario/arcano_isla.gd` (nuevo, `ArcanoIsla`) | Conjunto, tapón, altar, marcador, vasijas, adornos |
| `juego/scripts/escenario/conjunto_arcano.gd` | Zumbido por distancia al caballero; opción de no contar como primera vez |
| `juego/scripts/escenario/mapa_descenso.gd` | Datos `ARCANO_*`, huellas; fuera puente e isla como terreno |
| `juego/scripts/escenario/campo_descenso.gd` | `_retocar()`: la hondonada |
| `juego/scripts/escenario/tramo_descenso.gd` | Crear `ArcanoIsla`; `altura_pisable`, `suelo_en`, `caja_paso`, `paso_limites`, árboles, esparcido |
| `juego/scripts/escenario/decorado_descenso.gd` | Fuera la pasarela; la orla respeta la huella |
| `juego/pruebas/guiones/t5_isla.gd` (nuevo), `t5_recorrido.gd` | Guion y adaptación |
| `juego/pruebas/unitarias/prueba_mapas_descenso.gd`, `prueba_arcano.gd` | Datos y reglas |
| `juego/pruebas/cobertura.txt` | `arcano_isla`, la base y `t5_isla` |

## Conocimiento

- **Leer para implementar:** `ia/conocimiento/mecanicas/vista_arcana.md`; `estructura/escenario_tramos.md` (vista arcana
  y «El tramo 5»), `estructura/pruebas.md`.
- **Actualizar al terminar:** `vista_arcana` (segundo uso, zumbido, «primera vez»), `mundo_continuo` (la isla),
  `escenario_tramos` (archivos nuevos), `pruebas` (`t5_isla`).
- **Corregido durante el refinado:** `vista_arcana`, aviso sobre el zumbido y la marca de primera vez.

## Arte y sonido

Sin modelos ni `.glb`. Mallas por código (`RuinaArcana`: losa de la isla y del puente, pretiles mellados de ≤ 0,6 m,
3–4 pilares rotos, altar), cada una de ≤ 2.000 triángulos (si la losa de la isla no cabe, se parte en dos). Sonidos ya
existentes: `zumbido_arcano`, `arcano_aparece`, `arcano_desaparece`, `arcano_niega`.

## Plan de implementación

1. `ConjuntoArcano`: zumbido por distancia y opción de primera vez. `vista_arcana` en verde.
2. Sacar la base `VistaArcana` de `ArcanoCamara`. `vista_arcana` en verde.
3. Datos en `MapaDescenso`; `ArcanoIsla` con puente, isla, límites y tapón; a la vez, fuera la pasarela y el terreno
   falso, y adaptar `prueba_mapas_descenso` y `t5_recorrido`.
4. Hondonada, árboles, orla y esparcido.
5. Vasijas, altar, marcador y adornos.
6. Guion `t5_isla` y `cobertura.txt`; capturas con y sin túnica.
7. Actualizar el conocimiento.

## Criterios de aceptación

- [ ] **CA1** — En el terraplén junto a la boca el zumbido suena (volumen audible respecto al caballero); desde el campo,
  pegado al pie del terraplén, no. · guion `t5_isla` (mide el volumen, no solo `playing`) y Álvaro de oído
  → `t5_isla`: entero en la boca, audible arriba, mudo al pie. **Falta Álvaro de oído.**
- [x] **CA2** — Sin túnica no hay puente, isla, vasijas, altar ni monedas, y no se pasa de la boca, ni saltando. · guion
  → `t5_isla`.
- [x] **CA3** — Con túnica se cruza, se rompen las siete vasijas y sueltan 21 monedas. · guion
  → `t5_isla`.
- [x] **CA4** — Ponerse y quitarse la túnica pegado a la boca: sin quedar empotrado ni bloqueado. · guion
  → `t5_isla`.
- [x] **CA5** — Sobre puente e isla no se puede cambiar de atuendo; empujando y saltando en todo el borde no se cae. · guion
  → `t5_isla`.
- [x] **CA6** — Altar con `ObjetoPendiente`, sin `Interactuable` ni luz o brillo propios del objeto. · guion
  → `t5_isla`.
- [x] **CA7** — La isla no marca `vista_arcana_vista` ni mueve la cámara; la deriva del mago sigue funcionando. · guion
  `t5_isla` y `vista_arcana`
  → `t5_isla` y `vista_arcana`.
- [x] **CA8** — El terreno bajo la huella está a +6 o menos y no hay árboles a menos de 2 m ni árboles que la tapen. ·
  `prueba_mapas_descenso` y guion
  → `prueba_mapas_descenso` y `t5_isla`.
- [ ] **CA9** — Se ve bien: hondonada sin túnica; ruina flotante con ella. · capturas, las valida Álvaro
  → Capturas en `recursos/0[1-3]_*.png`; **las valida Álvaro**.
- [ ] **CA10** — El zumbido de la cámara del mago se oye junto a su pretil. · guion `vista_arcana` y Álvaro de oído
  → `vista_arcana` mide el volumen junto al pretil (entero). **Falta Álvaro de oído.**
- [x] **CA11** — `pruebas.bat cambios` en verde y el arranque no sube más de 1 s.
  → `pruebas.bat cambios`: 0 fallos, 15 guiones. Arranque: 12,3–13,6 s con la isla, 13,3–13,8 s sin nada arcano.

## Pruebas

- **Guion `t5_isla`** (con `--capturas`): CA1–CA8. Se valida rompiendo: quitar el tapón (CA2), dejar la huella hasta
  donde bloquea la boca (CA4), quitar un límite (CA5), volver a marcar la primera vez (CA7), volver al corte por
  distancia a la cámara (CA1).
- **Unitarias:** `prueba_mapas_descenso` (vasijas, altar y límites dentro de la isla; huella; puente e isla no son
  terreno), `prueba_arcano` (volumen del zumbido según distancia).

## Riesgos

- El terraplén tendrá enemigos (`troncos-rodantes`): si uno entra en el puente y el caballero se quita la túnica desde
  el terraplén, caería a la hondonada. Si ya están fusionados al implementar, que no entren al puente y comprobarlo.
- La cara oeste del terraplén no la ve la cámara y tapa una franja del fondo de la hondonada: mirarlo en las capturas.

## Preguntas abiertas

- Ninguna.

## Historial

- 2026-12-22 — creada.
- 2026-12-22 — implementada. La huella del puente empieza en x = 29,8 y la luz va en el centro de la isla; la hondonada es casi toda natural.
