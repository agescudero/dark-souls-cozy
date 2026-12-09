---
name: game-commit
description: Etapa 3 del flujo de trabajo. Guarda los cambios de la rama de una tarea con un mensaje representativo en español, trae antes lo nuevo de main para evitar choques, sube la rama y, si la tarea está terminada, la fusiona en main y limpia su worktree.
argument-hint: "[NOMBRE_TAREA o pista para el mensaje]"
disable-model-invocation: true
allowed-tools: Bash(git status *) Bash(git diff *) Bash(git log *) Bash(git add *) Bash(git commit *) Bash(git push *) Bash(git remote *) Bash(git branch *) Bash(git rev-parse *) Bash(git rev-list *) Bash(git merge-base *) Bash(git fetch *) Bash(git merge *) Bash(git worktree *) Bash(git -C *) Bash(git lfs *)
---

# /game-commit — guardar, sincronizar con main y subir

Pista opcional: `$ARGUMENTS` (nombre de tarea o idea para el mensaje).

Contexto: las tareas viven en la rama `tarea/<T>`, en el worktree `.claude/worktrees/<T>/`; la carpeta principal del
repo está siempre en `main` porque Álvaro tiene ahí abierto Godot (ver
[rama_de_trabajo.md](../game-refine/rama_de_trabajo.md)). En adelante, `PRINCIPAL` es la carpeta principal
(`git worktree list`, primera línea).

## 0. Dónde estamos

- **En el worktree de una tarea** (`tarea/<T>`): el caso normal. Si la pista nombra otra tarea, entra en su worktree
  con EnterWorktree (`path`).
- **En `PRINCIPAL`, en `main`, sin pista de tarea**: cambio pequeño hecho sin el flujo (lo permite `CLAUDE.md`). Se
  guarda directamente en `main`: haz los pasos 1, 2 y 3 y salta el 4 y el 5.
- **En `PRINCIPAL` con una pista de tarea que tiene worktree**: entra en ese worktree con EnterWorktree.
- `PRINCIPAL` en otra rama que no es `main`: para y avisa; no la cambies tú.

## 1. Revisar qué se va a guardar

- `git status` y `git diff --stat`; mira el diff de lo que no tengas claro.
- **Que no se cuele nada que no deba ir:** `herramientas/`, `juego/.godot/`, `fotogramas/`, vídeos `*.avi`,
  `juego/pruebas/resultado.txt`, `.claude/worktrees/`, temporales, ajustes locales de Claude, secretos o
  credenciales. Si algo así no está ignorado, añádelo a `.gitignore` y dilo.
- Un binario de más de 50 MB fuera de Git LFS (`.gitattributes`): para y avisa.
- Averigua si la tarea está **terminada**: SPEC `implementada` y `pruebas.bat` en verde después del último cambio en
  `juego/`. Si el SPEC está `borrador` o `en curso`, es un guardado intermedio: se sube la rama y **no** se fusiona
  en `main` (dilo). Si hay cambios en `juego/` sin la batería pasada, pásala antes.
- Si no hay nada que guardar pero la rama tiene commits sin subir o sin fusionar, sigue en el paso 3.

## 2. Commit

- `git add -A` (respeta `.gitignore`).
- Mensaje en español:
  - **Primera línea**, de 72 caracteres como mucho, en imperativo, que diga qué cambia en el juego:
    `Añade ataque cargado con la espada`. Si los cambios son de una tarea, empieza por `[<T>]`.
  - **Cuerpo:** viñetas con lo importante, agrupado (mecánica, arte, sonido, pruebas, docs). Si se mezclan temas
    sin relación, que el cuerpo los nombre todos.
- Nunca `--amend` ni `--no-verify`.

## 3. Traer lo nuevo de main antes de subir (evitar choques)

Si no hay remoto (`git remote -v` vacío), **no lo crees tú**: deja el commit en local y explica a Álvaro cómo
conectarlo (repositorio privado en GitHub y `git remote add origin <url>`). Sin remoto, la referencia es `main` local.

1. `git fetch origin`.
2. ¿Hay algo en `main` que la rama no tenga? `git rev-list --count HEAD..origin/main` (y `HEAD..main`, por si `main`
   local lleva commits sin subir). Si los dos dan 0, no hace falta merge: ve al punto 5.
3. Si hace falta: `git merge origin/main` (o `main`) **en la rama de la tarea**, con un merge normal: nunca rebase
   ni nada que reescriba historia. En `main` mismo (cambio pequeño), es `git merge origin/main`.
4. **Choques:**
   - Resuelve tú los evidentes (líneas distintas del mismo archivo, documentación, listas que crecen por los dos
     lados: hay que quedarse con ambas).
   - Un `.glb` o cualquier binario en conflicto **no se elige a ciegas**: resuelve los scripts de Python de los que
     sale y regenéralo (Arte como código). Igual con escenas `.tscn` que no se entiendan.
   - Si el choque toca diseño (las dos ramas cambian la misma mecánica de forma distinta) o no estás seguro, para,
     enseña a Álvaro qué choca y pregunta. `git merge --abort` deja todo como estaba.
   - Tras el merge, si entró algo en `juego/` o hubo conflictos, **vuelve a pasar `pruebas.bat`** antes de subir.
5. Sube: `git push` (la primera vez, `git push -u origin <rama>`).
   - **Nunca** `--force` ni reescribir historia, ni tocar la configuración global de git.
   - Si el remoto aun así rechaza el push (alguien subió mientras tanto), repite desde el punto 1.
   - Si falla la autenticación: Git for Windows abre el navegador para iniciar sesión en GitHub; explícaselo.

## 4. Fusionar en main (solo si la tarea está terminada)

Así el Godot de Álvaro, abierto sobre `main`, recibe la tarea completa.

1. `PRINCIPAL` tiene que estar limpia: `git -C <PRINCIPAL> status --porcelain`. Si hay cambios (Godot a veces toca
   `.import`, `.uid` o `project.godot`), **para**: enséñalos y pregunta si se guardan antes en `main` (con
   `/game-commit` desde allí) o se descartan. Nunca los descartes tú.
2. Pon `main` al día: `git -C <PRINCIPAL> merge --ff-only origin/main`. Si falla porque `main` local tiene commits
   sin subir, `git -C <PRINCIPAL> merge origin/main` (sin conflictos: si los hay, `--abort` y pregunta).
3. Fusiona: `git -C <PRINCIPAL> merge --no-ff tarea/<T> -m "Fusiona tarea/<T>: <primera línea del commit principal>"`.
   Como la rama ya trae `main` (paso 3), no debería chocar; si choca, `--abort` y vuelve al paso 3.
   Si Windows no deja escribir un archivo porque Godot lo tiene abierto, pide a Álvaro que cierre el editor y repite.
4. `git -C <PRINCIPAL> push origin main`.
5. Limpia, en este orden y sin forzar nada:
   - sal del worktree con ExitWorktree (`keep`; la sesión vuelve a `PRINCIPAL`);
   - `git worktree remove .claude/worktrees/<T>` (si se niega por archivos sin seguimiento, enséñalos y pregunta:
     nada de `--force` sin permiso);
   - `git branch -d tarea/<T>` (con `-d`, que solo borra si está fusionada) y `git push origin --delete tarea/<T>`.
6. Avisa a Álvaro: Godot detectará los archivos nuevos al volver a la ventana; si pregunta, que recargue.

## 5. Informe

Una o dos líneas: hash corto y primera línea del commit, rama y remoto (o «solo en local»), si hubo merge de `main`
(y conflictos resueltos) y si la tarea quedó fusionada en `main` o sigue en su rama, con el motivo.
