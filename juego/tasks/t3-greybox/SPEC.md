# t3-greybox — El tramo 3 en greybox: «La cámara de la llama»

- **Tarea:** `t3-greybox`
- **Estado:** implementada
- **Creada:** 2026-12-17 · **Última revisión:** 2026-12-17

## Petición original

> Construye en greybox el tramo 3 del tutorial, «La cámara de la llama», como tramo nuevo del mundo continuo. Lee `docs/niveles/tutorial_03_prompt.md` §1, §2, §3 y los beats ①, ② y ⑩ de §4; mira `tutorial_03_mapa.png` y `tutorial_03_vistas.png`. Datos en `tutorial_03_nivel.json`. (El texto completo, con el alcance y el «Hecha cuando», está en `docs/niveles/tutorial_03_tareas.md`, §2.)

## Resumen

Un tramo nuevo, `Tramo3`, colgado de `NivelTutorial` en (188, 0, −71): pasillo desde la puerta drazga del foso, escalinata, octógono de 16 × 16 m con muros de 5 m al norte y al oeste, y salida bajo un arco. Sin enemigos, sin jefe y sin sellos: solo el espacio, para validarlo andando y con fotos. El «Continuará…» provisional pasa de la puerta del tramo 2 a z = 5 del tramo 3.

## Experiencia de juego buscada

Abierta la puerta del foso, el caballero sigue andando: sin carga, sin costura, sin atascarse. Respira en el pasillo, sube la escalinata y entra en una sala grande y vieja. Desde ningún punto de la sala le tapa un muro o un árbol, y con el encuadre de combate (40°, 14,3 m de alto visible) se ven las cuatro esquinas. Al cruzar el arco de salida, «Continuará…».

## Alcance

- **Incluye:** `Tramo3` (`TramoCamara`) con `MapaCamara` (datos puros) y su prueba unitaria; relieve; costura con el tramo 2; muros como cajas, pila, columnas rotas, media columna, braseros, arco, antorcha y vasija con las piezas del kit drazgo que ya existen; zona `t3_camara`; un `Marker3D` por beat; mover el «Continuará…»; adaptar los guiones; `apagar()`; guiones `t3_recorrido` y `t3_limites` con fotos; medir el arranque.
- **No incluye:** enemigos, jefe, sellos (la llama de la pila sí, como luz y fuego sencillos), cántico y resplandor de ②, cinemática y trigger de ③, grabados y muros monumentales (`kit-drazgo-camara`), atmósfera y luz definitivas (`t3-atmosfera`), cámara de duelo (`t3-fases-vuelo`), checkpoint nuevo (el punto de reaparición es el memorial de K y **no se toca**).

## Diseño

Coordenadas **locales del tramo 3**, en m (X este, Z sur, Y arriba). Mundo = local + (188, 0, −71). Fuente de verdad: `docs/niveles/tutorial_03_nivel.json` y §2–§3 del prompt; si discrepan, manda el JSON para las coordenadas.

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Desplazamiento | (188, 0, −71) | no | `MapaCamara.DESPLAZAMIENTO` |
| Dibujo del tramo (`mapa()`) | `Rect2(11, 0, 40, 50)`: empieza donde acaba el del tramo 2 y llega a x = 51, z = 50 | sí (que contenga pasillo, sala y salida con holgura) | `MapaCamara.MAPA`; `MARGEN` = 15 como el tramo 2 |
| Pasillo Z13 | camino de 4 m (11, 43) → (20, 43) → (20, 25,5), losas, +8,5 | no | `FORMAS` |
| Escalinata | de z = 35 (+8,5) a z = 29 (+10): rampa de 14°, peldaños pintados encima con `EscalerasRuinas`/peldaños del kit | no | `FORMAS`, `PENDIENTES` |
| Cámara Z14 | octógono (15,10) (25,10) (28,13) (28,23) (25,26) (15,26) (12,23) (12,13), +10, losas | no | `FORMAS` |
| Salida Z15 | camino de 4 m (20, 10,5) → (20, 2), +10, piedra. Arco de (17,5, 9,5) a (22,5, 9,5) | no | `FORMAS` |
| Muros | cajas: 5 m al norte y al oeste; 1 m como mucho al sur y al este (JSON `muros`, grosor 1 / 0,8 / 0,9) | alto: sí | `MapaCamara.MUROS` |
| Pila | (20, 16,5), radio 0,8, alto 0,8 | no | `MapaCamara.PILA` (pieza `pila_ritual` no existe aún: prisma con el material del kit y un `Fuego` blanco) |
| Columnas rotas | (15,5, 20,5) y (24,5, 20,5), radio 0,8, alto 1,7 (pieza `columna_rota`) | no | `COLUMNAS` |
| Media columna | (12,3, 18), radio 0,45 | no | `MEDIA_COLUMNA` (prisma con material del kit) |
| Braseros P1–P4 | (14,12) (26,12) (26,24) (14,24) (pieza `brasero`) | no | `BRASEROS` |
| Antorcha y vasija ① | antorcha (18,3, 40,9), vasija (18,6, 41,6), `panel_relieve` de (8,5, 40,9) a (14,5, 40,9) | no | `MapaCamara` |
| Zona de enemigos | `t3_camara` = la Z14 (el octógono); el resto, `&""` | no | `MapaCamara.zona_en()` |
| Beats | `T3_B01`…`T3_B10` en ① (8,43) ② (20,36,6) ③ (21,4,25) ④ (20,16,5) ⑤ (20,12,3) ⑥ (26,12) ⑦ (26,24) ⑧ (14,24) ⑨ (15,4,22,6) ⑩ (20,7,6) | no | `MapaCamara.BEATS` |
| «Continuará…» | línea z = 5, de x = 18 a x = 22 (`FIN_A`, `FIN_B`), a ≤ 0,8 m | no | `MapaCamara`, `FinProvisional` |

### La costura con el tramo 2 y «el dueño de las celdas»

`NivelPorTramos.dueno()` da cada celda al primer tramo que la tiene en su dibujo. `MapaRuinas.MAPA` mide 127 de ancho: llega a x₃ = 13 y pisaría un metro de la cámara (muro oeste de 11 a 12, cámara desde 12) con suelo, ladera y bosque del tramo 2. Decisión: **recortar `MapaRuinas.MAPA` a 125 de ancho** (llega a x₃ = 11, justo donde empieza `MapaCamara.MAPA`). La forma `salida` del tramo 2 sigue hasta 126 (x₃ = 12), dentro de la holgura de medida (`HOLGURA_MAPA` = 2 m), y el pasillo del tramo 3 empieza en 11: se solapan y no hay pared invisible. Hay que revisar qué más usa `MapaRuinas.MAPA`: `atmosfera_ruinas.gd:105` (`has_point` de sitios de luces: comprobar que ninguno cae en x 125–127), `campo_ruinas.gd:29` (rejilla del relieve) y `tramo_ruinas.gd` (`mapa()`).

Consecuencias que se comprueban con la prueba unitaria (ver CA):
- Toda celda de la cámara, del pasillo desde x = 11 y de la salida es del tramo 3 (`dueno()`).
- El bosque del tramo 2 ya se filtra solo en lo que es de otro (`ConstructorBosque._se_queda`): ningún árbol suyo cae dentro de la cámara ni a menos de ~1 m de su muro. Se comprueba, no se supone.
- Las alturas del tramo 2 (máx. +9 en el foso, +8,5 en la sala) no sobrescriben las del tramo 3 en x ≥ 11 (`muestra()` toma el máximo de los tramos que pisan cerca: mirar la costura de la altura).
- El relieve del tramo 3 sigue la regla de `CampoRuinas`: fuera de lo pisable es una ladera que cae, se recorre de noroeste a sureste y **nunca tapa** a quien está detrás. Al norte y al oeste los muros de 5 m son la pared; al sur y al este (≤ 1 m) la ladera cae y ningún árbol asoma sobre el pretil del lado de la cámara.
- Implementación del relieve: `CampoRuinas` está atado a `MapaRuinas`. No se duplica: se saca el algoritmo común (rejilla de 0,5 m, distancia con signo, ladera) a una clase que reciban las formas por parámetro, o `CampoCamara` hereda/comparte lo mínimo. Lo decide quien implemente, sin cambiar el relieve del tramo 2 (lo prueba `prueba_mapa_ruinas` y la batería).

### Estructura del código

- `mapa_camara.gd` — `MapaCamara` (RefCounted; datos puros): `FORMAS`, `PENDIENTES`, `MUROS`, objetos, `BEATS`, `FIN_A/B`, `zona_en()`, `suelo_en()`, `altura()`, `transitable()`, como `MapaRuinas`.
- `tramo_camara.gd` — `TramoCamara` (Tramo): suelo, `DecoradoCamara` (cajas de muro con material del kit, columnas, media columna, braseros, arco, pila, antorcha, vasija, panel), bosque, esparcido, `Marker3D`s, `FinProvisional` (con `puerta` null: ya no depende de la puerta, que está en otro tramo), `apagar()` (pone `fin.process_mode = DISABLED`; los guiones que cruzan el tramo probando otra cosa lo llaman).
- `NivelTutorial`: `var camara: TramoCamara` y `agregar_tramo(camara, "Tramo3", MapaCamara.DESPLAZAMIENTO)` tras el tramo 2 (orden de la lista = prioridad de `dueno()`; el tramo 3 va el último).
- `TramoRuinas`: se **quita** `fin` y su `FinProvisional` (la puerta de la sala del foso deja de mostrar «Continuará…»). `FIN_A`/`FIN_B` de `MapaRuinas` se borran.
- `MapaRuinas.BEATS` conserva `T2_B20` (la puerta, x = 119,5).
- Las columnas, braseros, panel y arco usan `KitDrazgo.crear()`; los muros de 5 m son `BoxMesh` + colisión de caja (`Capas.ESCENARIO`), con el material de piedra del kit (`KitDrazgo.material`) y mallas/formas por `Recursos.obtener()`. Cuando llegue `kit-drazgo-camara` se cambian por sus piezas.
- Colisión de personajes del tramo: nada nuevo (cápsula); los muros, cajas; las columnas, prisma del kit.

### Casos límite

- Cruzar la costura x₃ ≈ 11–12 en ambos sentidos (también volver atrás): sin pared invisible, sin salto de altura, sin escalón de más de 0,05 m.
- Volver atrás a descansar al memorial de K desde ② o desde la cámara: se puede y se vuelve a subir.
- Morir en el tramo 3 (hoy solo cae desde fuera, no hay enemigos): reaparece en el memorial de K (último checkpoint, el CP del foso). Sin cambios en el sistema.
- Con las armas guardadas, mando o teclado: el recorrido es solo andar; nada nuevo.
- Los guiones que pisan el tramo 3 sin quererlo (los del foso): usan `apagar()` o no llegan a él.
- `Continuará…` en la demo (tras `change_scene`): conserva esperanza y oro como hoy (`EstadoJuego`). Sigue siendo la excepción admitida a la norma de mundo continuo (temporal).

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Salida norte en el greybox | Abierta: se llega andando al «Continuará…» | Bloqueo provisional: impediría llegar a ⑩ y a la línea de z = 5, que es el criterio de «hecha». Riesgo: se puede saltar la sala andando hasta que `t3-ritual-fase1` cierre la entrada (sello de entrada) y `t3-derrota-sombrero` el sello de salida. **Anotado para esas tareas.** | Álvaro |
| Cámara en la sala | No cambia en el juego; solo se fija a mano en las fotos de `t3_limites` el encuadre de `tutorial_03_vistas.png` | `EncuadreZona` ×1,3 ahora: habría que quitarlo en `t3-fases-vuelo` y el foco sigue siendo el caballero | Álvaro |
| Costura | Recortar `MapaRuinas.MAPA` a 125 de ancho; el tramo 3 empieza en x = 11 | Dejarlo y compensar en `NivelPorTramos.dueno()` (un caso especial en el compositor): el recorte es una constante y se prueba con una unitaria | Claude |
| Muros | Cajas con material del kit, sin pieza nueva | Esperar a `kit-drazgo-camara`: bloquearía la tarea; las piezas monumentales (4×1×5, 2×1×5) existen solo allí | Claude |
| Pila y media columna | Prismas con material del kit y llama blanca simple (`Fuego`) | Modelarlas: son piezas de `kit-drazgo-camara` | Claude |
| Nombre de clase | `TramoCamara` / `MapaCamara` / `DecoradoCamara`, nodo `Tramo3` | `TramoCamaraLlama`: más largo sin ganar nada | Claude |

## Impacto en lo existente

- **`FinProvisional` del tramo 2 desaparece.** Todo lo que lo nombra cambia: `tramo.fin` en `t2_atmosfera`, `t2_exploracion`, `t2_foso_caida`, `t2_foso_cinematica`, `t2_foso_muerte`, `t2_foso_sorpresa`, `t2_limites` (los que hacen `nivel.santuario.fin.process_mode = DISABLED` pasan a `nivel.camara.apagar()`), `t2_foso_devolver` (líneas ~128 y ~309–314: «la puerta cerrada no se pasa ni da el Continuará» → con la puerta cerrada no se pasa; abierta, se llega a la costura sin carga; el «Continuará…» se comprueba ya en `t3_recorrido`), `t2_recorrido` (termina en ⑳ = la puerta, ya sin «Continuará…»; la parte final, que ve la demo, pasa a `t3_recorrido`), `tutorial_costura`, `tutorial_memorial` (CA8: «Continuará…» tras la puerta), `tutorial_ruinas`, `secuencia_ruinas.gd` (comprobar la mención). Se leen con `grep -n "fin\b\|Continuar"` y se adaptan una a una.
- `t2_recorrido` usa `_andar` hasta `Vector2(123, 27.5)`: ahora llegar a ⑳ y parar; `t3_recorrido` arranca desde (8, 43) (¡la puerta abierta con `abrir_ya()`!) y sigue hasta z = 5.
- `cobertura.txt`: filas para `mapa_camara`, `campo_camara`/relieve compartido, `tramo_camara`, `decorado_camara` y los dos guiones nuevos; el relieve compartido arrastra a los guiones del tramo 2.
- Ficha `tutorial` y `mundo_continuo`: «Tras la puerta, “Continuará…”» pasa al tramo 3. La zona `t3_camara` está en `NivelTutorial._al_reaparecer` por zona: sin enemigos, no hace nada hoy.
- **Rendimiento:** se añade un tramo de ~40 × 50 m con bosque propio. Se mide el arranque antes y después (`tutorial_rendimiento` y el log `NivelTutorial: construido en N ms`, con `--verbose`; medias de 3 ejecuciones). Si sube más de 1 s: **parar y preguntar a Álvaro** antes de cachear, repartir o cargar por proximidad (`CLAUDE.md`).
- Radios: los de columnas, pila y braseros van en metros porque son piezas de escenario, no de personajes (la regla de «radio en personajes» es solo para personajes y áreas de combate).

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/scripts/escenario/mapa_camara.gd` (nuevo) | datos del tramo 3 y consultas |
| `juego/scripts/escenario/tramo_camara.gd` (nuevo) | el tramo |
| `juego/scripts/escenario/decorado_camara.gd` (nuevo) | muros de caja, columnas, braseros, arco, pila… |
| `juego/scripts/escenario/campo_ruinas.gd` y posible `campo_camara.gd` | compartir el algoritmo del relieve sin duplicarlo |
| `juego/scripts/escenario/mapa_ruinas.gd` | `MAPA` a 125 de ancho; quitar `FIN_A/FIN_B` |
| `juego/scripts/escenario/tramo_ruinas.gd` | quitar `fin` y su `FinProvisional` |
| `juego/scripts/escenario/nivel_tutorial.gd` | `camara: TramoCamara`, `agregar_tramo(…, "Tramo3", …)` |
| `juego/scripts/escenario/fin_provisional.gd` | quitar el «lo último diseñado, ⑳» del comentario; sigue aceptando `puerta` opcional |
| `juego/scripts/escenario/atmosfera_ruinas.gd` | solo si la comprobación de `MAPA.has_point` cambia el comportamiento en x 125–127 |
| `juego/pruebas/unitarias/prueba_mapa_camara.gd` (nuevo), `prueba_tramos.gd`, `prueba_mapa_ruinas.gd` | ver Pruebas |
| `juego/pruebas/guiones/t3_recorrido.gd`, `t3_limites.gd` (nuevos) + los guiones de «Impacto» | ver arriba |
| `juego/pruebas/cobertura.txt` | filas nuevas |
| `ia/conocimiento/…` | ver «Conocimiento» |

## Conocimiento

- **Leer para implementar:** `mecanicas/mundo_continuo.md`, `mecanicas/tutorial.md` (solo lo del final del recorrido), `estructura/escenario_tramos.md`, `estructura/pruebas.md`; `docs/arquitectura.md` §7; `docs/niveles/tutorial_03_prompt.md` §2–§3 y beats ①, ②, ⑩; `docs/niveles/tutorial_03_nivel.json`. Código: `tramo.gd`, `tramo_ruinas.gd`, `nivel_por_tramos.gd` (`dueno`, `muestra`), `constructor_bosque.gd` (`_se_queda`), `campo_ruinas.gd`, `decorado_ruinas.gd`, `kit_drazgo.gd`, `mapa_ruinas.gd` (formas, `zona_en`, `suelo_en`), `prueba_mapa_ruinas.gd`, `t2_recorrido.gd`, `t2_limites.gd`.
- **Actualizar o crear al terminar:** `escenario_tramos` (fichas de `TramoCamara`, `MapaCamara`, `DecoradoCamara`, el relieve compartido; quitar `fin` del tramo 2 y el `FinProvisional` en la puerta); `mundo_continuo` (tramo 3, desplazamiento, `MapaRuinas.MAPA` a 125, «Continuará…» en z = 5, pruebas y palabras clave `cámara de la llama`, `jefe`, `tramo 3`); `tutorial` (el final); `pruebas` (guiones nuevos); `INDICE.md` de estructura (palabras clave); `docs/niveles/tutorial_03_prompt.md` si algo del diseño cambia al implementar.
- **Corregido durante el refinado:** nada (las fichas leídas coinciden con el código).

## Arte y sonido

No aplica (greybox). Piezas del kit que ya existen: `columna_rota`, `brasero`, `arco`, `panel_relieve`, `peldano_4/2`, `losa_*`. Fotos de validación en `arte/previews/tutorial_03/greybox/` (una por beat, `B01`…`B10`, más las cuatro esquinas con el encuadre de combate). Referencias: `docs/niveles/tutorial_03_mapa.png`, `tutorial_03_vistas.png`.

## Plan de implementación

1. **Medir el arranque antes** (`tutorial_rendimiento` y el log de `NivelTutorial`, 3 ejecuciones) y anotarlo en `PROGRESO.md`.
2. `MapaCamara` con formas, alturas, muros, objetos, beats, zona y consultas, y su unitaria `prueba_mapa_camara`.
3. Relieve del tramo 3: compartir el algoritmo de `CampoRuinas`; el tramo 2 sigue idéntico (`prueba_mapa_ruinas` y guiones del tramo 2 en verde).
4. `TramoCamara` con suelo, bosque, esparcido y marcadores; `NivelTutorial` lo añade y `MapaRuinas.MAPA` se recorta a 125. Pruebas de costura y del dueño en `prueba_tramos`.
5. `DecoradoCamara`: muros de caja, pila, columnas rotas, media columna, braseros, arco, antorcha, vasija y panel.
6. `FinProvisional` al tramo 3 (línea z = 5) y fuera del tramo 2; `apagar()`; adaptar los guiones existentes.
7. Guiones `t3_recorrido` y `t3_limites` con sus fotos; ajustar a mano el encuadre en una captura.
8. Medir el arranque después; si sube más de 1 s, parar y preguntar.
9. Actualizar el conocimiento (sección «Conocimiento») e índices; `cobertura.txt`.
10. `pruebas.bat cambios` en verde (y, por tocar el relieve, la completa si cae a ella).

## Criterios de aceptación

- [x] **CA1** — Todo punto de `FORMAS` del tramo 3 tiene la altura de §2 (pasillo 8,5, escalinata de 8,5 a 10, cámara y salida 10), ninguna pendiente > 16,5° y la escalinata mide 14° ± 0,5°. · *Prueba unitaria `prueba_mapa_camara`.*
- [x] **CA2** — Costura: de x₃ = 8 a 14 en z = 43 se camina de continuo (`transitable ≥ 0` en cada punto, altura sin saltos > 0,05 m) y el pasillo empieza en 11. · *`prueba_tramos` (y `prueba_mapa_camara`).*
- [x] **CA3** — El dueño de toda celda de pasillo (x ≥ 11), cámara y salida es el tramo 3; en particular la franja 12 ≤ x < 13 de la cámara no es del tramo 2. · *`prueba_tramos`, rompiéndola a propósito (devolver `MapaRuinas.MAPA` a 127).*
- [x] **CA4** — Ningún árbol, ni de la ladera del tramo 2 ni del tramo 3, cae dentro de la cámara, del pasillo ni de la salida, ni a menos de 1 m de un muro por dentro. · *Guion `t3_limites` (recorre los árboles de `copas` y los troncos con colisión) y `prueba_mapa_camara` (`admite_arbol`).*
- [x] **CA5** — `zona_en()` da `t3_camara` solo dentro del octógono y `&""` en pasillo y salida. · *`prueba_mapa_camara`.*
- [x] **CA6** — Existen `T3_B01`…`T3_B10` en las coordenadas de §4 y el `Marker3D` queda a la altura del suelo. · *`t3_recorrido`.*
- [x] **CA7** — Con la puerta del foso abierta (`abrir_ya()`), el caballero anda desde ① hasta ⑩ sin pérdida de control, sin fundido ni carga, sin atascos y siempre con los pies en el suelo. · *Guion `t3_recorrido`.*
- [x] **CA8** — Al pisar la línea z = 5 (x 18–22) sale «Continuará…», se carga la demo y llegan la esperanza y el oro; antes de ella, no. En el tramo 2 ya no hay «Continuará…» en la puerta. · *`t3_recorrido` y `t2_foso_devolver`.*
- [x] **CA9** — Desde ningún punto de la cámara ni del pasillo un muro, una columna alta o un árbol tapa al caballero (los muros altos están al norte y al oeste; sur y este ≤ 1 m). · *`t3_limites`: para una malla de puntos de la sala, el rayo desde la cámara isométrica al caballero no choca con `Capas.ESCENARIO` por encima de él.* *(Hecho: se mira la cámara, el pasillo y la escalinata; la salida, tras el arco, queda detrás de los muros de 5 m vista desde la cámara de juego y los muros se desvanecen.)*
- [x] **CA10** — Con el encuadre de combate (40°, 14,3 m de alto visible, fijado en el guion) se ven las cuatro esquinas P1–P4 en una captura. · *Fotos en `arte/previews/tutorial_03/greybox/` y «lo valida Álvaro mirándolas».*
- [x] **CA11** — Los muros y los límites paran al caballero: no se sale de la cámara, el pasillo ni la salida, por mucho que se empuje en 8 direcciones. · *`t3_limites`.*
- [x] **CA12** — `apagar()` del tramo 3 desactiva el `FinProvisional`; los guiones que cruzan el tramo (los del foso) lo llaman. · *Guiones del tramo 2 en verde.*
- [x] **CA13** — El arranque no sube más de 1 s respecto a `main`. · *`tutorial_rendimiento`, antes y después; si sube, se pregunta a Álvaro.* *(Medido: nivel construido 2553 → 3054 ms; arranque del guion 4050 → 4610 ms: +0,55 s.)*
- [x] **CA14** — El tramo 2 no cambia: `prueba_mapa_ruinas` y los guiones `t2_*` y `tutorial_*` en verde; ningún `ERROR` ni fuga de memoria; `prueba_conocimiento` verde (archivos nuevos en sus fichas). · *`pruebas.bat cambios`.* *(`pruebas.bat cambios`: TODO BIEN, 0 fallos, 654 s.)*
- [ ] **CA15** — Álvaro anda de la puerta del foso a ⑩ en el editor y lo da por bueno. · *Lo valida Álvaro jugando.*

## Pruebas

- **Nuevas:** `prueba_mapa_camara` (CA1, CA2, CA5), `t3_recorrido` (CA6–CA8, fotos B01–B10 y «continuara»), `t3_limites` (CA4, CA9, CA10, CA11, fotos de las cuatro esquinas).
- **Ampliadas:** `prueba_tramos` (CA2, CA3).
- **Adaptadas:** `t2_recorrido`, `t2_foso_devolver`, `tutorial_costura`, `tutorial_memorial`, `tutorial_ruinas` y los de la lista de «Impacto».
- **Validar rompiendo:** devolver `MapaRuinas.MAPA` a 127 (CA3 debe fallar); subir un muro del sur a 5 m (CA9); quitar el recorte del relieve; mover un beat un metro a un muro (CA7 atasco).

## Riesgos

- **Recortar `MapaRuinas.MAPA`** toca el reparto de celdas del tramo 2: puede cambiar un árbol o una losa en la costura y mover los árboles del bosque del tramo 2 (`ConstructorBosque` reparte en el dibujo; recortar lo cambia). Se comprueba con las pruebas del tramo 2 y una captura de la costura antes y después.
- **Compartir el relieve** (`CampoRuinas`): si el cambio es grande, parar y preguntar: el criterio es no cambiar ni un valor del tramo 2.
- **Salida abierta** (decisión de Álvaro): el jugador puede saltarse la sala hasta `t3-ritual-fase1`.
- **Arranque:** el segundo tramo con bosque suma tiempo; ver CA13.
- **Los guiones del tramo 2** son muchos y largos (`pruebas.bat` completa ≈ 4–5 min): usar `cambios` y `<guion>…` para iterar.

## Preguntas abiertas

- (Ninguna que cambie lo que se construye.) Valores por defecto: `MAPA = Rect2(11, 0, 40, 50)`; muros del sur y del este de 1 m.

## Historial

- 2026-12-17 — creada.
- 2026-12-17 — aprobada por Álvaro.
- 2026-12-17 — implementada; CA15 pendiente de Álvaro.
