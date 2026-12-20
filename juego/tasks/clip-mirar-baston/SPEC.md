# Clip `mirar_baston`: el caballero mira el cristal de su bastón

- **Tarea:** `clip-mirar-baston`
- **Estado:** implementada
- **Creada:** 2026-12-20 · **Última revisión:** 2026-12-20

## Petición original

> Un clip nuevo del caballero para la primera vez que lanza fuego con el bastón: se lleva el bastón a los ojos y mira su
> cristal antes de disparar. [...] Se llama `mirar_baston` y dura 0,9 s (22 fotogramas a 24 fps). Va en el mismo .glb del
> caballero. Se añade a `ANIMS` desde el script de Python. Empieza en el reposo con el bastón en la mano; sube el bastón
> hasta la altura del yelmo, con el cristal delante de la cara; el yelmo se inclina hacia él y se queda mirándolo (~8
> fotogramas, con balanceo leve). Acaba en la pose de inicio del clip con el que hoy se lanza la bola. Marca el
> fotograma en que el cristal queda delante de la cara y apúntalo en `docs/hechicero.md`. Comprueba las holguras.
> Primero, hoja de tres poses y GIF desde la cámara del juego, con la túnica; espera mi visto bueno.

## Resumen

Un clip de 22 fotogramas, solo con la túnica, que `docs/niveles/tutorial_04_prompt.md` ③ («Primer fuego») usará la
primera vez que el jugador lance una bola con el bastón. Esta tarea es **solo arte** (clip, `.glb`, hoja, GIF, ficha);
el código que lo reproduce y enciende el cristal es de la tarea del tutorial 4.

## Alcance

- **Incluye:** el clip en `animaciones_v3.py` y en `ANIMS`, el `.glb` regenerado y copiado a `juego/arte/caballero/`,
  holguras con `comprobar_choques.py`, hoja de tres poses y GIF en `arte/previews/hechicero/`, y las fichas.
- **No incluye:** el disparador en el código del juego, el encendido del cristal ni `EstadoJuego.primer_fuego_visto`.

## Diseño

Pose inicial = reposo con el bastón en la mano (fotograma 1 vacío, como en todos los clips). **Pose final = la pose
«recoge» de `lanzar` (su fotograma 6)**, decidido por Álvaro: el motor podrá enlazar saltando a `lanzar` desde su
fotograma 6 (la bola sale en el 9, ≈ 0,125 s después) sin salto de pose. El hechicero no sube nada por encima del
hombro con el ala ancha del sombrero: el bastón se lleva por delante del pecho y de la cara, **por debajo del ala**.

| Fotogramas | Qué ocurre |
|---|---|
| 1 | Reposo |
| 1–7 | El bastón sube por delante hasta el cristal ante la cara; la cabeza se inclina hacia él |
| **8** | **Cristal delante de la cara** (el código lo encenderá aquí; el motor lee este número) |
| 8–15 | Se queda mirándolo (8 fotogramas), con balanceo leve de cabeza, torso y bastón |
| 15–22 | Baja el bastón a la pose «recoge» de `lanzar` |

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Duración | 22 fotogramas (0,917 s), sin bucle | no | `ANIMS["mirar_baston"]` |
| Fotograma del cristal | 8 | sí | constante `F_MIRAR_BASTON` en `animaciones_v3.py` y `docs/hechicero.md` |
| Exportar | solo `PERSONAJE == "caballero"` | no | `ANIMS` |

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Pose final | «recoge» de `lanzar` (fotograma 6) | Reposo: añade ~0,37 s de espera y baja el bastón para volver a subirlo | Álvaro |
| Proceso | Spec corto + prototipo en esta rama antes de aprobar | Solo SPEC: la hoja llegaría más tarde | Álvaro |
| Altura del bastón | Por debajo del ala del sombrero | Más alto: el ala es muy ancha y la lección de `arte_reglas` prohíbe levantar brazos junto a la cabeza | Claude |
| Posición en `ANIMS` | Antes de `rodar`, `recibir_dano` y `caer_bocabajo` | Al final: cambia el reposo del `.glb` y la bola sale del suelo | Claude |

## Conocimiento

- **Leer:** `ia/conocimiento/estructura/arte_reglas.md`, `arte.md`, `docs/caballero.md` (tabla de clips),
  `docs/hechicero.md` (holguras), `docs/niveles/tutorial_04_prompt.md` ③.
- **Actualizar al terminar:** `docs/caballero.md` (fila de `mirar_baston` y el nuevo total de clips), `docs/hechicero.md`
  (fotograma del cristal y fila de holguras), `ia/conocimiento/estructura/arte.md` si cambia algún comando.
- **Corregido durante el refinado:** nada.

## Arte

Clip `mirar_baston`; holguras que medir con `comprobar_choques.py -- mirar_baston` con la túnica: bastón–rostro,
bastón–sombrero (ala y copa), mangas–cabeza, bastón–capa, bastón–suelo. Todas ≥ 0.
Vistas: `arte/previews/hechicero/mirar_baston_hoja.png` y `mirar_baston.gif` (cámara del juego).

## Plan de implementación

1. Prototipo del clip y hoja de tres poses (fotogramas 1, 8, 22) + GIF → **visto bueno de Álvaro**.
2. Ajustar lo que pida; holguras ≥ 0; comprobar que `lanzar` y los demás clips no cambian.
3. Regenerar el `.glb`, copiarlo a `juego/arte/caballero/`, importar y `pruebas.bat cambios`.
4. Actualizar el conocimiento.

## Criterios de aceptación

- [x] **CA1** — `mirar_baston` existe, 22 fotogramas, sin bucle, en el `.glb` regenerado · *Álvaro: hoja + GIF; guion de pruebas*
- [x] **CA2** — Holguras ≥ 0 en todos los fotogramas · *`comprobar_choques.py`*
- [x] **CA3** — Último fotograma = pose «recoge» de `lanzar` (diferencia de huesos < 1 mm) · *medido*
- [x] **CA4** — Los otros clips y el reposo del `.glb` no cambian · *`huella.py` / comparación*
- [x] **CA5** — Fotograma del cristal anotado en `docs/hechicero.md` · *lectura*

## Riesgos

- El ala del sombrero y el rostro vacío quedan muy cerca del cristal: puede salir poco legible el «mirar». Se afina viendo la hoja.

## Historial

- 2026-12-20: creado. Prototipo aprobado por Álvaro viendo hoja y GIF (bastón más horizontal tras su corrección: cristal ante el pecho, bajo el ala).
- 2026-12-20: aprobada.
- 2026-12-20: implementada (CA1–CA5 cumplidos; CA4 medido con `comprobar_choques.py` en `main` y en la rama: idéntico).

## Estado del prototipo (para /game-implement)

Ya hecho en esta rama, sin commit: `mirar_baston()` y `RECOGE_LANZAR` en `arte/personajes/caballero/animaciones_v3.py`
(entrada en `ANIMS` antes de `ataque_caida`), `.glb` regenerado y copiado a `juego/arte/caballero/` e importado, hoja
y GIF en `arte/previews/hechicero/` (`mirar_baston_hoja.png`, `mirar_baston.gif`). Pose aprobada: mano `br(-0.12,-0.94,0.14)`,
bastón `bast((0.3,-0.84,0.44),(0,0,1))`, cabeza 14° hacia delante. Holgura mínima con la túnica 1,3 cm (manga–cara).
**Falta:** comprobar CA4 (los demás clips y el reposo no cambian), mover `mirar_baston` antes de `rodar`/`recibir_dano`/`caer_bocabajo`
si no lo está, `pruebas.bat cambios`, y actualizar `docs/caballero.md` (fila), `docs/hechicero.md` (fotograma 8 del cristal,
fila de holguras) y `ia/conocimiento/estructura/arte.md`.
