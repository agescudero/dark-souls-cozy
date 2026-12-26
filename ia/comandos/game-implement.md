# /game-implement — llevar un SPEC aprobado a código terminado

Etapa 2 del flujo. Entrada: la tarea (primera palabra de los argumentos; normalízala a kebab-case si hace falta).
En adelante, `<T>`.

## 0. Comprobaciones previas (si falla alguna, para y explica por qué)

- **Lo primero, entra en la rama de trabajo** `tarea/<T>` y su worktree, siguiendo `ia/comandos/rama_de_trabajo.md`.
  Si no existen (tarea anterior a este flujo, con el SPEC ya en `main`), se crean desde `main` igual que allí. Todo lo
  que sigue se hace dentro del worktree.
- Existe `juego/tasks/<T>/SPEC.md`. Si no, sugiere `/game-refine <T> <petición>`.
- Estado del SPEC:
  - `aprobada`: se empieza;
  - `en curso`: es una **reanudación** (ver abajo);
  - `borrador`: no se implementa; pide aprobarlo o pasar por `/game-refine`;
  - `implementada`: pregunta si es una ampliación; lo correcto es volver a `/game-refine` o crear otra tarea.
- «Preguntas abiertas» no puede tener ninguna que cambie lo que se construye. Si la hay, pregúntala o manda a
  `/game-refine`.
- **Reanudación:** si existe `juego/tasks/<T>/PROGRESO.md`, léelo y sigue desde el primer paso sin terminar. No repitas
  lo hecho. Así, si la sesión se corta, basta con relanzar el comando.
- Mira `git status` (en el worktree). Si hay cambios sin commit ajenos a la tarea, avísalo en una línea y sigue.
- Si el worktree aún no tiene `juego/.godot/`, importa el proyecto antes de la primera prueba (`rama_de_trabajo.md`).

## 1. Preparar (lectura mínima)

- Lee el SPEC entero.
- Lee **solo las fichas que cita su sección «Conocimiento»** y, del código, los tramos de los archivos que cita
  («Archivos que se tocarán»), localizados con `grep -n`. Si el SPEC no tiene esa sección (tarea antigua), usa los
  índices de `ia/conocimiento/` como dice el protocolo de lectura de `CLAUDE.md`, y anota en `PROGRESO.md` qué fichas usaste.
- Si vas a tocar modelos o animaciones: `ia/conocimiento/estructura/arte_reglas.md`. Si vas a escribir pruebas:
  `ia/conocimiento/estructura/pruebas.md` (y `juego/pruebas/LEEME.md`, «Añadir pruebas»).
- Pon el estado del SPEC en `en curso`.
- Crea la lista de tareas (TaskCreate) con los pasos del «Plan de implementación». Los dos últimos son siempre
  «Actualizar el conocimiento» y «Verificación final».
- Crea o actualiza `juego/tasks/<T>/PROGRESO.md` con el formato del final.

## 2. Bucle, paso a paso del plan

1. **Primero la prueba, cuando se pueda:** la unitaria (`juego/pruebas/unitarias/`) o el guion del piloto
   (`juego/pruebas/guiones/`) que comprueba el criterio de aceptación del paso.
2. **Implementa** con las reglas de código de `CLAUDE.md` y, si toca arte, con `arte_reglas.md`.
3. **Valida la prueba rompiendo el código a propósito.** Tiene que fallar; después restaura el código.
4. **Ejecuta** lo rápido mientras iteras (`pruebas.bat unitarias`, `pruebas.bat <guion>`, `pruebas.bat cambios <bloques>`) y lee
   `juego/pruebas/resultado.txt`, no la salida de la consola. El arte, con sus scripts de Blender y
   `comprobar_choques.py`: todas las holguras ≥ 0.
5. **Corrige y repite** hasta verde.
6. **Anota** en `PROGRESO.md`: paso hecho, archivos tocados, pruebas añadidas y decisiones menores. Si un archivo es
   nuevo, anótalo también: hará falta en la ficha de estructura.

**Freno contra bucles.** Si el mismo fallo sigue tras 3 intentos de arreglo distintos, deja de probar a ciegas:
anota en `PROGRESO.md` lo que has probado y lo que crees que pasa, y explícaselo a Álvaro.

**El diseño no se cambia aquí.** Los detalles técnicos que el SPEC no prevea los decides tú y los anotas. Si el SPEC
resulta contradictorio o imposible, o un cambio afectaría al diseño o al alcance, para y propón la corrección
(o vuelve a `/game-refine`). Si nadie puede responder (ejecución programada), no esperes: anota la duda en
`PROGRESO.md`, sigue con los pasos que no dependan de ella y déjala en el informe final.

## 3. Actualizar el conocimiento (obligatorio)

Sigue `ia/comandos/mantener_conocimiento.md`. Como mínimo:
- Las fichas de mecánica que lista el SPEC (o una nueva, añadida al índice): comportamiento, tabla de números con su
  campo del código, pruebas y una línea en «Historia» con `<T>`.
- La ficha de estructura de cada archivo nuevo, movido, borrado o con funciones de entrada nuevas; los guiones y
  unitarias nuevas en `estructura/pruebas.md` (y en la tabla de `juego/pruebas/LEEME.md`).
- Palabras clave nuevas en los índices (las de la petición, si faltaban).
- `docs/*.md`, solo si cambia el diseño de un personaje o del arte (lo que ya vivía allí). `CLAUDE.md`, solo si cambia
  una regla, una convención o el flujo: **el estado del juego ya no va en `CLAUDE.md`**.

## 4. Verificación final (obligatoria)

- `pruebas.bat cambios <bloques del SPEC>` en verde (unitarias, con `prueba_salud`, el humo, esos bloques y los guiones
  de lo que la tarea toca respecto a `main`; **la completa, solo si Álvaro la pide**). Más de 4 guiones hacen cola: lánzala en segundo plano. Si la tarea añade un guion, o toca un archivo que
  `juego/pruebas/cobertura.txt` no conoce, añade la fila (y el guion, a su bloque). Si queda algún fallo que no se pueda
  arreglar, explícalo uno a uno.
- Repasa **cada criterio de aceptación** del SPEC y márcalo `[x]` con su evidencia: prueba que lo cubre, medida o
  ruta de la captura. Los que dependan de Álvaro («lo valida jugando») quedan sin marcar y se le piden.
- Si la tarea añade o cambia arte o un nivel: pasa `pruebas.bat rendimiento` y anota en «Coste de rendimiento» del
  SPEC lo medido (antes → después). Un tope de `pruebas/rendimiento/presupuesto.gd` o de superficies no se sube para que
  pase la prueba: es una decisión de Álvaro.
- Comprueba que los números de las fichas tocadas coinciden con el código.
- Si la tarea cambia algo que se ve, genera capturas, vídeo u hojas de fotogramas (piloto, `hoja_contactos.gd`,
  `hoja_fotogramas.gd`, renders de Blender) y enséñalos.
- Pon el estado del SPEC en `implementada`, con una línea en su «Historial».

## 5. Cierre

Resumen breve para Álvaro: qué se ha hecho, qué tiene que probar él jugando y cómo (zona, teclas, botones),
capturas, fichas de conocimiento actualizadas y desviaciones respecto al SPEC. Siguiente paso: `/game-commit <T>`, que
la fusionará en `main` (hasta entonces, en el Godot de Álvaro, abierto sobre `main`, no se ve nada; si quiere
probarla antes, puede abrir el proyecto `.claude/worktrees/<T>/juego/` en otra ventana de Godot).

**No hagas commit:** eso es `/game-commit`.

## Formato de PROGRESO.md

```markdown
# Progreso — <T>

## Pasos
- [x] 1. ... — archivos: ... — pruebas: ...
- [ ] 2. ...

## Conocimiento
- Fichas leídas: ...
- Fichas actualizadas o creadas: ...

## Decisiones técnicas tomadas al implementar
- ...

## Problemas abiertos
- ...

## Última sesión
AAAA-MM-DD HH:MM — en qué punto quedó y qué falta.
```
