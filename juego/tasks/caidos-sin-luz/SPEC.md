# Caballeros caídos del sendero, sin foco de luz

- **Tarea:** `caidos-sin-luz`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-12 · **Última revisión:** 2026-12-12

## Petición original

> Seguimos teniendo dos caballeros caídos en el camino que sal del campamento iluminados por un foco, antes del carro.
> Esto da la sensación de que tienen algo que darnos, cuando son puto atrezo. Hay que eliminar ese foco de luz en
> ambos. Te paso captura.

Captura: `recursos/sentado_con_foco.png` (un caballero sentado de noche dentro de un círculo de luz fría en el suelo).

## Resumen

En el tutorial, dos caballeros sentados contra un árbol (`SentadoSalida` y `SentadoCurva`) tienen encima un haz de luna
propio. Se quitan esos dos haces; los cuerpos se quedan igual.

## Experiencia de juego buscada

La luz promete algo: lo que tiene un haz importa (las armas de ②, el claro del combate). Los caídos son decorado y no
deben llamar a acercarse. Se siguen descubriendo al pasar, con la luna que acompaña al caballero (`LunaJugador`, 7 m de
radio).

## Alcance

- **Incluye:** quitar los dos últimos elementos de `MapaTutorial.HACES`; ajustar pruebas, comentarios y documentos.
- **No incluye:** mover, quitar o cambiar los cuerpos, sus armas rotas o sus árboles; tocar los otros cuatro haces, las
  luciérnagas, la luna del caballero o el farol de ④ (`Farol1` / `FarolSentado`); compensar con otra luz.

## Diseño

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Haces que se quitan | `[Vector2(18.1, 27.85), 1.5]` y `[Vector2(18.6, 19.3), 1.5]` | no | `MapaTutorial.HACES` |
| Haces que quedan (centro) | 4: `(14.5, 37.5)`, `(42, 8)`, `(53, 18.5)`, `(63.5, 32.5)` | no | `MapaTutorial.HACES` |
| Distancia mínima de un haz a un sentado | radio del haz + 1 m | sí | `prueba_mapa_tutorial.gd` |

### Casos límite

- `AtmosferaTutorial._haces()` recorre la lista: no hay que tocarlo. Los nodos `Haz5` y `Haz6` dejan de existir.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Qué hacer con los focos | Quitarlos | Atenuarlos: seguirían señalando el cuerpo | Álvaro |
| Que los cuerpos queden más oscuros | Se acepta (los haces se añadieron en `mas-mejoras-tutorial` porque quedaban en sombra) | Otra luz: repetiría el problema | Claude |
| Farol de ④ (otro caído, antes del carro) | Se queda: la petición habla de dos focos, y es un farol visible que guía | Quitarlo o apagarlo: ese tramo quedaría más oscuro | Álvaro |

## Impacto en lo existente

Revierte una decisión de `mas-mejoras-tutorial` («se acepta un haz de luna pequeño»). Ese SPEC no se toca: es historia.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/scripts/escenario/mapa_tutorial.gd` | `HACES`: fuera los dos últimos; su comentario, sin los sentados y diciendo que el decorado no lleva haz |
| `juego/pruebas/unitarias/prueba_mapa_tutorial.gd` | `prueba_atmosfera()`: 6 → 4 haces; ningún haz sobre un sentado |
| `juego/pruebas/guiones/tutorial_atmosfera.gd` | «seis haces» → cuatro (la cabecera ya dice cuatro) |
| `docs/niveles/tutorial_01.md` | «Más mejoras» (l. 65-66): quitar la mención a los dos haces |

## Conocimiento

- **Leer para implementar:** `ia/conocimiento/mecanicas/tutorial.md`; `ia/conocimiento/estructura/escenario_niveles.md`
  (solo `MapaTutorial` y `AtmosferaTutorial`).
- **Actualizar al terminar:** `mecanicas/tutorial.md`: la regla «los haces de luna solo señalan lo que importa; los
  caballeros sentados no llevan» y `caidos-sin-luz` en «Historia».
- **Corregido durante el refinado:** `estructura/escenario_niveles.md` (faltaban `HACES` y demás datos de atmósfera) y
  palabras clave «caballero sentado, foco, haz de luna» en `mecanicas/INDICE.md`.

## Arte y sonido

No aplica.

## Plan de implementación

1. Ajustar las dos pruebas y verlas fallar con los seis haces actuales.
2. Quitar los dos haces y corregir el comentario de `HACES`.
3. Actualizar `docs/niveles/tutorial_01.md` y el conocimiento.
4. `pruebas.bat` completo y fotos de los sentados para Álvaro.

## Criterios de aceptación

- [x] **CA1** — Quedan cuatro haces y ninguno cae sobre un caballero de `SENTADOS`. · *Cómo se comprueba:* unitaria
  `prueba_mapa_tutorial` y guion `tutorial_atmosfera`.
- [ ] **CA2** — Sin círculo de luz propio bajo `SentadoSalida` y `SentadoCurva`. · *Cómo se comprueba:* fotos
  `sentado_*` del guion `tutorial_decorado` con `--capturas`; las valida Álvaro.
- [x] **CA3** — La batería, en verde. · *Cómo se comprueba:* `pruebas.bat`.

## Pruebas

- `prueba_atmosfera()`: para cada haz y cada sentado (posición en `OBJETOS`), distancia > radio del haz + 1 m.
  Romper: volver a poner uno de los dos haces (debe fallar).
- `tutorial_atmosfera`: cuatro haces. Romper: lo mismo.

## Riesgos

- Que los cuerpos casi no se vean de lejos. Es lo buscado; se juzga en las fotos.

## Preguntas abiertas

Ninguna.

## Historial

- 2026-12-12 — creada y aprobada por Álvaro; el farol de ④ se queda.
- 2026-12-12 — implementada; batería en verde. CA2, a falta de que Álvaro valide las fotos (`arte/previews/tutorial/caidos_sin_luz/`).
