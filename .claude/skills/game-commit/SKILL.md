---
name: game-commit
description: Etapa 3 del flujo de trabajo. Añade los cambios, crea un commit con un mensaje representativo en español y hace push al repositorio remoto del juego.
argument-hint: "[NOMBRE_TAREA o pista para el mensaje]"
disable-model-invocation: true
allowed-tools: Bash(git status *) Bash(git diff *) Bash(git log *) Bash(git add *) Bash(git commit *) Bash(git push *) Bash(git remote *) Bash(git branch *) Bash(git rev-parse *) Bash(git lfs *)
---

# /game-commit — guardar y subir los cambios

Pista opcional: `$ARGUMENTS` (nombre de tarea o idea para el mensaje).

## 1. Revisar qué se va a guardar

- `git status` y `git diff --stat`; mira el diff de lo que no tengas claro.
- **Que no se cuele nada que no deba ir:** `herramientas/`, `juego/.godot/`, `fotogramas/`, vídeos `*.avi`,
  `juego/pruebas/resultado.txt`, temporales, ajustes locales de Claude, secretos o credenciales. Si algo así no está
  ignorado, añádelo a `.gitignore` y dilo.
- Un binario de más de 50 MB fuera de Git LFS (`.gitattributes`): para y avisa.
- Avisa y pregunta antes de seguir si ves trabajo a medias: un SPEC en estado `en curso`, o cambios en `juego/` sin
  la batería pasada después.

## 2. Commit

- `git add -A` (respeta `.gitignore`).
- Mensaje en español:
  - **Primera línea**, de 72 caracteres como mucho, en imperativo, que diga qué cambia en el juego:
    `Añade ataque cargado con la espada`. Si los cambios son de una tarea (`juego/tasks/<T>/`, o la pista), empieza
    por `[<T>]`.
  - **Cuerpo:** viñetas con lo importante, agrupado (mecánica, arte, sonido, pruebas, docs). Si se mezclan temas
    sin relación, que el cuerpo los nombre todos.
- Nunca `--amend` ni `--no-verify`.

## 3. Push

- `git remote -v`. Si no hay remoto, **no lo crees tú**: deja el commit hecho en local y explica a Álvaro cómo
  conectarlo (repositorio privado en GitHub y `git remote add origin <url>`).
- `git push`. Si la rama no tiene rama remota asociada: `git push -u origin <rama>`.
- **Nunca** `--force`, reescribir historia, cambiar de rama ni tocar la configuración global de git.
- Si el remoto rechaza el push porque tiene commits nuevos: no fuerces; explícalo y propone `git pull --rebase`,
  solo si Álvaro lo acepta.
- Si falla la autenticación: Git for Windows abre el navegador para iniciar sesión en GitHub; explícaselo.

## 4. Informe

Una línea: hash corto, primera línea del mensaje, rama y remoto (o «solo en local» si no hubo push).
