---
name: game-commit
description: Etapa 3 del flujo de trabajo. Guarda los cambios de la rama de una tarea con un mensaje representativo en español, trae antes lo nuevo de main para evitar choques, sube la rama y, si la tarea está terminada, la fusiona en main y limpia su worktree.
argument-hint: "[NOMBRE_TAREA o pista para el mensaje]"
disable-model-invocation: true
allowed-tools: Bash(git status *) Bash(git diff *) Bash(git log *) Bash(git add *) Bash(git commit *) Bash(git push *) Bash(git remote *) Bash(git branch *) Bash(git rev-parse *) Bash(git rev-list *) Bash(git merge-base *) Bash(git fetch *) Bash(git merge *) Bash(git worktree *) Bash(git -C *) Bash(git lfs *)
---

# /game-commit

Argumentos recibidos: `$ARGUMENTS`

El procedimiento completo está en **`ia/comandos/game-commit.md`** (ruta desde la raíz del repo). Léelo entero ahora,
antes de hacer nada más, desde la carpeta en la que arranca la sesión, y síguelo paso a paso con estos argumentos.
