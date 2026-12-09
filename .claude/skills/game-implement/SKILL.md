---
name: game-implement
description: Etapa 2 del flujo de trabajo. Implementa juego/tasks/<NOMBRE_TAREA>/SPEC.md en bucle (prueba, código, corrección, verificación) hasta cumplir todos sus criterios de aceptación con la batería en verde. No hace commit.
argument-hint: NOMBRE_TAREA
disable-model-invocation: true
---

# /game-implement — llevar un SPEC aprobado a código terminado

Tarea: `$ARGUMENTS` (la primera palabra; normalízala a kebab-case si hace falta). En adelante, `<T>`.

## 0. Comprobaciones previas (si falla alguna, para y explica por qué)

- **Lo primero, entra en la rama de trabajo** `tarea/<T>` y su worktree, siguiendo
  [rama_de_trabajo.md](../game-refine/rama_de_trabajo.md). Si no existen (tarea anterior a este flujo, con el SPEC
  ya en `main`), se crean desde `main` igual que allí. Todo lo que sigue se hace dentro del worktree.
- Existe `juego/tasks/<T>/SPEC.md`. Si no, sugiere `/game-refine <T> <petición>`.
- Estado del SPEC:
  - `aprobada`: se empieza;
  - `en curso`: es una **reanudación** (ver abajo);
  - `borrador`: no se implementa; pide aprobarlo o pasar por `/game-refine`;
  - `implementada`: pregunta si es una ampliación; lo correcto es volver a `/game-refine` o crear otra tarea.
- «Preguntas abiertas» no puede tener ninguna que cambie lo que se construye. Si la hay, pregúntala o manda a
  `/game-refine`.
- **Reanudación:** si existe `juego/tasks/<T>/PROGRESO.md`, léelo y sigue desde el primer paso sin terminar.
  No repitas lo hecho. Así, si la sesión se corta (por ejemplo, por el límite de uso), basta con relanzar el comando.
- Mira `git status` (en el worktree). Si hay cambios sin commit ajenos a la tarea, avísalo en una línea, para que el
  commit no los mezcle sin querer, y sigue.
- Si el worktree aún no tiene `juego/.godot/`, importa el proyecto antes de la primera prueba (ver
  `rama_de_trabajo.md`).

## 1. Preparar

- Lee el SPEC entero, `CLAUDE.md` y los docs, el código y las pruebas que cite.
- Pon el estado del SPEC en `en curso`.
- Crea la lista de tareas (TaskCreate) con los pasos del «Plan de implementación». El último paso siempre es la
  verificación final.
- Crea o actualiza `juego/tasks/<T>/PROGRESO.md` con el formato del final.

## 2. Bucle, paso a paso del plan

1. **Primero la prueba, cuando se pueda:** la unitaria (`juego/pruebas/unitarias/`) o el guion del piloto
   (`juego/pruebas/guiones/`) que comprueba el criterio de aceptación del paso. Cómo se escriben:
   `juego/pruebas/LEEME.md`.
2. **Implementa** con las reglas de `CLAUDE.md`: arquitectura de Godot, carpetas por dominio, tipado obligatorio,
   `Capas`, `Medidas`, `Recursos`, memoria, y «Arte como código» si toca modelos o animaciones.
3. **Valida la prueba rompiendo el código a propósito.** Tiene que fallar; después restaura el código.
4. **Ejecuta** lo rápido mientras iteras (`pruebas.bat unitarias`, `pruebas.bat <guion>`). El arte, con sus scripts
   de Blender y `comprobar_choques.py`: todas las holguras ≥ 0.
5. **Corrige y repite** hasta verde.
6. **Anota** en `PROGRESO.md`: paso hecho, archivos tocados, pruebas añadidas y decisiones menores.

**Freno contra bucles.** Si el mismo fallo sigue tras 3 intentos de arreglo distintos, deja de probar a ciegas:
anota en `PROGRESO.md` lo que has probado y lo que crees que pasa, y explícaselo a Álvaro.

**El diseño no se cambia aquí.** Los detalles técnicos que el SPEC no prevea los decides tú y los anotas. Si el SPEC
resulta contradictorio o imposible, o un cambio afectaría al diseño o al alcance, para y propón la corrección
(o vuelve a `/game-refine`). Si nadie puede responder (ejecución programada), no esperes: anota la duda en
`PROGRESO.md`, sigue con los pasos que no dependan de ella y déjala en el informe final.

## 3. Verificación final (obligatoria)

- `pruebas.bat` completo en verde (≈ 60 s). Si queda algún fallo que no se pueda arreglar, explícalo uno a uno.
- Repasa **cada criterio de aceptación** del SPEC y márcalo `[x]` con su evidencia: prueba que lo cubre, medida o
  ruta de la captura. Los que dependan de Álvaro («lo valida jugando») quedan sin marcar y se le piden.
- Si la tarea cambia algo que se ve, genera capturas, vídeo u hojas de fotogramas (piloto, `hoja_contactos.gd`,
  `hoja_fotogramas.gd`, renders de Blender) y enséñalos.
- Actualiza la documentación afectada: `CLAUDE.md` (estado y comandos), `juego/README.md`, `docs/*.md` y la tabla de
  guiones de `juego/pruebas/LEEME.md`.
- Pon el estado del SPEC en `implementada`, con una línea en su «Historial».

## 4. Cierre

Resumen breve para Álvaro: qué se ha hecho, qué tiene que probar él jugando y cómo (zona, teclas, botones),
capturas y desviaciones respecto al SPEC. Siguiente paso: `/game-commit <T>`, que la fusionará en `main` (hasta
entonces, en el Godot de Álvaro, abierto sobre `main`, no se ve nada; si quiere probarla antes, puede abrir el
proyecto `.claude/worktrees/<T>/juego/` en otra ventana de Godot).

**No hagas commit:** eso es `/game-commit`.

## Formato de PROGRESO.md

```markdown
# Progreso — <T>

## Pasos
- [x] 1. ... — archivos: ... — pruebas: ...
- [ ] 2. ...

## Decisiones técnicas tomadas al implementar
- ...

## Problemas abiertos
- ...

## Última sesión
AAAA-MM-DD HH:MM — en qué punto quedó y qué falta.
```
