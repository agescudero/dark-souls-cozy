# Progreso — arte-panoramica-lordania

## Pasos
- [x] 1. Esqueleto del script, datos y `-- comprobar` — archivos: `arte/escenario/lordania/panoramica.py`, `siluetas.json` — validado rompiendo un PNG (píxel blanco + hueco en el borde): falla; restaurado: pasa
- [x] 2. Hito 1: C4 y C5 en 3D (cordillera con collado, pico rojo, camino real cortado, montaña oculta, Galen Lorian, castillo) — salida `juego/arte/panoramica/c4.png`, `c5.png`, `luces.json` (solo C5), hoja `arte/previews/lordania/hoja_c4_c5.png` — aceptado
- [x] 3. Hito 2: C3 (puertas, tundra, Catedral en espiral, fiordo, Atalaya, pueblo pesquero, cementerio y remolino) + Aullido aparte + luces — salida `c3.png`, `aullido.png`, `luces.json`; hoja `arte/previews/lordania/hoja_aullido_c3_c4_c5.png`, recortes `recorte_bahia.png`, `recorte_catedral.png` — aceptado por Álvaro
- [x] 4. Hito 3: C2 (poblado con 40 luces y humo, cruce, calzada y camino de la tundra como cintas pálidas, valle, lomas) + `luces.json` completo — pasada de acabado: relieve cizallado (espolones diagonales)
- [x] 5. Hojas de encuadres A/B/C — `arte/previews/lordania/encuadre_a.png`, `encuadre_b.png`, `encuadre_c.png` (`-- encuadres`)
- [x] 6. `-- comprobar` completo (C2–C5, OK)
- [x] 7. Reproducibilidad: Atalaya −54° → −30° en el JSON, torre medida en −54,0° y −30,0°; `arte/previews/lordania/reproducibilidad_atalaya.png` (abajo antes, arriba después); JSON restaurado
- [x] 8. Conocimiento: `arte.md` y `arte_reglas.md`
- [x] 9. `pruebas.bat cambios` en verde: «TODO BIEN: 0 fallos (608 s)» (hubo que importar el proyecto en el worktree antes)

## Conocimiento
- Fichas leídas: `arte_reglas.md`, `arte.md` (cabecera y escenario), docs del tutorial 04 (§1, §5.6, JSON y PNG), `mapa_lordania.png`.
- Fichas actualizadas o creadas: pendiente (paso 8: `arte.md`, `arte_reglas.md`).

## Decisiones técnicas tomadas al implementar
- Álvaro eligió el modelado más trabajado (terreno fractal, color por pendiente) y un castillo nuevo; anotado en el SPEC.
- Mar al oeste: las capas C4/C5/frentes bajan al nivel del agua (e_max) y se colorean como agua; el Aullido se genera con numpy (sin Blender).
- Cámara Cycles panorámica equirrectangular (cámara en el origen, mirando al norte; sonda: x=sin(rumbo), y=cos(rumbo)), render de 4096 × 2048 y remapeo con numpy a cilindro verdadero (filas lineales en tan, 1024 filas, borde inferior −15°, techo ≈ +30,2°, píxeles cuadrados).
- Los picos, la loma de Galen Lorian y el risco del castillo son **parte del campo de altura** (modifican la cresta), no objetos sueltos: los conos flotaban o sobresalían. Torres y murallas sí son cajas y tejados.
- Luz: llave lateral-trasera (rumbo 200°, 28°) para que se lean las facetas del lado del mirador, más un contraluz de luna débil (+26°). Datos en `siluetas.json`, «luz».
- Perspectiva aérea hecha en numpy tras el render (mezcla a neblina, más densa abajo); tope de 0,90 por canal (sin blanco puro).
- `-- comprobar`: tamaño, blanco puro, montaña en el borde superior, huecos bajo la cresta más baja, cima/valle en el rumbo (±1,5° o ±8° para la ciudad), luces.
- `luces.json` se fusiona capa a capa (cada ejecución de `capa` reemplaza solo las de sus capas).

## Problemas abiertos
- Hito 2: el remolino se pinta por caras (óvalo de triángulos): tosco; el pueblo pesquero es diminuto a 1.500 m; estrías verticales en las laderas.
- Mirador a 120 m sobre el mar (`rango.mirador_altura`, decisión de Claude): el mar y la bahía se leen como banda bajo el horizonte; los niveles del agua salen de -atan(120/radio).
- La mitad inferior de C4/C5 (la ladera frontal) es un muro de facetas con aspecto de «carámbanos»: está pensada para quedar tapada por C3, C2, C1 y C0; se afina si Álvaro lo pide.
- El tajo del camino real y el pico rojo se leen poco (la neblina los lava): pendiente de ajustar con Álvaro.
- Galen Lorian es un bloque de murallas con torres: pobre como silueta; el castillo es una torre «tridente» muy alta. Álvaro ya avisó de que el boceto «hay que mejorarlo bastante».

## Última sesión
2026-12-21 — Hito 1 hecho; tras el comentario de Álvaro («escasos, monocromáticos, sin profundidad») se añadieron cordilleras escalonadas (fondos y frentes), paleta (bosque, tierra, nieve, deriva oeste-este), bruma de valle, picos sueltos y casas en Galen Lorian. Sigue parado a la espera de su visto bueno.
