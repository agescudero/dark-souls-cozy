# Rediseño de la realeza a 16.000 triángulos

- **Tarea:** `mejora-modelos-realeza`
- **Estado:** implementada
- **Creada:** 2026-12-19 · **Última revisión:** 2026-12-19

## Petición original

Hija de `mejora-modelos-triangulos` (directriz de presupuesto): «Personajes de la realeza diseñados al inicio (reyes y
sus variantes, caballero real, obispo y herbolario): 16.000, aplicable a otros personajes importantes».

## Resumen

Subir `rey`, `rey_oscuro`, `reina`, `reina_oscura`, `capitan` (caballero real), `sacerdote` (obispo) y `curandero`
(herbolario) de 6.400–7.500 triángulos a 13.600–16.000 (tope duro 16.000, suelo 85 %), con el método del piloto del
caballero. **Mismo diseño, más rico** (decidido por Álvaro): se reconocen igual; los triángulos van a silueta, telas,
joyas y utensilios, no a cambiar proporciones ni colores.

## Decisiones (Álvaro, 2026-12-19)

- **Alcance de diseño:** mismo diseño más rico. Descartado: rediseño al estilo del caballero (más caro y arriesgado
  para clips y escenas ya montadas).
- **Organización:** una sola tarea con **3 entregas** y aprobación de Álvaro entre ellas: (1) rey, rey oscuro, reina y
  reina oscura (un solo script, 4 variantes); (2) capitán; (3) sacerdote y curandero. Tras cada entrega, hoja de vistas
  y espera de visto bueno antes de seguir. Descartado: tres tareas o todo de golpe.
- **Versionado:** modelos **nuevos v2** (`realeza_v2.py`, `capitan_v2.py`, `sacerdote_v2.py`, `curandero_v2.py`;
  `.glb` `*_v2_animado`). El v1 queda como referencia para comparar holguras y se borra al acabar (o se deja en
  `historico` si el hook lo permite; decide Claude). Hay que actualizar `ASIGNACION`, `PENDIENTES`, escenas y fichas.
- **Alcance de personajes:** solo estos 7. El hechicero oscuro y los aldeanos siguen en «común» (12.000); el mago
  negro ya es jefe.

## Alcance

- **Incluye:** los 7 modelos, sus clips (`reposo`, `caminar`, `correr` y los que tenga cada uno), holguras
  (`comprobar_choques.py` comparando con el modelo anterior), `.glb` reimportados, escenas que los referencian,
  `maderas.gd` (muñecos de madera), sacarlos de `PENDIENTES` en `juego/arte/presupuesto_triangulos.gd`, fichas.
- **No incluye:** tronos (solo se retocan referencias si el nombre del `.glb` cambia), escenario, mecánicas,
  nuevos clips.

## Diseño (plan de la tarea madre)

Gastar los triángulos extra en **silueta y volumen**, **accesorios y utensilios** y **suavidad de curvas** (`DETALLE`
solo durante la construcción, con `try/finally`). **Mano «muñón»**, sin dedos. **Lamas antes que remaches**
(preferencia de Álvaro). Ideas: coronas, mitra/tiara, báculo, cetros y joyas con más facetas; telas de varias capas
(manto, sobrefalda, mangas anchas, ribetes); cuello, cinturones, colgantes; herbolario: bolsas, manojos de hierbas,
frascos; capitán: armadura de láminas como el caballero. Cada adorno nuevo debe caber en la silueta vieja (lección 4
de `arte_reglas.md`). Toda tela con trama de lana (memoria «estándar de tejido», `TELAS`). Pasos cortos de la realeza
(`ZANCADA_REALEZA`) y muelles de falda/manto/capa se conservan.

Cifras de partida (`PENDIENTES`): rey 7.000 · rey oscuro 6.700 · reina 6.800 · reina oscura 6.800 · capitán 6.400 ·
sacerdote 7.500 · herbolario 6.800. Objetivo de cada uno: 13.600–16.000, apuntando a ~15.000 para dejar margen.

## Conocimiento

- **Leer:** `ia/conocimiento/estructura/arte_reglas.md` (lecciones del presupuesto, punto «Presupuesto de
  triángulos»), `arte.md`, `docs/realeza.md`, `docs/capitan.md`, `docs/sacerdote.md`, `docs/curandero.md`,
  `docs/biblia_arte.md` (tabla de presupuesto).
- **Actualizar:** esas fichas de `docs/` (versión, triángulos, comandos), `arte.md` (nombres v2) y `PENDIENTES` /
  `ASIGNACION` de `PresupuestoTriangulos`.
- **Correcciones en el refinado:** ninguna.

## Archivos que se tocarán

- `arte/personajes/realeza/realeza_v2.py`, `capitan/capitan_v2.py`, `sacerdote/sacerdote_v2.py`,
  `curandero/curandero_v2.py` (nuevos; a partir de los v1).
- `arte/personajes/caballero/animaciones_v3.py` y `comprobar_choques.py` (referencias a los nombres de personaje).
- `juego/arte/<personaje>/*.glb` (regenerados) y sus `.import`.
- `juego/escenas/{rey,rey_oscuro,reina,reina_oscura,capitan,sacerdote,curandero}.tscn`, `trono_rey.tscn`,
  `trono_reina.tscn` (solo si cambia la ruta del `.glb`), `juego/arte/maderas.gd`.
- `juego/arte/presupuesto_triangulos.gd` y `juego/pruebas/unitarias/{prueba_presupuesto_triangulos,
  prueba_acabado_personajes}.gd` (nombres).
- `ia/conocimiento/estructura/arte.md`, `docs/{realeza,capitan,sacerdote,curandero}.md`, `juego/README.md` si cita nombres.

## Plan de implementación

1. **Medir** cada v1 por piezas (`kit.tri_count` + desglose) y repartir los triángulos que faltan.
2. **Entrega 1 — reyes y reinas:** `realeza_v2.py`; hoja de vistas de las 4 variantes; **Álvaro aprueba**; clips,
   holguras contra v1, `.glb`, reimportar, escenas/tronos, quitar de `PENDIENTES`; pruebas del grupo.
3. **Entrega 2 — capitán:** igual (`capitan_v2.py`), con armadura de láminas coherente con el caballero.
4. **Entrega 3 — sacerdote y curandero:** igual.
5. Fichas y `arte.md`; `PENDIENTES` de las realezas vaciado.
6. `pruebas.bat cambios`; al fusionar, completa.

Tras cada entrega el juego queda funcionando (cada personaje usa su `.glb` nuevo o el viejo, nunca a medias).

## Criterios de aceptación

- [x] **CA1** — Los 7 modelos entre 13.600 y 16.000 triángulos. · *`prueba_presupuesto_triangulos`.* Hecho: rey 15.584, rey oscuro 14.612, reina 15.308, reina oscura 15.372, capitán 15.690, sacerdote 15.572, curandero 15.086.
- [x] **CA2** — Sin exceso de holguras respecto al modelo anterior en ningún clip. · *`comprobar_choques.py`.*
- [x] **CA3** — Se reconocen como los de siempre y se ven más ricos, con las telas con trama. · *Álvaro, hojas de Aprobado por Álvaro en las 3 entregas.
  vistas y jugando.*
- [x] **CA4** — Ninguna escena ni prueba referencia un `.glb` que ya no existe; sin `ERROR` de Godot ni fugas. ·
  *`pruebas.bat cambios`.*

## Preguntas abiertas

- Ninguna que cambie lo que se construye.

## Historial

- 2026-12-19 — borrador creado por `mejora-modelos-triangulos`.
- 2026-12-19 — refinado y aprobado por Álvaro: alcance «mismo diseño más rico», 3 entregas, modelos v2, solo los 7.
- 2026-12-19 — implementada: 7 modelos v2 entre 13.600 y 16.000 triángulos, textura de hebras y mechones en pelo/barba; `pruebas.bat cambios` en verde (739 s). Pendiente `/game-commit`.
