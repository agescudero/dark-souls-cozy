# <Título de la tarea>

- **Tarea:** `<NOMBRE_TAREA>`
- **Estado:** borrador <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** AAAA-MM-DD · **Última revisión:** AAAA-MM-DD

## Petición original

> La petición de Álvaro, tal cual.

## Resumen

2–4 frases: qué se construye y para qué.

## Experiencia de juego buscada

Qué debe sentir el jugador; cómo se ve, cómo suena y cómo se controla. («No aplica» si la tarea no se nota al jugar.)

## Alcance

- **Incluye:** ...
- **No incluye:** ... (lo que se deja fuera a propósito, para que nadie lo añada por su cuenta)

## Diseño

Reglas y comportamiento detallados.

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive (clase, constante, recurso) |
|---|---|---|---|
| ... | ... | sí / no | ... |

### Casos límite

- ...

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién (Álvaro / Claude) |
|---|---|---|---|
| ... | ... | ... | ... |

## Impacto en lo existente

Contradicciones detectadas con lo existente y cómo se resuelven.

### Archivos que se tocarán

| Archivo | Qué cambia (función o sección, si se sabe) |
|---|---|
| `juego/scripts/...` | ... |

## Conocimiento

Para que `/game-implement` lea solo lo necesario (ver `ia/comandos/mantener_conocimiento.md`).

- **Leer para implementar:** `ia/conocimiento/mecanicas/<ficha>.md`, `ia/conocimiento/estructura/<ficha>.md`, …
- **Actualizar o crear al terminar:** `<ficha>` (qué cambia), `<ficha nueva>` (añadirla al índice), palabras clave nuevas.
- **Corregido durante el refinado:** (fichas que estaban incompletas o mal y se arreglaron; o «nada»).

## Arte y sonido

Modelos, piezas, animaciones (clip, duración, fotogramas clave), holguras que hay que medir, sonidos por evento.
(«No aplica» si no aplica.) Referencias: `recursos/<imagen>.png`.

## Coste de rendimiento

Obligatorio si la tarea añade o cambia arte o un nivel; si no, «No aplica». Directrices y topes:
`ia/conocimiento/estructura/arte_reglas.md`, «Coste y ahorro».

- **Qué se añade:** modelos (superficies y triángulos previstos), copias a la vista, luces (y cuáles con sombra),
  partículas.
- **Qué directrices de ahorro se aplican.**
- **Punto de referencia que lo ve** y órdenes de dibujo esperadas. Una zona nueva dice cuál la cubre o añade el suyo.
- **Medido al implementar:** antes → después (`pruebas.bat rendimiento`).

## Plan de implementación

1. Paso que deja el juego funcionando.
2. ...
N. Actualizar el conocimiento (fichas de la sección «Conocimiento» e índices).

## Criterios de aceptación

- [ ] **CA1** — ... · *Cómo se comprueba:* prueba unitaria `prueba_<tema>.gd` / guion `<nombre>` / holguras / captura / Álvaro jugando
- [ ] **CA2** — ...

## Pruebas

**Bloques:** los de `juego/pruebas/cobertura.txt` que se pasan con `pruebas.bat cambios <bloques>` (la zona de la tarea y,
si cambia a propósito una mecánica que afecta hacia atrás, las que toca).

Unitarias y guiones nuevos o modificados, y qué se romperá a propósito para validar cada uno.

## Riesgos

- ...

## Preguntas abiertas

- (Vacía para poder aprobar, o con un valor por defecto aceptado en cada una.)

## Historial

- AAAA-MM-DD — creada.
