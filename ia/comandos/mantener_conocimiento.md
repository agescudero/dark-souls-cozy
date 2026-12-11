# Mantener el conocimiento (`ia/conocimiento/`) — común a `/game-refine`, `/game-implement` y `/game-commit`

El conocimiento solo sirve si dice la verdad. Una ficha desfasada es peor que no tenerla: el agente la cree y no mira
el código. Por eso **cada comando deja las fichas al día con lo que ha tocado**, y la batería lo vigila en parte.

## Qué va y qué no
- **Va:** lo **implementado** (en `main` o en la rama de la tarea, que acabará en `main`): qué hace para el jugador,
  números con el campo del código donde viven, cómo está hecho a grandes rasgos, archivos y funciones de entrada,
  pruebas que lo cubren, tareas que lo cambiaron.
- **No va:** diseño sin implementar (va en el SPEC o en `juego/tareas_pendientes.txt`), alternativas descartadas y
  el porqué de las decisiones (van en el SPEC; la ficha cita la tarea), bitácora (va en `PROGRESO.md`), copias de
  `docs/` (se enlaza la sección).

## Cuándo, según el comando
| Comando | Qué actualiza |
|---|---|
| `/game-refine` | Lo que **descubre** al investigar: algo implementado que falta en una ficha, un número o una función que no coinciden con el código, una palabra clave que habría llevado antes a la ficha. Lo corrige ya (en el worktree) y lo anota en el SPEC, sección «Conocimiento». Además deja escrito en el SPEC qué fichas tendrá que tocar la implementación. |
| `/game-implement` | Lo que **añade o cambia**: fichas de mecánica afectadas o nuevas, fichas de estructura de cada archivo nuevo, movido, borrado o con funciones de entrada nuevas, y los dos índices. Es un paso de la verificación final, con la lista del SPEC como punto de partida. |
| `/game-commit` | Lo que **cambia al juntar ramas**: tras traer `main` a la rama, concilia las fichas que tocaron las dos (con ambos cambios, contrastando con el código ya fusionado) y comprueba que los índices siguen bien. |
| Cambio pequeño directo en `main` | Si cambia un número o un comportamiento que una ficha recoge, corrige esa ficha en el mismo cambio. |

## Cómo
- **Plantillas:** `ia/conocimiento/plantillas/ficha_mecanica.md` y `ficha_estructura.md`. Fichas en español, nombre
  en snake_case sin tildes.
- **Índices** (`mecanicas/INDICE.md`, `estructura/INDICE.md`): una fila por ficha, **en orden alfabético** (así dos
  ramas que añaden filas casi nunca chocan). Las palabras clave son las que usaría Álvaro al pedir algo: añade las de la
  petición de la tarea si no estaban.
- **Fichas de mecánica:** la tabla «Reglas y números» siempre con el campo del código (`Clase.campo`). Al cambiar un
  valor en el código, cambia la ficha. Una línea en «Historia» por tarea.
- **Fichas de estructura:** cada archivo de código, escena, sombreador, guion o script de arte aparece en la ficha de su
  dominio, con sus funciones de entrada (las que alguien buscaría con `grep -n`). Archivos de más de 400 líneas, con
  «Secciones». Un archivo que no encaja en ningún dominio: créalo en la ficha más cercana o crea una ficha nueva y
  añádela al índice.
- **Tamaño:** una ficha de más de ~8 KB se parte en dos (y se añaden al índice). Lo que no se lee no sirve.
- **Si tuviste que buscar fuera del índice** para encontrar algo, el índice falló: añade la palabra clave o la entrada
  que te habría llevado directo.
- **Si el código y la ficha no coinciden, manda el código** (salvo que el código sea el error de la tarea): corrige la
  ficha.

## Comprobaciones
- **Automática:** la unitaria `prueba_conocimiento` (va en `pruebas.bat` y en `pruebas.bat unitarias`) falla si un
  archivo del juego o del arte no aparece en ninguna ficha de estructura, si una ficha no está en su índice o si un
  enlace entre fichas está roto.
- **A mano** (al terminar `/game-implement` y en `/game-commit` si hubo choques): los números de las tablas de las
  fichas tocadas coinciden con el código.
