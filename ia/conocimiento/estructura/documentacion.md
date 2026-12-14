# Estructura: documentación del proyecto

> Qué hay en cada documento y en qué sección. **Lee solo la sección que necesites.** **Palabras clave:** docs, ficha,
> biblia, arquitectura, paleta, diseño, SPEC, PROGRESO, referencia, pendiente, mundo, mapa, Lordania.

## `docs/`
| Documento | Secciones | Para qué |
|---|---|---|
| `arquitectura.md` | 1 Hexagonal no; «llamar hacia abajo, señales hacia arriba»; carpetas · 2 Jerarquía, composición, equipo como datos, contrato golpeable · 3 Evitar duplicación · 4 Memoria y estabilidad (excepciones de `static var`) · 5 Tipado · 6 Estrategia de pruebas | El porqué de las reglas de código de CLAUDE.md |
| `biblia_arte.md` | Estilo · Acabado e iluminación · Proporciones · Rostros · Qué se modela bien por código · Construcción · Maderas · Paletas (caballero, capitán, corte, hechicero v2, mago negro, Rumes) · Animación | Estilo visual y paletas |
| `caballero.md` | Diseño · Estructura · Clips (incl. «Aturdido», «Combo de 5 ataques» con su tabla de preparación, impacto y encadenado) · Historia de versiones · Armas guardadas · Pendiente | Protagonista |
| `hechicero.md` | Diseño · Tela con muelles · Holguras | Túnica de mago (v2) |
| `mago_enemigo.md` | Diseño (v1.1, v1.3) · Piezas · Pivotes propios · Clip `lanzar` · Holguras | Túnica v1 (fuera del juego) |
| `estatua_diosa.md` | Diseño · Medidas · Material y estados | Estatua de Elanda (la diosa) y sus variantes |
| `mago_negro.md` | Diseño · Medidas · Clips · La derrota · Para la tarea de la pelea (fotogramas) | Mago negro v2, minijefe (modelo y clips; sin pelea) |
| `drazgos.md` | Rasgos · Color · Piezas | Lenguaje visual de los drazgos y su kit de arquitectura |
| `esqueleto.md` | Diseño · Comportamiento en la demo · Sin escudo · Mago · Zonas · Sigilo · En el tutorial · Marioneta de boj | Esqueletos |
| `aldeano.md` | Diseño · Clips propios · Comportamiento · Muñeco de madera | Aldeanos |
| `realeza.md` | Diseño · Muñeco y animación · Medidas y control · Tronos · Pendiente · Muñeco de madera | Rey y reina |
| `capitan.md` | Diseño · Clips · Holguras (cómo medir lo que se **añade**) · Pendiente | Capitán |
| `rumes.md` | Diseño · Medidas · Clips | Los Rumes (raza): molde y tres variantes |
| `sacerdote.md`, `curandero.md`, `hechicero_oscuro.md` | Diseño · Medidas · Muñeco de madera | La corte |
| `stack.md` | Instaladas · Motor (Godot, física Godot Physics, la alternativa Unity) · Lenguaje · Más adelante | Herramientas y decisión de motor |
| `niveles/tutorial_01.md` | En una frase · Recorrido · Cómo está hecho · Pruebas · Pendiente | Resumen del tutorial |
| `niveles/tutorial_01_audio.md` | Ambientes en bucle · Sueltos · Ya existentes · Pendiente | Sonido del tutorial |
| `mundo/lordania.md` | 0 En pocas líneas · 1 Decisiones · 2 Reglas del mundo (completar, viaje, atajos, corte en el exilio, drazgos, el Aullido) · 3 Progresión · 4 Las zonas · 5 Estatuas · 6 Duración y tamaño · 7 Lo que ya existe · 8 Riesgos · 9 Pendientes | Mapa del mundo (diseño base, no implementado). Mapa: `mundo/mapa_lordania.png`, generado por `mundo/mapa_mundo.py` |

## Otros
- `juego/README.md`: cómo jugar y controles; estructura «en clave Java»; el tutorial y la demo por dentro; el memorial;
  cómo está hecho el movimiento suave; mantenimiento. Solapa con estas fichas: consúltalo solo si una ficha remite a él.
- `juego/pruebas/LEEME.md`: la batería en detalle. `juego/audio/LEEME.md`: el audio.
- `juego/tasks/<tarea>/`: `SPEC.md` (qué se decidió y por qué), `PROGRESO.md` (bitácora) y `recursos/` de cada tarea
  del flujo `/game-*`. Ábrelos solo si una ficha cita la tarea y necesitas el porqué de una decisión.
- `juego/tareas/`: anterior al flujo (tarea programada del 7-12-2026). No se usa.
- `juego/tareas_pendientes.txt`: ideas de diseño aún no hechas (poblados…).
- `referencias/`: imágenes de referencia de Álvaro (solo consulta, no van al juego).
